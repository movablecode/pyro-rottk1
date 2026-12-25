-- engine/ai_policy.lua — M4: strategic layer on top of the utility AI.
--
-- Adds: threat assessment (who is about to attack me), difficulty profiles
-- (aggression, economy focus, diplomacy), and AI diplomacy responses.

local state = require("engine.state")

local M = {}

M.PROFILES = {
  easy =   { aggression = 0.60, economy = 1.15, diplomacy = 0.80, noise = 25, attack_ratio = 1.60, min_troops = 7000 },
  normal = { aggression = 0.90, economy = 1.00, diplomacy = 1.00, noise = 12, attack_ratio = 1.30, min_troops = 5000 },
  hard =   { aggression = 1.25, economy = 0.95, diplomacy = 1.20, noise = 4,  attack_ratio = 1.05, min_troops = 3500 },
}

function M.profile(st)
  if not st then return M.PROFILES.normal end
  return M.PROFILES[st.difficulty] or M.PROFILES.normal
end

-- Threat: sum of hostile neighbor troop strength relative to own.
-- Returns 0..2 (1 = even), used to dampen attack scores and boost defense.
function M.threat_of(st, faction_id)
  if not st or not st.cities or not faction_id then return 0 end
  local own = 0
  local enemy = 0
  for _, c in ipairs(st.cities) do
    if c.faction_id == faction_id then
      own = own + c.troops
      for _, nb in ipairs(state.neighbors(st, c.id)) do
        if nb.faction_id and nb.faction_id ~= faction_id then
          enemy = enemy + nb.troops
        end
      end
    end
  end
  if own <= 0 then return 2 end
  return math.min(2, enemy / own)
end

-- Which faction is the biggest threat to me (for diplomacy and defense)?
function M.biggest_threat(st, faction_id)
  if not st or not st.factions or not faction_id then return nil, 0 end
  local best, best_val = nil, -1
  for _, f in ipairs(st.factions) do
    if f.id ~= faction_id then
      local t = 0
      for _, c in ipairs(st.cities) do
        if c.faction_id == f.id then t = t + c.troops end
      end
      if t > best_val then best, best_val = f.id, t end
    end
  end
  return best, best_val
end

-- AI may offer a truce/alliance to the player when relations are good.
function M.offer_to_player(st, faction_id)
  local okd, dip = pcall(require, "engine.diplomacy")
  if not okd then return nil end
  local rel = dip.get_relation(st, faction_id, st.player_faction)
  if rel >= 30 and not dip.allied(st, faction_id, st.player_faction)
     and not dip.truced(st, faction_id, st.player_faction) then
    if dip.offer(st, faction_id, st.player_faction, "alliance") then
      return "동맹 제안"
    end
  elseif rel >= 10 and not dip.truced(st, faction_id, st.player_faction) then
    if dip.offer(st, faction_id, st.player_faction, "truce") then
      return "휴전 제안"
    end
  end
  return nil
end

-- AI diplomacy: a faction at war-risk with a stronger neighbor tries a truce.
function M.diplomacy_turn(st, faction_id)
  if not st or not faction_id then return nil end
  local okd, dip = pcall(require, "engine.diplomacy")
  if not okd then return nil end
  if faction_id ~= st.player_faction then
    M.offer_to_player(st, faction_id)
  end
  local threat = M.threat_of(st, faction_id)
  if threat < 1.1 then return nil end
  local enemy = M.biggest_threat(st, faction_id)
  if not enemy then return nil end
  local rel = dip.get_relation(st, faction_id, enemy)
  if rel >= 0 and not dip.truced(st, faction_id, enemy) then
    dip.add_relation(st, faction_id, enemy, 20)
    local ok, res = dip.propose_truce(st, faction_id, enemy)
    if ok then return res end
  end
  return nil
end

-- M34: balancing — every faction dislikes the biggest faction (capped relation drop)
function M.balance_relations(st)
  local okd, dip = pcall(require, "engine.diplomacy")
  if not okd then return end
  local counts = {}
  for _, c in ipairs(st.cities) do
    if c.faction_id then counts[c.faction_id] = (counts[c.faction_id] or 0) + 1 end
  end
  local top, top_n = nil, 0
  for fid, n in pairs(counts) do
    if n > top_n then top, top_n = fid, n end
  end
  if not top then return end
  -- if the leader is far ahead, others cool toward it
  local second = 0
  for fid, n in pairs(counts) do
    if fid ~= top and n > second then second = n end
  end
  if top_n >= second * 2 + 2 then
    for fid in pairs(counts) do
      if fid ~= top then
        local rel = dip.get_relation(st, fid, top)
        if rel > -30 then dip.add_relation(st, fid, top, -2) end
      end
    end
  end
