-- engine/emergent.lua — P9: Trait-driven emergent autonomous actions & spontaneous lines
-- Traits (6 MBTI axes) are strictly READ-ONLY. Emergence comes from probabilities,
-- contextual action selection, and character-specific dialogue pools.

local state = require("engine.state")
local personality = require("engine.personality")
local lines_data = require("data.emergent_lines")

local M = {}

local MAX_LOG_ENTRIES = 60
local MAX_EVENTS_PER_TURN = 6

local ACTION_EFFECTS = {
  dominance = { kind = "ambition_move", loyalty = -1, troops = 80, gold = 0, rel_delta = -2 },
  daring    = { kind = "bold_sortie",   loyalty = 0,  troops = 50, gold = -20, rel_delta = 1 },
  cold      = { kind = "intel_plan",    loyalty = 1,  troops = 0,  gold = 40,  rel_delta = 0 },
  principle = { kind = "oath_pledge",   loyalty = 2,  troops = 0,  gold = 0,   rel_delta = 3 },
  suspicion = { kind = "guard_watch",   loyalty = -1, troops = 0,  gold = 20,  rel_delta = -3 },
  social    = { kind = "fellowship",    loyalty = 1,  troops = 0,  gold = -10, rel_delta = 4 },
}

local function clamp(v, lo, hi)
  v = tonumber(v) or lo
  if v ~= v then return lo end
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

-- Deterministic probability of spontaneous action based on trait intensity (read-only).
function M.action_weight(g, axis)
  local t = personality.get(g)
  local v = tonumber(t[axis]) or 50
  -- Values above 50 strongly favor the axis; below 50 stay rare.
  return math.max(5, math.floor((v * v) / 100))
end

