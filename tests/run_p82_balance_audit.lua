-- tests/run_p82_balance_audit.lua — P82: Long-Horizon (36-turn) Balance & AI Competitiveness Audit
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
local state = engine.state
local pers = engine.personality
local imp = engine.imperial
local ideas = engine.ideas
local traits_data = require("data.traits")

local famous_count = 0
for _ in pairs(traits_data.FAMOUS or {}) do famous_count = famous_count + 1 end
check("data.traits FAMOUS count == 129", famous_count == 129, tostring(famous_count))

local SCENARIOS = {
  { id = "s190", pf = "shu", seed = 8201 },
  { id = "s200", pf = "shu", seed = 8202 },
  { id = "s208", pf = "shu", seed = 8203 },
  { id = "s220", pf = "shu", seed = 8204 },
}

local total_progression = 0

for _, sc in ipairs(SCENARIOS) do
  local st = engine.new({ scenario = sc.id, player_faction = sc.pf, seed = sc.seed })
  local snap = {}
  for _, g in ipairs(st.generals or {}) do
    snap[g.id] = {}
    for _, ax in ipairs(pers.AXES) do snap[g.id][ax] = g.traits and g.traits[ax] end
  end

  local bad_econ, dead_rulers = 0, 0
  local alive_at_12 = 0
  local ally_turns = 0

  for t = 1, 36 do
    if st.status ~= "playing" then break end
    engine.turn.end_turn(st)

    for _, c in ipairs(st.cities or {}) do
      if not is_finite(c.gold) or c.gold < 0 then bad_econ = bad_econ + 1 end
      if not is_finite(c.food) or c.food < 0 then bad_econ = bad_econ + 1 end
      if not is_finite(c.troops) or c.troops < 0 then bad_econ = bad_econ + 1 end
    end

    local alive_f = state.alive_factions(st)
    for _, f in ipairs(alive_f) do
      if f.ruler_id then
        local r = state.get_general(st, f.ruler_id)
        if r and r.alive == false then dead_rulers = dead_rulers + 1 end
      end
    end

    for _, d in pairs(st.diplomacy or {}) do
      if type(d) == "table" and d.alliance and (d.alliance_until or 0) >= (st.turn_count or 0) then
        ally_turns = ally_turns + 1
      end
    end

    if t == 12 then
      alive_at_12 = #alive_f
    end
  end

  -- Loyalty mean over alive officers
  local loy_sum, loy_n = 0, 0
  for _, g in ipairs(st.generals or {}) do
    if g.alive ~= false then
      loy_sum = loy_sum + (tonumber(g.loyalty) or 70)
      loy_n = loy_n + 1
    end
  end
  local loy_mean = (loy_n > 0) and (loy_sum / loy_n) or 70

  -- Unlocked ideas total
  local idea_total = 0
  for _, f in ipairs(st.factions or {}) do
    for _, it in ipairs(ideas.list(st, f.id)) do
      if it.unlocked then idea_total = idea_total + 1 end
    end
  end

  local battles = (st.stats and st.stats.battles) or 0
  local captures = (st.stats and st.stats.captures) or 0
  local emperor = imp.get_emperor(st)

  total_progression = total_progression + battles + captures + ally_turns + idea_total + (emperor and 1 or 0)

  -- Trait immutability
  local mutated = 0
  for _, g in ipairs(st.generals or {}) do
    local sn = snap[g.id]
    if sn then
      for _, ax in ipairs(pers.AXES) do
        if (g.traits and g.traits[ax]) ~= sn[ax] then mutated = mutated + 1 end
      end
    end
  end

  print(string.format("[p82 %s] status=%s turns=%d alive12=%d bat=%d cap=%d ally_t=%d emp=%s ideas=%d loy=%.2f bad=%d dead=%d mut=%d",
    sc.id, tostring(st.status), st.turn_count or 0, alive_at_12, battles, captures, ally_turns,
    tostring(emperor), idea_total, loy_mean, bad_econ, dead_rulers, mutated))

  check(sc.id .. " zero NaN/negative gold/food/troops", bad_econ == 0, tostring(bad_econ))
  check(sc.id .. " zero dead-ruler leaks", dead_rulers == 0, tostring(dead_rulers))
  check(sc.id .. " multiple factions alive after turn 12", alive_at_12 >= 2, tostring(alive_at_12))
  check(sc.id .. " loyalty mean strictly inside (30, 95)", loy_mean > 30 and loy_mean < 95,
    string.format("%.2f", loy_mean))
  check(sc.id .. " traits immutable (0 mutations)", mutated == 0, tostring(mutated))
end

check("non-zero progression across the 4 scenarios", total_progression > 0, tostring(total_progression))

print(string.format("ROTTK-1 P82 balance audit: %d passed, %d failed (scenarios=%d, traits=%d)",
  pass, fail, #SCENARIOS, famous_count))
os.exit(fail == 0 and 0 or 1)
