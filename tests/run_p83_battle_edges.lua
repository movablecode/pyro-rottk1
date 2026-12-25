-- tests/run_p83_battle_edges.lua — P83: Tactics & Battle Edge-Case / Formula Audit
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

local function is_finite(x)
  return type(x) == "number" and x == x and x ~= math.huge and x ~= -math.huge
end

local engine = require("engine")
local battle = engine.battle
local tactics = engine.tactics
local state = engine.state
local pers = engine.personality
local traits_data = require("data.traits")

local famous_count = 0
for _ in pairs(traits_data.FAMOUS or {}) do famous_count = famous_count + 1 end
check("data.traits FAMOUS count == 129", famous_count == 129, tostring(famous_count))

local function find_border(st, fid)
  for _, c in ipairs(st.cities) do
    if c.faction_id == fid then
      for _, nid in ipairs(c.neighbors or {}) do
        local nc = state.get_city(st, nid)
        if nc and nc.faction_id and nc.faction_id ~= fid then
          return c, nc
        end
      end
    end
  end
  return nil, nil
end

-- 1. Zero-troop attackers / defenders, single-general armies, max vs min stats
do
  local st = engine.new({ scenario = "s190", player_faction = "shu", seed = 8301 })
  local fc, tc = find_border(st, "shu")
  check("border pair found in s190", fc ~= nil and tc ~= nil)

  local ok_zero_att = battle.attack(st, fc.id, tc.id, 0)
  check("battle rejects 0-troop attacker", ok_zero_att == false)

  local ok_zero_tac = tactics.start(st, fc.id, tc.id, 0)
  check("tactics rejects 0-troop attacker", ok_zero_tac == false)

  -- Zero-troop defender: should capture cleanly with 0 loss
  fc.troops = 5000
  fc.acted = false
  tc.troops = 0
  local ok_zdef, res_zdef = battle.attack(st, fc.id, tc.id, 2000)
  check("zero-troop defender auto-captured cleanly",
    ok_zdef == true and res_zdef.captured == true and res_zdef.att_loss == 0 and res_zdef.def_loss == 0,
    tostring(res_zdef and res_zdef.captured))
  check("origin troops conserved after capture", fc.troops == 3000, tostring(fc.troops))
  check("captured city troops == sent", tc.troops == 2000, tostring(tc.troops))
end

-- 2. Max-level vs min-level stats formula sanity
do
  local function sim_stats(ldr, war)
    local s = engine.new({ scenario = "s190", player_faction = "shu", seed = 8302 })
    local fc, tc = find_border(s, "shu")
    fc.troops = 20000
    fc.acted = false
    tc.troops = 10000
    local att_g = state.best_general(s, fc.id, "ldr")
    if att_g then
      att_g.stats.ldr = ldr
      att_g.stats.war = war
    end
    local ok, res = battle.attack(s, fc.id, tc.id, 10000)
    return ok and res or nil
  end
  local r_min = sim_stats(10, 10)
  local r_max = sim_stats(100, 100)
  check("max vs min stats produce finite outcomes",
    r_min ~= nil and r_max ~= nil and is_finite(r_min.att_loss) and is_finite(r_max.att_loss))
  if r_min and r_max then
    check("max-stat army outperforms min-stat army",
      r_max.def_loss >= r_min.def_loss and r_max.att_loss <= r_min.att_loss,
      string.format("max=(-%d/-%d) min=(-%d/-%d)", r_max.att_loss, r_max.def_loss, r_min.att_loss, r_min.def_loss))
  end
end

