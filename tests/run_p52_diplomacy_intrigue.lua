-- tests/run_p52_diplomacy_intrigue.lua — P52 Diplomacy & Intrigue 40-Turn Audit (58th Suite)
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
local dip = engine.diplomacy
local pers = engine.personality

for _, sc in ipairs({ "s190", "s208" }) do
  local st = engine.new({ player_faction = "shu", seed = 5200, scenario = sc })
  local snap = {}
  for i, g in ipairs(st.generals) do
    snap[i] = {}
    for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
  end

  local ok_run, err_run = pcall(function()
    for _ = 1, 40 do
      if st.status ~= "playing" then break end
      engine.end_turn(st)
    end
  end)
  check(sc .. " 40-turn sim completes without error", ok_run == true, tostring(err_run))

  -- 1. Check diplomacy integrity: no self-alliance, no self-relation, relations bounded -100..100
  local self_dip, bad_rel = 0, 0
  for k, v in pairs(st.relations or {}) do
    local a, b = tostring(k):match("^([^|]+)|([^|]+)$")
    if a and b and a == b then self_dip = self_dip + 1 end
    if type(v) ~= "number" or v ~= v or v < -100 or v > 100 then bad_rel = bad_rel + 1 end
  end
  local active_ally, active_truce, dip_entries = 0, 0, 0
  for k, d in pairs(st.diplomacy or {}) do
    dip_entries = dip_entries + 1
    local a, b = tostring(k):match("^([^|]+)|([^|]+)$")
    if a and b and a == b then self_dip = self_dip + 1 end
    if type(d) == "table" then
      if d.alliance and (d.alliance_until or 0) >= (st.turn_count or 0) then active_ally = active_ally + 1 end
      if (d.truce_until or 0) >= (st.turn_count or 0) then active_truce = active_truce + 1 end
    end
  end
  check(sc .. " zero self-alliances/self-relations", self_dip == 0, tostring(self_dip))
  check(sc .. " all relations bounded -100..100", bad_rel == 0, tostring(bad_rel))

  -- 2. Check symmetry via dip.get_relation(st, a, b) == dip.get_relation(st, b, a)
  local asym = 0
  for i = 1, #st.factions do
    for j = i + 1, #st.factions do
      local fa, fb = st.factions[i].id, st.factions[j].id
      if dip.get_relation(st, fa, fb) ~= dip.get_relation(st, fb, fa) then
        asym = asym + 1
      end
    end
  end
  check(sc .. " relations symmetric across all faction pairs", asym == 0, tostring(asym))

  -- 3. Check intrigue logs & active plots
  local intrigue_logs, intrigue_empty = 0, 0
  for _, ev in ipairs(st.emergent_log or {}) do
    if ev.source == "intrigue" then
      intrigue_logs = intrigue_logs + 1
      if type(ev.line) ~= "string" or ev.line == "" then intrigue_empty = intrigue_empty + 1 end
    end
  end
  local plot_count = #(st.active_plots or {})
  local bad_plot = 0
  for _, p in ipairs(st.active_plots or {}) do
    if not p.leader_id or not p.faction_id or type(p.risk) ~= "number" or p.risk < 0 or p.risk > 1 then
      bad_plot = bad_plot + 1
    end
  end
  check(sc .. " all active plots well-formed (risk 0..1)", bad_plot == 0, tostring(bad_plot))
  check(sc .. " zero empty intrigue log lines", intrigue_empty == 0, tostring(intrigue_empty))

  -- 4. Traits strictly read-only
  local mutated = 0
  for i, g in ipairs(st.generals) do
    for _, ax in ipairs(pers.AXES) do
      if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
    end
  end
  check(sc .. " traits strictly read-only", mutated == 0, tostring(mutated))

  print(string.format("[p52 %s] dip_entries=%d active_ally=%d active_truce=%d plots=%d intrigue_logs=%d",
    sc, dip_entries, active_ally, active_truce, plot_count, intrigue_logs))
end

print(string.format("ROTTK-1 P52 diplomacy & intrigue audit tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
