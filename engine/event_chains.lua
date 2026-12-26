-- engine/event_chains.lua — C5 Multi-step CK-style Narrative Event Chain Engine
-- API:
--   event_chains.catalog() -> { chain_def, ... }
--   event_chains.start(st, chain_id, ctx_data) -> ok, inst_or_err
--   event_chains.active(st) -> { inst, ... }
--   event_chains.current_step(st, chain_id) -> step_def, chain_def
--   event_chains.choose(st, chain_id, choice_idx) -> ok, result_or_err
--   event_chains.history(st) -> { completed_rec, ... }
--   event_chains.tick_turn(st) -> started_count

local ok_data, chain_defs = pcall(require, "data.event_chains")
if not ok_data or type(chain_defs) ~= "table" then chain_defs = {} end

local ok_state, state = pcall(require, "engine.state")

local M = {}

local DEF_BY_ID = {}
for _, def in ipairs(chain_defs) do
  if def and def.id then DEF_BY_ID[def.id] = def end
end

local function ensure_store(st)
  if not st then return nil end
  st.event_chains = st.event_chains or { active = {}, history = {} }
  if type(st.event_chains.active) ~= "table" then st.event_chains.active = {} end
  if type(st.event_chains.history) ~= "table" then st.event_chains.history = {} end
  return st.event_chains
end

local function find_step(def, step_id)
  if not def or type(def.steps) ~= "table" then return nil end
  for _, s in ipairs(def.steps) do
    if s.id == step_id then return s end
  end
  return nil
end

local function apply_effects(st, fid, effects)
  if not st or type(effects) ~= "table" then return end
  local cap = nil
  if st.cities then
    for _, c in ipairs(st.cities) do
      if c.faction_id == fid and (not cap or (c.gold or 0) > (cap.gold or 0)) then
        cap = c
      end
    end
  end
  if cap then
    if effects.gold then cap.gold = math.max(0, (cap.gold or 0) + effects.gold) end
    if effects.troops then cap.troops = math.max(0, (cap.troops or 0) + effects.troops) end
    if effects.unrest then cap.unrest = math.max(0, math.min(100, (cap.unrest or 0) + effects.unrest)) end
  end
  if effects.legitimacy then
    st.faction_legitimacy = st.faction_legitimacy or {}
    st.faction_legitimacy[fid] = math.max(0, math.min(100, (st.faction_legitimacy[fid] or 70) + effects.legitimacy))
  end
  if effects.stability then
    local okp, pol = pcall(require, "engine.policies")
    if okp and pol and type(pol.adjust_stability) == "function" then
      pcall(pol.adjust_stability, st, fid, effects.stability)
    end
  end
  if effects.loyalty and fid then
    for _, g in ipairs(st.generals or {}) do
      if g.faction_id == fid and g.alive ~= false then
        g.loyalty = math.max(0, math.min(100, (g.loyalty or 70) + effects.loyalty))
      end
    end
  end
  if effects.claim and fid then
    local okf, fam = pcall(require, "engine.family")
    if okf and fam and type(fam.grant_claim) == "function" then
      local ranked = fam.heirs(st, fid)
      if ranked and ranked[1] then
        fam.grant_claim(st, fid, ranked[1].id, effects.claim, "서사 유산")
      end
    end
  end
end

function M.catalog()
  return chain_defs
end

function M.start(st, chain_id, ctx_data)
  local store = ensure_store(st)
  if not store or not chain_id then return false, "invalid_args" end
  local def = DEF_BY_ID[chain_id]
  if not def or not def.steps or #def.steps == 0 then return false, "unknown_chain" end
  if store.active[chain_id] then return false, "already_active" end

  local fid = (ctx_data and ctx_data.faction_id) or st.player_faction
  local inst = {
    chain_id = chain_id,
    title = def.title,
    category = def.category,
    faction_id = fid,
    step_id = def.steps[1].id,
    started_turn = st.turn_count or 1,
    choices_made = {},
  }
  store.active[chain_id] = inst

  if ok_state and state and type(state.log) == "function" then
    state.log(st, string.format("[서사] 연쇄 이벤트 시작: %s — %s", def.title or chain_id, def.steps[1].title or ""))
  end
  return true, inst
end

function M.active(st)
  local store = ensure_store(st)
  if not store then return {} end
  local out = {}
  for _, inst in pairs(store.active) do
    out[#out + 1] = inst
  end
  table.sort(out, function(a, b) return a.chain_id < b.chain_id end)
  return out
end

function M.current_step(st, chain_id)
  local store = ensure_store(st)
  if not store or not chain_id then return nil end
  local inst = store.active[chain_id]
  if not inst then return nil end
  local def = DEF_BY_ID[chain_id]
  if not def then return nil end
  return find_step(def, inst.step_id), def
end

function M.choose(st, chain_id, choice_idx)
  local store = ensure_store(st)
  if not store or not chain_id then return false, "invalid_args" end
  local inst = store.active[chain_id]
  if not inst then return false, "not_active" end
  local def = DEF_BY_ID[chain_id]
  local step = def and find_step(def, inst.step_id) or nil
  if not step or type(step.choices) ~= "table" then return false, "bad_step" end

  local idx = math.floor(tonumber(choice_idx) or 1)
  local ch = step.choices[idx]
  if not ch then return false, "bad_choice" end

  apply_effects(st, inst.faction_id or st.player_faction, ch.effects)
  inst.choices_made[#inst.choices_made + 1] = { step_id = step.id, choice_idx = idx, label = ch.label }

  local completed = false
  if ch.next_step and find_step(def, ch.next_step) then
    inst.step_id = ch.next_step
  else
    completed = true
    inst.completed_turn = st.turn_count or 1
    store.history[#store.history + 1] = inst
    store.active[chain_id] = nil
    if ok_state and state and type(state.log) == "function" then
      state.log(st, string.format("[서사] 연쇄 이벤트 완결: %s", def.title or chain_id))
    end
  end
  return true, {
    chain_id = chain_id,
    completed = completed,
    next_step = (not completed) and inst.step_id or nil,
    choice_label = ch.label,
    effects = ch.effects,
  }
end

function M.history(st)
  local store = ensure_store(st)
  if not store then return {} end
  return store.history
end

function M.tick_turn(st)
  local store = ensure_store(st)
  if not store then return 0 end
  st.event_chains_tick_count = (st.event_chains_tick_count or 0) + 1
  -- Gentle deterministic trigger when no chain is active (every 6 turns)
  local active_n = 0
  for _ in pairs(store.active) do active_n = active_n + 1 end
  if active_n == 0 and st.player_faction and ((st.turn_count or 0) % 6 == 0) and #chain_defs > 0 then
    local pick_idx = ((st.event_chains_tick_count or 1) % #chain_defs) + 1
    local ok = M.start(st, chain_defs[pick_idx].id, { faction_id = st.player_faction })
    if ok then return 1 end
  end
  return 0
end

return M
