-- init.lua — ROTTK-1 plugin glue (G6: pyro.game 2D pixel renderer)
-- Pure game logic lives in engine/. Rendering lives in src/render.lua.
-- Input/state machine lives in src/input.lua. Zero pyro.tui dependencies.

local engine = require("engine")
local render = require("src.render")
local input = require("src.input")

local M = {}

M.W = render.W or 640
M.H = render.H or 480
M.FPS = 30

local function detect_plugin_dir()
  local info = debug and debug.getinfo and debug.getinfo(1, "S")
  local src = info and info.source or ""
  if src:sub(1, 1) == "@" then
    local p = src:sub(2):gsub("\\", "/")
    local dir = p:match("^(.*)/[^/]+$")
    if dir and dir ~= "" then
      return dir
    end
  end
  return "."
end

local function alert(title, body)
  if pyro and pyro.alert then
    pyro.alert(title, tostring(body))
  end
end

M._ctx = nil
M._renderer = nil
M._open = false
M._render = render
M._input = input
M._engine = engine
M._plugin_dir = detect_plugin_dir()

function M.close()
  if M._renderer and M._renderer.dispose then
    pcall(function() M._renderer:dispose() end)
  end
  if pyro and pyro.game then
    if pyro.game.stop then pcall(pyro.game.stop) end
    if pyro.game.close then pcall(pyro.game.close) end
  end
  if M._ctx then
    M._ctx.running = false
  end
  M._open = false
end

local shown_error = false
local function safe_call(tag, fn, ...)
  local ok, res = xpcall(fn, function(e)
    if debug and debug.traceback then
      return debug.traceback(tostring(e), 2)
    end
    return tostring(e)
  end, ...)
  if not ok then
    local msg = "[" .. tag .. "] " .. tostring(res)
    if M._ctx then
      M._ctx.msg = msg
      M._ctx.msg_kind = "err"
    end
    if io and io.stderr then
      io.stderr:write("[ROTTK-1] " .. msg .. "\n")
    end
    if not shown_error then
      shown_error = true
      alert("ROTTK-1 Error", msg)
    end
    return false, msg
  end
  return true, res
end

local function make_pyro_save_io()
  local fs = pyro and pyro.fs
  if not fs or type(fs.config_dir) ~= "function" or type(fs.join) ~= "function" then
    return nil
  end
  local slot_files = {
    [1] = "rottk1_save_1.lua",
    [2] = "rottk1_save_2.lua",
    [3] = "rottk1_save_3.lua",
    [4] = "rottk1_autosave.lua",
  }
  local slot_labels = {
    [1] = "슬롯 1",
    [2] = "슬롯 2",
    [3] = "슬롯 3",
    [4] = "자동 저장",
  }
  local function slot_path(slot)
    local fname = slot_files[slot]
    if not fname then return nil end
    local ok, base = pcall(fs.config_dir)
    if not ok or type(base) ~= "string" or base == "" then return nil end
    local jok, p = pcall(fs.join, base, fname)
    if not jok or type(p) ~= "string" or p == "" then return nil end
    return p
  end
  local function parse_meta(slot, text)
    local label = slot_labels[slot] or ("슬롯 " .. tostring(slot))
    if type(text) ~= "string" or text == "" then
      return { slot = slot, exists = false, label = label }
    end
    local year = tonumber(text:match("year%s*=%s*(%d+)"))
    local month = tonumber(text:match("month%s*=%s*(%d+)"))
    local faction = text:match('player_faction%s*=%s*"([^"]+)"')
    local sc = text:match('scenario_name%s*=%s*"([^"]+)"')
    return {
      slot = slot,
      exists = true,
      label = label,
      year = year,
      month = month,
      faction = faction,
      scenario_name = sc,
    }
  end
  return {
    list = function()
      local out = {}
      for s = 1, 4 do
        local p = slot_path(s)
        local text = nil
        if p and type(fs.read_text) == "function" then
          local ok, res = pcall(fs.read_text, p)
          if ok and type(res) == "string" and #res > 0 then
            text = res
          end
        end
        out[s] = parse_meta(s, text)
      end
      return out
    end,
    save = function(slot, text)
      local p = slot_path(slot)
      if not p or type(fs.write_text) ~= "function" then
        return false, "저장 경로를 사용할 수 없습니다."
      end
      local ok, err = pcall(fs.write_text, p, text)
      if not ok then
        return false, tostring(err)
      end
      return true
    end,
    load = function(slot)
      local p = slot_path(slot)
      if not p or type(fs.read_text) ~= "function" then
        return nil, "세이브 없음"
      end
      local ok, text = pcall(fs.read_text, p)
      if not ok or type(text) ~= "string" or #text == 0 then
        return nil, "세이브 없음"
      end
      return text
    end,
  }
