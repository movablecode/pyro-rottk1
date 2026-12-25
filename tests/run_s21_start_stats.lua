-- tests/run_s21_start_stats.lua — S21 compact '삽화 해금 현황' line on main menu (and not in map HUD)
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

local sa = require("data.scene_art")
local Render = require("src.render")
local input = require("src.input")
local engine = require("engine.init")

local texts = {}
local g = {
  clear = function() end,
  fill = function() end,
  rect = function() end,
  line = function() end,
  clip = function() end,
  blend = function() end,
  alpha = function() end,
  present = function() end,
  text = function(_, _, s) texts[#texts + 1] = tostring(s or "") end,
  load_sprite = function() return nil end,
  free_sprite = function() end,
  sprite = function() end,
  tilemap = function() end,
  draw_tilemap = function() end,
  fill_circle = function() end,
  circle = function() end,
  load_tilemap = function() return nil end,
}
local function has_text(needle)
  for _, t in ipairs(texts) do
    if t:find(needle, 1, true) then return true end
  end
  return false
end
local function reset_texts()
  for i = #texts, 1, -1 do texts[i] = nil end
end

local r = Render.new({ game = g, engine = engine, asset_root = "." })
local keys = sa.list_keys()

-- 1. Main menu with 0 unlocks
reset_texts()
local ctx = input.new_ctx({ engine = engine, skip_start = false, start_grace = 0 })
ctx.mode = "start"
ctx.start_step = "menu"
r:render(ctx)
check(has_text("삽화 해금 현황: 해금 0/100"), "main menu shows 0/100 when nothing unlocked")
check(has_text("총 100종"), "main menu shows total scene key count")

-- 2. Main menu with partial unlocks from ctx.st.seen_scenes
reset_texts()
ctx.st = { seen_scenes = { [keys[1]] = true, [keys[2]] = true, [keys[3]] = true } }
r:render(ctx)
check(has_text("삽화 해금 현황: 해금 3/100"), "main menu reflects st.seen_scenes count (3/100)")

-- 3. Map HUD shows NOTHING extra about scene art unlocks
reset_texts()
local mctx = input.new_ctx({ engine = engine, skip_start = true, seed = 20261225 })
mctx.st.seen_scenes = { [keys[1]] = true }
r:render(mctx)
check(not has_text("삽화 해금 현황"), "map HUD does NOT show extra scene art stats line")

r:dispose()

print(string.format("ROTTK-1 S21 start stats tests: %d passed, %d failed", pass, fail))
if fail > 0 then os.exit(1) end
