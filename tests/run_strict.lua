-- tests/run_strict.lua — Strict mock mirroring pyro 0.8.4 (src/lua_vm.rs + src/game/mod.rs)
-- Reproduces ROTTK-1 v0.121.0 real-play bugs without modifying pyro/.

package.path = "./?.lua;./?/init.lua;" .. package.path

local function check_utf8(s, label)
  if type(s) ~= "string" then
    error(label .. ": expected string, got " .. type(s), 2)
  end
  local i, len = 1, #s
  while i <= len do
    local b1 = s:byte(i)
    if b1 < 0x80 then
      i = i + 1
    elseif b1 >= 0xC2 and b1 <= 0xDF then
      local b2 = s:byte(i + 1)
      if not b2 or b2 < 0x80 or b2 > 0xBF then
        error(label .. ": invalid 2-byte UTF-8 at byte " .. i, 2)
      end
      i = i + 2
    elseif b1 >= 0xE0 and b1 <= 0xEF then
      local b2, b3 = s:byte(i + 1), s:byte(i + 2)
      if not b2 or not b3 or b2 < 0x80 or b2 > 0xBF or b3 < 0x80 or b3 > 0xBF then
        error(label .. ": invalid 3-byte UTF-8 at byte " .. i, 2)
      end
      i = i + 3
    elseif b1 >= 0xF0 and b1 <= 0xF4 then
      local b2, b3, b4 = s:byte(i + 1), s:byte(i + 2), s:byte(i + 3)
      if not b2 or not b3 or not b4 or b2 < 0x80 or b2 > 0xBF or b3 < 0x80 or b3 > 0xBF or b4 < 0x80 or b4 > 0xBF then
        error(label .. ": invalid 4-byte UTF-8 at byte " .. i, 2)
      end
      i = i + 4
    else
      error(label .. ": invalid UTF-8 lead byte " .. b1 .. " at byte " .. i, 2)
    end
  end
end

local function check_i32(v, label)
  if type(v) ~= "number" or v ~= v or v == math.huge or v == -math.huge then
    error(label .. ": expected number(i32), got " .. tostring(v) .. " (" .. type(v) .. ")", 2)
  end
  if v < -2147483648 or v > 2147483647 then
    error(label .. ": i32 out of range: " .. tostring(v), 2)
  end
end

local function check_u32(v, label)
  if type(v) ~= "number" or v ~= v or v < 0 or v > 4294967295 then
    error(label .. ": expected number(u32), got " .. tostring(v) .. " (" .. type(v) .. ")", 2)
  end
end

