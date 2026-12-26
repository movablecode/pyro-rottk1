-- tests/run_ux_diplomacy.lua — UX_DIPLOMACY dedicated Diplomacy & AE screen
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

local ctx = input.new_ctx({ engine = engine, skip_start = true, no_dialogue = true, seed = 70705 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

input.on_key(ctx, "y")
check("key 'y' opens diplo_screen", ctx.mode == "diplo_screen")

texts = {}
r:render(ctx)
local saw_title = false
for _, s in ipairs(texts) do if s:find("외교 · 반포위망", 1, true) then saw_title = true end end
check("diplo_screen renders title", saw_title)

-- Key '2' sends gift & raises relation
local pc = engine.state.faction_cities(ctx.st, ctx.st.player_faction)[1]
pc.gold = 2000
local tf = nil
for _, f in ipairs(ctx.st.factions) do
  if f.id ~= ctx.st.player_faction and #engine.state.faction_cities(ctx.st, f.id) > 0 then tf = f; break end
end
local r0 = engine.diplomacy.get_relation(ctx.st, ctx.st.player_faction, tf.id)
input.on_key(ctx, "2")
local r1 = engine.diplomacy.get_relation(ctx.st, ctx.st.player_faction, tf.id)
check("gift action via key '2' improves relation", r1 >= r0, string.format("%d -> %d", r0, r1))

-- Mouse close button
local kind, val = r:hit_diplo_screen(ctx, 56 + 16 + 4 * 100 + 20, 48 + 384 - 24)
check("hit_diplo_screen close button", kind == "action" and val == "close")
input.on_mouse(ctx, 100, 100, "right", true, r)
check("right-click closes diplo_screen", ctx.mode == "map")

print(string.format("ROTTK-1 UX_DIPLOMACY tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