end

function M.open(opts)
  if type(opts) ~= "table" then opts = {} end
  shown_error = false
  local game = pyro and pyro.game
  if not game then
    local err = "pyro.game API를 사용할 수 없습니다 (pyro G1~G5 이상 필요)."
    alert("ROTTK-1", err)
    return nil, err
  end

  local ctx = input.new_ctx({
    engine = engine,
    seed = opts.seed,
    faction = opts.faction,
    difficulty = opts.difficulty,
    scenario = opts.scenario,
    skip_start = (opts.skip_start == true),
    start_grace = opts.start_grace,
    save_io = opts.save_io or make_pyro_save_io(),
    key_mode_fn = function()
      if game.key_mode then
        local ok, v = pcall(game.key_mode)
        return ok and v or false
      end
      return false
    end,
    on_quit = function()
      M.close()
    end,
  })
  M._ctx = ctx

  local asset_root = opts.asset_root or M._plugin_dir
  local renderer = render.new({
    game = game,
    engine = engine,
    asset_root = asset_root,
  })
  M._renderer = renderer

  local function handle_frame(dt)
    safe_call("on_frame", function()
      if not M._open or not M._ctx then return end
      input.on_frame(M._ctx, dt)
      if M._ctx.dirty then
        M._ctx.dirty = false
        renderer:render(M._ctx)
      end
    end)
  end

  local function handle_key(key, mods, pressed)
    safe_call("on_key", function()
      if not M._open or not M._ctx then return end
      input.on_key(M._ctx, key, mods, pressed)
      if not M._ctx.running then
        return
      end
      if M._ctx.dirty then
        M._ctx.dirty = false
        renderer:render(M._ctx)
      end
    end)
  end

  local function handle_mouse(x, y, button, pressed)
    safe_call("on_mouse", function()
      if not M._open or not M._ctx then return end
      input.on_mouse(M._ctx, x, y, button, pressed, renderer)
      if not M._ctx.running then
        return
      end
      if M._ctx.dirty then
        M._ctx.dirty = false
        renderer:render(M._ctx)
      end
    end)
  end

  local start_fn = game.start or game.open
  local ok, err = pcall(start_fn, {
    w = M.W,
    h = M.H,
    scale = opts.scale or 1,
    title = "ROTTK-1",
    fps = opts.fps or M.FPS,
    on_frame = handle_frame,
    on_key = handle_key,
    on_mouse = handle_mouse,
  })
  if not ok then
    local msg = "게임 창 열기 실패: " .. tostring(err)
    alert("ROTTK-1", msg)
    M._open = false
    return nil, msg
  end

  M._open = true
  safe_call("init_assets", function() renderer:init_assets() end)
  ctx.dirty = false
  safe_call("initial_render", function() renderer:render(ctx) end)
  return ctx
end

-- Register explicit qualified ID matching pyro-plugin.moon ("rottk1:play").
if pyro and pyro.command then
  pyro.command("rottk1:play", M.open, "ROTTK-1: Play")
end

return M
