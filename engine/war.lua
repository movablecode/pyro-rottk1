-- engine/war.lua — War exhaustion, warscore, and peace negotiation terms
-- Pure Lua (LuaJIT 5.1 compatible).

local M = {}

local function clamp(v, lo, hi)
  v = tonumber(v) or lo
  if v ~= v then return lo end
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

local function war_key(a, b)
  a, b = tostring(a or ""), tostring(b or "")
  return (a < b) and (a .. "|" .. b) or (b .. "|" .. a)
end

local function ensure(st)
  if type(st.wars) ~= "table" then st.wars = {} end
  if type(st.war_exhaustion) ~= "table" then st.war_exhaustion = {} end
  if type(st.truces) ~= "table" then st.truces = {} end
end

function M.exhaustion(st, faction_id)
  if not st or not faction_id then return 0 end
  ensure(st)
  return clamp(st.war_exhaustion[faction_id] or 0, 0, 20)
end

function M.add_exhaustion(st, faction_id, delta)
  if not st or not faction_id then return 0 end
  ensure(st)
  local v = clamp((st.war_exhaustion[faction_id] or 0) + (tonumber(delta) or 0), 0, 20)
  st.war_exhaustion[faction_id] = v
  return v
end

function M.declare(st, att, def, cb)
  if not st or not att or not def or att == def then return false, "invalid" end
  ensure(st)
  local k = war_key(att, def)
  if st.wars[k] and st.wars[k].active then return false, "already_at_war" end
  if (st.truces[k] or 0) > 0 then
    M.add_exhaustion(st, att, 2.0) -- truce-break penalty
  end
  local broke_marriage = false
  local d = st.diplomacy and st.diplomacy[k]
  if type(d) == "table" and d.alliance and d.marriage_alliance then
    d.alliance = false
    d.marriage_alliance = false
    broke_marriage = true
    st.faction_legitimacy = st.faction_legitimacy or {}
    st.faction_legitimacy[att] = math.max(0, (st.faction_legitimacy[att] or 70) - 15)
    M.add_exhaustion(st, att, 1.5)
    local ok_s, state = pcall(require, "engine.state")
    if ok_s and state and type(state.log) == "function" then
      state.log(st, string.format("[외교] 혼인 동맹 파기 및 개전: %s → %s (명분 -15, 피로 +1.5)", att, def))
    end
  end
  local init_score = 0
  local use_cb = cb or "conquest"
  local ok_f, family = pcall(require, "engine.family")
  if ok_f and family and type(family.active_civil_wars) == "function" and #family.active_civil_wars(st, def) > 0 then
    init_score = 5
    if not cb then use_cb = "claim_war" end
  end
  st.wars[k] = {
    key = k,
    attacker = att,
    defender = def,
    cb = use_cb,
    broke_marriage_alliance = broke_marriage,
    score = init_score, -- positive favors attacker (-100..+100)
    months = 0,
    active = true,
  }
  return true, st.wars[k]
end

function M.get(st, a, b)
  if not st then return nil end
  ensure(st)
  return st.wars[war_key(a, b)]
end

function M.add_score(st, winner, loser, delta)
  if not st or not winner or not loser then return 0 end
  ensure(st)
  local w = st.wars[war_key(winner, loser)]
  if not w or not w.active then return 0 end
  local d = math.abs(tonumber(delta) or 0)
  if winner == w.attacker then
    w.score = clamp(w.score + d, -100, 100)
  else
    w.score = clamp(w.score - d, -100, 100)
  end
  M.add_exhaustion(st, loser, math.min(2.5, d * 0.08))
  return w.score
end

M.TERMS = {
  white_peace = { id = "white_peace", name = "백지 강화",   min_score = 0,  truce = 12, gold_pct = 0 },
  reparations = { id = "reparations", name = "전쟁 배상금", min_score = 20, truce = 18, gold_pct = 0.25 },
  cede_city   = { id = "cede_city",   name = "성지 할양",   min_score = 45, truce = 24, cede = true },
  vassalize   = { id = "vassalize",   name = "조공·신속",   min_score = 75, truce = 36, vassal = true },
}

function M.negotiate_peace(st, proposer, target, term_id)
  if not st or not proposer or not target then return false, "invalid" end
  ensure(st)
  local k = war_key(proposer, target)
  local w = st.wars[k]
  if not w or not w.active then return false, "not_at_war" end
  local term = M.TERMS[term_id or "white_peace"]
  if not term then return false, "unknown_term" end

  local rel_score = (proposer == w.attacker) and w.score or -w.score
  local target_we = M.exhaustion(st, target)
  local effective = rel_score + target_we * 1.5
  if term_id ~= "white_peace" and effective < term.min_score then
    return false, "insufficient_warscore"
  end

  w.active = false
  w.ended_term = term.id
  st.truces[k] = term.truce or 12
  return true, { term = term.id, name = term.name, truce = st.truces[k], effective_score = effective }
end

function M.in_truce(st, a, b)
  if not st then return false, 0 end
  ensure(st)
  local rem = st.truces[war_key(a, b)] or 0
  return rem > 0, rem
end

function M.tick_turn(st)
  if not st then return end
  ensure(st)
  local active_factions = {}
  for _, w in pairs(st.wars) do
    if w.active then
      w.months = (w.months or 0) + 1
      active_factions[w.attacker] = true
      active_factions[w.defender] = true
      M.add_exhaustion(st, w.attacker, 0.25)
      M.add_exhaustion(st, w.defender, 0.25)
    end
  end
  for fid, v in pairs(st.war_exhaustion) do
    if not active_factions[fid] and v > 0 then
      st.war_exhaustion[fid] = clamp(v - 0.5, 0, 20)
    end
  end
  for k, rem in pairs(st.truces) do
    if rem > 1 then
      st.truces[k] = rem - 1
    else
      st.truces[k] = nil
    end
  end
end

return M
