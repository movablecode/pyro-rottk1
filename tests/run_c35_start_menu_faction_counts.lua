-- tests/run_c35_start_menu_faction_counts.lua — C35 Start Menu Dynamic Scene Count & Faction Roster Breakdown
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

local texts = {}
local noop = function() end
local mock_g = {
  clear = noop, fill = noop, fill_rect = noop, rect = noop, line = noop,
  circle = noop, fill_circle = noop, clip = noop, sprite = noop, tiles = noop,
  text = function(_, _, s) if s then texts[#texts + 1] = tostring(s) end return 10 end,
  text_width = function() return 10 end,
  alpha = noop, blend = noop, present = noop, key_mode = function() return false end,
  load_sprite = function() return nil, "mock" end, free_sprite = noop,
}

local r = render.new({ game = mock_g, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.mode = "start"

-- 1. Main menu shows 130선 (not stale 100선)
texts = {}; ctx.start_step = "menu"
check("render start menu succeeds", pcall(r.render, r, ctx))
local saw_130, saw_100 = false, false
for _, s in ipairs(texts) do
  if s:find("130선", 1, true) then saw_130 = true end
  if s:find("100선", 1, true) then saw_100 = true end
end
check("start menu shows dynamic 130선", saw_130)
check("start menu no longer shows stale 100선", not saw_100)

-- 2. Faction select shows 인물 N명 (무장 M · 궁정 C)
texts = {}; ctx.start_step = "faction"; ctx.start_faction = 1
check("render faction select succeeds", pcall(r.render, r, ctx))
local saw_roster = false
for _, s in ipairs(texts) do
  if s:match("^인물 %d+명 %(무장 %d+ · 궁정 %d+%)$") then saw_roster = true; break end
end
check("faction select displays officer/court breakdown", saw_roster)

print(string.format("ROTTK-1 C35 start menu & faction count tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
