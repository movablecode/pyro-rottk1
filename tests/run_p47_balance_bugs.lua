-- tests/run_p47_balance_bugs.lua — P47 Cross-Scenario Balance & Bug Audit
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
local imp = engine.imperial
local ideas = engine.ideas
local fp = engine.foreign_policy
local pers = engine.personality

local scenarios = { "s184", "s190", "s200", "s208", "s220", "s234" }

-- 1. Cross-scenario 30-turn economy / ideas / battles / captures audit
for _, sc in ipairs(scenarios) do
  local st = engine.new({ player_faction = "shu", seed = 4700, scenario = sc })
  local snap = {}
  for i, g in ipairs(st.generals) do
    snap[i] = {}
    for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
  end

  for _ = 1, 30 do
    if st.status ~= "playing" then break end
    engine.end_turn(st)
  end

  local zero_g, zero_f, bad_num = 0, 0, 0
  for _, c in ipairs(st.cities) do
    if not is_finite(c.gold) or not is_finite(c.food) or not is_finite(c.troops) then
      bad_num = bad_num + 1
    end
    if (c.gold or 0) == 0 then zero_g = zero_g + 1 end
    if (c.food or 0) == 0 then zero_f = zero_f + 1 end
  end
  check(sc .. " zero NaN/inf/bankrupt/starving cities at T30",
    bad_num == 0 and zero_g == 0 and zero_f == 0,
    string.format("bad=%d zeroG=%d zeroF=%d", bad_num, zero_g, zero_f))

  local ideas_open = 0
  for _, f in ipairs(engine.state.alive_factions(st)) do
    for _, it in ipairs(ideas.list(st, f.id)) do
      if it.unlocked then ideas_open = ideas_open + 1 end
    end
  end
  check(sc .. " AI unlocks ideas naturally by T30", ideas_open > 0, tostring(ideas_open))

  local bat = (st.stats and st.stats.battles) or 0
  local cap = (st.stats and st.stats.captures) or 0
  local rate = (bat > 0) and (cap / bat) or 0
  check(sc .. " healthy battle/capture rate (10%-75%)",
    bat > 0 and cap > 0 and rate >= 0.10 and rate <= 0.75,
    string.format("bat=%d cap=%d rate=%.2f", bat, cap, rate))

  local mutated = 0
  for i, g in ipairs(st.generals) do
    for _, ax in ipairs(pers.AXES) do
      if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
    end
  end
  check(sc .. " traits strictly read-only", mutated == 0, tostring(mutated))
end

-- 2. Foreign policy variance across rulers (s190)
local s_fp = engine.new({ player_faction = "shu", seed = 4700, scenario = "s190" })
local p_shu = fp.profile(s_fp, "shu")
local p_wei = fp.profile(s_fp, "wei")
local p_dong = fp.profile(s_fp, "dong")
check("유비 honor > 조조 honor", p_shu.honor > p_wei.honor, p_shu.honor .. " vs " .. p_wei.honor)
check("조조 aggression > 유비 aggression", p_wei.aggression > p_shu.aggression, p_wei.aggression .. " vs " .. p_shu.aggression)
check("조조 betrayal_risk > 유비 betrayal_risk", p_wei.betrayal_risk > p_shu.betrayal_risk, p_wei.betrayal_risk .. " vs " .. p_shu.betrayal_risk)
check("동탁 aggression > 유비 aggression", p_dong.aggression > p_shu.aggression, p_dong.aggression .. " vs " .. p_shu.aggression)

-- 3. Regression: AI stab=0 deadlock fixed -> dominant AI claims Emperor naturally in s220
local s_imp = engine.new({ player_faction = "shu", seed = 4700, scenario = "s220" })
for _ = 1, 45 do
  if s_imp.status ~= "playing" then break end
  engine.end_turn(s_imp)
end
check("dominant AI breaks stab=0 deadlock and claims Emperor in s220",
  imp.get_emperor(s_imp) ~= nil, "emperor=" .. tostring(imp.get_emperor(s_imp)))
print(string.format("[p47 s220 T45] emperor=%s", tostring(imp.get_emperor(s_imp))))

print(string.format("ROTTK-1 P47 balance & bug audit tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
