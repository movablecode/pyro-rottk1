-- tests/run_p69_ui_alive.lua — P69 Dead-Officer Guards in state.lua / assignments.lua / render.lua (73rd Suite)
package.path = "./?/init.lua;./?.lua;" .. package.path

local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then
    pass = pass + 1
  else
    fail = fail + 1
    io.stderr:write("FAIL: " .. name .. (detail and (" — " .. tostring(detail)) or "") .. "\n")
  end
end

local engine = require("engine")
local state = engine.state
local asgs = engine.assignments
local input = require("src.input")
local render = require("src.render")
local pers = engine.personality

local ctx = input.new_ctx({ engine = engine, skip_start = true, seed = 6969, scenario = "s208" })
local st = ctx.st
local snap = {}
for i, g in ipairs(st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

local pc = state.faction_cities(st, st.player_faction)[1]
local dead_super = {
  id = "dead_super_p69",
  name = "고인명장",
  city_id = pc.id,
  faction_id = pc.faction_id,
  alive = false,
  loyalty = 99,
  stats = { war = 120, int = 120, pol = 120, ldr = 120, cha = 120 },
  traits = { social = 50, daring = 50, cold = 50, principle = 50, dominance = 50, suspicion = 50 },
}
st.generals[#st.generals + 1] = dead_super

-- 1. state.city_generals excludes dead officer
local cg = state.city_generals(st, pc.id, pc.faction_id)
local found_cg = false
for _, g in ipairs(cg) do
  if g.id == dead_super.id then found_cg = true; break end
end
check("state.city_generals excludes dead officer", found_cg == false)

-- 2. state.best_general excludes dead officer even with max stats (120)
for _, sk in ipairs({ "war", "int", "pol", "ldr", "cha" }) do
  local bg = state.best_general(st, pc.id, sk)
  check("state.best_general(" .. sk .. ") excludes dead officer",
    bg == nil or bg.id ~= dead_super.id, bg and bg.id or "nil")
end

-- 3. assignments.auto_assign_faction skips dead officer
if asgs and asgs.auto_assign_faction then
  asgs.auto_assign_faction(st, pc.faction_id, { city_id = pc.id })
  local alist = asgs.get_city_assignments and asgs.get_city_assignments(st, pc.id) or {}
  local found_a = false
  for _, a in ipairs(alist) do
    if a.general_id == dead_super.id or a.general_name == dead_super.name then
      found_a = true; break
    end
  end
  check("assignments.auto_assign_faction excludes dead officer", found_a == false)
end

-- 4. draw_detail_modal does NOT render dead officer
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
ctx.mode = "detail"
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })
r:render(ctx)
local saw_dead = false
for _, s in ipairs(texts) do
  if s:find("고인명장", 1, true) then saw_dead = true; break end
end
check("detail modal excludes dead officer", saw_dead == false)

-- 5. Traits strictly read-only
local mutated = 0
for i = 1, #snap do
  local g = st.generals[i]
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P69 UI & state alive audit tests (73rd suite): %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
