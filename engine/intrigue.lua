-- engine/intrigue.lua — CK-style officer relation network, plots, rebellion, and succession (P5, v0.122.4)

local state = require("engine.state")
local pers = require("engine.personality")

local M = {}

M.KINDS = { "sworn", "friend", "rival", "grudge" }
M.LABELS = {
  sworn  = "의형제",
  friend = "우정",
  rival  = "라이벌",
  grudge = "원한",
}

local VALID_KIND = {}
for _, k in ipairs(M.KINDS) do VALID_KIND[k] = true end

local MAX_EMERGENT_LOG = 60

local function push_intrigue_log(st, g, line, action_kind, action_label)
  if not st or not line then return end
  st.emergent_log = st.emergent_log or {}
  st.emergent_log[#st.emergent_log + 1] = {
    year = st.year or 190,
    month = st.month or 1,
    turn = st.turn_count or 0,
    general_id = g and g.id or nil,
    general_name = g and g.name or "?",
    action_kind = action_kind or "intrigue",
    action_label = action_label or "음모",
    source = "intrigue",
    line = line,
  }
  while #st.emergent_log > MAX_EMERGENT_LOG do
    table.remove(st.emergent_log, 1)
  end
end

local function clamp(v, lo, hi)
  v = tonumber(v) or 0
  if v ~= v then return 0 end
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

local function pair_key(a, b)
  a = tostring(a or "")
  b = tostring(b or "")
  if a < b then return a .. ":" .. b end
  return b .. ":" .. a
end

local function find_general_by_name(st, name)
  if not st or not st.generals or not name then return nil end
  for _, g in ipairs(st.generals) do
    if g.name == name then return g end
  end
  return nil
end

function M.set_relation(st, id_a, id_b, kind, score)
  if not st or not id_a or not id_b or id_a == id_b then return nil end
  if not VALID_KIND[kind] then kind = "friend" end
  score = math.floor(clamp(score, -100, 100) + 0.5)
  st.officer_relations = st.officer_relations or {}
  local key = pair_key(id_a, id_b)
  local entry = { a = id_a, b = id_b, kind = kind, score = score }
  st.officer_relations[key] = entry
  return entry
end

function M.get_relation(st, id_a, id_b)
  if not st or not st.officer_relations or not id_a or not id_b or id_a == id_b then
    return nil
  end
  return st.officer_relations[pair_key(id_a, id_b)]
end

