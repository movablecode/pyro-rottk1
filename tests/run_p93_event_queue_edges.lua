-- tests/run_p93_event_queue_edges.lua — P93: Event Queue FIFO/Cap & Log Bounds Audit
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

local function is_valid_utf8(s)
  if type(s) ~= "string" then return true end
  local i, len = 1, #s
  while i <= len do
    local b = s:byte(i)
    if b < 0x80 then i = i + 1
    elseif b >= 0xC2 and b <= 0xDF then
      local b2 = s:byte(i + 1)
      if not b2 or b2 < 0x80 or b2 > 0xBF then return false end
      i = i + 2
    elseif b >= 0xE0 and b <= 0xEF then
      local b2, b3 = s:byte(i + 1), s:byte(i + 2)
      if not b2 or not b3 or b2 < 0x80 or b2 > 0xBF or b3 < 0x80 or b3 > 0xBF then return false end
      i = i + 3
    elseif b >= 0xF0 and b <= 0xF4 then
      local b2, b3, b4 = s:byte(i + 1), s:byte(i + 2), s:byte(i + 3)
      if not b2 or not b3 or not b4 or b2 < 0x80 or b2 > 0xBF or b3 < 0x80 or b3 > 0xBF or b4 < 0x80 or b4 > 0xBF then return false end
      i = i + 4
    else return false end
  end
  return true
end

local engine = require("engine")
local eq = require("engine.event_queue")
local save = engine.save
local pers = engine.personality
local traits_data = require("data.traits")

local famous_count = 0
for _ in pairs(traits_data.FAMOUS or {}) do famous_count = famous_count + 1 end
check("data.traits FAMOUS count == 129", famous_count == 129, tostring(famous_count))

-- 1. Direct FIFO / MAX_QUEUE (12) / MAX_PER_TURN (4) / nil guards
do
  check("MAX_QUEUE == 12", eq.MAX_QUEUE == 12, tostring(eq.MAX_QUEUE))
  check("MAX_PER_TURN == 4", eq.MAX_PER_TURN == 4, tostring(eq.MAX_PER_TURN))
  check("push(nil st) returns false", eq.push(nil, { id = "e1" }) == false)
  check("push(nil ev) returns false", eq.push({}, nil) == false)
  check("pop(nil st) returns nil", eq.pop(nil) == nil)
  check("pending(nil st) returns 0", eq.pending(nil) == 0)
  check("drain(nil st) returns empty table", type(eq.drain(nil)) == "table" and #eq.drain(nil) == 0)

  local st = engine.new({ scenario = "s190", player_faction = "shu", seed = 9301 })
  eq.drain(st)
  eq.reset_turn(st)
  local pushed, capped = 0, 0
  for i = 1, 8 do
    local ok, reason = eq.push(st, { id = "t" .. i, title = "테스트 " .. i })
    if ok then pushed = pushed + 1
    elseif reason == "turn_cap" then capped = capped + 1 end
  end
  check("MAX_PER_TURN caps pushes at 4", pushed == 4 and capped == 4, pushed .. "/" .. capped)

  -- Fill beyond MAX_QUEUE using bypass_turn_cap
  for i = 1, 20 do
    eq.push(st, { id = "q" .. i, title = "큐 " .. i }, { bypass_turn_cap = true })
  end
  check("event_queue never exceeds MAX_QUEUE (12)", eq.pending(st) <= eq.MAX_QUEUE, tostring(eq.pending(st)))
  local head = eq.pop(st, { set_active = false })
  check("FIFO drops oldest when overflowing", head ~= nil and head.id == "q9", head and head.id or "nil")

  -- Save/load preserves event_queue cleanly
  local before_n = eq.pending(st)
  local loaded = save.loads(save.dumps(st))
  check("save/load preserves event_queue length", loaded ~= nil and eq.pending(loaded) == before_n,
    tostring(loaded and eq.pending(loaded)) .. " vs " .. tostring(before_n))

  -- Malformed event_queue in save data handled safely
  local bad_loaded = save.loads("return { event_queue = 'not_a_table', event_queue_turn_count = 0/0 }")
  check("loads sanitizes malformed event_queue",
    bad_loaded ~= nil and type(bad_loaded.event_queue) == "table" and bad_loaded.event_queue_turn_count == 0)
end

-- 2. 36-turn narrative/queue/log bounds across s190 and s208
for _, sc in ipairs({ { id = "s190", seed = 9302 }, { id = "s208", seed = 9303 } }) do
  local st = engine.new({ scenario = sc.id, player_faction = "shu", seed = sc.seed })
  local snap = {}
  for _, g in ipairs(st.generals) do
    snap[g.id] = {}
    for _, ax in ipairs(pers.AXES) do snap[g.id][ax] = g.traits[ax] end
  end

  local q_overflow, bad_utf8, empty_title = 0, 0, 0
  local max_q, max_emg, max_enc, max_log = 0, 0, 0, 0

  for _ = 1, 36 do
    if st.status ~= "playing" then break end
    engine.turn.end_turn(st)

    local qn = eq.pending(st)
    if qn > max_q then max_q = qn end
    if qn > eq.MAX_QUEUE then q_overflow = q_overflow + 1 end

    for _, ev in ipairs(st.event_queue or {}) do
      if type(ev) == "table" then
        local title = ev.title or ev.id or ev.action_label
        if type(title) == "string" then
          if #title == 0 then empty_title = empty_title + 1 end
          if not is_valid_utf8(title) then bad_utf8 = bad_utf8 + 1 end
        end
      end
    end

    local emg_n = #(st.emergent_log or {})
    local enc_n = #(st.encounter_log or {})
    local log_n = #(st.logs or {})
    if emg_n > max_emg then max_emg = emg_n end
    if enc_n > max_enc then max_enc = enc_n end
    if log_n > max_log then max_log = log_n end
  end

  print(string.format("[p93 %s] max_q=%d max_emg=%d max_enc=%d max_log=%d bad_utf8=%d",
    sc.id, max_q, max_emg, max_enc, max_log, bad_utf8))

  check(sc.id .. " event_queue never exceeds MAX_QUEUE", q_overflow == 0, tostring(max_q))
  check(sc.id .. " queued events have non-empty titles", empty_title == 0, tostring(empty_title))
  check(sc.id .. " queued events valid UTF-8", bad_utf8 == 0, tostring(bad_utf8))
  check(sc.id .. " emergent_log bounded (<=60)", max_emg <= 60, tostring(max_emg))
  check(sc.id .. " encounter_log bounded (<=40)", max_enc <= 40, tostring(max_enc))
  check(sc.id .. " logs bounded (<=200)", max_log <= 200, tostring(max_log))

  local mutated = 0
  for _, g in ipairs(st.generals) do
    for _, ax in ipairs(pers.AXES) do
      if g.traits[ax] ~= snap[g.id][ax] then mutated = mutated + 1 end
    end
  end
  check(sc.id .. " traits strictly read-only", mutated == 0, tostring(mutated))
end

print(string.format("ROTTK-1 P93 event queue bounds audit: %d passed, %d failed (traits=%d)",
  pass, fail, famous_count))
os.exit(fail == 0 and 0 or 1)
