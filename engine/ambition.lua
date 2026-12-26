-- engine/ambition.lua — CK-style Personal Ambition, Favor & Betrayal Risk (C4)
-- Strictly read-only on 6-axis MBTI traits (never mutates gen.traits).
-- API:
--   ambition.get(st, gid) -> { id, ambition, goal, favor, betrayal_risk, kin_rel }
--   ambition.betrayal_risk(st, gid) -> risk (0..100)
--   ambition.reward(st, gid, gold_amount) -> ok, rec_or_err
--   ambition.at_risk(st, faction_id, threshold) -> { rec, ... }
--   ambition.tick_turn(st) -> warnings_count

local ok_state, state = pcall(require, "engine.state")
local ok_pers, pers = pcall(require, "engine.personality")
local ok_fam, family = pcall(require, "engine.family")

local M = {}

local function get_general(st, gid)
  if not st or not gid then return nil end
  if ok_state and state and type(state.get_general) == "function" then
    return state.get_general(st, gid)
  end
  for _, g in ipairs(st.generals or {}) do
    if g.id == gid then return g end
  end
  return nil
end

local function get_faction(st, fid)
  if not st or not fid then return nil end
  if ok_state and state and type(state.get_faction) == "function" then
    return state.get_faction(st, fid)
  end
  for _, f in ipairs(st.factions or {}) do
    if f.id == fid then return f end
  end
  return nil
end

local function ensure_store(st)
  if not st then return nil end
  st.ambition_favor = st.ambition_favor or {}
  return st.ambition_favor
end

local function base_ambition(g)
  if not g then return 50 end
  if ok_pers and pers and type(pers.derived) == "function" then
    local okd, d = pcall(pers.derived, g)
    if okd and type(d) == "table" and tonumber(d.ambition) then
      return math.max(0, math.min(100, math.floor(d.ambition)))
    end
  end
  local t = g.traits
  if type(t) == "table" then
    return math.max(0, math.min(100, math.floor(((t.dominance or 50) + (t.daring or 50)) * 0.5)))
  end
  return 50
end

local function determine_goal(g, amb)
  if amb >= 78 then return "throne" end
  local st_g = (g and g.stats) or {}
  if (st_g.pol or 0) >= (st_g.war or 0) and (st_g.pol or 0) >= 65 then return "office" end
  if (st_g.war or 0) >= 75 then return "glory" end
  if (g and g.loyalty or 70) >= 85 then return "loyalty" end
  return "wealth"
end

function M.betrayal_risk(st, gid)
  local g = get_general(st, gid)
  if not g or g.alive == false then return 0, "none" end
  local fac = get_faction(st, g.faction_id)
  if fac and fac.ruler_id == gid then return 0, "self" end

  local store = ensure_store(st)
  local amb = base_ambition(g)
  local loy = math.max(0, math.min(100, math.floor(tonumber(g.loyalty) or 70)))
  local favor = math.max(0, math.min(100, math.floor(tonumber(store and store[gid]) or 0)))

  local kin_rel = "none"
  local kin_mod = 0
  if fac and fac.ruler_id and ok_fam and family and type(family.kin) == "function" then
    kin_rel = family.kin(st, fac.ruler_id, gid)
    if kin_rel == "child" or kin_rel == "spouse" or kin_rel == "parent" then
      kin_mod = -22
    elseif kin_rel == "sibling" then
      kin_mod = -14
    elseif kin_rel == "clan" or kin_rel == "cousin" then
      kin_mod = -6
    end
  end

  local raw = (100 - loy) * 0.72 + amb * 0.42 - favor * 0.35 + kin_mod
  return math.max(0, math.min(100, math.floor(raw + 0.5))), kin_rel
end

function M.get(st, gid)
  local g = get_general(st, gid)
  if not g then return nil end
  local store = ensure_store(st)
  local amb = base_ambition(g)
  local risk, kin_rel = M.betrayal_risk(st, gid)
  return {
    id = gid,
    name = g.name,
    faction_id = g.faction_id,
    ambition = amb,
    goal = determine_goal(g, amb),
    favor = math.max(0, math.min(100, math.floor(tonumber(store and store[gid]) or 0))),
    loyalty = math.max(0, math.min(100, math.floor(tonumber(g.loyalty) or 70))),
    betrayal_risk = risk,
    kin_rel = kin_rel,
  }
end

function M.reward(st, gid, gold_amount)
  local g = get_general(st, gid)
  if not g or g.alive == false then return false, "no_general" end
  local cost = math.max(50, math.floor(tonumber(gold_amount) or 200))
  local payer = nil
  if st and st.cities then
    for _, c in ipairs(st.cities) do
      if c.id == g.city_id and c.faction_id == g.faction_id and (c.gold or 0) >= cost then
        payer = c
        break
      end
    end
    if not payer then
      for _, c in ipairs(st.cities) do
        if c.faction_id == g.faction_id and (c.gold or 0) >= cost and (not payer or (c.gold or 0) > (payer.gold or 0)) then
          payer = c
        end
      end
    end
  end
  if not payer then return false, "insufficient_gold" end

  payer.gold = payer.gold - cost
  local store = ensure_store(st)
  local favor_gain = math.min(35, math.max(8, math.floor(cost / 20)))
  local loy_gain = math.min(18, math.max(4, math.floor(cost / 40)))
  store[gid] = math.min(100, (store[gid] or 0) + favor_gain)
  g.loyalty = math.min(100, (g.loyalty or 70) + loy_gain)

  if ok_state and state and type(state.log) == "function" then
    state.log(st, string.format("[포상] %s에게 금 %d 하사 (충성 +%d, 총애 +%d)",
      g.name or gid, cost, loy_gain, favor_gain))
  end
  return true, M.get(st, gid)
end

function M.at_risk(st, faction_id, threshold)
  local th = tonumber(threshold) or 55
  local out = {}
  for _, g in ipairs(st.generals or {}) do
    if g.alive ~= false and (not faction_id or g.faction_id == faction_id) then
      local info = M.get(st, g.id)
      if info and info.betrayal_risk >= th then
        out[#out + 1] = info
      end
    end
  end
  table.sort(out, function(a, b)
    if a.betrayal_risk ~= b.betrayal_risk then return a.betrayal_risk > b.betrayal_risk end
    return a.id < b.id
  end)
  return out
end

function M.tick_turn(st)
  if not st then return 0 end
  local store = ensure_store(st)
  local warnings = 0
  for _, g in ipairs(st.generals or {}) do
    if g.alive ~= false and g.faction_id then
      -- Favor decays very slowly toward 0
      if (store[g.id] or 0) > 0 then
        store[g.id] = math.max(0, store[g.id] - 1)
      end
      local risk = M.betrayal_risk(st, g.id)
      if risk >= 70 then
        warnings = warnings + 1
      end
    end
  end
  st.ambition_warnings = warnings
  st.ambition_tick_count = (st.ambition_tick_count or 0) + 1
  return warnings
end

return M
