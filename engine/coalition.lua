-- engine/coalition.lua — EU4-style Aggressive Expansion (AE) and anti-hegemon coalitions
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
  if type(st.ae) ~= "table" then st.ae = {} end
  if type(st.coalitions) ~= "table" then st.coalitions = {} end
end

function M.get_ae(st, target_fid, observer_fid)
  if not st or not target_fid or not observer_fid then return 0 end
  ensure(st)
  local row = st.ae[target_fid]
  return row and clamp(row[observer_fid] or 0, 0, 200) or 0
end

function M.add_ae(st, target_fid, amount, opts)
  if not st or not target_fid or type(st.factions) ~= "table" then return {} end
  ensure(st)
  opts = opts or {}
  local base = math.max(0, tonumber(amount) or 0)
  st.ae[target_fid] = st.ae[target_fid] or {}
  local joined = {}
  for _, f in ipairs(st.factions) do
    if f.id ~= target_fid then
      local mult = (opts.neighbors and opts.neighbors[f.id]) and 1.25 or 0.75
      local nv = clamp((st.ae[target_fid][f.id] or 0) + base * mult, 0, 200)
      st.ae[target_fid][f.id] = nv
      if nv >= 50 then
        st.coalitions[target_fid] = st.coalitions[target_fid] or {}
        if not st.coalitions[target_fid][f.id] then
          st.coalitions[target_fid][f.id] = true
          joined[#joined + 1] = f.id
        end
      end
    end
  end
  return joined
end

function M.members(st, target_fid)
  if not st or not target_fid then return {} end
  ensure(st)
  local tbl = st.coalitions[target_fid]
  if not tbl then return {} end
  local out = {}
  for fid, active in pairs(tbl) do
    if active then out[#out + 1] = fid end
  end
  table.sort(out)
  return out
end

function M.is_active(st, target_fid)
  return #M.members(st, target_fid) >= 2
end

function M.leave(st, target_fid, member_fid)
  if not st or not target_fid or not member_fid then return false end
  ensure(st)
  if st.coalitions[target_fid] then
    st.coalitions[target_fid][member_fid] = nil
    return true
  end
  return false
end

function M.tick_turn(st)
  if not st then return end
  ensure(st)
  for target_fid, row in pairs(st.ae) do
    for obs_fid, v in pairs(row) do
      local nv = clamp(v - 1.5, 0, 200)
      row[obs_fid] = (nv > 0) and nv or nil
      if nv < 30 and st.coalitions[target_fid] then
        st.coalitions[target_fid][obs_fid] = nil
      end
    end
  end
end

return M
