-- tests/run_s7_gallery.lua — S7 Scene Gallery ('삽화 도감') & unlock persistence tests
-- Pure LuaJIT test suite using a mock pyro.game backend.

package.path = "./?.lua;./?/init.lua;" .. package.path

local pass, fail = 0, 0
local function check(cond, msg)
  if cond then
    pass = pass + 1
  else
    fail = fail + 1
    io.stderr:write("FAIL: " .. tostring(msg) .. "\n")
  end
end

local function make_mock_game()
  local loads = {}
  local frees = {}
  local sprites = {}
  local texts = {}
  local next_id = 1
  local g = {}
  g.clear = function() end
  g.fill = function() end
  g.rect = function() end
  g.line = function() end
  g.clip = function() end
  g.blend = function() end
  g.alpha = function() end
  g.present = function() end
  g.text = function(x, y, s)
    texts[#texts + 1] = tostring(s or "")
  end
  g.load_sprite = function(path)
    local h = next_id
    next_id = next_id + 1
    loads[#loads + 1] = { id = h, path = path }
    return h, 256, 144
  end
  g.free_sprite = function(h)
    frees[#frees + 1] = h
  end
  g.sprite = function(h, x, y)
    sprites[#sprites + 1] = { id = h, x = x, y = y }
  end
  return g, {
    loads = loads,
    frees = frees,
    sprites = sprites,
    texts = texts,
    reset = function()
      for i = #loads, 1, -1 do loads[i] = nil end
      for i = #frees, 1, -1 do frees[i] = nil end
      for i = #sprites, 1, -1 do sprites[i] = nil end
      for i = #texts, 1, -1 do texts[i] = nil end
    end,
    has_text = function(needle)
      for _, t in ipairs(texts) do
        if t:find(needle, 1, true) then return true end
      end
      return false
    end,
  }
end

-- 1. data.scene_art helpers
local sa = require("data.scene_art")
local keys = sa.list_keys()
check(type(keys) == "table" and #keys == 130, "list_keys returns all 130 unique scene keys (got " .. tostring(keys and #keys) .. ")")
local seen_unique = {}
local all_have_meta = true
for _, k in ipairs(keys) do
  if seen_unique[k] then all_have_meta = false end
  seen_unique[k] = true
  local m = sa.meta(k)
  if type(m) ~= "table" or not m.title or m.title == "" or not m.hint or m.hint == "" then
    all_have_meta = false
  end
end
check(all_have_meta, "all 100 scene keys are unique and have non-empty title + hint metadata")

-- 2. Save backward-compatibility & round-trip
local save = require("engine.save")
local old_st_str = 'return { seed = 42, year = 190, month = 1, factions = {}, cities = {}, generals = {} }\n'
local loaded_old, old_err = save.loads(old_st_str)
check(loaded_old ~= nil and not old_err, "old save without seen_scenes loads cleanly")
check(type(loaded_old.seen_scenes) == "table" and next(loaded_old.seen_scenes) == nil, "old save defaults seen_scenes to empty table")

loaded_old.seen_scenes["peach_oath"] = true
loaded_old.seen_scenes["chibi_cliffs"] = true
local dumped = save.dumps(loaded_old)
check(type(dumped) == "string" and dumped:find("peach_oath", 1, true) ~= nil, "save.dumps serializes seen_scenes")
local reloaded, re_err = save.loads(dumped)
check(reloaded ~= nil and not re_err, "save.loads parses serialized seen_scenes")
check(reloaded.seen_scenes and reloaded.seen_scenes["peach_oath"] == true, "seen_scenes preserves peach_oath")
check(reloaded.seen_scenes and reloaded.seen_scenes["chibi_cliffs"] == true, "seen_scenes preserves chibi_cliffs")
check(not (reloaded.seen_scenes and reloaded.seen_scenes["guandu_burn"]), "unseen scene remains false/nil")

-- 3. Main menu & gallery key navigation
local input = require("src.input")
local ctx = input.new_ctx({ skip_start = true })
check(ctx.mode == "start" and ctx.title_idx == 1, "starts on main menu item 1")
input.on_key(ctx, "ArrowDown", {}, true)
check(ctx.title_idx == 2, "ArrowDown moves to item 2 (LOAD GAME)")
input.on_key(ctx, "ArrowDown", {}, true)
check(ctx.title_idx == 3, "ArrowDown moves to item 3 (삽화 도감)")
input.on_key(ctx, "ArrowDown", {}, true)
check(ctx.title_idx == 1, "ArrowDown wraps from item 3 to item 1")
input.on_key(ctx, "ArrowUp", {}, true)
check(ctx.title_idx == 3, "ArrowUp wraps from item 1 to item 3")
input.on_key(ctx, "Enter", {}, true)
check(ctx.mode == "gallery", "Enter on item 3 enters gallery mode")

input.on_key(ctx, "ArrowDown", {}, true)
check(ctx.gallery_idx == 2, "gallery ArrowDown advances idx to 2")
input.on_key(ctx, "ArrowUp", {}, true)
check(ctx.gallery_idx == 1, "gallery ArrowUp returns idx to 1")
input.on_key(ctx, "ArrowRight", {}, true)
check(ctx.gallery_idx == 13, "gallery ArrowRight advances one page (+12)")
input.on_key(ctx, "ArrowLeft", {}, true)
check(ctx.gallery_idx == 1, "gallery ArrowLeft goes back one page (-12)")
input.on_key(ctx, "Escape", {}, true)
check(ctx.mode == "start" and ctx.start_step == "menu", "gallery Escape returns to main menu")

-- 4. Unlock tracking when scene event is rendered in src/render.lua
local Render = require("src.render")
local g, log = make_mock_game()
local r = Render.new({ game = g, asset_root = "." })
local st = { seen_scenes = {} }
local dctx = {
  mode = "dialogue",
  st = st,
  dialogue = {
    id = "nov_oath_peach_garden",
    title = "도원결의",
    speaker = "유비",
    lines = { { speaker = "유비", text = "오늘 의형제를 맺읍시다." } },
  },
}
dctx.dialogue_idx = 1
r:render_dialogue(g, dctx)
check(st.seen_scenes["peach_oath"] == true, "rendering novel event records scene_key in st.seen_scenes")
check(#log.sprites >= 1, "scene illustration sprite drawn during dialogue")

-- 5. Lazy gallery PNG loading & locked silhouette + hint
r:init_assets()
log.reset()
local gctx = input.new_ctx({ skip_start = true })
gctx.mode = "gallery"
gctx.st = { seen_scenes = { [keys[1]] = true, [keys[2]] = true } }
gctx.gallery_idx = 3 -- locked entry!

r:render(gctx)
check(#log.loads == 0, "locked gallery entry loads 0 PNGs lazily (got " .. tostring(#log.loads) .. ")")
check(log.has_text("삽화 도감"), "gallery header renders '삽화 도감'")
check(log.has_text("해금 2 / 130"), "gallery shows unlocked count '해금 2 / 130'")
check(log.has_text("미해금 삽화"), "locked gallery entry shows silhouette label")
check(log.has_text("해금 힌트"), "locked gallery entry shows hint label")

-- Select unlocked entry #1 -> loads exactly 1 PNG
log.reset()
gctx.gallery_idx = 1
r:render(gctx)
check(#log.loads == 1, "unlocked gallery entry loads exactly 1 PNG lazily")
check(log.loads[1].path:find(keys[1] .. ".png", 1, true) ~= nil, "loads correct PNG for unlocked key[1]")
check(#log.sprites == 1 and log.sprites[1].x == 348 and log.sprites[1].y == 92, "draws 256x144 preview at expected slot")
check(log.has_text(sa.meta(keys[1]).title), "displays unlocked event title")

-- Switch to unlocked entry #2 -> frees previous handle so gallery cache holds <= 1 PNG
log.reset()
gctx.gallery_idx = 2
r:render(gctx)
check(#log.loads == 1, "switching unlocked entry loads new PNG")
check(#log.frees == 1, "switching unlocked entry frees previous gallery PNG handle")

-- Leave gallery -> cache is cleared and handle freed
log.reset()
gctx.mode = "start"
r:render(gctx)
check(#log.frees == 1, "closing gallery frees remaining gallery PNG handle")
check(next(r.gallery_cache) == nil, "gallery_cache is empty when gallery is closed")

r:dispose()

print(string.format("ROTTK-1 S7 gallery tests: %d passed, %d failed", pass, fail))
if fail > 0 then os.exit(1) end
