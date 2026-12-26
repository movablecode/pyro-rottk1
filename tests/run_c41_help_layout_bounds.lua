-- tests/run_c41_help_layout_bounds.lua — C41 Help View Bounds Audit (no overflow into footer)
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
local input = require("src.input")
local render = require("src.render")

local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then
    pass = pass + 1
  else
    fail = fail + 1
    print("FAIL: " .. name .. (detail and (" — " .. tostring(detail)) or ""))
  end
end

local draws = {}
local noop = function() end
local mock_g = {
  clear = noop, fill = noop, fill_rect = noop, rect = noop, line = noop,
  circle = noop, fill_circle = noop, clip = noop, sprite = noop, tiles = noop,
  text = function(x, y, s) if s then draws[#draws + 1] = { x = x, y = y, s = tostring(s) } end return 10 end,
  text_width = function() return 10 end,
  alpha = noop, blend = noop, present = noop, key_mode = function() return false end,
  load_sprite = function() return nil, "mock" end, free_sprite = noop,
}

local st = engine.new({ seed = 341, player_faction = "wei" })
local r = render.new({ game = mock_g, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = st
ctx.mode = "help"
check("render help view succeeds", pcall(r.render, r, ctx))

-- Both left (x<320) & right (x>=324) column texts must stay strictly above panel bottom y=414 (not overlapping footer y=422)
local overflow = nil
local max_left_y, max_right_y = 0, 0
for _, d in ipairs(draws) do
  if d.y >= 100 and d.y < 425 then
    if d.x >= 324 then
      if d.y > max_right_y then max_right_y = d.y end
      if d.y >= 400 then overflow = d end
    elseif d.x >= 12 and d.x < 316 then
      if d.y > max_left_y then max_left_y = d.y end
      if d.y >= 400 then overflow = d end
    end
  end
end
check("left column stays strictly inside panel (max y < 400)", max_left_y < 400, tostring(max_left_y))
check("right column stays strictly inside panel (max y < 400)", max_right_y < 400, tostring(max_right_y))
check("no text overflows into footer border", overflow == nil, overflow and (overflow.s .. "@" .. overflow.y) or "")

print(string.format("ROTTK-1 C41 help view layout bounds tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
