-- tests/run_p1_estates.lua — P1a Estates / Court Factions tests
package.path = "./?.lua;./?/init.lua;" .. package.path

local pass, fail = 0, 0
local function check(cond, name)
  if cond then pass = pass + 1 else fail = fail + 1; io.stderr:write("FAIL: " .. tostring(name) .. "\n") end
end

local engine = require("engine")
local estates = require("engine.estates")

local st = engine.new({ player_faction = "shu", seed = 101 })
local list = estates.list(st, "shu")
check(#list == 4, "4 court estates initialized")

local lit = estates.get(st, "shu", "literati")
check(lit and lit.loyalty == 55 and lit.influence == 30, "literati defaults")

local ok, res = estates.grant_privilege(st, "shu", "literati", "exam_reform")
check(ok and res.loyalty == 65 and res.influence == 40, "grant_privilege raises loyalty & influence")

local ok_dup = estates.grant_privilege(st, "shu", "literati", "exam_reform")
check(not ok_dup, "duplicate privilege rejected")

local mods = estates.modifiers(st, "shu")
check(mods.order > 0.05, "exam_reform contributes order modifier")

-- Crisis detection
estates.adjust(st, "shu", "military", -30, 55)
local mil = estates.get(st, "shu", "military")
check(mil.crisis == true, "high influence + low loyalty triggers crisis")

local crises = estates.tick_turn(st)
check(#crises >= 1, "tick_turn reports active estate crisis")

local ok_rev = estates.revoke_privilege(st, "shu", "literati", "exam_reform")
check(ok_rev, "revoke_privilege succeeds")
check(#estates.granted_list(st, "shu", "literati") == 0, "privilege removed after revoke")

print(string.format("ROTTK-1 P1a estates tests: %d passed, %d failed", pass, fail))
if fail > 0 then os.exit(1) end
