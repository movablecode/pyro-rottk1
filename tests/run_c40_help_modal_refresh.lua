-- tests/run_c40_help_modal_refresh.lua — C40 Help Modal Updated Shortcuts & Copy Check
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

local st = engine.new({ seed = 340, player_faction = "wei" })
local r = render.new({ game = mock_g, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = st
ctx.mode = "help"
check("render help modal succeeds", pcall(r.render, r, ctx))

local saw_card, saw_dyn, saw_scale, saw_hdr = false, false, false, false
for _, s in ipairs(texts) do
  if s:find("포상 200G", 1, true) then saw_card = true end
  if s:find("가문·혼인·야심·서사", 1, true) then saw_dyn = true end
  if s:find("1x/2x/3x", 1, true) then saw_scale = true end
  if s:find("도움말 / 조작 안내", 1, true) then saw_hdr = true end
end
check("help view documents C / F 포상 200G", saw_card)
check("help view documents T 가문·혼인·야심·서사", saw_dyn)
check("help view documents Ctrl+0/2/3 scaling", saw_scale)
check("help view renders header", saw_hdr)

print(string.format("ROTTK-1 C40 help modal refresh tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