-- 3. Tactical finish: retreat/withdraw & capture consistency (no troop duplication, stats updated, nil loyalty safe)
do
  local st = engine.new({ scenario = "s190", player_faction = "shu", seed = 8303 })
  local snap = {}
  for _, g in ipairs(st.generals) do
    snap[g.id] = {}
    for _, ax in ipairs(pers.AXES) do snap[g.id][ax] = g.traits[ax] end
  end

  local fc, tc = find_border(st, "shu")
  fc.troops = 10000
  fc.acted = false
  tc.troops = 4000
  local before_total = fc.troops
  local ok_s, b = tactics.start(st, fc.id, tc.id, 4000)
  check("tactics.start succeeds", ok_s == true and b ~= nil)

  -- Retreat (defender wins)
  b.over = true
  b.winner = "defender"
  local ok_f1, r1 = tactics.finish(st, b)
  check("tactics.finish retreat succeeds", ok_f1 == true and r1.captured == false)
  check("no troop duplication on retreat", fc.troops <= before_total and fc.troops >= 0,
    string.format("%d vs %d", fc.troops, before_total))
  check("st.battle cleared after finish", st.battle == nil)
  check("st.stats.battles incremented by tactics.finish", (st.stats and st.stats.battles or 0) == 1,
    tostring(st.stats and st.stats.battles))

  -- Capture with unowned city (old defender == nil) and officer with nil loyalty
  fc.acted = false
  fc.troops = 10000
  tc.faction_id = nil
  tc.troops = 0
  local ok_s2, b2 = tactics.start(st, fc.id, tc.id, 3000)
  check("tactics.start vs unowned city succeeds", ok_s2 == true and b2 ~= nil)
  b2.over = true
  b2.winner = "attacker"
  local ok_f2, r2 = tactics.finish(st, b2)
  check("tactics.finish capture unowned city succeeds", ok_f2 == true and r2.captured == true)
  check("city ownership updated to attacker", tc.faction_id == fc.faction_id)
  check("st.stats.captures incremented by tactics.finish", (st.stats and st.stats.captures or 0) == 1,
    tostring(st.stats and st.stats.captures))
  check("st.stats.player_captures incremented", (st.stats and st.stats.player_captures or 0) == 1)

  -- Traits immutable
  local mutated = 0
  for _, g in ipairs(st.generals) do
    for _, ax in ipairs(pers.AXES) do
      if g.traits[ax] ~= snap[g.id][ax] then mutated = mutated + 1 end
    end
  end
  check("tactics traits strictly read-only", mutated == 0, tostring(mutated))
end

-- 4. Rapid repeated skirmishes on the same turn (no NaN, no negative troops, zero trait mutations)
do
  local st = engine.new({ scenario = "s200", player_faction = "shu", seed = 8304 })
  local snap = {}
  for _, g in ipairs(st.generals) do
    snap[g.id] = {}
    for _, ax in ipairs(pers.AXES) do snap[g.id][ax] = g.traits[ax] end
  end

  local skirmishes = 0
  for _ = 1, 15 do
    local fc, tc = find_border(st, "shu")
    if not fc or not tc then break end
    fc.troops = math.max(fc.troops or 0, 12000)
    tc.troops = math.max(tc.troops or 0, 8000)
    fc.acted = false
    local ok, res = battle.attack(st, fc.id, tc.id, 5000)
    if ok and res then
      skirmishes = skirmishes + 1
    end
  end
  check("rapid skirmishes executed (>=5)", skirmishes >= 5, tostring(skirmishes))

  local bad_troops = 0
  for _, c in ipairs(st.cities) do
    if not is_finite(c.troops) or c.troops < 0 then bad_troops = bad_troops + 1 end
  end
  check("no NaN/negative troops after rapid skirmishes", bad_troops == 0, tostring(bad_troops))

  local mutated = 0
  for _, g in ipairs(st.generals) do
    for _, ax in ipairs(pers.AXES) do
      if g.traits[ax] ~= snap[g.id][ax] then mutated = mutated + 1 end
    end
  end
  check("rapid skirmishes traits strictly read-only", mutated == 0, tostring(mutated))
end

print(string.format("ROTTK-1 P83 battle edges audit: %d passed, %d failed (traits=%d)",
  pass, fail, famous_count))
os.exit(fail == 0 and 0 or 1)
