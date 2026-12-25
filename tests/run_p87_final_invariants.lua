-- tests/run_p87_final_invariants.lua — P87: Full 6-Scenario Final Invariant Sweep & NaN Guard Audit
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

local function is_finite(x)
  return type(x) == "number" and x == x and x ~= math.huge and x ~= -math.huge
end

local engine = require("engine")
local state = engine.state
local asgs = engine.assignments
local imp = engine.imperial
local pers = engine.personality
local traits_data = require("data.traits")

local famous_count = 0
for _ in pairs(traits_data.FAMOUS or {}) do famous_count = famous_count + 1 end
check("data.traits FAMOUS count == 129", famous_count == 129, tostring(famous_count))

local SCENARIOS = {
  { id = "s184", pf = "han", seed = 8701 },
  { id = "s190", pf = "shu", seed = 8702 },
  { id = "s200", pf = "shu", seed = 8703 },
  { id = "s208", pf = "shu", seed = 8704 },
  { id = "s220", pf = "shu", seed = 8705 },
  { id = "s234", pf = "shu", seed = 8706 },
}

for _, sc in ipairs(SCENARIOS) do
  local pf = sc.pf
  local st = engine.new({ scenario = sc.id, player_faction = pf, seed = sc.seed })
  if not state.get_faction(st, pf) then
    pf = st.factions[1].id
    st = engine.new({ scenario = sc.id, player_faction = pf, seed = sc.seed })
  end

  local snap = {}
  for _, g in ipairs(st.generals or {}) do
    snap[g.id] = {}
    for _, ax in ipairs(pers.AXES) do snap[g.id][ax] = g.traits and g.traits[ax] end
  end

  for _ = 1, 24 do
    if st.status ~= "playing" then break end
    engine.turn.end_turn(st)
  end

  -- 1. All numeric city fields (gold, food, troops, pop, unrest/order) finite and >= 0
  local bad_city = 0
  for _, c in ipairs(st.cities or {}) do
    for _, f in ipairs({ "gold", "food", "troops", "pop", "unrest", "order" }) do
      if c[f] ~= nil and (not is_finite(c[f]) or c[f] < 0) then
        bad_city = bad_city + 1
      end
    end
  end
  check(sc.id .. " city numeric fields finite >= 0", bad_city == 0, tostring(bad_city))

  -- 2. Zero dead-ruler leaks & zero dead officers in assignments.get_city_assignments
  local dead_rulers = 0
  for _, f in ipairs(state.alive_factions(st)) do
    if f.ruler_id then
      local r = state.get_general(st, f.ruler_id)
      if r and r.alive == false then dead_rulers = dead_rulers + 1 end
    end
  end
  check(sc.id .. " zero dead-ruler leaks", dead_rulers == 0, tostring(dead_rulers))

  local dead_asg = 0
  for _, c in ipairs(st.cities or {}) do
    for _, entry in ipairs(asgs.get_city_assignments(st, c.id)) do
      local g = state.get_general(st, entry.general_id)
      if not g or g.alive == false then dead_asg = dead_asg + 1 end
    end
  end
  check(sc.id .. " zero dead officers in city assignments", dead_asg == 0, tostring(dead_asg))

  -- 3. All alive officers' loyalty finite in [0, 100]
  local bad_loy = 0
  for _, g in ipairs(st.generals or {}) do
    if g.alive ~= false then
      local loy = g.loyalty
      if loy ~= nil and (not is_finite(loy) or loy < 0 or loy > 100) then
        bad_loy = bad_loy + 1
      end
    end
  end
  check(sc.id .. " alive officer loyalty finite in [0,100]", bad_loy == 0, tostring(bad_loy))

  -- 4. Imperial legitimacy finite in [0, 100]
  local bad_leg = 0
  for _, f in ipairs(st.factions or {}) do
    local leg = imp.get_legitimacy(st, f.id)
    if not is_finite(leg) or leg < 0 or leg > 100 then bad_leg = bad_leg + 1 end
  end
  check(sc.id .. " imperial legitimacy finite in [0,100]", bad_leg == 0, tostring(bad_leg))

  -- 5. Zero mutations to 6-axis MBTI traits
  local mutated = 0
  for _, g in ipairs(st.generals or {}) do
    local sn = snap[g.id]
    if sn then
      for _, ax in ipairs(pers.AXES) do
        if (g.traits and g.traits[ax]) ~= sn[ax] then mutated = mutated + 1 end
      end
    end
  end
  check(sc.id .. " traits strictly read-only (0 mutations)", mutated == 0, tostring(mutated))
end

print(string.format("ROTTK-1 P87 final invariants audit: %d passed, %d failed (scenarios=%d, traits=%d)",
  pass, fail, #SCENARIOS, famous_count))
os.exit(fail == 0 and 0 or 1)
