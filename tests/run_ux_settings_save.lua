-- tests/run_ux_settings_save.lua — UX_SETTINGS_SAVE quick Settings & Save-Load screen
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

local ctx = input.new_ctx({ engine = engine, skip_start = true, no_dialogue = true, seed = 70712 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

input.on_key(ctx, "o")
check("key 'o' opens settings", ctx.mode == "settings")

texts = {}
r:render(ctx)
local saw_title = false
for _, s in ipairs(texts) do if s:find("설정", 1, true) then saw_title = true end end
check("settings renders title", saw_title)

-- Toggle scene_art (row 1)
input.on_key(ctx, "Enter")
check("toggle scene_art off", ctx.st.settings.scene_art == false)

-- Toggle idle_confirm (row 3) via mouse
input.on_mouse(ctx, 200, 76 + 58 + 2 * 34 + 10, "left", true, r)
check("toggle idle_confirm off via mouse", ctx.idle_confirm == false)

-- With idle_confirm=false, request_end_turn skips end_confirm
input.on_key(ctx, "Escape")
input.request_end_turn(ctx)
check("idle_confirm=false skips end_confirm", ctx.mode ~= "end_confirm", tostring(ctx.mode))

print(string.format("ROTTK-1 UX_SETTINGS_SAVE tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
