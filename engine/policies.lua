-- engine/policies.lua — EU4-inspired national policies, decisions, and stability (P6, v0.122.5)

local state = require("engine.state")
local pdata = require("data.policies")

local M = {}

M.MAX_SLOTS = pdata.MAX_SLOTS or 3

local POLICY_BY_ID = {}
for _, p in ipairs(pdata.POLICIES) do POLICY_BY_ID[p.id] = p end

local DECISION_BY_ID = {}
for _, d in ipairs(pdata.DECISIONS) do DECISION_BY_ID[d.id] = d end

local function clamp(v, lo, hi)
  v = tonumber(v) or lo
  if v ~= v then return lo end
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

function M.init(st)
  if not st then return end
  st.faction_policies = st.faction_policies or {}
  st.faction_stability = st.faction_stability or {}
  st.completed_decisions = st.completed_decisions or {}
  for _, f in ipairs(st.factions or {}) do
    if st.faction_policies[f.id] == nil then
      st.faction_policies[f.id] = {}
    end
    if st.faction_stability[f.id] == nil then
      st.faction_stability[f.id] = 65
    end
    if st.completed_decisions[f.id] == nil then
      st.completed_decisions[f.id] = {}
    end
  end
end

function M.get_stability(st, faction_id)
  if not st or not faction_id then return 50 end
  st.faction_stability = st.faction_stability or {}
  local v = st.faction_stability[faction_id]
  if v == nil then return 65 end
  return clamp(v, 0, 100)
end

function M.adjust_stability(st, faction_id, delta)
  if not st or not faction_id then return 50 end
  st.faction_stability = st.faction_stability or {}
  local cur = M.get_stability(st, faction_id)
  local nv = math.floor(clamp(cur + (tonumber(delta) or 0), 0, 100) + 0.5)
  st.faction_stability[faction_id] = nv
  return nv
end

function M.get_policies(st, faction_id)
  if not st or not faction_id then return {} end
  st.faction_policies = st.faction_policies or {}
  return st.faction_policies[faction_id] or {}
end

