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

-- Bloodline heir ranking for a faction (used by intrigue.handle_succession)
-- Priority: close blood kin to ruler > clan > non-kin, then ldr/loyalty/ambition.
function M.heirs(st, faction_id)
  local store = ensure_store(st)
  if not store or not faction_id then return {} end
  local fac = nil
  if ok_state and state and type(state.get_faction) == "function" then
    fac = state.get_faction(st, faction_id)
  else
    for _, f in ipairs(st.factions or {}) do
      if f.id == faction_id then fac = f; break end
    end
  end
  local ruler_id = fac and fac.ruler_id or nil
  local out = {}
  for _, g in ipairs(st.generals or {}) do
    if g.faction_id == faction_id and g.id ~= ruler_id and g.alive ~= false then
      local rel, dist = "none", 99
      if ruler_id then
        rel, dist = M.kin(st, ruler_id, g.id)
      end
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
      local score = bonus + ldr * 0.45 + (g.loyalty or 70) * 0.30 + amb * 0.25
      out[#out + 1] = {
        gen = g,
        id = g.id,
        relation = rel,
        distance = dist,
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

-- Monthly tick: maintain family index & deterministic tick counter
function M.tick_turn(st)
  local store = ensure_store(st)
  if not store then return 0 end
  st.family_tick_count = (st.family_tick_count or 0) + 1
  return st.family_tick_count
end

return M
