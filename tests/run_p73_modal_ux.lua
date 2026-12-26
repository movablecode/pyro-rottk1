-- tests/run_p73_modal_ux.lua — P73 Bio/Relations/Detail/Tactics Modal UX Edge Audit (77th Suite)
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

local function is_valid_utf8(s)
  if type(s) ~= "string" then return false end
  local i, len = 1, #s
  while i <= len do
    local b = s:byte(i)
    if b < 0x80 then i = i + 1
    elseif b >= 0xC2 and b <= 0xDF then
      local b2 = s:byte(i + 1)
      if not b2 or b2 < 0x80 or b2 > 0xBF then return false end
      i = i + 2
    elseif b >= 0xE0 and b <= 0xEF then
      local b2, b3 = s:byte(i + 1), s:byte(i + 2)
      if not b2 or not b3 or b2 < 0x80 or b2 > 0xBF or b3 < 0x80 or b3 > 0xBF then return false end
      i = i + 3
    elseif b >= 0xF0 and b <= 0xF4 then
      local b2, b3, b4 = s:byte(i + 1), s:byte(i + 2), s:byte(i + 3)
      if not b2 or not b3 or not b4 or b2 < 0x80 or b2 > 0xBF or b3 < 0x80 or b3 > 0xBF or b4 < 0x80 or b4 > 0xBF then return false end
      i = i + 4
    else return false end
  end
  return true
end

local engine = require("engine")
local input = require("src.input")
local render = require("src.render")
local pers = engine.personality

local draws, oob, bad_utf8 = {}, 0, 0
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
    if x < 0 or x >= 640 or y < 0 or y >= 480 then oob = oob + 1 end
    if not is_valid_utf8(tostring(s)) then bad_utf8 = bad_utf8 + 1 end
    draws[#draws + 1] = { x = x, y = y, s = tostring(s) }
    return #tostring(s) * 8
  end,
  text_width = function(s) return #tostring(s) * 8 end,
}

local function saw(sub)
  for _, d in ipairs(draws) do
    if d.s:find(sub, 1, true) then return true end
  end
  return false
end

local ctx = input.new_ctx({ engine = engine, skip_start = true, seed = 7373, scenario = "s190" })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })
local st = ctx.st

local snap = {}
for i, g in ipairs(st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

local pc = engine.state.faction_cities(st, st.player_faction)[1]
local gens = engine.state.city_generals(st, pc.id, pc.faction_id)
check("player city has officers", #gens >= 1)

-- 1. detail modal: mix of high-loyalty, low-loyalty (<50), and dead officer
local g_high = gens[1]
g_high.loyalty = 88
if gens[2] then gens[2].loyalty = 40 end
local dead_g = {
  id = "p73_dead_off", name = "고인테스트", city_id = pc.id, faction_id = pc.faction_id,
  alive = false, age = 75, loyalty = 60,
  stats = { war = 80, int = 80, pol = 80, ldr = 80, cha = 80 },
  traits = { social = 50, daring = 50, cold = 50, principle = 50, dominance = 50, suspicion = 50 },
}
st.generals[#st.generals + 1] = dead_g

ctx.mode = "detail"
draws = {}
local ok_d, err_d = pcall(function() r:render(ctx) end)
check("detail renders cleanly with mixed statuses", ok_d == true, tostring(err_d))
check("detail excludes dead officer", not saw("고인테스트"))
if gens[2] then check("detail shows low-loyalty ' !' marker", saw("충40 !")) end
check("R1-3 detail hides dominant trait tags", not (saw("[사교]") or saw("[대담]") or saw("[냉철]") or saw("[원칙]") or saw("[지배]") or saw("[의심]")))

-- 2. bio & relations modals for alive, retired (age=64, alive=false), and dead (age=75, alive=false)
ctx.mode = "bio"
ctx.bio_idx = 1
draws = {}
local ok_b1 = pcall(function() r:render(ctx) end)
check("bio renders alive officer cleanly", ok_b1 == true and saw("생존"))

g_high.alive = false
g_high.age = 64
ctx.mode = "relations"
ctx.rel_idx = 1
draws = {}
local ok_rel = pcall(function() r:render(ctx) end)
check("relations renders cleanly", ok_rel == true)

g_high.alive = true
g_high.age = 35

-- 3. tactics/battle modal renders cleanly on turn 1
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
input.on_key(ctx, "6", {}, true)
input.on_key(ctx, "Enter", {}, true)
check("entered battle mode for tactics modal check", ctx.mode == "battle" and ctx.battle ~= nil)
draws = {}
local ok_t, err_t = pcall(function() r:render(ctx) end)
check("tactics modal renders cleanly on turn 1", ok_t == true and #draws > 0, tostring(err_t))
input.on_key(ctx, "Escape", {}, true)

check("zero out-of-bounds text calls across all modals", oob == 0, tostring(oob))
check("zero broken UTF-8 strings across all modals", bad_utf8 == 0, tostring(bad_utf8))

-- 4. Traits strictly read-only
local mutated = 0
for i = 1, #snap do
  local g = st.generals[i]
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P73 modal UX edge tests (77th suite): %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
