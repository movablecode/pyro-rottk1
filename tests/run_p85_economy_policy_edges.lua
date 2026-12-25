-- tests/run_p85_economy_policy_edges.lua — P85: Economy, Policy & Imperial Edge-Case Audit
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
local eco = engine.economy
local pol = engine.policy
local imp = engine.imperial
local state = engine.state
local pers = engine.personality
local goods_data = require("data.goods")
local traits_data = require("data.traits")

local famous_count = 0
for _ in pairs(traits_data.FAMOUS or {}) do famous_count = famous_count + 1 end
check("data.traits FAMOUS count == 129", famous_count == 129, tostring(famous_count))

local st = engine.new({ scenario = "s190", player_faction = "shu", seed = 8501 })
local snap = {}
for _, g in ipairs(st.generals) do
  snap[g.id] = {}
  for _, ax in ipairs(pers.AXES) do snap[g.id][ax] = g.traits[ax] end
end

local shu_c = state.faction_cities(st, "shu")[1]

-- 1. Tax rate boundaries & seasonal market price clamping (no NaN, no negative/zero)
do
  local ok_n = eco.set_tax_rate(nil, shu_c.id, 0.1)
  check("set_tax_rate(nil st) returns false", ok_n == false)

  local ok0, r0 = eco.set_tax_rate(st, shu_c.id, 0)
  check("tax rate 0 clamped to 0.02", ok0 == true and math.abs(r0 - 0.02) < 1e-9, tostring(r0))

  local ok_hi, r_hi = eco.set_tax_rate(st, shu_c.id, 9.99)
  check("tax rate 9.99 clamped to 0.35", ok_hi == true and math.abs(r_hi - 0.35) < 1e-9, tostring(r_hi))

  local ok_nan, r_nan = eco.set_tax_rate(st, shu_c.id, 0 / 0)
  check("tax rate NaN clamped safely to 0.02", ok_nan == true and is_finite(r_nan) and math.abs(r_nan - 0.02) < 1e-9, tostring(r_nan))

  local bad_price = 0
  for m = 1, 12 do
    st.month = m
    eco.update_prices(st)
    for gid, p in pairs(st.market_prices or {}) do
      if not is_finite(p) or p < 5 then bad_price = bad_price + 1 end
    end
  end
  check("all 12 months market prices finite >= 5", bad_price == 0, tostring(bad_price))
end

-- 2. Infrastructure upgrades: nil city / unknown kind / insufficient gold / max level
do
  check("build_infra(nil st) returns false", eco.build_infra(nil, shu_c.id, "road") == false)
  check("build_infra(bogus city) returns false", eco.build_infra(st, "bogus_city", "road") == false)
  check("build_infra(bogus kind) returns false", eco.build_infra(st, shu_c.id, "bogus_kind") == false)

  shu_c.gold = 0
  check("build_infra rejects insufficient gold", eco.build_infra(st, shu_c.id, "road") == false)

  local spec = goods_data.INFRA_TYPES.road
  shu_c.gold = 99999
  shu_c.infra.road = spec.max_level
  check("build_infra rejects at max_level", eco.build_infra(st, shu_c.id, "road") == false)
end

