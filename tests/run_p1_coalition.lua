-- tests/run_p1_coalition.lua — P1c Coalitions and Aggressive Expansion tests
package.path = "./?.lua;./?/init.lua;" .. package.path
local pass, fail = 0, 0
local function check(c, n) if c then pass = pass + 1 else fail = fail + 1; io.stderr:write("FAIL: "..n.."\n") end end
local engine = require("engine")
local coal = require("engine.coalition")
local st = engine.new({ player_faction = "shu", seed = 103 })
local joined = coal.add_ae(st, "shu", 80, { neighbors = { wei = true, wu = true } })
check(#joined >= 2, "neighbors join coalition above AE 50")
check(coal.is_active(st, "shu"), "coalition active with >=2 members")
check(coal.get_ae(st, "shu", "wei") >= 50, "wei AE recorded")
for _ = 1, 60 do coal.tick_turn(st) end
check(not coal.is_active(st, "shu"), "coalition dissolves as AE decays")
print(string.format("ROTTK-1 P1c coalition tests: %d passed, %d failed", pass, fail))
if fail > 0 then os.exit(1) end
