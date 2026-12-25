-- tests/run_p92_scenario_data_audit.lua — P92: Scenario Data Integrity & Roster Balance Audit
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
local pers = engine.personality
local traits_data = require("data.traits")

local famous_count = 0
for _ in pairs(traits_data.FAMOUS or {}) do famous_count = famous_count + 1 end
check("data.traits FAMOUS count == 129", famous_count == 129, tostring(famous_count))

local SCENARIOS = {
  { id = "s184", pf = "han" },
  { id = "s190", pf = "shu" },
  { id = "s200", pf = "shu" },
  { id = "s208", pf = "shu" },
  { id = "s220", pf = "shu" },
  { id = "s234", pf = "shu" },
}

local STAT_KEYS = { "ldr", "war", "int", "pol", "cha" }

for _, sc in ipairs(SCENARIOS) do
  local pf = sc.pf
  local st = engine.new({ scenario = sc.id, player_faction = pf, seed = 9201 })
  if not state.get_faction(st, pf) then
    pf = st.factions[1].id
    st = engine.new({ scenario = sc.id, player_faction = pf, seed = 9201 })
  end

  -- 1. Zero duplicate city, faction, general IDs
  local city_ids, dup_cities = {}, 0
  for _, c in ipairs(st.cities or {}) do
    if city_ids[c.id] then dup_cities = dup_cities + 1 end
    city_ids[c.id] = true
  end
  local fac_ids, dup_facs = {}, 0
  for _, f in ipairs(st.factions or {}) do
    if fac_ids[f.id] then dup_facs = dup_facs + 1 end
    fac_ids[f.id] = true
  end
  local gen_ids, dup_gens = {}, 0
  for _, g in ipairs(st.generals or {}) do
    if gen_ids[g.id] then dup_gens = dup_gens + 1 end
    gen_ids[g.id] = true
  end
  check(sc.id .. " zero duplicate city IDs", dup_cities == 0, tostring(dup_cities))
  check(sc.id .. " zero duplicate faction IDs", dup_facs == 0, tostring(dup_facs))
  check(sc.id .. " zero duplicate general IDs", dup_gens == 0, tostring(dup_gens))

  -- 2. Valid city neighbor adjacency (exists, no self-loop, symmetric check logged)
  local bad_nb, self_loop, asym_nb = 0, 0, 0
  local nb_map = {}
  for _, c in ipairs(st.cities or {}) do
    nb_map[c.id] = {}
    for _, nid in ipairs(c.neighbors or {}) do
      if nid == c.id then self_loop = self_loop + 1 end
      if not city_ids[nid] then bad_nb = bad_nb + 1 end
      nb_map[c.id][nid] = true
    end
  end
  for _, c in ipairs(st.cities or {}) do
    for _, nid in ipairs(c.neighbors or {}) do
      if nb_map[nid] and not nb_map[nid][c.id] then asym_nb = asym_nb + 1 end
    end
  end
  check(sc.id .. " neighbor IDs all exist", bad_nb == 0, tostring(bad_nb))
  check(sc.id .. " zero city self-loops", self_loop == 0, tostring(self_loop))

  -- 3. Every alive faction has >= 1 city and an alive leader belonging to that faction
  local alive_fac = state.alive_factions(st)
  local cityless_alive, bad_leader = 0, 0
  for _, f in ipairs(alive_fac) do
    local fc = state.faction_cities(st, f.id)
    if #fc == 0 then cityless_alive = cityless_alive + 1 end
    if f.ruler_id then
      local r = state.get_general(st, f.ruler_id)
      if not r or r.alive == false or r.faction_id ~= f.id then
        bad_leader = bad_leader + 1
      end
    end
  end
  check(sc.id .. " all alive factions have >= 1 city", cityless_alive == 0, tostring(cityless_alive))
  check(sc.id .. " all alive faction rulers alive & in-faction", bad_leader == 0, tostring(bad_leader))

  -- 4. Officers: valid numeric stats, valid city_id, birth/death sanity
  local bad_stats, bad_city_ref, bad_life = 0, 0, 0
  for _, g in ipairs(st.generals or {}) do
    for _, sk in ipairs(STAT_KEYS) do
      local v = g.stats and g.stats[sk]
      if not is_finite(v) or v < 0 or v > 120 then bad_stats = bad_stats + 1 end
    end
    if g.alive ~= false and g.city_id ~= nil and not city_ids[g.city_id] then
      bad_city_ref = bad_city_ref + 1
    end
    if g.birth_year and g.death_year and g.death_year < g.birth_year then
      bad_life = bad_life + 1
    end
  end
  check(sc.id .. " officer stats finite in [0,120]", bad_stats == 0, tostring(bad_stats))
  check(sc.id .. " alive officer city_ids valid", bad_city_ref == 0, tostring(bad_city_ref))
  check(sc.id .. " birth/death year sanity", bad_life == 0, tostring(bad_life))

  -- 5. All 6-axis traits exist and are strictly within [0, 100]
  local bad_traits = 0
  for _, g in ipairs(st.generals or {}) do
    if type(g.traits) ~= "table" then
      bad_traits = bad_traits + 1
    else
      for _, ax in ipairs(pers.AXES) do
        local tv = g.traits[ax]
        if not is_finite(tv) or tv < 0 or tv > 100 then
          bad_traits = bad_traits + 1
        end
      end
    end
  end
  check(sc.id .. " all 6-axis traits finite in [0,100]", bad_traits == 0, tostring(bad_traits))

  print(string.format("[p92 %s] year=%d cities=%d fac=%d gens=%d asym_nb=%d",
    sc.id, st.year or 0, #(st.cities or {}), #(st.factions or {}), #(st.generals or {}), asym_nb))
end

print(string.format("ROTTK-1 P92 scenario data integrity audit: %d passed, %d failed (scenarios=%d, traits=%d)",
  pass, fail, #SCENARIOS, famous_count))
os.exit(fail == 0 and 0 or 1)
