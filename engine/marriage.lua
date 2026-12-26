-- engine/marriage.lua — CK-style Marriage & Dynastic Alliance system (C3)
-- API:
--   marriage.can_marry(st, a_id, b_id) -> ok, reason
--   marriage.candidates(st, faction_id, opts) -> { gen, ... }
--   marriage.acceptance_score(st, a_id, b_id, opts) -> score, accepted
--   marriage.propose(st, a_id, b_id, opts) -> ok, rec_or_err
--   marriage.divorce(st, a_id) -> ok, err
--   marriage.list(st, faction_id) -> { rec, ... }
--   marriage.tick_turn(st) -> tick_count

local ok_state, state = pcall(require, "engine.state")
local ok_fam, family = pcall(require, "engine.family")
local ok_dip, diplomacy = pcall(require, "engine.diplomacy")

local M = {}

M.MARRIAGE_REL_BONUS = 25
M.MARRIAGE_LOY_BONUS = 10
M.MARRIAGE_ALLIANCE_TURNS = 24
M.DIVORCE_REL_PENALTY = -20
M.DIVORCE_LOY_PENALTY = -15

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
  if ok_fam and family and type(family.init) == "function" then
    family.init(st)
  end
  st.marriages = st.marriages or {}
  return st.families
end

function M.can_marry(st, a_id, b_id)
  if not st or not a_id or not b_id then return false, "invalid_args" end
  if a_id == b_id then return false, "same_person" end
  local store = ensure_store(st)
  local a = get_general(st, a_id)
  local b = get_general(st, b_id)
  if not a or a.alive == false then return false, "a_unavailable" end
  if not b or b.alive == false then return false, "b_unavailable" end
  if a.gender and b.gender and a.gender == b.gender then
    return false, "same_gender"
  end
  local ma = store and store.members and store.members[a_id] or nil
  local mb = store and store.members and store.members[b_id] or nil
  if ma and ma.spouse_id then return false, "a_already_married" end
  if mb and mb.spouse_id then return false, "b_already_married" end
  if ok_fam and family and type(family.kin) == "function" then
    local rel = family.kin(st, a_id, b_id)
    if rel == "child" or rel == "parent" or rel == "sibling" then
      return false, "too_close_kin"
    end
  end
  return true, "ok"
end

