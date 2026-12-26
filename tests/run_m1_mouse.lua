-- tests/run_m1_mouse.lua — Full mouse system tests (M1): hover, left-click, right-click back, wheel scroll
package.path = "./?.lua;./?/init.lua;" .. package.path

local pass, fail = 0, 0
local function check(cond, name)
  if cond then
    pass = pass + 1
  else
    fail = fail + 1
    io.stderr:write("FAIL: " .. tostring(name) .. "\n")
  end
end

local engine = require("engine")
local input = require("src.input")
local render = require("src.render")

local function make_mock_g()
  local g
  g = {
    clear = function() end,
    fill = function() end,
    rect = function() end,
    line = function() end,
    circle = function() end,
    fill_circle = function() end,
    clip = function() end,
    blend = function() end,
    alpha = function() end,
    present = function() end,
    sprite = function() end,
    tiles = function() end,
    text = function() end,
    key_mode = function() return false end,
  }
  return g
end

local g = make_mock_g()
local r = render.new({ game = g, engine = engine, asset_root = "." })

-- 1. Start menu hover + left-click -> scenario -> right-click back
local ctx = input.new_ctx({ engine = engine })
check(ctx.mode == "start" and ctx.start_step == "menu", "starts on menu")
input.on_mouse(ctx, 220, 170, "move", nil, r)
check(ctx.hover_start_idx == 1, "hover highlights start menu item 1")
input.on_mouse(ctx, 220, 224, "move", nil, r)
check(ctx.hover_start_idx == 2, "hover highlights start menu item 2")
input.on_mouse(ctx, 220, 170, "left", true, r)
check(ctx.start_step == "scenario", "left-click item 1 enters scenario select")
input.on_mouse(ctx, 100, 100, "right", true, r)
check(ctx.start_step == "menu", "right-click returns from scenario to menu")

-- Click LOAD GAME -> right-click back
input.on_mouse(ctx, 220, 224, "left", true, r)
check(ctx.mode == "load", "left-click item 2 enters load screen")
input.on_mouse(ctx, 200, 140, "move", nil, r)
check(ctx.hover_slot_idx == 1, "hover highlights load slot 1")
input.on_mouse(ctx, 100, 100, "right", true, r)
check(ctx.mode == "start" and ctx.start_step == "menu", "right-click exits load to menu")

-- Wheel scrolls start menu
ctx.title_idx = 1
input.on_mouse(ctx, 220, 200, "wheel_down", true, r)
check(ctx.title_idx == 2, "wheel_down advances start menu")
input.on_mouse(ctx, 220, 200, "wheel_up", true, r)
check(ctx.title_idx == 1, "wheel_up moves start menu back")

-- 2. Map mode: hover button, click button, click cmd bar, wheel cycles cities, right-click cancels
local mctx = input.new_ctx({ engine = engine, skip_start = true })
local b1 = render.BUTTONS[1]
input.on_mouse(mctx, b1.x + 10, b1.y + 8, "move", nil, r)
check(mctx.hover_btn == b1.id, "hover highlights map command bar button")

-- Click bottom strip opens cmd mode; right-click cancels
input.on_mouse(mctx, 100, 434, "left", true, r)
check(mctx.mode == "cmd", "left-click bottom strip opens cmd mode")
input.on_mouse(mctx, 100, 434, "left", true, r)
check(mctx.mode == "cmd", "clicking inside cmd bar keeps focus")
input.on_mouse(mctx, 10, 10, "right", true, r)
check(mctx.mode == "map", "right-click cancels cmd mode")

-- Clicking outside cmd bar cancels cmd mode
input.on_mouse(mctx, 100, 434, "left", true, r)
check(mctx.mode == "cmd", "re-open cmd mode")
input.on_mouse(mctx, 100, 100, "left", true, r)
check(mctx.mode == "map", "clicking outside cmd bar closes cmd mode")

-- Click a player city selects it; hover detects city
local pcs = input.player_cities(mctx)
check(#pcs >= 1, "player has at least 1 city")
local cx, cy = r:city_pos(pcs[1])
input.on_mouse(mctx, cx, cy, "move", nil, r)
check(mctx.hover_city == pcs[1].id, "hover detects player city marker")
input.on_mouse(mctx, cx, cy, "left", true, r)
check(mctx.sel == 1, "left-click selects player city")

-- Adjacent enemy city click enters attack_select
local targets = input.attack_targets(mctx)
if #targets > 0 then
  local tx, ty = r:city_pos(targets[1])
  input.on_mouse(mctx, tx, ty, "left", true, r)
  check(mctx.mode == "attack_select", "left-click enemy city enters attack_select")
  input.on_mouse(mctx, 10, 10, "right", true, r)
  check(mctx.mode == "map", "right-click cancels attack_select back to map")
end

-- 3. Log tab click & wheel scroll + right-click back
mctx.mode = "log"
mctx.log_tab = 1
mctx.log_scroll = 0
input.on_mouse(mctx, 18 + 140 + 10, 70, "left", true, r)
check(mctx.log_tab == 2, "left-click switches log tab")
input.on_mouse(mctx, 200, 200, "wheel_down", true, r)
check(mctx.log_scroll == 1, "wheel_down scrolls log")
input.on_mouse(mctx, 200, 200, "wheel_up", true, r)
check(mctx.log_scroll == 0, "wheel_up scrolls log back")
input.on_mouse(mctx, 200, 200, "right", true, r)
check(mctx.mode == "map", "right-click exits log to map")

-- 4. Policy tab click & wheel + right-click back
mctx.mode = "policy"
mctx.policy_section = "policies"
input.on_mouse(mctx, 420, 250, "left", true, r)
check(mctx.policy_section == "ideas", "left-click switches policy tab to ideas")
input.on_mouse(mctx, 100, 405, "left", true, r)
check(mctx.policy_section == "policies", "left-click switches policy tab back")
input.on_mouse(mctx, 200, 200, "right", true, r)
check(mctx.mode == "map", "right-click exits policy to map")

-- 5. Dialogue click & right-click
mctx.mode = "dialogue"
input.on_mouse(mctx, 10, 10, "right", true, r)
check(mctx.mode == "map", "right-click exits dialogue safely")

-- 6. Hit-test helpers smoke checks
check(r:hit_list_row(100, 110, 50, 100, 200, 20, 5) == 1, "hit_list_row row 1")
check(r:hit_list_row(100, 145, 50, 100, 200, 20, 5) == 3, "hit_list_row row 3")
check(r:hit_list_row(100, 220, 50, 100, 200, 20, 5) == nil, "hit_list_row out of range")
check(r:hit_dialogue_choice(100, 345, 2) == 1, "hit_dialogue_choice 1")
check(r:hit_dialogue_choice(100, 375, 2) == 2, "hit_dialogue_choice 2")

-- 7. Rendering with hover active does not error
mctx.mode = "map"
mctx.hover_btn = "develop"
r:render(mctx)
check(true, "render with hover_btn succeeds")

print(string.format("ROTTK-1 M1 mouse system tests: %d passed, %d failed", pass, fail))
if fail > 0 then os.exit(1) end
