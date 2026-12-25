-- tests/run_p31_ai_war.lua — P31 AI War Pacing (15-turn active wars across scenarios)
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

local scenarios = { "s184", "s190", "s208" }
local total_battles_all = 0

for _, sc in ipairs(scenarios) do
  local st = engine.new({ player_faction = "shu", seed = 3101, scenario = sc })
  local snap = {}
  for i, g in ipairs(st.generals) do
    snap[i] = {}
    for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
  end

  local ok_run, err_run = pcall(function()
    for _ = 1, 15 do
      if st.status ~= "playing" then break end
      engine.end_turn(st)
    end
  end)
  check(sc .. " 15-turn sim runs without error", ok_run == true, tostring(err_run))

  local battles = (st.stats and st.stats.battles) or 0
  local captures = (st.stats and st.stats.captures) or 0
  local alive = engine.state.alive_factions(st)
  total_battles_all = total_battles_all + battles

  print(string.format("[ai_war %s] turns=15 battles=%d captures=%d alive_factions=%d",
    sc, battles, captures, #alive))

  check(sc .. " AI initiates active wars (battles > 0)", battles > 0, tostring(battles))

  local bad_num = 0
  for _, c in ipairs(st.cities or {}) do
    for _, k in ipairs({ "gold", "food", "troops", "pop", "unrest" }) do
      if c[k] ~= nil and (not is_finite(c[k]) or c[k] < 0) then bad_num = bad_num + 1 end
    end
  end
  check(sc .. " zero NaN/inf/negative city stats", bad_num == 0, tostring(bad_num))

  local orphan_factions = 0
  for _, f in ipairs(alive) do
    local has_gen = false
    for _, g in ipairs(st.generals or {}) do
      if g.faction_id == f.id and g.alive ~= false then has_gen = true; break end
    end
    if not has_gen then orphan_factions = orphan_factions + 1 end
  end
  check(sc .. " every living faction has >= 1 alive officer", orphan_factions == 0, tostring(orphan_factions))

  local mutated = 0
  for i, g in ipairs(st.generals) do
    for _, ax in ipairs(pers.AXES) do
      if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
    end
  end
  check(sc .. " traits strictly read-only", mutated == 0, tostring(mutated))
end

check("total battles across all 3 scenarios > 0", total_battles_all > 0, tostring(total_battles_all))

print(string.format("ROTTK-1 P31 AI war pacing tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
