-- tests/run_c31_estates_missions_polish.lua — C31 Estates Mini-Bars, Warning Margin & Missions Chain Header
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

local texts, rects, fills = {}, {}, {}
local noop = function() end
local mock_g = {
  clear = noop, fill_rect = noop, line = noop,
  circle = noop, fill_circle = noop, clip = noop, sprite = noop, tiles = noop,
  fill = function(x, y, w, h) fills[#fills + 1] = { x = x, y = y, w = w, h = h } end,
  rect = function(x, y, w, h) rects[#rects + 1] = { x = x, y = y, w = w, h = h } end,
  text = function(x, y, s) if s then texts[#texts + 1] = { x = x, y = y, s = tostring(s) } end return 10 end,
  text_width = function() return 10 end,
  alpha = noop, blend = noop, present = noop, key_mode = function() return false end,
  load_sprite = function() return nil, "mock" end, free_sprite = noop,
}

local st = engine.new({ seed = 331, player_faction = "wei" })
local r = render.new({ game = mock_g, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = st

-- 1. Missions screen header displays 서사 K/12
texts = {}; ctx.mode = "missions_screen"
check("render missions_screen succeeds", pcall(r.render, r, ctx))
local saw_chain = false
for _, t in ipairs(texts) do
  if t.s:find("서사 0/12", 1, true) then saw_chain = true; break end
end
check("missions header shows 서사 0/12", saw_chain)

-- 2. Estates screen draws mini-bars (h==8, w==44) & keeps 위험! inside border
texts = {}; rects = {}; fills = {}; ctx.mode = "estates_screen"
-- Force low loyalty on first estate to trigger 위험!
if engine.estates and engine.estates.list then
  local el = engine.estates.list(st, "wei")
  if el and el[1] and st.estates and st.estates.wei and st.estates.wei[el[1].id] then
    st.estates.wei[el[1].id].loyalty = 20
  end
end
check("render estates_screen succeeds", pcall(r.render, r, ctx))
local bar_cnt = 0
for _, rc in ipairs(rects) do
  if rc.h == 8 and rc.w == 44 then bar_cnt = bar_cnt + 1 end
end
check("estates renders 8 mini-bar frames (2 per estate)", bar_cnt >= 8, tostring(bar_cnt))

local warn_x = nil
for _, t in ipairs(texts) do
  if t.s == "위험!" then warn_x = t.x; break end
end
check("estates 위험! positioned with safe right margin (<= 524)", warn_x == nil or warn_x <= 524, tostring(warn_x))

print(string.format("ROTTK-1 C31 estates & missions polish tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
