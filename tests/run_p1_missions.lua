-- tests/run_p1_missions.lua — P1d Missions and Decision Chains tests
package.path = "./?.lua;./?/init.lua;" .. package.path
local pass, fail = 0, 0
local function check(c, n) if c then pass = pass + 1 else fail = fail + 1; io.stderr:write("FAIL: "..n.."\n") end end
local engine = require("engine")
local mis = require("engine.missions")
local st = engine.new({ player_faction = "shu", seed = 104 })
-- Ensure player owns >=2 cities for chain test
if #st.cities >= 2 then
  st.cities[1].faction_id = "shu"
  st.cities[2].faction_id = "shu"
  st.cities[1].gold = 2000
end
local lst = mis.list(st, "shu")
check(#lst == 4, "4 mission chains defined")
local ok_early = mis.claim(st, "shu", "war_chest")
check(not ok_early, "prereq enforced for war_chest")
local ok1 = mis.claim(st, "shu", "secure_base")
check(ok1, "secure_base claimed")
local ok2 = mis.claim(st, "shu", "war_chest")
check(ok2, "war_chest unlocked and claimed after prereq")
check(not mis.claim(st, "shu", "secure_base"), "duplicate claim rejected")
print(string.format("ROTTK-1 P1d missions tests: %d passed, %d failed", pass, fail))
if fail > 0 then os.exit(1) end
