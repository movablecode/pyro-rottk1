-- tests/run_c17_family_header_hitfix.lua — C17 Family Header Clan Summary & Chains Catalog Hit-Test Fix
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
local family = require("engine.family")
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

local st = engine.new({ seed = 317, player_faction = "wei" })
local wei = engine.state.get_faction(st, "wei")
wei.ruler_id = "g011"
local r = render.new({ game = mock_g, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = st
ctx.mode = "family_screen"
ctx.family_tab = "chains"

-- 1. Header shows 일족 & 기혼 counts
check("render chains tab succeeds", pcall(r.render, r, ctx))
local saw_hdr = false
for _, s in ipairs(texts) do
  if s:find("일족 ", 1, true) and s:find("기혼 ", 1, true) then saw_hdr = true; break end
end
check("family_screen header shows 일족 and 기혼", saw_hdr)

-- 2. Header shows 내전 when civil war active
family.attempt_usurp(st, "wei", "g012")
texts = {}
check("render with civil war succeeds", pcall(r.render, r, ctx))
local saw_cw = false
for _, s in ipairs(texts) do
  if s:find("내전 1", 1, true) then saw_cw = true; break end
end
check("family_screen header shows 내전 1", saw_cw)

-- 3. Chains catalog row hit-test matches y + 100 offset
local k_hdr, v_hdr = r:hit_family_screen(ctx, 120, 44 + 80)
check("header line above catalog does not hit row 1", k_hdr == nil, tostring(k_hdr) .. "," .. tostring(v_hdr))

local k1, v1 = r:hit_family_screen(ctx, 120, 44 + 110)
check("catalog row 1 hit at y+110", k1 == "row" and v1 == 1, tostring(k1) .. "," .. tostring(v1))

local k2, v2 = r:hit_family_screen(ctx, 120, 44 + 136)
check("catalog row 2 hit at y+136", k2 == "row" and v2 == 2, tostring(k2) .. "," .. tostring(v2))

ctx.mouse_x = 120; ctx.mouse_y = 44 + 136
check("hover render on catalog row 2 succeeds", pcall(r.render, r, ctx))
input.on_mouse(ctx, 120, 44 + 136, "left", true, r)
check("clicking catalog row 2 sets family_idx == 2", ctx.family_idx == 2, tostring(ctx.family_idx))

print(string.format("ROTTK-1 C17 family header & chains hitfix tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
