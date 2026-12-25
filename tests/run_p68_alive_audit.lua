-- tests/run_p68_alive_audit.lua — P68 Dead-Officer Leak Audit Across Subsystems (72nd Suite)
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
local per = engine.personnel
local emg = engine.emergent

-- 1. Direct unit check: personnel.free_officers skips dead officers
local st_u = engine.new({ player_faction = "shu", seed = 6801, scenario = "s208" })
local cid = st_u.cities[1].id
st_u.generals[#st_u.generals + 1] = {
  id = "dead_free_test", name = "고인재야", city_id = cid, faction_id = nil,
  alive = false, loyalty = 60, stats = { war = 50, int = 50, pol = 50, ldr = 50, cha = 50 },
}
local frees = per.free_officers(st_u, cid)
local found_dead_free = false
for _, g in ipairs(frees) do
  if g.id == "dead_free_test" then found_dead_free = true; break end
end
check("personnel.free_officers excludes dead officers", found_dead_free == false)

-- 2. Direct unit check: personnel.tick skips dead officers (loyalty & defection unchanged)
local dead_loy = {
  id = "dead_loy_test", name = "고인장수", city_id = cid, faction_id = "wei",
  alive = false, loyalty = 15, stats = { war = 50, int = 50, pol = 50, ldr = 50, cha = 50 },
  traits = { social = 50, daring = 50, cold = 50, principle = 50, dominance = 50, suspicion = 50 },
}
st_u.generals[#st_u.generals + 1] = dead_loy
for _ = 1, 20 do per.tick(st_u) end
check("personnel.tick leaves dead officer untouched",
  dead_loy.faction_id == "wei" and dead_loy.loyalty == 15)

-- 3. 60-turn live audit on s208 & s220: zero dead officers in encounters, emergent, active_plots
for _, sc in ipairs({ "s208", "s220" }) do
  local st = engine.new({ player_faction = "shu", seed = 6810, scenario = sc })
  local snap = {}
  for i, g in ipairs(st.generals) do
    snap[i] = {}
    for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
  end

  local dead_at_turn = {}
  local dead_in_enc, dead_in_emg = 0, 0
  for _ = 1, 60 do
    if st.status ~= "playing" then break end
    local enc_prev = #(st.encounter_log or {})
    local emg_prev = #(st.emergent_log or {})
    -- Snapshot who is ALREADY dead before this turn ticks
    dead_at_turn = {}
    for _, g in ipairs(st.generals) do
      if g.alive == false then dead_at_turn[g.id] = true end
    end
    engine.end_turn(st)
    for i = enc_prev + 1, #(st.encounter_log or {}) do
      local ev = st.encounter_log[i]
      if ev and ((ev.actor_id and dead_at_turn[ev.actor_id]) or (ev.peer_id and dead_at_turn[ev.peer_id])) then
        dead_in_enc = dead_in_enc + 1
      end
    end
    for i = emg_prev + 1, #(st.emergent_log or {}) do
      local ev = st.emergent_log[i]
      if ev and ((ev.general_id and dead_at_turn[ev.general_id]) or (ev.peer_id and dead_at_turn[ev.peer_id])) then
        dead_in_emg = dead_in_emg + 1
      end
    end
  end

  local dead_in_plots = 0
  for _, p in ipairs(st.active_plots or {}) do
    local g = engine.state.get_general(st, p.leader_id)
    if not g or g.alive == false then dead_in_plots = dead_in_plots + 1 end
  end

  local mutated = 0
  for i, g in ipairs(st.generals) do
    for _, ax in ipairs(pers.AXES) do
      if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
    end
  end

  check(sc .. " zero dead officers in new encounters", dead_in_enc == 0, tostring(dead_in_enc))
  check(sc .. " zero dead officers in new emergent events", dead_in_emg == 0, tostring(dead_in_emg))
  check(sc .. " zero dead officers in active_plots", dead_in_plots == 0, tostring(dead_in_plots))
  check(sc .. " traits strictly read-only", mutated == 0, tostring(mutated))
  print(string.format("[p68 %s T%d] dead_enc=%d dead_emg=%d dead_plots=%d",
    sc, st.turn_count or 0, dead_in_enc, dead_in_emg, dead_in_plots))
end

print(string.format("ROTTK-1 P68 alive audit tests (72nd suite): %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
