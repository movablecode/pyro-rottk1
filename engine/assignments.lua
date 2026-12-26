-- engine/assignments.lua — A1 Officer-centric tasks with multi-officer teams & autonomous mode
-- The unit of assignment is the OFFICER (1 officer = 1 task per month).
-- Up to MAX_TEAM_SIZE (3) officers may stack on the same city task with diminishing returns.
-- Performance is driven mostly by ability stats (ldr/int/pol/cha) and slightly by 6-axis traits.

local state = require("engine.state")
local pers = require("engine.personality")
local lines_data = require("data.domestic_lines")

local M = {}

M.MAX_TEAM_SIZE = 3
M.TASKS = { "develop", "commerce", "agri", "recruit", "fortify", "order" }
M.ALL_TASKS = { "develop", "commerce", "agri", "recruit", "fortify", "order", "autonomous" }
M.LABELS = {
  develop    = "개발",
  commerce   = "상업",
  agri       = "농업",
  recruit    = "징병",
  fortify    = "축성",
  order      = "치안",
  autonomous = "자율",
}
M.FULL_LABELS = {
  develop    = "도시개발:개발",
  commerce   = "도시개발:상업",
  agri       = "도시개발:농업",
  recruit    = "군사:징병",
  fortify    = "군사:축성",
  order      = "내정:치안",
  autonomous = "자율임무",
}

local TASK_STAT = {
  develop  = "pol",
  commerce = "int",
  agri     = "pol",
  recruit  = "cha",
  fortify  = "ldr",
  order    = "cha",
}
M.TASK_STAT = TASK_STAT

local STAT_LABELS = {
  ldr = "통",
  int = "지",
  pol = "정",
  cha = "매",
  war = "무",
}
M.STAT_LABELS = STAT_LABELS

-- Diminishing returns multipliers applied to stacked team contributors (sorted high→low)
M.TEAM_MULT = { 1.0, 0.72, 0.52 }

local VALID_TASK = {}
for _, t in ipairs(M.ALL_TASKS) do VALID_TASK[t] = true end
local VALID_WORK_TASK = {}
for _, t in ipairs(M.TASKS) do VALID_WORK_TASK[t] = true end

local function clamp(v, lo, hi)
  v = tonumber(v) or lo
  if v ~= v then return lo end
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

local function is_alive_in_city(gen, city)
  return gen ~= nil
    and city ~= nil
    and gen.alive ~= false
    and gen.city_id == city.id
    and gen.faction_id == city.faction_id
end

-- Ensure st.officer_tasks exists and migrate any legacy city.assignments entries once.
local function ensure_store(st)
  if not st then return {} end
  if type(st.officer_tasks) ~= "table" then
    st.officer_tasks = {}
    if st.cities then
      for _, city in ipairs(st.cities) do
        if type(city.assignments) == "table" then
          for task, gid in pairs(city.assignments) do
            if VALID_TASK[task] and gid and st.officer_tasks[gid] == nil then
              local gen = state.get_general(st, gid)
              if is_alive_in_city(gen, city) then
                st.officer_tasks[gid] = {
                  city_id = city.id,
                  task = task,
                  autonomous = (task == "autonomous"),
                  chosen_task = nil,
                  progress = 0,
                  last_grade = nil,
                  last_delta = 0,
                }
              end
            end
          end
        end
      end
    end
  end
  return st.officer_tasks
end

-- Keep legacy city.assignments[task] = lead_general_id in sync for backward compatibility.
local function sync_legacy_city_view(st, city_id)
  local city = state.get_city(st, city_id)
  if not city then return end
  local store = (type(st.officer_tasks) == "table") and st.officer_tasks or {}
  local view = {}
  for _, task in ipairs(M.TASKS) do
    local first_gid = nil
    for gid, rec in pairs(store) do
      if rec and rec.city_id == city_id and rec.task == task then
        local gen = state.get_general(st, gid)
        if is_alive_in_city(gen, city) then
          if not first_gid or gid < first_gid then
            first_gid = gid
          end
        end
      end
    end
    if first_gid then
      view[task] = first_gid
    end
  end
  city.assignments = view
end

