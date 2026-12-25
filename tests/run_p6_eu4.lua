-- tests/run_p6_eu4.lua — P6 (v0.122.5) EU4 policy (-3..+3 stability, max 2 policies, 4 decisions) tests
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
local policy = require("engine.policy")

check("engine.policy exposed", engine.policy == policy)
check("POLICIES >= 6", #policy.POLICIES >= 6, tostring(#policy.POLICIES))
check("DECISIONS >= 4", #policy.DECISIONS >= 4, tostring(#policy.DECISIONS))

local st = engine.new({ player_faction = "shu", seed = 2026 })
check("initial stability == 0", policy.get_stability(st, "shu") == 0)

-- 1. Stability clamping -3..+3
check("clamp upper +3", policy.adjust_stability(st, "shu", 99) == 3)
check("clamp lower -3", policy.adjust_stability(st, "shu", -99) == -3)
policy.adjust_stability(st, "shu", 3) -- back to 0

-- 2. Policy cap (max 2), duplicate & unknown rejection
check("activate legalism ok", policy.activate_policy(st, "shu", "legalism") == true)
check("duplicate rejected", policy.activate_policy(st, "shu", "legalism") == false)
check("unknown rejected", policy.activate_policy(st, "shu", "nope") == false)
check("activate mercantile ok", policy.activate_policy(st, "shu", "mercantile") == true)
check("3rd policy blocked by MAX_POLICIES=2", policy.activate_policy(st, "shu", "granary") == false)

local m = policy.modifiers(st, "shu")
check("legalism tax_mult > 0", m.tax_mult > 0)
check("mercantile commerce_mult > 0", m.commerce_mult > 0)

check("deactivate legalism ok", policy.deactivate_policy(st, "shu", "legalism") == true)
check("can activate granary after deactivate", policy.activate_policy(st, "shu", "granary") == true)

-- 3. Decisions (all 4)
local c01 = engine.state.get_city(st, "c01")
c01.gold = 2000
c01.food = 2000
c01.unrest = 30
check("hold_festival ok (+1 stab)", policy.enact_decision(st, "shu", "hold_festival") == true and policy.get_stability(st, "shu") == 1)
local g_before = c01.gold
check("emergency_tax ok (-1 stab, +600 gold)", policy.enact_decision(st, "shu", "emergency_tax") == true and policy.get_stability(st, "shu") == 0 and c01.gold == g_before + 600)
check("imperial_reform ok (one shot)", policy.enact_decision(st, "shu", "imperial_reform") == true and st.reform_buff.shu == true)
check("imperial_reform cannot repeat", policy.enact_decision(st, "shu", "imperial_reform") == false)
local u_before = c01.unrest
check("relief_grain ok", policy.enact_decision(st, "shu", "relief_grain") == true and c01.unrest < u_before)

-- 4. Deterministic tick_turn
local st_a = engine.new({ seed = 5555 })
local st_b = engine.new({ seed = 5555 })
policy.activate_policy(st_a, "shu", "benevolent_rule")
policy.activate_policy(st_b, "shu", "benevolent_rule")
for _ = 1, 10 do
  policy.tick_turn(st_a)
  policy.tick_turn(st_b)
end
check("tick_turn deterministic", policy.get_stability(st_a, "shu") == policy.get_stability(st_b, "shu"))

print(string.format("ROTTK-1 P6 EU4 tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
