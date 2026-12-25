-- tests/run_p9_emergent.lua — P9 emergent trait-driven autonomous actions & dialogue tests
package.path = "./?/init.lua;./?.lua;" .. package.path

local engine = require("engine")
local emergent = require("engine.emergent")
local personality = require("engine.personality")
local lines_data = require("data.emergent_lines")

local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then
    pass = pass + 1
  else
    fail = fail + 1
    io.stderr:write("FAIL: " .. name .. (detail and (" — " .. tostring(detail)) or "") .. "\n")
  end
end

-- 1. Dialogue pool integrity
for _, ax in ipairs(personality.AXES) do
  local pool = lines_data.BY_AXIS[ax]
  check("axis pool non-empty " .. ax, type(pool) == "table" and #pool >= 3)
  for _, e in ipairs(pool or {}) do
    check("axis entry valid " .. ax, type(e.line) == "string" and #e.line > 0 and type(e.followup) == "string")
  end
end
check("famous pool populated", type(lines_data.FAMOUS["조조"]) == "table" and type(lines_data.FAMOUS["유비"]) == "table")

-- 2. Action weights reflect trait intensity (dominance vs principle)
local g_dom = { id = "t1", name = "시험장1", traits = { social = 20, daring = 20, cold = 20, principle = 10, dominance = 98, suspicion = 20 } }
local g_pri = { id = "t2", name = "시험장2", traits = { social = 20, daring = 20, cold = 20, principle = 98, dominance = 10, suspicion = 20 } }
check("dominance weight > principle weight for g_dom",
  emergent.action_weight(g_dom, "dominance") > emergent.action_weight(g_dom, "principle"))
check("principle weight > dominance weight for g_pri",
  emergent.action_weight(g_pri, "principle") > emergent.action_weight(g_pri, "dominance"))

-- 3. Sampled probability distribution favors dominant trait
local st_prob = engine.new({ seed = 9001 })
local dom_hits, pri_hits = 0, 0
for _ = 1, 200 do
  local a1 = emergent.pick_axis(st_prob, g_dom)
  if a1 == "dominance" then dom_hits = dom_hits + 1 end
  local a2 = emergent.pick_axis(st_prob, g_pri)
  if a2 == "principle" then pri_hits = pri_hits + 1 end
end
check("g_dom picks dominance frequently", dom_hits > 60, tostring(dom_hits))
check("g_pri picks principle frequently", pri_hits > 60, tostring(pri_hits))

-- 4. Determinism & strictly READ-ONLY traits across multiple turns
local st_a = engine.new({ scenario = "s190", seed = 12345 })
local st_b = engine.new({ scenario = "s190", seed = 12345 })
local snap = {}
for _, g in ipairs(st_a.generals) do
  local copy = {}
  for _, ax in ipairs(personality.AXES) do copy[ax] = g.traits[ax] end
  snap[g.id] = copy
end

local total_evs = 0
for _ = 1, 6 do
  engine.end_turn(st_a)
  engine.end_turn(st_b)
  total_evs = #st_a.emergent_log
end
check("emergent events produced over 6 turns", total_evs > 0, tostring(total_evs))
check("deterministic event log count", #st_a.emergent_log == #st_b.emergent_log,
  #st_a.emergent_log .. " vs " .. #st_b.emergent_log)
if #st_a.emergent_log > 0 then
  check("deterministic first event",
    st_a.emergent_log[1].general_id == st_b.emergent_log[1].general_id
    and st_a.emergent_log[1].axis == st_b.emergent_log[1].axis
    and st_a.emergent_log[1].line == st_b.emergent_log[1].line)
end

-- Verify EVERY general's 6 traits remained strictly unchanged
local mutated = 0
for _, g in ipairs(st_a.generals) do
  local orig = snap[g.id]
  for _, ax in ipairs(personality.AXES) do
    if g.traits[ax] ~= orig[ax] then mutated = mutated + 1 end
  end
end
check("all 528 generals traits strictly read-only", mutated == 0, "mutated=" .. mutated)

-- 5. events_since & save/load compatibility
local recent = emergent.events_since(st_a, 3)
check("events_since returns at most 3", #recent <= 3 and #recent > 0)
local dump = engine.save.dumps(st_a)
local reloaded, rerr = engine.save.loads(dump)
check("save/load preserves emergent_log", reloaded ~= nil and type(reloaded.emergent_log) == "table" and #reloaded.emergent_log == #st_a.emergent_log, tostring(rerr))

print(string.format("ROTTK-1 P9 emergent tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
