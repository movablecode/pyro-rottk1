-- tests/run_p34_hud_stats.lua — P34 Live Campaign Stats in Chronicle Log UI
package.path = "./?/init.lua;./?.lua;" .. package.path

local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then
    pass = pass + 1
  else
    fail = fail + 1
    io.stderr:write("FAIL: " .. name .. (detail and (" — " .. tostring(detail)) or "") .. "\n")
  end
end

local engine = require("engine")
local input = require("src.input")
local render = require("src.render")
local pers = require("engine.personality")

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
    assert(x >= 0 and x < 640 and y >= 0 and y < 480, "out of bounds: " .. x .. "," .. y)
    texts[#texts + 1] = tostring(s)
    return #tostring(s) * 8
  end,
  text_width = function(s) return #tostring(s) * 8 end,
}

local function saw(sub)
  for _, t in ipairs(texts) do
    if t:find(sub, 1, true) then return true end
  end
  return false
end

local ctx = input.new_ctx({ engine = engine, skip_start = true, seed = 3434 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

local snap = {}
for i, g in ipairs(ctx.st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

input.on_key(ctx, "L", {}, true)
check("L opens log mode", ctx.mode == "log")

-- 1. Populated stats
ctx.st.stats = { battles = 110, captures = 44, player_captures = 7, losses = 2 }
texts = {}
r:render(ctx)
check("renders 전투 110", saw("전투 110"))
check("renders 점령 44", saw("점령 44"))
check("renders 아군 7", saw("아군 7"))

-- 2. Nil stats defaults safely to 0
ctx.st.stats = nil
texts = {}
r:render(ctx)
check("nil stats renders 전투 0 · 점령 0 (아군 0)", saw("전투 0 · 점령 0 (아군 0)"))

-- 3. Partial stats (missing player_captures) defaults safely to 0
ctx.st.stats = { battles = 12, captures = 3 }
texts = {}
r:render(ctx)
check("partial stats renders 전투 12 · 점령 3 (아군 0)", saw("전투 12 · 점령 3 (아군 0)"))

-- 4. Traits strictly immutable
local mutated = 0
for i, g in ipairs(ctx.st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P34 HUD stats tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
