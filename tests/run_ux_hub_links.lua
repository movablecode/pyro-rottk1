-- tests/run_ux_hub_links.lua — UX_HUB_LINKS Hub tab links + wheel scrolling on all modals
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

local ctx = input.new_ctx({ engine = engine, skip_start = true, no_dialogue = true, seed = 70709 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

local links = {
  { "1", "detail" },
  { "2", "diplo_screen" },
  { "3", "war_screen" },
  { "4", "estates_screen" },
  { "5", "missions_screen" },
}
for _, pair in ipairs(links) do
  ctx.mode = "hub"
  input.on_key(ctx, pair[1])
  input.on_key(ctx, "Enter")
  check("hub tab " .. pair[1] .. " Enter opens " .. pair[2], ctx.mode == pair[2], tostring(ctx.mode))
end

-- Hub shortcut 'z' opens inst_screen, 'j' opens notif_feed, 'o' opens settings
ctx.mode = "hub"
input.on_key(ctx, "z")
check("hub 'z' opens inst_screen", ctx.mode == "inst_screen")
ctx.mode = "hub"
input.on_key(ctx, "j")
check("hub 'j' opens notif_feed", ctx.mode == "notif_feed")
ctx.mode = "hub"
input.on_key(ctx, "o")
check("hub 'o' opens settings", ctx.mode == "settings")

-- Wheel scrolling on hub switches tabs
ctx.mode = "hub"; ctx.hub_tab = "domestic"
input.on_mouse(ctx, 200, 200, "wheel_down", true, r)
check("wheel_down on hub moves to diplomacy tab", ctx.hub_tab == "diplomacy", tostring(ctx.hub_tab))

-- Wheel scrolling on war_screen / diplo_screen / estates_screen / missions_screen / inst_screen
for _, m in ipairs({ "war_screen", "diplo_screen", "estates_screen", "missions_screen", "inst_screen" }) do
  ctx.mode = m
  local ok = input.on_mouse(ctx, 200, 200, "wheel_down", true, r)
  check("wheel_down handled on " .. m, ok == true)
end

print(string.format("ROTTK-1 UX_HUB_LINKS tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
