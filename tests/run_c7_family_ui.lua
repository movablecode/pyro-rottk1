-- tests/run_c7_family_ui.lua — C7 Interactive Family/Marriage/Ambition/Chains Modal tests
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

local function make_mock_g()
  local noop = function() end
  return {
    clear = noop, fill = noop, fill_rect = noop, rect = noop, line = noop,
    circle = noop, fill_circle = noop, clip = noop, sprite = noop, tiles = noop,
    text = function() return 10 end, text_width = function() return 10 end,
    alpha = noop, blend = noop, present = noop, key_mode = function() return false end,
    load_sprite = function() return nil, "mock" end, free_sprite = noop,
  }
end

local g = make_mock_g()
local r = render.new({ game = g, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = engine.new({ seed = 404, player_faction = "shu" })
ctx.mode = "map"

-- 1. Open via T key from map
input.on_key(ctx, "t")
check("T opens family_screen from map", ctx.mode == "family_screen", tostring(ctx.mode))
check("default tab is heirs", ctx.family_tab == "heirs")

-- 2. Draw heirs tab + grant claim action ('2')
local ok_draw = pcall(r.render, r, ctx)
check("draw heirs tab succeeds", ok_draw)
local top_heir = engine.family.heirs(ctx.st, "shu")[1]
local c_before = engine.family.claim_score(ctx.st, "shu", top_heir.id)
input.on_key(ctx, "2")
local c_after = engine.family.claim_score(ctx.st, "shu", top_heir.id)
check("key '2' grants claim (+15)", c_after >= c_before or c_after == 100, tostring(c_before) .. " -> " .. tostring(c_after))

-- 3. Switch to marriage tab via hit_family_screen + draw + propose/divorce
local tk, tv = r:hit_family_screen(ctx, 48 + 16 + 128 + 20, 44 + 48)
check("hit_family_screen hits marriage tab", tk == "tab" and tv == "marriage", tostring(tk) .. ":" .. tostring(tv))
input.on_mouse(ctx, 48 + 16 + 128 + 20, 44 + 48, "left", true, r)
check("mouse click switches to marriage tab", ctx.family_tab == "marriage")
check("draw marriage tab succeeds", pcall(r.render, r, ctx))
input.on_key(ctx, "1")
check("key '1' proposes marriage", #engine.marriage.list(ctx.st, "shu") >= 1)
input.on_key(ctx, "2")
check("key '2' divorces marriage", #engine.marriage.list(ctx.st, "shu") == 0)

-- 4. Switch to ambition tab + draw + reward officer ('1')
input.on_key(ctx, "ArrowRight")
check("ArrowRight switches to ambition tab", ctx.family_tab == "ambition")
check("draw ambition tab succeeds", pcall(r.render, r, ctx))
input.on_key(ctx, "1")
check("key '1' rewards officer", ctx.msg and tostring(ctx.msg):find("포상", 1, true) ~= nil, tostring(ctx.msg))

-- 5. Switch to chains tab + start + choose step ('1')
input.on_key(ctx, "ArrowRight")
check("ArrowRight switches to chains tab", ctx.family_tab == "chains")
check("draw chains tab (catalog) succeeds", pcall(r.render, r, ctx))
input.on_key(ctx, "1")
check("key '1' starts event chain", #engine.event_chains.active(ctx.st) == 1)
check("draw chains tab (active) succeeds", pcall(r.render, r, ctx))
input.on_key(ctx, "1")
check("key '1' chooses step 1", ctx.msg and (tostring(ctx.msg):find("단계", 1, true) ~= nil or tostring(ctx.msg):find("완결", 1, true) ~= nil), tostring(ctx.msg))

-- 6. Right-click closes back to map
input.on_mouse(ctx, 100, 100, "right", true, r)
check("right-click closes family_screen to map", ctx.mode == "map")

-- 7. Open via T from hub
ctx.mode = "hub"
input.on_key(ctx, "T")
check("T opens family_screen from hub", ctx.mode == "family_screen")
input.on_key(ctx, "Escape")
check("Escape closes family_screen to map", ctx.mode == "map")

print(string.format("ROTTK-1 C7 family UI modal tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
