-- tests/run_t5_fixes.lua — Regression tests for B2 (rich world_map), B3 (cmd input), B4 (title version)
package.path = "./?.lua;./?/init.lua;" .. package.path

local pass, fail = 0, 0
local function check(cond, name)
  if cond then
    pass = pass + 1
  else
    fail = fail + 1
    io.stderr:write("FAIL: " .. tostring(name) .. "\n")
  end
end

local engine = require("engine")
local input = require("src.input")
local render = require("src.render")

-- B2: world_map.png exists and is richer (> 100KB)
local wf = io.open("assets/tiles/world_map.png", "rb")
check(wf ~= nil, "world_map.png exists")
if wf then
  local data = wf:read("*a")
  wf:close()
  check(#data > 100000, "world_map.png is rich (>100KB), got " .. tostring(#data))
  check(data:sub(1, 8) == "\137PNG\r\n\26\n", "world_map.png has PNG signature")
end

-- Helper mock game surface capturing drawn text
local function make_mock_g()
  local g
  g = {
    texts = {},
    clear = function() end,
    fill = function() end,
    rect = function() end,
    line = function() end,
    circle = function() end,
    fill_circle = function() end,
    clip = function() end,
    blend = function() end,
    alpha = function() end,
    present = function() end,
    sprite = function() end,
    tiles = function() end,
    load_sprite = function() return 1 end,
    load_tileset = function() return 1 end,
    make_tilemap = function() return 1 end,
    key_mode = function() return false end,
    text = function(x, y, s)
      g.texts[#g.texts + 1] = { x = x, y = y, s = tostring(s or "") }
    end,
  }
  return g
end

-- B4: Version appears on start screen, NOT on map HUD
local g = make_mock_g()
local r = render.new({ game = g, engine = engine, asset_root = "." })
check(type(r.version) == "string" and #r.version > 0, "renderer reads version from pyro-plugin.moon")
local expected_v = "v" .. tostring(r.version)

local ctx_start = input.new_ctx({ engine = engine })
r:render(ctx_start)
local found_on_start = false
for _, t in ipairs(g.texts) do
  if t.s == expected_v then found_on_start = true break end
end
check(found_on_start, "version shown on start/entry screen (" .. expected_v .. ")")

-- Map mode must NOT show version on HUD
g.texts = {}
local ctx_map = input.new_ctx({ engine = engine, skip_start = true })
r:render(ctx_map)
local found_on_map = false
for _, t in ipairs(g.texts) do
  if t.s == expected_v then found_on_map = true break end
end
check(not found_on_map, "version NOT shown on map HUD")

-- B3: Multi-key text command input (no freeze, accepts letters/digits/backspace/enter/escape)
check(ctx_map.mode == "map", "initial map mode")
input.on_key(ctx_map, "/", {}, true)
check(ctx_map.mode == "cmd" and ctx_map.cmd_buf == "", "'/' enters cmd mode with empty buffer")

-- Type "dev1" then backspace -> "dev"
for _, ch in ipairs({ "d", "e", "v", "1" }) do
  input.on_key(ctx_map, ch, {}, true)
end
check(ctx_map.cmd_buf == "dev1", "cmd mode accepts letters and digits")
input.on_key(ctx_map, "Backspace", {}, true)
check(ctx_map.cmd_buf == "dev", "Backspace deletes last char")

-- Render cmd mode displays "> dev_"
g.texts = {}
r:render(ctx_map)
local found_prompt = false
for _, t in ipairs(g.texts) do
  if t.s == "> dev_" then found_prompt = true break end
end
check(found_prompt, "cmd mode renders '> dev_' prompt")

-- Enter executes command and returns cleanly to map mode
input.on_key(ctx_map, "Enter", {}, true)
check(ctx_map.mode == "map", "Enter exits cmd mode back to map")
check(ctx_map.cmd_buf == "", "cmd_buf cleared after Enter")

-- Unknown command does not freeze or throw
input.on_key(ctx_map, ":", {}, true)
check(ctx_map.mode == "cmd", "':' enters cmd mode")
for _, ch in ipairs({ "x", "y", "z" }) do
  input.on_key(ctx_map, ch, {}, true)
end
input.on_key(ctx_map, "Enter", {}, true)
check(ctx_map.mode == "map", "unknown command returns to map")
check(tostring(ctx_map.msg):find("알 수 없는 명령", 1, true) ~= nil, "unknown command reports error msg")

-- Escape cancels cmd mode cleanly
input.on_key(ctx_map, "/", {}, true)
input.on_key(ctx_map, "a", {}, true)
input.on_key(ctx_map, "Escape", {}, true)
check(ctx_map.mode == "map" and ctx_map.cmd_buf == "", "Escape cancels cmd mode and clears buffer")

print(string.format("ROTTK-1 T5 fixes regression tests: %d passed, %d failed", pass, fail))
if fail > 0 then os.exit(1) end
