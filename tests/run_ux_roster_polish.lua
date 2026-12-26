-- tests/run_ux_roster_polish.lua — UX_ROSTER_POLISH best-fit recommendation & shortcut guide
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

local ctx = input.new_ctx({ engine = engine, skip_start = true, no_dialogue = true, seed = 70714 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

ctx.mode = "detail"
texts = {}
r:render(ctx)
local joined = table.concat(texts, " | ")
check("detail roster shows best-fit 추천 hint", joined:find("추천:", 1, true) ~= nil, joined)
check("detail roster shows inline shortcut hint", joined:find("Spc선택", 1, true) ~= nil)

print(string.format("ROTTK-1 UX_ROSTER_POLISH tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
