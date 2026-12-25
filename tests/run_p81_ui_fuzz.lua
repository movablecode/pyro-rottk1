-- tests/run_p81_ui_fuzz.lua — P81: UI/Input State-Machine Fuzz & Render Boundary Audit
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
local state = engine.state
local pers = engine.personality
local traits_data = require("data.traits")

local famous_count = 0
for _ in pairs(traits_data.FAMOUS or {}) do famous_count = famous_count + 1 end
check("data.traits FAMOUS count == 129", famous_count == 129, tostring(famous_count))

local noop = function() end
local renders = 0
local mock_game = {
  key_mode = function() return false end,
  clear = noop, pixel = noop, fill = noop, fill_rect = noop,
  rect = noop, line = noop, circle = noop, fill_circle = noop,
  clip = noop, blend = noop, alpha = noop, present = noop,
  load_sprite = function() return 1, 64, 64 end,
  free_sprite = noop, sprite = noop,
  tilemap = function() return 1 end, tiles = noop,
  text = function() return 8 end,
  text_width = function(s) return #tostring(s or "") * 8 end,
}

local ctx = input.new_ctx({ engine = engine, skip_start = true, seed = 8181, scenario = "s190" })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })
local st = ctx.st

local snap = {}
for i, g in ipairs(st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

local BOUNDARY_KEYS = {
  "", " ", "Escape", "Enter", "Tab", "q", "0", "9",
  "Up", "Down", "Left", "Right", "x", "__bogus__",
}

local FUZZ_KEYS = {
  "", " ", "Escape", "Enter", "Tab", "q", "0", "1", "2", "3", "4", "5", "6", "7", "8", "9",
  "Up", "Down", "Left", "Right", "x", "c", "d", "p", "i", "b", "r", "s", "l", "f",
  "Space", "__bogus__",
}

local MODES = {
  "map", "detail", "policy", "diplomacy", "bio", "relations",
  "attack_select", "battle", "save_load", "dialogue",
}

local key_errors, render_errors = 0, 0
local first_key_err, first_render_err = nil, nil

local function send_and_render(k, mods, pressed)
  local ok_k, err_k = pcall(input.on_key, ctx, k, mods or {}, pressed ~= false)
  if not ok_k then
    key_errors = key_errors + 1
    if not first_key_err then first_key_err = tostring(k) .. " mode=" .. tostring(ctx.mode) .. ": " .. tostring(err_k) end
  end
  local ok_r, err_r = pcall(function() r:render(ctx) end)
  renders = renders + 1
  if not ok_r then
    render_errors = render_errors + 1
    if not first_render_err then first_render_err = tostring(k) .. " mode=" .. tostring(ctx.mode) .. ": " .. tostring(err_r) end
  end
end

-- 1. Explicit boundary keys across every mode
for _, m in ipairs(MODES) do
  ctx.mode = m
  for _, k in ipairs(BOUNDARY_KEYS) do
    send_and_render(k, {}, true)
  end
end
check("boundary keys across all modes: 0 input errors", key_errors == 0, first_key_err)
check("boundary keys across all modes: 0 render errors", render_errors == 0, first_render_err)

-- 2. Also enter a real battle/tactics flow and hit it with boundary keys
ctx.mode = "map"
local pcs = input.player_cities(ctx)
for i = 1, #pcs do
  ctx.sel = i
  if #input.attack_targets(ctx) > 0 then
    pcs[i].troops = math.max(pcs[i].troops or 0, 8000)
    pcs[i].acted = false
    break
  end
end
send_and_render("6", {}, true)
send_and_render("Enter", {}, true)
for _, k in ipairs(BOUNDARY_KEYS) do
  send_and_render(k, {}, true)
end
send_and_render("Escape", {}, true)

-- 3. Deterministic seeded fuzzing (600 key presses)
local rng_state = 818181
local function next_rand(n)
  rng_state = (rng_state * 1103515245 + 12345) % 2147483648
  return (rng_state % n) + 1
end

local FUZZ_COUNT = 600
for i = 1, FUZZ_COUNT do
  -- Periodically jump directly into a valid menu mode to ensure broad coverage
  if i % 40 == 0 then
    ctx.mode = MODES[next_rand(#MODES)]
  end
  local k = FUZZ_KEYS[next_rand(#FUZZ_KEYS)]
  local pressed = (next_rand(10) > 2) -- mix pressed=true and pressed=false
  send_and_render(k, {}, pressed)
end

check("600+ fuzz key presses: 0 input errors", key_errors == 0,
  string.format("errors=%d first=%s", key_errors, tostring(first_key_err)))
check("600+ fuzz renders: 0 render errors", render_errors == 0,
  string.format("errors=%d first=%s", render_errors, tostring(first_render_err)))
check("total renders >= 700", renders >= 700, tostring(renders))

-- 4. State validity invariants after fuzzing
local cur_st = ctx.st
check("ctx.st still valid table", type(cur_st) == "table")

local neg_gold, neg_food, neg_troops = 0, 0, 0
for _, c in ipairs(cur_st.cities or {}) do
  if (c.gold or 0) < 0 then neg_gold = neg_gold + 1 end
  if (c.food or 0) < 0 then neg_food = neg_food + 1 end
  if (c.troops or 0) < 0 then neg_troops = neg_troops + 1 end
end
check("no negative city gold after UI fuzz", neg_gold == 0, tostring(neg_gold))
check("no negative city food after UI fuzz", neg_food == 0, tostring(neg_food))
check("no negative city troops after UI fuzz", neg_troops == 0, tostring(neg_troops))

local dead_rulers = 0
for _, f in ipairs(state.alive_factions(cur_st)) do
  if f.ruler_id then
    local g = state.get_general(cur_st, f.ruler_id)
    if g and g.alive == false then dead_rulers = dead_rulers + 1 end
  end
end
check("no dead-ruler leaks after UI fuzz", dead_rulers == 0, tostring(dead_rulers))

-- 5. Traits strictly read-only
local mutated = 0
for i = 1, #snap do
  local g = cur_st.generals[i]
  if g then
    for _, ax in ipairs(pers.AXES) do
      if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
    end
  end
end
check("traits strictly read-only (0 mutations)", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P81 UI fuzz audit: %d passed, %d failed (renders=%d, traits=%d)",
  pass, fail, renders, famous_count))
os.exit(fail == 0 and 0 or 1)