local function check_color(v, label)
  local t = type(v)
  if t == "number" then
    local i = math.floor(v)
    if i < 0 or i > 15 then
      error(label .. ": game palette index must be 0..=15 (got " .. tostring(v) .. ")", 2)
    end
    return
  elseif t == "string" then
    local trimmed = v:match("^%s*(.-)%s*$")
    if trimmed:sub(1, 1) ~= "#" then
      error(label .. ": game color hex must start with '#' (got " .. string.format("%q", v) .. ")", 2)
    end
    local digits = trimmed:sub(2)
    if (#digits ~= 6 and #digits ~= 8) or not digits:match("^[0-9a-fA-F]+$") then
      error(label .. ": game color hex must be '#rrggbb' or '#rrggbbaa' (got " .. string.format("%q", v) .. ")", 2)
    end
    return
  end
  error(label .. ": game color must be palette 0-15, '#rrggbb', or '#rrggbbaa' (got " .. t .. ")", 2)
end

local function file_exists(path)
  local f = io.open(path, "rb")
  if f then f:close(); return true end
  return false
end

local function make_strict_game()
  local is_open = false
  local key_mode_flag = false
  local next_sprite = 1
  local next_tilemap = 1
  local sprites = {}
  local tilemaps = {}
  local on_frame_cb, on_key_cb, on_mouse_cb
  local stats = {
    presents = 0,
    texts = 0,
    sprites = 0,
    tiles = 0,
    blends = {},
    alphas = {},
    errors = {},
    alerts = {},
    commands = {},
    last_mode = nil,
  }

  local function require_open(fn_name)
    if not is_open then
      error("pyro.game is not open — call pyro.game.open() first (in " .. fn_name .. ")", 3)
    end
  end

  local g = {}

  function g.open(opts)
    if opts ~= nil and type(opts) ~= "table" then
      error("game.open: opts must be table or nil, got " .. type(opts), 2)
    end
    is_open = true
    return (opts and opts.w) or 640, (opts and opts.h) or 480
  end

  function g.start(opts)
    if opts ~= nil and type(opts) ~= "table" then
      error("game.start: opts must be table or nil, got " .. type(opts), 2)
    end
    if type(opts) == "table" then
      if opts.on_frame ~= nil then on_frame_cb = opts.on_frame end
      if opts.on_key ~= nil then on_key_cb = opts.on_key end
      if opts.on_mouse ~= nil then on_mouse_cb = opts.on_mouse end
    end
    is_open = true
    return (opts and opts.w) or 640, (opts and opts.h) or 480
  end

  g.run = g.start

  function g.stop() end

  function g.close()
    is_open = false
  end

  function g.is_open()
    return is_open
  end

  function g.size()
    if not is_open then return nil, nil end
    return 640, 480
  end

  function g.key_mode(v)
    if not is_open then return false end
    if type(v) == "boolean" then key_mode_flag = v end
    return key_mode_flag
  end

  function g.clear(c)
    check_color(c, "game.clear")
    require_open("clear")
  end

  function g.pixel(x, y, c)
    check_i32(x, "game.pixel.x")
    check_i32(y, "game.pixel.y")
    check_color(c, "game.pixel.c")
    require_open("pixel")
  end

  function g.fill(x, y, w, h, c)
    check_i32(x, "game.fill.x")
    check_i32(y, "game.fill.y")
    check_i32(w, "game.fill.w")
    check_i32(h, "game.fill.h")
    check_color(c, "game.fill.c")
    require_open("fill")
  end
  g.fill_rect = g.fill

  function g.rect(x, y, w, h, c)
    check_i32(x, "game.rect.x")
    check_i32(y, "game.rect.y")
    check_i32(w, "game.rect.w")
    check_i32(h, "game.rect.h")
    check_color(c, "game.rect.c")
    require_open("rect")
  end

  function g.line(x1, y1, x2, y2, c)
    check_i32(x1, "game.line.x1")
    check_i32(y1, "game.line.y1")
    check_i32(x2, "game.line.x2")
    check_i32(y2, "game.line.y2")
    check_color(c, "game.line.c")
    require_open("line")
  end

  function g.circle(cx, cy, r, c)
    check_i32(cx, "game.circle.cx")
    check_i32(cy, "game.circle.cy")
    check_i32(r, "game.circle.r")
    check_color(c, "game.circle.c")
    require_open("circle")
  end

  function g.fill_circle(cx, cy, r, c)
    check_i32(cx, "game.fill_circle.cx")
    check_i32(cy, "game.fill_circle.cy")
    check_i32(r, "game.fill_circle.r")
    check_color(c, "game.fill_circle.c")
    require_open("fill_circle")
  end

  function g.clip(x, y, w, h)
    require_open("clip")
    if x ~= nil then check_i32(x, "game.clip.x") end
    if y ~= nil then check_i32(y, "game.clip.y") end
    if w ~= nil then check_i32(w, "game.clip.w") end
    if h ~= nil then check_i32(h, "game.clip.h") end
  end

  function g.blend(mode)
    require_open("blend")
    if type(mode) ~= "string" then
      error("game.blend: expected string, got " .. type(mode), 2)
    end
    local lm = mode:lower()
    if lm ~= "alpha" and lm ~= "add" and lm ~= "mul" and lm ~= "none" then
      error("invalid blend mode " .. string.format("%q", mode), 2)
    end
    stats.blends[#stats.blends + 1] = lm
  end

  function g.alpha(a)
    require_open("alpha")
    if type(a) ~= "number" then
      error("game.alpha: expected number, got " .. type(a), 2)
    end
    stats.alphas[#stats.alphas + 1] = a
  end

  function g.load_sprite(path)
    if type(path) ~= "string" then
      error("game.load_sprite: expected string, got " .. type(path), 2)
    end
    if not file_exists(path) then
      return nil, "file not found: " .. path, nil
    end
    local h = next_sprite
    next_sprite = next_sprite + 1
    sprites[h] = { path = path, w = 64, h = 64 }
    return h, 64, 64
  end

  function g.free_sprite(h)
    check_u32(h, "game.free_sprite.h")
    sprites[h] = nil
  end

  function g.sprite(h, x, y, opts)
    require_open("sprite")
    check_u32(h, "game.sprite.h")
    check_i32(x, "game.sprite.x")
    check_i32(y, "game.sprite.y")
    if not sprites[h] then
      error("unknown sprite handle " .. tostring(h), 2)
    end
    if opts ~= nil and type(opts) ~= "table" then
      error("game.sprite.opts: expected table or nil", 2)
    end
    stats.sprites = stats.sprites + 1
  end

  function g.tilemap(opts)
    if type(opts) ~= "table" then
      error("game.tilemap: expected table", 2)
    end
    check_u32(opts.tileset, "game.tilemap.tileset")
    if not sprites[opts.tileset] then
      error("unknown tileset sprite handle " .. tostring(opts.tileset), 2)
    end
    check_u32(opts.cols, "game.tilemap.cols")
    check_u32(opts.rows, "game.tilemap.rows")
    if opts.cols == 0 or opts.rows == 0 then
      error("tilemap cols and rows must be > 0", 2)
    end
    local h = next_tilemap
    next_tilemap = next_tilemap + 1
    tilemaps[h] = { tileset = opts.tileset, cols = opts.cols, rows = opts.rows }
    return h
  end

  function g.tiles(h, map_tbl, cam_x, cam_y)
    require_open("tiles")
    check_u32(h, "game.tiles.h")
    if not tilemaps[h] then
      error("unknown tilemap handle " .. tostring(h), 2)
    end
    if type(map_tbl) ~= "table" then
      error("game.tiles.map: expected table", 2)
    end
    if cam_x ~= nil then check_i32(cam_x, "game.tiles.cam_x") end
    if cam_y ~= nil then check_i32(cam_y, "game.tiles.cam_y") end
    local tm = tilemaps[h]
    local expected = tm.cols * tm.rows
    for i = 1, math.min(#map_tbl, expected) do
      local v = map_tbl[i]
      if v ~= nil then
        check_u32(v, "game.tiles.map[" .. i .. "]")
      end
    end
    stats.tiles = stats.tiles + 1
  end

  function g.text(x, y, s, color, opts)
    check_i32(x, "game.text.x")
    check_i32(y, "game.text.y")
    check_utf8(s, "game.text.str")
    check_color(color, "game.text.color")
    require_open("text")
    stats.texts = stats.texts + 1
    return #s * 8
  end

  function g.text_width(s, opts)
    check_utf8(s, "game.text_width.str")
    return #s * 8
  end

  function g.present()
    require_open("present")
    stats.presents = stats.presents + 1
  end

  function g.on_frame(cb) on_frame_cb = cb end
  function g.on_key(cb) on_key_cb = cb end
  function g.on_mouse(cb) on_mouse_cb = cb end

  local function dispatch_frame(dt)
    if on_frame_cb then return on_frame_cb(dt) end
  end
  local function dispatch_key(key, ctrl, shift, alt, pressed)
    if on_key_cb then return on_key_cb(key, { ctrl = ctrl or false, shift = shift or false, alt = alt or false }, pressed) end
  end
  local function dispatch_mouse(x, y, btn, pressed)
    if on_mouse_cb then return on_mouse_cb(x, y, btn, pressed) end
  end

  return g, stats, dispatch_frame, dispatch_key, dispatch_mouse
end

local strict_game, stats, dispatch_frame, dispatch_key, dispatch_mouse = make_strict_game()

_G.pyro = {
  game = strict_game,
  alert = function(title, body)
    stats.alerts[#stats.alerts + 1] = { title = tostring(title), body = tostring(body) }
    print("[ALERT] " .. tostring(title) .. ": " .. tostring(body))
  end,
  command = function(id, fn, desc)
    stats.commands[id] = { fn = fn, desc = desc }
  end,
}

local failures = 0
local function step(name, fn)
  local ok, err = xpcall(fn, debug.traceback)
  if ok then
    print("[PASS] " .. name)
  else
    failures = failures + 1
    print("[FAIL] " .. name)
    print(err)
  end
  return ok, err
end

local app = dofile("init.lua")

-- 1. Check command registration & open() variants
step("command rottk1:play registered", function()
  assert(stats.commands["rottk1:play"], "missing rottk1:play")
end)

step("app.open() with no args -> starts in mode='start'", function()
  local ctx, err = app.open()
  assert(ctx, "open failed: " .. tostring(err))
  assert(ctx.mode == "start", "expected mode=start, got " .. tostring(ctx.mode))
  assert(ctx.st == nil, "expected st=nil on start screen")
  dispatch_frame(1/30)
  dispatch_frame(0.3)
end)

step("app.open(true) — boolean arg (defensive check)", function()
  local ctx, err = app.open(true)
  assert(ctx, "open(true) failed: " .. tostring(err))
end)

step("app.open({}) -> Enter -> map -> 1..5 -> Space -> 6 -> attack_select -> Enter -> frame", function()
  local ctx = app.open({})
  assert(ctx and ctx.mode == "start")
  dispatch_frame(0.4)
  -- Enter through menu -> scenario -> faction -> map
  dispatch_key("Enter", false, false, false, true)
  assert(ctx.mode == "start" and ctx.start_step == "scenario", "expected scenario step")
  dispatch_key("Enter", false, false, false, true)
  assert(ctx.mode == "start" and ctx.start_step == "faction", "expected faction step")
  dispatch_key("Enter", false, false, false, true)
  assert(ctx.mode == "map", "expected map after Enter, got " .. tostring(ctx.mode))
  assert(ctx.st ~= nil, "expected st after Enter")
  dispatch_frame(1/30)
  -- Domestic commands 1..5
  for _, k in ipairs({ "1", "2", "3", "4", "5" }) do
    dispatch_key(k, false, false, false, true)
    dispatch_frame(1/30)
  end
  -- End turn (U1a/U1f EU4 flow: prompt -> confirm -> skip war_anim -> dismiss annual/briefing)
  dispatch_key("Space", false, false, false, true)
  if ctx.mode == "end_confirm" then dispatch_key("Enter", false, false, false, true) end
  if ctx.mode == "war_anim" then dispatch_key("Enter", false, false, false, true) end
  if ctx.mode == "annual" then dispatch_key("Enter", false, false, false, true) end
  if ctx.mode == "briefing" then dispatch_key("Enter", false, false, false, true) end
  dispatch_frame(1/30)
  if ctx.mode == "dialogue" then
    dispatch_key("Escape", false, false, false, true)
    dispatch_frame(1/30)
  end
  -- Cycle cities to find one with adjacent enemy
  local found = false
  local pcs = app._input.player_cities(ctx)
  for i = 1, math.max(1, #pcs) do
    local targs = app._input.attack_targets(ctx)
    if #targs > 0 then
      found = true
      break
    end
    dispatch_key("ArrowRight", false, false, false, true)
    dispatch_frame(1/30)
  end
  assert(found, "should find a player city with adjacent enemy")
  -- Press 6 (attack)
  dispatch_key("6", false, false, false, true)
  assert(ctx.mode == "attack_select", "expected attack_select after '6', got " .. tostring(ctx.mode))
  dispatch_frame(1/30)
  -- Cycle targets
  dispatch_key("ArrowRight", false, false, false, true)
  dispatch_frame(1/30)
  -- Launch attack (Enter)
  dispatch_key("Enter", false, false, false, true)
  dispatch_frame(1/30)
  dispatch_frame(0.3)
  print("  after attack: mode=" .. tostring(ctx.mode) .. " msg=" .. tostring(ctx.msg))
end)

-- 2. Repeated attacks & captures until city changes hands / empty generals / multi-turn
step("multi-turn & repeated [6]출진 attacks (capture / general move / empty city)", function()
  local ctx = app.open({ skip_start = true, seed = 12345 })
  -- Boost player city troops so we trigger real captures
  for _, c in ipairs(ctx.st.cities) do
    if c.faction_id == ctx.st.player_faction then
      c.troops = 50000
      c.gold = 99999
      c.food = 99999
    end
  end
  for round = 1, 15 do
    if ctx.mode == "dialogue" then
      dispatch_frame(1/30)
      dispatch_key("Escape", false, false, false, true)
      dispatch_frame(1/30)
    end
    local pcs = app._input.player_cities(ctx)
    if #pcs == 0 then break end
    for i = 1, #pcs do
      ctx.sel = i
      local targs = app._input.attack_targets(ctx)
      if #targs > 0 then
        dispatch_key("6", false, false, false, true)
        assert(ctx.mode == "attack_select", "round " .. round .. " mode=" .. tostring(ctx.mode))
        dispatch_frame(1/30)
        dispatch_key("Enter", false, false, false, true)
        dispatch_frame(1/30)
        -- Open detail on newly selected/captured city
        dispatch_key("Enter", false, false, false, true)
        dispatch_frame(1/30)
        dispatch_key("Escape", false, false, false, true)
        dispatch_frame(1/30)
        break
      end
    end
    dispatch_key("Space", false, false, false, true)
    if ctx.mode == "end_confirm" then dispatch_key("Enter", false, false, false, true) end
    if ctx.mode == "war_anim" then dispatch_key("Enter", false, false, false, true) end
    if ctx.mode == "annual" then dispatch_key("Enter", false, false, false, true) end
    if ctx.mode == "briefing" then dispatch_key("Enter", false, false, false, true) end
    dispatch_frame(1/30)
  end
  print("  after 15 rounds: status=" .. tostring(ctx.st.status) .. " battles=" .. tostring(ctx.st.stats.battles) .. " captures=" .. tostring(ctx.st.stats.captures))
end)

-- 3. Forced [6] attack_select with 0 adjacent enemy cities
step("attack_select with 0 adjacent enemy cities", function()
  local ctx = app.open({ skip_start = true, seed = 99 })
  local cur = app._input.cur_city(ctx)
  for _, nid in ipairs(cur.neighbors or {}) do
    local nc = app._engine.state.get_city(ctx.st, nid)
    if nc then nc.faction_id = ctx.st.player_faction end
  end
  ctx.mode = "attack_select"
  ctx.dirty = true
  app._renderer:render(ctx)
  dispatch_key("ArrowRight", false, false, false, true)
  dispatch_frame(1/30)
  assert(ctx.mode == "map", "should gracefully fall back to map when 0 targets")
end)

-- 4. Render every single screen mode strictly
step("render all 7 screen modes + gameover victory/defeat", function()
  local ctx = app.open({ skip_start = true, seed = 7 })
  local modes = { "start", "map", "attack_select", "detail", "battle", "help", "gameover" }
  for _, m in ipairs(modes) do
    ctx.mode = m
    if m == "battle" then
      ctx.battle = {
        units = {
          { name = "관우", side = "atk", x = 2, y = 3, hp = 80, max_hp = 100 },
          { name = "장료", side = "def", x = 7, y = 4, hp = 90, max_hp = 100 },
        },
      }
      ctx.battle_unit = 1
    end
    if m == "gameover" then
      ctx.st.status = "victory"
    end
    app._renderer:render(ctx)
  end
  ctx.st.status = "defeat"
  ctx.mode = "gameover"
  app._renderer:render(ctx)
end)

-- 5. Click every button in M.BUTTONS & map clicks
step("mouse clicks on all M.BUTTONS and map/outside", function()
  local ctx = app.open({ skip_start = true, seed = 77 })
  for _, b in ipairs(app._render.BUTTONS) do
    dispatch_mouse(b.x + 2, b.y + 2, "left", true)
    dispatch_frame(1/30)
    if ctx.mode == "attack_select" then
      -- Also test Enter in attack_select triggered by mouse button
      dispatch_key("Enter", false, false, false, true)
      dispatch_frame(1/30)
    end
  end
  -- Click on player city
  local c = app._input.cur_city(ctx)
  local cx, cy = app._renderer:city_pos(c)
  dispatch_mouse(cx, cy, "left", true)
  dispatch_frame(1/30)
  -- Click outside
  dispatch_mouse(0, 0, "left", true)
  dispatch_mouse(639, 479, "left", true)
  dispatch_frame(1/30)
end)

-- 6. Check portrait_warn & missing city generals
step("city with zero generals renders cleanly", function()
  local ctx = app.open({ skip_start = true, seed = 55 })
  local cur = app._input.cur_city(ctx)
  for _, g in ipairs(ctx.st.generals) do
    if g.city_id == cur.id then g.city_id = "nowhere" end
  end
  ctx.mode = "map"
  app._renderer:render(ctx)
  ctx.mode = "detail"
  app._renderer:render(ctx)
end)

-- 7. Key release check after start
step("start screen key release (pressed=false) does NOT skip start", function()
  local ctx = app.open({})
  assert(ctx.mode == "start")
  dispatch_key("Enter", false, false, false, false)
  assert(ctx.mode == "start", "pressed=false must NOT leave start screen, got " .. tostring(ctx.mode))
end)

-- 8. Check key_mode Ctrl chords
step("Ctrl+K / Ctrl+0 pass through (on_key returns false)", function()
  local ctx = app.open({})
  assert(app._input.on_key(ctx, "k", { ctrl = true }, true) == false)
  assert(app._input.on_key(ctx, "0", { ctrl = true }, true) == false)
end)

-- 9. Check text color arg with nil / invalid args in engine battle report msg
step("battle report with nil/empty/long UTF-8 msg renders cleanly", function()
  local ctx = app.open({ skip_start = true, seed = 77 })
  ctx.msg = string.rep("가나다라마바사아자차", 20)
  ctx.msg_kind = "err"
  app._renderer:render(ctx)
  ctx.msg = nil
  app._renderer:render(ctx)
  ctx.st.logs[#ctx.st.logs + 1] = string.rep("한글로그", 30)
  app._renderer:render(ctx)
end)

-- 10. Check handle_key when key_name is "Return" or "Enter" or "Space" (Windows winit Key::Named)
step("check winit Key::Named mapping for Enter/Space/Arrows", function()
  local ctx = app.open({})
  dispatch_frame(0.4)
  dispatch_key("Return", false, false, false, true)
  print("  after 'Return' key: mode=" .. tostring(ctx.mode))
  dispatch_key("Enter", false, false, false, true)
  print("  after 'Enter' key: mode=" .. tostring(ctx.mode))
end)

-- 11. Regression: start screen grace window ignores leftover Enter, allows after 0.4s
step("start screen grace window (ignore early Enter -> allow after 0.4s)", function()
  local ctx = app.open({})
  assert(ctx.mode == "start")
  dispatch_frame(0.05)
  dispatch_key("Enter", false, false, false, true)
  assert(ctx.mode == "start", "early Enter must stay on start screen, got " .. tostring(ctx.mode))
  assert(ctx.msg and ctx.msg:find("잠시 후", 1, true), "expected grace hint msg, got " .. tostring(ctx.msg))
  dispatch_frame(0.4)
  dispatch_key("Enter", false, false, false, true)
  assert(ctx.mode == "start" and ctx.start_step == "scenario", "Enter after grace window must advance to scenario")
  dispatch_key("Enter", false, false, false, true)
  assert(ctx.mode == "start" and ctx.start_step == "faction", "next Enter must advance to faction")
  dispatch_key("Enter", false, false, false, true)
  assert(ctx.mode == "map", "final Enter must enter map, got " .. tostring(ctx.mode))
end)

-- 12. Regression: safe_call catches callback error, alerts ONCE, keeps game alive
step("safe_call guards callback errors (1 alert, loop survives)", function()
  local alerts_before = #stats.alerts
  local ctx = app.open({ skip_start = true, seed = 88 })
  local orig_render = app._renderer.render
  local boom_count = 0
  app._renderer.render = function(self, c)
    boom_count = boom_count + 1
    error("synthetic render boom #" .. boom_count)
  end
  -- Trigger multiple failing callbacks
  ctx.dirty = true
  dispatch_frame(0.3)
  ctx.dirty = true
  dispatch_key("ArrowRight", false, false, false, true)
  assert(boom_count >= 2, "expected callbacks to keep running after error, got " .. boom_count)
  assert(#stats.alerts - alerts_before == 1, "expected exactly 1 alert, got " .. tostring(#stats.alerts - alerts_before))
  assert(ctx.msg_kind == "err" and ctx.msg:find("synthetic render boom", 1, true), "expected err msg recorded on ctx")
  -- Restore renderer and verify normal continuation
  app._renderer.render = orig_render
  ctx.dirty = true
  dispatch_frame(0.3)
  assert(ctx.running == true, "game should still be running")
end)

print(string.format("\n=== SUMMARY: %d failure(s), presents=%d, texts=%d, sprites=%d, tiles=%d, alerts=%d ===",
  failures, stats.presents, stats.texts, stats.sprites, stats.tiles, #stats.alerts))
os.exit(failures == 0 and 0 or 1)
