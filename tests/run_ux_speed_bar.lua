-- tests/run_ux_speed_bar.lua — UX_SPEED_BAR speed toggle (1x/2x/skip) & quick-save pill
package.path = "./?/init.lua;./?.lua;" .. package.path

local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then pass = pass + 1
  else fail = fail + 1; io.stderr:write("FAIL: " .. name .. (detail and (" — " .. tostring(detail)) or "") .. "\n") end
end

local engine = require("engine")
local input = require("src.input")
local render = require("src.render")

local texts = {}
local noop = function() end
local mock_game = {
  key_mode = function() return false end,
  clear = noop, pixel = noop, fill = noop, fill_rect = noop,
  rect = noop, line = noop, circle = noop, fill_circle = noop,
  clip = noop, blend = noop, alpha = noop, present = noop,
  load_sprite = function() return 1, 64, 64 end,
  free_sprite = noop, sprite = noop,
  tilemap = function() return 1 end, tiles = noop,
  text = function(x, y, s)
    assert(x >= 0 and x < 640 and y >= 0 and y < 480, "out of bounds: " .. tostring(x) .. "," .. tostring(y))
    texts[#texts + 1] = tostring(s)
    return #tostring(s) * 8
  end,
  text_width = function(s) return #tostring(s) * 8 end,
}

local ctx = input.new_ctx({ engine = engine, skip_start = true, no_dialogue = true, seed = 70711 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

check("default anim_speed is 1", ctx.anim_speed == 1)
local mr = render.MAP_RECT
local sx = mr.x + mr.w - 114
local sy = mr.y + mr.h - 15
check("hit_speed_bar detects speed", r:hit_speed_bar(sx + 10, sy) == "speed")
check("hit_speed_bar detects qsave", r:hit_speed_bar(sx + 70, sy) == "qsave")

input.on_mouse(ctx, sx + 10, sy, "left", true, r)
check("speed toggles 1 -> 2", ctx.anim_speed == 2)
input.on_mouse(ctx, sx + 10, sy, "left", true, r)
check("speed toggles 2 -> 0 (skip)", ctx.anim_speed == 0)

-- Skip mode bypasses war_anim immediately on frame
ctx.war_anims = { { from_city_id = ctx.st.cities[1].id, to_city_id = ctx.st.cities[2].id, troops = 1000 } }
ctx.war_anim_idx = 1; ctx.war_next_mode = "briefing"; ctx.mode = "war_anim"
input.on_frame(ctx, 1 / 30)
check("anim_speed=0 skips war_anim on frame", ctx.mode == "briefing")

texts = {}
ctx.mode = "map"
r:render(ctx)
local joined = table.concat(texts, " | ")
check("speed bar renders 속도 and 저장", joined:find("속도", 1, true) ~= nil and joined:find("저장", 1, true) ~= nil)

print(string.format("ROTTK-1 UX_SPEED_BAR tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
