-- tests/run_u1c_annual.lua — U1c Annual settlement screen (January)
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

local ctx = input.new_ctx({ engine = engine, skip_start = true, no_dialogue = true, seed = 30303 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

ctx.st.month = 12
local prev_year = ctx.st.year
input.commit_end_turn(ctx)
if ctx.mode == "war_anim" then input.on_key(ctx, "Enter") end
check("Dec->Jan enters annual mode", ctx.mode == "annual" and ctx.phase == "annual")
check("annual_report populated with new year", ctx.annual_report ~= nil and ctx.annual_report.year == prev_year + 1)

texts = {}
r:render(ctx)
local saw_annual = false
for _, s in ipairs(texts) do
  if s:find("신년 결산", 1, true) then saw_annual = true end
end
check("annual modal renders 신년 결산 header", saw_annual)

input.on_key(ctx, "Enter")
check("Enter on annual advances to briefing", ctx.mode == "briefing" and ctx.phase == "briefing")
input.on_key(ctx, "Enter")
check("Enter on briefing returns to map action phase", ctx.mode == "map" and ctx.phase == "action")

print(string.format("ROTTK-1 U1c annual settlement tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