-- Pick the emergent axis for a general using deterministic RNG weighted by their 6 axes.
function M.pick_axis(st, g)
  local weights = {}
  local total = 0
  for _, ax in ipairs(personality.AXES) do
    local w = M.action_weight(g, ax)
    weights[#weights + 1] = { axis = ax, w = w }
    total = total + w
  end
  local roll = (st and st.rng and st.rng:range(1, math.max(1, total))) or 1
  local acc = 0
  for _, item in ipairs(weights) do
    acc = acc + item.w
    if roll <= acc then
      return item.axis
    end
  end
  return personality.AXES[1]
end

local function pick_line(st, g, axis)
  local famous_pool = lines_data.FAMOUS and lines_data.FAMOUS[g.name]
  if famous_pool and #famous_pool > 0 then
    local use_famous = (st.rng and st.rng:range(1, 100) or 1) <= 65
    if use_famous then
      local idx = st.rng and st.rng:range(1, #famous_pool) or 1
      return famous_pool[idx]
    end
  end
  local pool = lines_data.BY_AXIS and lines_data.BY_AXIS[axis]
  if pool and #pool > 0 then
    local idx = st.rng and st.rng:range(1, #pool) or 1
    return pool[idx]
  end
  return { line = "상황을 지켜보며 때를 기다리겠다.", followup = "조용히 시간이 흘렀다.", action_label = "관망" }
end

local function pick_peer(st, g)
  local peers = {}
  for _, other in ipairs(st.generals or {}) do
    if other.alive ~= false and other.id ~= g.id and other.faction_id == g.faction_id and other.city_id == g.city_id then
      peers[#peers + 1] = other
    end
  end
  if #peers == 0 then return nil end
  local idx = st.rng and st.rng:range(1, #peers) or 1
  return peers[idx]
end

-- Deterministic trait-combo classification for richer emergent actions (read-only).
function M.pick_combo(g)
  local t = personality.get(g)
  if t.social >= 68 and t.dominance >= 68 then
    return { kind = "faction_rally", label = "파벌 규합", line = "뜻을 같이할 동료들을 모아 세력 내 발언력을 키우겠소." }
  elseif t.suspicion >= 72 and t.cold >= 62 then
    return { kind = "counter_intel", label = "첩보 정탐", line = "이웃 성의 밀정과 동향을 은밀히 파헤치고 있습니다." }
  elseif t.daring >= 74 and t.principle <= 45 then
    return { kind = "rogue_sortie", label = "독단 출진", line = "기회를 보고 가만히 있을 순 없소. 내가 먼저 치고 나가겠다!" }
  elseif t.principle >= 72 and t.cold <= 45 then
    return { kind = "loyal_sacrifice", label = "의리 결행", line = "위험해도 의리상 외면할 수 없으니 제가 앞장서겠습니다." }
  end
  return nil
end

local function apply_event(st, g, axis, entry, peer)
  local eff = ACTION_EFFECTS[axis] or ACTION_EFFECTS.cold
  local combo = M.pick_combo(g)
  local use_combo = combo and st.rng and (st.rng:range(1, 100) <= 35)
  local act_kind = use_combo and combo.kind or eff.kind
  local act_label = use_combo and combo.label or entry.action_label
  local act_line = use_combo and combo.line or entry.line
  if eff.loyalty ~= 0 then
    g.loyalty = clamp((g.loyalty or 70) + eff.loyalty, 1, 100)
  end
  local city = g.city_id and state.get_city(st, g.city_id) or nil
  if city then
    if eff.troops ~= 0 then
      city.troops = math.max(0, (city.troops or 0) + eff.troops)
    end
    if eff.gold ~= 0 then
      city.gold = math.max(0, (city.gold or 0) + eff.gold)
    end
  end
  -- Optional relation nudge via P5 intrigue (never touches traits)
  if peer and eff.rel_delta ~= 0 then
    local oki, intr = pcall(require, "engine.intrigue")
    if oki and type(intr.get_relation) == "function" and type(intr.set_relation) == "function" then
      local cur = intr.get_relation(st, g.id, peer.id)
      local score = (type(cur) == "table" and cur.score) or 0
      local kind = (type(cur) == "table" and cur.kind) or (eff.rel_delta > 0 and "friend" or "rival")
      pcall(intr.set_relation, st, g.id, peer.id, kind, clamp(score + eff.rel_delta, -100, 100))
    end
  end

  local ev = {
    year = st.year or 190,
    month = st.month or 1,
    turn = st.turn_count or 0,
    general_id = g.id,
    general_name = g.name,
    faction_id = g.faction_id,
    city_id = g.city_id,
    peer_id = peer and peer.id or nil,
    peer_name = peer and peer.name or nil,
    axis = axis,
    axis_label = personality.LABELS[axis] or axis,
    action_kind = act_kind,
    action_label = act_label,
    line = act_line,
    followup = entry.followup,
  }
  return ev
end

-- Run one monthly tick of emergent autonomous character actions.
-- Returns array of emergent events produced this turn.
function M.tick_turn(st)
  if not st or not st.generals then return {} end
  st.emergent_log = st.emergent_log or {}

  local active_generals = {}
  for _, g in ipairs(st.generals) do
    if g.alive ~= false and g.faction_id and g.city_id then
      active_generals[#active_generals + 1] = g
    end
  end
  if #active_generals == 0 then return {} end

  local produced = {}
  local attempts = math.min(#active_generals, MAX_EVENTS_PER_TURN * 2)
  for _ = 1, attempts do
    if #produced >= MAX_EVENTS_PER_TURN then break end
    local idx = st.rng and st.rng:range(1, #active_generals) or 1
    local g = active_generals[idx]
    -- Base 40% chance per sampled officer to act spontaneously this turn
    local act_roll = st.rng and st.rng:range(1, 100) or 1
    if act_roll <= 40 then
      local axis = M.pick_axis(st, g)
      local entry = pick_line(st, g, axis)
      local peer = pick_peer(st, g)
      local ev = apply_event(st, g, axis, entry, peer)
      produced[#produced + 1] = ev
      st.emergent_log[#st.emergent_log + 1] = ev
      state.log(st, string.format("[%s·%s] %s: %s",
        ev.axis_label, ev.action_label, ev.general_name, ev.line))
    end
  end

  while #st.emergent_log > MAX_LOG_ENTRIES do
    table.remove(st.emergent_log, 1)
  end
  return produced
end

function M.events_since(st, n)
  local log = (st and st.emergent_log) or {}
  local count = tonumber(n) or 10
  if count <= 0 or #log == 0 then return {} end
  local start = math.max(1, #log - count + 1)
  local out = {}
  for i = start, #log do
    out[#out + 1] = log[i]
  end
  return out
end

return M
