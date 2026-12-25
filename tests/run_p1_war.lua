-- tests/run_p1_war.lua — P1b War Exhaustion, Warscore, and Peace Negotiation tests
package.path = "./?.lua;./?/init.lua;" .. package.path
local pass, fail = 0, 0
local function check(c, n) if c then pass = pass + 1 else fail = fail + 1; io.stderr:write("FAIL: "..n.."\n") end end
local engine = require("engine")
local war = require("engine.war")
local st = engine.new({ player_faction = "shu", seed = 102 })
local ok, w = war.declare(st, "shu", "wei", "conquest")
check(ok and w.active, "war declared")
check(not war.declare(st, "shu", "wei"), "duplicate war rejected")
local sc = war.add_score(st, "shu", "wei", 50)
check(sc == 50, "warscore updated")
check(war.exhaustion(st, "wei") > 0, "loser gained war exhaustion")
local ok_v = war.negotiate_peace(st, "shu", "wei", "vassalize")
check(not ok_v, "vassalize rejected at insufficient score")
local ok_p, res = war.negotiate_peace(st, "shu", "wei", "cede_city")
check(ok_p and res.term == "cede_city", "cede_city accepted with score+WE")
local intr, rem = war.in_truce(st, "shu", "wei")
check(intr and rem == 24, "24-month truce set")
war.tick_turn(st)
local _, rem2 = war.in_truce(st, "shu", "wei")
check(rem2 == 23, "tick_turn decays truce")
print(string.format("ROTTK-1 P1b war tests: %d passed, %d failed", pass, fail))
if fail > 0 then os.exit(1) end
