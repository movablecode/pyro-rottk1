-- tests/run_c18_family_mouse_audit.lua — C18 Full 4-Tab Family Screen Mouse Hit-Test Audit
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
local family = require("engine.family")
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

local st = engine.new({ seed = 318, player_faction = "wei" })
local wei = engine.state.get_faction(st, "wei")
wei.ruler_id = "g011"
local r = render.new({ game = mock_g, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = st
ctx.mode = "family_screen"

-- 1. Heirs tab with active civil war: banner at y+72..92, row 1 at y+96..121, row 2 at y+122..147
ctx.family_tab = "heirs"
family.attempt_usurp(st, "wei", "g012")
local kb = r:hit_family_screen(ctx, 120, 44 + 80)
check("heirs civil war banner hit", kb == "pacify", tostring(kb))
local kh1, vh1 = r:hit_family_screen(ctx, 120, 44 + 106)
check("heirs row 1 shifted to y+96", kh1 == "row" and vh1 == 1, tostring(kh1) .. "," .. tostring(vh1))
local kh2, vh2 = r:hit_family_screen(ctx, 120, 44 + 132)
check("heirs row 2 shifted to y+122", kh2 == "row" and vh2 == 2, tostring(kh2) .. "," .. tostring(vh2))

-- 2. Marriage tab with 0 active marriages: header at y+72..95, cand 1 at y+96..119
ctx.family_tab = "marriage"
local km0_h = r:hit_family_screen(ctx, 120, 44 + 80)
check("marriage header does not hit candidate row", km0_h == nil, tostring(km0_h))
local km0_1, vm0_1 = r:hit_family_screen(ctx, 120, 44 + 106)
check("marriage cand 1 hit at y+96 (0 active)", km0_1 == "row" and vm0_1 == 1, tostring(km0_1) .. "," .. tostring(vm0_1))

-- 3. Marriage tab with 1 active marriage: header(24) + active(22) + divider(10) = +56 -> y+128
local mc = marriage.candidates(st, "wei", { same_faction = true, gender = "M" })
local fc = marriage.candidates(st, "wei", { same_faction = true, gender = "F" })
for _, m in ipairs(mc) do
  for _, f in ipairs(fc) do
    if marriage.can_marry(st, m.id, f.id) then
      marriage.propose(st, m.id, f.id, { force = true })
      break
    end
  end
  if #marriage.list(st, "wei") >= 1 then break end
end
check("marriage created for offset check", #marriage.list(st, "wei") == 1)
local km1_h = r:hit_family_screen(ctx, 120, 44 + 106)
check("marriage active row does not hit cand 1", km1_h == nil, tostring(km1_h))
local km1_1, vm1_1 = r:hit_family_screen(ctx, 120, 44 + 136)
check("marriage cand 1 hit at y+128 (1 active)", km1_1 == "row" and vm1_1 == 1, tostring(km1_1) .. "," .. tostring(vm1_1))
ctx.mouse_x = 120; ctx.mouse_y = 44 + 136
check("marriage hover render succeeds", pcall(r.render, r, ctx))

-- 4. Ambition tab row 1 at y+72..97
ctx.family_tab = "ambition"
local ka1, va1 = r:hit_family_screen(ctx, 120, 44 + 80)
check("ambition row 1 hit at y+72", ka1 == "row" and va1 == 1, tostring(ka1) .. "," .. tostring(va1))

print(string.format("ROTTK-1 C18 family 4-tab mouse audit tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
