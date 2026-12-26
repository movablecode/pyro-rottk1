-- tests/run_ux_entry_flow.lua — UX_ENTRY_FLOW intro briefing (1/2 -> 2/2 -> dismiss) & turn-1 guided steps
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

local ctx = input.new_ctx({ engine = engine, skip_start = true, no_dialogue = true, seed = 70719 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

-- 1. Intro briefing 1/2 -> 2/2 -> dismiss
ctx.intro_step = 1
texts = {}
r:render(ctx)
local j1 = table.concat(texts, " | ")
check("intro screen 1/2 renders 출사표", j1:find("출사표", 1, true) ~= nil)

check("hit_intro_brief next", r:hit_intro_brief(ctx, 92 + 456 - 60, 92 + 268 - 28) == "next")
input.on_mouse(ctx, 92 + 456 - 60, 92 + 268 - 28, "left", true, r)
check("next advances intro 1 -> 2", ctx.intro_step == 2)

texts = {}
r:render(ctx)
local j2 = table.concat(texts, " | ")
check("intro screen 2/2 renders 첫 턴 안내", j2:find("첫 턴 안내", 1, true) ~= nil)

check("hit_intro_brief skip", r:hit_intro_brief(ctx, 92 + 50, 92 + 268 - 28) == "skip")
input.on_mouse(ctx, 92 + 50, 92 + 268 - 28, "left", true, r)
check("skip dismisses intro briefing", ctx.intro_step == 0)

-- 2. Turn-1 guided step 1 (idle officers remain) -> step 2 (all assigned)
texts = {}
r:render(ctx)
local g1 = table.concat(texts, " | ")
check("turn 1 shows guided step 1 when idle officers remain", g1:find("1단계:", 1, true) ~= nil, g1)

for _, c in ipairs(engine.state.faction_cities(ctx.st, ctx.st.player_faction)) do
  engine.assignments.auto_assign_faction(ctx.st, ctx.st.player_faction, { city_id = c.id })
end
texts = {}
r:render(ctx)
local g2 = table.concat(texts, " | ")
check("turn 1 advances to guided step 2 when zero idle officers", g2:find("2단계:", 1, true) ~= nil, g2)

print(string.format("ROTTK-1 UX_ENTRY_FLOW tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
