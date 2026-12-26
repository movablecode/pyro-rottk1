-- engine/family.lua — CK-style Family / Bloodline layer (C1)
-- API:
--   family.init(st)
--   family.is_military_eligible(g)
--   family.of(st, id) -> { id, family_id, family_name, father_id, mother_id, spouse_id, children, siblings }
--   family.siblings(st, id) -> { gid, ... }
--   family.kin(st, a, b) -> relation_str, distance_num
--   family.heirs(st, faction_id) -> { { gen, id, relation, distance, score }, ... }
--   family.tick_turn(st)

local data_ok, fam_data = pcall(require, "data.families")
if not data_ok or type(fam_data) ~= "table" then
  fam_data = { FAMILIES = {}, MEMBERS = {} }
end

local ok_state, state = pcall(require, "engine.state")
local ok_pers, pers = pcall(require, "engine.personality")

local M = {}

local FACTION_DEFAULT_CLAN = {
  shu  = "fam_liu_bei",
  wei  = "fam_cao",
  wu   = "fam_sun",
  yuan = "fam_yuan",
  dong = "fam_dong",
  liu  = "fam_liu_biao",
  ma   = "fam_ma",
}

local function get_general(st, gid)
  if not st or not gid then return nil end
  if ok_state and state and type(state.get_general) == "function" then
    return state.get_general(st, gid)
  end
  for _, g in ipairs(st.generals or {}) do
    if g.id == gid then return g end
  end
  return nil
end

