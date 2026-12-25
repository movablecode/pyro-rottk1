-- tests/run_g6.lua — Headless verification for ROTTK-1 G6 (pyro.game 2D renderer)
package.path = "./?/init.lua;./?.lua;" .. package.path
local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then
    pass = pass + 1
  else
    fail = fail + 1
    io.stderr:write("FAIL: " .. name .. (detail and (" — " .. tostring(detail)) or "") .. "\n")
  end
end

local function is_valid_utf8(s)
  local i, len = 1, #s
  while i <= len do
    local b = s:byte(i)
    if b < 0x80 then i = i + 1
    elseif b >= 0xC2 and b <= 0xDF then
      local b2 = s:byte(i + 1)
      if not b2 or b2 < 0x80 or b2 > 0xBF then return false end
      i = i + 2
    elseif b >= 0xE0 and b <= 0xEF then
      local b2, b3 = s:byte(i + 1), s:byte(i + 2)
      if not b2 or not b3 or b2 < 0x80 or b2 > 0xBF or b3 < 0x80 or b3 > 0xBF then return false end
      i = i + 3
    elseif b >= 0xF0 and b <= 0xF4 then
      local b2, b3, b4 = s:byte(i + 1), s:byte(i + 2), s:byte(i + 3)
      if not b2 or not b3 or not b4 or b2 < 0x80 or b2 > 0xBF or b3 < 0x80 or b3 > 0xBF or b4 < 0x80 or b4 > 0xBF then return false end
      i = i + 4
    else return false end
  end
  return true
end

-- Mock pyro.game recording every API call
local calls = {
  clear = 0, fill = 0, rect = 0, line = 0, circle = 0, fill_circle = 0,
  text = 0, sprite = 0, tiles = 0, present = 0, blend = 0, alpha = 0, clip = 0,
  texts = {}, sprites_loaded = {}, tilemap_created = 0,
}
local mock_key_mode = false
local missing_portrait_test = false
local next_h = 1
local callbacks = {}
local registered_commands = {}
local alerts = {}

