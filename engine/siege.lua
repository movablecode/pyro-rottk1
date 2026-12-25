-- engine/siege.lua — City siege progress, occupation, supply lines, and attrition
-- Pure Lua (LuaJIT 5.1 compatible).

local M = {}

local function clamp(v, lo, hi)
  v = tonumber(v) or lo
  if v ~= v then return lo end
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

local function ensure(st)
  if type(st.sieges) ~= "table" then st.sieges = {} end
  if type(st.occupations) ~= "table" then st.occupations = {} end
end

function M.start(st, city_id, attacker_fid, troops)
  if not st or not city_id or not attacker_fid then return false, "invalid" end
  ensure(st)
  local tro = math.max(0, math.floor(tonumber(troops) or 0))
  if tro <= 0 then return false, "no_troops" end
  st.sieges[city_id] = {
    city_id = city_id,
    attacker = attacker_fid,
    troops = tro,
    progress = 0, -- 0..100
    months = 0,
    supplied = true,
  }
  return true, st.sieges[city_id]
end

function M.get(st, city_id)
  if not st or not city_id then return nil end
  ensure(st)
  return st.sieges[city_id]
end

function M.lift(st, city_id)
  if not st or not city_id then return false end
  ensure(st)
  if st.sieges[city_id] then
    st.sieges[city_id] = nil
    return true
  end
  return false
end

function M.set_supply(st, city_id, supplied)
  local sg = M.get(st, city_id)
  if not sg then return false end
  sg.supplied = supplied and true or false
  return true
end

function M.tick_turn(st)
  if not st then return {} end
  ensure(st)
  local captured = {}
  local city_map = {}
  for _, c in ipairs(st.cities or {}) do
    city_map[c.id] = c
  end

  for cid, sg in pairs(st.sieges) do
    local city = city_map[cid]
    if not city or city.faction_id == sg.attacker or sg.troops <= 0 then
      st.sieges[cid] = nil
    else
      sg.months = (sg.months or 0) + 1
      -- Supply & attrition
      local attr_rate = sg.supplied and 0.02 or 0.08
      local lost = math.max(10, math.floor(sg.troops * attr_rate))
      sg.troops = math.max(0, sg.troops - lost)
      if sg.troops <= 0 then
        st.sieges[cid] = nil
      else
        -- Siege progress depends on force ratio vs city defense
        local def = math.max(10, tonumber(city.defense) or 40)
        local gain = clamp(math.floor((sg.troops / math.max(100, (city.troops or 200))) * 18 - def * 0.08 + 10), 4, 35)
        sg.progress = clamp(sg.progress + gain, 0, 100)
        if sg.progress >= 100 then
          local prev = city.faction_id
          city.faction_id = sg.attacker
          st.occupations[cid] = { by = sg.attacker, from = prev, turn = st.turn_count or 0 }
          captured[#captured + 1] = { city_id = cid, attacker = sg.attacker, from = prev }
          st.sieges[cid] = nil
        end
      end
    end
  end
  return captured
end

return M