function M.candidates(st, faction_id, opts)
  opts = opts or {}
  local store = ensure_store(st)
  if not store then return {} end
  local want_gender = opts.gender
  local other_only = (opts.other_factions == true)
  local same_only = (opts.same_faction == true)
  local out = {}
  for _, g in ipairs(st.generals or {}) do
    if g.alive ~= false then
      local m = store.members[g.id]
      local unmarried = not (m and m.spouse_id)
      local g_ok = (not want_gender) or (g.gender == want_gender)
      local f_ok = true
      if other_only and faction_id then f_ok = (g.faction_id ~= faction_id) end
      if same_only and faction_id then f_ok = (g.faction_id == faction_id) end
      if unmarried and g_ok and f_ok then
        out[#out + 1] = g
      end
    end
  end
  table.sort(out, function(a, b) return a.id < b.id end)
  return out
end

function M.acceptance_score(st, a_id, b_id, opts)
  opts = opts or {}
  local a = get_general(st, a_id)
  local b = get_general(st, b_id)
  if not a or not b then return -100, false end
  local score = 30
  -- Same faction marriage is strongly favored
  if a.faction_id and a.faction_id == b.faction_id then
    score = score + 35
  elseif ok_dip and diplomacy and type(diplomacy.get_relation) == "function" then
    local rel = diplomacy.get_relation(st, a.faction_id, b.faction_id) or 0
    score = score + math.floor(rel * 0.5)
  end
  -- Charisma & fame bonus
  local cha = ((a.stats and a.stats.cha) or 50) + ((b.stats and b.stats.cha) or 50)
  score = score + math.floor((cha - 100) * 0.25)
  if a.is_famous then score = score + 10 end
  if b.is_famous then score = score + 10 end
  -- Dowry gold bonus
  local dowry = tonumber(opts.dowry) or 0
  if dowry > 0 then
    score = score + math.min(30, math.floor(dowry / 100))
  end
  local threshold = tonumber(opts.threshold) or 35
  return score, (opts.force == true or score >= threshold)
end

function M.propose(st, a_id, b_id, opts)
  opts = opts or {}
  local ok, reason = M.can_marry(st, a_id, b_id)
  if not ok then return false, reason end

  local score, accepted = M.acceptance_score(st, a_id, b_id, opts)
  if not accepted then
    return false, "rejected"
  end

  local store = ensure_store(st)
  local a = get_general(st, a_id)
  local b = get_general(st, b_id)

  -- Optional dowry deduction from proposer's faction largest city
  local dowry = math.max(0, math.floor(tonumber(opts.dowry) or 0))
  if dowry > 0 and st.cities then
    local cap = nil
    for _, c in ipairs(st.cities) do
      if c.faction_id == a.faction_id and (not cap or (c.gold or 0) > (cap.gold or 0)) then
        cap = c
      end
    end
    if cap and (cap.gold or 0) >= dowry then
      cap.gold = cap.gold - dowry
    end
  end

  -- Link spouses bidirectionally in st.families.members
  store.members[a_id] = store.members[a_id] or { family_id = "fam_" .. tostring(a.faction_id or "misc") }
  store.members[b_id] = store.members[b_id] or { family_id = "fam_" .. tostring(b.faction_id or "misc") }
  store.members[a_id].spouse_id = b_id
  store.members[b_id].spouse_id = a_id

  -- Loyalty boost
  a.loyalty = math.min(100, (a.loyalty or 70) + M.MARRIAGE_LOY_BONUS)
  b.loyalty = math.min(100, (b.loyalty or 70) + M.MARRIAGE_LOY_BONUS)

  -- Cross-faction marriage alliance & relation boost
  local alliance_formed = false
  local cross_faction = (a.faction_id and b.faction_id and a.faction_id ~= b.faction_id)
  if cross_faction and ok_dip and diplomacy then
    if type(diplomacy.add_relation) == "function" then
      diplomacy.add_relation(st, a.faction_id, b.faction_id, M.MARRIAGE_REL_BONUS)
    end
    local rel_now = (type(diplomacy.get_relation) == "function") and diplomacy.get_relation(st, a.faction_id, b.faction_id) or 0
    if rel_now >= 20 then
      local key = (a.faction_id < b.faction_id) and (a.faction_id .. "|" .. b.faction_id) or (b.faction_id .. "|" .. a.faction_id)
      st.diplomacy = st.diplomacy or {}
      st.diplomacy[key] = st.diplomacy[key] or {}
      st.diplomacy[key].alliance = true
      st.diplomacy[key].alliance_until = (st.turn_count or 1) + M.MARRIAGE_ALLIANCE_TURNS
      st.diplomacy[key].marriage_alliance = true
      alliance_formed = true
    end
    -- Grant minor diplomatic claim between married houses
    if ok_fam and family and type(family.grant_claim) == "function" then
      family.grant_claim(st, b.faction_id, a_id, 15, "혼인 동맹")
      family.grant_claim(st, a.faction_id, b_id, 15, "혼인 동맹")
    end
  end

  local rec = {
    a_id = a_id,
    b_id = b_id,
    a_name = a.name,
    b_name = b.name,
    a_faction = a.faction_id,
    b_faction = b.faction_id,
    cross_faction = cross_faction,
    alliance_formed = alliance_formed,
    dowry = dowry,
    score = score,
    turn = st.turn_count or 1,
    active = true,
  }
  st.marriages[#st.marriages + 1] = rec

  local ally_note = alliance_formed and " · 혼인 동맹 체결!" or (cross_faction and " · 우호도 상승" or "")
  local msg = string.format("[혼인] %s ↔ %s 혼인 성사%s", a.name or a_id, b.name or b_id, ally_note)
  if ok_state and state and type(state.log) == "function" then
    state.log(st, msg)
  end
  return true, rec
end

function M.divorce(st, a_id)
  local store = ensure_store(st)
  if not store or not a_id then return false, "invalid_args" end
  local ma = store.members[a_id]
  if not ma or not ma.spouse_id then return false, "not_married" end
  local b_id = ma.spouse_id
  local mb = store.members[b_id]
  ma.spouse_id = nil
  if mb and mb.spouse_id == a_id then mb.spouse_id = nil end

  local a = get_general(st, a_id)
  local b = get_general(st, b_id)
  if a then a.loyalty = math.max(0, (a.loyalty or 70) + M.DIVORCE_LOY_PENALTY) end
  if b then b.loyalty = math.max(0, (b.loyalty or 70) + M.DIVORCE_LOY_PENALTY) end

  if a and b and a.faction_id ~= b.faction_id and ok_dip and diplomacy and type(diplomacy.add_relation) == "function" then
    diplomacy.add_relation(st, a.faction_id, b.faction_id, M.DIVORCE_REL_PENALTY)
  end

  for _, rec in ipairs(st.marriages or {}) do
    if rec.active and ((rec.a_id == a_id and rec.b_id == b_id) or (rec.a_id == b_id and rec.b_id == a_id)) then
      rec.active = false
    end
  end

  if ok_state and state and type(state.log) == "function" then
    state.log(st, string.format("[혼인] %s ↔ %s 혼인 파기", a and a.name or a_id, b and b.name or b_id))
  end
  return true
end

function M.list(st, faction_id)
  ensure_store(st)
  local out = {}
  for _, rec in ipairs(st.marriages or {}) do
    if rec.active then
      if not faction_id or rec.a_faction == faction_id or rec.b_faction == faction_id then
        out[#out + 1] = rec
      end
    end
  end
  return out
end

function M.active_alliances(st, faction_id)
  ensure_store(st)
  local out = {}
  local now = st.turn_count or 1
  for _, rec in ipairs(st.marriages or {}) do
    if rec.active and rec.cross_faction and rec.alliance_formed then
      local key = (rec.a_faction < rec.b_faction) and (rec.a_faction .. "|" .. rec.b_faction) or (rec.b_faction .. "|" .. rec.a_faction)
      local d = st.diplomacy and st.diplomacy[key]
      if d and d.alliance and (not d.alliance_until or now < d.alliance_until) then
        if not faction_id or rec.a_faction == faction_id or rec.b_faction == faction_id then
          out[#out + 1] = rec
        end
      end
    end
  end
  return out
end

function M.tick_turn(st)
  local store = ensure_store(st)
  st.marriage_tick_count = (st.marriage_tick_count or 0) + 1
  local tc = st.marriage_tick_count
  local now = st.turn_count or 1

  for _, rec in ipairs(st.marriages or {}) do
    if rec.active then
      local a = get_general(st, rec.a_id)
      local b = get_general(st, rec.b_id)
      local a_dead = (not a) or (a.alive == false)
      local b_dead = (not b) or (b.alive == false)
      if a_dead or b_dead then
        rec.active = false
        rec.ended_reason = "bereavement"
        if store and store.members then
          if store.members[rec.a_id] and store.members[rec.a_id].spouse_id == rec.b_id then
            store.members[rec.a_id].spouse_id = nil
          end
          if store.members[rec.b_id] and store.members[rec.b_id].spouse_id == rec.a_id then
            store.members[rec.b_id].spouse_id = nil
          end
        end
        if ok_state and state and type(state.log) == "function" then
          state.log(st, string.format("[혼인] 사별: %s ↔ %s", rec.a_name or rec.a_id, rec.b_name or rec.b_id))
        end
      elseif rec.cross_faction and tc % 6 == 0 and ok_dip and diplomacy then
        local rel_now = (type(diplomacy.get_relation) == "function") and diplomacy.get_relation(st, rec.a_faction, rec.b_faction) or 0
        if rel_now < 60 and type(diplomacy.add_relation) == "function" then
          diplomacy.add_relation(st, rec.a_faction, rec.b_faction, 1)
        end
      end
    end
  end

  if st.diplomacy then
    for key, d in pairs(st.diplomacy) do
      if type(d) == "table" and d.marriage_alliance and d.alliance and d.alliance_until and now >= d.alliance_until then
        d.alliance = false
        d.marriage_alliance = false
        if ok_state and state and type(state.log) == "function" then
          state.log(st, string.format("[외교] 혼인 동맹 만료: %s", key))
        end
      end
    end
  end

  return st.marriage_tick_count
end

return M
