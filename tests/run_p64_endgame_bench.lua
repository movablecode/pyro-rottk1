-- tests/run_p64_endgame_bench.lua — P64 70th Suite: Full 6-Scenario Endgame & Stability Audit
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
local pers = engine.personality
local imp = engine.imperial
local ideas = engine.ideas

local scenarios = { "s184", "s190", "s200", "s208", "s220", "s234" }
local total_ally_turns = 0
local total_ms = 0
local emp_count = 0

for _, sc in ipairs(scenarios) do
  local t0 = os.clock()
  local st = engine.new({ player_faction = "shu", seed = 6400, scenario = sc })
  local snap = {}
  for i, g in ipairs(st.generals) do
    snap[i] = {}
    for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
  end

  local ally_turns, truce_turns = 0, 0
  local turns_run = 0
  local ok_run, err_run = pcall(function()
    for t = 1, 80 do
      if st.status ~= "playing" then break end
      engine.end_turn(st)
      turns_run = t
      for _, d in pairs(st.diplomacy or {}) do
        if type(d) == "table" then
          if d.alliance and (d.alliance_until or 0) >= (st.turn_count or 0) then ally_turns = ally_turns + 1 end
          if (d.truce_until or 0) >= (st.turn_count or 0) then truce_turns = truce_turns + 1 end
        end
      end
    end
  end)
  local wall_ms = (os.clock() - t0) * 1000
  total_ms = total_ms + wall_ms
  total_ally_turns = total_ally_turns + ally_turns

  check(sc .. " 80-turn sim completes without error", ok_run == true, tostring(err_run))

  local alive = engine.state.alive_factions(st)
  local dead_rulers, headless, bad_num = 0, 0, 0
  for _, f in ipairs(alive) do
    if not f.ruler_id then
      headless = headless + 1
    else
      local rg = engine.state.get_general(st, f.ruler_id)
      if not rg or rg.alive == false then dead_rulers = dead_rulers + 1 end
    end
  end
  for _, c in ipairs(st.cities) do
    for _, k in ipairs({ "gold", "food", "troops", "pop", "unrest" }) do
      if c[k] ~= nil and (not is_finite(c[k]) or c[k] < 0) then bad_num = bad_num + 1 end
    end
  end

  local loy_sum, loy_n, dev_sum, dev_n, amb_sum, amb_n = 0, 0, 0, 0, 0, 0
  for _, g in ipairs(st.generals) do
    if g.faction_id and g.alive ~= false then
      local l = g.loyalty or 0
      loy_sum = loy_sum + l; loy_n = loy_n + 1
      local t = pers.get(g)
      if t.principle >= 72 and t.suspicion <= 45 then dev_sum = dev_sum + l; dev_n = dev_n + 1
      elseif t.suspicion >= 65 and t.principle <= 45 then amb_sum = amb_sum + l; amb_n = amb_n + 1 end
    end
  end
  local ideas_open = 0
  for _, f in ipairs(st.factions) do
    for _, it in ipairs(ideas.list(st, f.id)) do
      if it.unlocked then ideas_open = ideas_open + 1 end
    end
  end
  local emp = imp.get_emperor(st)
  if emp ~= nil then emp_count = emp_count + 1 end

  local mutated = 0
  for i, g in ipairs(st.generals) do
    for _, ax in ipairs(pers.AXES) do
      if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
    end
  end

  check(sc .. " zero NaN/negative city stats", bad_num == 0, tostring(bad_num))
  check(sc .. " zero dead rulers", dead_rulers == 0, tostring(dead_rulers))
  check(sc .. " zero headless living factions", headless == 0, tostring(headless))
  check(sc .. " traits strictly read-only", mutated == 0, tostring(mutated))

  print(string.format("[p64 %s T%2d] status=%s fac=%d emp=%-4s bat=%3d cap=%3d truce=%3d ally=%2d loy=%.1f(%.1f/%.1f) ideas=%2d enc=%2d emg=%2d %.0fms",
    sc, turns_run, tostring(st.status), #alive, tostring(emp),
    st.stats.battles or 0, st.stats.captures or 0, truce_turns, ally_turns,
    loy_sum / math.max(1, loy_n), dev_sum / math.max(1, dev_n), amb_sum / math.max(1, amb_n),
    ideas_open, #(st.encounter_log or {}), #(st.emergent_log or {}), wall_ms))
end

check("total wall clock < 15000ms", total_ms < 15000, string.format("%.0fms", total_ms))
check("natural AI-to-AI alliances occurred (total_ally_turns > 0)", total_ally_turns > 0, tostring(total_ally_turns))
check("at least 5/6 scenarios proclaimed an Emperor", emp_count >= 5, tostring(emp_count))

print(string.format("[p64 total] wall=%.0fms emp=%d/6 ally_turns=%d", total_ms, emp_count, total_ally_turns))
print(string.format("ROTTK-1 P64 endgame benchmark tests (70th suite): %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
