-- tests/run_c21_heirs_ambition_scroll.lua — C21 Heirs & Ambition Tabs Sliding Scroll Window & Click Sync
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
local family = require("engine.family")
local ambition = require("engine.ambition")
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

local st = engine.new({ seed = 321, player_faction = "wei" })
local r = render.new({ game = mock_g, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = st
ctx.mode = "family_screen"

-- 1. Heirs tab scrolling beyond 9
ctx.family_tab = "heirs"
ctx.family_idx = 1
local hlist = family.heirs(st, "wei")
check("wei has > 9 heirs", #hlist > 9, tostring(#hlist))
for _ = 1, 12 do input.on_key(ctx, "ArrowDown") end
check("heirs ArrowDown reaches 13 (past 9)", ctx.family_idx == math.min(13, #hlist), tostring(ctx.family_idx))
local first_h = math.max(1, math.min(ctx.family_idx - 8, math.max(1, #hlist - 8)))
local kh, vh = r:hit_family_screen(ctx, 120, 44 + 72 + 2 * 26 + 10)
check("heirs scrolled click maps visible row 3 -> first+2", kh == "row" and vh == (first_h + 2), tostring(kh) .. "," .. tostring(vh))
check("heirs scrolled render succeeds", pcall(r.render, r, ctx))

-- 2. Ambition tab scrolling beyond 9
ctx.family_tab = "ambition"
ctx.family_idx = 1
local alist = ambition.at_risk(st, "wei", 0)
check("wei has > 9 officers in ambition", #alist > 9, tostring(#alist))
for _ = 1, 12 do input.on_key(ctx, "ArrowDown") end
check("ambition ArrowDown reaches 13 (past 9)", ctx.family_idx == math.min(13, #alist), tostring(ctx.family_idx))
local first_a = math.max(1, math.min(ctx.family_idx - 8, math.max(1, #alist - 8)))
local ka, va = r:hit_family_screen(ctx, 120, 44 + 72 + 2 * 26 + 10)
check("ambition scrolled click maps visible row 3 -> first+2", ka == "row" and va == (first_a + 2), tostring(ka) .. "," .. tostring(va))
check("ambition scrolled render succeeds", pcall(r.render, r, ctx))

print(string.format("ROTTK-1 C21 heirs & ambition scroll tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
