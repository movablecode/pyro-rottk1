-- tests/run_ux_map_modes.lua — UX_MAP_MODES EU4-style map modes & dynamic legend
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

local ctx = input.new_ctx({ engine = engine, skip_start = true, no_dialogue = true, seed = 70701 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

check("default map_mode is political", ctx.map_mode == "political")

-- Keyboard F1..F5 switching
local map_keys = { { "F1", "political" }, { "F2", "dev" }, { "F3", "troops" }, { "F4", "unrest" }, { "F5", "diplomacy" } }
for _, pair in ipairs(map_keys) do
  input.on_key(ctx, pair[1])
  check(pair[1] .. " switches to " .. pair[2], ctx.map_mode == pair[2])
  texts = {}
  local ok = pcall(function() r:render(ctx) end)
  check("map mode " .. pair[2] .. " renders cleanly", ok)
end

-- 'm' cycles back to political
input.on_key(ctx, "m")
check("'m' cycles from diplomacy to political", ctx.map_mode == "political")

-- Dynamic legends
ctx.map_mode = "dev"; texts = {}; r:render(ctx)
local saw_dev = false
for _, s in ipairs(texts) do if s:find("80+", 1, true) then saw_dev = true end end
check("dev mode shows 80+ legend", saw_dev)

ctx.map_mode = "diplomacy"; texts = {}; r:render(ctx)
local saw_diplo = false
for _, s in ipairs(texts) do if s:find("자국", 1, true) then saw_diplo = true end end
check("diplomacy mode shows 자국 legend", saw_diplo)

-- Mouse click map mode pill #3 (병력)
local bx = render.MAP_RECT.x + render.MAP_RECT.w - (5 * 44) - 4
local hit = r:hit_map_mode(bx + 2 * 44 + 10, render.MAP_RECT.y + 10)
check("hit_map_mode detects troops pill", hit == "troops", tostring(hit))
input.on_mouse(ctx, bx + 2 * 44 + 10, render.MAP_RECT.y + 10, "left", true, r)
check("click troops pill switches map_mode to troops", ctx.map_mode == "troops")

print(string.format("ROTTK-1 UX_MAP_MODES tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
