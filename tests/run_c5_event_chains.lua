-- tests/run_c5_event_chains.lua — C5 Multi-step Narrative Event Chain tests
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
local ec = require("engine.event_chains")

local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then
    pass = pass + 1
  else
    fail = fail + 1
    print("FAIL: " .. name .. (detail and (" — " .. tostring(detail)) or ""))
  end
end

local st = engine.new({ seed = 55, player_faction = "shu" })

-- 1. Exported in facade & catalog populated
check("engine.event_chains exported", engine.event_chains ~= nil and type(engine.event_chains.start) == "function")
local cat = ec.catalog()
check("6+ narrative chains in catalog", #cat >= 6, tostring(#cat))

-- 2. Start branching chain (chain_heir_education)
local ok, inst = ec.start(st, "chain_heir_education", { faction_id = "shu" })
check("start chain_heir_education succeeds", ok and inst and inst.step_id == "s1")

local ok_dup, err_dup = ec.start(st, "chain_heir_education", { faction_id = "shu" })
check("duplicate start rejected", not ok_dup and err_dup == "already_active")

local step1, def1 = ec.current_step(st, "chain_heir_education")
check("current_step returns s1", step1 and step1.id == "s1" and def1 and #step1.choices == 2)

-- 3. Choose branch 1 (pol) -> s2_pol
local ok1, res1 = ec.choose(st, "chain_heir_education", 1)
check("choose step 1 advances to s2_pol", ok1 and not res1.completed and res1.next_step == "s2_pol", tostring(res1 and res1.next_step))

-- 4. Choose step 2 -> s3
local ok2, res2 = ec.choose(st, "chain_heir_education", 1)
check("choose step 2 advances to s3", ok2 and not res2.completed and res2.next_step == "s3")

-- 5. Choose step 3 -> completes chain & moves to history
local ok3, res3 = ec.choose(st, "chain_heir_education", 1)
check("choose step 3 completes chain", ok3 and res3.completed == true)
check("active list empty after completion", #ec.active(st) == 0)
check("history records completed chain", #ec.history(st) == 1 and ec.history(st)[1].chain_id == "chain_heir_education")
check("legitimacy boosted by chain", (st.faction_legitimacy and st.faction_legitimacy.shu or 0) > 70)

-- 6. Branch 2 (war) path works too
ec.start(st, "chain_heir_education", { faction_id = "shu" })
local _, rw = ec.choose(st, "chain_heir_education", 2)
check("war branch routes to s2_war", rw and rw.next_step == "s2_war")

-- 7. Error guards
local ok_bad, err_bad = ec.choose(st, "nonexistent", 1)
check("bad chain rejected", not ok_bad and err_bad == "not_active")
local ok_bc, err_bc = ec.choose(st, "chain_heir_education", 99)
check("bad choice index rejected", not ok_bc and err_bc == "bad_choice")

-- 8. tick_turn auto-trigger on turn % 6 == 0 when idle
ec.choose(st, "chain_heir_education", 1)
ec.choose(st, "chain_heir_education", 1)
st.turn_count = 6
local trig = ec.tick_turn(st)
check("tick_turn auto-starts chain on turn 6 when idle", trig == 1 and #ec.active(st) == 1, tostring(trig))

print(string.format("ROTTK-1 C5 event chains tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
