-- tests/run_ux_map_drag.lua — UX_MAP_DRAG map pan clamping, drag-scroll & minimap camera box
package.path = "./?/init.lua;./?.lua;" .. package.path

local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then pass = pass + 1
  else fail = fail + 1; io.stderr:write("FAIL: " .. name .. (detail and (" — " .. tostring(detail)) or "") .. "\n") end
end

local engine = require("engine")
local input = require("src.input")
local render = require("src.render")

local noop = function() end
local mock_game = {
  key_mode = function() return false end,
  clear = noop, pixel = noop, fill = noop, fill_rect = noop,
  rect = noop, line = noop, circle = noop, fill_circle = noop,
  clip = noop, blend = noop, alpha = noop, present = noop,
  load_sprite = function() return 1, 64, 64 end,
  free_sprite = noop, sprite = noop,
  tilemap = function() return 1 end, tiles = noop,
  text = function() return 16 end,
  text_width = function(s) return #tostring(s) * 8 end,
}

local ctx = input.new_ctx({ engine = engine, skip_start = true, no_dialogue = true, seed = 70718 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

check("default map pan is (0,0)", ctx.map_ox == 0 and ctx.map_oy == 0)
input.pan_map(ctx, 200, -200)
check("pan_map clamps to [-48, 48]", ctx.map_ox == 48 and ctx.map_oy == -48)
check("render safe with panned minimap", pcall(function() r:render(ctx) end))

ctx.map_dragging = true; ctx.map_drag_x = 100; ctx.map_drag_y = 100
input.on_mouse(ctx, 90, 110, "move", nil, r)
check("drag move updates map pan", ctx.map_ox == 38 and ctx.map_oy == -38,
  string.format("%d,%d", ctx.map_ox, ctx.map_oy))

input.on_key(ctx, "Home")
check("Home key resets map pan to (0,0)", ctx.map_ox == 0 and ctx.map_oy == 0)

print(string.format("ROTTK-1 UX_MAP_DRAG tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
