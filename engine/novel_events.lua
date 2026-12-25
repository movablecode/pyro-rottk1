-- engine/novel_events.lua — Conditional Romance of the Three Kingdoms novel event engine (P3, v0.122.2)

local state = require("engine.state")
local pers = require("engine.personality")
local novel_data = require("data.novel_events")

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

local function has_all_generals(st, names)
  if type(names) ~= "table" or #names == 0 then return true end
  for _, name in ipairs(names) do
    if not find_general_by_name(st, name) then
      return false
    end
  end
  return true
end

local function build_dialogue_payload(entry, speaker_g, listener_g)
  local lines = {}
  for i, ln in ipairs(entry.lines or {}) do
    local sp_name = ln.speaker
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
    is_novel = true,
    title = entry.title or "",
    context = "novel",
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

-- Check conditions and trigger at most 1 unseen novel event per turn.
function M.check(st)
  if not st or st.active_dialogue then return nil end
  st.seen_novel_events = st.seen_novel_events or {}
  st.seen_dialogues = st.seen_dialogues or {}
  local year = st.year or 190

  for _, entry in ipairs(novel_data) do
    if not st.seen_novel_events[entry.id] then
      local year_ok = ((entry.min_year == nil) or year >= entry.min_year)
                  and ((entry.max_year == nil) or year <= entry.max_year)
      local scen_ok = (entry.scenario == nil) or (st.scenario_id == entry.scenario)
      if year_ok and scen_ok and has_all_generals(st, entry.required_generals) then
        local sp_g = find_general_by_name(st, entry.speaker)
        local ls_g = entry.listener and find_general_by_name(st, entry.listener) or nil
        local active = build_dialogue_payload(entry, sp_g, ls_g)
        st.seen_novel_events[entry.id] = true
        st.seen_dialogues[entry.id] = true
        st.active_dialogue = active
        return active
      end
    end
  end
  return nil
end

-- Safely apply choice effects: traits, loyalty, city resources, and bonds/relations.
function M.apply_choice(st, evt, choice_idx)
  if not st or not evt then return false, "invalid event" end
  local choices = evt.choices
  if type(choices) ~= "table" or #choices == 0 then
    return false, "no choices"
  end
  choice_idx = math.floor(tonumber(choice_idx) or 1)
  local ch = choices[choice_idx]
  if not ch then
    return false, "invalid choice"
  end

  local eff = ch.effect or {}
  local sp_g = evt.speaker_id and state.get_general(st, evt.speaker_id) or nil
  local ls_g = evt.listener_id and state.get_general(st, evt.listener_id) or nil

  -- 1. Personality traits & loyalty
  if sp_g then
    for k, delta in pairs(eff) do
      if k == "loyalty" then
        sp_g.loyalty = math.max(0, math.min(100, math.floor((sp_g.loyalty or 70) + (tonumber(delta) or 0))))
        pers.adjust(sp_g, "loyalty", delta)
      elseif k == "ambition" or k == "valor" or k == "cunning" or k == "benevolence" or k == "scheme" then
        pers.adjust(sp_g, k, delta)
      end
    end
  end

  -- 2. City resources (apply to player's first city, fallback to speaker's city)
  local target_city = nil
  local pcs = state.faction_cities(st, st.player_faction)
  if #pcs > 0 then
    target_city = pcs[1]
  elseif sp_g and sp_g.city_id then
    target_city = state.get_city(st, sp_g.city_id)
  end

  if target_city then
    if eff.gold then
      target_city.gold = math.max(0, math.floor((target_city.gold or 0) + eff.gold))
    end
    if eff.food then
      target_city.food = math.max(0, math.floor((target_city.food or 0) + eff.food))
    end
    if eff.troops then
      target_city.troops = math.max(0, math.floor((target_city.troops or 0) + eff.troops))
    end
    if eff.defense then
      target_city.defense = math.max(0, math.min(100, math.floor((target_city.defense or 0) + eff.defense)))
    end
  end

  -- 3. Relation / bonds (optional engine.bonds integration)
  if eff.relation and sp_g and ls_g then
    local okb, bonds = pcall(require, "engine.bonds")
    if okb and bonds then
      if type(bonds.add_affinity) == "function" then
        pcall(bonds.add_affinity, st, sp_g.id, ls_g.id, eff.relation)
      elseif type(bonds.adjust) == "function" then
        pcall(bonds.adjust, st, sp_g.id, ls_g.id, eff.relation)
      end
    end
  end

  st.seen_novel_events = st.seen_novel_events or {}
  st.seen_novel_events[evt.id] = true
  st.seen_dialogues = st.seen_dialogues or {}
  st.seen_dialogues[evt.id] = true
  st.active_dialogue = nil
  state.log(st, string.format("[소설 이벤트] %s — %s 선택", evt.title or evt.id, ch.label or tostring(choice_idx)))
  return true, ch
end

return M
