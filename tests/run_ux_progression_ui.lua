-- tests/run_ux_progression_ui.lua — UX_PROGRESSION_UI goals, progress, next-action hints & number tooltips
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

local ctx = input.new_ctx({ engine = engine, skip_start = true, no_dialogue = true, seed = 70720 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

-- 1. Hub shows unification progress & score
ctx.mode = "hub"
texts = {}
r:render(ctx)
local jh = table.concat(texts, " | ")
check("hub shows 통일 진행 and 점수", jh:find("통일 진행:", 1, true) ~= nil and jh:find("점수", 1, true) ~= nil, jh)

-- 2. Briefing shows next-action recommendation
ctx.mode = "briefing"
ctx.briefing = { year = 190, month = 2, delta_gold = 100, delta_food = 200, reports = {}, events = {}, ai_actions = 1, idle_count = 3 }
texts = {}
r:render(ctx)
local jb = table.concat(texts, " | ")
check("briefing shows 다음 추천 hint", jb:find("다음 추천:", 1, true) ~= nil, jb)

-- 3. Top bar resource summary hover tooltip explains numbers
ctx.mode = "map"
input.on_mouse(ctx, 220, 12, "move", nil, r)
r:render(ctx)
check("resource summary tooltip explains 도/병/금/식/안",
  r._last_tooltip ~= nil and r._last_tooltip.title == "세력 자원 요약" and #r._last_tooltip.lines == 3)

print(string.format("ROTTK-1 UX_PROGRESSION_UI tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
