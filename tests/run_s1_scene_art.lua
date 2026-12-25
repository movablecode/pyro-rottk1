-- tests/run_s1_scene_art.lua — S1 Scene Art pipeline & renderer fallback suite

package.path = "./?.lua;./?/init.lua;" .. package.path

local passed, failed = 0, 0
local function check(cond, msg)
  if cond then
    passed = passed + 1
  else
    failed = failed + 1
    io.stderr:write("FAIL: " .. tostring(msg) .. "\n")
  end
end

-- 1. Load data/scene_art.lua
local ok_sa, sa = pcall(require, "data.scene_art")
check(ok_sa and type(sa) == "table", "data/scene_art.lua loads cleanly")
check(type(sa.SCENES) == "table", "M.SCENES table exists")
check(type(sa.lookup) == "function", "M.lookup function exists")

local count = 0
for k, v in pairs(sa.SCENES or {}) do
  count = count + 1
  check(type(k) == "string" and #k > 0, "mapping key non-empty: " .. tostring(k))
  check(type(v) == "string" and #v > 0, "mapping value non-empty: " .. tostring(v))
end
check(count >= 60, "at least 60 mapped scenes (got " .. count .. ")")

-- 2. Every event key exists in data/novel_events.lua
local ne = dofile("data/novel_events.lua")
local novel_ids = {}
for _, ev in ipairs(ne) do
  if ev.id then novel_ids[ev.id] = true end
end
local bad_ev = 0
for k, _ in pairs(sa.SCENES) do
  if not novel_ids[k] then bad_ev = bad_ev + 1 end
end
check(bad_ev == 0, "all scene_art event keys exist in novel_events.lua (bad=" .. bad_ev .. ")")

-- 3. Every scene key exists in /tmp/mgr/rottk1_grand/scene_prompts.txt (when present)
local pf = io.open("/tmp/mgr/rottk1_grand/scene_prompts.txt", "r")
if pf then
  local prompt_keys = {}
  for line in pf:lines() do
    local key = line:match("^([^|]+)|")
    if key and #key > 0 then prompt_keys[key] = true end
  end
  pf:close()
  local bad_sk = 0
  for _, v in pairs(sa.SCENES) do
    if not prompt_keys[v] then bad_sk = bad_sk + 1 end
  end
  check(bad_sk == 0, "all scene keys exist in scene_prompts.txt (bad=" .. bad_sk .. ")")
end

-- 4. Lookup semantics
check(sa.lookup("nov_oath_peach_garden") == "peach_oath", "lookup known novel id")
check(sa.lookup("nonexistent_event", nil) == nil, "lookup unknown returns nil")
check(sa.lookup(nil, nil) == nil, "lookup nil returns nil")

-- 5. Renderer lazy load, present sprite draw, and missing-PNG silent fallback
local Render = require("src.render")
local function make_mock_game(has_scene)
  local calls = { load = 0, sprite = {}, free = 0, text = 0, fills = 0 }
  local g = {
    load_sprite = function(path)
      calls.load = calls.load + 1
      if has_scene and path:find("assets/scenes/peach_oath%.png") then
        return "HANDLE_PEACH", 256
      end
      return nil, "file not found"
    end,
    free_sprite = function(_) calls.free = calls.free + 1 end,
    sprite = function(h, x, y) calls.sprite[#calls.sprite + 1] = { h = h, x = x, y = y } end,
    fill = function() calls.fills = calls.fills + 1 end,
    rect = function() end,
    line = function() end,
    text = function() calls.text = calls.text + 1 end,
    blend = function() end,
    alpha = function() end,
  }
  return g, calls
end

-- 5a. Present scene art -> centered 256x144 sprite drawn, cached, freed on dispose
do
  local g, calls = make_mock_game(true)
  local r = Render.new({ game = g, asset_root = "." })
  local ctx = {
    dialogue = {
      id = "nov_oath_peach_garden",
      title = "도원결의",
      is_novel = true,
      speaker = { id = "g1", name = "유비" },
      listener = { id = "g2", name = "관우" },
      lines = { { speaker = "유비", text = "형제가 되자꾸나." } },
      index = 1,
    },
  }
  r:render_dialogue(g, ctx)
  r:render_dialogue(g, ctx)
  check(calls.load == 1, "scene art lazy load is cached (loads=" .. calls.load .. ")")
  check(#calls.sprite == 2 and calls.sprite[1].h == "HANDLE_PEACH", "scene sprite drawn on render_dialogue")
  check(calls.sprite[1].x == 192 and calls.sprite[1].y == 100, "scene sprite centered at (192,100)")
  r:dispose()
  check(calls.free == 1, "dispose frees cached scene sprite handle")
end

-- 5b. Missing scene art PNG -> silent fallback to portrait path (no crash, no portrait_warn crash)
do
  local g, calls = make_mock_game(false)
  local r = Render.new({ game = g, asset_root = "." })
  local ctx = {
    dialogue = {
      id = "nov_oath_peach_garden",
      title = "도원결의",
      is_novel = true,
      speaker = { id = "g1", name = "유비" },
      listener = { id = "g2", name = "관우" },
      lines = { { speaker = "유비", text = "형제가 되자꾸나." } },
      index = 1,
    },
  }
  local ok_render, err_render = pcall(function() r:render_dialogue(g, ctx) end)
  check(ok_render, "missing scene art falls back cleanly: " .. tostring(err_render))
  check(#calls.sprite == 0, "no broken scene sprite drawn when missing")
  check(calls.text > 0, "dialogue text still rendered on fallback")
end

print(string.format("ROTTK-1 S1 scene art tests: %d passed, %d failed (mapped=%d)", passed, failed, count))
os.exit(failed == 0 and 0 or 1)
