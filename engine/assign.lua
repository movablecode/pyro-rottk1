-- engine/assign.lua — Romance III style domestic officer assignment engine (P4, v0.122.3)
-- Supports assigning an officer per city per turn, trait-influenced efficiency,
-- silence chance, followup continuity lines, and P2_DIALOGUE_SCHEMA output.

local state = require("engine.state")
local commands = require("engine.commands")
local pers = require("engine.personality")
local lines_data = require("data.domestic_lines")

local M = {}

M.TASKS = { "develop", "commerce", "agri", "recruit", "fortify", "order" }
M.TASK_LABELS = lines_data.TASK_LABELS

local VALID_TASK = {}
for _, t in ipairs(M.TASKS) do VALID_TASK[t] = true end

local TASK_STAT = {
  develop  = "pol",
  commerce = "pol",
  agri     = "pol",
  recruit  = "cha",
  fortify  = "ldr",
  order    = "pol",
}

local function clamp(v, lo, hi)
  v = tonumber(v) or lo
  if v ~= v then return lo end
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

-- Assign an officer to a domestic task for city_id.
function M.assign(st, city_id, task, general_id)
  if not st or st.status ~= "playing" then
    return false, "게임이 진행 중이 아닙니다."
  end
  if not VALID_TASK[task] then
    return false, "알 수 없는 업무입니다: " .. tostring(task)
  end
  local city = state.get_city(st, city_id)
  if not city then
    return false, "존재하지 않는 도시입니다."
  end
  if city.faction_id ~= st.player_faction then
    return false, "소유하지 않은 도시에는 배정할 수 없습니다."
  end
  local gen = nil
  if general_id then
    gen = state.get_general(st, general_id)
    if not gen or gen.alive == false or gen.city_id ~= city_id or gen.faction_id ~= city.faction_id then
      return false, "해당 도시에 소속된 장수가 아닙니다."
    end
  else
    gen = state.best_general(st, city_id, TASK_STAT[task] or "pol")
  end

  st.assignments = st.assignments or {}
  local entry = {
    city_id = city_id,
    task = task,
    general_id = gen and gen.id or nil,
    turn = st.turn_count or 1,
  }
  st.assignments[city_id] = entry
  return true, entry
end

function M.get(st, city_id)
  if not st or not st.assignments then return nil end
  return st.assignments[city_id]
end

function M.clear(st, city_id)
  if not st or not st.assignments then return false end
  st.assignments[city_id] = nil
  return true
end

