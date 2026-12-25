-- engine/commands.lua — Domestic city commands: develop, commerce, agri, recruit

local state = require("engine.state")

local M = {}

local COSTS = {
  develop = { gold = 100 },
  commerce = { gold = 120 },
  agri = { gold = 100 },
  fortify = { gold = 150 },
  recruit = { gold_per_100 = 25, food_per_100 = 20 },
}

M.COSTS = COSTS

local function clamp(v, lo, hi)
  v = tonumber(v) or lo
  if v ~= v then return lo end
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

local function validate_city_actor(st, city_id, general_id, fallback_stat, faction_id)
  if not st or not city_id then
    return nil, nil, "잘못된 요청입니다."
  end
  if st.status ~= "playing" then
    return nil, nil, "게임이 이미 종료되었습니다."
  end
  local city = state.get_city(st, city_id)
  if not city then
    return nil, nil, "존재하지 않는 도시입니다."
  end
  local expected_faction = faction_id or st.player_faction
  if city.faction_id ~= expected_faction then
    return nil, nil, "소유하지 않은 도시에는 명령을 내릴 수 없습니다."
  end
  if city.acted then
    return nil, nil, city.name .. "은(는) 이번 달에 이미 행동했습니다."
  end

  local gen = nil
  if general_id then
    gen = state.get_general(st, general_id)
    if not gen or gen.alive == false or gen.city_id ~= city_id or gen.faction_id ~= city.faction_id then
      return nil, nil, "해당 도시에 소속된 장수가 아닙니다."
    end
  else
    gen = state.best_general(st, city_id, fallback_stat)
  end
  return city, gen, nil
end

-- M30: faction trait bonus (+10% effect on matching stat key)
local function trait_bonus(st, faction_id, key)
  local f = state.get_faction(st, faction_id)
  if f and f.trait_key == key then return 1.10 end
  return 1.0
end

local function gen_stat(gen, key)
  if gen and gen.stats and gen.stats[key] then
    return gen.stats[key]
  end
  return 45 -- 기본 지방관 수치
end

local function gen_label(gen)
  return gen and gen.name or "지방관"
end

-- 개발치 상승: 금 100 소모, 정치력 비례 (기본 3 + floor(pol / 18))
function M.develop(st, city_id, general_id, faction_id)
  local city, gen, err = validate_city_actor(st, city_id, general_id, "pol", faction_id)
  if not city then
    return false, err
  end
  local cost = COSTS.develop.gold
  if city.gold < cost then
    return false, string.format("금이 부족합니다. (필요 %d, 보유 %d)", cost, city.gold)
  end

  local pol = gen_stat(gen, "pol")
  local before = city.dev
  local gain = math.floor((3 + math.floor(pol / 18)) * trait_bonus(st, city.faction_id, "pol"))
  city.gold = math.max(0, city.gold - cost)
  city.dev = clamp(city.dev + gain, 0, 100)
  city.defense = clamp(city.defense + math.floor(gain / 2), 0, 100)
  city.acted = true

  local delta = city.dev - before
  local msg = string.format("%s: %s 개발 실행 (개발 %d→%d, 금 -%d)", city.name, gen_label(gen), before, city.dev, cost)
  state.log(st, msg)
  return true, { cmd = "develop", city_id = city.id, general_id = gen and gen.id, before = before, after = city.dev, delta = delta, cost_gold = cost, msg = msg }
end

-- 상업치 상승: 금 120 소모, 정치력/지력 비례 (기본 3 + floor((pol*0.6 + int*0.4) / 18))
function M.commerce(st, city_id, general_id, faction_id)
  local city, gen, err = validate_city_actor(st, city_id, general_id, "pol", faction_id)
  if not city then
    return false, err
  end
  local cost = COSTS.commerce.gold
  if city.gold < cost then
    return false, string.format("금이 부족합니다. (필요 %d, 보유 %d)", cost, city.gold)
  end

  local eff = gen_stat(gen, "pol") * 0.6 + gen_stat(gen, "int") * 0.4
  local before = city.commerce
  local gain = math.floor((3 + math.floor(eff / 18)) * trait_bonus(st, city.faction_id, "commerce"))
  city.gold = math.max(0, city.gold - cost)
  city.commerce = clamp(city.commerce + gain, 0, 100)
  city.acted = true

  local delta = city.commerce - before
  local msg = string.format("%s: %s 상업 투자 (상업 %d→%d, 금 -%d)", city.name, gen_label(gen), before, city.commerce, cost)
  state.log(st, msg)
  return true, { cmd = "commerce", city_id = city.id, general_id = gen and gen.id, before = before, after = city.commerce, delta = delta, cost_gold = cost, msg = msg }
end

