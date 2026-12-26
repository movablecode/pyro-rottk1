-- tests/run_u1d_topbar.lua — U1d Persistent top bar & explicit turn-end button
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

local ctx = input.new_ctx({ engine = engine, skip_start = true, no_dialogue = true, seed = 40404 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

texts = {}
r:render(ctx)
local joined = table.concat(texts, " | ")
check("top bar shows idle officers count", joined:find("유휴", 1, true) ~= nil, joined)
check("top bar shows hub button", joined:find("허브", 1, true) ~= nil)
check("top bar shows turn-end button", joined:find("턴종료", 1, true) ~= nil)
check("top bar shows stability", joined:find("안", 1, true) ~= nil)

-- Click idle pill -> opens 장수일람 (detail)
check("hit_top_bar idle_roster", r:hit_top_bar(430, 15) == "idle_roster")
input.on_mouse(ctx, 430, 15, "left", true, r)
check("click idle pill opens detail roster", ctx.mode == "detail")
input.on_key(ctx, "Escape")

-- Click hub pill -> opens Action Hub
check("hit_top_bar hub", r:hit_top_bar(490, 15) == "hub")
input.on_mouse(ctx, 490, 15, "left", true, r)
check("click hub pill opens hub", ctx.mode == "hub")
input.on_key(ctx, "Escape")

-- Click turn-end pill -> prompts end_confirm when idle officers remain
check("hit_top_bar end_turn", r:hit_top_bar(545, 15) == "end_turn")
input.on_mouse(ctx, 545, 15, "left", true, r)
check("click turn-end pill opens end_confirm", ctx.mode == "end_confirm")

print(string.format("ROTTK-1 U1d top bar tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
