-- tests/run_c20_chains_keyboard_mouse_sync.lua — C20 Chains Tab Scroll Cap & Click Index Sync
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
local event_chains = require("engine.event_chains")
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

local noop = function() end
local mock_g = {
  clear = noop, fill = noop, fill_rect = noop, rect = noop, line = noop,
  circle = noop, fill_circle = noop, clip = noop, sprite = noop, tiles = noop,
  text = function() return 10 end, text_width = function() return 10 end,
  alpha = noop, blend = noop, present = noop, key_mode = function() return false end,
  load_sprite = function() return nil, "mock" end, free_sprite = noop,
}

local st = engine.new({ seed = 320, player_faction = "wei" })
local cat = event_chains.catalog()
local r = render.new({ game = mock_g, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = st
ctx.mode = "family_screen"
ctx.family_tab = "chains"
ctx.family_idx = 1

-- 1. ArrowDown scrolls all the way to 12 (not capped at 9)
for _ = 1, 15 do input.on_key(ctx, "ArrowDown") end
check("ArrowDown reaches #catalog (12)", ctx.family_idx == #cat, tostring(ctx.family_idx))

-- 2. Scrolled click maps visible row 3 -> absolute chain 9 (when family_idx == 12 -> first == 7)
local k, v = r:hit_family_screen(ctx, 120, 44 + 100 + 2 * 26 + 10)
check("scrolled click on visible row 3 returns abs index 9", k == "row" and v == 9, tostring(k) .. "," .. tostring(v))

-- 3. Enter starts chain 12
input.on_key(ctx, "Enter")
local act = event_chains.active(st)
check("Enter starts selected chain 12", #act == 1 and act[1].chain_id == cat[12].id, act[1] and act[1].chain_id or "none")

print(string.format("ROTTK-1 C20 chains keyboard/mouse sync tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
