-- tests/run_ux_onboarding.lua — UX_ONBOARDING first-turn flow hint banner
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

local ctx = input.new_ctx({ engine = engine, skip_start = true, no_dialogue = true, seed = 70713 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

texts = {}
r:render(ctx)
local saw_tip = false
for _, s in ipairs(texts) do if s:find("1단계:", 1, true) then saw_tip = true end end
check("turn 1 shows onboarding tip banner", saw_tip)

local mr = render.MAP_RECT
check("hit_onboarding_close hits [X]", r:hit_onboarding_close(ctx, mr.x + mr.w - 16, mr.y + mr.h - 38) == true)
input.on_mouse(ctx, mr.x + mr.w - 16, mr.y + mr.h - 38, "left", true, r)
check("clicking [X] dismisses onboarding banner", ctx.onboarding_dismissed == true)

texts = {}
r:render(ctx)
local saw_after = false
for _, s in ipairs(texts) do if s:find("팁:", 1, true) then saw_after = true end end
check("dismissed banner no longer renders", saw_after == false)

print(string.format("ROTTK-1 UX_ONBOARDING tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
