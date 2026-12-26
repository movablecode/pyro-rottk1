-- tests/run_ux_scenario_summary.lua — UX_SCENARIO_SUMMARY scenario select guidance & era count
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

local ctx = input.new_ctx({ engine = engine, skip_start = false, no_dialogue = true, seed = 70725 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

ctx.mode = "start"
ctx.start_step = "scenario"
texts = {}
r:render(ctx)
local joined = table.concat(texts, " | ")
check("scenario select shows era count", joined:find("개 시대", 1, true) ~= nil, joined)
check("scenario select shows navigation guide", joined:find("세력 선택", 1, true) ~= nil and joined:find("우클릭", 1, true) ~= nil)

print(string.format("ROTTK-1 UX_SCENARIO_SUMMARY tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