-- Prune dead / moved / wrong-faction officer entries in a city.
local function prune_invalid(st)
  local store = ensure_store(st)
  local removed = {}
  for gid, rec in pairs(store) do
    local gen = state.get_general(st, gid)
    local city = rec and state.get_city(st, rec.city_id) or nil
    if not is_alive_in_city(gen, city) then
      removed[#removed + 1] = gid
    end
  end
  for _, gid in ipairs(removed) do
    store[gid] = nil
  end
end

function M.full_label(task)
  return M.FULL_LABELS[task] or M.LABELS[task] or tostring(task)
end

-- Count valid officers assigned to (city_id, task).
function M.get_task_team(st, city_id, task)
  if not st or not city_id or not task then return {} end
  local city = state.get_city(st, city_id)
  if not city then return {} end
  local store = ensure_store(st)
  local out = {}
  for gid, rec in pairs(store) do
    if rec and rec.city_id == city_id and rec.task == task then
      local gen = state.get_general(st, gid)
      if is_alive_in_city(gen, city) then
        out[#out + 1] = {
          general_id = gid,
          general_name = gen.name,
          general = gen,
          task = rec.task,
          autonomous = rec.autonomous == true or rec.task == "autonomous",
          chosen_task = rec.chosen_task,
          progress = rec.progress or 0,
          last_grade = rec.last_grade,
          last_delta = rec.last_delta or 0,
        }
      end
    end
  end
  table.sort(out, function(a, b) return a.general_id < b.general_id end)
  return out
end

-- Slight personality trait bias per task (read-only traits; modest influence relative to stats).
local function trait_task_bias(gen, task)
  if not gen or type(gen.traits) ~= "table" then return 0 end
  local t = gen.traits
  local norm = function(ax) return ((tonumber(t[ax]) or 50) - 50) / 50 end -- [-1, 1]
  if task == "develop" then
    return norm("principle") * 4 + norm("cold") * 2
  elseif task == "commerce" then
    return norm("cold") * 4 + norm("social") * 2
  elseif task == "agri" then
    return norm("principle") * 3 + norm("social") * 2
  elseif task == "recruit" then
    return norm("social") * 4 + norm("dominance") * 2
  elseif task == "fortify" then
    return norm("daring") * 3 + norm("suspicion") * 3
  elseif task == "order" then
    return norm("principle") * 3 + norm("dominance") * 2
  end
  return 0
end

-- Score how well an officer fits a given work task in a city.
function M.score_officer_task(st, city, gen, task, opts)
  if not gen or not VALID_WORK_TASK[task] then return -999 end
  local skey = TASK_STAT[task] or "pol"
  local stat = (gen.stats and tonumber(gen.stats[skey])) or 50
  -- Ability stat is the dominant driver; trait adds a modest nudge
  local score = stat + trait_task_bias(gen, task)
  if city then
    local val
    if task == "develop" then val = city.dev or 0
    elseif task == "commerce" then val = city.commerce or 0
    elseif task == "agri" then val = city.agri or 0
    elseif task == "fortify" then val = city.defense or 0
    elseif task == "order" then
      local unrest = city.unrest or 0
      score = score + (unrest >= 25 and 10 or (unrest >= 10 and 4 or -6))
      val = 100 - unrest
    elseif task == "recruit" then
      val = (city.troops or 0) < 3000 and 20 or 65
    end
    if val and task ~= "order" then
      score = score + clamp((80 - val) * 0.12, -4, 8)
    end
  end
  if opts and opts.prefer_spread and st and city then
    local team_sz = #M.get_task_team(st, city.id, task)
    if team_sz == 0 then score = score + 14
    elseif team_sz == 1 then score = score + 4
    elseif team_sz == 2 then score = score - 2
    else score = -999 end
  end
  return score
end

-- Pick the best task for an officer (used by autonomous mode & officer-based auto-assign).
function M.choose_best_task(st, city, gen, opts)
  if not gen then return "develop" end
  local best_task, best_score = nil, -9999
  for _, task in ipairs(M.TASKS) do
    local allowed = true
    if opts and opts.respect_cap and st and city then
      if #M.get_task_team(st, city.id, task) >= M.MAX_TEAM_SIZE then
        allowed = false
      end
    end
    if allowed then
      local sc = M.score_officer_task(st, city, gen, task, opts)
      if sc > best_score then
        best_score = sc
        best_task = task
      end
    end
  end
  return best_task or "develop"
end

-- Assign an officer to a task in city_id.
-- Enforces: 1 officer = 1 task, max MAX_TEAM_SIZE (3) officers per (city_id, task).
function M.assign(st, city_id, task, general_id)
  if task == "auto" then task = "autonomous" end
  if not st or not VALID_TASK[task] then
    return false, "알 수 없는 업무입니다: " .. tostring(task)
  end
  local city = state.get_city(st, city_id)
  if not city then
    return false, "존재하지 않는 도시입니다."
  end
  local gen = state.get_general(st, general_id)
  if not is_alive_in_city(gen, city) then
    return false, "해당 도시에 소속된 장수가 아닙니다."
  end

  local store = ensure_store(st)
  local prev = store[general_id]

  -- Check team cap for non-autonomous tasks (skip if officer is already on this same task)
  if task ~= "autonomous" then
    local already_same = prev and prev.city_id == city_id and prev.task == task
    if not already_same then
      local team = M.get_task_team(st, city_id, task)
      if #team >= M.MAX_TEAM_SIZE then
        return false, string.format("%s 업무는 최대 %d명까지 배치할 수 있습니다.",
          M.LABELS[task] or task, M.MAX_TEAM_SIZE)
      end
    end
  end

  local old_city = prev and prev.city_id or nil
  local rec = {
    city_id = city_id,
    task = task,
    autonomous = (task == "autonomous"),
    chosen_task = (task == "autonomous") and M.choose_best_task(st, city, gen) or task,
    progress = (prev and prev.task == task and prev.city_id == city_id) and (prev.progress or 0) or 0,
    last_grade = prev and prev.last_grade or nil,
    last_delta = prev and prev.last_delta or 0,
  }
  store[general_id] = rec

  if old_city and old_city ~= city_id then
    sync_legacy_city_view(st, old_city)
  end
  sync_legacy_city_view(st, city_id)

  return true, {
    task = task,
    label = M.LABELS[task],
    full_label = M.full_label(task),
    autonomous = rec.autonomous,
    chosen_task = rec.chosen_task,
    general_id = gen.id,
    general_name = gen.name,
  }
end

-- Assign multiple officers (up to MAX_TEAM_SIZE) to the same task in one city.
function M.assign_team(st, city_id, task, general_ids)
  if type(general_ids) ~= "table" or #general_ids == 0 then
    return 0, "배치할 장수를 선택하세요."
  end
  local assigned, errs = 0, {}
  for _, gid in ipairs(general_ids) do
    local ok, res = M.assign(st, city_id, task, gid)
    if ok then
      assigned = assigned + 1
    else
      errs[#errs + 1] = tostring(res)
    end
  end
  return assigned, (#errs > 0 and errs[1] or nil)
end

-- Remove a specific officer from their current task (makes them idle).
function M.unassign_officer(st, general_id)
  if not st or not general_id then return false end
  local store = ensure_store(st)
  local prev = store[general_id]
  if not prev then return false end
  local cid = prev.city_id
  store[general_id] = nil
  if cid then sync_legacy_city_view(st, cid) end
  return true
end

-- Backward-compatible unassign(st, city_id, task_or_general_id, opts).
-- If target is a task name, removes the lead officer (or all if opts.all).
-- If target is a general_id, removes that officer.
function M.unassign(st, city_id, target, opts)
  if not st or not city_id or not target then return false end
  local store = ensure_store(st)
  if not VALID_TASK[target] then
    return M.unassign_officer(st, target)
  end
  local team = M.get_task_team(st, city_id, target)
  if #team == 0 then return false end
  if opts and opts.all then
    for _, member in ipairs(team) do
      store[member.general_id] = nil
    end
  else
    store[team[1].general_id] = nil
  end
  sync_legacy_city_view(st, city_id)
  return true
end

-- Get an officer's current task record (or nil if idle).
function M.get_officer_task(st, general_id)
  if not st or not general_id then return nil end
  local store = ensure_store(st)
  local rec = store[general_id]
  if not rec then return nil end
  local gen = state.get_general(st, general_id)
  local city = state.get_city(st, rec.city_id)
  if not is_alive_in_city(gen, city) then
    store[general_id] = nil
    return nil
  end
  return {
    city_id = rec.city_id,
    task = rec.task,
    label = M.LABELS[rec.task] or rec.task,
    full_label = M.full_label(rec.task),
    autonomous = rec.autonomous == true or rec.task == "autonomous",
    chosen_task = rec.chosen_task,
    progress = rec.progress or 0,
    last_grade = rec.last_grade,
    last_delta = rec.last_delta or 0,
  }
end

function M.is_idle(st, general_id)
  return M.get_officer_task(st, general_id) == nil
end

-- Full officer roster for a city with task state, idle flag, team size, and best-fit hint.
function M.get_city_roster(st, city_id)
  if not st or not city_id then return {} end
  local city = state.get_city(st, city_id)
  if not city then return {} end
  local gens = state.city_generals(st, city_id, city.faction_id)
  local counts = {}
  local store = ensure_store(st)
  for _, rec in pairs(store) do
    if rec and rec.city_id == city_id and rec.task then
      counts[rec.task] = (counts[rec.task] or 0) + 1
    end
  end
  local out = {}
  for _, g in ipairs(gens) do
    local rec = store[g.id]
    local best_task = M.choose_best_task(st, city, g)
    local bkey = TASK_STAT[best_task] or "pol"
    local task = rec and rec.task or nil
    out[#out + 1] = {
      general = g,
      general_id = g.id,
      general_name = g.name,
      task = task,
      label = task and (M.LABELS[task] or task) or "유휴",
      full_label = task and M.full_label(task) or "유휴",
      idle = (task == nil),
      autonomous = rec and (rec.autonomous == true or rec.task == "autonomous") or false,
      chosen_task = rec and rec.chosen_task or nil,
      progress = rec and rec.progress or 0,
      last_grade = rec and rec.last_grade or nil,
      last_delta = rec and rec.last_delta or 0,
      team_size = task and (counts[task] or 1) or 0,
      best_task = best_task,
      best_stat_key = bkey,
      best_stat_val = (g.stats and g.stats[bkey]) or 0,
    }
  end
  return out
end

function M.get_city_assignments(st, city_id)
  if not st or not city_id then return {} end
  local city = state.get_city(st, city_id)
  if not city then return {} end
  local store = ensure_store(st)
  local counts = {}
  for _, rec in pairs(store) do
    if rec and rec.city_id == city_id and rec.task then
      counts[rec.task] = (counts[rec.task] or 0) + 1
    end
  end
  local out = {}
  for _, task in ipairs(M.ALL_TASKS) do
    for gid, rec in pairs(store) do
      if rec and rec.city_id == city_id and rec.task == task then
        local g = state.get_general(st, gid)
        if is_alive_in_city(g, city) then
          local skey = TASK_STAT[task] or TASK_STAT[rec.chosen_task or "develop"] or "pol"
          out[#out + 1] = {
            task = task,
            label = M.LABELS[task],
            full_label = M.full_label(task),
            general_id = gid,
            general_name = g.name,
            autonomous = (task == "autonomous"),
            chosen_task = rec.chosen_task,
            team_size = counts[task] or 1,
            stat_key = skey,
            stat_val = (g.stats and g.stats[skey]) or 0,
            progress = rec.progress or 0,
          }
        end
      end
    end
  end
  table.sort(out, function(a, b)
    if a.task ~= b.task then return a.task < b.task end
    return a.general_id < b.general_id
  end)
  return out
end

-- Officer-based auto-assign: assigns EVERY idle alive officer to their best-fit task
-- (respecting MAX_TEAM_SIZE = 3 per task, preferring spread before stacking).
function M.auto_assign_faction(st, faction_id, opts)
  if not st then return 0 end
  prune_invalid(st)
  local target_f = faction_id or st.player_faction
  local cities = {}
  if opts and opts.city_id then
    local c = state.get_city(st, opts.city_id)
    if c and c.faction_id == target_f then cities[1] = c end
  else
    cities = state.faction_cities(st, target_f)
  end

  local assigned_count = 0
  for _, city in ipairs(cities) do
    local gens = state.city_generals(st, city.id, city.faction_id)
    -- Deterministic ordering
    local idle_gens = {}
    for _, g in ipairs(gens) do
      if M.is_idle(st, g.id) then
        idle_gens[#idle_gens + 1] = g
      end
    end
    table.sort(idle_gens, function(a, b) return a.id < b.id end)

    for _, g in ipairs(idle_gens) do
      local best_task = M.choose_best_task(st, city, g, { respect_cap = true, prefer_spread = true })
      if best_task and #M.get_task_team(st, city.id, best_task) < M.MAX_TEAM_SIZE then
        local ok = M.assign(st, city.id, best_task, g.id)
        if ok then
          assigned_count = assigned_count + 1
        end
      else
        local ok = M.assign(st, city.id, "autonomous", g.id)
        if ok then
          assigned_count = assigned_count + 1
        end
      end
    end
    sync_legacy_city_view(st, city.id)
  end
  return assigned_count
end

local function pick_domestic_line(gen, ok_outcome)
  local name = gen and gen.name
  local key = ok_outcome and "success" or "fail"
  if name and lines_data.FAMOUS and lines_data.FAMOUS[name] and lines_data.FAMOUS[name][key] then
    return lines_data.FAMOUS[name][key]
  end
  local axis = pers.dominant(gen)
  local pool = lines_data.BY_AXIS and lines_data.BY_AXIS[axis]
  if pool and pool[key] then
    return pool[key]
  end
  return "맡겨주신 업무를 마쳤습니다."
end

-- Compute one officer's individual contribution to a work task.
-- Driven MOSTLY by the officer's relevant ability stat, and slightly by 6-axis traits.
local function eval_officer(gen, task, rng)
  local skey = TASK_STAT[task] or "pol"
  local stat = (gen.stats and tonumber(gen.stats[skey])) or 50
  local tend = pers.tendencies(gen)
  local trait_bonus = tend.domestic_bonus or 0
  -- Trait shifts roll chance slightly and applies a modest [-12%, +15%] output multiplier
  local roll = rng and rng:float() or 0.5
  local grade, mult
  if roll < 0.20 + trait_bonus * 0.5 then
    grade, mult = "대성공", 1.45
  elseif roll < 0.80 + trait_bonus * 0.5 then
    grade, mult = "성공", 1.0
  elseif roll < 0.94 then
    grade, mult = "보통", 0.65
  else
    grade, mult = "미흡", 0.30
  end
  local stat_power = 1.5 + (stat / 20)
  local trait_mod = clamp(1.0 + trait_bonus * 0.6, 0.88, 1.15)
  local contrib = stat_power * trait_mod * mult
  return {
    gen = gen,
    skey = skey,
    stat = stat,
    grade = grade,
    mult = mult,
    trait_mod = trait_mod,
    contrib = contrib,
    pub_order_bonus = math.max(0, tend.public_order_bonus or 0),
  }
end

-- Resolve all officer tasks for the turn. Deterministic via st.rng.
-- Grouped by (city_id, effective_task) so stacked teams combine with diminishing returns.
function M.resolve_turn(st)
  if not st or not st.cities then return {} end
  prune_invalid(st)
  local store = ensure_store(st)
  local reports = {}
  local rng = st.rng
  local hook_count = 0
  local okdh, dh = pcall(require, "engine.dialogue_hooks")
  local okdom, dom = pcall(require, "engine.domain")

  for _, city in ipairs(st.cities) do
    -- Group officers in this city by their effective task (autonomous officers choose now)
    local groups = {}
    local gids = {}
    for gid, rec in pairs(store) do
      if rec and rec.city_id == city.id then
        gids[#gids + 1] = gid
      end
    end
    table.sort(gids)

    for _, gid in ipairs(gids) do
      local rec = store[gid]
      local gen = state.get_general(st, gid)
      if gen and is_alive_in_city(gen, city) then
        local eff_task = rec.task
        local was_auto = (eff_task == "autonomous" or rec.autonomous == true)
        if was_auto then
          eff_task = M.choose_best_task(st, city, gen)
          rec.chosen_task = eff_task
        end
        if VALID_WORK_TASK[eff_task] then
          groups[eff_task] = groups[eff_task] or {}
          local lst = groups[eff_task]
          lst[#lst + 1] = { gen = gen, rec = rec, autonomous = was_auto }
        end
      end
    end

    for _, task in ipairs(M.TASKS) do
      local members = groups[task]
      if members and #members > 0 then
        local evals = {}
        for _, m in ipairs(members) do
          local ev = eval_officer(m.gen, task, rng)
          ev.rec = m.rec
          ev.autonomous = m.autonomous
          evals[#evals + 1] = ev
        end
        -- Highest contributor takes the 1.0 lead multiplier; teammates get diminishing returns
        table.sort(evals, function(a, b)
          if a.contrib ~= b.contrib then return a.contrib > b.contrib end
          return a.gen.id < b.gen.id
        end)

        local total_contrib = 0
        local names = {}
        local pub_bonus = 0
        for idx, ev in ipairs(evals) do
          local dm = M.TEAM_MULT[idx] or 0.4
          ev.effective_contrib = ev.contrib * dm
          total_contrib = total_contrib + ev.effective_contrib
          names[#names + 1] = ev.gen.name
          if ev.pub_order_bonus > pub_bonus then pub_bonus = ev.pub_order_bonus end
        end

        local lead = evals[1]
        local skey = TASK_STAT[task] or "pol"
        local obonus = 0
        if okdom and dom and type(dom.office_bonus) == "function" and city.faction_id then
          local okob, val = pcall(dom.office_bonus, st, city.faction_id, skey)
          if okob and type(val) == "number" and val == val then obonus = val end
        end
        if obonus > 0 then
          total_contrib = total_contrib * (1 + obonus)
        end
        local delta = math.max(1, math.floor(total_contrib + 0.5))

        if task == "develop" then
          city.dev = clamp((city.dev or 0) + delta, 0, 100)
        elseif task == "commerce" then
          city.commerce = clamp((city.commerce or 0) + delta, 0, 100)
        elseif task == "agri" then
          city.agri = clamp((city.agri or 0) + delta, 0, 100)
        elseif task == "fortify" then
          city.defense = clamp((city.defense or 0) + delta, 0, 100)
        elseif task == "recruit" then
          local add_troops = math.max(50, delta * 120)
          city.troops = math.max(0, (city.troops or 0) + add_troops)
          delta = add_troops
        elseif task == "order" then
          local drop = math.max(1, delta + pub_bonus)
          city.unrest = clamp((city.unrest or 0) - drop, 0, 100)
          delta = drop
        end

        -- Update per-officer progress & last outcome
        for _, ev in ipairs(evals) do
          ev.rec.progress = ((ev.rec.progress or 0) + 1) % 1000
          ev.rec.last_grade = ev.grade
          ev.rec.last_delta = delta
        end

        local line = nil
        if not rng or rng:float() < 0.72 then
          line = pick_domestic_line(lead.gen, lead.grade ~= "미흡")
        end

        local team_tag = (#evals > 1) and string.format("%d명:%s", #evals, table.concat(names, "·")) or lead.gen.name
        local auto_tag = lead.autonomous and "[자율]" or ""
        local msg = string.format("[%s] %s%s(%s) %s +%d",
          city.name, auto_tag, M.full_label(task), team_tag, lead.grade, delta)
        if line then
          msg = msg .. " — \"" .. line .. "\""
        end
        state.log(st, msg)

        if hook_count < 2 and okdh and type(dh) == "table" and type(dh.on_domestic) == "function" then
          pcall(dh.on_domestic, st, lead.gen, nil, lead.grade ~= "미흡")
          hook_count = hook_count + 1
        end

        reports[#reports + 1] = {
          city_id = city.id,
          city_name = city.name,
          task = task,
          label = M.LABELS[task],
          full_label = M.full_label(task),
          general_id = lead.gen.id,
          general_name = lead.gen.name,
          team_size = #evals,
          team_names = names,
          autonomous = lead.autonomous,
          office_bonus = obonus,
          grade = lead.grade,
          delta = delta,
          line = line,
          msg = msg,
        }
      end
    end
  end

  st.last_assign_reports = reports
  return reports
end

return M