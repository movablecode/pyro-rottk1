-- tests/run_u1e_territory.lua — U1e Sangokushi II style Voronoi faction territory fill + legend
package.path = "./?/init.lua;./?.lua;" .. package.path

local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then pass = pass + 1
  else fail = fail + 1; io.stderr:write("FAIL: " .. name .. (detail and (" — " .. tostring(detail)) or "") .. "\n") end
end

local engine = require("engine")
local input = require("src.input")
local render = require("src.render")

local alphas, texts = {}, {}
local noop = function() end
local mock_game = {
  key_mode = function() return false end,
  clear = noop, pixel = noop, fill = noop, fill_rect = noop,
  rect = noop, line = noop, circle = noop, fill_circle = noop,
  clip = noop, blend = noop, present = noop,
  alpha = function(a) alphas[#alphas + 1] = a end,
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

local ctx = input.new_ctx({ engine = engine, skip_start = true, no_dialogue = true, seed = 50505 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

-- 1. Voronoi grid covers MAP_RECT cleanly
local g1 = r:compute_territory_grid(ctx.st, 8)
check("grid covers MAP_RECT", g1.cols == math.ceil(432 / 8) and g1.rows == math.ceil(352 / 8))

local seen_factions = {}
for row = 1, g1.rows do
  for col = 1, g1.cols do
    local fid = g1.cells[row][col].faction_id
    if fid then seen_factions[fid] = (seen_factions[fid] or 0) + 1 end
  end
end
check("player faction owns territory cells", (seen_factions[ctx.st.player_faction] or 0) > 0)

-- 2. Rendering uses strong faction-color tint (0.55..0.72) with terrain visible as texture and restores 1.0
alphas, texts = {}, {}
r:render(ctx)
local saw_strong_player, saw_strong_other = false, false
for _, a in ipairs(alphas) do
  if a >= 0.65 and a <= 0.72 then saw_strong_player = true end
  if a >= 0.55 and a < 0.65 then saw_strong_other = true end
end
check("territory overlay uses strong player & faction tints (0.56/0.68)", saw_strong_player and saw_strong_other)
check("alpha restored to 1.0 after render", alphas[#alphas] == 1.0)

-- 3. Faction legend rendered on screen
local pf = engine.state.get_faction(ctx.st, ctx.st.player_faction)
local saw_legend = false
for _, s in ipairs(texts) do
  if pf and s:find(pf.name:sub(1, 3), 1, true) then saw_legend = true end
end
check("faction legend shows player faction", saw_legend)

-- 4. Recomputes ownership immediately when a city changes hands
local old_sig = r._territory_cache and r._territory_cache.sig
local target_city = nil
for _, c in ipairs(ctx.st.cities) do
  if c.faction_id ~= ctx.st.player_faction then target_city = c; break end
end
assert(target_city ~= nil)
target_city.faction_id = ctx.st.player_faction
r:render(ctx)
local new_sig = r._territory_cache and r._territory_cache.sig
check("territory cache recomputes when city changes hands", new_sig ~= nil and new_sig ~= old_sig)

print(string.format("ROTTK-1 U1e territory fill tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
