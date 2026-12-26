-- tests/run_ux_notifications.lua — UX_NOTIFICATIONS EU4-style clickable alert banners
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

local ctx = input.new_ctx({ engine = engine, skip_start = true, no_dialogue = true, seed = 70703 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

local pc = engine.state.faction_cities(ctx.st, ctx.st.player_faction)[1]
pc.unrest = 45
pc.food = 120

texts = {}
r:render(ctx)
check("alerts strip populated", type(r._last_alerts) == "table" and #r._last_alerts >= 3, tostring(r._last_alerts and #r._last_alerts))

-- Click 1st alert (idle) -> opens 장수일람
local al1 = r:hit_alert(ctx, render.MAP_RECT.x + 12, render.MAP_RECT.y + 12)
check("hit_alert detects idle alert", al1 ~= nil and al1.id == "idle")
input.on_mouse(ctx, render.MAP_RECT.x + 12, render.MAP_RECT.y + 12, "left", true, r)
check("click idle alert opens detail roster", ctx.mode == "detail")
input.on_key(ctx, "Escape")

-- Click 2nd alert (unrest) -> switches map_mode to unrest
local al2 = r:hit_alert(ctx, render.MAP_RECT.x + 4 + 49 + 10, render.MAP_RECT.y + 12)
check("hit_alert detects unrest alert", al2 ~= nil and al2.id == "unrest")
input.on_mouse(ctx, render.MAP_RECT.x + 4 + 49 + 10, render.MAP_RECT.y + 12, "left", true, r)
check("click unrest alert switches map_mode to unrest", ctx.map_mode == "unrest")

print(string.format("ROTTK-1 UX_NOTIFICATIONS tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