function M.get_officer_relations(st, id)
  local out = {}
  if not st or not st.officer_relations or not id then return out end
  for _, entry in pairs(st.officer_relations) do
    if type(entry) == "table" and (entry.a == id or entry.b == id) then
      out[#out + 1] = entry
    end
  end
  return out
end

local HISTORICAL_SEEDS = {
  { "유비",   "관우",   "sworn",  98 },
  { "유비",   "장비",   "sworn",  96 },
  { "관우",   "장비",   "sworn",  92 },
  { "유비",   "제갈량", "friend", 92 },
  { "유비",   "조운",   "friend", 88 },
  { "손책",   "주유",   "sworn",  95 },
  { "손권",   "주유",   "friend", 85 },
  { "제갈량", "강유",   "friend", 84 },
  { "조조",   "곽가",   "friend", 86 },
  { "조조",   "순욱",   "friend", 80 },
  { "조조",   "사마의", "rival", -25 },
  { "주유",   "제갈량", "rival", -45 },
  { "제갈량", "사마의", "rival", -55 },
  { "조조",   "원소",   "grudge", -70 },
  { "유비",   "조조",   "grudge", -65 },
  { "여포",   "동탁",   "grudge", -80 },
  { "손권",   "관우",   "grudge", -60 },
}

function M.init_relations(st)
  if not st then return 0 end
  st.officer_relations = st.officer_relations or {}
  st.active_plots = st.active_plots or {}
  st.rebellion_cooldown = st.rebellion_cooldown or 0
  local count = 0
  for _, row in ipairs(HISTORICAL_SEEDS) do
    local ga = find_general_by_name(st, row[1])
    local gb = find_general_by_name(st, row[2])
    if ga and gb and not M.get_relation(st, ga.id, gb.id) then
      M.set_relation(st, ga.id, gb.id, row[3], row[4])
      count = count + 1
    end
  end
  return count
end

-- Evaluate active plots & rebellion risks from traits + loyalty + faction relations.
function M.eval_plots(st)
  if not st or not st.generals then return {} end
  local okimp, imp = pcall(require, "engine.imperial")
  local has_imp = okimp and type(imp) == "table" and type(imp.rebel_risk_mod) == "function"
  local imp_cache = {}
  local plots = {}
  for _, g in ipairs(st.generals) do
    if g.alive ~= false and g.faction_id and g.city_id then
      local f = state.get_faction(st, g.faction_id)
      local is_ruler = f and f.ruler_id == g.id
      if not is_ruler then
        local d = pers.derived(g)
        local tend = pers.tendencies(g)
        local loy = tonumber(g.loyalty) or 70
        local risk = (tend.rebel_risk or 0) * 0.70 + ((100 - loy) / 100) * 0.45

        -- Sworn bond with ruler strongly stabilizes officer
        if f and f.ruler_id then
          local rel = M.get_relation(st, g.id, f.ruler_id)
          if rel then
            if rel.kind == "sworn" then risk = risk - 0.50
            elseif rel.kind == "friend" then risk = risk - 0.20
            elseif rel.kind == "grudge" then risk = risk + 0.25
            elseif rel.kind == "rival" then risk = risk + 0.15
            end
          end
        end

        -- P29: Imperial legitimacy modifies rebellion risk (high lowers, low raises)
        if has_imp then
          local mod = imp_cache[g.faction_id]
          if mod == nil then
            local okm, v = pcall(imp.rebel_risk_mod, st, g.faction_id)
            mod = (okm and type(v) == "number" and v == v) and v or 0
            imp_cache[g.faction_id] = mod
          end
          risk = risk + mod
        end

        risk = clamp(risk, 0, 1)
        if risk >= 0.55 and (d.ambition >= 65 or d.scheme >= 65 or loy <= 50) then
          plots[#plots + 1] = {
            leader_id = g.id,
            leader_name = g.name,
            faction_id = g.faction_id,
            city_id = g.city_id,
            kind = (risk >= 0.78) and "rebellion" or "plot",
            risk = math.floor(risk * 100 + 0.5) / 100,
          }
        end
      end
    end
  end
  st.active_plots = plots
  return plots
end

-- Execute rebellion / troop desertion event (guarded by cooldown).
function M.trigger_rebellion(st, faction_id, leader_id, city_id)
  if not st then return false, "no state" end
  if (st.rebellion_cooldown or 0) > 0 then
    return false, "cooldown"
  end
  local city = state.get_city(st, city_id)
  local leader = state.get_general(st, leader_id)
  if not city or not leader or leader.alive == false or city.faction_id ~= faction_id or leader.faction_id ~= faction_id then
    return false, "invalid target"
  end
  local f = state.get_faction(st, faction_id)
  if f and f.ruler_id == leader_id then
    return false, "ruler cannot rebel"
  end

  local deserters = math.floor((city.troops or 0) * 0.22)
  city.troops = math.max(100, (city.troops or 0) - deserters)
  city.unrest = clamp((city.unrest or 0) + 20, 0, 100)
  leader.loyalty = math.max(10, (leader.loyalty or 50) - 20)
  st.rebellion_cooldown = 8

  local msg = string.format("[반란 징후] %s에서 %s의 모반! 병력 -%d, 불안 +20",
    city.name, leader.name, deserters)
  state.log(st, msg)
  push_intrigue_log(st, leader, string.format("%s에서 모반을 일으켰다 (병력 -%d).", city.name, deserters), "rebellion", "모반")
  return true, { city_id = city_id, leader_id = leader_id, deserters = deserters, msg = msg }
end

-- Elect successor when ruler is absent/dead using CK-style bloodline heir priority
-- (kin distance via engine.family) with loyalty + ambition + leadership weighting.
function M.handle_succession(st, faction_id)
  if not st or not faction_id then return nil end
  local f = state.get_faction(st, faction_id)
  if not f then return nil end

  local heir = nil
  local heir_rel = nil
  local heir_claim = nil
  local is_usurper = false
  local okf, fam = pcall(require, "engine.family")
  if okf and fam and type(fam.heirs) == "function" then
    local ranked = fam.heirs(st, faction_id)
    if ranked and ranked[1] and ranked[1].gen then
      heir = ranked[1].gen
      heir_rel = ranked[1].relation
      heir_claim = ranked[1].claim or ranked[1].legitimacy_score
      is_usurper = (ranked[1].is_usurper == true)
    end
  end

  if not heir then
    local candidates = {}
    for _, g in ipairs(st.generals) do
      if g.faction_id == faction_id and g.id ~= f.ruler_id and g.alive ~= false then
        local d = pers.derived(g)
        local ldr = (g.stats and g.stats.ldr) or 50
        local score = ldr * 0.45 + (g.loyalty or 70) * 0.30 + d.ambition * 0.25
        candidates[#candidates + 1] = { gen = g, score = score }
      end
    end
    if #candidates == 0 then return nil end
    table.sort(candidates, function(a, b)
      if a.score ~= b.score then return a.score > b.score end
      return a.gen.id < b.gen.id
    end)
    heir = candidates[1].gen
  end

  local old_ruler = f.ruler_id
  f.ruler_id = heir.id
  heir.loyalty = 100

  -- C2: Record succession legitimacy (명분) & handle weak-claim/usurper succession
  if heir_claim ~= nil then
    st.faction_legitimacy = st.faction_legitimacy or {}
    st.faction_legitimacy[faction_id] = math.max(15, math.min(100, math.floor(heir_claim)))
    st.last_succession = st.last_succession or {}
    st.last_succession[faction_id] = {
      heir_id = heir.id,
      old_ruler_id = old_ruler,
      relation = heir_rel or "none",
      claim = heir_claim,
      is_usurper = is_usurper,
    }
    if is_usurper then
      local okp, pol = pcall(require, "engine.policies")
      if okp and pol and type(pol.adjust_stability) == "function" then
        pcall(pol.adjust_stability, st, faction_id, -1)
      end
    end
  end

  local rel_note = (heir_rel and heir_rel ~= "none" and heir_rel ~= "clan") and (" (" .. heir_rel .. ")") or ""
  local claim_note = (heir_claim ~= nil) and string.format(" [명분 %d]", math.floor(heir_claim)) or ""
  local msg = string.format("[계승] %s 세력의 새 군주로 %s%s%s(이)가 추대되었습니다.",
    f.name or faction_id, heir.name, rel_note, claim_note)
  state.log(st, msg)
  push_intrigue_log(st, heir, string.format("%s 세력의 새 군주로 추대되었다.%s", f.name or faction_id, claim_note), "succession", "계승")
  return heir, old_ruler, { relation = heir_rel, claim = heir_claim, is_usurper = is_usurper }
end

-- Monthly tick: slight deterministic relation drift + plot eval + rare guarded rebellion.
function M.tick_turn(st)
  if not st then return 0 end
  st.officer_relations = st.officer_relations or {}
  if (st.rebellion_cooldown or 0) > 0 then
    st.rebellion_cooldown = st.rebellion_cooldown - 1
  end

  local rng = st.rng
  if rng then
    for _, rel in pairs(st.officer_relations) do
      if type(rel) == "table" and rel.score ~= nil and rng:float() < 0.08 then
        local delta = (rng:float() < 0.5) and 1 or -1
        rel.score = math.floor(clamp(rel.score + delta, -100, 100))
      end
    end
  end

  local plots = M.eval_plots(st)
  -- Very rare guarded rebellion trigger (at most 1 when cooldown == 0)
  if #plots > 0 and (st.rebellion_cooldown or 0) == 0 and rng then
    for _, p in ipairs(plots) do
      if p.kind == "rebellion" and rng:float() < 0.06 then
        M.trigger_rebellion(st, p.faction_id, p.leader_id, p.city_id)
        break
      end
    end
    -- Occasional plot rumor entry (low rate to avoid log spam)
    if rng:float() < 0.12 then
      local p = plots[1]
      local lg = p.leader_id and state.get_general(st, p.leader_id) or nil
      push_intrigue_log(st, lg, string.format("%s의 야심 어린 움직임이 감지되었다.", p.leader_name or "?"), "plot", "음모 징후")
    end
  end
  return #plots
end

return M
