-- engine/encounters.lua — P15: Same-city two-officer encounters & faction tension
-- Traits are strictly READ-ONLY. Deterministic via st.rng. Capped at <= 2 encounters/turn.

local state = require("engine.state")
local pers = require("engine.personality")
local enc_data = require("data.encounter_lines")

local M = {}

local MAX_ENCOUNTER_LOG = 40
local MAX_EMERGENT_LOG = 60

local function clamp(v, lo, hi)
  v = tonumber(v) or lo
  if v ~= v then return lo end
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

local function pair_name_key(na, nb)
  na = tostring(na or "")
  nb = tostring(nb or "")
  if na < nb then return na .. "|" .. nb end
  return nb .. "|" .. na
end

local function get_rel(st, ga, gb)
  local oki, intr = pcall(require, "engine.intrigue")
  if oki and type(intr.get_relation) == "function" then
    return intr.get_relation(st, ga.id, gb.id), intr
  end
  return nil, nil
end

-- Classify encounter type between two alive officers in the same city.
function M.classify_pair(st, ga, gb)
  if not ga or not gb or ga.id == gb.id or ga.alive == false or gb.alive == false then return nil end
  local rel = get_rel(st, ga, gb)
  local fkey = pair_name_key(ga.name, gb.name)
  local fp = enc_data.FAMOUS_PAIRS[fkey]
  if fp then
    local k = fp.kind
    if not k then
      if rel and rel.kind == "sworn" then k = "sworn_reunion"
      elseif rel and rel.kind == "friend" then k = "banquet"
      else k = "rival_debate" end
    end
    return k, fp
  end

  if rel and rel.kind == "sworn" then return "sworn_reunion", nil end
  if rel and (rel.kind == "rival" or rel.kind == "grudge") then return "rival_debate", nil end

  local ta = pers.get(ga)
  local tb = pers.get(gb)
  if (ta.principle >= 72 and ta.suspicion >= 60 and tb.principle <= 42)
     or (tb.principle >= 72 and tb.suspicion >= 60 and ta.principle <= 42) then
    return "impeach", nil
  elseif ta.cold >= 68 and ta.dominance >= 68 and tb.cold >= 68 and tb.dominance >= 68 then
    return "power_clash", nil
  elseif ta.social >= 66 and tb.social >= 66 then
    return "banquet", nil
  elseif ta.daring >= 70 and tb.daring >= 70 then
    return "spar", nil
  end
  return nil, nil
end

