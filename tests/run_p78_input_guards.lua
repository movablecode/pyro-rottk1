-- tests/run_p78_input_guards.lua — P78 (82nd Suite): Bogus/Nil-ID Validation Hardening Audit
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
local battle = engine.battle
local personnel = engine.personnel
local assignments = engine.assignments
local imperial = engine.imperial
local state = engine.state
local pers = engine.personality
local traits_data = require("data.traits")

-- Verify traits count is 129
local famous_count = 0
for _ in pairs(traits_data.FAMOUS or {}) do famous_count = famous_count + 1 end
check("data.traits FAMOUS count == 129", famous_count == 129, tostring(famous_count))

local st = engine.new({ player_faction = "shu", seed = 7878, scenario = "s190" })
local snap = {}
for i, g in ipairs(st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

local shu_city = state.faction_cities(st, "shu")[1]
local shu_cid = shu_city and shu_city.id
local neighbor_cid = shu_city and shu_city.neighbors and shu_city.neighbors[1]

-- 1. engine/battle.lua guards
do
  local ok_call, ok_res = pcall(battle.attack, nil, shu_cid, neighbor_cid, 1000)
  check("battle.attack(nil st) does not throw and returns false", ok_call and ok_res == false)

  local ok_est, est_val = pcall(battle.estimate, nil, shu_cid, neighbor_cid, 1000)
  check("battle.estimate(nil st) does not throw and returns 50", ok_est and est_val == 50)

  local ok_b1, r1 = battle.attack(st, "bogus_city_1", "bogus_city_2", 1000)
  check("battle.attack rejects bogus cities", ok_b1 == false, tostring(r1))

  local ok_self, r_self = battle.attack(st, shu_cid, shu_cid, 1000)
  check("battle.attack rejects self-attack", ok_self == false, tostring(r_self))

  local ok_zero, r_zero = battle.attack(st, shu_cid, neighbor_cid, 0)
  check("battle.attack rejects 0 troops", ok_zero == false, tostring(r_zero))

  local ok_neg, r_neg = battle.attack(st, shu_cid, neighbor_cid, -500)
  check("battle.attack rejects negative troops", ok_neg == false, tostring(r_neg))

  local ok_bg, r_bg = battle.attack(st, shu_cid, neighbor_cid, 500, "bogus_general_xyz")
  check("battle.attack rejects bogus general_id", ok_bg == false, tostring(r_bg))
end

-- 2. engine/personnel.lua guards
do
  local ok_call, list = pcall(personnel.free_officers, nil, shu_cid)
  check("personnel.free_officers(nil st) returns empty table", ok_call and type(list) == "table" and #list == 0)

  local ok_c2, ok_r = pcall(personnel.recruit, nil, "g001", "shu")
  check("personnel.recruit(nil st) does not throw and returns false", ok_c2 and ok_r == false)

  local ok_bg, r_bg = personnel.recruit(st, "bogus_general_xyz", "shu")
  check("personnel.recruit rejects bogus general_id", ok_bg == false, tostring(r_bg))

  local ok_bf, r_bf = personnel.recruit(st, "g001", "bogus_faction_xyz")
  check("personnel.recruit rejects bogus faction_id", ok_bf == false, tostring(r_bf))

  local ok_ng, r_ng = personnel.recruit(st, nil, "shu")
  check("personnel.recruit rejects nil general_id", ok_ng == false, tostring(r_ng))

  local ok_tick = pcall(personnel.tick, nil)
  check("personnel.tick(nil st) safe no-op", ok_tick == true)
end

-- 3. engine/assignments.lua guards
do
  local ok_a1, r1 = pcall(assignments.assign, nil, shu_cid, "develop", "g001")
  check("assignments.assign(nil st) returns false", ok_a1 and r1 == false)

  local ok_a2 = assignments.assign(st, "bogus_city_xyz", "develop", "g001")
  check("assignments.assign rejects bogus city_id", ok_a2 == false)

  local ok_a3 = assignments.assign(st, shu_cid, "bogus_task_xyz", "g001")
  check("assignments.assign rejects bogus task", ok_a3 == false)

  local ok_a4 = assignments.assign(st, shu_cid, "develop", "bogus_general_xyz")
  check("assignments.assign rejects bogus general_id", ok_a4 == false)

  local ok_u1, u1 = pcall(assignments.unassign, nil, shu_cid, "develop")
  check("assignments.unassign(nil st) returns false", ok_u1 and u1 == false)

  local ok_g1, g1 = pcall(assignments.get_city_assignments, nil, shu_cid)
  check("assignments.get_city_assignments(nil st) returns empty table", ok_g1 and type(g1) == "table" and #g1 == 0)

  local ok_af, af = pcall(assignments.auto_assign_faction, nil, "shu")
  check("assignments.auto_assign_faction(nil st) returns 0", ok_af and af == 0)

  local ok_rt, rt = pcall(assignments.resolve_turn, nil)
  check("assignments.resolve_turn(nil st) returns empty table", ok_rt and type(rt) == "table" and #rt == 0)
end

-- 4. engine/imperial.lua claim guards
do
  local ok_c1, r1 = pcall(imperial.claim, nil, "shu")
  check("imperial.claim(nil st) returns false", ok_c1 and r1 == false)

  local ok_c2 = imperial.claim(st, nil)
  check("imperial.claim(nil fid) returns false", ok_c2 == false)

  local ok_c3 = imperial.claim(st, "bogus_faction_xyz")
  check("imperial.claim rejects bogus faction_id", ok_c3 == false)

  local ok_cc1 = imperial.can_claim(nil, "shu")
  check("imperial.can_claim(nil st) returns false", ok_cc1 == false)

  local ok_cc2 = imperial.can_claim(st, "bogus_faction_xyz")
  check("imperial.can_claim rejects bogus faction_id", ok_cc2 == false)
end

-- 5. Traits strictly read-only
local mutated = 0
for i, g in ipairs(st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only (0 mutations)", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P78 input guards audit (82nd suite): %d passed, %d failed (traits=%d)",
  pass, fail, famous_count))
os.exit(fail == 0 and 0 or 1)
