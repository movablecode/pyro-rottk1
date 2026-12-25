-- tests/run_p27_ideas_wire.lua — P27 Ideas modifier wiring tests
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
local ideas = engine.ideas
local eco = engine.economy
local dip = engine.diplomacy
local pers = engine.personality

local function setup_battle_state(seed)
  local st = engine.new({ player_faction = "shu", seed = seed, scenario = "s190" })
  ideas.init(st)
  local pc, tc = nil, nil
  for _, cand in ipairs(engine.state.faction_cities(st, "shu")) do
    for _, n in ipairs(engine.state.neighbors(st, cand.id)) do
      local nc = type(n) == "string" and engine.state.get_city(st, n) or n
      if nc and nc.faction_id ~= "shu" then pc = cand; tc = nc; break end
    end
    if tc then break end
  end
  if not tc then
    pc = engine.state.faction_cities(st, "shu")[1]
    for _, n in ipairs(engine.state.neighbors(st, pc.id)) do
      local nc = type(n) == "string" and engine.state.get_city(st, n) or n
      if nc then nc.faction_id = "wei"; tc = nc; break end
    end
  end
  pc.troops = 20000
  pc.gold = 2000
  pc.acted = false
  tc.troops = 10000
  tc.defense = 40
  tc.gold = 2000
  return st, pc, tc
end

-- 1. Battle atk_mult (martial_drill) & def_mult (fort_build)
local st0, pc0, tc0 = setup_battle_state(2701)
local snap = {}
for i, g in ipairs(st0.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end
local ok0, r0 = engine.attack(st0, pc0.id, tc0.id, 10000)
check("baseline battle succeeded", ok0 == true and type(r0) == "table")

local st1, pc1, tc1 = setup_battle_state(2701)
check("unlock martial_drill for attacker", ideas.unlock(st1, pc1.faction_id, "martial_drill") == true)
local ok1, r1 = engine.attack(st1, pc1.id, tc1.id, 10000)
check("atk idea battle succeeded", ok1 == true and type(r1) == "table")
check("martial_drill increases def_loss or lowers att_loss",
  r1.def_loss > r0.def_loss or r1.att_loss < r0.att_loss,
  string.format("base att/def=%d/%d vs atk=%d/%d", r0.att_loss, r0.def_loss, r1.att_loss, r1.def_loss))

local st2, pc2, tc2 = setup_battle_state(2701)
check("unlock fort_build for defender", ideas.unlock(st2, tc2.faction_id, "fort_build") == true)
local ok2, r2 = engine.attack(st2, pc2.id, tc2.id, 10000)
check("def idea battle succeeded", ok2 == true and type(r2) == "table")
check("fort_build lowers def_loss or increases att_loss",
  r2.def_loss < r0.def_loss or r2.att_loss > r0.att_loss,
  string.format("base att/def=%d/%d vs def=%d/%d", r0.att_loss, r0.def_loss, r2.att_loss, r2.def_loss))

-- 2. Economy tax_mult, growth_mult, order_bonus
local function setup_eco_state(seed)
  local st = engine.new({ player_faction = "shu", seed = seed, scenario = "s190" })
  ideas.init(st)
  eco.init(st)
  local c = engine.state.faction_cities(st, "shu")[1]
  c.pop = 120000
  c.gold = 2000
  c.tax_rate = 0.10
  c.unrest = 40
  return st, c
end

local e0, ec0 = setup_eco_state(2710)
eco.tick_turn(e0)

local e1, ec1 = setup_eco_state(2710)
ideas.unlock(e1, "shu", "commerce_boom")
local gold_after_cost = ec1.gold
eco.tick_turn(e1)
local gold_gain_base = ec0.gold - 2000
local gold_gain_idea = ec1.gold - gold_after_cost
check("commerce_boom increases tax gold income", gold_gain_idea > gold_gain_base,
  string.format("base=%d vs idea=%d", gold_gain_base, gold_gain_idea))

local e2, ec2 = setup_eco_state(2710)
ideas.unlock(e2, "shu", "agri_reform")
eco.tick_turn(e2)
check("agri_reform increases pop growth", ec2.pop > ec0.pop,
  string.format("base=%d vs idea=%d", ec0.pop, ec2.pop))

local e3, ec3 = setup_eco_state(2710)
ideas.unlock(e3, "shu", "civic_order")
eco.tick_turn(e3)
check("civic_order reduces unrest", ec3.unrest < ec0.unrest,
  string.format("base=%d vs idea=%d", ec0.unrest, ec3.unrest))

-- 3. Diplomacy dip_bonus (+10)
local st_d = engine.new({ player_faction = "shu", seed = 2720, scenario = "s190" })
dip.init(st_d)
ideas.init(st_d)
local pc_d = engine.state.faction_cities(st_d, "shu")[1]
pc_d.gold = 1000
local fp_mod = engine.foreign_policy.acceptance_mod(st_d, "shu", "wei", "alliance")
local boundary_rel = 45 - fp_mod - 5 -- fails without +10 dip_bonus, passes with it
dip.add_relation(st_d, "shu", "wei", -dip.get_relation(st_d, "shu", "wei") + boundary_rel)
check("ai_accepts rejects before diplomacy_art", dip.ai_accepts(st_d, "shu", "wei", "alliance") == false,
  string.format("rel=%d fp_mod=%d", boundary_rel, fp_mod))
ideas.unlock(st_d, "shu", "diplomacy_art")
check("ai_accepts accepts after diplomacy_art (+10)", dip.ai_accepts(st_d, "shu", "wei", "alliance") == true,
  string.format("rel=%d fp_mod=%d + dip_bonus=10", boundary_rel, fp_mod))

-- 4. Traits strictly immutable
local mutated = 0
for i, g in ipairs(st0.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only after P27 tests", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P27 ideas wire tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