function M.build_encounter(st, ga, gb, kind, famous_override)
  if not st or not ga or not gb or ga.id == gb.id or ga.alive == false or gb.alive == false then return nil end
  local spec = enc_data.BY_TYPE[kind] or enc_data.BY_TYPE.banquet
  local title = (famous_override and famous_override.title) or spec.title
  local rel_delta = spec.rel_delta or 0

  -- Apply relation delta via P5 intrigue (traits never modified)
  local cur_rel, intr = get_rel(st, ga, gb)
  if intr and type(intr.set_relation) == "function" then
    local base_score = (type(cur_rel) == "table" and cur_rel.score) or 0
    local rkind = (type(cur_rel) == "table" and cur_rel.kind) or (rel_delta >= 0 and "friend" or "rival")
    pcall(intr.set_relation, st, ga.id, gb.id, rkind, clamp(base_score + rel_delta, -100, 100))
  end

  if spec.loyalty_a and spec.loyalty_a ~= 0 then
    ga.loyalty = clamp((ga.loyalty or 70) + spec.loyalty_a, 1, 100)
  end
  if spec.loyalty_b and spec.loyalty_b ~= 0 then
    gb.loyalty = clamp((gb.loyalty or 70) + spec.loyalty_b, 1, 100)
  end
  if spec.troops_delta and spec.troops_delta ~= 0 and ga.city_id then
    local city = state.get_city(st, ga.city_id)
    if city then
      city.troops = math.max(0, (city.troops or 0) + spec.troops_delta)
    end
  end

  local lines = {}
  if famous_override and type(famous_override.lines) == "table" then
    for i, ln in ipairs(famous_override.lines) do
      lines[i] = {
        speaker = ln.speaker or ((ln.side == "right") and gb.name or ga.name),
        side = ln.side or ((i % 2 == 1) and "left" or "right"),
        text = ln.text,
      }
    end
  else
    for i, ln in ipairs(spec.lines or {}) do
      local is_right = (ln.side == "right")
      lines[i] = {
        speaker = is_right and gb.name or ga.name,
        side = is_right and "right" or "left",
        text = ln.text,
      }
    end
  end

  local dlg = {
    id = string.format("enc_%s_%s_%s", tostring(kind), tostring(ga.id), tostring(gb.id)),
    title = title,
    context = string.format("%s 조우", ga.city_id and (state.get_city(st, ga.city_id) and state.get_city(st, ga.city_id).name or "") or ""),
    speaker = { name = ga.name, portrait_id = ga.portrait_id or ga.id, side = "left" },
    listener = { name = gb.name, portrait_id = gb.portrait_id or gb.id, side = "right" },
    lines = lines,
    index = 1,
    choices = nil,
    choice_idx = 1,
  }

  local ev = {
    year = st.year or 190,
    month = st.month or 1,
    turn = st.turn_count or 0,
    kind = kind,
    title = title,
    actor_id = ga.id,
    actor_name = ga.name,
    peer_id = gb.id,
    peer_name = gb.name,
    rel_delta = rel_delta,
    dialogue = dlg,
  }

  st.encounter_log = st.encounter_log or {}
  st.encounter_log[#st.encounter_log + 1] = ev
  while #st.encounter_log > MAX_ENCOUNTER_LOG do
    table.remove(st.encounter_log, 1)
  end

  st.emergent_log = st.emergent_log or {}
  st.emergent_log[#st.emergent_log + 1] = {
    year = ev.year,
    month = ev.month,
    turn = ev.turn,
    general_id = ga.id,
    general_name = ga.name,
    peer_id = gb.id,
    peer_name = gb.name,
    action_kind = "enc_" .. tostring(kind),
    action_label = title,
    line = lines[1] and lines[1].text or title,
  }
  while #st.emergent_log > MAX_EMERGENT_LOG do
    table.remove(st.emergent_log, 1)
  end

  state.log(st, string.format("[조우] %s — %s × %s (%+d)", title, ga.name, gb.name, rel_delta))
  local okeq, eq = pcall(require, "engine.event_queue")
  if okeq and type(eq.push) == "function" then
    eq.push(st, dlg)
  end
  return ev
end

-- Run monthly encounter pass (deterministic via st.rng, capped at max_per_turn <= 2).
function M.tick_turn(st, opts)
  if not st or not st.cities or not st.generals then return {} end
  local max_per_turn = math.min(2, (opts and opts.max_per_turn) or 2)
  local chance = (opts and opts.chance) or 0.45
  local rng = st.rng

  local by_city = {}
  for _, g in ipairs(st.generals) do
    if g.alive ~= false and g.city_id and g.faction_id then
      by_city[g.city_id] = by_city[g.city_id] or {}
      by_city[g.city_id][#by_city[g.city_id] + 1] = g
    end
  end

  local cands = {}
  for _, c in ipairs(st.cities) do
    local list = by_city[c.id]
    if list and #list >= 2 then
      for i = 1, #list - 1 do
        for j = i + 1, #list do
          local ga, gb = list[i], list[j]
          if ga.faction_id == gb.faction_id then
            local kind, fp = M.classify_pair(st, ga, gb)
            if kind then
              cands[#cands + 1] = { ga = ga, gb = gb, kind = kind, fp = fp }
            end
          end
        end
      end
    end
  end

  if #cands == 0 then return {} end
  local out = {}
  local used_pairs = {}
  for _ = 1, max_per_turn do
    if rng and rng:float() >= chance then
      break
    end
    local idx = rng and rng:range(1, #cands) or 1
    local pick = cands[idx]
    local pkey = pair_name_key(pick.ga.id, pick.gb.id)
    if not used_pairs[pkey] then
      used_pairs[pkey] = true
      out[#out + 1] = M.build_encounter(st, pick.ga, pick.gb, pick.kind, pick.fp)
    end
  end
  return out
end

return M
