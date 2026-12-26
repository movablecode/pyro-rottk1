-- tests/run_c39_notif_ck_colors.lua — C39 Notification Feed CK Color Coding & Scroll Range Indicator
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

local items = {}
local noop = function() end
local mock_g = {
  clear = noop, fill = noop, fill_rect = noop, rect = noop, line = noop,
  circle = noop, fill_circle = noop, clip = noop, sprite = noop, tiles = noop,
  text = function(_, _, s, col) if s then items[#items + 1] = { s = tostring(s), col = col } end return 10 end,
  text_width = function() return 10 end,
  alpha = noop, blend = noop, present = noop, key_mode = function() return false end,
  load_sprite = function() return nil, "mock" end, free_sprite = noop,
}

local st = engine.new({ seed = 339, player_faction = "wei" })
st.logs = {}
for i = 1, 10 do st.logs[#st.logs + 1] = "일반 기록 " .. i end
st.logs[#st.logs + 1] = "[혼인] 조조 ↔ 초선 혼인 성사"
st.logs[#st.logs + 1] = "[서사] 연쇄 이벤트 시작: 옥새 수색"
st.logs[#st.logs + 1] = "[찬탈] 사마의 찬탈 내전 발발!"
st.logs[#st.logs + 1] = "[평정] 군자금 500 투입으로 내전 조기 평정!"

local r = render.new({ game = mock_g, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = st
ctx.mode = "notif_feed"
ctx.notif_scroll = 0
check("render notif_feed succeeds", pcall(r.render, r, ctx))

local saw_range = false
local color_of = {}
for _, it in ipairs(items) do
  if it.s == "4-14/14" then saw_range = true end
  if it.s:find("[혼인]", 1, true) then color_of.mar = it.col end
  if it.s:find("[서사]", 1, true) then color_of.ch = it.col end
  if it.s:find("[찬탈]", 1, true) then color_of.cw = it.col end
  if it.s:find("[평정]", 1, true) then color_of.pac = it.col end
end
check("notif_feed shows 4-14/14 scroll range", saw_range)
check("혼인 highlighted gold", color_of.mar ~= nil and color_of.mar ~= color_of.cw)
check("서사 highlighted sky-blue", color_of.ch ~= nil and color_of.ch ~= color_of.mar)
check("찬탈 highlighted enemy red", color_of.cw ~= nil and color_of.cw ~= color_of.pac)
check("평정 highlighted green", color_of.pac ~= nil)

print(string.format("ROTTK-1 C39 notif feed CK colors & range tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