function M.list(st, faction_id)
  local out = {}
  if not st or not st.assignments then return out end
  local target_f = faction_id or st.player_faction
  for cid, entry in pairs(st.assignments) do
    local city = state.get_city(st, cid)
    if city and city.faction_id == target_f then
      out[#out + 1] = entry
    end
  end
  return out
end

local function pick_line(gen, outcome, is_followup)
  local key = is_followup and "followup" or (outcome and "success" or "fail")
  local name = gen and gen.name
  if name and lines_data.FAMOUS[name] and lines_data.FAMOUS[name][key] then
    return lines_data.FAMOUS[name][key]
  end
  local dom_axis = pers.dominant(gen)
  local axis_pool = lines_data.BY_AXIS[dom_axis] or lines_data.BY_AXIS.loyalty
  return axis_pool[key] or axis_pool.success
end

local function build_dialogue(city, gen, task, line_text, is_followup)
  local tlabel = M.TASK_LABELS[task] or task
  local name = gen and gen.name or "지방관"
  local pid = gen and (gen.portrait_id or gen.id) or nil
  local suffix = is_followup and " (후속)" or ""
  return {
    id = string.format("dom_%s_%s_%s", tostring(city.id), tostring(task), tostring(gen and gen.id or "none")),
    title = string.format("%s · %s 보고%s", city.name or city.id, tlabel, suffix),
    context = string.format("%s 내정", city.name or city.id),
    speaker = { name = name, portrait_id = pid, side = "left" },
    listener = nil,
    lines = {
      { speaker = name, side = "left", text = line_text },
    },
    index = 1,
    choices = nil,
    choice_idx = 1,
  }
end

local function exec_order_task(st, city, gen, tend)
  local cost = 60
  if (city.gold or 0) < cost then
    return false, string.format("금이 부족합니다. (필요 %d, 보유 %d)", cost, city.gold or 0), 0
  end
  local pol = (gen and gen.stats and gen.stats.pol) or 45
  local before = city.unrest or 0
  local base_drop = 6 + math.floor(pol / 18) + (tend.public_order_bonus or 0)
  local drop = clamp(base_drop, 2, 25)
  city.gold = math.max(0, (city.gold or 0) - cost)
  city.unrest = clamp(before - drop, 0, 100)
  city.acted = true
  local msg = string.format("%s: %s 치안 유지 (불안 %d→%d, 금 -%d)",
    city.name, gen and gen.name or "지방관", before, city.unrest, cost)
  state.log(st, msg)
  return true, { cmd = "order", city_id = city.id, general_id = gen and gen.id, before = before, after = city.unrest, delta = before - city.unrest, cost_gold = cost, msg = msg }, before - city.unrest
end

-- Execute a domestic task on city_id (uses stored assignment if present, or opts.task/opts.general_id).
function M.run_city(st, city_id, opts)
  if not st or not city_id then return false, "잘못된 요청입니다." end
  opts = opts or {}
  local entry = M.get(st, city_id)
  local task = opts.task or (entry and entry.task)
  if not task then
    return false, "배정된 업무가 없습니다."
  end
  local city = state.get_city(st, city_id)
  if not city then
    return false, "존재하지 않는 도시입니다."
  end
  local gen_id = opts.general_id or (entry and entry.general_id)
  local gen = gen_id and state.get_general(st, gen_id) or state.best_general(st, city_id, TASK_STAT[task] or "pol")
  local tend = pers.tendencies(gen)

  local ok_cmd, res
  if task == "order" then
    ok_cmd, res = exec_order_task(st, city, gen, tend)
  else
    local cmd_fn = commands[task]
    if type(cmd_fn) ~= "function" then
      return false, "알 수 없는 업무입니다: " .. tostring(task)
    end
    ok_cmd, res = cmd_fn(st, city_id, gen and gen.id or nil, city.faction_id)
  end

  -- Trait-influenced bonus effect when task succeeds
  local bonus_delta = 0
  if ok_cmd and type(res) == "table" then
    local d_bonus = tend.domestic_bonus or 0 -- [-0.25, +0.25]
    if d_bonus > 0.04 and task == "develop" then
      bonus_delta = math.max(1, math.floor(d_bonus * 10 + 0.5))
      city.dev = clamp((city.dev or 0) + bonus_delta, 0, 100)
      res.after = city.dev
      res.delta = (res.delta or 0) + bonus_delta
    elseif d_bonus > 0.04 and task == "commerce" then
      bonus_delta = math.max(1, math.floor(d_bonus * 10 + 0.5))
      city.commerce = clamp((city.commerce or 0) + bonus_delta, 0, 100)
      res.after = city.commerce
      res.delta = (res.delta or 0) + bonus_delta
    elseif d_bonus > 0.04 and task == "agri" then
      bonus_delta = math.max(1, math.floor(d_bonus * 10 + 0.5))
      city.agri = clamp((city.agri or 0) + bonus_delta, 0, 100)
      res.after = city.agri
      res.delta = (res.delta or 0) + bonus_delta
    elseif d_bonus > 0.04 and task == "fortify" then
      bonus_delta = math.max(1, math.floor(d_bonus * 10 + 0.5))
      city.defense = clamp((city.defense or 0) + bonus_delta, 0, 100)
      res.after = city.defense
      res.delta = (res.delta or 0) + bonus_delta
    end
  end

  -- Track continuity (followup on consecutive success)
  st.last_domestic_speaker = st.last_domestic_speaker or {}
  local is_followup = false
  local gid_key = gen and gen.id or nil
  if ok_cmd and gid_key then
    local prev = st.last_domestic_speaker[gid_key]
    if prev and prev.outcome == "success" and ((st.turn_count or 1) - (prev.turn or 0)) <= 2 then
      is_followup = true
    end
    st.last_domestic_speaker[gid_key] = { task = task, outcome = "success", turn = st.turn_count or 1 }
  elseif gid_key then
    st.last_domestic_speaker[gid_key] = { task = task, outcome = "fail", turn = st.turn_count or 1 }
  end

  -- Determine silence vs speech
  local dom_axis = pers.dominant(gen)
  local silence_prob = clamp(lines_data.SILENCE_CHANCE[dom_axis] or 0.25, 0.0, 0.8)
  local silent = false
  if opts.force_silent == true then
    silent = true
  elseif opts.force_speak == true then
    silent = false
  elseif st.rng and st.rng:float() < silence_prob then
    silent = true
  end

  local dialogue = nil
  local toast = nil
  if not silent then
    local text = pick_line(gen, ok_cmd, is_followup)
    dialogue = build_dialogue(city, gen, task, text, is_followup)
    toast = string.format("%s: \"%s\"", gen and gen.name or "지방관", text)
  end

  return ok_cmd, {
    cmd = task,
    city_id = city.id,
    general_id = gid_key,
    general_name = gen and gen.name or "지방관",
    success = ok_cmd and true or false,
    silent = silent,
    is_followup = is_followup,
    bonus_delta = bonus_delta,
    toast = toast,
    dialogue = dialogue,
    detail = res,
    msg = (type(res) == "table" and res.msg) or tostring(res or ""),
  }
end

-- Execute all assigned domestic tasks for faction_id and clear executed assignments.
function M.run_all(st, faction_id, opts)
  if not st then return {}, {} end
  local target_f = faction_id or st.player_faction
  local entries = M.list(st, target_f)
  local results = {}
  local dialogues = {}
  for _, entry in ipairs(entries) do
    local ok, res = M.run_city(st, entry.city_id, opts)
    results[#results + 1] = { ok = ok, result = res }
    if type(res) == "table" and res.dialogue then
      dialogues[#dialogues + 1] = res.dialogue
    end
    M.clear(st, entry.city_id)
  end
  return results, dialogues
end

return M
