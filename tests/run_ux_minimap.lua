-- tests/run_ux_minimap.lua — UX_MINIMAP clickable faction minimap
package.path = "./?/init.lua;./?.lua;" .. package.path

local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then pass = pass + 1
  else fail = fail + 1; io.stderr:write("FAIL: " .. name .. (detail and (" — " .. tostring(detail)) or "") .. "\n") end
end

local engine = require("engine")
local input = require("src.input")
local render = require("src.render")

local circles = 0
local noop = function() end
local mock_game = {
  key_mode = function() return false end,
  clear = noop, pixel = noop, fill = noop, fill_rect = noop,
  rect = noop, line = noop, circle = noop,
  fill_circle = function() circles = circles + 1 end,
  clip = noop, blend = noop, alpha = noop, present = noop,
  load_sprite = function() return 1, 64, 64 end,
  free_sprite = noop, sprite = noop,
  tilemap = function() return 1 end, tiles = noop,
  text = function() return 16 end,
  text_width = function(s) return #tostring(s) * 8 end,
}

local ctx = input.new_ctx({ engine = engine, skip_start = true, no_dialogue = true, seed = 70716 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

circles = 0
r:render(ctx)
check("minimap draws dots for all cities", circles >= #ctx.st.cities, tostring(circles))

local c1 = ctx.st.cities[1]
local px, py = r:minimap_city_pos(c1)
local mm = render.MINIMAP_RECT
check("minimap city pos within MINIMAP_RECT",
  px >= mm.x and px <= mm.x + mm.w and py >= mm.y and py <= mm.y + mm.h)
check("hit_minimap detects city dot", r:hit_minimap(ctx.st, px, py) ~= nil)
check("hit_minimap returns nil outside rect", r:hit_minimap(ctx.st, 10, 10) == nil)

print(string.format("ROTTK-1 UX_MINIMAP tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