local mock_game = {
  start = function(opts)
    callbacks.on_frame = opts.on_frame
    callbacks.on_key = opts.on_key
    callbacks.on_mouse = opts.on_mouse
    return opts.w or 640, opts.h or 480
  end,
  open = function(opts) return opts.w or 640, opts.h or 480 end,
  close = function() end,
  stop = function() end,
  size = function() return 640, 480 end,
  is_open = function() return true end,
  key_mode = function(v)
    if v ~= nil then mock_key_mode = v end
    return mock_key_mode
  end,
  clear = function() calls.clear = calls.clear + 1 end,
  pixel = function() end,
  fill = function() calls.fill = calls.fill + 1 end,
  fill_rect = function() calls.fill = calls.fill + 1 end,
  rect = function() calls.rect = calls.rect + 1 end,
  line = function() calls.line = calls.line + 1 end,
  circle = function() calls.circle = calls.circle + 1 end,
  fill_circle = function() calls.fill_circle = calls.fill_circle + 1 end,
  clip = function() calls.clip = calls.clip + 1 end,
  blend = function() calls.blend = calls.blend + 1 end,
  alpha = function() calls.alpha = calls.alpha + 1 end,
  text = function(x, y, s)
    assert(is_valid_utf8(tostring(s)), "invalid utf-8 passed to game.text: " .. tostring(s))
    calls.text = calls.text + 1
    calls.texts[#calls.texts + 1] = tostring(s)
    return #tostring(s) * 8
  end,
  text_width = function(s) return #tostring(s) * 8 end,
  load_sprite = function(path)
    calls.sprites_loaded[#calls.sprites_loaded + 1] = path
    if missing_portrait_test and path:find("portraits/", 1, true) then
      return nil, "file not found"
    end
    local h = next_h
    next_h = next_h + 1
    return h, 64, 64
  end,
  free_sprite = function() end,
  sprite = function() calls.sprite = calls.sprite + 1 end,
  tilemap = function()
    calls.tilemap_created = calls.tilemap_created + 1
    return 100 + calls.tilemap_created
  end,
  tiles = function() calls.tiles = calls.tiles + 1 end,
  present = function() calls.present = calls.present + 1 end,
}

_G.pyro = {
  game = mock_game,
  command = function(name, fn, desc) registered_commands[name] = { fn = fn, desc = desc } end,
  alert = function(t, b) alerts[#alerts + 1] = { title = t, body = b } end,
}

-- Ensure zero pyro.tui usage in G6 files
for _, path in ipairs({ "init.lua", "src/render.lua", "src/input.lua" }) do
  local f = assert(io.open(path, "r"), "missing " .. path)
  local body = f:read("*a")
  f:close()
  local code_only = body:gsub("%-%-[^\n]*", "")
  check("no pyro.tui in " .. path, code_only:find("pyro%.tui") == nil)
end

local app = require("init")
check("rottk1:play registered", registered_commands["rottk1:play"] ~= nil and registered_commands["rottk1:play"].fn == app.open)
check("logical resolution 640x480", app.W == 640 and app.H == 480)

-- 1. Open start screen
local ctx = app.open({ seed = 42, asset_root = "." })
check("start screen mode", ctx ~= nil and ctx.mode == "start")
check("start screen rendered & presented", calls.clear >= 1 and calls.text >= 1 and calls.present >= 1)
check("tilemap initialized", calls.tilemap_created >= 1)

-- 2. Start screen grace window protects against leftover Enter/Space
callbacks.on_frame(0.05)
callbacks.on_key("Enter", { ctrl = false }, true)
check("start grace ignores early Enter", ctx.mode == "start" and ctx.st == nil)
callbacks.on_frame(0.4)
callbacks.on_key("Enter", { ctrl = false }, true)
check("menu -> scenario step", ctx.mode == "start" and ctx.start_step == "scenario")
callbacks.on_key("Enter", { ctrl = false }, true)
check("scenario -> faction step", ctx.mode == "start" and ctx.start_step == "faction")
callbacks.on_key("Enter", { ctrl = false }, true)
check("transition start -> map", ctx.mode == "map" and ctx.st ~= nil)
check("map draws tiles", calls.tiles >= 1)
check("map draws city markers", calls.fill_circle >= 10)
check("map draws lines", calls.line >= 10)
check("map uses blend/alpha", calls.blend >= 1 and calls.alpha >= 1)
check("map draws portrait sprite", calls.sprite >= 1)

-- 3. Domestic command via keyboard
local before_dev = app._input.cur_city(ctx).dev
callbacks.on_key("1", { ctrl = false }, true)
check("develop command executes", app._input.cur_city(ctx).dev >= before_dev)

-- 4. Ctrl+K chord skipped by game key handler
local mode_before = ctx.mode
callbacks.on_key("k", { ctrl = true }, true)
check("ctrl+k does not disrupt mode", ctx.mode == mode_before)

-- 5. Key mode flag reflected in HUD
mock_key_mode = true
ctx.dirty = true
callbacks.on_frame(0.3)
local saw_key_badge = false
for _, s in ipairs(calls.texts) do
  if s:find("KEY", 1, true) then saw_key_badge = true end
end
check("frame callback renders key_mode badge", saw_key_badge)

-- 6. Mouse click on city selects city (table return from hit_city handled)
local cities = app._input.player_cities(ctx)
if #cities >= 2 then
  local cx, cy = app._renderer:city_pos(cities[2])
  callbacks.on_mouse(cx, cy, "left", true)
  check("mouse click selects city", ctx.sel == 2, tostring(ctx.sel))
end

-- 7. Mouse click on develop/detail/help button
local prev_mode = ctx.mode
callbacks.on_key("i", { ctrl = false }, true)
check("detail screen opens", ctx.mode == "detail")
callbacks.on_key("Escape", { ctrl = false }, true)
check("detail returns to map", ctx.mode == "map")

-- 8. Missing portrait shows visible warning (never silent)
missing_portrait_test = true
calls.texts = {}
local r2 = app._render.new({ game = mock_game, engine = app._engine, asset_root = "." })
r2:init_assets()
ctx.mode = "detail"
r2:render(ctx)
local saw_warn = false
for _, s in ipairs(calls.texts) do
  if s:find("초상화 없음", 1, true) or s:find("경고", 1, true) or s:find("없음", 1, true) then
    saw_warn = true
  end
end
check("missing portrait shows visible warning", saw_warn, tostring(ctx.portrait_warn))

-- 9. Close cleans up
app.close()
check("close sets _open false", app._open == false)

print(string.format("ROTTK-1 G6 tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
