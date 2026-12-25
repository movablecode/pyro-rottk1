-- tests/run_p32_capture_pacing.lua — P32 AI City Capture Pacing (25-turn audit)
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
local total_captures_all = 0

for _, sc in ipairs(scenarios) do
  local st = engine.new({ player_faction = "shu", seed = 3201, scenario = sc })
  local init_owner = {}
  for _, c in ipairs(st.cities) do init_owner[c.id] = c.faction_id end

  local snap = {}
  for i, g in ipairs(st.generals) do
    snap[i] = {}
    for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
  end

  local ok_run, err_run = pcall(function()
    for _ = 1, 25 do
      if st.status ~= "playing" then break end
      engine.end_turn(st)
    end
  end)
  check(sc .. " 25-turn sim runs without error", ok_run == true, tostring(err_run))

  local battles = (st.stats and st.stats.battles) or 0
  local captures = (st.stats and st.stats.captures) or 0
  local alive = engine.state.alive_factions(st)
  total_captures_all = total_captures_all + captures

  local owner_changed = 0
  for _, c in ipairs(st.cities) do
    if c.faction_id ~= init_owner[c.id] then owner_changed = owner_changed + 1 end
  end

  print(string.format("[capture_pacing %s] turns=25 battles=%d captures=%d alive_factions=%d",
    sc, battles, captures, #alive))

  check(sc .. " battles > 0", battles > 0, tostring(battles))
  check(sc .. " captures metric tracks city ownership changes", captures >= owner_changed,
    string.format("captures=%d owner_changed=%d", captures, owner_changed))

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

check("total_captures across all 3 scenarios > 0", total_captures_all > 0, tostring(total_captures_all))

print(string.format("ROTTK-1 P32 capture pacing tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
