-- engine/economy.lua — Victoria-inspired regional economy: infrastructure, pops/strata, tax, specialties, market prices (P7, v0.122.6)

local state = require("engine.state")
local goods_data = require("data.goods")

local M = {}

local function clamp(v, lo, hi)
  v = tonumber(v) or lo
  if v ~= v then return lo end
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

local function normalize_strata(s)
  local f = math.max(0.05, tonumber(s.farmers) or 0.65)
  local m = math.max(0.05, tonumber(s.merchants) or 0.20)
  local sol = math.max(0.05, tonumber(s.soldiers) or 0.15)
  local sum = f + m + sol
  s.farmers = f / sum
  s.merchants = m / sum
  s.soldiers = sol / sum
  return s
end

function M.init(st)
  if not st or not st.cities then return end
  st.market_prices = st.market_prices or {}
  for gid, g in pairs(goods_data.GOODS) do
    if st.market_prices[gid] == nil then
      st.market_prices[gid] = g.base_price
    end
  end

  for _, c in ipairs(st.cities) do
    c.infra = c.infra or { road = 1, irrigation = 1, market = 1, academy = 1 }
    for kind in pairs(goods_data.INFRA_TYPES) do
      if c.infra[kind] == nil then c.infra[kind] = 1 end
    end
    c.tax_rate = clamp(c.tax_rate ~= nil and c.tax_rate or 0.10, 0.02, 0.35)
    c.specialty = c.specialty or goods_data.REGION_GOOD[c.region] or "rice"
    c.strata = c.strata or { farmers = 0.65, merchants = 0.20, soldiers = 0.15 }
    normalize_strata(c.strata)
  end
end

function M.set_tax_rate(st, city_id, rate)
  if not st or not city_id then return false, "잘못된 요청입니다." end
  local city = state.get_city(st, city_id)
  if not city then return false, "존재하지 않는 도시입니다." end
  city.tax_rate = clamp(rate, 0.02, 0.35)
  return true, city.tax_rate
end

function M.build_infra(st, city_id, kind)
  if not st or not city_id or not kind then return false, "잘못된 요청입니다." end
  local spec = goods_data.INFRA_TYPES[kind]
  if not spec then return false, "알 수 없는 인프라입니다." end
  local city = state.get_city(st, city_id)
  if not city then return false, "존재하지 않는 도시입니다." end
  M.init(st)
  local lv = city.infra[kind] or 1
  if lv >= spec.max_level then
    return false, string.format("%s은(는) 이미 최고 레벨(%d)입니다.", spec.name, spec.max_level)
  end
  local cost = spec.base_cost * lv
  if (city.gold or 0) < cost then
    return false, string.format("금이 부족합니다. (필요 %d, 보유 %d)", cost, city.gold or 0)
  end
  city.gold = city.gold - cost
  city.infra[kind] = lv + 1
  state.log(st, string.format("[인프라] %s: %s Lv.%d→Lv.%d (금 -%d)", city.name, spec.name, lv, lv + 1, cost))
  return true, { kind = kind, level = lv + 1, cost = cost }
end

-- Compute neighbor trade bonus income for a city.
function M.calc_trade_income(st, city)
  if not city or not city.faction_id then return 0 end
  M.init(st)
  local price = (st.market_prices and st.market_prices[city.specialty]) or 10
  local road_lv = city.infra.road or 1
  local market_lv = city.infra.market or 1
  local unique_partners = 0
  for _, nid in ipairs(city.neighbors or {}) do
    local nc = state.get_city(st, nid)
    if nc and nc.faction_id and nc.specialty ~= city.specialty then
      unique_partners = unique_partners + 1
    end
  end
  local base = price * (1.2 + road_lv * 0.4 + market_lv * 0.5)
  local bonus = unique_partners * (price * 0.8)
  return math.floor(base + bonus)
end

-- Deterministic seasonal market price update.
function M.update_prices(st)
  if not st then return end
  M.init(st)
  local month = st.month or 1
  local season_wave = math.sin((month / 12) * math.pi * 2)
  for gid, g in pairs(goods_data.GOODS) do
    local mult = 1.0
    if gid == "rice" then
      -- Cheaper after autumn harvest (Sep-Oct), pricier in late winter/spring
      mult = 1.0 + season_wave * 0.20
    elseif gid == "silk" then
      mult = 1.0 - season_wave * 0.12
    elseif gid == "salt" then
      mult = 1.0 + math.cos((month / 6) * math.pi) * 0.10
    elseif gid == "iron" then
      mult = 1.0 + math.sin((month / 4) * math.pi) * 0.12
    elseif gid == "horse" then
      mult = 1.0 + math.cos((month / 12) * math.pi * 2) * 0.15
    end
    st.market_prices[gid] = math.max(5, math.floor(g.base_price * mult + 0.5))
  end
end

-- Monthly economic tick: market prices, tax revenue vs unrest, strata drift, trade bonus, migration.
function M.tick_turn(st)
  if not st or not st.cities then return 0 end
  M.init(st)
  M.update_prices(st)
  local total_trade = 0

  local okid, ideas = pcall(require, "engine.ideas")
  local has_ideas = okid and type(ideas) == "table" and type(ideas.modifiers) == "function"

  for _, c in ipairs(st.cities) do
    if c.faction_id then
      local imods = nil
      if has_ideas then
        local oki, m = pcall(ideas.modifiers, st, c.faction_id)
        if oki and type(m) == "table" then imods = m end
      end
      local tax_mult = (imods and tonumber(imods.tax_mult)) or 0
      local growth_mult = (imods and tonumber(imods.growth_mult)) or 0
      local order_bonus = (imods and tonumber(imods.order_bonus)) or 0

      local tax = c.tax_rate or 0.10
      local tax_gold = math.floor(((c.pop or 0) / 120) * tax * (1 + (c.infra.market or 1) * 0.1) * (1 + tax_mult))
      c.gold = (c.gold or 0) + tax_gold

      -- High tax increases unrest; low tax calms population
      if tax >= 0.18 then
        c.unrest = math.floor(clamp((c.unrest or 0) + 3, 0, 100))
      elseif tax <= 0.08 then
        c.unrest = math.floor(clamp((c.unrest or 0) - 2, 0, 100))
      end

      -- Academy softens unrest gently
      if (c.infra.academy or 1) >= 2 then
        c.unrest = math.floor(clamp((c.unrest or 0) - 1, 0, 100))
      end

      -- P27: Faction idea order bonus reduces unrest gently
      if order_bonus > 0 then
        local calm = math.max(1, math.floor(order_bonus / 5))
        c.unrest = math.floor(clamp((c.unrest or 0) - calm, 0, 100))
      end

      -- Trade income
      local trade_in = M.calc_trade_income(st, c)
      c.gold = (c.gold or 0) + trade_in
      total_trade = total_trade + trade_in

      -- Strata drift: higher market/road shifts pops slightly toward merchants; high food toward farmers
      local s = c.strata
      s.merchants = s.merchants + (c.infra.market or 1) * 0.002
      s.farmers = s.farmers + (c.infra.irrigation or 1) * 0.001
      if (c.troops or 0) > (c.pop or 1) * 0.35 then
        s.soldiers = s.soldiers + 0.003
      end
      normalize_strata(s)

      -- Population migration / growth based on tax & irrigation
      local growth = math.floor((c.infra.irrigation or 1) * 40 + (0.14 - tax) * 1200)
      if growth > 0 and growth_mult ~= 0 then
        growth = math.floor(growth * (1 + growth_mult))
      end
      c.pop = math.max(5000, (c.pop or 20000) + growth)
    end
  end
  return total_trade
end

return M
