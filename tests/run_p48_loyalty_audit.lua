-- tests/run_p48_loyalty_audit.lua — P48 Loyalty Tension & Live Systems Audit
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

for _, sc in ipairs({ "s190", "s208" }) do
  local st = engine.new({ player_faction = "shu", seed = 4800, scenario = sc })
  local snap = {}
  for i, g in ipairs(st.generals) do
    snap[i] = {}
    for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
  end
  local p0 = st.market_prices and st.market_prices.rice or 10
  local age0 = st.generals[1] and st.generals[1].age or 0

  for _ = 1, 30 do
    if st.status ~= "playing" then break end
    engine.end_turn(st)
  end

  local loy_sum, loy_n, loy_min, loy_max = 0, 0, 999, -1
  local dev_sum, dev_n, amb_sum, amb_n = 0, 0, 0, 0
  local dead_ret = 0
  for _, g in ipairs(st.generals) do
    if g.alive == false or g.retired then dead_ret = dead_ret + 1 end
    if g.faction_id and g.alive ~= false then
      local l = g.loyalty or 0
      loy_sum = loy_sum + l
      loy_n = loy_n + 1
      if l < loy_min then loy_min = l end
      if l > loy_max then loy_max = l end
      local t = pers.get(g)
      if t.principle >= 72 and t.suspicion <= 45 then
        dev_sum = dev_sum + l; dev_n = dev_n + 1
      elseif t.suspicion >= 65 and t.principle <= 45 then
        amb_sum = amb_sum + l; amb_n = amb_n + 1
      end
    end
  end
  local avg_loy = loy_sum / math.max(1, loy_n)
  local dev_avg = dev_sum / math.max(1, dev_n)
  local amb_avg = amb_sum / math.max(1, amb_n)

  local strata_moved = 0
  for _, c in ipairs(st.cities) do
    if c.strata and math.abs(c.strata.merchants - 0.20) > 0.001 then strata_moved = strata_moved + 1 end
  end

  print(string.format("[p48 %s] avgLoy=%.1f range=%d..%d dev=%.1f amb=%.1f enc=%d emg=%d plots=%d dead/ret=%d strata=%d/%d age=%d->%d rice=%d->%d",
    sc, avg_loy, loy_min, loy_max, dev_avg, amb_avg,
    #(st.encounter_log or {}), #(st.emergent_log or {}), #(st.active_plots or {}),
    dead_ret, strata_moved, #st.cities, age0, st.generals[1] and st.generals[1].age or 0,
    p0, st.market_prices and st.market_prices.rice or 0))

  check(sc .. " loyalty no longer flatly saturated at 99+", avg_loy < 96, string.format("%.1f", avg_loy))
  check(sc .. " devoted retainers stay more loyal than suspicious/low-principle officers",
    dev_n == 0 or amb_n == 0 or dev_avg > amb_avg,
    string.format("dev=%.1f (n=%d) vs amb=%.1f (n=%d)", dev_avg, dev_n, amb_avg, amb_n))
  check(sc .. " encounters firing (> 0)", #(st.encounter_log or {}) > 0)
  check(sc .. " emergent events firing (> 0)", #(st.emergent_log or {}) > 0)
  check(sc .. " economy strata active", strata_moved > 0)
  check(sc .. " lifecycle ages officers", (st.generals[1].age or 0) > age0)

  local mutated = 0
  for i, g in ipairs(st.generals) do
    for _, ax in ipairs(pers.AXES) do
      if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
    end
  end
  check(sc .. " traits strictly read-only", mutated == 0, tostring(mutated))
end

print(string.format("ROTTK-1 P48 loyalty & live systems audit tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
