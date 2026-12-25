-- tests/run_p40_stress_soak.lua — P40 20-Year (240-Turn) Long-Horizon Stress Soak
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

local scenarios = { "s184", "s220" }

for _, sc in ipairs(scenarios) do
  local st = engine.new({ player_faction = "shu", seed = 4040, scenario = sc })
  local snap = {}
  for i, g in ipairs(st.generals) do
    snap[i] = {}
    for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
  end

  local ok_run, err_run = pcall(function()
    for _ = 1, 240 do
      if st.status ~= "playing" then break end
      engine.end_turn(st)
    end
  end)
  check(sc .. " 240-turn soak completes without error", ok_run == true, tostring(err_run))

  local battles = (st.stats and st.stats.battles) or 0
  local captures = (st.stats and st.stats.captures) or 0
  local pcaps = (st.stats and st.stats.player_captures) or 0
  local alive = engine.state.alive_factions(st)
  local retired_or_dead = 0
  for _, g in ipairs(st.generals) do
    if g.alive == false or g.retired == true then
      retired_or_dead = retired_or_dead + 1
    end
  end

  print(string.format("[stress20y %s] battles=%d captures=%d alive_factions=%d retired_or_dead=%d",
    sc, battles, captures, #alive, retired_or_dead))

  check(sc .. " captures >= player_captures", captures >= pcaps,
    string.format("cap=%d pcap=%d", captures, pcaps))

  local bad_num = 0
  for _, c in ipairs(st.cities or {}) do
    for _, k in ipairs({ "gold", "food", "troops", "pop", "unrest" }) do
      if c[k] ~= nil and (not is_finite(c[k]) or c[k] < 0) then bad_num = bad_num + 1 end
    end
  end
  for _, f in ipairs(st.factions or {}) do
    local leg = imp.get_legitimacy(st, f.id)
    if not is_finite(leg) or leg < 0 or leg > 100 then bad_num = bad_num + 1 end
  end
  check(sc .. " zero NaN/inf/negative stats", bad_num == 0, tostring(bad_num))

  check(sc .. " event_queue bounded <= 12", #(st.event_queue or {}) <= 12, tostring(#(st.event_queue or {})))
  check(sc .. " emergent_log bounded <= 60", #(st.emergent_log or {}) <= 60, tostring(#(st.emergent_log or {})))
  check(sc .. " encounter_log bounded <= 40", #(st.encounter_log or {}) <= 40, tostring(#(st.encounter_log or {})))

  local orphan = 0
  for _, f in ipairs(alive) do
    local has_g = false
    for _, g in ipairs(st.generals or {}) do
      if g.faction_id == f.id and g.alive ~= false then has_g = true; break end
    end
    if not has_g then orphan = orphan + 1 end
  end
  check(sc .. " every living faction has >= 1 alive officer", orphan == 0, tostring(orphan))

  local mutated = 0
  for i, g in ipairs(st.generals) do
    for _, ax in ipairs(pers.AXES) do
      if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
    end
  end
  check(sc .. " traits strictly read-only", mutated == 0, tostring(mutated))
end

print(string.format("ROTTK-1 P40 20-year stress soak tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
