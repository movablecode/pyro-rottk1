-- tests/run_p30_ai_balance.lua — P30 AI Faction Tendency & 10-Turn Multi-Scenario Balance Audit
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
local policy = engine.ai_policy
local imp = engine.imperial
local ideas = engine.ideas
local pers = engine.personality

-- 1. Tendency differentiation by leader foreign_policy, legitimacy, and ideas
local st = engine.new({ player_faction = "shu", seed = 3001, scenario = "s190" })
imp.init(st)
ideas.init(st)
local t_shu = policy.faction_tendency(st, "shu")
local t_wei = policy.faction_tendency(st, "wei")
check("faction_tendency returns bounded values",
  t_shu.ratio_delta >= -0.22 and t_shu.ratio_delta <= 0.22 and
  t_shu.attack_mult >= 0.80 and t_shu.attack_mult <= 1.25 and
  t_shu.domestic_mult >= 0.85 and t_shu.domestic_mult <= 1.25)
check("different faction leaders yield distinct aggression/attack tendencies",
  t_shu.aggression ~= t_wei.aggression or t_shu.ratio_delta ~= t_wei.ratio_delta,
  string.format("shu agg=%d delta=%.3f vs wei agg=%d delta=%.3f",
    t_shu.aggression, t_shu.ratio_delta, t_wei.aggression, t_wei.ratio_delta))

-- Legitimacy shift: high leg raises attack_mult & lowers domestic_mult; low leg does opposite
imp.adjust_legitimacy(st, "shu", 100, "high")
local th = policy.faction_tendency(st, "shu")
imp.adjust_legitimacy(st, "shu", -100, "low")
local tl = policy.faction_tendency(st, "shu")
check("high legitimacy boosts attack_mult vs low legitimacy", th.attack_mult > tl.attack_mult,
  string.format("high=%.3f vs low=%.3f", th.attack_mult, tl.attack_mult))
check("low legitimacy boosts domestic_mult vs high legitimacy", tl.domestic_mult > th.domestic_mult,
  string.format("low=%.3f vs high=%.3f", tl.domestic_mult, th.domestic_mult))
check("low legitimacy raises required attack ratio", tl.ratio_delta > th.ratio_delta,
  string.format("low=%.3f vs high=%.3f", tl.ratio_delta, th.ratio_delta))
check("economy_mult reflects faction legitimacy",
  policy.economy_mult(st, "shu") > policy.economy_mult(st))

-- Ideas shift: unlocking martial_drill boosts attack_mult & lowers ratio_delta
local pc = engine.state.faction_cities(st, "shu")[1]
pc.gold = 2000
local pre_idea = policy.faction_tendency(st, "shu")
check("unlock martial_drill succeeds", ideas.unlock(st, "shu", "martial_drill") == true)
local post_idea = policy.faction_tendency(st, "shu")
check("martial_drill raises attack_mult", post_idea.attack_mult > pre_idea.attack_mult,
  string.format("%.3f -> %.3f", pre_idea.attack_mult, post_idea.attack_mult))
check("martial_drill lowers ratio_delta", post_idea.ratio_delta < pre_idea.ratio_delta,
  string.format("%.3f -> %.3f", pre_idea.ratio_delta, post_idea.ratio_delta))

-- 2. 10-turn multi-scenario balance audit (s184, s190, s208)
local scenarios = { "s184", "s190", "s208" }
for _, sc in ipairs(scenarios) do
  local s = engine.new({ player_faction = "shu", seed = 3010, scenario = sc })
  local snap = {}
  for i, g in ipairs(s.generals) do
    snap[i] = {}
    for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
  end

  local ok_run, err_run = pcall(function()
    for _ = 1, 10 do
      if s.status ~= "playing" then break end
      engine.end_turn(s)
    end
  end)
  check(sc .. " 10-turn audit runs cleanly", ok_run == true, tostring(err_run))

  local total_gold, total_food, total_troops = 0, 0, 0
  local bad_num = 0
  for _, c in ipairs(s.cities or {}) do
    for _, k in ipairs({ "gold", "food", "troops", "pop", "unrest" }) do
      if c[k] ~= nil and (not is_finite(c[k]) or c[k] < 0) then bad_num = bad_num + 1 end
    end
    total_gold = total_gold + (c.gold or 0)
    total_food = total_food + (c.food or 0)
    total_troops = total_troops + (c.troops or 0)
  end
  local battles = (s.stats and s.stats.battles) or 0
  local turns = math.max(1, s.turn_count or 1)
  check(sc .. " all resources positive/finite", bad_num == 0 and total_gold > 0 and total_troops > 0,
    string.format("bad=%d gold=%d troops=%d", bad_num, total_gold, total_troops))

  local mutated = 0
  for i, g in ipairs(s.generals) do
    for _, ax in ipairs(pers.AXES) do
      if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
    end
  end
  check(sc .. " traits strictly read-only after 10 turns", mutated == 0, tostring(mutated))

  print(string.format("  [balance %s] turns=%d gold=%d food=%d troops=%d battles/turn=%.2f",
    sc, s.turn_count or 0, total_gold, total_food, total_troops, battles / turns))
end

print(string.format("ROTTK-1 P30 AI balance audit tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
