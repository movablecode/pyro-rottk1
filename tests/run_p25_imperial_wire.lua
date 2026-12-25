-- tests/run_p25_imperial_wire.lua — P25 Imperial & Foreign Policy wiring tests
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
local dip = engine.diplomacy
local imp = engine.imperial
local fp = engine.foreign_policy
local pers = engine.personality

-- 1. foreign_policy.acceptance_mod affects diplomacy.ai_accepts
local st = engine.new({ player_faction = "shu", seed = 2525, scenario = "s190" })
local snap = {}
for i, g in ipairs(st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end
dip.init(st)
imp.init(st)

-- At max legitimacy (+15 mod) vs min legitimacy (-15 mod), acceptance threshold shifts
imp.adjust_legitimacy(st, "shu", 100, "test_high")
local mod_hi = fp.acceptance_mod(st, "shu", "wei", "alliance")
dip.add_relation(st, "shu", "wei", -dip.get_relation(st, "shu", "wei") + (45 - mod_hi))
check("ai_accepts accepts at threshold adjusted by positive mod",
  dip.ai_accepts(st, "shu", "wei", "alliance") == true,
  string.format("rel=%d mod=%d", dip.get_relation(st, "shu", "wei"), mod_hi))

imp.adjust_legitimacy(st, "shu", -100, "test_low")
local mod_lo = fp.acceptance_mod(st, "shu", "wei", "alliance")
check("low legitimacy decreases acceptance_mod", mod_lo < mod_hi,
  string.format("hi=%d lo=%d", mod_hi, mod_lo))
dip.add_relation(st, "shu", "wei", -dip.get_relation(st, "shu", "wei") + (45 - mod_hi))
check("ai_accepts rejects same relation after legitimacy drops",
  dip.ai_accepts(st, "shu", "wei", "alliance") == false,
  string.format("rel=%d mod_lo=%d", dip.get_relation(st, "shu", "wei"), mod_lo))

-- 2. City capture via engine.attack boosts legitimacy via imperial.on_capture
local st_b = engine.new({ player_faction = "shu", seed = 2530, scenario = "s190" })
imp.init(st_b)
local pc, target = nil, nil
for _, cand in ipairs(engine.state.faction_cities(st_b, "shu")) do
  local nbs = engine.state.neighbors(st_b, cand.id)
  for _, n in ipairs(nbs) do
    local nc = type(n) == "string" and engine.state.get_city(st_b, n) or n
    if nc and nc.faction_id ~= "shu" then
      pc = cand
      target = nc
      break
    end
  end
  if target then break end
end
if not target then
  pc = engine.state.faction_cities(st_b, "shu")[1]
  for _, n in ipairs(engine.state.neighbors(st_b, pc.id)) do
    local nc = type(n) == "string" and engine.state.get_city(st_b, n) or n
    if nc then nc.faction_id = "wei"; target = nc; break end
  end
end
check("found adjacent enemy city for capture test", target ~= nil)
pc.troops = 50000
pc.acted = false
target.troops = 100
target.defense = 1
local leg_before = imp.get_legitimacy(st_b, "shu")
local gid = engine.state.best_general(st_b, pc.id, "war")
local ok_atk, rep = engine.attack(st_b, pc.id, target.id, 30000, gid and gid.id or nil)
check("capture attack succeeded", ok_atk == true and type(rep) == "table" and rep.captured == true, tostring(rep))
local leg_after = imp.get_legitimacy(st_b, "shu")
check("capture increased legitimacy by +4", leg_after == leg_before + 4,
  string.format("%d -> %d", leg_before, leg_after))

-- 3. C key in policy mode (ineligible & eligible)
local ctx = input.new_ctx({ engine = engine, skip_start = true, seed = 2540 })
input.on_key(ctx, "P", {}, true)
check("P opens policy mode", ctx.mode == "policy")

input.on_key(ctx, "C", {}, true)
check("C when ineligible stays in policy mode", ctx.mode == "policy")
check("C when ineligible reports Korean reason", ctx.msg:find("칭제 불가", 1, true) ~= nil, tostring(ctx.msg))
check("emperor remains nil when ineligible", imp.get_emperor(ctx.st) == nil)

-- Make player eligible for imperial claim
local cnt = 0
for _, c in ipairs(ctx.st.cities) do
  if c.faction_id == ctx.st.player_faction then
    cnt = cnt + 1
    c.troops = 15000
  end
end
for _, c in ipairs(ctx.st.cities) do
  if cnt >= 6 then break end
  if c.faction_id ~= ctx.st.player_faction then
    c.faction_id = ctx.st.player_faction
    c.troops = 15000
    cnt = cnt + 1
  end
end
ctx.st.stability = ctx.st.stability or {}
ctx.st.stability[ctx.st.player_faction] = 2

input.on_key(ctx, "c", {}, true)
check("c when eligible claims emperor", imp.get_emperor(ctx.st) == ctx.st.player_faction)
check("c when eligible shows success message", ctx.msg:find("칭제 선포", 1, true) ~= nil, tostring(ctx.msg))

-- 4. draw_policy_view renders foreign_policy archetype & [C] 칭제 hint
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
    assert(x >= 0 and x < 640 and y >= 0 and y < 480, "out of bounds: " .. x .. "," .. y)
    texts[#texts + 1] = tostring(s)
    return #tostring(s) * 8
  end,
  text_width = function(s) return #tostring(s) * 8 end,
}
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })
r:render(ctx)
local has_fp, has_c_hint = false, false
for _, s in ipairs(texts) do
  if s:find("외교성향:", 1, true) then has_fp = true end
  if s:find("[C] 칭제", 1, true) or s:find("[C]칭제", 1, true) then has_c_hint = true end
end
check("draw_policy_view renders 외교성향", has_fp)
check("draw_policy_view renders [C] 칭제 hint", has_c_hint)

-- 5. Traits strictly immutable
local mutated = 0
for i, g in ipairs(st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only after P25 tests", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P25 imperial wire tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