-- 농업치 상승: 금 100 소모, 정치력 비례 (기본 3 + floor(pol / 17))
function M.agri(st, city_id, general_id, faction_id)
  local city, gen, err = validate_city_actor(st, city_id, general_id, "pol", faction_id)
  if not city then
    return false, err
  end
  local cost = COSTS.agri.gold
  if city.gold < cost then
    return false, string.format("금이 부족합니다. (필요 %d, 보유 %d)", cost, city.gold)
  end

  local pol = gen_stat(gen, "pol")
  local before = city.agri
  local gain = 3 + math.floor(pol / 17)
  city.gold = math.max(0, city.gold - cost)
  city.agri = clamp(city.agri + gain, 0, 100)
  city.acted = true

  local delta = city.agri - before
  local msg = string.format("%s: %s 농업 장려 (농업 %d→%d, 금 -%d)", city.name, gen_label(gen), before, city.agri, cost)
  state.log(st, msg)
  return true, { cmd = "agri", city_id = city.id, general_id = gen and gen.id, before = before, after = city.agri, delta = delta, cost_gold = cost, msg = msg }
end

-- 징병: 금·식량 소모, 매력/통솔 비례 보너스, 인구 상한 가드
function M.recruit(st, city_id, general_id, amount, faction_id)
  local city, gen, err = validate_city_actor(st, city_id, general_id, "cha", faction_id)
  if not city then
    return false, err
  end

  local req = math.floor(tonumber(amount) or 500)
  if req < 100 then
    return false, "최소 100명 이상 징병해야 합니다."
  end

  -- 인구 상한: 현재 병력과 징병 요청 합이 인구의 60%를 넘지 않음
  -- M39: city tier (규모) raises the troop cap: dev>=80 -> x1.15, dev>=60 -> x1.05
  local tier_mult = 1.0
  if (city.dev or 0) >= 80 then tier_mult = 1.15
  elseif (city.dev or 0) >= 60 then tier_mult = 1.05 end
  local troop_cap = math.floor(city.pop * 0.6 * tier_mult)
  if city.troops >= troop_cap then
    return false, "인구 대비 징병 한도에 도달했습니다."
  end
  if city.troops + req > troop_cap then
    req = troop_cap - city.troops
  end
  if req < 100 then
    return false, "인구가 부족해 징병할 수 없습니다."
  end

  local cost_gold = math.ceil((req / 100) * COSTS.recruit.gold_per_100)
  local cost_food = math.ceil((req / 100) * COSTS.recruit.food_per_100)
  if city.gold < cost_gold then
    return false, string.format("금이 부족합니다. (필요 %d, 보유 %d)", cost_gold, city.gold)
  end
  if city.food < cost_food then
    return false, string.format("식량이 부족합니다. (필요 %d, 보유 %d)", cost_food, city.food)
  end

  local eff = gen_stat(gen, "cha") * 0.6 + gen_stat(gen, "ldr") * 0.4
  local bonus_rate = 0.8 + (eff / 125) -- ~0.8..1.6
  local gained = math.floor(req * bonus_rate)
  if city.troops + gained > troop_cap then
    gained = troop_cap - city.troops
  end

  local before = city.troops
  city.gold = math.max(0, city.gold - cost_gold)
  city.food = math.max(0, city.food - cost_food)
  city.troops = math.max(0, city.troops + gained)
  city.pop = math.max(0, city.pop - gained)
  city.acted = true

  local msg = string.format("%s: %s 징병 %d명 (병력 %d→%d, 금 -%d, 식량 -%d)", city.name, gen_label(gen), gained, before, city.troops, cost_gold, cost_food)
  state.log(st, msg)
  return true, {
    cmd = "recruit",
    city_id = city.id,
    general_id = gen and gen.id,
    requested = req,
    gained = gained,
    before = before,
    after = city.troops,
    cost_gold = cost_gold,
    cost_food = cost_food,
    msg = msg,
  }
end

-- M115: fortify — spend gold to raise city defense (max 100).
function M.fortify(st, city_id, general_id, faction_id)
  local city, gen, err = validate_city_actor(st, city_id, general_id, "ldr", faction_id)
  if not city then return false, err end
  local cost = COSTS.fortify.gold
  if city.gold < cost then
    return false, string.format("금이 부족합니다. (필요 %d, 보유 %d)", cost, city.gold)
  end
  local ldr = gen_stat(gen, "ldr")
  local gain = 2 + math.floor(ldr / 25)
  local before = city.defense
  city.gold = city.gold - cost
  city.defense = clamp(city.defense + gain, 0, 100)
  city.acted = true
  local msg = string.format("%s: %s 성 보수 (성 %d→%d, 금 -%d)", city.name, gen_label(gen), before, city.defense, cost)
  state.log(st, msg)
  return true, { cmd = "fortify", city_id = city.id, before = before, after = city.defense,
    delta = city.defense - before, cost_gold = cost, msg = msg }
end

return M
