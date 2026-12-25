-- tests/run_p29_diplomacy_audit.lua — P29 Imperial Legitimacy Loop & 5-Year Soak Audit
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
local fp = engine.foreign_policy
local dip = engine.diplomacy
local intr = engine.intrigue
local pers = engine.personality

-- 1. No double-counting of imperial.diplomacy_mod in diplomacy.ai_accepts
local st = engine.new({ player_faction = "shu", seed = 2901, scenario = "s190" })
dip.init(st)
imp.init(st)
imp.adjust_legitimacy(st, "shu", 100, "max_leg") -- legitimacy = 100 -> imp mod = +15
local fp_mod = fp.acceptance_mod(st, "shu", "wei", "alliance")
local imp_mod = imp.diplomacy_mod(st, "shu")
check("high legitimacy yields positive imp_mod", imp_mod == 15, tostring(imp_mod))

-- If imperial mod were double-counted, rel = 45 - fp_mod - 1 would wrongly be ACCEPTED.
local exact_pass = 45 - fp_mod
local exact_fail = exact_pass - 1
dip.add_relation(st, "shu", "wei", -dip.get_relation(st, "shu", "wei") + exact_pass)
check("ai_accepts passes at exact 45 - fp_mod boundary", dip.ai_accepts(st, "shu", "wei", "alliance") == true,
  string.format("rel=%d fp_mod=%d imp_mod=%d", exact_pass, fp_mod, imp_mod))
dip.add_relation(st, "shu", "wei", -dip.get_relation(st, "shu", "wei") + exact_fail)
check("ai_accepts fails at 45 - fp_mod - 1 (no double-counting)", dip.ai_accepts(st, "shu", "wei", "alliance") == false,
  string.format("rel=%d fp_mod=%d imp_mod=%d", exact_fail, fp_mod, imp_mod))

-- 2. Imperial legitimacy measurably shifts rebel_risk in intrigue.eval_plots
local st_r = engine.new({ player_faction = "shu", seed = 2905, scenario = "s190" })
imp.init(st_r)
intr.init_relations(st_r)
local target_g = nil
local shu_f = engine.state.get_faction(st_r, "shu")
for _, g in ipairs(st_r.generals) do
  if g.faction_id == "shu" and g.city_id and (not shu_f or g.id ~= shu_f.ruler_id) then
    local rel = shu_f and shu_f.ruler_id and intr.get_relation(st_r, g.id, shu_f.ruler_id) or nil
    if not rel or rel.kind ~= "sworn" then
      g.loyalty = 35
      target_g = g
      break
    end
  end
end
check("found non-sworn non-ruler officer in shu for rebel_risk test", target_g ~= nil)

local function find_plot(plots, gid)
  for _, p in ipairs(plots) do
    if p.leader_id == gid then return p end
  end
  return nil
end

imp.adjust_legitimacy(st_r, "shu", 100, "high_leg")
local plots_hi = intr.eval_plots(st_r)

imp.adjust_legitimacy(st_r, "shu", -100, "low_leg")
local plots_lo = intr.eval_plots(st_r)

local found_higher = false
local sample_detail = string.format("plots hi=%d lo=%d", #plots_hi, #plots_lo)
for _, plo in ipairs(plots_lo) do
  if plo.faction_id == "shu" then
    local phi = find_plot(plots_hi, plo.leader_id)
    local r_hi = phi and phi.risk or 0
    if plo.risk > r_hi then
      found_higher = true
      sample_detail = string.format("%s hi=%.2f lo=%.2f (plots %d->%d)", plo.leader_name, r_hi, plo.risk, #plots_hi, #plots_lo)
      break
    end
  end
end
check("low legitimacy raises rebel risk vs high legitimacy", found_higher and #plots_lo > #plots_hi, sample_detail)

-- 3. 5-year (60-turn) soak with all subsystems active
local st_s = engine.new({ player_faction = "shu", seed = 2999, scenario = "s190" })
local snap = {}
for i, g in ipairs(st_s.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end
local ok_soak, err_soak = pcall(function()
  for t = 1, 60 do
    if st_s.status ~= "playing" then break end
    engine.end_turn(st_s)
  end
end)
check("5-year (60-turn) soak completes without error", ok_soak == true, tostring(err_soak))

-- Check numeric finiteness (no NaN / inf)
local bad_num = 0
for _, f in ipairs(st_s.factions or {}) do
  local leg = imp.get_legitimacy(st_s, f.id)
  if not is_finite(leg) or leg < 0 or leg > 100 then bad_num = bad_num + 1 end
end
for _, c in ipairs(st_s.cities or {}) do
  for _, k in ipairs({ "gold", "food", "troops", "pop", "unrest" }) do
    if c[k] ~= nil and not is_finite(c[k]) then bad_num = bad_num + 1 end
  end
end
for _, g in ipairs(st_s.generals or {}) do
  if g.loyalty ~= nil and not is_finite(g.loyalty) then bad_num = bad_num + 1 end
end
check("zero NaN/inf across legitimacy, cities, generals after soak", bad_num == 0, tostring(bad_num))

-- Check traits strictly read-only across full 60-turn soak
local mutated = 0
for i, g in ipairs(st_s.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only after 60-turn soak", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P29 diplomacy/imperial audit tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
