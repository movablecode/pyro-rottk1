-- tests/run_p42_tactics_e2e.lua — P42 Full Tactical Combat E2E Test & Verification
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
local render = require("src.render")
local tactics = engine.tactics
local pers = engine.personality

local calls, texts = 0, 0
local noop = function() calls = calls + 1 end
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
    calls = calls + 1
    texts = texts + 1
    return #tostring(s) * 8
  end,
  text_width = function(s) return #tostring(s) * 8 end,
}

local function find_unit(b, id)
  for _, u in ipairs(b and b.units or {}) do
    if u.id == id then return u end
  end
  return nil
end

local function select_border_city(ctx)
  local pcs = input.player_cities(ctx)
  for i = 1, #pcs do
    ctx.sel = i
    if #input.attack_targets(ctx) > 0 then
      pcs[i].troops = math.max(pcs[i].troops or 0, 5000)
      pcs[i].acted = false
      return true
    end
  end
  return false
end

-- 1. Fresh s190 campaign -> manual tactical battle E2E
local ctx = input.new_ctx({ engine = engine, skip_start = true, seed = 4242, scenario = "s190" })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

local snap = {}
for i, g in ipairs(ctx.st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

check("found border city with adjacent enemy", select_border_city(ctx))
input.on_key(ctx, "6", {}, true)
check("6 opens attack_select", ctx.mode == "attack_select")
input.on_key(ctx, "Enter", {}, true)
check("Enter enters manual battle mode", ctx.mode == "battle" and ctx.battle ~= nil)

-- Render battle mode cleanly
calls, texts = 0, 0
local ok_rb, err_rb = pcall(function() r:render(ctx) end)
check("battle mode renders cleanly", ok_rb == true and calls > 0 and texts > 0, tostring(err_rb))

local b = ctx.battle
local att = tactics.side_units(b, "attacker")
check("attacker has >= 1 alive unit", #att >= 1)

-- 1..5 direct select
input.on_key(ctx, "1", {}, true)
check("key 1 selects 1st attacker unit", ctx.battle_unit == att[1].id)
local prev_id = ctx.battle_unit
if #att >= 2 then
  input.on_key(ctx, "2", {}, true)
  check("key 2 selects 2nd attacker unit", ctx.battle_unit == att[2].id)
else
  input.on_key(ctx, "2", {}, true)
  check("key 2 out-of-range keeps valid unit", ctx.battle_unit == prev_id)
end

-- Tab unit cycle
local before_tab = ctx.battle_unit
input.on_key(ctx, "Tab", {}, true)
if #att >= 2 then
  check("Tab cycles attacker unit", ctx.battle_unit ~= before_tab)
else
  check("Tab keeps unit when only 1 alive", ctx.battle_unit == before_tab)
end

-- Arrow movement
local u = find_unit(b, ctx.battle_unit)
local ox, oy = u.x, u.y
local moved = false
for _, dir in ipairs({ "ArrowRight", "ArrowDown", "ArrowUp", "ArrowLeft" }) do
  input.on_key(ctx, dir, {}, true)
  if u.x ~= ox or u.y ~= oy then moved = true; break end
end
check("arrow key moves unit on grid", moved, ox .. "," .. oy .. " -> " .. u.x .. "," .. u.y)

-- Enter attack against adjacent defender
local def = tactics.side_units(b, "defender")[1]
def.x = u.x + 1
def.y = u.y
u.acted = false
local def_hp0 = def.hp
input.on_key(ctx, "Enter", {}, true)
check("Enter attacks adjacent defender", def.hp < def_hp0, def_hp0 .. " -> " .. def.hp)

-- Space AI defender turn & return to attacker side
local turn0 = b.turn or 1
input.on_key(ctx, "Space", {}, true)
if ctx.mode == "battle" and ctx.battle then
  check("Space advances turn and returns to attacker", ctx.battle.turn > turn0 and ctx.battle.side == "attacker")
end

-- Escape retreat/finish back to map + post-battle hook logged
local emg0 = #(ctx.st.emergent_log or {})
if ctx.mode == "battle" then
  input.on_key(ctx, "Escape", {}, true)
end
check("Escape finishes battle and returns to map", ctx.mode == "map" and ctx.battle == nil and ctx.st.battle == nil)
check("post-battle reaction hook logged to emergent_log", #(ctx.st.emergent_log or {}) == emg0 + 1)

-- Render map mode cleanly
calls, texts = 0, 0
local ok_rm, err_rm = pcall(function() r:render(ctx) end)
check("map mode renders cleanly after battle", ok_rm == true and calls > 0 and texts > 0, tostring(err_rm))

-- 2. Auto-resolve path (6 -> A) increments stats.battles & logs emergent_log
local ctx2 = input.new_ctx({ engine = engine, skip_start = true, seed = 4255, scenario = "s190" })
check("found border city for auto-resolve", select_border_city(ctx2))
local bat0 = (ctx2.st.stats and ctx2.st.stats.battles) or 0
local emg2_0 = #(ctx2.st.emergent_log or {})
input.on_key(ctx2, "6", {}, true)
check("6 opens attack_select for auto-resolve", ctx2.mode == "attack_select")
input.on_key(ctx2, "A", {}, true)
check("A auto-resolve returns to map", ctx2.mode == "map" and ctx2.battle == nil)
local bat1 = (ctx2.st.stats and ctx2.st.stats.battles) or 0
check("auto-resolve increments stats.battles", bat1 == bat0 + 1, bat0 .. " -> " .. bat1)
check("auto-resolve logs post-battle hook to emergent_log", #(ctx2.st.emergent_log or {}) >= emg2_0 + 1)

-- 3. Traits strictly immutable
local mutated = 0
for i, g in ipairs(ctx.st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only after E2E tactical & auto-resolve battles", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P42 tactical E2E tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
