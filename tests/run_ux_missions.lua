-- tests/run_ux_missions.lua — UX_MISSIONS Missions & Decisions screen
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

local ctx = input.new_ctx({ engine = engine, skip_start = true, no_dialogue = true, seed = 70707 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

input.on_key(ctx, "k")
check("key 'k' opens missions_screen", ctx.mode == "missions_screen")

texts = {}
r:render(ctx)
local saw_title = false
for _, s in ipairs(texts) do if s:find("미션 · 국가 결정", 1, true) then saw_title = true end end
check("missions_screen renders title", saw_title)

-- Mouse close button
local kind, val = r:hit_missions_screen(ctx, 56 + 528 - 60, 52 + 372 - 24)
check("hit_missions_screen detects close", kind == "action" and val == "close")
input.on_mouse(ctx, 100, 100, "right", true, r)
check("right-click closes missions_screen", ctx.mode == "map")

print(string.format("ROTTK-1 UX_MISSIONS tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
