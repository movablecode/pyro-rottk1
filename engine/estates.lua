-- engine/estates.lua — EU4-style Estates / Court Factions system
-- Tracks loyalty (0..100), influence (0..100), and granted privileges for each
-- faction's court groups (사대부/문신, 무장/병권, 호족/지주, 상인/재정).
-- Pure Lua (LuaJIT 5.1 compatible). Strictly read-only on officer traits.

local M = {}

local function clamp(v, lo, hi)
  v = tonumber(v) or lo
  if v ~= v then return lo end
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

M.DEFS = {
  literati = {
    id = "literati",
    name = "사대부(문신)",
    base_loyalty = 55,
    base_influence = 30,
    privileges = {
      { id = "exam_reform",   name = "과거·천거 확대", loyalty = 10, influence = 10, effect = { order = 0.08 } },
      { id = "tax_exemption", name = "사족 조세 감면", loyalty = 12, influence = 15, effect = { gold = -0.06, loyalty = 0.10 } },
    },
  },
  military = {
    id = "military",
    name = "무장(병권)",
    base_loyalty = 55,
    base_influence = 30,
    privileges = {
      { id = "garrison_grant", name = "둔전·군량 할당", loyalty = 12, influence = 12, effect = { morale = 0.10 } },
      { id = "field_autonomy", name = "전선 독단권",     loyalty = 10, influence = 18, effect = { attack = 0.08, order = -0.05 } },
    },
  },
  gentry = {
    id = "gentry",
    name = "호족(지주)",
    base_loyalty = 50,
    base_influence = 25,
    privileges = {
      { id = "estate_charter", name = "장원 보호 칙허", loyalty = 12, influence = 14, effect = { food = 0.10 } },
      { id = "local_bailiff",  name = "지방 치안 위임", loyalty = 8,  influence = 12, effect = { order = 0.06, gold = -0.04 } },
    },
  },
  merchants = {
    id = "merchants",
    name = "상인(재정)",
    base_loyalty = 50,
    base_influence = 20,
    privileges = {
      { id = "salt_monopoly",  name = "소금·철 전매권", loyalty = 12, influence = 15, effect = { gold = 0.14 } },
      { id = "free_ports",     name = "포구 통행 면제", loyalty = 10, influence = 10, effect = { trade = 0.12 } },
    },
  },
}

M.ORDER = { "literati", "military", "gentry", "merchants" }

local function ensure_faction(st, faction_id)
  if not st or not faction_id then return nil end
  if type(st.estates) ~= "table" then st.estates = {} end
  if type(st.estates[faction_id]) ~= "table" then
    local tbl = {}
    for _, eid in ipairs(M.ORDER) do
      local def = M.DEFS[eid]
      tbl[eid] = {
        id = eid,
        name = def.name,
        loyalty = def.base_loyalty,
        influence = def.base_influence,
        privileges = {},
        crisis = false,
      }
    end
    st.estates[faction_id] = tbl
  end
  return st.estates[faction_id]
end

local function find_privilege(estate_id, priv_id)
  local def = M.DEFS[estate_id]
  if not def then return nil end
  for _, p in ipairs(def.privileges) do
    if p.id == priv_id then return p end
  end
  return nil
end

function M.ensure(st, faction_id)
  return ensure_faction(st, faction_id or (st and st.player_faction))
end

