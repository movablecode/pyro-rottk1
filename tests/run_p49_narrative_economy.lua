-- tests/run_p49_narrative_economy.lua — P49 Loyalty/Market/Narrative Variety Audit (55th Suite)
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
local pers = engine.personality
local intr = engine.intrigue

for _, sc in ipairs({ "s190", "s208" }) do
  local st = engine.new({ player_faction = "shu", seed = 4900, scenario = sc })
  local snap = {}
  for i, g in ipairs(st.generals) do
    snap[i] = {}
    for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
  end
  local ruler_ids = {}
  for _, f in ipairs(st.factions) do
    if f.ruler_id then ruler_ids[f.ruler_id] = f.id end
  end

  local rice_min, rice_max = 999, -1
  for _ = 1, 60 do
    if st.status ~= "playing" then break end
    engine.end_turn(st)
    local rp = st.market_prices and st.market_prices.rice
    if rp then
      if rp < rice_min then rice_min = rp end
      if rp > rice_max then rice_max = rp end
    end
  end

  -- 1. Market prices fluctuate seasonally
  check(sc .. " market_prices.rice fluctuates over 60 turns",
    rice_max > rice_min and rice_min >= 5 and rice_max <= 25,
    string.format("rice=%d..%d", rice_min, rice_max))

  -- 2. Loyalty bounds & zero ruler defections
  local loy0, loy100, rdef = 0, 0, 0
  for _, g in ipairs(st.generals) do
    if g.faction_id and g.alive ~= false then
      if (g.loyalty or 0) == 0 then loy0 = loy0 + 1 end
      if (g.loyalty or 0) == 100 then loy100 = loy100 + 1 end
    end
  end
  for _, f in ipairs(st.factions) do
    if f.ruler_id and ruler_ids[f.ruler_id] and ruler_ids[f.ruler_id] ~= f.id then
      rdef = rdef + 1
    end
  end
  check(sc .. " no officer unfairly stuck at loyalty 0", loy0 == 0, tostring(loy0))
  check(sc .. " loyalty not universally saturated at 100", loy100 <= 25, tostring(loy100))
  check(sc .. " zero ruler defections", rdef == 0, tostring(rdef))

  -- 3. Narrative variety (emergent_log & encounter_log)
  local emg_tot = #(st.emergent_log or {})
  local emg_counts, emg_max, emg_empty = {}, 0, 0
  for _, ev in ipairs(st.emergent_log or {}) do
    local s = ev.line or ""
    if s == "" then
      emg_empty = emg_empty + 1
    else
      emg_counts[s] = (emg_counts[s] or 0) + 1
      if emg_counts[s] > emg_max then emg_max = emg_counts[s] end
    end
  end
  check(sc .. " emergent_log populated & zero empty lines", emg_tot > 0 and emg_empty == 0,
    string.format("tot=%d empty=%d", emg_tot, emg_empty))
  check(sc .. " emergent_log top line <= 30% of log",
    emg_tot == 0 or (emg_max / emg_tot) <= 0.30,
    string.format("max=%d/%d (%.1f%%)", emg_max, emg_tot, emg_tot > 0 and emg_max * 100 / emg_tot or 0))

  local enc_tot = #(st.encounter_log or {})
  local enc_empty = 0
  local enc_kinds = {}
  for _, ev in ipairs(st.encounter_log or {}) do
    if (ev.title or "") == "" then enc_empty = enc_empty + 1 end
    enc_kinds[ev.kind or ev.title or "?"] = true
  end
  local kind_n = 0
  for _ in pairs(enc_kinds) do kind_n = kind_n + 1 end
  check(sc .. " encounter_log populated, non-empty, diverse kinds",
    enc_tot > 0 and enc_empty == 0 and kind_n >= 2,
    string.format("tot=%d empty=%d kinds=%d", enc_tot, enc_empty, kind_n))

  -- 4. Traits strictly read-only
  local mutated = 0
  for i, g in ipairs(st.generals) do
    for _, ax in ipairs(pers.AXES) do
      if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
    end
  end
  check(sc .. " traits strictly read-only", mutated == 0, tostring(mutated))

  print(string.format("[p49 %s] rice=%d..%d loy0=%d loy100=%d rdef=%d emg=%d(max=%d %.0f%%) enc=%d(kinds=%d)",
    sc, rice_min, rice_max, loy0, loy100, rdef,
    emg_tot, emg_max, emg_tot > 0 and emg_max * 100 / emg_tot or 0,
    enc_tot, kind_n))
end

-- 5. Direct loyalty <-> plot risk interplay check
local st_l = engine.new({ player_faction = "shu", seed = 4950, scenario = "s190" })
local test_g = nil
for _, g in ipairs(st_l.generals) do
  local f = g.faction_id and engine.state.get_faction(st_l, g.faction_id)
  if f and g.city_id and g.id ~= f.ruler_id then
    local rel = f.ruler_id and intr.get_relation(st_l, g.id, f.ruler_id) or nil
    if not rel or (rel.kind ~= "sworn" and rel.kind ~= "friend") then
      local t = pers.get(g)
      if t.suspicion >= 60 or t.dominance >= 60 then
        test_g = g; break
      end
    end
  end
end
check("found non-ruler test officer", test_g ~= nil)
local function find_plot(plots, gid)
  for _, p in ipairs(plots) do if p.leader_id == gid then return p end end
  return nil
end
test_g.loyalty = 15
local p_low = find_plot(intr.eval_plots(st_l), test_g.id)
test_g.loyalty = 95
local p_high = find_plot(intr.eval_plots(st_l), test_g.id)
check("low loyalty raises plot risk vs high loyalty",
  (p_low and p_low.risk or 0) > (p_high and p_high.risk or 0),
  string.format("low=%.2f high=%.2f", p_low and p_low.risk or 0, p_high and p_high.risk or 0))

print(string.format("ROTTK-1 P49 narrative & economy tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
