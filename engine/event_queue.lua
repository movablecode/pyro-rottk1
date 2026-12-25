-- engine/event_queue.lua — P16: Unified FIFO event queue for dialogues, novel events, encounters & hooks
-- Traits are strictly READ-ONLY. Prevents lost events when multiple triggers fire in one turn.

local state = require("engine.state")

local M = {}

M.MAX_QUEUE = 12
M.MAX_PER_TURN = 4

local function ensure_queue(st)
  if type(st.event_queue) ~= "table" then
    st.event_queue = {}
  end
  if type(st.event_queue_turn_count) ~= "number" or st.event_queue_turn_count ~= st.event_queue_turn_count then
    st.event_queue_turn_count = 0
  end
  return st.event_queue
end

-- Reset per-turn push counter at the beginning of a turn.
function M.reset_turn(st)
  if not st then return end
  ensure_queue(st)
  st.event_queue_turn_count = 0
end

-- Push an event into the FIFO queue. Overflow or excess per-turn events are logged safely (never lost silently).
function M.push(st, ev, opts)
  if not st or not ev then return false, "invalid event" end
  local q = ensure_queue(st)
  local bypass = opts and opts.bypass_turn_cap == true
  if not bypass and (st.event_queue_turn_count or 0) >= M.MAX_PER_TURN then
    local label = (type(ev) == "table" and (ev.title or ev.id or ev.action_label)) or "event"
    state.log(st, "[큐 생략] " .. tostring(label))
    return false, "turn_cap"
  end
  if #q >= M.MAX_QUEUE then
    local oldest = table.remove(q, 1)
    local olabel = (type(oldest) == "table" and (oldest.title or oldest.id or oldest.action_label)) or "event"
    state.log(st, "[큐 보관] " .. tostring(olabel))
  end
  q[#q + 1] = ev
  st.event_queue_turn_count = (st.event_queue_turn_count or 0) + 1
  if opts and opts.auto_activate and not st.active_dialogue then
    return true, M.pop(st)
  end
  return true, ev
end

-- Pop the FIFO head event. By default sets st.active_dialogue = head for backward compatibility.
function M.pop(st, opts)
  if not st then return nil end
  local q = ensure_queue(st)
  if #q == 0 then return nil end
  local head = table.remove(q, 1)
  if not opts or opts.set_active ~= false then
    if type(head) == "table" then
      st.active_dialogue = head.dialogue or head
    end
  end
  return head
end

function M.pending(st)
  if not st or type(st.event_queue) ~= "table" then return 0 end
  return #st.event_queue
end

function M.drain(st)
  if not st then return {} end
  local q = ensure_queue(st)
  local out = {}
  for i = 1, #q do
    out[i] = q[i]
  end
  st.event_queue = {}
  return out
end

return M
