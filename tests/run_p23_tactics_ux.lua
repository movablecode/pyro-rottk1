-- tests/run_p23_tactics_ux.lua — P23 Tactical Battle Polish tests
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

local function open_battle(seed)
  local ctx = input.new_ctx({ engine = engine, skip_start = true, seed = seed or 2323 })
  local pcs = input.player_cities(ctx)
  for i = 1, #pcs do
    ctx.sel = i
    if #input.attack_targets(ctx) > 0 then break end
  end
  input.on_key(ctx, "6", {}, true)
  input.on_key(ctx, "Enter", {}, true)
  return ctx
end

-- 1. Direct numeric unit selection (1..5)
local ctx = open_battle(2323)
local snap = {}
for i, g in ipairs(ctx.st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

check("entered manual battle mode", ctx.mode == "battle" and ctx.battle ~= nil)
local att_alive = tactics.side_units(ctx.battle, "attacker")
check("at least 1 attacker unit alive", #att_alive >= 1)

input.on_key(ctx, "1", {}, true)
check("key 1 selects 1st attacker unit", ctx.battle_unit == att_alive[1].id, tostring(ctx.battle_unit))
check("key 1 updates msg concisely", ctx.msg:find("부대 1", 1, true) ~= nil, tostring(ctx.msg))

if #att_alive >= 2 then
  input.on_key(ctx, "2", {}, true)
  check("key 2 selects 2nd attacker unit", ctx.battle_unit == att_alive[2].id, tostring(ctx.battle_unit))
else
  input.on_key(ctx, "2", {}, true)
  check("key 2 keeps valid unit when only 1 alive", ctx.battle_unit == att_alive[1].id)
  check("key 2 reports missing unit", ctx.msg:find("없음", 1, true) ~= nil, tostring(ctx.msg))
end

local prev_unit = ctx.battle_unit
input.on_key(ctx, "5", {}, true)
if #att_alive >= 5 then
  check("key 5 selects 5th attacker unit", ctx.battle_unit == att_alive[5].id)
else
  check("key 5 keeps previous unit when out of range", ctx.battle_unit == prev_unit)
  check("key 5 reports missing unit", ctx.msg:find("없음", 1, true) ~= nil, tostring(ctx.msg))
end

-- 2. Retreat (Escape) triggers on_battle hook -> emergent_log, clears ctx.battle
local log_before = #(ctx.st.emergent_log or {})
input.on_key(ctx, "Escape", {}, true)
check("Escape returns to map and clears battle", ctx.mode == "map" and ctx.battle == nil and ctx.st.battle == nil)
local log_after = #(ctx.st.emergent_log or {})
check("Escape/finish appends on_battle hook to emergent_log", log_after == log_before + 1, log_before .. " -> " .. log_after)
local last_entry = ctx.st.emergent_log and ctx.st.emergent_log[log_after]
check("retreat hook recorded as hook_battle_lose", last_entry and last_entry.action_kind == "hook_battle_lose", last_entry and last_entry.action_kind)

-- 3. Victory/capture battle finish triggers hook_city_capture
local ctx2 = open_battle(2333)
local b2 = ctx2.battle
local def_alive = tactics.side_units(b2, "defender")
for i = 2, #def_alive do def_alive[i].hp = 0 end
def_alive[1].hp = 1
local u1 = tactics.side_units(b2, "attacker")[1]
def_alive[1].x = u1.x + 1
def_alive[1].y = u1.y
u1.acted = false
ctx2.battle_unit = u1.id
local log2_before = #(ctx2.st.emergent_log or {})
input.on_key(ctx2, "Enter", {}, true)
check("killing last defender finishes battle to map", ctx2.mode == "map" and ctx2.battle == nil)
local log2_after = #(ctx2.st.emergent_log or {})
check("capture appends on_battle hook to emergent_log", log2_after == log2_before + 1, log2_before .. " -> " .. log2_after)
local last2 = ctx2.st.emergent_log and ctx2.st.emergent_log[log2_after]
check("capture hook recorded as hook_city_capture", last2 and last2.action_kind == "hook_city_capture", last2 and last2.action_kind)

-- 4. Traits strictly immutable
local mutated = 0
for i, g in ipairs(ctx.st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only after P23 battle polish", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P23 tactics UX tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
