-- tests/run_s40_gallery_reward.lua — S40 100/100 end-of-gallery celebration reward screen tests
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
local input = require("src.input")
local Render = require("src.render")

local all_keys = sa.list_keys()
local all_seen = {}
for _, k in ipairs(all_keys) do all_seen[k] = true end

local partial_seen = {}
for i = 1, 99 do partial_seen[all_keys[i]] = true end

local rects = {}
local texts = {}
local g = {
  clear = function() end, fill = function() end,
  rect = function(x, y, w, h, col) rects[#rects + 1] = { x = x, y = y, w = w, h = h, col = col } end,
  line = function() end, clip = function() end, blend = function() end, alpha = function() end, present = function() end,
  text = function(_, _, s) texts[#texts + 1] = tostring(s or "") end,
  load_sprite = function() return "H_S40", 256, 144 end,
  free_sprite = function() end, sprite = function() end,
}
local function has_text(needle)
  for _, t in ipairs(texts) do
    if t:find(needle, 1, true) then return true end
  end
  return false
end
local function reset()
  for i = #rects, 1, -1 do rects[i] = nil end
  for i = #texts, 1, -1 do texts[i] = nil end
end

local r = Render.new({ game = g, asset_root = "." })
r:init_assets()

-- 1. At 99/100, pressing 'g' does NOT open celebration screen
local ctx = input.new_ctx({ skip_start = true })
ctx.mode = "gallery"
ctx.st = { seen_scenes = partial_seen }
input.on_key(ctx, "g", {}, true)
check(ctx.gallery_celebrate == false, "at 99/100 'g' does not open celebration screen")

-- 2. At 100/100, gallery shows '[G] 100/100 기념 화면' cue
ctx.st = { seen_scenes = all_seen }
reset()
r:render(ctx)
check(has_text("[G] 100/100 기념 화면"), "gallery shows celebration cue at 100/100")

-- 3. Pressing 'g' from gallery opens celebration screen
input.on_key(ctx, "g", {}, true)
check(ctx.gallery_celebrate == true, "pressing 'g' at 100/100 opens celebration screen")

reset()
r:render(ctx)
check(has_text("삽화 도감 완전 제패"), "celebration screen displays title")
check(has_text("130 / 130"), "celebration screen displays 130 / 130 count")
check(has_text("축하합니다! 모든 삽화를 감상했습니다."), "celebration screen displays congratulation text")
check(has_text("[Enter / ESC / 클릭] 도감으로 복귀"), "celebration screen displays return hint")

local has_gold_frame = false
for _, rc in ipairs(rects) do
  if rc.x == 40 and rc.y == 48 and rc.w == 560 and rc.h == 384 then
    has_gold_frame = true
  end
end
check(has_gold_frame, "celebration screen draws golden outer frame")

-- 4. Escape returns to gallery list
input.on_key(ctx, "Escape", {}, true)
check(ctx.gallery_celebrate == false and ctx.mode == "gallery", "Escape returns from celebration to gallery list")

-- 5. Reachable from detail view too ('g' switches detail -> celebration)
input.on_key(ctx, "Enter", {}, true)
check(ctx.gallery_detail == true, "Enter opens detail view")
input.on_key(ctx, "g", {}, true)
check(ctx.gallery_celebrate == true and ctx.gallery_detail == false, "'g' from detail view opens celebration screen")

-- 6. Left-click closes celebration screen back to gallery list
check(input.on_mouse(ctx, 320, 240, "left", true) == true, "click closes celebration screen")
check(ctx.gallery_celebrate == false and ctx.mode == "gallery", "click returns to gallery list")

r:dispose()

print(string.format("ROTTK-1 S40 gallery reward tests: %d passed, %d failed", pass, fail))
if fail > 0 then os.exit(1) end
