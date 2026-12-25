-- engine/ideas.lua — P26: EU4-style Faction Ideas Engine
-- Pure Lua, deterministic via st.rng. Traits are strictly READ-ONLY.

local state = require("engine.state")

local M = {}

M.IDEAS = {
  {
    id = "agri_reform",
    name = "농정혁신",
    effect = "성장+15%",
    cost = 300,
    mods = { growth_mult = 0.15 },
  },
  {
    id = "martial_drill",
    name = "병법수련",
    effect = "공격+10%",
    cost = 350,
    mods = { atk_mult = 0.10 },
  },
  {
    id = "commerce_boom",
    name = "상업진흥",
    effect = "세수+15%",
    cost = 350,
    mods = { tax_mult = 0.15 },
  },
  {
    id = "fort_build",
    name = "축성강화",
    effect = "방어+12%",
    cost = 300,
    mods = { def_mult = 0.12 },
  },
  {
    id = "diplomacy_art",
    name = "외교술",
    effect = "외교+10",
    cost = 300,
    mods = { dip_bonus = 10 },
  },
  {
    id = "civic_order",
    name = "민심안정",
    effect = "치안+10",
    cost = 250,
    mods = { order_bonus = 10 },
  },
}

local IDEA_BY_ID = {}
for _, it in ipairs(M.IDEAS) do
  IDEA_BY_ID[it.id] = it
end

local function faction_gold(st, fid)
  local total = 0
  for _, c in ipairs(state.faction_cities(st, fid)) do
    total = total + (c.gold or 0)
  end
  return total
end

local function spend_gold(st, fid, amount)
  local rem = math.floor(tonumber(amount) or 0)
  if rem <= 0 then return true end
  local cities = state.faction_cities(st, fid)
  table.sort(cities, function(a, b)
    local ga, gb = a.gold or 0, b.gold or 0
    if ga == gb then return tostring(a.id) < tostring(b.id) end
    return ga > gb
  end)
  for _, c in ipairs(cities) do
    if rem <= 0 then break end
    local take = math.min(c.gold or 0, rem)
    c.gold = (c.gold or 0) - take
    rem = rem - take
  end
  return rem <= 0
end

function M.init(st)
  if not st then return end
  if type(st.ideas) ~= "table" then
    st.ideas = {}
  end
  for _, f in ipairs(st.factions or {}) do
    if type(st.ideas[f.id]) ~= "table" then
      st.ideas[f.id] = {}
    end
  end
end

function M.list(st, fid)
  if st then M.init(st) end
  local unlocked_map = (st and fid and st.ideas and st.ideas[fid]) or {}
  local out = {}
  for _, it in ipairs(M.IDEAS) do
    local is_open = unlocked_map[it.id] == true
    out[#out + 1] = {
      id = it.id,
      name = it.name,
      effect = it.effect,
      cost = it.cost,
      unlocked = is_open,
      active = is_open,
    }
  end
  return out
end

function M.can_unlock(st, fid, idea_id)
  if not st or not fid or not idea_id then
    return false, "잘못된 요청입니다."
  end
  M.init(st)
  local idea = IDEA_BY_ID[idea_id]
  if not idea then
    return false, "존재하지 않는 아이디어입니다."
  end
  local cities = state.faction_cities(st, fid)
  if #cities == 0 then
    return false, "멸망한 세력입니다."
  end
  if st.ideas[fid][idea_id] == true then
    return false, "이미 개방된 아이디어입니다."
  end
  local gold = faction_gold(st, fid)
  if gold < idea.cost then
    return false, string.format("금 부족 (%d/%d)", gold, idea.cost)
  end
  return true, nil, idea
end

function M.unlock(st, fid, idea_id)
  local ok, reason, idea = M.can_unlock(st, fid, idea_id)
  if not ok then return false, reason end
  spend_gold(st, fid, idea.cost)
  st.ideas[fid][idea_id] = true
  local f = state.get_faction(st, fid)
  local fname = f and f.name or tostring(fid)
  state.log(st, string.format("[아이디어] %s: %s 개방 (%s, 금 %d)",
    fname, idea.name, idea.effect, idea.cost))
  return true, idea
end

function M.modifiers(st, fid)
  local mods = {
    tax_mult = 0,
    atk_mult = 0,
    def_mult = 0,
    order_bonus = 0,
    dip_bonus = 0,
    growth_mult = 0,
  }
  if not st or not fid then return mods end
  M.init(st)
  local unlocked_map = st.ideas[fid] or {}
  for _, it in ipairs(M.IDEAS) do
    if unlocked_map[it.id] == true and it.mods then
      for k, v in pairs(it.mods) do
        mods[k] = (mods[k] or 0) + v
      end
    end
  end
  return mods
end

function M.tick_turn(st)
  if not st then return end
  M.init(st)
  for _, f in ipairs(state.alive_factions(st)) do
    if f.id ~= st.player_faction then
      local gold = faction_gold(st, f.id)
      for _, it in ipairs(M.IDEAS) do
        if st.ideas[f.id][it.id] ~= true and gold >= math.floor(it.cost * 2.5) then
          if st.rng and st.rng:float() < 0.06 then
            M.unlock(st, f.id, it.id)
            break
          end
        end
      end
    end
  end
end

return M
