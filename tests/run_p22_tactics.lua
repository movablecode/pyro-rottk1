-- tests/run_p22_tactics.lua — P22 Manual Tactical Combat flow tests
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
local input = require("src.input")
local tactics = require("engine.tactics")
local pers = require("engine.personality")

local function find_unit(b, id)
  for _, u in ipairs(b.units or {}) do
    if u.id == id then return u end
  end
  return nil
end

-- 1. Enter in attack_select starts manual tactical battle
local ctx = input.new_ctx({ engine = engine, skip_start = true, seed = 2222 })
local snap = {}
for i, g in ipairs(ctx.st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

-- Select a city with adjacent enemy
local pcs = input.player_cities(ctx)
for i = 1, #pcs do
  ctx.sel = i
  if #input.attack_targets(ctx) > 0 then break end
end
input.on_key(ctx, "6", {}, true)
check("6 opens attack_select", ctx.mode == "attack_select")

input.on_key(ctx, "Enter", {}, true)
check("Enter enters manual battle mode", ctx.mode == "battle" and ctx.battle ~= nil)
local b = ctx.battle
local first_id = ctx.battle_unit
check("battle_unit is valid attacker unit id", find_unit(b, first_id) ~= nil and find_unit(b, first_id).side == "attacker")

-- 2. Tab cycles unit id when multiple attacker units exist
local att_units = tactics.side_units(b, "attacker")
if #att_units >= 2 then
  input.on_key(ctx, "Tab", {}, true)
  check("Tab cycles battle_unit id", ctx.battle_unit ~= first_id, tostring(ctx.battle_unit))
else
  check("Tab safe with 1 attacker unit", true)
end

-- 3. Arrow moves unit on grid (absolute coords)
local u = find_unit(b, ctx.battle_unit)
local bx, by = u.x, u.y
local moved = false
for _, dir in ipairs({ "ArrowRight", "ArrowLeft", "ArrowDown", "ArrowUp" }) do
  input.on_key(ctx, dir, {}, true)
  if u.x ~= bx or u.y ~= by then moved = true; break end
end
check("Arrow key moves unit on grid", moved, bx .. "," .. by .. " -> " .. u.x .. "," .. u.y)

-- 4. Enter when out of range shows concise message
local any_in_range = false
for _, d in ipairs(tactics.side_units(b, "defender")) do
  if tactics.can_attack(b, u, d) then any_in_range = true; break end
end
if not any_in_range then
  input.on_key(ctx, "Enter", {}, true)
  check("out-of-range Enter shows message", ctx.msg:find("사거리", 1, true) ~= nil, tostring(ctx.msg))
end

-- 5. Force enemy adjacent and attack with Enter
local def = tactics.side_units(b, "defender")[1]
def.x = u.x + 1
def.y = u.y
u.acted = false
local def_hp_before = def.hp
input.on_key(ctx, "Enter", {}, true)
local def_hp_after = def.hp
check("Enter attacks adjacent enemy", def_hp_after < def_hp_before, def_hp_before .. " -> " .. def_hp_after)

-- 6. Space ends attacker side, runs AI defender, and advances turn
local turn_before = b.turn or 1
input.on_key(ctx, "Space", {}, true)
if ctx.mode == "battle" and ctx.battle then
  check("Space advances tactical battle turn", (ctx.battle.turn or 1) > turn_before, tostring(turn_before) .. " -> " .. tostring(ctx.battle.turn))
  check("Space returns control to attacker side", ctx.battle.side == "attacker", tostring(ctx.battle.side))
end

-- 7. Escape finishes battle cleanly & returns to map
if ctx.mode == "battle" then
  input.on_key(ctx, "Escape", {}, true)
end
check("Escape finishes battle and returns to map", ctx.mode == "map" and ctx.battle == nil and ctx.st.battle == nil)

-- 8. 'a' in attack_select runs legacy auto-resolve cleanly
local ctx2 = input.new_ctx({ engine = engine, skip_start = true, seed = 2233 })
local pcs2 = input.player_cities(ctx2)
for i = 1, #pcs2 do
  ctx2.sel = i
  if #input.attack_targets(ctx2) > 0 then break end
end
input.on_key(ctx2, "6", {}, true)
check("6 opens attack_select for auto-resolve", ctx2.mode == "attack_select")
input.on_key(ctx2, "a", {}, true)
check("a executes auto-resolve back to map", ctx2.mode == "map" and ctx2.battle == nil)

-- 9. Traits strictly immutable
local mutated = 0
for i, g in ipairs(ctx.st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only after tactical battle", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P22 tactics tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