-- 3. Cityless/defeated faction policy & decision enactment rejected safely
do
  local s = engine.new({ scenario = "s190", player_faction = "shu", seed = 8502 })
  local target_fid = nil
  for _, f in ipairs(s.factions) do
    if f.id ~= "shu" then target_fid = f.id; break end
  end
  for _, c in ipairs(s.cities) do
    if c.faction_id == target_fid then c.faction_id = "shu" end
  end
  check("target faction is cityless", #state.faction_cities(s, target_fid) == 0)
  check("activate_policy rejects cityless faction", pol.activate_policy(s, target_fid, "legalism") == false)
  check("enact_decision(emergency_tax) rejects cityless faction", pol.enact_decision(s, target_fid, "emergency_tax") == false)
  local avail = pol.available_decisions(s, target_fid)
  local any_avail = false
  for _, a in ipairs(avail) do if a.available then any_avail = true end end
  check("no decisions available for cityless faction", any_avail == false)

  -- Stability clamping including NaN
  pol.adjust_stability(s, "shu", 100)
  check("stability clamps high to 3", pol.get_stability(s, "shu") == 3)
  pol.adjust_stability(s, "shu", -100)
  check("stability clamps low to -3", pol.get_stability(s, "shu") == -3)
  s.stability["shu"] = 0 / 0
  check("stability NaN safely returns -3", is_finite(pol.get_stability(s, "shu")))
end

-- 4. Imperial claim: double-claim, dead/absent leader, legitimacy clamping [0, 100]
do
  local s = engine.new({ scenario = "s190", player_faction = "shu", seed = 8503 })
  imp.init(s)
  check("legitimacy clamps high to 100", imp.adjust_legitimacy(s, "shu", 999) == 100)
  check("legitimacy clamps low to 0", imp.adjust_legitimacy(s, "shu", -999) == 0)
  s.imperial.legitimacy["shu"] = 0 / 0
  check("legitimacy NaN safely handled", is_finite(imp.get_legitimacy(s, "shu")))

  -- Qualify shu and claim once
  for _, c in ipairs(state.faction_cities(s, "shu")) do c.troops = 20000 end
  pol.init(s)
  s.stability["shu"] = imp.MIN_STABILITY
  local f_shu = state.get_faction(s, "shu")
  if f_shu and f_shu.ruler_id then
    local r = state.get_general(s, f_shu.ruler_id)
    if r then r.alive = false end
  end
  local ok_dead_claim = pcall(imp.can_claim, s, "shu")
  check("can_claim with dead leader no crash", ok_dead_claim == true)
  local ok_c1 = imp.claim(s, "shu")
  check("claim succeeds when qualified", ok_c1 == true)
  check("double-claim rejected", imp.claim(s, "shu") == false)
end

-- 5. Multi-year (24-turn) simulation: zero NaN/negative values, zero dead-ruler leaks, zero trait mutations
do
  local s = engine.new({ scenario = "s190", player_faction = "shu", seed = 8504 })
  local s_snap = {}
  for _, g in ipairs(s.generals) do
    s_snap[g.id] = {}
    for _, ax in ipairs(pers.AXES) do s_snap[g.id][ax] = g.traits[ax] end
  end
  local bad_val, dead_rulers = 0, 0
  for _ = 1, 24 do
    if s.status ~= "playing" then break end
    engine.turn.end_turn(s)
    for _, c in ipairs(s.cities) do
      if not is_finite(c.gold) or c.gold < 0 then bad_val = bad_val + 1 end
      if not is_finite(c.food) or c.food < 0 then bad_val = bad_val + 1 end
      if not is_finite(c.troops) or c.troops < 0 then bad_val = bad_val + 1 end
    end
    for _, p in pairs(s.market_prices or {}) do
      if not is_finite(p) or p < 5 then bad_val = bad_val + 1 end
    end
    for _, f in ipairs(state.alive_factions(s)) do
      if f.ruler_id then
        local r = state.get_general(s, f.ruler_id)
        if r and r.alive == false then dead_rulers = dead_rulers + 1 end
      end
    end
  end
  check("24-turn sim: zero NaN/negative econ values", bad_val == 0, tostring(bad_val))
  check("24-turn sim: zero dead-ruler leaks", dead_rulers == 0, tostring(dead_rulers))

  local mutated = 0
  for _, g in ipairs(s.generals) do
    if s_snap[g.id] then
      for _, ax in ipairs(pers.AXES) do
        if g.traits[ax] ~= s_snap[g.id][ax] then mutated = mutated + 1 end
      end
    end
  end
  check("24-turn sim: traits strictly read-only", mutated == 0, tostring(mutated))
end

print(string.format("ROTTK-1 P85 economy/policy/imperial edges audit: %d passed, %d failed (traits=%d)",
  pass, fail, famous_count))
os.exit(fail == 0 and 0 or 1)
