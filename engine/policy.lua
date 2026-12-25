-- engine/policy.lua — EU4-inspired stability (-3..+3), national policies (max 2), and decisions (P6, v0.122.5)

local state = require("engine.state")

local M = {}

M.MAX_POLICIES = 2

M.POLICIES = {
  {
    id = "legalism",
    name = "법가 통치",
    desc = "세수 +15%, 반란 위험 감소",
    effects = { tax_mult = 0.15, rebel_mult = -0.20 },
  },
  {
    id = "benevolent_rule",
    name = "인정 시정",
    desc = "민심/안정도 회복, 개발 +10%",
    effects = { dev_mult = 0.10, stability_chance = 0.08, unrest_delta = -1 },
  },
  {
    id = "military_reform",
    name = "병제 개혁",
    desc = "징병 효율 +20%, 전투 +10%",
    effects = { recruit_mult = 0.20, battle_bonus = 0.10 },
  },
  {
    id = "mercantile",
    name = "상업 장려",
    desc = "상업 수입 +20%",
    effects = { commerce_mult = 0.20 },
  },
  {
    id = "granary",
    name = "상평창",
    desc = "식량 생산 +20%, 기근 완화",
    effects = { food_mult = 0.20, unrest_delta = -1 },
  },
  {
    id = "espionage",
    name = "첩보망",
    desc = "음모 적발률 상승",
    effects = { plot_detect = 0.25, rebel_mult = -0.15 },
  },
}

M.DECISIONS = {
  {
    id = "hold_festival",
    name = "대연회 개최",
    desc = "금 300 소모 → 안정도 +1",
    cost_gold = 300,
    min_stability = -3,
    max_stability = 2,
  },
  {
    id = "emergency_tax",
    name = "비상 징세",
    desc = "안정도 -1 → 금 600 확보",
    cost_gold = 0,
    min_stability = -2,
  },
  {
    id = "imperial_reform",
    name = "개혁 반포",
    desc = "금 500 소모 (도시 2개+) → 영구 버프 + 안정도 +1",
    cost_gold = 500,
    min_cities = 2,
    one_shot = true,
  },
  {
    id = "relief_grain",
    name = "진휼 방출",
    desc = "식량 400 소모 → 민심/충성 회복",
    cost_food = 400,
  },
}

local POLICY_BY_ID = {}
for _, p in ipairs(M.POLICIES) do POLICY_BY_ID[p.id] = p end

local DECISION_BY_ID = {}
for _, d in ipairs(M.DECISIONS) do DECISION_BY_ID[d.id] = d end

local function clamp(v, lo, hi)
  v = tonumber(v) or lo
  if v ~= v then return lo end
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

function M.init(st)
  if not st then return end
  st.stability = st.stability or {}
  st.active_policies = st.active_policies or {}
  st.enacted_decisions = st.enacted_decisions or {}
  st.reform_buff = st.reform_buff or {}
  for _, f in ipairs(st.factions or {}) do
    if st.stability[f.id] == nil then
      st.stability[f.id] = 0
    end
    if st.active_policies[f.id] == nil then
      st.active_policies[f.id] = {}
    end
    if st.enacted_decisions[f.id] == nil then
      st.enacted_decisions[f.id] = {}
    end
  end
end

function M.get_stability(st, fid)
  if not st or not fid then return 0 end
  st.stability = st.stability or {}
  return math.floor(clamp(st.stability[fid] or 0, -3, 3))
end

function M.adjust_stability(st, fid, delta)
  if not st or not fid then return 0 end
  st.stability = st.stability or {}
  local nv = math.floor(clamp((st.stability[fid] or 0) + (tonumber(delta) or 0), -3, 3))
  st.stability[fid] = nv
  return nv
end

