-- tests/run_ux_notif_feed.lua — UX_NOTIF_FEED notification history feed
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

local ctx = input.new_ctx({ engine = engine, skip_start = true, no_dialogue = true, seed = 70715 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

ctx.st.logs = { "[성도] 농업 대성공 +6", "[허창] 낙양 공격 함락!", "[자율] 상업 성공 +4" }
input.on_key(ctx, "j")
check("key 'j' opens notif_feed", ctx.mode == "notif_feed")

texts = {}
r:render(ctx)
local joined = table.concat(texts, " | ")
check("notif_feed renders header", joined:find("알림 · 사건 기록 피드", 1, true) ~= nil)
check("notif_feed renders recent logs", joined:find("함락!", 1, true) ~= nil)

input.on_mouse(ctx, 100, 100, "wheel_up", true, r)
check("wheel_up handled on notif_feed", ctx.mode == "notif_feed")
input.on_mouse(ctx, 100, 100, "right", true, r)
check("right-click closes notif_feed", ctx.mode == "map")

print(string.format("ROTTK-1 UX_NOTIF_FEED tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
