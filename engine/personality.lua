-- engine/personality.lua — 6-axis personality trait engine (P1, v0.122.0)

local traits_data = require("data.traits")

local M = {}

M.AXES = traits_data.AXES
M.LABELS = traits_data.LABELS
M.HANJA = traits_data.HANJA

local function clamp(v, lo, hi)
  v = tonumber(v) or lo
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

local function clamp_trait(v)
  return math.floor(clamp(v, 0, 100) + 0.5)
end

local function default_traits()
  return {
    ambition    = 50,
    loyalty     = 50,
    valor       = 50,
    cunning     = 50,
    benevolence = 50,
    scheme      = 50,
  }
end

-- Assign g.traits to all generals lacking them (preserves existing traits).
function M.init_traits(st)
  if not st or type(st.generals) ~= "table" then return 0 end
  local count = 0
  for _, g in ipairs(st.generals) do
    if type(g.traits) ~= "table" then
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

-- Adjust a single trait axis clamped to [0, 100].
function M.adjust(g, axis, delta)
  if not g then return nil end
  local valid = false
  for _, a in ipairs(M.AXES) do
    if a == axis then valid = true; break end
  end
  if not valid then return nil end
  if type(g.traits) ~= "table" then
    g.traits = traits_data.assign(g, nil)
  end
  local nv = clamp_trait((tonumber(g.traits[axis]) or 50) + (tonumber(delta) or 0))
  g.traits[axis] = nv
  return nv
end

-- Return dominant axis, Korean label, and value.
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

-- Map 6-axis traits into gameplay behavior tendencies.
-- Formulas:
--   rebel_risk         = clamp((ambition - loyalty * 0.8 + scheme * 0.35) / 100, 0, 1)
--   domestic_bonus     = clamp((benevolence * 0.5 + cunning * 0.35 + loyalty * 0.15 - 50) / 200, -0.25, 0.25)
--   battle_bonus       = clamp((valor * 0.55 + cunning * 0.30 + ambition * 0.15 - 50) / 200, -0.25, 0.25)
--   loyalty_drift      = clamp(math.floor(((loyalty - ambition * 0.55 - scheme * 0.35) + 15) / 30), -3, 3)
--   public_order_bonus = clamp(math.floor((benevolence - 45) / 15), -3, 4)
--   speech_tone        = dominant personality archetype string
function M.tendencies(g)
  local t = M.get(g)
  local rebel_risk = clamp((t.ambition - t.loyalty * 0.8 + t.scheme * 0.35) / 100, 0, 1)
  local domestic_bonus = clamp((t.benevolence * 0.5 + t.cunning * 0.35 + t.loyalty * 0.15 - 50) / 200, -0.25, 0.25)
  local battle_bonus = clamp((t.valor * 0.55 + t.cunning * 0.30 + t.ambition * 0.15 - 50) / 200, -0.25, 0.25)
  local loyalty_drift = clamp(math.floor(((t.loyalty - t.ambition * 0.55 - t.scheme * 0.35) + 15) / 30), -3, 3)
  local public_order_bonus = clamp(math.floor((t.benevolence - 45) / 15), -3, 4)

  local dom_axis = M.dominant(g)
  local tone_map = {
    ambition    = "ambitious",
    loyalty     = "honorable",
    valor       = "bold",
    cunning     = "calculating",
    benevolence = "kind",
    scheme      = "scheming",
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

-- Deterministic small emergent drift each turn (uses st.rng).
function M.drift_turn(st)
  if not st or type(st.generals) ~= "table" or not st.rng then
    return 0
  end
  local rng = st.rng
  local changed = 0
  for _, g in ipairs(st.generals) do
    if type(g.traits) ~= "table" then
      g.traits = traits_data.assign(g, rng)
    end
    -- ~8% of officers experience a subtle ±1..2 shift on one trait axis per turn
    if rng:float() < 0.08 then
      local axis_idx = math.floor(rng:float() * #M.AXES) + 1
      if axis_idx > #M.AXES then axis_idx = #M.AXES end
      local axis = M.AXES[axis_idx]
      local mag = (rng:float() < 0.7) and 1 or 2
      local sign = (rng:float() < 0.5) and -1 or 1
      local before = g.traits[axis]
      local after = M.adjust(g, axis, sign * mag)
      if after ~= before then
        changed = changed + 1
      end
    end
  end
  return changed
end

return M
