-- engine/personality.lua — MBTI-style 6-axis personality engine & derived tendencies (v0.122.7)

local traits_data = require("data.traits")

local M = {}

M.AXES = traits_data.AXES
M.LABELS = traits_data.LABELS
M.POLES = traits_data.POLES

-- Backward-compatible mapping when legacy callers invoke adjust() with old axis names.
local LEGACY_TO_NEW = {
  loyalty     = { axis = "principle", sign = 1 },
  ambition    = { axis = "dominance", sign = 1 },
  benevolence = { axis = "social",    sign = 1 },
  scheme      = { axis = "suspicion", sign = 1 },
  valor       = { axis = "daring",    sign = 1 },
  cunning     = { axis = "cold",      sign = 1 },
}

local VALID_AXIS = {}
for _, a in ipairs(M.AXES) do VALID_AXIS[a] = true end

local function clamp(v, lo, hi)
  v = tonumber(v) or lo
  if v ~= v then return lo end
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

local function clamp_trait(v)
  return math.floor(clamp(v, 0, 100) + 0.5)
end

local function default_traits()
  return {
    social    = 50,
    daring    = 50,
    cold      = 50,
    principle = 50,
    dominance = 50,
    suspicion = 50,
  }
end

-- Assign g.traits to all generals lacking them (preserves existing new-axis traits).
function M.init_traits(st)
  if not st or type(st.generals) ~= "table" then return 0 end
  local count = 0
  for _, g in ipairs(st.generals) do
    local has_new = type(g.traits) == "table" and g.traits.social ~= nil and g.traits.principle ~= nil
    if not has_new then
      g.traits = traits_data.assign(g, st.rng)
      count = count + 1
    else
      for _, axis in ipairs(M.AXES) do
        g.traits[axis] = clamp_trait(g.traits[axis] ~= nil and g.traits[axis] or 50)
      end
    end
  end
  return count
end

-- Safe read of g.traits (never returns nil).
function M.get(g)
  if not g or type(g.traits) ~= "table" then
    return default_traits()
  end
  local out = {}
  for _, axis in ipairs(M.AXES) do
    out[axis] = clamp_trait(g.traits[axis] ~= nil and g.traits[axis] or 50)
  end
  return out
end

-- Compute derived classic Three Kingdoms tendencies (0..100) from the 6 MBTI-like axes.
function M.derived(g)
  local t = M.get(g)
  return {
    loyalty     = clamp_trait(0.45 * t.principle + 0.30 * (100 - t.suspicion) + 0.25 * (100 - t.dominance)),
    ambition    = clamp_trait(0.60 * t.dominance + 0.40 * t.daring),
    benevolence = clamp_trait(0.40 * t.social + 0.35 * t.principle + 0.25 * (100 - t.cold)),
    scheme      = clamp_trait(0.40 * t.cold + 0.35 * t.suspicion + 0.25 * (100 - t.principle)),
    valor       = clamp_trait(0.60 * t.daring + 0.40 * (100 - t.cold)),
    cunning     = clamp_trait(0.55 * t.cold + 0.45 * t.suspicion),
  }
end

-- [DEV/TEST ONLY] Adjust a trait axis clamped to [0, 100].
-- Owner rule (v0.122.7+): Traits are READ-ONLY during gameplay.
-- Game logic, events, dialogues, and turn ticks MUST NOT call adjust().
function M.adjust(g, axis, delta)
  if not g then return nil end
  local target_axis = axis
  local sign = 1
  if not VALID_AXIS[target_axis] then
    local mapped = LEGACY_TO_NEW[axis]
    if not mapped then return nil end
    target_axis = mapped.axis
    sign = mapped.sign
  end
  if type(g.traits) ~= "table" then
    g.traits = traits_data.assign(g, nil)
  end
  local nv = clamp_trait((tonumber(g.traits[target_axis]) or 50) + (tonumber(delta) or 0) * sign)
  g.traits[target_axis] = nv
  return nv
end

-- Return dominant axis, Korean label, and value among the 6 new axes.
function M.dominant(g)
  local t = M.get(g)
  local best_axis = M.AXES[1]
  local best_val = t[best_axis] or 0
  for i = 2, #M.AXES do
    local a = M.AXES[i]
    local v = t[a] or 0
    if v > best_val then
      best_axis = a
      best_val = v
    end
  end
  return best_axis, M.LABELS[best_axis] or best_axis, best_val
end

-- Map derived tendencies into gameplay behavior modifiers (backward-compatible return keys).
function M.tendencies(g)
  local d = M.derived(g)
  local rebel_risk = clamp((d.ambition - d.loyalty * 0.8 + d.scheme * 0.35) / 100, 0, 1)
  local domestic_bonus = clamp((d.benevolence * 0.5 + d.cunning * 0.35 + d.loyalty * 0.15 - 50) / 200, -0.25, 0.25)
  local battle_bonus = clamp((d.valor * 0.55 + d.cunning * 0.30 + d.ambition * 0.15 - 50) / 200, -0.25, 0.25)
  local loyalty_drift = clamp(math.floor(((d.loyalty - d.ambition * 0.55 - d.scheme * 0.35) + 15) / 30), -3, 3)
  local public_order_bonus = clamp(math.floor((d.benevolence - 45) / 15), -3, 4)

  local dom_axis = M.dominant(g)
  local tone_map = {
    social    = "warm",
    daring    = "bold",
    cold      = "calculating",
    principle = "honorable",
    dominance = "ambitious",
    suspicion = "guarded",
  }

  return {
    rebel_risk         = rebel_risk,
    domestic_bonus     = domestic_bonus,
    battle_bonus       = battle_bonus,
    loyalty_drift      = loyalty_drift,
    public_order_bonus = public_order_bonus,
    speech_tone        = tone_map[dom_axis] or "measured",
  }
end

-- [READ-ONLY] Traits are fixed at character creation and never drift during gameplay.
-- Emergent variety comes from action probabilities, dialogue choices, and tendencies — not mutating traits.
function M.drift_turn(_st)
  return 0
end

return M
