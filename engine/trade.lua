-- engine/trade.lua — M38: regional specialty trade.
--
-- Each region has a specialty good. A city with high commerce that also
-- trades (via the trade command) earns extra gold; trade route bonuses apply
-- when a faction owns two cities of different regions.

local state = require("engine.state")

local M = {}

M.GOODS = {
  익주 = { name = "촉직물", value = 120 },
  관중 = { name = "서량마", value = 150 },
  사예 = { name = "낙양도자기", value = 140 },
  예주 = { name = "허창곡물", value = 100 },
  연주 = { name = "연주견", value = 110 },
  기주 = { name = "기주철", value = 130 },
  서주 = { name = "서주소금", value = 125 },
  형주 = { name = "형주칠기", value = 115 },
  강동 = { name = "강동차", value = 135 },
  서량 = { name = "서량말", value = 155 },
}

local function clamp(v, lo, hi)
  v = tonumber(v) or lo
  if v ~= v then return lo end
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

function M.good_of(city)
  if not city or not city.region then return nil end
  return M.GOODS[city.region]
end

-- Trade command: gold + trade value scaled by commerce; costs the city's action.
function M.trade(st, city_id, faction_id)
  if not st or not city_id then return false, "잘못된 요청입니다." end
  local city = state.get_city(st, city_id)
  if not city then return false, "도시가 없습니다." end
  if not city.faction_id then return false, "무주지에서는 교역할 수 없습니다." end
  if faction_id and city.faction_id ~= faction_id then
    return false, "소유하지 않은 도시입니다."
  end
  if city.acted then return false, city.name .. "은(는) 이번 달에 이미 행동했습니다." end
  local good = M.good_of(city)
  if not good then return false, "이 지역에는 특산품이 없습니다." end
  local gain = math.floor(good.value * (0.5 + city.commerce / 100))
  city.gold = city.gold + gain
  city.acted = true
  state.log(st, string.format("%s: %s 교역 (금 +%d)", city.name, good.name, gain))
  return true, { city_id = city.id, good = good.name, gold = gain,
    msg = string.format("%s 교역 — 금 +%d", good.name, gain) }
end

-- Monthly trade bonus: owning 2+ different regions gives a small gold bonus.
function M.tick(st)
  if not st or not st.factions then return end
  for _, f in ipairs(st.factions) do
    local regions = {}
    local n = 0
    for _, c in ipairs(state.faction_cities(st, f.id)) do
      if c.region and not regions[c.region] then
        regions[c.region] = true
        n = n + 1
      end
    end
    if n >= 1 then
      for _, c in ipairs(state.faction_cities(st, f.id)) do
        c.gold = c.gold + math.floor(n * 2)
      end
    end
  end
end

return M