end

-- M28: if an ally is attacking a faction, that faction is a preferred target.
function M.ally_targets(st, faction_id)
  local okd, dip = pcall(require, "engine.diplomacy")
  if not okd then return {} end
  local targets = {}
  for _, f in ipairs(st.factions) do
    if f.id ~= faction_id and dip.allied(st, faction_id, f.id) then
      for _, c in ipairs(st.cities) do
        if c.faction_id and c.faction_id ~= faction_id and not dip.allied(st, faction_id, c.faction_id) then
          targets[c.faction_id] = (targets[c.faction_id] or 0) + 1
        end
      end
    end
  end
  return targets
end

local function clamp(v, lo, hi)
  v = tonumber(v) or lo
  if v ~= v then return lo end
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

-- P30: Faction tendency derived from read-only leader foreign_policy, imperial legitimacy, and ideas.
-- Bounded adjustments so no faction suicides or freezes completely.
function M.faction_tendency(st, faction_id)
  local agg_score = 50
  local leg = 50
  local atk_mult = 0

  if st and faction_id then
    local okfp, fp = pcall(require, "engine.foreign_policy")
    if okfp and type(fp) == "table" and type(fp.profile) == "function" then
      local okp, prof = pcall(fp.profile, st, faction_id)
      if okp and type(prof) == "table" and type(prof.aggression) == "number" and prof.aggression == prof.aggression then
        agg_score = clamp(prof.aggression, 0, 100)
      end
    end

    local okimp, imp = pcall(require, "engine.imperial")
    if okimp and type(imp) == "table" and type(imp.get_legitimacy) == "function" then
      local okl, v = pcall(imp.get_legitimacy, st, faction_id)
      if okl and type(v) == "number" and v == v then
        leg = clamp(v, 0, 100)
      end
    end

    local okid, ideas = pcall(require, "engine.ideas")
    if okid and type(ideas) == "table" and type(ideas.modifiers) == "function" then
      local oki, im = pcall(ideas.modifiers, st, faction_id)
      if oki and type(im) == "table" and type(im.atk_mult) == "number" and im.atk_mult == im.atk_mult then
        atk_mult = clamp(im.atk_mult, 0, 0.5)
      end
    end
  end

  local ratio_delta = -((agg_score - 50) / 50) * 0.14
    - ((leg - 50) / 50) * 0.08
    - atk_mult * 0.60
  ratio_delta = clamp(ratio_delta, -0.22, 0.22)

  local attack_mult = 1.0
    + ((agg_score - 50) / 50) * 0.12
    + ((leg - 50) / 50) * 0.08
    + atk_mult * 0.50
  attack_mult = clamp(attack_mult, 0.80, 1.25)

  local domestic_mult = 1.0 + ((50 - leg) / 50) * 0.18
  domestic_mult = clamp(domestic_mult, 0.85, 1.25)

  return {
    aggression = agg_score,
    legitimacy = leg,
    atk_mult = atk_mult,
    ratio_delta = ratio_delta,
    attack_mult = attack_mult,
    domestic_mult = domestic_mult,
  }
end

-- Defensive posture: a threatened city keeps a higher garrison (no attack).
function M.wants_attack(st, faction_id, city, target)
  local prof = M.profile(st)
  local tend = M.faction_tendency(st, faction_id)
  local threat = M.threat_of(st, faction_id)
  if threat > 1.6 then
    local ratio = city.troops / math.max(1, target.troops)
    local threat_need = clamp(1.45 + tend.ratio_delta, 1.25, 1.75)
    if ratio < threat_need then return false end
  end
  -- M16/M17: keep a reserve and require a difficulty-dependent edge (adjusted by P30 tendency)
  if city.troops < (prof.min_troops or 4000) then return false end
  local ratio = city.troops / math.max(1, target.troops)
  local need_ratio = clamp((prof.attack_ratio or 1.25) + tend.ratio_delta, 0.95, 1.90)
  if ratio < need_ratio then return false end
  return true
end

-- Economy focus multiplier applied to domestic action scores.
function M.economy_mult(st, faction_id)
  local base = M.profile(st).economy
  if faction_id then
    local tend = M.faction_tendency(st, faction_id)
    return base * tend.domestic_mult
  end
  return base
end

return M
