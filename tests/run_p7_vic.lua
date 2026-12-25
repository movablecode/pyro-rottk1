-- tests/run_p7_vic.lua — P7 (v0.122.6) Victoria regional economy tests
package.path = "./?/init.lua;./?.lua;" .. package.path

local engine = require("engine")
local eco = require("engine.economy")
local goods = require("data.goods")

local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then
    pass = pass + 1
  else
    fail = fail + 1
    io.stderr:write("FAIL: " .. name .. (detail and (" — " .. tostring(detail)) or "") .. "\n")
  end
end

local st = engine.new({ scenario = "s190", seed = 707 })
check("economy module exposed", engine.economy ~= nil and engine.goods ~= nil)
check("market prices initialized", type(st.market_prices) == "table" and st.market_prices.rice ~= nil)

for _, c in ipairs(st.cities) do
  check("city specialty valid " .. c.id, goods.GOODS[c.specialty] ~= nil, tostring(c.specialty))
  check("city infra initialized " .. c.id, type(c.infra) == "table" and c.infra.road == 1 and c.infra.market == 1)
  local s = c.strata
  local sum = (s.farmers or 0) + (s.merchants or 0) + (s.soldiers or 0)
  check("city strata normalized " .. c.id, math.abs(sum - 1.0) < 1e-6, tostring(sum))
end

-- Tax rate clamping
local c1 = st.cities[1]
local ok_t1, v1 = eco.set_tax_rate(st, c1.id, 0.99)
check("tax clamps high", ok_t1 and math.abs(v1 - 0.35) < 1e-6, tostring(v1))
local ok_t2, v2 = eco.set_tax_rate(st, c1.id, 0.001)
check("tax clamps low", ok_t2 and math.abs(v2 - 0.02) < 1e-6, tostring(v2))
eco.set_tax_rate(st, c1.id, 0.12)

-- Infrastructure build
c1.gold = 1000
local g_before = c1.gold
local ok_b, res_b = eco.build_infra(st, c1.id, "road")
check("build_infra road succeeds", ok_b and res_b.level == 2 and c1.gold < g_before)
local ok_bad = eco.build_infra(st, c1.id, "nonexistent")
check("build_infra rejects invalid kind", ok_bad == false)

-- Trade income positive
local ti = eco.calc_trade_income(st, c1)
check("trade income positive", ti > 0, tostring(ti))

-- Seasonal market price updates
local rice_jan = st.market_prices.rice
st.month = 3
eco.update_prices(st)
local rice_mar = st.market_prices.rice
st.month = 9
eco.update_prices(st)
local rice_sep = st.market_prices.rice
check("rice price seasonal variation", rice_mar >= rice_sep and rice_jan > 0,
  string.format("jan=%d mar=%d sep=%d", rice_jan, rice_mar, rice_sep))

-- Turn tick & determinism
local st_a = engine.new({ scenario = "s208", seed = 777 })
local st_b = engine.new({ scenario = "s208", seed = 777 })
for _ = 1, 3 do
  engine.end_turn(st_a)
  engine.end_turn(st_b)
end
check("economy deterministic after 3 turns",
  st_a.cities[1].gold == st_b.cities[1].gold and st_a.market_prices.silk == st_b.market_prices.silk)

print(string.format("ROTTK-1 P7 Victoria tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
