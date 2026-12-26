-- tests/run_ux_tooltips.lua — UX_TOOLTIPS hover tooltips on map cities, top-bar & map-mode pills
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

local ctx = input.new_ctx({ engine = engine, skip_start = true, no_dialogue = true, seed = 70702 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

-- 1. Hovering a city shows rich tooltip
local c1 = ctx.st.cities[1]
local cx, cy = r:city_pos(c1)
input.on_mouse(ctx, cx, cy, "move", nil, r)
texts = {}
r:render(ctx)
check("city hover produces tooltip", r._last_tooltip ~= nil and r._last_tooltip.title:find(c1.name, 1, true) ~= nil)
check("city tooltip includes stats & officers", #r._last_tooltip.lines >= 2)

-- 2. Hovering top bar turn-end pill shows tooltip clamped within 640x480
input.on_mouse(ctx, 545, 12, "move", nil, r)
texts = {}
r:render(ctx)
check("top bar hover produces tooltip", r._last_tooltip ~= nil and r._last_tooltip.title == "HUD 안내")

-- 3. Hovering map-mode pill shows tooltip
local bx = render.MAP_RECT.x + render.MAP_RECT.w - (5 * 44) - 4
input.on_mouse(ctx, bx + 10, render.MAP_RECT.y + 10, "move", nil, r)
texts = {}
r:render(ctx)
check("map mode hover produces tooltip", r._last_tooltip ~= nil and r._last_tooltip.title == "지도 모드")

-- 4. Empty area clears tooltip
input.on_mouse(ctx, 10, 440, "move", nil, r)
r:render(ctx)
check("empty hover clears tooltip", r._last_tooltip == nil)

print(string.format("ROTTK-1 UX_TOOLTIPS tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
