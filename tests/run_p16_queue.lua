-- tests/run_p16_queue.lua — P16 unified event queue + multi-scenario soak tests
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
local eq = require("engine.event_queue")
local pers = require("engine.personality")

check("engine.event_queue exposed", engine.event_queue == eq)

-- 1. FIFO ordering & pop sets active_dialogue
local st = engine.new({ seed = 1600 })
eq.reset_turn(st)
check("initial pending == 0", eq.pending(st) == 0)

check("push #1 ok", eq.push(st, { id = "e1", title = "첫째" }) == true)
check("push #2 ok", eq.push(st, { id = "e2", title = "둘째" }) == true)
check("push #3 ok", eq.push(st, { id = "e3", title = "셋째" }) == true)
check("push #4 ok", eq.push(st, { id = "e4", title = "넷째" }) == true)
check("pending == 4", eq.pending(st) == 4)

-- 5th push hits per-turn cap (logged instead of silently lost)
local ok5, reason5 = eq.push(st, { id = "e5", title = "다섯째" })
check("5th push capped by MAX_PER_TURN", ok5 == false and reason5 == "turn_cap", tostring(reason5))
check("capped event logged", st.logs[#st.logs]:find("다섯째", 1, true) ~= nil)

local p1 = eq.pop(st)
check("FIFO pop #1 == e1", p1 and p1.id == "e1")
check("active_dialogue synced with pop head", st.active_dialogue and st.active_dialogue.id == "e1")

local rest = eq.drain(st)
check("drain returns 3 remaining in FIFO order", #rest == 3 and rest[1].id == "e2" and rest[2].id == "e3" and rest[3].id == "e4")
check("pending == 0 after drain", eq.pending(st) == 0)

-- 2. Overflow retention logs oldest instead of crashing
eq.reset_turn(st)
for i = 1, eq.MAX_QUEUE + 2 do
  eq.push(st, { id = "ov" .. i, title = "오버" .. i }, { bypass_turn_cap = true })
end
check("queue bounded at MAX_QUEUE", eq.pending(st) <= eq.MAX_QUEUE, tostring(eq.pending(st)))

-- 3. Multi-scenario / multi-faction 8-turn soak (no nil errors, no trait mutations)
for _, sc_id in ipairs({ "s184", "s190", "s200", "s208", "s220", "s234" }) do
  local ss = engine.new({ scenario = sc_id, player_faction = "shu", seed = 42 })
  local snap = {}
  for i, g in ipairs(ss.generals) do
    snap[i] = {}
    for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
  end
  local err_cnt = 0
  for _ = 1, 8 do
    ss.active_dialogue = nil
    local ok = pcall(engine.end_turn, ss)
    if not ok then err_cnt = err_cnt + 1 end
    eq.drain(ss)
    if ss.status ~= "playing" then break end
  end
  check("soak zero errors: " .. sc_id, err_cnt == 0)
  local mut = 0
  for i, g in ipairs(ss.generals) do
    for _, ax in ipairs(pers.AXES) do
      if g.traits[ax] ~= snap[i][ax] then mut = mut + 1 end
    end
  end
  check("soak traits immutable: " .. sc_id, mut == 0, tostring(mut))
end

print(string.format("ROTTK-1 P16 event queue tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
