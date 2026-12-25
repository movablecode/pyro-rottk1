-- engine/domain.lua — M5: deeper domain management (Paradox-style layers).
--
-- Adds per-city tax rate, food policy, population growth curve, unrest, and
-- per-faction court offices (advisor appointments) that grant bonuses.

local state = require("engine.state")

local M = {}

M.TAX_MIN = 0
M.TAX_MAX = 50          -- percent
M.FOOD_POLICY = { "normal", "hoard", "distribute" }

local function clamp(v, lo, hi)
  v = tonumber(v) or lo
  if v ~= v then return lo end
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

function M.init(st)
  if not st or not st.cities then return end
  for _, c in ipairs(st.cities) do
    c.tax = c.tax or 20
    c.food_policy = c.food_policy or "normal"
    c.unrest = c.unrest or 0
  end
  st.court = st.court or {}
end

-- M47: pacify — spend gold to lower unrest (costs the city's action).
function M.pacify(st, city_id, faction_id)
  if not st or not city_id then return false, "잘못된 요청입니다." end
  local c = state.get_city(st, city_id)
  if not c then return false, "도시가 없습니다." end
  if faction_id and c.faction_id ~= faction_id then return false, "소유하지 않은 도시입니다." end
  if c.acted then return false, c.name .. "은(는) 이번 달에 이미 행동했습니다." end
  local cost = 80
  if c.gold < cost then return false, string.format("금이 부족합니다. (필요 %d)", cost) end
  local g = state.best_general(st, city_id, "cha")
  local cha = g and g.stats and g.stats.cha or 50
  local drop = 8 + math.floor(cha / 10)
  c.gold = c.gold - cost
  c.unrest = clamp((c.unrest or 0) - drop, 0, 100)
  c.acted = true
  state.log(st, string.format("%s: 치안 강화 (민심 -%d, 금 -%d)", c.name, drop, cost))
  return true, string.format("치안 강화 — 민심 -%d", drop)
end

function M.set_tax(st, city_id, rate)
  if not st or not city_id then return false, "잘못된 요청입니다." end
  local c = state.get_city(st, city_id)
  if not c then return false, "도시가 없습니다." end
  rate = math.floor(tonumber(rate) or 20)
  c.tax = clamp(rate, M.TAX_MIN, M.TAX_MAX)
  return true, string.format("%s 세율 %d%%", c.name, c.tax)
end

function M.set_food_policy(st, city_id, policy)
  if not st or not city_id then return false, "잘못된 요청입니다." end
  local c = state.get_city(st, city_id)
  if not c then return false, "도시가 없습니다." end
  for _, p in ipairs(M.FOOD_POLICY) do
    if p == policy then
      c.food_policy = policy
      return true, string.format("%s 식량정책 %s", c.name, policy)
    end
  end
  return false, "알 수 없는 정책입니다."
end

-- Monthly domain tick: tax income, unrest drift, population curve.
-- Called from turn.lua after the base settlement.
function M.tick(st)
  if not st or not st.cities then return end
  for _, c in ipairs(st.cities) do
    if c.faction_id then
      -- tax income scales with commerce and tax rate; high tax raises unrest
      local base = math.floor(c.commerce * 2 + c.pop / 400)
      local tax_gain = math.floor(base * (c.tax or 20) / 20)
      c.gold = c.gold + tax_gain
      if (c.tax or 20) > 30 then
        c.unrest = clamp((c.unrest or 0) + 1, 0, 100)
      elseif (c.tax or 20) < 15 then
        c.unrest = clamp((c.unrest or 0) - 1, 0, 100)
      end
      -- food policy effects
      if c.food_policy == "hoard" then
        c.food = c.food + math.floor(c.agri * 2)
        c.unrest = clamp((c.unrest or 0) + 1, 0, 100)
      elseif c.food_policy == "distribute" then
        c.food = math.max(0, c.food - math.floor(c.agri * 2))
        c.unrest = clamp((c.unrest or 0) - 2, 0, 100)
      end
      -- unrest reduces population growth and can cause revolt
      if (c.unrest or 0) > 70 then
        c.pop = math.max(1000, math.floor(c.pop * 0.98))
        if st.rng:float() < 0.02 then
          c.troops = math.max(0, math.floor(c.troops * 0.95))
          state.log(st, string.format("%s: 민심 불안으로 병력 이탈", c.name))
        end
        -- M51: severe unrest can break the city away (revolt -> unowned)
        if (c.unrest or 0) >= 90 and st.rng:float() < 0.05 then
          local old = c.faction_id
          c.faction_id = nil
          c.troops = math.max(0, math.floor(c.troops * 0.5))
          c.unrest = 40
          state.log(st, string.format("%s 반란! %s 세력이 도시를 잃었다", c.name, tostring(old)))
        end
      end
      -- population curve: grows with dev, capped by food
      local growth = math.floor((c.dev or 0) * 2 + 50)
      if c.food > c.troops * 0.5 then
        c.pop = c.pop + growth
      end
    end
  end
end

-- Court offices: appoint a general to a role for a faction-wide bonus.
M.OFFICES = {
  { key = "chancellor", name = "승상", stat = "pol", bonus = 0.10 },
  { key = "marshal", name = "대장군", stat = "ldr", bonus = 0.08 },
  { key = "strategist", name = "군사", stat = "int", bonus = 0.08 },
}

function M.appoint(st, faction_id, office_key, general_id)
  if not st or not faction_id or not general_id then return false, "잘못된 요청입니다." end
  local g = state.get_general(st, general_id)
  if not g or g.alive == false then return false, "인물이 없습니다." end
  if g.faction_id ~= faction_id then return false, "소속 인물이 아닙니다." end
  for _, o in ipairs(M.OFFICES) do
    if o.key == office_key then
      st.court = st.court or {}
      st.court[faction_id] = st.court[faction_id] or {}
      st.court[faction_id][office_key] = general_id
      return true, string.format("%s 임명: %s", o.name, g.name)
    end
  end
  return false, "알 수 없는 직위입니다."
end

function M.office_bonus(st, faction_id, stat_key)
  local bonus = 0
  local court = (st.court or {})[faction_id]
  if not court then return 0 end
  for _, o in ipairs(M.OFFICES) do
    if o.stat == stat_key and court[o.key] then
      bonus = bonus + o.bonus
    end
  end
  return bonus
end

return M
