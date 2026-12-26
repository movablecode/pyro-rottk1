-- tests/run_ux_mouse_audit.lua — UX_MOUSE_AUDIT full-screen mouse audit across all screens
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
  text = function(x, y)
    assert(x >= 0 and x < 640 and y >= 0 and y < 480, "out of bounds: " .. tostring(x) .. "," .. tostring(y))
    return 16
  end,
  text_width = function(s) return #tostring(s) * 8 end,
}

local ctx = input.new_ctx({ engine = engine, skip_start = true, no_dialogue = true, seed = 70717 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

local modal_screens = {
  "detail", "hub", "briefing", "annual", "end_confirm",
  "war_screen", "diplo_screen", "estates_screen", "missions_screen",
  "inst_screen", "settings", "notif_feed",
  "log", "policy", "relations", "bio", "help",
}

-- Seed minimal state for briefing/annual/end_confirm
ctx.briefing = { year = 190, month = 2, delta_gold = 100, delta_food = 200, reports = {}, events = {}, ai_actions = 1, idle_count = 2 }
ctx.annual_report = { year = 191, prev_year = 190, cities = 2, troops = 5000, gold = 1000, food = 2000, idle_count = 1, war_exhaustion = 0, institutions_adopted = 0, notes = {} }
ctx.end_confirm_idle = 2

for _, mode in ipairs(modal_screens) do
  ctx.mode = mode
  local ok_r, err_r = pcall(function() r:render(ctx) end)
  check(mode .. " renders cleanly", ok_r, tostring(err_r))

  local ok_mv = pcall(function() input.on_mouse(ctx, 200, 150, "move", nil, r) end)
  check(mode .. " hover safe", ok_mv)

  local ok_wh = pcall(function() input.on_mouse(ctx, 200, 150, "wheel_down", true, r) end)
  check(mode .. " wheel safe", ok_wh)

  local ok_rc = input.on_mouse(ctx, 200, 150, "right", true, r)
  local expected_back = (mode == "annual") and "briefing" or "map"
  check(mode .. " right-click handled/back", ok_rc == true and ctx.mode == expected_back, tostring(ctx.mode))
end

-- Check war_anim click skips cleanly
ctx.war_anims = { { from_city_id = ctx.st.cities[1].id, to_city_id = ctx.st.cities[2].id, troops = 1000 } }
ctx.war_anim_idx = 1; ctx.war_anim_t = 0.2; ctx.war_next_mode = "briefing"; ctx.mode = "war_anim"
check("war_anim renders cleanly", pcall(function() r:render(ctx) end))
check("war_anim left-click skips to briefing", input.on_mouse(ctx, 200, 200, "left", true, r) and ctx.mode == "briefing")

print(string.format("ROTTK-1 UX_MOUSE_AUDIT tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
