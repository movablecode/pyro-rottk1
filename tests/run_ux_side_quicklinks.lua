-- tests/run_ux_side_quicklinks.lua — UX_SIDE_QUICKLINKS clickable EU4 shortcuts & victory tracker
package.path = "./?/init.lua;./?.lua;" .. package.path

local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then pass = pass + 1
  else fail = fail + 1; io.stderr:write("FAIL: " .. name .. (detail and (" — " .. tostring(detail)) or "") .. "\n") end
end

local engine = require("engine")
local input = require("src.input")
local render = require("src.render")

local texts = {}
local noop = function() end
local mock_game = {
  key_mode = function() return false end,
  clear = noop, pixel = noop, fill = noop, fill_rect = noop,
  rect = noop, line = noop, circle = noop, fill_circle = noop,
  clip = noop, blend = noop, alpha = noop, present = noop,
  load_sprite = function() return 1, 64, 64 end,
  free_sprite = noop, sprite = noop,
  tilemap = function() return 1 end, tiles = noop,
  text = function(x, y, s)
    assert(x >= 0 and x < 640 and y >= 0 and y < 480, "out of bounds: " .. tostring(x) .. "," .. tostring(y))
    texts[#texts + 1] = tostring(s)
    return #tostring(s) * 8
  end,
  text_width = function(s) return #tostring(s) * 8 end,
}

local ctx = input.new_ctx({ engine = engine, skip_start = true, no_dialogue = true, seed = 70723 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

texts = {}
r:render(ctx)
local joined = table.concat(texts, " | ")
check("side panel shows 통일 tracker", joined:find("통일", 1, true) ~= nil)
check("side panel shows 점수", joined:find("점", 1, true) ~= nil)

local checks = {
  { 470, "diplo",    "diplo_screen" },
  { 512, "war",      "war_screen" },
  { 554, "estates",  "estates_screen" },
  { 596, "missions", "missions_screen" },
}
for _, ch in ipairs(checks) do
  ctx.mode = "map"
  check("hit_side_quicklink " .. ch[2], r:hit_side_quicklink(ch[1], 280) == ch[2])
  input.on_mouse(ctx, ch[1], 280, "left", true, r)
  check("click " .. ch[2] .. " opens " .. ch[3], ctx.mode == ch[3], tostring(ctx.mode))
end

print(string.format("ROTTK-1 UX_SIDE_QUICKLINKS tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
