-- tests/run_p10_lifecycle.lua — P10 (v0.122.12) officer lifecycle, aging, retirement & succession tests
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
local lc = require("engine.lifecycle")
local pers = require("engine.personality")

check("engine.lifecycle exposed", engine.lifecycle == lc)

-- 1. All 528 generals initialized with age, alive, death_year
local st = engine.new({ scenario = "s190", seed = 101010 })
check("528+ generals loaded", #st.generals >= 528)

local trait_snap = {}
for i, g in ipairs(st.generals) do
  check("age valid: " .. g.id, type(g.age) == "number" and g.age >= 18 and g.age <= 72, tostring(g.age))
  check("alive true: " .. g.id, g.alive == true)
  check("death_year set: " .. g.id, type(g.death_year) == "number" and g.death_year > st.year, tostring(g.death_year))
  trait_snap[i] = {}
  for _, axis in ipairs(pers.AXES) do
    trait_snap[i][axis] = g.traits[axis]
  end
end

-- 2. Advance 12 months (1 full year) -> age increments by 1
local start_age_g1 = st.generals[1].age
for _ = 1, 12 do
  st.active_dialogue = nil
  engine.end_turn(st)
end
check("year incremented to 191", st.year == 191 and st.month == 1, st.year .. "/" .. st.month)
check("general age incremented by 1", st.generals[1].age == start_age_g1 + 1, st.generals[1].age .. " vs " .. start_age_g1)

-- 3. Traits 100% immutable across lifecycle aging
local mutated = 0
for i, g in ipairs(st.generals) do
  for _, axis in ipairs(pers.AXES) do
    if g.traits[axis] ~= trait_snap[i][axis] then
      mutated = mutated + 1
    end
  end
end
check("traits remain strictly read-only across 12 months", mutated == 0, tostring(mutated))

-- 4. Ruler retirement triggers handle_succession automatically
local st_ret = engine.new({ scenario = "s190", seed = 202020 })
local shu = engine.state.get_faction(st_ret, "shu")
local ruler_id = shu.ruler_id
local ruler = engine.state.get_general(st_ret, ruler_id)
ruler.age = 75
ruler.death_year = st_ret.year
local retired_cnt = lc.tick_year(st_ret)
check("old ruler retired/passed", ruler.alive == false and retired_cnt >= 1)
check("succession elected new ruler", shu.ruler_id ~= ruler_id, tostring(shu.ruler_id))

-- 5. alive_generals & bio_summary
local alive_shu = lc.alive_generals(st_ret, "shu")
check("alive_generals excludes dead ruler", #alive_shu >= 1)
for _, g in ipairs(alive_shu) do
  check("no dead general in alive_generals", g.id ~= ruler_id)
end
local bio = lc.bio_summary(ruler)
check("bio_summary returns Korean string", type(bio) == "string" and bio:find("세", 1, true) ~= nil, tostring(bio))

-- 6. Save/load roundtrip preserves age/alive/death_year
local dump = engine.save.dumps(st_ret)
local loaded, lerr = engine.save.loads(dump)
check("save/load succeeds", loaded ~= nil, tostring(lerr))
local l_ruler = engine.state.get_general(loaded, ruler_id)
check("loaded ruler alive == false", l_ruler.alive == false and l_ruler.age == ruler.age)

print(string.format("ROTTK-1 P10 lifecycle tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
