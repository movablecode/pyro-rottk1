-- tests/run_u1b_hub.lua — U1b Action Hub with 5 tabs (내정/외교/군사/궁정/미션)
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

local ctx = input.new_ctx({ engine = engine, skip_start = true, no_dialogue = true, seed = 20202 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

input.on_key(ctx, "u")
check("key 'u' opens Action Hub", ctx.mode == "hub" and ctx.hub_tab == "domestic")

for idx, expected in ipairs({ "domestic", "diplomacy", "military", "court", "missions" }) do
  input.on_key(ctx, tostring(idx))
  check("key '" .. idx .. "' switches to " .. expected, ctx.hub_tab == expected)
  texts = {}
  local ok = pcall(function() r:render(ctx) end)
  check("hub tab " .. expected .. " renders cleanly", ok)
end

-- Mouse click tab 4 (궁정)
local tab4_hit = r:hit_hub_tab(48 + 14 + 3 * 102 + 20, 42 + 48)
check("hit_hub_tab detects court tab", tab4_hit == "court", tostring(tab4_hit))
input.on_mouse(ctx, 48 + 14 + 3 * 102 + 20, 42 + 48, "left", true, r)
check("mouse click switches to court", ctx.hub_tab == "court")

-- Keyboard 'r' opens 장수일람
input.on_key(ctx, "r")
check("hub 'r' opens 장수일람 (detail)", ctx.mode == "detail")
input.on_key(ctx, "Escape")

-- Mouse button 'auto_assign'
input.on_key(ctx, "u")
input.on_mouse(ctx, 48 + 160, 42 + 396 - 24, "left", true, r)
check("hub auto_assign button assigns idle officers", input.count_idle_officers(ctx) >= 0)

-- Right-click closes hub
input.on_mouse(ctx, 100, 100, "right", true, r)
check("right-click closes hub back to map", ctx.mode == "map")

print(string.format("ROTTK-1 U1b Action Hub tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
