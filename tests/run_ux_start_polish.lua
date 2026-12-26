-- tests/run_ux_start_polish.lua — UX_START_POLISH faction select summary & color swatches
package.path = "./?/init.lua;./?.lua;" .. package.path

local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then pass = pass + 1
  else fail = fail + 1; io.stderr:write("FAIL: " .. name .. (detail and (" — " .. tostring(detail)) or "") .. "\n") end
end

local engine = require("engine")
local input = require("src.input")
local render = require("src.render")

local texts, fills = {}, 0
local noop = function() end
local mock_game = {
  key_mode = function() return false end,
  clear = noop, pixel = noop,
  fill = function() fills = fills + 1 end,
  fill_rect = noop,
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

local ctx = input.new_ctx({ engine = engine, skip_start = false, no_dialogue = true, seed = 70722 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

ctx.mode = "start"
ctx.start_step = "faction"
texts, fills = {}, 0
r:render(ctx)
local joined = table.concat(texts, " | ")
check("faction select shows 군주 summary", joined:find("군주:", 1, true) ~= nil, joined)
check("faction select shows 난이도 summary", joined:find("난이도", 1, true) ~= nil)
check("faction select shows 출사표 start hint", joined:find("출사표", 1, true) ~= nil)
check("faction select renders color swatches", fills >= 4, tostring(fills))

print(string.format("ROTTK-1 UX_START_POLISH tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
