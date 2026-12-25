-- tests/run_p74_policy_economy.lua — P74 Policy/Decision Effects & Economy Bounds Audit (78th Suite)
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
local pol = engine.policy
local imp = engine.imperial
local pers = engine.personality

-- 1. Enact every decision from engine.policy.DECISIONS on a fresh s190 state
local decisions_tested = 0
for _, dec in ipairs(pol.DECISIONS or {}) do
  local st = engine.new({ player_faction = "shu", seed = 7400, scenario = "s190" })
  pol.init(st)
  -- Give ample gold/food and ensure min_cities if needed
  local cnt = 0
  for _, c in ipairs(st.cities) do
    if c.faction_id == "shu" then
      c.gold = 10000; c.food = 10000; c.unrest = 35; cnt = cnt + 1
    end
  end
  if (dec.min_cities or 0) > cnt then
    for _, c in ipairs(st.cities) do
      if cnt >= dec.min_cities then break end
      if c.faction_id ~= "shu" then
        c.faction_id = "shu"; c.gold = 10000; c.food = 10000; c.unrest = 35; cnt = cnt + 1
      end
    end
  end
  -- Inject a dead officer to verify zero loyalty mutation on dead officers
  local dead_g = {
    id = "p74_dead_" .. dec.id, name = "고인테스트", faction_id = "shu",
    city_id = engine.state.faction_cities(st, "shu")[1].id,
    alive = false, loyalty = 40,
    stats = { war = 50, int = 50, pol = 50, ldr = 50, cha = 50 },
    traits = { social = 50, daring = 50, cold = 50, principle = 50, dominance = 50, suspicion = 50 },
  }
  st.generals[#st.generals + 1] = dead_g

  local ok_d, res_d, err_d = pcall(pol.enact_decision, st, "shu", dec.id)
  check("decision " .. dec.id .. " executes without error", ok_d == true and res_d == true, tostring(err_d or res_d))
  check("decision " .. dec.id .. " never mutates dead officer loyalty", dead_g.loyalty == 40, tostring(dead_g.loyalty))

  local bad = 0
  for _, c in ipairs(st.cities) do
    for _, k in ipairs({ "gold", "food", "troops", "unrest" }) do
      if c[k] ~= nil and (not is_finite(c[k]) or c[k] < 0) then bad = bad + 1 end
    end
  end
  local stab = pol.get_stability(st, "shu")
  if not is_finite(stab) or stab < -3 or stab > 3 then bad = bad + 1 end
  check("decision " .. dec.id .. " keeps stats/stability bounded", bad == 0, tostring(bad))
  decisions_tested = decisions_tested + 1
end
check("tested >= 4 decisions", decisions_tested >= 4, tostring(decisions_tested))

-- 2. Adopt policies + advance 20 turns on s190
local st2 = engine.new({ player_faction = "shu", seed = 7444, scenario = "s190" })
local snap = {}
for i, g in ipairs(st2.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end
pol.init(st2)
local adopted = 0
for _, p in ipairs(pol.POLICIES or {}) do
  if adopted >= (pol.MAX_POLICIES or 2) then break end
  local ok_a, res_a = pcall(pol.activate_policy, st2, "shu", p.id)
  if ok_a and res_a then adopted = adopted + 1 end
end
check("adopted max policies cleanly", adopted >= 1, tostring(adopted))

for _ = 1, 20 do
  if st2.status ~= "playing" then break end
  engine.end_turn(st2)
end

local bad_after = 0
for _, c in ipairs(st2.cities) do
  for _, k in ipairs({ "gold", "food", "troops", "pop", "unrest" }) do
    if c[k] ~= nil and (not is_finite(c[k]) or c[k] < 0) then bad_after = bad_after + 1 end
  end
end
for _, f in ipairs(st2.factions) do
  local sv = pol.get_stability(st2, f.id)
  local lv = imp.get_legitimacy(st2, f.id)
  if not is_finite(sv) or sv < -3 or sv > 3 then bad_after = bad_after + 1 end
  if not is_finite(lv) or lv < 0 or lv > 100 then bad_after = bad_after + 1 end
end
check("20 turns after policies stay healthy & bounded", bad_after == 0, tostring(bad_after))

local mutated = 0
for i, g in ipairs(st2.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only", mutated == 0, tostring(mutated))

print(string.format("[p74] decisions_tested=%d policies_adopted=%d", decisions_tested, adopted))
print(string.format("ROTTK-1 P74 policy & economy tests (78th suite): %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
