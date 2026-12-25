-- tests/run_p67_late_era_audit.lua — P67 Late-Era Balance & Dead-Officer Leak Audit (71st Suite)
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
local intr = engine.intrigue
local pers = engine.personality
local ideas = engine.ideas

-- 1. Dead officer must NOT appear in intrigue.eval_plots
local st_p = engine.new({ player_faction = "shu", seed = 6701, scenario = "s220" })
local dead_g = nil
for _, g in ipairs(st_p.generals) do
  local f = g.faction_id and engine.state.get_faction(st_p, g.faction_id)
  if f and g.city_id and g.id ~= f.ruler_id then
    g.alive = false
    g.loyalty = 5
    dead_g = g
    break
  end
end
check("picked non-ruler officer for dead-plot test", dead_g ~= nil)
local plots = intr.eval_plots(st_p)
local dead_in_plots = false
for _, p in ipairs(plots) do
  if p.leader_id == dead_g.id then dead_in_plots = true; break end
end
check("dead officer excluded from intrigue.eval_plots", dead_in_plots == false)

-- 2. Dead officer in captured city must NOT defect or be dispersed
local st_b = engine.new({ player_faction = "shu", seed = 6702, scenario = "s220" })
local pc, tc = nil, nil
for _, c in ipairs(engine.state.faction_cities(st_b, "shu")) do
  for _, nb in ipairs(engine.state.neighbors(st_b, c.id)) do
    if nb.faction_id ~= "shu" then pc = c; tc = nb; break end
  end
  if tc then break end
end
if pc and tc then
  local def_dead = {
    id = "dead_def_test", name = "고인장수", faction_id = tc.faction_id, city_id = tc.id,
    alive = false, loyalty = 10, stats = { war = 50, int = 50, pol = 50, ldr = 50, cha = 50 },
    traits = { social = 50, daring = 50, cold = 50, principle = 50, dominance = 50, suspicion = 50 },
  }
  st_b.generals[#st_b.generals + 1] = def_dead
  local orig_fid, orig_cid = def_dead.faction_id, def_dead.city_id
  pc.troops = 50000; pc.acted = false
  tc.troops = 50; tc.defense = 1
  local ok_atk, rep = engine.attack(st_b, pc.id, tc.id, 30000)
  check("capture battle succeeded", ok_atk == true and rep and rep.captured == true)
  check("dead defender not dispersed or defected on capture",
    def_dead.faction_id == orig_fid and def_dead.city_id == orig_cid and def_dead.loyalty == 10,
    string.format("fid=%s cid=%s loy=%d", tostring(def_dead.faction_id), tostring(def_dead.city_id), def_dead.loyalty))
end

-- 3. Late-era s220 & s234 80-turn audit: zero dead officers in plots, zero dead rulers, ideas=12 (6/6 per AI)
for _, sc in ipairs({ "s220", "s234" }) do
  local st = engine.new({ player_faction = "shu", seed = 6710, scenario = sc })
  local snap = {}
  for i, g in ipairs(st.generals) do
    snap[i] = {}
    for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
  end
  for _ = 1, 80 do
    if st.status ~= "playing" then break end
    engine.end_turn(st)
  end
  local dead_plot_cnt = 0
  for _, p in ipairs(st.active_plots or {}) do
    local g = engine.state.get_general(st, p.leader_id)
    if not g or g.alive == false then dead_plot_cnt = dead_plot_cnt + 1 end
  end
  local dead_rulers = 0
  for _, f in ipairs(engine.state.alive_factions(st)) do
    local rg = f.ruler_id and engine.state.get_general(st, f.ruler_id)
    if not rg or rg.alive == false then dead_rulers = dead_rulers + 1 end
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
  check(sc .. " zero dead officers in active_plots", dead_plot_cnt == 0, tostring(dead_plot_cnt))
  check(sc .. " zero dead rulers on living factions", dead_rulers == 0, tostring(dead_rulers))
  check(sc .. " traits strictly read-only", mutated == 0, tostring(mutated))
  print(string.format("[p67 %s T%d] dead_plots=%d dead_rulers=%d ideas=%d/%d (AI=2x6)",
    sc, st.turn_count or 0, dead_plot_cnt, dead_rulers, ideas_open, #st.factions * 6))
end

print(string.format("ROTTK-1 P67 late-era audit tests (71st suite): %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
