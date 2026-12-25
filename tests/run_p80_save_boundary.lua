-- tests/run_p80_save_boundary.lua — P80: Save/Load Round-Trip Fidelity & Boundary Audit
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
local save = engine.save
local state = engine.state
local pers = engine.personality
local imp = engine.imperial
local ideas = engine.ideas
local dip = engine.diplomacy
local traits_data = require("data.traits")

local SCENARIOS = { "s184", "s190", "s200", "s208", "s220", "s234" }

local famous_count = 0
for _ in pairs(traits_data.FAMOUS or {}) do famous_count = famous_count + 1 end
check("data.traits FAMOUS count == 129", famous_count == 129, tostring(famous_count))

local function snapshot_state(st)
  local alive_officers = 0
  local traits_snap = {}
  for i, g in ipairs(st.generals or {}) do
    if g.alive ~= false then alive_officers = alive_officers + 1 end
    traits_snap[g.id] = {}
    for _, ax in ipairs(pers.AXES) do
      traits_snap[g.id][ax] = g.traits and g.traits[ax]
    end
  end

  local gold_sum, food_sum = 0, 0
  for _, c in ipairs(st.cities or {}) do
    gold_sum = gold_sum + (c.gold or 0)
    food_sum = food_sum + (c.food or 0)
  end

  local alliances = 0
  for _, d in pairs(st.diplomacy or {}) do
    if type(d) == "table" and d.alliance and (d.alliance_until or 0) >= (st.turn_count or 0) then
      alliances = alliances + 1
    end
  end

  local leg_snap = {}
  for _, f in ipairs(st.factions or {}) do
    leg_snap[f.id] = imp.get_legitimacy(st, f.id)
  end

  local ideas_snap = {}
  local pol_snap = {}
  for _, f in ipairs(st.factions or {}) do
    local ic = 0
    for _, it in ipairs(ideas.list(st, f.id)) do
      if it.unlocked then ic = ic + 1 end
    end
    ideas_snap[f.id] = ic
    pol_snap[f.id] = (st.active_policies and st.active_policies[f.id] and #st.active_policies[f.id]) or 0
  end

  return {
    cities = #(st.cities or {}),
    factions = #(st.factions or {}),
    alive_officers = alive_officers,
    gold_sum = gold_sum,
    food_sum = food_sum,
    alliances = alliances,
    emperor = imp.get_emperor(st),
    leg = leg_snap,
    ideas = ideas_snap,
    policies = pol_snap,
    traits = traits_snap,
    turn = st.turn_count or 0,
  }
end

local function compare_traits(label, st, snap_traits)
  local mutated = 0
  for _, g in ipairs(st.generals or {}) do
    local st_t = snap_traits[g.id]
    if st_t then
      for _, ax in ipairs(pers.AXES) do
        if (g.traits and g.traits[ax]) ~= st_t[ax] then
          mutated = mutated + 1
        end
      end
    end
  end
  check(label .. " traits immutable (0 mutations)", mutated == 0, tostring(mutated))
end

local function count_dead_rulers(st)
  local dead = 0
  for _, f in ipairs(state.alive_factions(st)) do
    if f.ruler_id then
      local r = state.get_general(st, f.ruler_id)
      if r and r.alive == false then dead = dead + 1 end
    end
  end
  return dead
end

-- 1. All 6 scenarios: advance 20 turns, snapshot, save/load, verify 100% fidelity, then +12 turns
for si, scen in ipairs(SCENARIOS) do
  local pf = (scen == "s184") and "han" or "shu"
  local st = engine.new({ scenario = scen, player_faction = pf, seed = 8000 + si * 17 })
  if not state.get_faction(st, pf) then
    pf = st.factions[1].id
    st = engine.new({ scenario = scen, player_faction = pf, seed = 8000 + si * 17 })
  end

  local initial_traits = snapshot_state(st).traits

  for _ = 1, 20 do
    if st.status ~= "playing" then break end
    engine.turn.end_turn(st)
  end

  local s_before = snapshot_state(st)
  local blob, derr = save.dumps(st)
  check(scen .. " dumps succeeds", type(blob) == "string" and #blob > 0, tostring(derr))

  local loaded, lerr = save.loads(blob)
  check(scen .. " loads succeeds", type(loaded) == "table", tostring(lerr))

  if loaded then
    local s_after = snapshot_state(loaded)
    check(scen .. " city count exact", s_after.cities == s_before.cities,
      s_after.cities .. " vs " .. s_before.cities)
    check(scen .. " faction count exact", s_after.factions == s_before.factions,
      s_after.factions .. " vs " .. s_before.factions)
    check(scen .. " alive officers exact", s_after.alive_officers == s_before.alive_officers,
      s_after.alive_officers .. " vs " .. s_before.alive_officers)
    check(scen .. " gold sum exact", s_after.gold_sum == s_before.gold_sum,
      s_after.gold_sum .. " vs " .. s_before.gold_sum)
    check(scen .. " food sum exact", s_after.food_sum == s_before.food_sum,
      s_after.food_sum .. " vs " .. s_before.food_sum)
    check(scen .. " active alliances exact", s_after.alliances == s_before.alliances,
      s_after.alliances .. " vs " .. s_before.alliances)
    check(scen .. " emperor exact", s_after.emperor == s_before.emperor,
      tostring(s_after.emperor) .. " vs " .. tostring(s_before.emperor))
    check(scen .. " turn_count exact", s_after.turn == s_before.turn,
      s_after.turn .. " vs " .. s_before.turn)

    local leg_ok, idea_ok, pol_ok = true, true, true
    for _, f in ipairs(st.factions) do
      if s_after.leg[f.id] ~= s_before.leg[f.id] then leg_ok = false end
      if s_after.ideas[f.id] ~= s_before.ideas[f.id] then idea_ok = false end
      if s_after.policies[f.id] ~= s_before.policies[f.id] then pol_ok = false end
    end
    check(scen .. " legitimacy exact", leg_ok)
    check(scen .. " unlocked ideas exact", idea_ok)
    check(scen .. " active policies exact", pol_ok)
    compare_traits(scen .. " post-load", loaded, initial_traits)

    -- Post-reload continuation: 12 more turns
    local cont_ok, cont_err = pcall(function()
      for _ = 1, 12 do
        if loaded.status ~= "playing" then break end
        engine.turn.end_turn(loaded)
      end
    end)
    check(scen .. " +12 post-reload turns no crash", cont_ok, tostring(cont_err))
    check(scen .. " +12 post-reload dead rulers == 0", count_dead_rulers(loaded) == 0,
      tostring(count_dead_rulers(loaded)))
    compare_traits(scen .. " +12 post-reload", loaded, initial_traits)
  end
end

-- 2. Boundary / corrupted inputs
do
  local ok_dn, r_dn = pcall(save.dumps, nil)
  check("dumps(nil) safe error", ok_dn and r_dn == nil)

  local ok_ln, r_ln, e_ln = pcall(save.loads, nil)
  check("loads(nil) safe nil+err", ok_ln and r_ln == nil and type(e_ln) == "string")

  local ok_le, r_le, e_le = pcall(save.loads, "")
  check("loads('') safe nil+err", ok_le and r_le == nil and type(e_le) == "string")

  local ok_lnum, r_lnum = pcall(save.loads, 12345)
  check("loads(number) safe nil", ok_lnum and r_lnum == nil)

  local ok_lt, r_lt = pcall(save.loads, "return { cities = { { id = 'c1'")
  check("loads(truncated) safe nil", ok_lt and r_lt == nil)

  local ok_lbad, r_lbad = pcall(save.loads, "return 42")
  check("loads(non-table) safe nil", ok_lbad and r_lbad == nil)

  local ok_lmin, r_lmin = pcall(save.loads, "return { cities = { {} }, generals = { {} }, factions = { {} } }")
  check("loads(missing optional tables & nil ids) safe", ok_lmin and type(r_lmin) == "table")
  if type(r_lmin) == "table" then
    check("loads initializes defaults cleanly",
      type(r_lmin.stats) == "table"
      and type(r_lmin.logs) == "table"
      and type(r_lmin.event_queue) == "table"
      and type(r_lmin.ideas) == "table")
  end
end

print(string.format("ROTTK-1 P80 save boundary audit: %d passed, %d failed (scenarios=%d, traits=%d)",
  pass, fail, #SCENARIOS, famous_count))
os.exit(fail == 0 and 0 or 1)
