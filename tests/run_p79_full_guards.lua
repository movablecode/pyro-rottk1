-- tests/run_p79_full_guards.lua — P79 (83rd Suite): Full Nil/Bogus-ID Validation Sweep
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
local policy = engine.policy
local ideas = engine.ideas
local encounters = engine.encounters
local emergent = engine.emergent
local intrigue = engine.intrigue
local tactics = engine.tactics
local state = engine.state
local pers = engine.personality
local traits_data = require("data.traits")

-- Verify traits count is 129
local famous_count = 0
for _ in pairs(traits_data.FAMOUS or {}) do famous_count = famous_count + 1 end
check("data.traits FAMOUS count == 129", famous_count == 129, tostring(famous_count))

local st = engine.new({ player_faction = "shu", seed = 7979, scenario = "s190" })
local snap = {}
for i, g in ipairs(st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

local shu_city = state.faction_cities(st, "shu")[1]
local shu_cid = shu_city and shu_city.id
local neighbor_cid = shu_city and shu_city.neighbors and shu_city.neighbors[1]

-- 1. engine/policy.lua
do
  local ok1, r1 = pcall(policy.available_decisions, nil, "shu")
  check("policy.available_decisions(nil st) returns empty table", ok1 and type(r1) == "table" and #r1 == 0)

  local ok2, r2 = pcall(policy.enact_decision, nil, "shu", "hold_festival")
  check("policy.enact_decision(nil st) returns false", ok2 and r2 == false)

  local ok3 = policy.enact_decision(st, "bogus_faction_xyz", "hold_festival")
  check("policy.enact_decision rejects bogus faction", ok3 == false)

  local ok4 = policy.enact_decision(st, "shu", "bogus_decision_xyz")
  check("policy.enact_decision rejects bogus decision", ok4 == false)

  local ok5 = policy.activate_policy(st, "bogus_faction_xyz", "legalism")
  check("policy.activate_policy rejects bogus faction", ok5 == false)

  local ok6 = policy.activate_policy(st, "shu", "bogus_policy_xyz")
  check("policy.activate_policy rejects bogus policy", ok6 == false)

  local ok7, m7 = pcall(policy.modifiers, nil, "shu")
  check("policy.modifiers(nil st) returns table", ok7 and type(m7) == "table" and m7.tax_mult == 0)

  local ok8 = pcall(policy.tick_turn, nil)
  check("policy.tick_turn(nil st) safe no-op", ok8 == true)
end

-- 2. engine/ideas.lua
do
  local ok1, r1 = pcall(ideas.can_unlock, nil, "shu", "agri_reform")
  check("ideas.can_unlock(nil st) returns false", ok1 and r1 == false)

  local ok2, r2 = pcall(ideas.unlock, nil, "shu", "agri_reform")
  check("ideas.unlock(nil st) returns false", ok2 and r2 == false)

  local ok3 = ideas.unlock(st, "bogus_faction_xyz", "agri_reform")
  check("ideas.unlock rejects bogus faction", ok3 == false)

  local ok4 = ideas.unlock(st, "shu", "bogus_idea_xyz")
  check("ideas.unlock rejects bogus idea", ok4 == false)

  local ok5, m5 = pcall(ideas.modifiers, nil, "shu")
  check("ideas.modifiers(nil st) returns table", ok5 and type(m5) == "table" and m5.tax_mult == 0)

  local ok6 = pcall(ideas.tick_turn, nil)
  check("ideas.tick_turn(nil st) safe no-op", ok6 == true)
end

-- 3. engine/encounters.lua
do
  local ok1, r1 = pcall(encounters.build_encounter, nil, st.generals[1], st.generals[2], "banquet")
  check("encounters.build_encounter(nil st) returns nil", ok1 and r1 == nil)

  local ok2, r2 = pcall(encounters.build_encounter, st, nil, st.generals[2], "banquet")
  check("encounters.build_encounter(nil ga) returns nil", ok2 and r2 == nil)

  local ok3, r3 = pcall(encounters.tick_turn, nil)
  check("encounters.tick_turn(nil st) returns empty table", ok3 and type(r3) == "table" and #r3 == 0)

  local ok4, r4 = pcall(encounters.classify_pair, st, st.generals[1], st.generals[1])
  check("encounters.classify_pair rejects self-pair", ok4 and r4 == nil)
end

-- 4. engine/emergent.lua
do
  local ok1, ax1 = pcall(emergent.pick_axis, nil, st.generals[1])
  check("emergent.pick_axis(nil st) returns axis string", ok1 and type(ax1) == "string")

  local ok2, r2 = pcall(emergent.tick_turn, nil)
  check("emergent.tick_turn(nil st) returns empty table", ok2 and type(r2) == "table" and #r2 == 0)

  local ok3, r3 = pcall(emergent.events_since, nil, 5)
  check("emergent.events_since(nil st) returns empty table", ok3 and type(r3) == "table" and #r3 == 0)
end

-- 5. engine/intrigue.lua
do
  local ok1, r1 = pcall(intrigue.eval_plots, nil)
  check("intrigue.eval_plots(nil st) returns empty table", ok1 and type(r1) == "table" and #r1 == 0)

  local ok2, r2 = pcall(intrigue.trigger_rebellion, nil, "shu", "g001", shu_cid)
  check("intrigue.trigger_rebellion(nil st) returns false", ok2 and r2 == false)

  local ok3 = intrigue.trigger_rebellion(st, "bogus_faction_xyz", "bogus_gen", "bogus_city")
  check("intrigue.trigger_rebellion rejects bogus ids", ok3 == false)

  local ok4, r4 = pcall(intrigue.handle_succession, nil, "shu")
  check("intrigue.handle_succession(nil st) returns nil", ok4 and r4 == nil)

  local ok5 = intrigue.handle_succession(st, "bogus_faction_xyz")
  check("intrigue.handle_succession rejects bogus faction", ok5 == nil)

  local ok6, r6 = pcall(intrigue.set_relation, nil, "g001", "g002", "friend", 50)
  check("intrigue.set_relation(nil st) returns nil", ok6 and r6 == nil)

  local ok7, r7 = pcall(intrigue.tick_turn, nil)
  check("intrigue.tick_turn(nil st) returns 0", ok7 and r7 == 0)
end

-- 6. engine/tactics.lua
do
  local ok1, r1 = pcall(tactics.start, nil, shu_cid, neighbor_cid, 1000)
  check("tactics.start(nil st) returns false", ok1 and r1 == false)

  local ok2 = tactics.start(st, "bogus_c1", "bogus_c2", 1000)
  check("tactics.start rejects bogus cities", ok2 == false)

  local ok3 = tactics.start(st, shu_cid, shu_cid, 1000)
  check("tactics.start rejects self-attack", ok3 == false)

  local ok4, r4 = pcall(tactics.finish, nil, { over = true })
  check("tactics.finish(nil st) returns false", ok4 and r4 == false)

  local ok5 = tactics.finish(st, nil)
  check("tactics.finish(nil b) returns false", ok5 == false)
end

-- 7. Traits strictly read-only
local mutated = 0
for i, g in ipairs(st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only (0 mutations)", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P79 full guards audit (83rd suite): %d passed, %d failed (traits=%d)",
  pass, fail, famous_count))
os.exit(fail == 0 and 0 or 1)