function M.activate_policy(st, fid, pid)
  if not st or not fid then return false, "invalid faction" end
  if not state.get_faction(st, fid) then return false, "존재하지 않는 세력입니다." end
  if #state.faction_cities(st, fid) == 0 then return false, "멸망한 세력입니다." end
  local pol = POLICY_BY_ID[pid]
  if not pol then return false, "존재하지 않는 정책입니다." end
  st.active_policies = st.active_policies or {}
  st.active_policies[fid] = st.active_policies[fid] or {}
  local list = st.active_policies[fid]
  for _, id in ipairs(list) do
    if id == pid then
      return false, "이미 활성화된 정책입니다."
    end
  end
  if #list >= M.MAX_POLICIES then
    return false, string.format("정책은 최대 %d개까지 활성화할 수 있습니다.", M.MAX_POLICIES)
  end
  list[#list + 1] = pid
  local f = state.get_faction(st, fid)
  state.log(st, string.format("[정책] %s: %s 활성화", f and f.name or fid, pol.name))
  return true, pol
end

function M.deactivate_policy(st, fid, pid)
  if not st or not fid then return false end
  st.active_policies = st.active_policies or {}
  local list = st.active_policies[fid] or {}
  for i, id in ipairs(list) do
    if id == pid then
      table.remove(list, i)
      return true
    end
  end
  return false
end

local function faction_totals(st, fid)
  local cities = state.faction_cities(st, fid)
  local gold, food = 0, 0
  for _, c in ipairs(cities) do
    gold = gold + (c.gold or 0)
    food = food + (c.food or 0)
  end
  return cities, gold, food
end

function M.available_decisions(st, fid)
  if not st or not fid then return {} end
  local out = {}
  local cities, gold, food = faction_totals(st, fid)
  local stab = M.get_stability(st, fid)
  st.enacted_decisions = st.enacted_decisions or {}
  local done = st.enacted_decisions[fid] or {}

  for _, d in ipairs(M.DECISIONS) do
    local ok = true
    local reason = nil
    if #cities == 0 then
      ok, reason = false, "멸망한 세력"
    elseif d.one_shot and done[d.id] then
      ok, reason = false, "이미 시행됨"
    elseif d.min_cities and #cities < d.min_cities then
      ok, reason = false, "도시 부족"
    elseif d.cost_gold and gold < d.cost_gold then
      ok, reason = false, "자금 부족"
    elseif d.cost_food and food < d.cost_food then
      ok, reason = false, "식량 부족"
    elseif d.min_stability and stab < d.min_stability then
      ok, reason = false, "안정도 낮음"
    elseif d.max_stability and stab > d.max_stability then
      ok, reason = false, "안정도 이미 최대"
    end
    out[#out + 1] = { decision = d, available = ok, reason = reason }
  end
  return out
end

function M.enact_decision(st, fid, did)
  if not st or not fid or not did then return false, "잘못된 요청입니다." end
  if not state.get_faction(st, fid) then return false, "존재하지 않는 세력입니다." end
  local dec = DECISION_BY_ID[did]
  if not dec then return false, "존재하지 않는 디시전입니다." end
  local avail = M.available_decisions(st, fid)
  local entry = nil
  for _, a in ipairs(avail) do
    if a.decision.id == did then entry = a; break end
  end
  if not entry or not entry.available then
    return false, (entry and entry.reason) or "시행 조건 미충족"
  end

  local cities = state.faction_cities(st, fid)
  local cap = cities[1]
  if did == "hold_festival" then
    if cap then cap.gold = math.max(0, (cap.gold or 0) - 300) end
    M.adjust_stability(st, fid, 1)
  elseif did == "emergency_tax" then
    M.adjust_stability(st, fid, -1)
    if cap then cap.gold = (cap.gold or 0) + 600 end
  elseif did == "imperial_reform" then
    if cap then cap.gold = math.max(0, (cap.gold or 0) - 500) end
    st.reform_buff = st.reform_buff or {}
    st.reform_buff[fid] = true
    M.adjust_stability(st, fid, 1)
  elseif did == "relief_grain" then
    if cap then cap.food = math.max(0, (cap.food or 0) - 400) end
    for _, c in ipairs(cities) do
      c.unrest = math.max(0, (c.unrest or 0) - 10)
    end
    for _, g in ipairs(st.generals or {}) do
      if g.alive ~= false and g.faction_id == fid then
        g.loyalty = math.min(100, (g.loyalty or 70) + 5)
      end
    end
  end

  if dec.one_shot then
    st.enacted_decisions = st.enacted_decisions or {}
    st.enacted_decisions[fid] = st.enacted_decisions[fid] or {}
    st.enacted_decisions[fid][did] = true
  end

  local f = state.get_faction(st, fid)
  state.log(st, string.format("[디시전] %s: %s 시행", f and f.name or fid, dec.name))
  return true, dec
end

function M.modifiers(st, fid)
  local m = {
    tax_mult         = 0,
    commerce_mult    = 0,
    food_mult        = 0,
    dev_mult         = 0,
    recruit_mult     = 0,
    battle_bonus     = 0,
    rebel_mult       = 0,
    plot_detect      = 0,
    unrest_delta     = 0,
    stability_chance = 0,
  }
  if not st or not fid then return m end
  st.active_policies = st.active_policies or {}
  for _, pid in ipairs(st.active_policies[fid] or {}) do
    local pol = POLICY_BY_ID[pid]
    if pol and pol.effects then
      for k, v in pairs(pol.effects) do
        m[k] = (m[k] or 0) + (tonumber(v) or 0)
      end
    end
  end
  if st.reform_buff and st.reform_buff[fid] then
    m.tax_mult = m.tax_mult + 0.10
    m.dev_mult = m.dev_mult + 0.10
  end
  local stab = M.get_stability(st, fid)
  m.tax_mult = m.tax_mult + stab * 0.05
  m.rebel_mult = m.rebel_mult - stab * 0.08
  return m
end

function M.tick_turn(st)
  if not st or not st.factions then return end
  M.init(st)
  local rng = st.rng
  for _, f in ipairs(state.alive_factions(st)) do
    local mods = M.modifiers(st, f.id)
    if rng and mods.stability_chance > 0 and rng:float() < mods.stability_chance then
      M.adjust_stability(st, f.id, 1)
    end
    for _, c in ipairs(state.faction_cities(st, f.id)) do
      if mods.unrest_delta ~= 0 then
        c.unrest = math.floor(clamp((c.unrest or 0) + mods.unrest_delta, 0, 100))
      end
    end
  end
end

return M
