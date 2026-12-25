-- tests/run_p17_persistence.lua — P17 full save/load persistence & legacy compat tests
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
local eq = require("engine.event_queue")
local pers = require("engine.personality")
local pol = require("engine.policies")
local eco = require("engine.economy")
local enc = require("engine.encounters")
local asgs = require("engine.assignments")

-- 1. Build a rich state exercising P1..P16 subsystems
local st = engine.new({ scenario = "s190", player_faction = "shu", seed = 171717 })
pol.adopt_policy(st, "shu", "legalism")
pol.adjust_stability(st, "shu", 12)
local c01 = engine.state.get_city(st, "c01")
c01.gold = 3000
eco.build_infra(st, "c01", "market")
eco.set_tax_rate(st, "c01", 0.14)
asgs.auto_assign_faction(st, "shu")

-- Snapshot traits before turns/save
local snap = {}
for i, g in ipairs(st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

for _ = 1, 3 do
  st.active_dialogue = nil
  engine.end_turn(st)
end
enc.tick_turn(st, { chance = 1.0, max_per_turn = 1 })

-- Seed event_queue explicitly in known FIFO order
eq.drain(st)
eq.reset_turn(st)
eq.push(st, { id = "q1", title = "큐 하나" })
eq.push(st, { id = "q2", title = "큐 둘" })
eq.push(st, { id = "q3", title = "큐 셋" })

local dump = engine.save.dumps(st)
check("dump has no nan/inf literals", dump:match("=%s*%-?inf[%s,}]") == nil and dump:match("=%s*nan[%s,}]") == nil)

local loaded, lerr = engine.save.loads(dump)
check("save/load round-trip succeeded", loaded ~= nil, tostring(lerr))

-- 2. Verify exact FIFO order of event_queue
check("loaded event_queue pending == 3", eq.pending(loaded) == 3, tostring(eq.pending(loaded)))
check("loaded event_queue order q1", eq.pop(loaded).id == "q1")
check("loaded event_queue order q2", eq.pop(loaded).id == "q2")
check("loaded event_queue order q3", eq.pop(loaded).id == "q3")

-- 3. Verify encounter_log & emergent_log
check("loaded encounter_log length matches", #loaded.encounter_log == #st.encounter_log)
check("loaded emergent_log length matches", #loaded.emergent_log == #st.emergent_log)

-- 4. Verify lifecycle fields (age, alive, death_year)
local life_mismatch = 0
for i, g in ipairs(st.generals) do
  local lg = loaded.generals[i]
  if lg.age ~= g.age or lg.alive ~= g.alive or lg.death_year ~= g.death_year then
    life_mismatch = life_mismatch + 1
  end
end
check("all 528 generals lifecycle fields match", life_mismatch == 0, tostring(life_mismatch))

-- 5. Verify EU4 policies/stability & Victoria economy/infra/specialty/tax_rate
check("loaded stability matches", pol.get_stability(loaded, "shu") == pol.get_stability(st, "shu"))
check("loaded policy legalism preserved", pol.get_policies(loaded, "shu")[1] == "legalism")
local lc01 = engine.state.get_city(loaded, "c01")
check("loaded infra.market preserved", lc01.infra.market == c01.infra.market)
check("loaded specialty preserved", lc01.specialty == c01.specialty)
check("loaded tax_rate preserved", math.abs(lc01.tax_rate - c01.tax_rate) < 0.0001)

-- 6. Verify strict 6-axis trait immutability before & after round-trip
local trait_mut = 0
for i, g in ipairs(loaded.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then trait_mut = trait_mut + 1 end
  end
end
check("all 528 generals traits strictly unchanged after save/load", trait_mut == 0, tostring(trait_mut))

-- 7. Minimal legacy save table (missing event_queue, encounter_log, emergent_log)
local legacy_str = [[
return {
  year = 195, month = 6, turn_count = 10, seed = 42, status = "playing",
  player_faction = "shu",
  factions = { { id = "shu", name = "촉한", ruler_id = "g001" } },
  cities = { { id = "c01", name = "성도", faction_id = "shu", region = "익주", gold = 500, food = 800, troops = 3000, pop = 20000, dev = 50, commerce = 50, agri = 50, defense = 50 } },
  generals = { { id = "g001", name = "유비", faction_id = "shu", city_id = "c01", stats = { war = 72, int = 74, pol = 78, ldr = 82, cha = 97 }, loyalty = 100 } },
}
]]
local leg, leg_err = engine.save.loads(legacy_str)
check("legacy save loaded cleanly", leg ~= nil, tostring(leg_err))
check("legacy save has event_queue table", type(leg.event_queue) == "table" and eq.pending(leg) == 0)
check("legacy save has encounter_log table", type(leg.encounter_log) == "table")
check("legacy save has emergent_log table", type(leg.emergent_log) == "table")
check("legacy save initialized lifecycle", leg.generals[1].alive == true and type(leg.generals[1].age) == "number")
check("legacy save push/pop works", eq.push(leg, { id = "lx", title = "호환" }) == true and eq.pop(leg).id == "lx")

-- 8. Malformed non-table event_queue handled gracefully
leg.event_queue = "corrupt"
check("pending handles corrupt non-table queue", eq.pending(leg) == 0)
check("pop handles corrupt non-table queue", eq.pop(leg) == nil)
check("push repairs corrupt non-table queue", eq.push(leg, { id = "rep", title = "복구" }) == true and eq.pending(leg) == 1)

print(string.format("ROTTK-1 P17 persistence tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
