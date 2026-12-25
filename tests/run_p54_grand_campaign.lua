-- tests/run_p54_grand_campaign.lua — P54 60th Suite: Unified Grand Campaign Audit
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
local pers = engine.personality
local imp = engine.imperial
local ideas = engine.ideas
local save = engine.save
local pol = engine.policy

local total_ally_turns = 0
for _, sc in ipairs({ "s190", "s208" }) do
  local st = engine.new({ player_faction = "shu", seed = 5400, scenario = sc })
  local snap = {}
  for i, g in ipairs(st.generals) do
    snap[i] = {}
    for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
  end
  local ruler_ids = {}
  for _, f in ipairs(st.factions) do
    if f.ruler_id then ruler_ids[f.ruler_id] = f.id end
  end

  local ally_turns, truce_turns = 0, 0
  local rice_min, rice_max = 999, -1
  local max_stab = 0
  local leg_moved = false
  local init_leg = {}
  for _, f in ipairs(st.factions) do init_leg[f.id] = imp.get_legitimacy(st, f.id) end

  local turns_run = 0
  local ok_run, err_run = pcall(function()
    for t = 1, 60 do
      if st.status ~= "playing" then break end
      engine.end_turn(st)
      turns_run = t

      for _, d in pairs(st.diplomacy or {}) do
        if type(d) == "table" then
          if d.alliance and (d.alliance_until or 0) >= (st.turn_count or 0) then ally_turns = ally_turns + 1 end
          if (d.truce_until or 0) >= (st.turn_count or 0) then truce_turns = truce_turns + 1 end
        end
      end
      local rp = st.market_prices and st.market_prices.rice
      if rp then
        if rp < rice_min then rice_min = rp end
        if rp > rice_max then rice_max = rp end
      end
      for _, f in ipairs(engine.state.alive_factions(st)) do
        local sv = pol and pol.get_stability and pol.get_stability(st, f.id) or (st.stability and st.stability[f.id] or 0)
        if sv > max_stab then max_stab = sv end
        if imp.get_legitimacy(st, f.id) ~= init_leg[f.id] then leg_moved = true end
      end

      if t == 30 then
        local loaded, lerr = save.loads(save.dumps(st))
        check(sc .. " T30 save/load round-trip succeeds", loaded ~= nil, tostring(lerr))
        st = loaded
      end
    end
  end)
  check(sc .. " 60-turn grand campaign runs cleanly", ok_run == true, tostring(err_run))

  -- 1. War & captures
  local bat = (st.stats and st.stats.battles) or 0
  local cap = (st.stats and st.stats.captures) or 0
  check(sc .. " war & captures active", bat > 0 and cap > 0, string.format("bat=%d cap=%d", bat, cap))

  -- 2. Diplomacy
  local self_dip, bad_rel = 0, 0
  for k, v in pairs(st.relations or {}) do
    local a, b = tostring(k):match("^([^|]+)|([^|]+)$")
    if a and b and a == b then self_dip = self_dip + 1 end
    if not is_finite(v) or v < -100 or v > 100 then bad_rel = bad_rel + 1 end
  end
  check(sc .. " truces active", truce_turns > 0, tostring(truce_turns))
  total_ally_turns = total_ally_turns + ally_turns
  check(sc .. " diplomacy clean & bounded", self_dip == 0 and bad_rel == 0)

  -- 3. Loyalty equilibrium
  local loy_sum, loy_n, dev_sum, dev_n, amb_sum, amb_n, rdef = 0, 0, 0, 0, 0, 0, 0
  for _, g in ipairs(st.generals) do
    if g.faction_id and g.alive ~= false then
      local l = g.loyalty or 0
      loy_sum = loy_sum + l; loy_n = loy_n + 1
      local t = pers.get(g)
      if t.principle >= 72 and t.suspicion <= 45 then dev_sum = dev_sum + l; dev_n = dev_n + 1
      elseif t.suspicion >= 65 and t.principle <= 45 then amb_sum = amb_sum + l; amb_n = amb_n + 1 end
    end
  end
  for _, f in ipairs(st.factions) do
    if f.ruler_id and ruler_ids[f.ruler_id] and ruler_ids[f.ruler_id] ~= f.id then rdef = rdef + 1 end
  end
  local avg_loy = loy_sum / math.max(1, loy_n)
  local dev_avg = dev_sum / math.max(1, dev_n)
  local amb_avg = amb_sum / math.max(1, amb_n)
  check(sc .. " loyalty avg in 65..88", avg_loy >= 65 and avg_loy <= 88, string.format("%.1f", avg_loy))
  check(sc .. " devoted > suspicious loyalty", dev_n == 0 or amb_n == 0 or dev_avg > amb_avg,
    string.format("dev=%.1f amb=%.1f", dev_avg, amb_avg))
  check(sc .. " zero ruler defections", rdef == 0, tostring(rdef))

  -- 4. Imperial & AI stability
  check(sc .. " imperial legitimacy moves cleanly", leg_moved == true)
  check(sc .. " AI stability rises >= 1 when qualified", max_stab >= 1, tostring(max_stab))

  -- 5. Ideas
  local ideas_open = 0
  for _, f in ipairs(st.factions) do
    for _, it in ipairs(ideas.list(st, f.id)) do
      if it.unlocked then ideas_open = ideas_open + 1 end
    end
  end
  check(sc .. " ideas unlocked > 0", ideas_open > 0, tostring(ideas_open))

  -- 6. Narrative
  local emg_n, enc_n, emg_empty, enc_empty = #(st.emergent_log or {}), #(st.encounter_log or {}), 0, 0
  for _, ev in ipairs(st.emergent_log or {}) do if (ev.line or "") == "" then emg_empty = emg_empty + 1 end end
  for _, ev in ipairs(st.encounter_log or {}) do if (ev.title or "") == "" then enc_empty = enc_empty + 1 end end
  check(sc .. " narrative active & zero empty lines",
    emg_n > 0 and enc_n > 0 and emg_empty == 0 and enc_empty == 0,
    string.format("emg=%d enc=%d empty=%d/%d", emg_n, enc_n, emg_empty, enc_empty))

  -- 7. Economy & market
  local bad_num = 0
  for _, c in ipairs(st.cities) do
    for _, k in ipairs({ "gold", "food", "troops", "pop", "unrest" }) do
      if c[k] ~= nil and (not is_finite(c[k]) or c[k] < 0) then bad_num = bad_num + 1 end
    end
  end
  check(sc .. " market fluctuates & zero NaN/negative stats",
    rice_max > rice_min and bad_num == 0,
    string.format("rice=%d..%d bad=%d", rice_min, rice_max, bad_num))

  -- 8. Read-only traits
  local mutated = 0
  for i, g in ipairs(st.generals) do
    for _, ax in ipairs(pers.AXES) do
      if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
    end
  end
  check(sc .. " traits strictly read-only", mutated == 0, tostring(mutated))

  print(string.format("[grand %s T%d] bat=%d cap=%d allyT=%d truceT=%d loy=%.1f(dev=%.1f/amb=%.1f) stab=%d ideas=%d emp=%s enc=%d emg=%d rice=%d..%d",
    sc, turns_run, bat, cap, ally_turns, truce_turns, avg_loy, dev_avg, amb_avg,
    max_stab, ideas_open, tostring(imp.get_emperor(st)), enc_n, emg_n, rice_min, rice_max))
end

check("AI-to-AI alliances active across campaign audit", total_ally_turns > 0, tostring(total_ally_turns))

print(string.format("ROTTK-1 P54 grand campaign audit (60th suite): %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
