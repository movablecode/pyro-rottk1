-- tests/run_p1_siege.lua — P1e Siege, Occupation, Supply, and Attrition tests
package.path = "./?.lua;./?/init.lua;" .. package.path
local pass, fail = 0, 0
local function check(c, n) if c then pass = pass + 1 else fail = fail + 1; io.stderr:write("FAIL: "..n.."\n") end end
local engine = require("engine")
local siege = require("engine.siege")
local st = engine.new({ player_faction = "shu", seed = 105 })
local target = nil
for _, c in ipairs(st.cities) do
  if c.faction_id ~= "shu" then target = c; break end
end
check(target ~= nil, "found enemy city for siege")
local ok, sg = siege.start(st, target.id, "shu", 5000)
check(ok and sg.progress == 0, "siege started")
siege.set_supply(st, target.id, false)
siege.tick_turn(st)
check(sg.troops < 5000, "unsupplied siege suffers attrition")
siege.set_supply(st, target.id, true)
for _ = 1, 15 do siege.tick_turn(st) end
check(target.faction_id == "shu", "siege captures city when progress hits 100")
print(string.format("ROTTK-1 P1e siege tests: %d passed, %d failed", pass, fail))
if fail > 0 then os.exit(1) end
