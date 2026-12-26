-- tests/run_ux_war_peace.lua — UX_WAR_PEACE dedicated War & Peace negotiation screen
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

local ctx = input.new_ctx({ engine = engine, skip_start = true, no_dialogue = true, seed = 70704 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

input.on_key(ctx, "v")
check("key 'v' opens war_screen", ctx.mode == "war_screen")

texts = {}
r:render(ctx)
local saw_title = false
for _, s in ipairs(texts) do if s:find("전쟁 · 강화 협상", 1, true) then saw_title = true end end
check("war_screen renders title", saw_title)

-- Key '1' declares war
input.on_key(ctx, "1")
local target_f = nil
for _, f in ipairs(ctx.st.factions) do
  if f.id ~= ctx.st.player_faction and #engine.state.faction_cities(ctx.st, f.id) > 0 then
    target_f = f; break
  end
end
check("war declared via key '1'", target_f ~= nil and engine.war.get(ctx.st, ctx.st.player_faction, target_f.id) ~= nil)

-- Key '2' negotiates white peace
input.on_key(ctx, "2")
local w_after = engine.war.get(ctx.st, ctx.st.player_faction, target_f.id)
check("white peace negotiated via key '2'", (w_after == nil or w_after.active == false) and engine.war.in_truce(ctx.st, ctx.st.player_faction, target_f.id) == true)

-- Right-click closes war_screen
input.on_mouse(ctx, 100, 100, "right", true, r)
check("right-click closes war_screen", ctx.mode == "map")

print(string.format("ROTTK-1 UX_WAR_PEACE tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
