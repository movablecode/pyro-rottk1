-- tests/run_ux_battle.lua — UX_BATTLE clickable tactical battle controls
package.path = "./?/init.lua;./?.lua;" .. package.path

local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then pass = pass + 1
  else fail = fail + 1; io.stderr:write("FAIL: " .. name .. (detail and (" — " .. tostring(detail)) or "") .. "\n") end
end

local engine = require("engine")
local input = require("src.input")
local render = require("src.render")

local noop = function() end
local mock_game = {
  key_mode = function() return false end,
  clear = noop, pixel = noop, fill = noop, fill_rect = noop,
  rect = noop, line = noop, circle = noop, fill_circle = noop,
  clip = noop, blend = noop, alpha = noop, present = noop,
  load_sprite = function() return 1, 64, 64 end,
  free_sprite = noop, sprite = noop,
  tilemap = function() return 1 end, tiles = noop,
  text = function() return 16 end,
  text_width = function(s) return #tostring(s) * 8 end,
}

local r = render.new({ game = mock_game, engine = engine, asset_root = "." })
check("hit_battle_action detects next_unit", r:hit_battle_action(500, 315) == "next_unit")
check("hit_battle_action detects attack", r:hit_battle_action(500, 340) == "attack")
check("hit_battle_action detects end_turn", r:hit_battle_action(500, 365) == "end_turn")
check("hit_battle_action detects retreat", r:hit_battle_action(500, 390) == "retreat")
check("hit_battle_action returns nil outside panel", r:hit_battle_action(100, 100) == nil)

print(string.format("ROTTK-1 UX_BATTLE tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
