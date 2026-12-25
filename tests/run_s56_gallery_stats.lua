-- tests/run_s56_gallery_stats.lua — S56 gallery stats panel (% complete, full categories, off notice)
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

local texts = {}
local g = {
  clear = function() end, fill = function() end, rect = function() end, line = function() end,
  clip = function() end, blend = function() end, alpha = function() end, present = function() end,
  text = function(_, _, s) texts[#texts + 1] = tostring(s or "") end,
  load_sprite = function() return "H_S56", 256, 144 end,
  free_sprite = function() end, sprite = function() end,
}
local function has_text(needle)
  for _, t in ipairs(texts) do
    if t:find(needle, 1, true) then return true end
  end
  return false
end
local function reset()
  for i = #texts, 1, -1 do texts[i] = nil end
end

local r = Render.new({ game = g, asset_root = "." })
r:init_assets()

local all_keys = sa.list_keys()
local dom_keys = sa.list_keys_by_category("domestic")

-- 1. Partial unlock (all domestic unlocked -> 1/4 full categories) with scene_art ON
local seen_dom = {}
for _, k in ipairs(dom_keys) do seen_dom[k] = true end
local expected_pct = math.floor(#dom_keys * 100 / #all_keys + 0.5)

reset()
local ctx = input.new_ctx({ skip_start = true })
ctx.mode = "gallery"
ctx.st = { seen_scenes = seen_dom, settings = { scene_art = true } }
r:render(ctx)
check(has_text(string.format("총 %d/%d (%d%%)", #dom_keys, #all_keys, expected_pct)),
  "gallery stats line shows total unlocks and % complete")
check(has_text("완료분류 1/4"), "gallery stats line shows 1/4 full categories")
check(not has_text("[주의] 삽화 표시가 꺼져 있습니다"), "no off-notice when scene_art is ON")

-- 2. All 100 unlocked -> 100%, 4/4 full categories
local all_seen = {}
for _, k in ipairs(all_keys) do all_seen[k] = true end
reset()
ctx.st = { seen_scenes = all_seen, settings = { scene_art = true } }
r:render(ctx)
check(has_text("총 100/100 (100%) · 완료분류 4/4"), "gallery shows 100% and 4/4 completed categories")

-- 3. scene_art toggle OFF -> shows notice
reset()
ctx.st.settings.scene_art = false
r:render(ctx)
check(has_text("[주의] 삽화 표시가 꺼져 있습니다"), "gallery shows notice when scene_art toggle is OFF")
check(has_text("총 100/100 (100%) · 완료분류 4/4"), "stats line still accurate when scene_art is OFF")

r:dispose()

print(string.format("ROTTK-1 S56 gallery stats tests: %d passed, %d failed", pass, fail))
if fail > 0 then os.exit(1) end
