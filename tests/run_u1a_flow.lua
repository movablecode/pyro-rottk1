-- tests/run_u1a_flow.lua — U1a EU4-style flow: briefing + explicit turn-end confirm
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

local ctx = input.new_ctx({ engine = engine, skip_start = true, no_dialogue = true, seed = 10101 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

-- 1. Idle officers trigger end_confirm modal
local idle0 = input.count_idle_officers(ctx)
check("initially has idle officers", idle0 > 0, tostring(idle0))
input.on_key(ctx, "Space")
check("Space with idle officers enters end_confirm", ctx.mode == "end_confirm" and ctx.phase == "end_confirm")

texts = {}
r:render(ctx)
local saw_confirm = false
for _, s in ipairs(texts) do if s:find("턴 종료 확인", 1, true) then saw_confirm = true end end
check("end_confirm modal renders cleanly", saw_confirm)

-- 2. Cancel returns to map
input.on_key(ctx, "Escape")
check("Escape cancels end_confirm back to map", ctx.mode == "map" and ctx.phase == "action")

-- 3. 'R' from end_confirm opens 장수일람 (detail)
input.request_end_turn(ctx)
input.on_key(ctx, "r")
check("R from end_confirm opens detail roster", ctx.mode == "detail")
input.on_key(ctx, "Escape")

-- 4. Confirming turn-end runs settlement & enters briefing screen (skip war_anim if AI attacked)
input.request_end_turn(ctx)
input.on_mouse(ctx, 130 + 160, 148 + 168 - 28, "left", true, r)
if ctx.mode == "war_anim" then input.on_key(ctx, "Enter") end
check("mouse confirm enters briefing", ctx.mode == "briefing" and ctx.phase == "briefing" and ctx.briefing ~= nil)

texts = {}
r:render(ctx)
local saw_brief, saw_next = false, false
for _, s in ipairs(texts) do
  if s:find("결산 보고", 1, true) then saw_brief = true end
  if s:find("다음", 1, true) then saw_next = true end
end
check("briefing modal renders title and 다음 button", saw_brief and saw_next)

-- 5. Pressing Enter on briefing advances to action phase
input.on_key(ctx, "Enter")
check("Enter on briefing returns to map action phase", ctx.mode == "map" and ctx.phase == "action")

print(string.format("ROTTK-1 U1a flow tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
