-- engine/save.lua — M10: save/load the game state as a Lua literal.
--
-- The state holds only plain tables/strings/numbers, so it can be serialized
-- to a Lua table constructor and loaded back with loadstring. The RNG is
-- saved as its numeric seed/state so a reloaded game continues identically.

local M = {}

local function esc(s)
  return (s:gsub("\\", "\\\\"):gsub('"', '\\"'):gsub("\n", "\\n"))
end

local function ser(v, indent, seen)
  local t = type(v)
  if t == "string" then return '"' .. esc(v) .. '"' end
  if t == "number" then
    if v ~= v then return "0" end
    if v == math.huge then return "1e308" end
    if v == -math.huge then return "-1e308" end
    return tostring(v)
  end
  if t == "boolean" then return tostring(v) end
  if t ~= "table" then return "nil" end
  seen = seen or {}
  if seen[v] then return "nil" end
  seen[v] = true
  local pad = string.rep("  ", indent)
  local parts = {}
  local n = 0
  for i = 1, #v do
    n = i
    parts[#parts + 1] = pad .. "  " .. ser(v[i], indent + 1, seen)
  end
  for k, val in pairs(v) do
    if not (type(k) == "number" and k >= 1 and k <= n and math.floor(k) == k) then
      local key
      if type(k) == "string" and k:match("^[%a_][%w_]*$") then
        key = k
      elseif type(k) == "number" then
        key = "[" .. tostring(k) .. "]"
      else
        key = "[" .. ser(k, 0, seen) .. "]"
      end
      parts[#parts + 1] = pad .. "  " .. key .. " = " .. ser(val, indent + 1, seen)
    end
  end
  seen[v] = nil
  if #parts == 0 then return "{}" end
  return "{\n" .. table.concat(parts, ",\n") .. "\n" .. pad .. "}"
end

M.ser = ser

-- Serialize the state (skips derived maps; they are rebuilt on load).
function M.dumps(st)
  if type(st) ~= "table" then return nil, "저장할 상태가 없습니다." end
  local out = {}
  for k, v in pairs(st) do
    if k ~= "_faction_map" and k ~= "_city_map" and k ~= "_general_map" and k ~= "rng" then
      out[k] = v
    end
  end
  out._rng_state = st.rng and st.rng.state or st.seed
  return "return " .. ser(out, 0) .. "\n"
end

-- Load a state from a serialized string. Rebuilds derived maps and the RNG.
function M.loads(text)
  if type(text) ~= "string" or #text == 0 then
    return nil, "저장 파일을 읽을 수 없습니다."
  end
  local chunk = loadstring(text)
  if not chunk then return nil, "저장 파일을 읽을 수 없습니다." end
  local ok, st = pcall(chunk)
  if not ok or type(st) ~= "table" then return nil, "저장 파일이 손상되었습니다." end
  local state = require("engine.state")
  local rng_mod = require("engine.rng")
  st.rng = rng_mod.new(st._rng_state or st.seed or 1)
  st._faction_map = state.index_by_id and state.index_by_id(st.factions) or nil
  -- rebuild maps via state helpers if the module exposes them
  local maps = {}
  for _, c in ipairs(st.cities or {}) do if type(c) == "table" and c.id ~= nil then maps[c.id] = c end end
  st._city_map = maps
  local gmaps = {}
  for _, g in ipairs(st.generals or {}) do if type(g) == "table" and g.id ~= nil then gmaps[g.id] = g end end
  st._general_map = gmaps
  local fmaps = {}
  for _, f in ipairs(st.factions or {}) do if type(f) == "table" and f.id ~= nil then fmaps[f.id] = f end end
  st._faction_map = fmaps

  -- P17: Backward-compatible defaults for older saves missing newer P1-P16 fields
  if type(st.event_queue) ~= "table" then st.event_queue = {} end
  if type(st.event_queue_turn_count) ~= "number" or st.event_queue_turn_count ~= st.event_queue_turn_count then
    st.event_queue_turn_count = 0
  end
  if type(st.encounter_log) ~= "table" then st.encounter_log = {} end
  if type(st.emergent_log) ~= "table" then st.emergent_log = {} end
  if type(st.seen_dialogues) ~= "table" then st.seen_dialogues = {} end
  if type(st.seen_novel_events) ~= "table" then st.seen_novel_events = {} end
  -- S7/S19: Backward-compatible default & migration guard for unlocked scene art illustrations
  if type(st.seen_scenes) ~= "table" then
    st.seen_scenes = {}
  else
    local norm = {}
    for k, v in pairs(st.seen_scenes) do
      if type(k) == "string" and k ~= "" and v then
        norm[k] = true
      elseif type(k) == "number" and type(v) == "string" and v ~= "" then
        norm[v] = true
      end
    end
    st.seen_scenes = norm
  end
  -- S29: Backward-compatible default & guard for announced scene unlock milestones (25/50/75/100)
  if type(st.scene_milestones) ~= "table" then
    st.scene_milestones = {}
  end
  -- S52: Backward-compatible persisted settings table (default: scene_art = true)
  if type(st.settings) ~= "table" then
    st.settings = {}
  end
  if type(st.settings.scene_art) ~= "boolean" then
    st.settings.scene_art = true
  end
  if type(st.officer_relations) ~= "table" then st.officer_relations = {} end
  if type(st.active_plots) ~= "table" then st.active_plots = {} end
  if type(st.logs) ~= "table" then st.logs = {} end
  if type(st.battle_history) ~= "table" then st.battle_history = {} end
  while #st.battle_history > 40 do table.remove(st.battle_history, 1) end
  for _, rec in ipairs(st.battle_history) do
    if type(rec) == "table" then
      if type(rec.attacker_generals) ~= "table" then
        rec.attacker_generals = (rec.attacker_general_id or rec.attacker_general)
          and { { id = rec.attacker_general_id, name = rec.attacker_general } } or {}
      end
      if type(rec.defender_generals) ~= "table" then
        rec.defender_generals = (rec.defender_general_id or rec.defender_general)
          and { { id = rec.defender_general_id, name = rec.defender_general } } or {}
      end
    end
  end
  -- A1: Backward-compatible default & migration for officer-centric task assignments
  if type(st.officer_tasks) ~= "table" then st.officer_tasks = {} end
  if type(st.cities) == "table" then
    for _, c in ipairs(st.cities) do
      if type(c) == "table" and type(c.assignments) == "table" then
        for task, gid in pairs(c.assignments) do
          if type(task) == "string" and gid and st.officer_tasks[gid] == nil then
            st.officer_tasks[gid] = {
              city_id = c.id,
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
  -- P33: Backward-compatible defaults for st.stats (captures & player_captures)
  if type(st.stats) ~= "table" then st.stats = {} end
  if type(st.stats.battles) ~= "number" or st.stats.battles ~= st.stats.battles then st.stats.battles = 0 end
  if type(st.stats.captures) ~= "number" or st.stats.captures ~= st.stats.captures then st.stats.captures = 0 end
  if type(st.stats.player_captures) ~= "number" or st.stats.player_captures ~= st.stats.player_captures then
    st.stats.player_captures = 0
  end
  if type(st.stats.losses) ~= "number" or st.stats.losses ~= st.stats.losses then st.stats.losses = 0 end

  -- Re-init optional subsystems safely (preserves all existing values; traits remain read-only)
  local okp, pers = pcall(require, "engine.personality")
  if okp and type(pers.init_traits) == "function" then pcall(pers.init_traits, st) end
  local oklc, lc = pcall(require, "engine.lifecycle")
  if oklc and type(lc.init) == "function" then pcall(lc.init, st) end
  local okpol, pol = pcall(require, "engine.policies")
  if okpol and type(pol.init) == "function" then pcall(pol.init, st) end
  local okpol2, pol2 = pcall(require, "engine.policy")
  if okpol2 and type(pol2.init) == "function" then pcall(pol2.init, st) end
  local okeco, eco = pcall(require, "engine.economy")
  if okeco and type(eco.init) == "function" then pcall(eco.init, st) end
  local okimp, imp = pcall(require, "engine.imperial")
  if okimp and type(imp.init) == "function" then pcall(imp.init, st) end
  local okid, ideas = pcall(require, "engine.ideas")
  if okid and type(ideas.init) == "function" then pcall(ideas.init, st) end

  return st
end

return M
