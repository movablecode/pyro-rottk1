-- tests/run_p88_trade_domain_edges.lua — P88: Trade, Domain & AI Policy Edge-Case Audit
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
local trade = require("engine.trade")
local domain = require("engine.domain")
local aipol = require("engine.ai_policy")
local state = engine.state
local pers = engine.personality
local traits_data = require("data.traits")

local famous_count = 0
for _ in pairs(traits_data.FAMOUS or {}) do famous_count = famous_count + 1 end
check("data.traits FAMOUS count == 129", famous_count == 129, tostring(famous_count))

local st = engine.new({ scenario = "s190", player_faction = "shu", seed = 8801 })
local snap = {}
for _, g in ipairs(st.generals) do
  snap[g.id] = {}
  for _, ax in ipairs(pers.AXES) do snap[g.id][ax] = g.traits[ax] end
end

local shu_c = state.faction_cities(st, "shu")[1]
local shu_g = state.city_generals(st, shu_c.id, "shu")[1]

-- 1. engine/trade.lua edge cases
do
  check("trade(nil st) returns false", trade.trade(nil, shu_c.id, "shu") == false)
  check("trade(bogus city) returns false", trade.trade(st, "bogus_city", "shu") == false)
  check("trade(wrong faction) returns false", trade.trade(st, shu_c.id, "wei") == false)
  check("trade.tick(nil st) safe no-op", pcall(trade.tick, nil) == true)

  -- Unowned city trade rejected
  local orig_fid = shu_c.faction_id
  shu_c.faction_id = nil
  check("trade rejects unowned city", trade.trade(st, shu_c.id, nil) == false)
  shu_c.faction_id = orig_fid

  -- Valid trade works once and rejects double-trade same turn
  shu_c.acted = false
  local g0 = shu_c.gold
  local ok_t1 = trade.trade(st, shu_c.id, "shu")
  check("valid trade succeeds", ok_t1 == true and shu_c.gold >= g0)
  check("double-trade same turn rejected", trade.trade(st, shu_c.id, "shu") == false)
end

-- 2. engine/domain.lua edge cases
do
  check("domain.init(nil st) safe no-op", pcall(domain.init, nil) == true)
  check("domain.pacify(nil st) returns false", domain.pacify(nil, shu_c.id, "shu") == false)
  check("domain.set_tax(nil st) returns false", domain.set_tax(nil, shu_c.id, 20) == false)
  check("domain.set_food_policy(nil st) returns false", domain.set_food_policy(nil, shu_c.id, "normal") == false)
  check("domain.appoint(nil st) returns false", domain.appoint(nil, "shu", "chancellor", shu_g.id) == false)
  check("domain.tick(nil st) safe no-op", pcall(domain.tick, nil) == true)

  -- Tax clamping including NaN & extreme values
  local ok_neg = domain.set_tax(st, shu_c.id, -50)
  check("domain.set_tax clamps negative to TAX_MIN", ok_neg == true and shu_c.tax == domain.TAX_MIN, tostring(shu_c.tax))
  local ok_hi = domain.set_tax(st, shu_c.id, 999)
  check("domain.set_tax clamps high to TAX_MAX", ok_hi == true and shu_c.tax == domain.TAX_MAX, tostring(shu_c.tax))
  local ok_nan = domain.set_tax(st, shu_c.id, 0 / 0)
  check("domain.set_tax handles NaN safely", ok_nan == true and is_finite(shu_c.tax) and shu_c.tax >= domain.TAX_MIN and shu_c.tax <= domain.TAX_MAX, tostring(shu_c.tax))

  -- Dead officer cannot be appointed to court office
  shu_g.alive = false
  check("domain.appoint rejects dead officer", domain.appoint(st, "shu", "chancellor", shu_g.id) == false)
  shu_g.alive = true
  check("domain.appoint rejects bogus office", domain.appoint(st, "shu", "bogus_office", shu_g.id) == false)
  check("domain.appoint rejects wrong faction", domain.appoint(st, "wei", "chancellor", shu_g.id) == false)
  check("domain.appoint valid officer succeeds", domain.appoint(st, "shu", "chancellor", shu_g.id) == true)
  check("domain.office_bonus returns positive bonus", domain.office_bonus(st, "shu", "pol") > 0)

  -- Unowned city handled cleanly during domain.tick
  local un_c = st.cities[#st.cities]
  local saved_f = un_c.faction_id
  un_c.faction_id = nil
  check("domain.tick handles unowned city cleanly", pcall(domain.tick, st) == true)
  un_c.faction_id = saved_f
end

-- 3. engine/ai_policy.lua edge cases (nil st, cityless/dead-leader factions)
do
  check("ai_policy.profile(nil st) returns table", type(aipol.profile(nil)) == "table")
  check("ai_policy.threat_of(nil st) returns 0", aipol.threat_of(nil, "shu") == 0)
  check("ai_policy.biggest_threat(nil st) returns nil", aipol.biggest_threat(nil, "shu") == nil)
  check("ai_policy.diplomacy_turn(nil st) safe nil", aipol.diplomacy_turn(nil, "shu") == nil)

  local s = engine.new({ scenario = "s190", player_faction = "shu", seed = 8802 })
  local target_fid = nil
  for _, f in ipairs(s.factions) do
    if f.id ~= "shu" then target_fid = f.id; break end
  end
  for _, c in ipairs(s.cities) do
    if c.faction_id == target_fid then c.faction_id = "shu" end
  end
  local tf = state.get_faction(s, target_fid)
  local tr = tf and tf.ruler_id and state.get_general(s, tf.ruler_id)
  if tr then tr.alive = false end

  check("ai_policy.diplomacy_turn on cityless/dead-leader faction no crash",
    pcall(aipol.diplomacy_turn, s, target_fid) == true)
  local tend = aipol.faction_tendency(s, target_fid)
  check("ai_policy.faction_tendency finite on cityless/dead-leader faction",
    type(tend) == "table" and is_finite(tend.attack_mult) and is_finite(tend.domestic_mult))
end

-- 4. Multi-year (24-turn) simulation: zero NaN/negative resources, zero trait mutations
do
  local s = engine.new({ scenario = "s190", player_faction = "shu", seed = 8803 })
  local s_snap = {}
  for _, g in ipairs(s.generals) do
    s_snap[g.id] = {}
    for _, ax in ipairs(pers.AXES) do s_snap[g.id][ax] = g.traits[ax] end
  end

  local bad = 0
  for _ = 1, 24 do
    if s.status ~= "playing" then break end
    engine.turn.end_turn(s)
    for _, c in ipairs(s.cities) do
      if not is_finite(c.gold) or c.gold < 0 then bad = bad + 1 end
      if not is_finite(c.food) or c.food < 0 then bad = bad + 1 end
      if not is_finite(c.troops) or c.troops < 0 then bad = bad + 1 end
    end
  end
  check("24-turn sim: zero NaN/negative resources", bad == 0, tostring(bad))

  local mutated = 0
  for _, g in ipairs(s.generals) do
    for _, ax in ipairs(pers.AXES) do
      if g.traits[ax] ~= s_snap[g.id][ax] then mutated = mutated + 1 end
    end
  end
  check("24-turn sim: traits strictly read-only", mutated == 0, tostring(mutated))
end

print(string.format("ROTTK-1 P88 trade/domain/ai_policy edges audit: %d passed, %d failed (traits=%d)",
  pass, fail, famous_count))
os.exit(fail == 0 and 0 or 1)
