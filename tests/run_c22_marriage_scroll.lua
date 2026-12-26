-- tests/run_c22_marriage_scroll.lua — C22 Marriage Tab Sliding 5-Row Scroll Window & Click Sync
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
local marriage = require("engine.marriage")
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

local st = engine.new({ seed = 322, player_faction = "wei" })
local r = render.new({ game = mock_g, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = st
ctx.mode = "family_screen"
ctx.family_tab = "marriage"
ctx.marriage_scope = "other"
ctx.family_idx = 1

local cands = marriage.candidates(st, "wei", { gender = "F", other_factions = true })
check("other_factions has > 9 candidates", #cands > 9, tostring(#cands))

for _ = 1, 12 do input.on_key(ctx, "ArrowDown") end
check("marriage ArrowDown reaches 13 (past 9)", ctx.family_idx == math.min(13, #cands), tostring(ctx.family_idx))

local first = math.max(1, math.min(ctx.family_idx - 4, math.max(1, #cands - 4)))
local k, v = r:hit_family_screen(ctx, 120, 44 + 72 + 24 + 2 * 24 + 10)
check("marriage scrolled click maps visible row 3 -> first+2", k == "row" and v == (first + 2), tostring(k) .. "," .. tostring(v))
check("marriage scrolled render succeeds", pcall(r.render, r, ctx))

-- Toggle scope back to same
input.on_key(ctx, "3")
check("toggle back to same scope succeeds", ctx.marriage_scope == "same")
check("render same scope succeeds", pcall(r.render, r, ctx))

print(string.format("ROTTK-1 C22 marriage scroll & sync tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
