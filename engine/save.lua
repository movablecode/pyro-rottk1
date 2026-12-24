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
  for _, c in ipairs(st.cities or {}) do maps[c.id] = c end
  st._city_map = maps
  local gmaps = {}
  for _, g in ipairs(st.generals or {}) do gmaps[g.id] = g end
  st._general_map = gmaps
  local fmaps = {}
  for _, f in ipairs(st.factions or {}) do fmaps[f.id] = f end
  st._faction_map = fmaps
  return st
end

return M
