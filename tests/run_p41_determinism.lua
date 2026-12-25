-- tests/run_p41_determinism.lua — P41 Strict Same-Seed Determinism Audit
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
local pers = engine.personality
local imp = engine.imperial
local ideas = engine.ideas

local SEED = 20261225
local scenarios = { "s184", "s190", "s208" }

local function run_campaign(sc, seed)
  local st = engine.new({ player_faction = "shu", seed = seed, scenario = sc })
  local snap = {}
  for i, g in ipairs(st.generals) do
    snap[i] = {}
    for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
  end
  for _ = 1, 20 do
    if st.status ~= "playing" then break end
    engine.end_turn(st)
  end
  local mutated = 0
  for i, g in ipairs(st.generals) do
    for _, ax in ipairs(pers.AXES) do
      if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
    end
  end
  return st, mutated
end

for _, sc in ipairs(scenarios) do
  local a, mut_a = run_campaign(sc, SEED)
  local b, mut_b = run_campaign(sc, SEED)

  check(sc .. " stats exact match (battles/captures/player_captures)",
    a.stats.battles == b.stats.battles and
    a.stats.captures == b.stats.captures and
    a.stats.player_captures == b.stats.player_captures,
    string.format("A=%d/%d/%d B=%d/%d/%d",
      a.stats.battles or 0, a.stats.captures or 0, a.stats.player_captures or 0,
      b.stats.battles or 0, b.stats.captures or 0, b.stats.player_captures or 0))

  local city_mismatch = 0
  local first_diff = nil
  for i, ca in ipairs(a.cities) do
    local cb = b.cities[i]
    if not cb or ca.id ~= cb.id or ca.faction_id ~= cb.faction_id
       or ca.gold ~= cb.gold or ca.food ~= cb.food or ca.troops ~= cb.troops then
      city_mismatch = city_mismatch + 1
      if not first_diff then
        first_diff = string.format("%s A=(%s,%d,%d,%d) B=(%s,%d,%d,%d)",
          ca.id, tostring(ca.faction_id), ca.gold or 0, ca.food or 0, ca.troops or 0,
          cb and tostring(cb.faction_id) or "nil", cb and cb.gold or -1, cb and cb.food or -1, cb and cb.troops or -1)
      end
    end
  end
  check(sc .. " all cities exact match (faction/gold/food/troops)", city_mismatch == 0,
    first_diff and (city_mismatch .. " diffs, first: " .. first_diff) or nil)

  check(sc .. " log lengths exact match (#emergent_log/#encounter_log)",
    #(a.emergent_log or {}) == #(b.emergent_log or {}) and
    #(a.encounter_log or {}) == #(b.encounter_log or {}),
    string.format("A=%d/%d B=%d/%d",
      #(a.emergent_log or {}), #(a.encounter_log or {}),
      #(b.emergent_log or {}), #(b.encounter_log or {})))

  local alive_a, age_a = 0, 0
  for _, g in ipairs(a.generals) do
    if g.alive ~= false then alive_a = alive_a + 1; age_a = age_a + (g.age or 0) end
  end
  local alive_b, age_b = 0, 0
  for _, g in ipairs(b.generals) do
    if g.alive ~= false then alive_b = alive_b + 1; age_b = age_b + (g.age or 0) end
  end
  check(sc .. " surviving generals & age sum exact match",
    alive_a == alive_b and age_a == age_b,
    string.format("A=%d/%d B=%d/%d", alive_a, age_a, alive_b, age_b))

  local leg_diff, idea_diff = 0, 0
  for _, fa in ipairs(a.factions) do
    if imp.get_legitimacy(a, fa.id) ~= imp.get_legitimacy(b, fa.id) then
      leg_diff = leg_diff + 1
    end
    local ia, ib = 0, 0
    for _, it in ipairs(ideas.list(a, fa.id)) do if it.unlocked then ia = ia + 1 end end
    for _, it in ipairs(ideas.list(b, fa.id)) do if it.unlocked then ib = ib + 1 end end
    if ia ~= ib then idea_diff = idea_diff + 1 end
  end
  check(sc .. " imperial legitimacy exact match across factions", leg_diff == 0, tostring(leg_diff))
  check(sc .. " unlocked ideas count exact match across factions", idea_diff == 0, tostring(idea_diff))
  check(sc .. " traits strictly read-only in both runs", mut_a == 0 and mut_b == 0,
    string.format("mutA=%d mutB=%d", mut_a, mut_b))

  print(string.format("[determinism %s] bat=%d cap=%d alive=%d age_sum=%d emg=%d enc=%d MATCH",
    sc, a.stats.battles or 0, a.stats.captures or 0, alive_a, age_a,
    #(a.emergent_log or {}), #(a.encounter_log or {})))
end

print(string.format("ROTTK-1 P41 determinism audit tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
