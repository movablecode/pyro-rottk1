-- tests/run_p38_event_triggers.lua — P38 Live Event-Trigger & Narrative Pipeline Audit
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

local function count_keys(t)
  if type(t) ~= "table" then return 0 end
  local n = 0
  for _ in pairs(t) do n = n + 1 end
  return n
end

local function is_finite(v)
  return type(v) == "number" and v == v and v ~= math.huge and v ~= -math.huge
end

local engine = require("engine")
local pers = engine.personality

local scenarios = { "s184", "s190", "s208" }
local total_emg, total_enc = 0, 0

for _, sc in ipairs(scenarios) do
  local st = engine.new({ player_faction = "shu", seed = 3800, scenario = sc })
  local snap = {}
  local age_snap = {}
  for i, g in ipairs(st.generals) do
    snap[i] = {}
    for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
    if g.age then age_snap[g.id] = g.age end
  end

  local eq_max_seen = 0
  local ok_run, err_run = pcall(function()
    for _ = 1, 20 do
      if st.status ~= "playing" then break end
      engine.end_turn(st)
      local qn = #(st.event_queue or {})
      if qn > eq_max_seen then eq_max_seen = qn end
    end
  end)
  check(sc .. " 20-turn trigger audit runs without error", ok_run == true, tostring(err_run))

  local n_emg = #(st.emergent_log or {})
  local n_enc = #(st.encounter_log or {})
  local n_nov = count_keys(st.seen_novel_events)
  local n_eq = #(st.event_queue or {})
  local n_bat = (st.stats and st.stats.battles) or 0
  local n_cap = (st.stats and st.stats.captures) or 0
  total_emg = total_emg + n_emg
  total_enc = total_enc + n_enc

  local aged = 0
  for _, g in ipairs(st.generals) do
    if g.alive ~= false and age_snap[g.id] and g.age and g.age >= age_snap[g.id] + 1 then
      aged = aged + 1
    end
  end

  print(string.format("[triggers %s] emg=%d enc=%d novel=%d eq_cur=%d eq_max=%d aged=%d bat=%d cap=%d",
    sc, n_emg, n_enc, n_nov, n_eq, eq_max_seen, aged, n_bat, n_cap))

  check(sc .. " emergent_log > 0", n_emg > 0, tostring(n_emg))
  check(sc .. " encounter_log > 0", n_enc > 0, tostring(n_enc))
  check(sc .. " lifecycle age progression works (aged > 0)", aged > 0, tostring(aged))
  check(sc .. " event_queue bounded <= 12", n_eq <= 12, tostring(n_eq))
  check(sc .. " emergent_log bounded <= 60", n_emg <= 60, tostring(n_emg))
  check(sc .. " encounter_log bounded <= 40", n_enc <= 40, tostring(n_enc))

  local bad_num = 0
  for _, c in ipairs(st.cities or {}) do
    for _, k in ipairs({ "gold", "food", "troops", "pop", "unrest" }) do
      if c[k] ~= nil and (not is_finite(c[k]) or c[k] < 0) then bad_num = bad_num + 1 end
    end
  end
  check(sc .. " zero NaN/inf/negative city stats", bad_num == 0, tostring(bad_num))

  local mutated = 0
  for i, g in ipairs(st.generals) do
    for _, ax in ipairs(pers.AXES) do
      if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
    end
  end
  check(sc .. " traits strictly read-only", mutated == 0, tostring(mutated))
end

check("total emergent_log > 0", total_emg > 0, tostring(total_emg))
check("total encounter_log > 0", total_enc > 0, tostring(total_enc))

print(string.format("ROTTK-1 P38 event trigger audit tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
