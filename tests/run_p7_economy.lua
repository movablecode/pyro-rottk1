-- tests/run_p7_economy.lua — P7 (v0.122.6) Victoria regional economy tests
package.path = "./?/init.lua;./?.lua;" .. package.path

local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then
    pass = pass + 1
  else
    fail = fail + 1
    io.stderr:write("FAIL: " .. name .. (detail and (" — " .. tostring(detail)) or "") .. "\n")
  end
end

local engine = require("engine")
local eco = require("engine.economy")
local goods = require("data.goods")

check("engine.economy exposed", engine.economy == eco)
check("engine.goods exposed", engine.goods == goods)

local st = engine.new({ player_faction = "shu", seed = 7070 })
local c01 = engine.state.get_city(st, "c01")

-- 1. Init fields & strata normalized
check("infra initialized", type(c01.infra) == "table" and c01.infra.road == 1 and c01.infra.market == 1)
check("specialty assigned", type(c01.specialty) == "string" and goods.GOODS[c01.specialty] ~= nil, tostring(c01.specialty))
local sum = c01.strata.farmers + c01.strata.merchants + c01.strata.soldiers
check("strata normalized to 1.0", math.abs(sum - 1.0) < 0.001, tostring(sum))

-- 2. Infrastructure construction
c01.gold = 1000
local ok_inf, inf = eco.build_infra(st, "c01", "market")
check("build market infra ok", ok_inf == true and c01.infra.market == 2 and inf.level == 2)
local ok_bad = eco.build_infra(st, "c01", "spaceship")
check("reject unknown infra", ok_bad == false)

-- 3. Trade income increases with road/market upgrade
local trade_before = eco.calc_trade_income(st, c01)
c01.infra.road = 4
local trade_after = eco.calc_trade_income(st, c01)
check("trade income positive & rises with road", trade_before > 0 and trade_after > trade_before,
  trade_before .. " -> " .. trade_after)

-- 4. Tax rate effects on unrest & pop growth
eco.set_tax_rate(st, "c01", 0.30)
c01.unrest = 10
local pop_hi_before = c01.pop
eco.tick_turn(st)
check("high tax raises unrest", c01.unrest > 10, tostring(c01.unrest))
local growth_hi = c01.pop - pop_hi_before

eco.set_tax_rate(st, "c01", 0.05)
local u_before = c01.unrest
local pop_lo_before = c01.pop
eco.tick_turn(st)
check("low tax reduces unrest", c01.unrest < u_before, tostring(c01.unrest))
local growth_lo = c01.pop - pop_lo_before
check("low tax gives stronger pop growth than high tax", growth_lo > growth_hi, growth_lo .. " vs " .. growth_hi)

-- 5. Save/load roundtrip preserves economy fields
local dump = engine.save.dumps(st)
local loaded, lerr = engine.save.loads(dump)
check("save/load ok", loaded ~= nil, tostring(lerr))
local lc01 = engine.state.get_city(loaded, "c01")
check("loaded infra preserved", lc01.infra.market == 2 and lc01.infra.road == 4)
check("loaded specialty preserved", lc01.specialty == c01.specialty)
check("loaded market_prices preserved", loaded.market_prices.rice == st.market_prices.rice)

-- 6. Backward compatibility: end_turn runs cleanly
local ok_turn = engine.end_turn(st)
check("end_turn with economy ok", ok_turn == true)

print(string.format("ROTTK-1 P7 economy tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
