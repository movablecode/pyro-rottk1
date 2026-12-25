-- engine/dialogue.lua — Conditional character dialogue & choice engine (P2, v0.122.1)

local state = require("engine.state")
local pers = require("engine.personality")
local dialogues_data = require("data.dialogues")

local M = {}

local function find_general_by_name(st, name)
  if not st or not st.generals or not name then return nil end
  for _, g in ipairs(st.generals) do
    if g.name == name and g.faction_id ~= nil then
      return g
    end
  end
  return nil
end

local function matches_trait_cond(g, cond)
  if not cond then return true end
  if not g then return false end
  local t = pers.get(g)
  local v = t[cond.axis]
  if v == nil then
    local d = pers.derived(g)
    v = d[cond.axis]
  end
  if v == nil then return false end
  if cond.min ~= nil and v < cond.min then return false end
  if cond.max ~= nil and v > cond.max then return false end
  return true
end

local function pick_generic_speaker(st, cond)
  if not st or not st.generals then return nil end
  local preferred = {}
  local fallback = {}
  for _, g in ipairs(st.generals) do
    if g.faction_id == st.player_faction and matches_trait_cond(g, cond) then
      preferred[#preferred + 1] = g
    elseif g.faction_id ~= nil and matches_trait_cond(g, cond) then
      fallback[#fallback + 1] = g
    end
  end
  if #preferred > 0 then
    local idx = st.rng and (math.floor(st.rng:float() * #preferred) + 1) or 1
    if idx > #preferred then idx = #preferred end
    return preferred[idx]
  end
  if #fallback > 0 then
    local idx = st.rng and (math.floor(st.rng:float() * #fallback) + 1) or 1
    if idx > #fallback then idx = #fallback end
    return fallback[idx]
  end
  return nil
end

local function build_active(entry, speaker_g, listener_g)
  local lines = {}
  for i, ln in ipairs(entry.lines or {}) do
    local sp_name = ln.speaker
    if sp_name == "*" then
      sp_name = speaker_g and speaker_g.name or "장수"
    end
    local pid = nil
    if speaker_g and sp_name == speaker_g.name then
      pid = speaker_g.portrait_id or speaker_g.id
    elseif listener_g and sp_name == listener_g.name then
      pid = listener_g.portrait_id or listener_g.id
    end
    lines[i] = {
      speaker = sp_name,
      portrait_id = pid,
      text = ln.text or "",
    }
  end

  local choices = nil
  if type(entry.choices) == "table" and #entry.choices > 0 then
    choices = {}
    for i, ch in ipairs(entry.choices) do
      choices[i] = { label = ch.label, effect = ch.effect }
    end
  end

  return {
    id = entry.id,
    title = entry.title or "",
    context = entry.context or "turn",
    speaker_id = speaker_g and speaker_g.id or nil,
    speaker_name = speaker_g and speaker_g.name or entry.speaker,
    speaker_portrait = speaker_g and (speaker_g.portrait_id or speaker_g.id) or nil,
    listener_id = listener_g and listener_g.id or nil,
    listener_name = listener_g and listener_g.name or entry.listener,
    listener_portrait = listener_g and (listener_g.portrait_id or listener_g.id) or nil,
    lines = lines,
    line_idx = 1,
    choices = choices,
  }
end

-- Find all dialogue entries matching current year, living speaker, trait_cond, and unseen status.
function M.find_candidates(st, context)
  if not st then return {} end
  st.seen_dialogues = st.seen_dialogues or {}
  local year = st.year or 190
  local out = {}

  for _, entry in ipairs(dialogues_data) do
    if not st.seen_dialogues[entry.id] then
      local ctx_ok = (context == nil) or (entry.context == context)
      local year_ok = ((entry.min_year == nil) or year >= entry.min_year)
                  and ((entry.max_year == nil) or year <= entry.max_year)
      if ctx_ok and year_ok then
        local sp_g, ls_g
        if entry.speaker == "*" then
          sp_g = pick_generic_speaker(st, entry.trait_cond)
        else
          sp_g = find_general_by_name(st, entry.speaker)
          if sp_g and not matches_trait_cond(sp_g, entry.trait_cond) then
            sp_g = nil
          end
        end
        if sp_g then
          if entry.listener then
            ls_g = find_general_by_name(st, entry.listener)
          end
          out[#out + 1] = {
            entry = entry,
            speaker = sp_g,
            listener = ls_g,
          }
        end
      end
    end
  end
  return out
end

-- Deterministically roll for a dialogue event; if triggered, sets st.active_dialogue.
function M.roll_event(st, context, chance)
  if not st or st.active_dialogue then return nil end
  chance = (chance ~= nil) and chance or 0.35
  local cands = M.find_candidates(st, context)
  if #cands == 0 then return nil end
  local r = st.rng and st.rng:float() or 0
  if r >= chance then
    return nil
  end
  local pick_r = st.rng and st.rng:float() or 0
  local idx = math.floor(pick_r * #cands) + 1
  if idx > #cands then idx = #cands end
  local chosen = cands[idx]
  local active = build_active(chosen.entry, chosen.speaker, chosen.listener)
  st.active_dialogue = active
  return active
end

-- Force-open a specific dialogue by ID (useful for scripted events & tests).
function M.trigger_by_id(st, dlg_id)
  if not st or not dlg_id then return nil end
  for _, entry in ipairs(dialogues_data) do
    if entry.id == dlg_id then
      local sp_g = (entry.speaker == "*") and pick_generic_speaker(st, entry.trait_cond) or find_general_by_name(st, entry.speaker)
      local ls_g = entry.listener and find_general_by_name(st, entry.listener) or nil
      local active = build_active(entry, sp_g, ls_g)
      st.active_dialogue = active
      return active
    end
  end
  return nil
end

-- Advance to the next line. Returns "next" | "choices" | "done".
function M.advance(st)
  if not st or not st.active_dialogue then return "done" end
  local dlg = st.active_dialogue
  local n = #(dlg.lines or {})
  if (dlg.line_idx or 1) < n then
    dlg.line_idx = (dlg.line_idx or 1) + 1
    return "next"
  end
  if type(dlg.choices) == "table" and #dlg.choices > 0 then
    return "choices"
  end
  st.seen_dialogues = st.seen_dialogues or {}
  st.seen_dialogues[dlg.id] = true
  st.active_dialogue = nil
  return "done"
end

-- Apply choice effects (trait axes + loyalty), mark seen, close dialogue, and log.
function M.choose(st, choice_idx)
  if not st or not st.active_dialogue then return false, "no active dialogue" end
  local dlg = st.active_dialogue
  if dlg.is_novel then
    local okn, nov = pcall(require, "engine.novel_events")
    if okn and nov.apply_choice then
      return nov.apply_choice(st, dlg, choice_idx)
    end
  end
  local choices = dlg.choices
  if type(choices) ~= "table" or #choices == 0 then
    M.dismiss(st)
    return false, "no choices"
  end
  choice_idx = math.floor(tonumber(choice_idx) or 1)
  local ch = choices[choice_idx]
  if not ch then
    return false, "invalid choice"
  end

  local sp_g = dlg.speaker_id and state.get_general(st, dlg.speaker_id) or nil
  local eff = ch.effect or {}
  -- Traits are READ-ONLY during gameplay (v0.122.7 owner rule): apply loyalty change only.
  if sp_g and eff.loyalty then
    sp_g.loyalty = math.max(0, math.min(100, math.floor((sp_g.loyalty or 70) + (tonumber(eff.loyalty) or 0))))
  end

  st.seen_dialogues = st.seen_dialogues or {}
  st.seen_dialogues[dlg.id] = true
  st.active_dialogue = nil
  state.log(st, string.format("[대화] %s — %s 선택", dlg.title or dlg.id, ch.label or tostring(choice_idx)))
  return true, ch
end

-- Dismiss active dialogue and mark it seen.
function M.dismiss(st)
  if not st or not st.active_dialogue then return false end
  st.seen_dialogues = st.seen_dialogues or {}
  st.seen_dialogues[st.active_dialogue.id] = true
  st.active_dialogue = nil
  return true
end

return M
