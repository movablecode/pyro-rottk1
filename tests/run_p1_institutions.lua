-- tests/run_p1_institutions.lua — P1f Institutions and Tech Spread tests
package.path = "./?.lua;./?/init.lua;" .. package.path
local pass, fail = 0, 0
local function check(c, n) if c then pass = pass + 1 else fail = fail + 1; io.stderr:write("FAIL: "..n.."\n") end end
local engine = require("engine")
local inst = require("engine.institutions")
local st = engine.new({ player_faction = "shu", seed = 106 })
st.year = 225
for _, c in ipairs(st.cities) do
  if c.faction_id == "shu" then c.gold = 2000; break end
end
local lst = inst.list(st, "shu")
check(#lst == 4, "4 institutions defined")
for _ = 1, 30 do inst.tick_turn(st) end
local ok_e = inst.embrace(st, "shu", "paper_bureaucracy")
check(ok_e, "institution embraced once spread reaches 100%")
local mods = inst.modifiers(st, "shu")
check(mods.order >= 0.08, "embraced institution grants order modifier")
print(string.format("ROTTK-1 P1f institutions tests: %d passed, %d failed", pass, fail))
if fail > 0 then os.exit(1) end
