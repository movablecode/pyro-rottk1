-- tests/run_p59_succession_audit.lua — P59 Lifecycle Succession & 15-Year Roster Health Audit (65th Suite)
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
  local st = engine.new({ player_faction = "shu", seed = 5900, scenario = sc })
  local snap = {}
  local init_rulers = {}
  for i, g in ipairs(st.generals) do
    snap[i] = {}
    for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
  end
  for _, f in ipairs(st.factions) do
    init_rulers[f.id] = f.ruler_id
  end

  local turns_run = 0
  local ok_run, err_run = pcall(function()
    for t = 1, 180 do
      if st.status ~= "playing" then break end
      engine.end_turn(st)
      turns_run = t
    end
  end)
  check(sc .. " 15-year (180-turn) sim runs cleanly", ok_run == true, tostring(err_run))

  local alive_facs = engine.state.alive_factions(st)
  local dead_rulers, headless, orphan_facs, successions = 0, 0, 0, 0
  for _, f in ipairs(alive_facs) do
    if init_rulers[f.id] and f.ruler_id ~= init_rulers[f.id] then
      successions = successions + 1
    end
    local alive_gens = {}
    for _, g in ipairs(st.generals) do
      if g.faction_id == f.id and g.alive ~= false then
        alive_gens[#alive_gens + 1] = g
      end
    end
    if #alive_gens == 0 then
      orphan_facs = orphan_facs + 1
    end
    if not f.ruler_id then
      headless = headless + 1
    else
      local rg = engine.state.get_general(st, f.ruler_id)
      if not rg or rg.alive == false then
        dead_rulers = dead_rulers + 1
      end
    end
  end

  local dead_or_ret = 0
  for _, g in ipairs(st.generals) do
    if g.alive == false or g.retired then dead_or_ret = dead_or_ret + 1 end
  end

  local bad_lc_log = 0
  for _, ln in ipairs(st.logs or {}) do
    if type(ln) == "string" and (ln:find("[노화]", 1, true) or ln:find("[계승]", 1, true) or ln:find("[은퇴]", 1, true) or ln:find("[서거]", 1, true)) then
      if ln == "" or ln:find(" nil ", 1, true) or ln:find("(nil)", 1, true) then
        bad_lc_log = bad_lc_log + 1
      end
    end
  end

  print(string.format("[p59 %s T%d] alive_fac=%d dead_or_ret=%d successions=%d dead_rulers=%d headless=%d orphan=%d",
    sc, turns_run, #alive_facs, dead_or_ret, successions, dead_rulers, headless, orphan_facs))

  check(sc .. " zero dangling dead ruler_id on living factions", dead_rulers == 0, tostring(dead_rulers))
  check(sc .. " zero headless living factions", headless == 0, tostring(headless))
  check(sc .. " every living faction has >= 1 alive officer", orphan_facs == 0, tostring(orphan_facs))
  check(sc .. " zero malformed lifecycle/succession log lines", bad_lc_log == 0, tostring(bad_lc_log))

  local mutated = 0
  for i, g in ipairs(st.generals) do
    for _, ax in ipairs(pers.AXES) do
      if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
    end
  end
  check(sc .. " traits strictly read-only", mutated == 0, tostring(mutated))
end

print(string.format("ROTTK-1 P59 succession audit tests (65th suite): %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