function M.list(st, faction_id)
  local tbl = ensure_faction(st, faction_id or (st and st.player_faction))
  if not tbl then return {} end
  local out = {}
  for _, eid in ipairs(M.ORDER) do
    if tbl[eid] then out[#out + 1] = tbl[eid] end
  end
  return out
end

function M.get(st, faction_id, estate_id)
  local tbl = ensure_faction(st, faction_id or (st and st.player_faction))
  return tbl and tbl[estate_id] or nil
end

function M.grant_privilege(st, faction_id, estate_id, priv_id)
  local es = M.get(st, faction_id, estate_id)
  if not es then return false, "존재하지 않는 파벌입니다." end
  local priv = find_privilege(estate_id, priv_id)
  if not priv then return false, "존재하지 않는 특권입니다." end
  if es.privileges[priv_id] then return false, "이미 부여된 특권입니다." end
  if #M.granted_list(st, faction_id, estate_id) >= 4 then
    return false, "특권 한도 초과"
  end
  es.privileges[priv_id] = true
  es.loyalty = clamp(es.loyalty + (priv.loyalty or 0), 0, 100)
  es.influence = clamp(es.influence + (priv.influence or 0), 0, 100)
  es.crisis = (es.influence >= 80 and es.loyalty < 40)
  return true, { estate = estate_id, privilege = priv_id, loyalty = es.loyalty, influence = es.influence }
end

function M.revoke_privilege(st, faction_id, estate_id, priv_id)
  local es = M.get(st, faction_id, estate_id)
  if not es then return false, "존재하지 않는 파벌입니다." end
  if not es.privileges[priv_id] then return false, "부여되지 않은 특권입니다." end
  local priv = find_privilege(estate_id, priv_id)
  es.privileges[priv_id] = nil
  if priv then
    es.loyalty = clamp(es.loyalty - math.max(5, priv.loyalty or 0), 0, 100)
    es.influence = clamp(es.influence - (priv.influence or 0), 0, 100)
  end
  es.crisis = (es.influence >= 80 and es.loyalty < 40)
  return true, { estate = estate_id, privilege = priv_id, loyalty = es.loyalty, influence = es.influence }
end

function M.granted_list(st, faction_id, estate_id)
  local es = M.get(st, faction_id, estate_id)
  if not es then return {} end
  local out = {}
  for pid, active in pairs(es.privileges or {}) do
    if active then out[#out + 1] = pid end
  end
  table.sort(out)
  return out
end

-- Aggregate modifiers across all estates for a faction
function M.modifiers(st, faction_id)
  local mods = { gold = 0, food = 0, order = 0, morale = 0, attack = 0, trade = 0, loyalty = 0 }
  local tbl = ensure_faction(st, faction_id or (st and st.player_faction))
  if not tbl then return mods end
  for _, eid in ipairs(M.ORDER) do
    local es = tbl[eid]
    if es then
      -- Base loyalty swing
      if es.loyalty >= 65 then
        mods.gold = mods.gold + 0.03
        mods.order = mods.order + 0.02
      elseif es.loyalty < 30 then
        mods.order = mods.order - 0.05
        mods.morale = mods.morale - 0.04
      end
      -- Privilege bonuses
      for pid, active in pairs(es.privileges or {}) do
        if active then
          local priv = find_privilege(eid, pid)
          if priv and priv.effect then
            for k, v in pairs(priv.effect) do
              mods[k] = (mods[k] or 0) + v
            end
          end
        end
      end
      -- Dominant disloyal estate triggers penalty
      if es.crisis then
        mods.order = mods.order - 0.08
      end
    end
  end
  return mods
end

function M.adjust(st, faction_id, estate_id, d_loyalty, d_influence)
  local es = M.get(st, faction_id, estate_id)
  if not es then return false end
  es.loyalty = clamp(es.loyalty + (tonumber(d_loyalty) or 0), 0, 100)
  es.influence = clamp(es.influence + (tonumber(d_influence) or 0), 0, 100)
  es.crisis = (es.influence >= 80 and es.loyalty < 40)
  return true, es
end

function M.tick_turn(st)
  if not st or type(st.factions) ~= "table" then return {} end
  local crises = {}
  for _, f in ipairs(st.factions) do
    local tbl = ensure_faction(st, f.id)
    for _, eid in ipairs(M.ORDER) do
      local es = tbl[eid]
      local def = M.DEFS[eid]
      -- Natural loyalty equilibrium drift (toward 50 + small bonus per privilege)
      local priv_cnt = 0
      for _, active in pairs(es.privileges or {}) do
        if active then priv_cnt = priv_cnt + 1 end
      end
      local target_l = clamp(def.base_loyalty + priv_cnt * 4, 20, 85)
      if es.loyalty < target_l then
        es.loyalty = clamp(es.loyalty + 1, 0, 100)
      elseif es.loyalty > target_l then
        es.loyalty = clamp(es.loyalty - 1, 0, 100)
      end
      es.crisis = (es.influence >= 80 and es.loyalty < 40)
      if es.crisis then
        crises[#crises + 1] = { faction_id = f.id, estate_id = eid, name = es.name }
      end
    end
  end
  return crises
end

return M