local function ensure_store(st)
  if not st then return nil end
  if type(st.families) ~= "table" then
    st.families = { clans = {}, members = {}, children = {} }
  end
  local store = st.families
  if type(store.clans) ~= "table" then store.clans = {} end
  if type(store.members) ~= "table" then store.members = {} end
  if type(store.children) ~= "table" then store.children = {} end

  if not store._initialized then
    for cid, c in pairs(fam_data.FAMILIES or {}) do
      store.clans[cid] = {
        id = c.id or cid,
        name = c.name or cid,
        faction_id = c.faction_id,
        founder_id = c.founder_id,
      }
    end
    for gid, m in pairs(fam_data.MEMBERS or {}) do
      store.members[gid] = {
        family_id = m.family_id,
        father_id = m.father_id,
        mother_id = m.mother_id,
        spouse_id = m.spouse_id,
      }
    end
    -- Deterministically assign virtual/non-famous officers a faction clan
    for _, g in ipairs(st.generals or {}) do
      if g and g.id and not store.members[g.id] then
        local fid = FACTION_DEFAULT_CLAN[g.faction_id] or ("fam_" .. tostring(g.faction_id or "misc"))
        if not store.clans[fid] then
          store.clans[fid] = { id = fid, name = tostring(g.faction_id or "기타") .. " 가문", faction_id = g.faction_id }
        end
        store.members[g.id] = { family_id = fid }
      end
    end
    -- Build reverse children index
    for gid, m in pairs(store.members) do
      if m.father_id then
        store.children[m.father_id] = store.children[m.father_id] or {}
        store.children[m.father_id][#store.children[m.father_id] + 1] = gid
      end
      if m.mother_id and m.mother_id ~= m.father_id then
        store.children[m.mother_id] = store.children[m.mother_id] or {}
        store.children[m.mother_id][#store.children[m.mother_id] + 1] = gid
      end
    end
    for _, list in pairs(store.children) do
      table.sort(list)
    end
    store._initialized = true
  end
  return store
end

function M.init(st)
  return ensure_store(st)
end

-- CK-style role rule: court-only female officers are excluded from general-only military commands
function M.is_military_eligible(g)
  if not g then return false end
  if g.role == "court" then return false end
  return true
end

function M.siblings(st, id)
  local store = ensure_store(st)
  if not store or not id then return {} end
  local me = store.members[id]
  if not me then return {} end
  local seen = {}
  local out = {}
  local function add_from(pid)
    if not pid then return end
    for _, cid in ipairs(store.children[pid] or {}) do
      if cid ~= id and not seen[cid] then
        seen[cid] = true
        out[#out + 1] = cid
      end
    end
  end
  add_from(me.father_id)
  add_from(me.mother_id)
  table.sort(out)
  return out
end

function M.of(st, id)
  local store = ensure_store(st)
  if not store or not id then return nil end
  local m = store.members[id]
  if not m then return nil end
  local clan = m.family_id and store.clans[m.family_id] or nil
  local kids = {}
  for _, cid in ipairs(store.children[id] or {}) do kids[#kids + 1] = cid end
  return {
    id = id,
    family_id = m.family_id,
    family_name = clan and clan.name or m.family_id,
    father_id = m.father_id,
    mother_id = m.mother_id,
    spouse_id = m.spouse_id,
    children = kids,
    siblings = M.siblings(st, id),
  }
end

local function is_sibling(store, a, b)
  local ma, mb = store.members[a], store.members[b]
  if not ma or not mb then return false end
  if ma.father_id and ma.father_id == mb.father_id then return true end
  if ma.mother_id and ma.mother_id == mb.mother_id then return true end
  return false
end

-- Returns (relation_name, distance) between two officer ids
function M.kin(st, a, b)
  local store = ensure_store(st)
  if not store or not a or not b then return "none", 99 end
  if a == b then return "self", 0 end
  local ma, mb = store.members[a], store.members[b]
  if not ma or not mb then return "none", 99 end

  if ma.spouse_id == b or mb.spouse_id == a then return "spouse", 1 end
  if mb.father_id == a or mb.mother_id == a then return "child", 1 end
  if ma.father_id == b or ma.mother_id == b then return "parent", 1 end
  if is_sibling(store, a, b) then return "sibling", 2 end

  -- Uncle/aunt or nephew/niece
  if (mb.father_id and is_sibling(store, a, mb.father_id))
     or (mb.mother_id and is_sibling(store, a, mb.mother_id)) then
    return "nephew_niece", 3
  end
  if (ma.father_id and is_sibling(store, ma.father_id, b))
     or (ma.mother_id and is_sibling(store, ma.mother_id, b)) then
    return "uncle_aunt", 3
  end

  -- First cousin
  local pa = { ma.father_id, ma.mother_id }
  local pb = { mb.father_id, mb.mother_id }
  for _, x in ipairs(pa) do
    for _, y in ipairs(pb) do
      if x and y and is_sibling(store, x, y) then
        return "cousin", 4
      end
    end
  end

  if ma.family_id and ma.family_id == mb.family_id then
    return "clan", 5
  end
  return "none", 99
end

local CLAIM_BASE = {
  self         = 100,
  child        = 90,
  sibling      = 72,
  spouse       = 55,
  parent       = 50,
  nephew_niece = 45,
  uncle_aunt   = 40,
  cousin       = 30,
  clan         = 20,
  none         = 5,
}

local function find_faction(st, faction_id)
  if ok_state and state and type(state.get_faction) == "function" then
    return state.get_faction(st, faction_id)
  end
  for _, f in ipairs(st.factions or {}) do
    if f.id == faction_id then return f end
  end
  return nil
end

function M.grant_claim(st, faction_id, gid, bonus, reason)
  local store = ensure_store(st)
  if not store or not faction_id or not gid then return false end
  store.claims = store.claims or {}
  store.claims[faction_id] = store.claims[faction_id] or {}
  local cur = store.claims[faction_id][gid] or { bonus = 0, reason = reason or "명분" }
  cur.bonus = math.min(60, (cur.bonus or 0) + math.max(0, math.floor(tonumber(bonus) or 20)))
  if reason and reason ~= "" then cur.reason = reason end
  store.claims[faction_id][gid] = cur
  return true
end

-- C2: Compute claim / legitimacy (명분) score (0..100) for a candidate in a faction
function M.claim_score(st, faction_id, gid)
  local store = ensure_store(st)
  if not store or not faction_id or not gid then return 0, "none", 99 end
  local g = get_general(st, gid)
  if not g then return 0, "none", 99 end
  local fac = find_faction(st, faction_id)
  local ruler_id = fac and fac.ruler_id or nil
  local rel, dist = "none", 99
  if ruler_id then
    rel, dist = M.kin(st, ruler_id, gid)
  end
  local base = CLAIM_BASE[rel] or 5
  local cha = (g.stats and g.stats.cha) or 50
  local fame_bonus = g.is_famous and 8 or 0
  local cha_bonus = math.floor((cha - 50) * 0.2)
  local extra = (store.claims and store.claims[faction_id] and store.claims[faction_id][gid] and store.claims[faction_id][gid].bonus) or 0
  local score = math.max(0, math.min(100, base + fame_bonus + cha_bonus + extra))
  return score, rel, dist
end

-- C2: List all alive claimants with meaningful claim (>= 20) in a faction
function M.claims(st, faction_id)
  local store = ensure_store(st)
  if not store or not faction_id then return {} end
  local fac = find_faction(st, faction_id)
  local ruler_id = fac and fac.ruler_id or nil
  local out = {}
  for _, g in ipairs(st.generals or {}) do
    if g.faction_id == faction_id and g.id ~= ruler_id and g.alive ~= false then
      local cscore, rel, dist = M.claim_score(st, faction_id, g.id)
      if cscore >= 20 then
        out[#out + 1] = {
          gen = g,
          id = g.id,
          name = g.name,
          relation = rel,
          distance = dist,
          claim = cscore,
        }
      end
    end
  end
  table.sort(out, function(a, b)
    if a.claim ~= b.claim then return a.claim > b.claim end
    return a.id < b.id
  end)
  return out
end

-- Bloodline heir ranking for a faction (C2: includes claim / legitimacy score)
-- Priority: close blood kin & claim > clan > non-kin, then ldr/loyalty/ambition.
function M.heirs(st, faction_id)
  local store = ensure_store(st)
  if not store or not faction_id then return {} end
  local fac = find_faction(st, faction_id)
  local ruler_id = fac and fac.ruler_id or nil
  local out = {}
  for _, g in ipairs(st.generals or {}) do
    if g.faction_id == faction_id and g.id ~= ruler_id and g.alive ~= false then
      local claim_val, rel, dist = M.claim_score(st, faction_id, g.id)
      local bonus = 0
      if rel == "child" then bonus = 120
      elseif rel == "sibling" then bonus = 90
      elseif rel == "spouse" then bonus = 65
      elseif rel == "parent" then bonus = 60
      elseif rel == "nephew_niece" then bonus = 50
      elseif rel == "uncle_aunt" then bonus = 45
      elseif rel == "cousin" then bonus = 30
      elseif rel == "clan" then bonus = 15
      end
      local ldr = (g.stats and g.stats.ldr) or 50
      local amb = 50
      if ok_pers and pers and type(pers.derived) == "function" then
        local okd, d = pcall(pers.derived, g)
        if okd and type(d) == "table" and d.ambition then amb = d.ambition end
      end
      local score = bonus + claim_val * 0.40 + ldr * 0.45 + (g.loyalty or 70) * 0.30 + amb * 0.25
      local is_usurper = (rel == "none" and claim_val < 30)
      out[#out + 1] = {
        gen = g,
        id = g.id,
        relation = rel,
        distance = dist,
        claim = claim_val,
        legitimacy_score = claim_val,
        is_usurper = is_usurper,
        score = score,
      }
    end
  end
  table.sort(out, function(a, b)
    if a.score ~= b.score then return a.score > b.score end
    return a.id < b.id
  end)
  return out
end

-- C2: Usurpation path (찬탈 -> 내전/명분 전쟁)
function M.attempt_usurp(st, faction_id, claimant_id)
  local store = ensure_store(st)
  if not store or not faction_id or not claimant_id then return false, "invalid_args" end
  local fac = find_faction(st, faction_id)
  if not fac then return false, "no_faction" end
  local claimant = get_general(st, claimant_id)
  if not claimant or claimant.alive == false then return false, "no_claimant" end
  if claimant.faction_id ~= faction_id then return false, "wrong_faction" end
  if fac.ruler_id == claimant_id then return false, "already_ruler" end

  local old_ruler_id = fac.ruler_id
  local claim_val, rel = M.claim_score(st, faction_id, claimant_id)
  local legitimacy = math.max(15, math.min(90, math.floor(claim_val * 0.8 + 10)))

  -- Transfer throne
  fac.ruler_id = claimant_id
  claimant.loyalty = 100
  st.faction_legitimacy = st.faction_legitimacy or {}
  st.faction_legitimacy[faction_id] = legitimacy

  -- Stability drop via policies module (if present)
  local okp, pol = pcall(require, "engine.policies")
  if okp and pol and type(pol.adjust_stability) == "function" then
    pcall(pol.adjust_stability, st, faction_id, (claim_val >= 50) and -1 or -2)
  end

  -- Civil war / legitimacy war record & loyalist desertion penalty
  local war_kind = (claim_val >= 50) and "legitimacy_war" or "usurpation"
  local loyalist_loss = 0
  if st.cities then
    local cap = nil
    for _, c in ipairs(st.cities) do
      if c.faction_id == faction_id and (not cap or (c.troops or 0) > (cap.troops or 0)) then
        cap = c
      end
    end
    if cap and (cap.troops or 0) > 200 then
      local pct = (claim_val >= 50) and 0.08 or 0.15
      loyalist_loss = math.floor((cap.troops or 0) * pct)
      cap.troops = math.max(100, (cap.troops or 0) - loyalist_loss)
      cap.unrest = math.min(100, (cap.unrest or 0) + ((claim_val >= 50) and 8 or 16))
    end
  end

  st.civil_wars = st.civil_wars or {}
  local cw = {
    faction_id = faction_id,
    claimant_id = claimant_id,
    claimant_name = claimant.name,
    deposed_ruler_id = old_ruler_id,
    relation = rel,
    claim_score = claim_val,
    legitimacy = legitimacy,
    war_kind = war_kind,
    loyalist_loss = loyalist_loss,
    active = true,
    turns_left = 6,
    turn = st.turn_count or 1,
  }
  st.civil_wars[#st.civil_wars + 1] = cw

  local kind_lbl = (war_kind == "legitimacy_war") and "명분 전쟁" or "찬탈 내전"
  local msg = string.format("[찬탈] %s(이)가 %s 세력의 옥새를 빼앗아 %s 발발! (명분 %d, 이탈 병력 %d)",
    claimant.name or claimant_id, fac.name or faction_id, kind_lbl, claim_val, loyalist_loss)
  if ok_state and state and type(state.log) == "function" then
    state.log(st, msg)
  end
  return true, cw
end

-- C11a: List active civil / legitimacy wars (optionally filtered by faction_id)
function M.active_civil_wars(st, faction_id)
  if not st or type(st.civil_wars) ~= "table" then return {} end
  local out = {}
  for _, cw in ipairs(st.civil_wars) do
    if cw.active and (not faction_id or cw.faction_id == faction_id) then
      out[#out + 1] = cw
    end
  end
  return out
end

-- C11a: Resolve an active civil war (stabilizes legitimacy & restores stability)
function M.resolve_civil_war(st, faction_id)
  if not st or type(st.civil_wars) ~= "table" then return false, "no_civil_war" end
  local resolved = 0
  for _, cw in ipairs(st.civil_wars) do
    if cw.active and (not faction_id or cw.faction_id == faction_id) then
      cw.active = false
      cw.resolved_turn = st.turn_count or 1
      st.faction_legitimacy = st.faction_legitimacy or {}
      st.faction_legitimacy[cw.faction_id] = math.min(100, (st.faction_legitimacy[cw.faction_id] or 50) + 12)
      local okp, pol = pcall(require, "engine.policies")
      if okp and pol and type(pol.adjust_stability) == "function" then
        pcall(pol.adjust_stability, st, cw.faction_id, 1)
      end
      if ok_state and state and type(state.log) == "function" then
        state.log(st, string.format("[내전종결] %s 세력의 내전이 평정되었습니다. (명분 회복 +12)", cw.faction_id or "?"))
      end
      resolved = resolved + 1
    end
  end
  if resolved == 0 then return false, "no_active_civil_war" end
  return true, resolved
end

-- C16: Manually pacify an active civil war by spending gold from faction's largest city
function M.pacify_civil_war(st, faction_id, gold_cost)
  if not st or not faction_id then return false, "invalid_args" end
  local cws = M.active_civil_wars(st, faction_id)
  if #cws == 0 then return false, "no_active_civil_war" end
  local cost = math.max(100, math.floor(tonumber(gold_cost) or 500))
  local payer = nil
  for _, c in ipairs(st.cities or {}) do
    if c.faction_id == faction_id and (c.gold or 0) >= cost and (not payer or (c.gold or 0) > (payer.gold or 0)) then
      payer = c
    end
  end
  if not payer then return false, "insufficient_gold" end
  payer.gold = payer.gold - cost
  local ok, resolved = M.resolve_civil_war(st, faction_id)
  if ok and ok_state and state and type(state.log) == "function" then
    state.log(st, string.format("[평정] 군자금 %d 투입으로 %s 세력 내전 조기 평정!", cost, faction_id))
  end
  return ok, resolved
end

-- C16: Dynasty health snapshot for a faction
function M.clan_summary(st, faction_id)
  local store = ensure_store(st)
  if not store then return { members = 0, married = 0, military = 0, court = 0, civil_wars = 0 } end
  local members, married, military, court = 0, 0, 0, 0
  for _, g in ipairs(st.generals or {}) do
    if g.alive ~= false and (not faction_id or g.faction_id == faction_id) then
      members = members + 1
      local m = store.members[g.id]
      if m and m.spouse_id then married = married + 1 end
      if M.is_military_eligible(g) then military = military + 1 else court = court + 1 end
    end
  end
  local cw_n = #M.active_civil_wars(st, faction_id)
  return { members = members, married = married, military = military, court = court, civil_wars = cw_n }
end

-- Monthly tick: maintain family index, tick down active civil wars & deterministic counter
function M.tick_turn(st)
  local store = ensure_store(st)
  if not store then return 0 end
  st.family_tick_count = (st.family_tick_count or 0) + 1
  if type(st.civil_wars) == "table" then
    for _, cw in ipairs(st.civil_wars) do
      if cw.active then
        cw.turns_left = (cw.turns_left or 6) - 1
        if cw.turns_left <= 0 then
          M.resolve_civil_war(st, cw.faction_id)
        end
      end
    end
  end
  return st.family_tick_count
end

return M
