-- tests/run_p12_soak.lua — P12: 60-turn (5-year) soak simulation across 2 scenarios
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

local function is_finite(v)
  return type(v) == "number" and v == v and v ~= math.huge and v ~= -math.huge
end

local engine = require("engine")
local pers = require("engine.personality")
local lc = require("engine.lifecycle")

local scenarios = {
  { id = "s190", seed = 19001, start_year = 190 },
  { id = "s208", seed = 20801, start_year = 208 },
}

for _, sc in ipairs(scenarios) do
  local st = engine.new({ scenario = sc.id, player_faction = "shu", seed = sc.seed })
  check(sc.id .. " starts at expected year", st.year == sc.start_year, tostring(st.year))

  -- Snapshot all 6 trait axes for every general at turn 0
  local trait_snap = {}
  local age_snap = {}
  for i, g in ipairs(st.generals) do
    trait_snap[i] = {}
    for _, ax in ipairs(pers.AXES) do
      trait_snap[i][ax] = g.traits[ax]
    end
    age_snap[i] = g.age
  end

  local turn_errors = 0
  for t = 1, 60 do
    st.active_dialogue = nil
    local ok, ok_t = pcall(engine.end_turn, st)
    if not ok then
      turn_errors = turn_errors + 1
      io.stderr:write("ERR " .. sc.id .. " turn " .. t .. ": " .. tostring(ok_t) .. "\n")
      break
    end
    if st.status ~= "playing" then
      break
    end
  end
  check(sc.id .. " 60-turn soak zero Lua errors", turn_errors == 0)

  local years_elapsed = st.year - sc.start_year
  check(sc.id .. " years elapsed >= 4", years_elapsed >= 4, tostring(years_elapsed))

  -- Verify no NaN/inf in cities
  local bad_city_nums = 0
  for _, c in ipairs(st.cities) do
    for _, k in ipairs({ "gold", "food", "troops", "pop", "dev", "commerce", "agri", "defense" }) do
      if not is_finite(c[k]) then bad_city_nums = bad_city_nums + 1 end
    end
    if c.unrest ~= nil and not is_finite(c.unrest) then bad_city_nums = bad_city_nums + 1 end
  end
  check(sc.id .. " zero NaN/inf in city numbers", bad_city_nums == 0, tostring(bad_city_nums))

  -- Verify no NaN/inf in generals, strict trait immutability, proper aging
  local bad_gen_nums = 0
  local trait_mutations = 0
  local bad_ages = 0
  for i, g in ipairs(st.generals) do
    if not is_finite(g.loyalty) or not is_finite(g.age) then bad_gen_nums = bad_gen_nums + 1 end
    for _, k in ipairs({ "war", "int", "pol", "ldr", "cha" }) do
      if not is_finite(g.stats[k]) then bad_gen_nums = bad_gen_nums + 1 end
    end
    for _, ax in ipairs(pers.AXES) do
      if g.traits[ax] ~= trait_snap[i][ax] then
        trait_mutations = trait_mutations + 1
      end
    end
    if g.alive ~= false and g.age ~= age_snap[i] + years_elapsed then
      bad_ages = bad_ages + 1
    end
  end
  check(sc.id .. " zero NaN/inf in general numbers", bad_gen_nums == 0, tostring(bad_gen_nums))
  check(sc.id .. " traits 100% immutable across 60 turns", trait_mutations == 0, tostring(trait_mutations))
  check(sc.id .. " alive generals aged accurately by years_elapsed", bad_ages == 0, tostring(bad_ages))

  -- Every living faction retains >= 1 alive officer
  local empty_factions = 0
  for _, f in ipairs(engine.state.alive_factions(st)) do
    local alive = lc.alive_generals(st, f.id)
    if #alive < 1 then empty_factions = empty_factions + 1 end
  end
  check(sc.id .. " every living faction has >= 1 alive officer", empty_factions == 0, tostring(empty_factions))

  -- Save/load roundtrip preserves age, alive, death_year, emergent_log
  local dump = engine.save.dumps(st)
  local loaded, lerr = engine.save.loads(dump)
  check(sc.id .. " save/load succeeds", loaded ~= nil, tostring(lerr))
  if loaded then
    check(sc.id .. " loaded age/alive/death_year match",
      loaded.generals[1].age == st.generals[1].age
      and loaded.generals[1].alive == st.generals[1].alive
      and loaded.generals[1].death_year == st.generals[1].death_year)
    local orig_el = type(st.emergent_log) == "table" and #st.emergent_log or 0
    local load_el = type(loaded.emergent_log) == "table" and #loaded.emergent_log or 0
    check(sc.id .. " loaded emergent_log length matches", orig_el == load_el, orig_el .. " vs " .. load_el)
  end
end

print(string.format("ROTTK-1 P12 5-year soak tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
