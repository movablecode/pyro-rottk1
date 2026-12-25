-- tests/run_p45_edge_cases.lua — P45 Edge-Case Hardening Audit Suite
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

local function is_finite(v)
  return type(v) == "number" and v == v and v ~= math.huge and v ~= -math.huge
end

local engine = require("engine")
local input = require("src.input")
local render = require("src.render")
local pers = engine.personality
local imp = engine.imperial
local ideas = engine.ideas
local save = engine.save
local enc = engine.encounters
local eco = engine.economy

local noop = function() end
local mock_game = {
  key_mode = function() return false end,
  clear = noop, pixel = noop, fill = noop, fill_rect = noop,
  rect = noop, line = noop, circle = noop, fill_circle = noop,
  clip = noop, blend = noop, alpha = noop, present = noop,
  load_sprite = function() return 1, 64, 64 end,
  free_sprite = noop, sprite = noop,
  tilemap = function() return 1 end, tiles = noop,
  text = function(_, _, s) return #tostring(s) * 8 end,
  text_width = function(s) return #tostring(s) * 8 end,
}

local ctx = input.new_ctx({ engine = engine, skip_start = true, seed = 4545, scenario = "s190" })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })
local st = ctx.st

local snap = {}
for i, g in ipairs(st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

-- 1. Officerless city: render map/detail and advance 1 turn cleanly
local pc = engine.state.faction_cities(st, st.player_faction)[1]
local moved_gens = {}
for _, g in ipairs(st.generals) do
  if g.city_id == pc.id then
    moved_gens[#moved_gens + 1] = { g = g, old_city = g.city_id }
    g.city_id = nil
  end
end
ctx.mode = "map"
local ok_rm, err_rm = pcall(function() r:render(ctx) end)
check("officerless city renders map cleanly", ok_rm == true, tostring(err_rm))
ctx.mode = "detail"
local ok_rd, err_rd = pcall(function() r:render(ctx) end)
check("officerless city renders detail cleanly", ok_rd == true, tostring(err_rd))
local ok_t, err_t = pcall(engine.end_turn, st)
check("turn advances cleanly with officerless city", ok_t == true, tostring(err_t))

-- Restore generals for subsequent tests
for _, m in ipairs(moved_gens) do m.g.city_id = m.old_city end

-- 2. Zero-resource city: economy tick & battle.attack return cleanly with zero NaN/inf
pc.gold, pc.food, pc.troops = 0, 0, 0
pc.acted = false
local ok_ec, err_ec = pcall(eco.tick_turn, st)
check("economy tick handles zero-resource city", ok_ec == true, tostring(err_ec))
check("zero-resource city has finite non-negative stats",
  is_finite(pc.gold) and pc.gold >= 0 and is_finite(pc.food) and pc.food >= 0 and is_finite(pc.troops) and pc.troops >= 0)
local nb = engine.state.neighbors(st, pc.id)[1]
local ok_atk, res_atk = engine.attack(st, pc.id, nb and nb.id or "bogus", 500)
check("attack from zero-troop city rejected cleanly", ok_atk == false and type(res_atk) == "string")

-- 3. Malformed save string: save.loads fails gracefully
local bad1, e1 = save.loads("not valid lua {{{{")
check("malformed save string returns nil safely", bad1 == nil and type(e1) == "string")
local bad2, e2 = save.loads("return 12345")
check("non-table save payload returns nil safely", bad2 == nil and type(e2) == "string")
local bad3, e3 = save.loads("")
check("empty save string returns nil safely", bad3 == nil and type(e3) == "string")

-- 4. imperial.claim / can_claim with bogus/nil inputs
local ok_c1, r_c1 = imp.claim(st, "nonexistent")
check("imperial.claim nonexistent rejected safely", ok_c1 == false and type(r_c1) == "string")
local ok_c2, r_c2 = imp.can_claim(st, nil)
check("imperial.can_claim nil rejected safely", ok_c2 == false and type(r_c2) == "string")

-- 5. ideas.unlock bogus_id & double-unlock without double-charging gold
local function faction_gold(s, fid)
  local tot = 0
  for _, c in ipairs(engine.state.faction_cities(s, fid)) do tot = tot + (c.gold or 0) end
  return tot
end
pc.gold = 1000
local ok_ib = ideas.unlock(st, st.player_faction, "bogus_id")
check("ideas.unlock bogus_id rejected safely", ok_ib == false)
local gold_before = faction_gold(st, st.player_faction)
local ok_u1 = ideas.unlock(st, st.player_faction, "agri_reform")
local gold_after1 = faction_gold(st, st.player_faction)
check("ideas.unlock agri_reform succeeds once", ok_u1 == true and gold_after1 == gold_before - 300,
  string.format("ok=%s %d -> %d", tostring(ok_u1), gold_before, gold_after1))
local ok_u2 = ideas.unlock(st, st.player_faction, "agri_reform")
local gold_after2 = faction_gold(st, st.player_faction)
check("double-unlock rejected without double-charging", ok_u2 == false and gold_after2 == gold_after1)

-- 6. encounters.tick_turn when city has only 1 officer (must not self-pair)
local st_e = engine.new({ player_faction = "shu", seed = 4599, scenario = "s190" })
local solo_city = st_e.cities[1].id
local placed = false
for _, g in ipairs(st_e.generals) do
  if not placed and g.faction_id then
    g.city_id = solo_city
    placed = true
  else
    g.city_id = nil
  end
end
st_e.encounter_log = {}
for _ = 1, 5 do
  pcall(enc.tick_turn, st_e)
end
local self_paired = 0
for _, ev in ipairs(st_e.encounter_log or {}) do
  if ev.actor_id and ev.actor_id == ev.peer_id then self_paired = self_paired + 1 end
end
check("encounters.tick_turn never self-pairs solo officer", self_paired == 0 and #(st_e.encounter_log or {}) == 0)

-- 7. Traits strictly immutable
local mutated = 0
for i, g in ipairs(st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only across all edge cases", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P45 edge-case hardening tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
