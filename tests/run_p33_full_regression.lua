-- tests/run_p33_full_regression.lua — P33 Full 40-Turn Campaign Regression & Save Persistence Audit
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
local save = engine.save
local pers = engine.personality
local imp = engine.imperial
local ideas = engine.ideas

-- 1. Backward compatibility: old save missing player_captures & stats
local st_old = engine.new({ player_faction = "shu", seed = 3301, scenario = "s190" })
st_old.stats = { battles = 10, captures = 3, losses = 1 } -- no player_captures
local loaded_old, err_old = save.loads(save.dumps(st_old))
check("old save missing player_captures loads cleanly", loaded_old ~= nil, tostring(err_old))
check("player_captures defaults to 0", loaded_old.stats and loaded_old.stats.player_captures == 0)
check("existing captures preserved", loaded_old.stats and loaded_old.stats.captures == 3)

local st_nostats = engine.new({ player_faction = "shu", seed = 3302, scenario = "s190" })
st_nostats.stats = nil
local loaded_ns = save.loads(save.dumps(st_nostats))
check("save missing st.stats initializes safely",
  type(loaded_ns.stats) == "table" and loaded_ns.stats.captures == 0 and loaded_ns.stats.player_captures == 0)

-- 2. Full 40-turn live campaign on s190 with save/load at turn 20 & turn 40
local st = engine.new({ player_faction = "shu", seed = 3333, scenario = "s190" })
local snap = {}
for i, g in ipairs(st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

local function audit_state(s, label)
  local battles = (s.stats and s.stats.battles) or 0
  local captures = (s.stats and s.stats.captures) or 0
  local pcaps = (s.stats and s.stats.player_captures) or 0
  check(label .. " captures >= player_captures", captures >= pcaps,
    string.format("cap=%d pcap=%d", captures, pcaps))
  check(label .. " battles > 0", battles > 0, tostring(battles))

  local bad_num = 0
  for _, c in ipairs(s.cities or {}) do
    for _, k in ipairs({ "gold", "food", "troops", "pop", "unrest" }) do
      if c[k] ~= nil and (not is_finite(c[k]) or c[k] < 0) then bad_num = bad_num + 1 end
    end
  end
  for _, f in ipairs(s.factions or {}) do
    local leg = imp.get_legitimacy(s, f.id)
    if not is_finite(leg) or leg < 0 or leg > 100 then bad_num = bad_num + 1 end
  end
  check(label .. " zero NaN/inf/negative resources", bad_num == 0, tostring(bad_num))

  check(label .. " event_queue bounded <= 12", #(s.event_queue or {}) <= 12, tostring(#(s.event_queue or {})))
  check(label .. " emergent_log bounded <= 60", #(s.emergent_log or {}) <= 60, tostring(#(s.emergent_log or {})))
  check(label .. " encounter_log bounded <= 40", #(s.encounter_log or {}) <= 40, tostring(#(s.encounter_log or {})))

  local alive = engine.state.alive_factions(s)
  local orphan = 0
  for _, f in ipairs(alive) do
    local has_g = false
    for _, g in ipairs(s.generals or {}) do
      if g.faction_id == f.id and g.alive ~= false then has_g = true; break end
    end
    if not has_g then orphan = orphan + 1 end
  end
  check(label .. " every living faction has >= 1 alive officer", orphan == 0, tostring(orphan))

  local mutated = 0
  for i, g in ipairs(s.generals) do
    for _, ax in ipairs(pers.AXES) do
      if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
    end
  end
  check(label .. " traits strictly read-only", mutated == 0, tostring(mutated))
end

local function assert_roundtrip(s, label)
  local pre_bat = s.stats.battles or 0
  local pre_cap = s.stats.captures or 0
  local pre_pcap = s.stats.player_captures or 0
  local pre_eq = #(s.event_queue or {})
  local pre_enc = #(s.encounter_log or {})
  local pre_emg = #(s.emergent_log or {})
  local pre_leg = imp.get_legitimacy(s, "shu")
  local pre_emp = imp.get_emperor(s)
  local pre_ideas = #ideas.list(s, "shu")

  local dump = save.dumps(s)
  local l, err = save.loads(dump)
  check(label .. " save/load succeeds", l ~= nil, tostring(err))
  check(label .. " stats preserved across save/load",
    l.stats.battles == pre_bat and l.stats.captures == pre_cap and l.stats.player_captures == pre_pcap)
  check(label .. " queues/logs preserved",
    #(l.event_queue or {}) == pre_eq and #(l.encounter_log or {}) == pre_enc and #(l.emergent_log or {}) == pre_emg)
  check(label .. " imperial & ideas preserved",
    imp.get_legitimacy(l, "shu") == pre_leg and imp.get_emperor(l) == pre_emp and #ideas.list(l, "shu") == pre_ideas)
  return l
end

-- Turn 1..20
local ok20, err20 = pcall(function()
  for _ = 1, 20 do
    if st.status ~= "playing" then break end
    engine.end_turn(st)
  end
end)
check("turns 1..20 complete cleanly", ok20 == true, tostring(err20))
audit_state(st, "T20")
st = assert_roundtrip(st, "T20")

-- Turn 21..40
local ok40, err40 = pcall(function()
  for _ = 1, 20 do
    if st.status ~= "playing" then break end
    engine.end_turn(st)
  end
end)
check("turns 21..40 complete cleanly", ok40 == true, tostring(err40))
audit_state(st, "T40")
st = assert_roundtrip(st, "T40")

print(string.format("[regression s190] turns=%d battles=%d captures=%d player_captures=%d alive=%d",
  st.turn_count or 0, st.stats.battles or 0, st.stats.captures or 0,
  st.stats.player_captures or 0, #engine.state.alive_factions(st)))
print(string.format("ROTTK-1 P33 full regression tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
