-- engine/dialogue_hooks.lua — Contextual reaction hooks for battle, diplomacy, and domestic events (P12, v0.122.14)
-- Traits are strictly READ-ONLY. Reuses P2_DIALOGUE_SCHEMA and emergent_log schema.

local state = require("engine.state")
local pers = require("engine.personality")
local hooks_data = require("data.dialogue_hooks")

local M = {}

local MAX_EMERGENT_LOG = 60

-- Classify a general's read-only 6 MBTI-like axes into a reaction archetype.
function M.classify_combo(g)
  local t = pers.get(g)
  if t.cold >= 68 and t.principle <= 45 then
    return "cold_opportunist"
  elseif t.cold >= 68 and t.principle >= 70 then
    return "cold_principle"
  elseif t.suspicion >= 72 and t.cold >= 60 then
    return "suspicious_cold"
  elseif t.daring >= 72 and t.principle <= 45 then
    return "daring_opportunist"
  elseif t.social >= 68 and t.dominance >= 68 then
    return "social_dominant"
  elseif t.principle >= 70 and t.cold <= 45 then
    return "warm_principle"
  end
  return "default"
end

local function pick_line(st, g, hook_key)
  local combo = M.classify_combo(g)
  local famous_pool = g and g.name and hooks_data.FAMOUS[g.name] or nil
  if famous_pool and #famous_pool > 0 and st and st.rng and st.rng:range(1, 100) <= 45 then
    local idx = st.rng:range(1, #famous_pool)
    return famous_pool[idx], combo
  end
  local cpool = hooks_data.BY_COMBO[combo] or hooks_data.BY_COMBO.default
  local line = (cpool and cpool[hook_key]) or hooks_data.BY_COMBO.default[hook_key] or "상황을 지켜보겠소."
  return line, combo
end

local function make_dialogue(hook_key, title, actor_g, peer_g, lines)
  local a_name = actor_g and actor_g.name or "장수"
  local a_pid = actor_g and (actor_g.portrait_id or actor_g.id) or nil
  local listener = nil
  if peer_g then
    listener = {
      name = peer_g.name or "동료",
      portrait_id = peer_g.portrait_id or peer_g.id,
      side = "right",
    }
  end
  return {
    id = string.format("hook_%s_%s", tostring(hook_key), tostring(actor_g and actor_g.id or "none")),
    title = title,
    context = hook_key,
    speaker = { name = a_name, portrait_id = a_pid, side = "left" },
    listener = listener,
    lines = lines,
    index = 1,
    choices = nil,
    choice_idx = 1,
  }
end

local function record_hook(st, actor_g, peer_g, hook_key, line, title, combo, opts)
  local name = actor_g and actor_g.name or "장수"
  local toast = string.format("%s: \"%s\"", name, line)
  if (not opts or opts.record ~= false) and st then
    st.emergent_log = st.emergent_log or {}
    st.emergent_log[#st.emergent_log + 1] = {
      year = st.year or 190,
      month = st.month or 1,
      turn = st.turn_count or 0,
      general_id = actor_g and actor_g.id or nil,
      general_name = name,
      peer_id = peer_g and peer_g.id or nil,
      peer_name = peer_g and peer_g.name or nil,
      action_kind = "hook_" .. tostring(hook_key),
      action_label = title,
      combo = combo,
      line = line,
    }
    while #st.emergent_log > MAX_EMERGENT_LOG do
      table.remove(st.emergent_log, 1)
    end
    state.log(st, string.format("[%s] %s", title, toast))
  end
  return toast
end

local BATTLE_TITLES = {
  win     = "전투 승리",
  lose    = "전투 패배",
  capture = "도시 함락",
  fall    = "장수 전사",
}

function M.on_battle(st, actor_g, peer_g, outcome, opts)
  local valid = { win = "battle_win", lose = "battle_lose", capture = "city_capture", fall = "officer_fall" }
  local hook_key = valid[outcome] or "battle_win"
  local title = BATTLE_TITLES[outcome] or "전투 보고"
  local line, combo = pick_line(st, actor_g, hook_key)
  local lines = { { speaker = actor_g and actor_g.name or "장수", side = "left", text = line } }
  if peer_g then
    local pline = pick_line(st, peer_g, hook_key)
    lines[#lines + 1] = { speaker = peer_g.name or "동료", side = "right", text = pline }
  end
  local dlg = make_dialogue(hook_key, title, actor_g, peer_g, lines)
  local toast = record_hook(st, actor_g, peer_g, hook_key, line, title, combo, opts)
  return {
    hook = hook_key,
    combo = combo,
    actor_id = actor_g and actor_g.id or nil,
    actor_name = actor_g and actor_g.name or nil,
    peer_id = peer_g and peer_g.id or nil,
    peer_name = peer_g and peer_g.name or nil,
    toast = toast,
    dialogue = dlg,
  }
end

local DIP_TITLES = {
  ally   = "동맹 체결",
  truce  = "휴전 협정",
  betray = "동맹 파기",
}

function M.on_diplomacy(st, rep_g, kind, opts)
  local valid = { ally = "dip_ally", truce = "dip_truce", betray = "dip_betray" }
  local hook_key = valid[kind] or "dip_ally"
  local title = DIP_TITLES[kind] or "외교 보고"
  local line, combo = pick_line(st, rep_g, hook_key)
  local lines = { { speaker = rep_g and rep_g.name or "사신", side = "left", text = line } }
  local dlg = make_dialogue(hook_key, title, rep_g, nil, lines)
  local toast = record_hook(st, rep_g, nil, hook_key, line, title, combo, opts)
  return {
    hook = hook_key,
    combo = combo,
    actor_id = rep_g and rep_g.id or nil,
    actor_name = rep_g and rep_g.name or nil,
    toast = toast,
    dialogue = dlg,
  }
end

function M.on_domestic(st, actor_g, peer_g, success, opts)
  local hook_key = success and "dom_success" or "dom_fail"
  local title = success and "내정 성과" or "내정 보고"
  local line, combo = pick_line(st, actor_g, hook_key)
  local lines = { { speaker = actor_g and actor_g.name or "담당관", side = "left", text = line } }
  if peer_g then
    local comments = success and hooks_data.PEER_COMMENTS.success or hooks_data.PEER_COMMENTS.fail
    local idx = (st and st.rng and st.rng:range(1, #comments)) or 1
    lines[#lines + 1] = { speaker = peer_g.name or "동료", side = "right", text = comments[idx] }
  end
  local dlg = make_dialogue(hook_key, title, actor_g, peer_g, lines)
  local toast = record_hook(st, actor_g, peer_g, hook_key, line, title, combo, opts)
  return {
    hook = hook_key,
    combo = combo,
    actor_id = actor_g and actor_g.id or nil,
    actor_name = actor_g and actor_g.name or nil,
    peer_id = peer_g and peer_g.id or nil,
    peer_name = peer_g and peer_g.name or nil,
    toast = toast,
    dialogue = dlg,
  }
end

return M