function M.adopt_policy(st, faction_id, policy_id)
  if not st or not faction_id then return false, "invalid faction" end
  local pol = POLICY_BY_ID[policy_id]
  if not pol then return false, "알 수 없는 정책입니다: " .. tostring(policy_id) end
  st.faction_policies = st.faction_policies or {}
  st.faction_policies[faction_id] = st.faction_policies[faction_id] or {}
  local list = st.faction_policies[faction_id]
  for _, id in ipairs(list) do
    if id == policy_id then
      return false, "이미 채택된 정책입니다."
    end
  end
  if #list >= M.MAX_SLOTS then
    return false, string.format("정책 슬롯이 가득 찼습니다 (최대 %d개).", M.MAX_SLOTS)
  end
  list[#list + 1] = policy_id
  local f = state.get_faction(st, faction_id)
  state.log(st, string.format("[정책] %s: '%s' 채택", f and f.name or faction_id, pol.name))
  return true, pol
end

function M.drop_policy(st, faction_id, policy_id)
  if not st or not faction_id then return false end
  local list = M.get_policies(st, faction_id)
  for i, id in ipairs(list) do
    if id == policy_id then
      table.remove(list, i)
      M.adjust_stability(st, faction_id, -3)
      return true
    end
  end
  return false
end

-- Aggregate modifiers from active policies + current stability level.
function M.modifiers(st, faction_id)
  local mods = {
    income_mult     = 0,
    food_mult       = 0,
    recruit_mult    = 0,
    domestic_bonus  = 0,
    battle_bonus    = 0,
    unrest_delta    = 0,
    stability_drift = 0,
    rebel_mult      = 0,
  }
  for _, pid in ipairs(M.get_policies(st, faction_id)) do
    local pol = POLICY_BY_ID[pid]
    if pol and pol.effects then
      for k, v in pairs(pol.effects) do
        mods[k] = (mods[k] or 0) + (tonumber(v) or 0)
      end
    end
  end
  -- Stability modifiers: >=75 bonus, <=35 penalty
  local stab = M.get_stability(st, faction_id)
  if stab >= 75 then
    mods.income_mult = mods.income_mult + 0.10
    mods.unrest_delta = mods.unrest_delta - 1
    mods.rebel_mult = mods.rebel_mult - 0.15
  elseif stab <= 35 then
    mods.income_mult = mods.income_mult - 0.15
    mods.unrest_delta = mods.unrest_delta + 2
    mods.rebel_mult = mods.rebel_mult + 0.25
  end
  return mods
end

local function faction_totals(st, faction_id)
  local cities = state.faction_cities(st, faction_id)
  local gold, food, troops = 0, 0, 0
  for _, c in ipairs(cities) do
    gold = gold + (c.gold or 0)
    food = food + (c.food or 0)
    troops = troops + (c.troops or 0)
  end
  return cities, gold, food, troops
end

function M.check_decision(st, faction_id, decision_id)
  if not st or not faction_id then return false, "invalid faction" end
  local dec = DECISION_BY_ID[decision_id]
  if not dec then return false, "알 수 없는 디시전입니다." end
  st.completed_decisions = st.completed_decisions or {}
  local done = st.completed_decisions[faction_id]
  if done and done[decision_id] then
    return false, "이미 시행한 디시전입니다."
  end
  local cond = dec.cond or {}
  local cities, gold, food = faction_totals(st, faction_id)
  local stab = M.get_stability(st, faction_id)
  if cond.min_cities and #cities < cond.min_cities then
    return false, string.format("도시 %d개 이상 필요", cond.min_cities)
  end
  if cond.min_gold and gold < cond.min_gold then
    return false, string.format("자금 %d 이상 필요", cond.min_gold)
  end
  if cond.min_food and food < cond.min_food then
    return false, string.format("식량 %d 이상 필요", cond.min_food)
  end
  if cond.min_stability and stab < cond.min_stability then
    return false, string.format("안정도 %d 이상 필요", cond.min_stability)
  end
  if cond.min_year and (st.year or 190) < cond.min_year then
    return false, string.format("%d년 이후 시행 가능", cond.min_year)
  end
  return true, nil
end

function M.list_available_decisions(st, faction_id)
  local out = {}
  for _, dec in ipairs(pdata.DECISIONS) do
    local ok, reason = M.check_decision(st, faction_id, dec.id)
    out[#out + 1] = { decision = dec, available = ok, reason = reason }
  end
  return out
end

function M.enact_decision(st, faction_id, decision_id)
  local ok, reason = M.check_decision(st, faction_id, decision_id)
  if not ok then
    return false, reason
  end
  local dec = DECISION_BY_ID[decision_id]
  local eff = dec.effect or {}
  local cities = state.faction_cities(st, faction_id)
  local capital = cities[1]

  if capital then
    if eff.gold then
      capital.gold = math.max(0, math.floor((capital.gold or 0) + eff.gold))
    end
    if eff.food then
      capital.food = math.max(0, math.floor((capital.food or 0) + eff.food))
    end
    if eff.troops then
      capital.troops = math.max(0, math.floor((capital.troops or 0) + eff.troops))
    end
  end
  if eff.defense then
    for _, c in ipairs(cities) do
      c.defense = math.floor(clamp((c.defense or 0) + eff.defense, 0, 100))
    end
  end
  if eff.unrest then
    for _, c in ipairs(cities) do
      c.unrest = math.floor(clamp((c.unrest or 0) + eff.unrest, 0, 100))
    end
  end
  if eff.stability then
    M.adjust_stability(st, faction_id, eff.stability)
  end

  st.completed_decisions = st.completed_decisions or {}
  st.completed_decisions[faction_id] = st.completed_decisions[faction_id] or {}
  st.completed_decisions[faction_id][decision_id] = true

  local f = state.get_faction(st, faction_id)
  local msg = string.format("[디시전] %s: '%s' 시행 — %s", f and f.name or faction_id, dec.name, dec.line or "")
  state.log(st, msg)
  return true, { decision = dec, msg = msg, line = dec.line }
end

-- Monthly tick: apply stability drift and policy/stability effects to cities.
function M.tick_turn(st)
  if not st or not st.factions then return end
  M.init(st)
  for _, f in ipairs(state.alive_factions(st)) do
    local mods = M.modifiers(st, f.id)
    if mods.stability_drift ~= 0 then
      M.adjust_stability(st, f.id, mods.stability_drift)
    end
    local cities = state.faction_cities(st, f.id)
    for _, c in ipairs(cities) do
      if mods.unrest_delta ~= 0 then
        c.unrest = math.floor(clamp((c.unrest or 0) + mods.unrest_delta, 0, 100))
      end
      if mods.income_mult ~= 0 then
        local delta_gold = math.floor((c.commerce or 0) * mods.income_mult)
        c.gold = math.max(0, (c.gold or 0) + delta_gold)
      end
      if mods.food_mult ~= 0 then
        local delta_food = math.floor((c.agri or 0) * mods.food_mult * 2)
        c.food = math.max(0, (c.food or 0) + delta_food)
      end
    end
  end
end

return M
