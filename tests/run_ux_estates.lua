-- tests/run_ux_estates.lua — UX_ESTATES Estates / Court Factions screen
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

local ctx = input.new_ctx({ engine = engine, skip_start = true, no_dialogue = true, seed = 70706 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

input.on_key(ctx, "e")
check("key 'e' opens estates_screen", ctx.mode == "estates_screen")

texts = {}
r:render(ctx)
local saw_title = false
for _, s in ipairs(texts) do if s:find("조정 파벌", 1, true) then saw_title = true end end
check("estates_screen renders title", saw_title)

-- Key '3' favors estate & increases loyalty
local list0 = engine.estates.list(ctx.st, ctx.st.player_faction)
local l0 = list0[1].loyalty
input.on_key(ctx, "3")
local list1 = engine.estates.list(ctx.st, ctx.st.player_faction)
check("favor action raises estate loyalty", list1[1].loyalty > l0, string.format("%s -> %s", tostring(l0), tostring(list1[1].loyalty)))

-- Right-click closes
input.on_mouse(ctx, 100, 100, "right", true, r)
check("right-click closes estates_screen", ctx.mode == "map")

print(string.format("ROTTK-1 UX_ESTATES tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
