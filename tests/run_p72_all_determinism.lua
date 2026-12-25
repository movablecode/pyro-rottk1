-- tests/run_p72_all_determinism.lua — P72 Remaining 3 Scenarios Determinism & Integrity Audit (76th Suite)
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
local state = engine.state
local pers = engine.personality
local imp = engine.imperial
local ideas = engine.ideas

local SEED = 7200

local function run_digest(sc)
  local st = engine.new({ player_faction = "shu", seed = SEED, scenario = sc })
  local snap = {}
  for i, g in ipairs(st.generals) do
    snap[i] = {}
    for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
  end
  for _ = 1, 30 do
    if st.status ~= "playing" then break end
    engine.end_turn(st)
  end
  local alive, age_sum, loy_sum, loy_n = 0, 0, 0, 0
  for _, g in ipairs(st.generals) do
    if g.alive ~= false then
      alive = alive + 1
      age_sum = age_sum + (g.age or 0)
      if g.faction_id then loy_sum = loy_sum + (g.loyalty or 0); loy_n = loy_n + 1 end
    end
  end
  local ideas_open = 0
  for _, f in ipairs(st.factions) do
    for _, it in ipairs(ideas.list(st, f.id)) do if it.unlocked then ideas_open = ideas_open + 1 end end
  end
  local mutated = 0
  for i, g in ipairs(st.generals) do
    for _, ax in ipairs(pers.AXES) do
      if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
    end
  end
  local avg_loy = math.floor((loy_sum / math.max(1, loy_n)) * 100 + 0.5) / 100
  local digest = string.format("bat=%d cap=%d alive=%d age=%d emp=%s ideas=%d loy=%.2f emg=%d enc=%d",
    st.stats.battles or 0, st.stats.captures or 0, alive, age_sum,
    tostring(imp.get_emperor(st)), ideas_open, avg_loy,
    #(st.emergent_log or {}), #(st.encounter_log or {}))
  return digest, mutated, st
end

for _, sc in ipairs({ "s184", "s200", "s234" }) do
  local d1, m1, st = run_digest(sc)
  local d2, m2 = run_digest(sc)
  check(sc .. " 30-turn digest exact match", d1 == d2, d1 .. " VS " .. d2)
  check(sc .. " traits strictly read-only", m1 == 0 and m2 == 0)

  local dead_plots, dead_rulers, dead_cg, dead_bg = 0, 0, 0, 0
  for _, p in ipairs(st.active_plots or {}) do
    local g = state.get_general(st, p.leader_id)
    if not g or g.alive == false then dead_plots = dead_plots + 1 end
  end
  for _, f in ipairs(state.alive_factions(st)) do
    local rg = f.ruler_id and state.get_general(st, f.ruler_id)
    if not rg or rg.alive == false then dead_rulers = dead_rulers + 1 end
  end
  for _, c in ipairs(st.cities) do
    if c.faction_id then
      for _, g in ipairs(state.city_generals(st, c.id, c.faction_id)) do
        if g.alive == false then dead_cg = dead_cg + 1 end
      end
      local bg = state.best_general(st, c.id, "ldr")
      if bg and bg.alive == false then dead_bg = dead_bg + 1 end
    end
  end
  check(sc .. " zero dead in active_plots", dead_plots == 0, tostring(dead_plots))
  check(sc .. " zero dead rulers", dead_rulers == 0, tostring(dead_rulers))
  check(sc .. " zero dead in city_generals", dead_cg == 0, tostring(dead_cg))
  check(sc .. " zero dead in best_general", dead_bg == 0, tostring(dead_bg))

  print(string.format("[p72 %s] %s dead=%d/%d/%d/%d MATCH",
    sc, d1, dead_plots, dead_rulers, dead_cg, dead_bg))
end

print(string.format("ROTTK-1 P72 all-determinism audit tests (76th suite): %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
