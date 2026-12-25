-- tests/run_p26_ideas.lua — P26 EU4 Faction Ideas Engine tests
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
local ideas = engine.ideas
local save = engine.save
local pers = engine.personality

check("engine.ideas exposed", type(ideas) == "table" and type(ideas.list) == "function")

local st = engine.new({ player_faction = "shu", seed = 2626, scenario = "s190" })
local snap = {}
for i, g in ipairs(st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

-- 1. init & list
ideas.init(st)
local list0 = ideas.list(st, "shu")
check("list returns 6 faction ideas", #list0 == 6, tostring(#list0))
local all_locked = true
for _, it in ipairs(list0) do
  if it.unlocked then all_locked = false end
  check("idea has id/name/effect/cost", it.id and it.name and it.effect and it.cost)
end
check("all ideas start locked", all_locked)

-- 2. can_unlock / unlock
local pc = engine.state.faction_cities(st, "shu")[1]
for _, c in ipairs(engine.state.faction_cities(st, "shu")) do c.gold = 0 end
local ok_poor, r_poor = ideas.can_unlock(st, "shu", "agri_reform")
check("can_unlock rejects when gold insufficient", ok_poor == false, tostring(r_poor))

local ok_bad = ideas.can_unlock(st, "shu", "nonexistent_idea")
check("can_unlock rejects unknown idea id", ok_bad == false)

pc.gold = 1000
local ok_rich = ideas.can_unlock(st, "shu", "agri_reform")
check("can_unlock accepts when gold sufficient", ok_rich == true)

local uok = ideas.unlock(st, "shu", "agri_reform")
check("unlock succeeds", uok == true)
check("unlock deducts gold cost (300)", pc.gold == 700, tostring(pc.gold))

local uok_dup = ideas.unlock(st, "shu", "agri_reform")
check("duplicate unlock rejected", uok_dup == false)

-- 3. modifiers aggregate unlocked ideas
local m1 = ideas.modifiers(st, "shu")
check("agri_reform sets growth_mult = 0.15", math.abs(m1.growth_mult - 0.15) < 1e-9, tostring(m1.growth_mult))
check("other mods remain 0", m1.atk_mult == 0 and m1.tax_mult == 0 and m1.def_mult == 0)

ideas.unlock(st, "shu", "martial_drill")
local m2 = ideas.modifiers(st, "shu")
check("martial_drill adds atk_mult = 0.10", math.abs(m2.atk_mult - 0.10) < 1e-9, tostring(m2.atk_mult))
check("growth_mult preserved", math.abs(m2.growth_mult - 0.15) < 1e-9)

-- 4. list reflects unlocked state
local list1 = ideas.list(st, "shu")
local unlocked_count = 0
for _, it in ipairs(list1) do
  if it.unlocked then unlocked_count = unlocked_count + 1 end
end
check("list reports 2 unlocked ideas", unlocked_count == 2, tostring(unlocked_count))

-- 5. save/load round-trip & backward compatibility
local dump = save.dumps(st)
local loaded, err = save.loads(dump)
check("save round-trip loads cleanly", loaded ~= nil, tostring(err))
local lm = ideas.modifiers(loaded, "shu")
check("round-trip preserves unlocked ideas", math.abs(lm.growth_mult - 0.15) < 1e-9 and math.abs(lm.atk_mult - 0.10) < 1e-9)

local st_old = engine.new({ player_faction = "shu", seed = 2630 })
st_old.ideas = nil
local loaded_old = save.loads(save.dumps(st_old))
check("old save without st.ideas initializes cleanly", type(loaded_old.ideas) == "table" and #ideas.list(loaded_old, "shu") == 6)

-- 6. tick_turn determinism & safe AI unlocking
local function sim_ideas(seed)
  local s = engine.new({ player_faction = "shu", seed = seed, scenario = "s190" })
  for _, c in ipairs(s.cities) do
    if c.faction_id ~= "shu" then c.gold = 5000 end
  end
  for _ = 1, 10 do ideas.tick_turn(s) end
  local total = 0
  for _, f in ipairs(s.factions) do
    for _, it in ipairs(ideas.list(s, f.id)) do
      if it.unlocked then total = total + 1 end
    end
  end
  return total
end
local t1 = sim_ideas(2699)
local t2 = sim_ideas(2699)
check("tick_turn deterministic across runs", t1 == t2, t1 .. " vs " .. t2)
check("AI unlocks at least 1 idea when gold plentiful", t1 >= 1, tostring(t1))

-- 7. Traits strictly immutable
local mutated = 0
for i, g in ipairs(st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only after P26 tests", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P26 ideas tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
