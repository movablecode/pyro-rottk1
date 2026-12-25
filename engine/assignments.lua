-- engine/assignments.lua — Romance III style multi-task per-city officer assignments (P4, v0.122.3)

local state = require("engine.state")
local pers = require("engine.personality")
local lines_data = require("data.domestic_lines")

local M = {}

M.TASKS = { "develop", "commerce", "agri", "recruit", "fortify", "order" }
M.LABELS = {
  develop  = "개발",
  commerce = "상업",
  agri     = "농업",
  recruit  = "징병",
  fortify  = "축성",
  order    = "치안",
}

local TASK_STAT = {
  develop  = "pol",
  commerce = "int",
  agri     = "pol",
  recruit  = "cha",
  fortify  = "ldr",
  order    = "cha",
}

local VALID_TASK = {}
for _, t in ipairs(M.TASKS) do VALID_TASK[t] = true end

local function clamp(v, lo, hi)
  v = tonumber(v) or lo
  if v ~= v then return lo end
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

-- Assign a city officer to a task. Enforces 1 officer = 1 task (auto-clears previous task).
function M.assign(st, city_id, task, general_id)
  if not st or not VALID_TASK[task] then
    return false, "알 수 없는 업무입니다: " .. tostring(task)
  end
  local city = state.get_city(st, city_id)
  if not city then
    return false, "존재하지 않는 도시입니다."
  end
  local gen = state.get_general(st, general_id)
  if not gen or gen.alive == false or gen.city_id ~= city_id or gen.faction_id ~= city.faction_id then
    return false, "해당 도시에 소속된 장수가 아닙니다."
  end

  city.assignments = city.assignments or {}
  -- Remove officer from any previous task in this city
  for t, gid in pairs(city.assignments) do
    if gid == general_id then
      city.assignments[t] = nil
    end
  end
  city.assignments[task] = general_id
  return true, { task = task, label = M.LABELS[task], general_id = gen.id, general_name = gen.name }
end

function M.unassign(st, city_id, task)
  if not st or not city_id or not task then return false end
  local city = state.get_city(st, city_id)
  if not city or not city.assignments then return false end
  if city.assignments[task] == nil then return false end
  city.assignments[task] = nil
  return true
end

function M.get_city_assignments(st, city_id)
  if not st or not city_id then return {} end
  local city = state.get_city(st, city_id)
  if not city or not city.assignments then return {} end
  local out = {}
  for _, task in ipairs(M.TASKS) do
    local gid = city.assignments[task]
    if gid then
      local g = state.get_general(st, gid)
      if g and g.alive ~= false and g.city_id == city_id and g.faction_id == city.faction_id then
        out[#out + 1] = {
          task = task,
          label = M.LABELS[task],
          general_id = gid,
          general_name = g.name,
        }
      end
    end
  end
  return out
end

-- Auto-assign idle officers in faction_id (or a single city if opts.city_id given) by best stat.
function M.auto_assign_faction(st, faction_id, opts)
  if not st then return 0 end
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
    city.assignments = city.assignments or {}
    local used = {}
    for _, gid in pairs(city.assignments) do used[gid] = true end
    local gens = state.city_generals(st, city.id, city.faction_id)
    for _, task in ipairs(M.TASKS) do
      if not city.assignments[task] then
        local skey = TASK_STAT[task] or "pol"
        local best_g, best_v = nil, -1
        for _, g in ipairs(gens) do
          if not used[g.id] then
            local v = (g.stats and g.stats[skey]) or 0
            if v > best_v or (v == best_v and (best_g == nil or g.id < best_g.id)) then
              best_g = g
              best_v = v
            end
          end
        end
        if best_g then
          city.assignments[task] = best_g.id
          used[best_g.id] = true
          assigned_count = assigned_count + 1
        end
      end
    end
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

-- Resolve all assigned city tasks for the turn. Deterministic via st.rng.
function M.resolve_turn(st)
  if not st or not st.cities then return {} end
  local reports = {}
  local rng = st.rng
  local hook_count = 0
  local okdh, dh = pcall(require, "engine.dialogue_hooks")

  for _, city in ipairs(st.cities) do
    if city.assignments then
      local list = M.get_city_assignments(st, city.id)
      for _, entry in ipairs(list) do
        local task = entry.task
        local gen = state.get_general(st, entry.general_id)
        if gen then
          local skey = TASK_STAT[task] or "pol"
          local stat = (gen.stats and gen.stats[skey]) or 50
          local tend = pers.tendencies(gen)
          local bonus = tend.domestic_bonus or 0
          local roll = rng and rng:float() or 0.5
          local grade, mult
          if roll < 0.22 + bonus then
            grade, mult = "대성공", 1.5
          elseif roll < 0.80 + bonus then
            grade, mult = "성공", 1.0
          elseif roll < 0.94 then
            grade, mult = "보통", 0.6
          else
            grade, mult = "미흡", 0.25
          end

          local base = 2 + math.floor(stat / 28)
          local delta = math.max(1, math.floor(base * mult + 0.5))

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
            local drop = math.max(1, delta + math.max(0, tend.public_order_bonus or 0))
            city.unrest = clamp((city.unrest or 0) - drop, 0, 100)
            delta = drop
          end

          local line = nil
          if not rng or rng:float() < 0.72 then
            line = pick_domestic_line(gen, grade ~= "미흡")
          end

          local msg = string.format("[%s] %s %s(%s) +%d",
            city.name, gen.name, M.LABELS[task] or task, grade, delta)
          if line then
            msg = msg .. " — \"" .. line .. "\""
          end
          state.log(st, msg)

          -- P13: Fire domestic reaction hook (capped at 2 per turn to avoid log spam)
          if hook_count < 2 and okdh and type(dh) == "table" and type(dh.on_domestic) == "function" then
            pcall(dh.on_domestic, st, gen, nil, grade ~= "미흡")
            hook_count = hook_count + 1
          end

          reports[#reports + 1] = {
            city_id = city.id,
            city_name = city.name,
            task = task,
            label = M.LABELS[task],
            general_id = gen.id,
            general_name = gen.name,
            grade = grade,
            delta = delta,
            line = line,
            msg = msg,
          }
        end
      end
    end
  end

  st.last_assign_reports = reports
  return reports
end

return M
