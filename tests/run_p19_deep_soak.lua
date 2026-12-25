-- tests/run_p19_deep_soak.lua — P19: 120-turn (10-year) deep soak & intrigue narrative tests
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
local pers = require("engine.personality")
local lc = require("engine.lifecycle")
local intr = require("engine.intrigue")

-- 1. Verify intrigue narrative entries write source="intrigue" to st.emergent_log
local st_n = engine.new({ scenario = "s190", player_faction = "shu", seed = 1919 })
st_n.emergent_log = {}
local heir = intr.handle_succession(st_n, "shu")
check("succession logged to emergent_log with source=intrigue",
  heir ~= nil and #st_n.emergent_log >= 1 and st_n.emergent_log[#st_n.emergent_log].source == "intrigue")

local lubu = nil
for _, g in ipairs(st_n.generals) do if g.name == "여포" then lubu = g; break end end
if lubu and lubu.city_id then
  lubu.loyalty = 20
  st_n.rebellion_cooldown = 0
  local ok_r = intr.trigger_rebellion(st_n, lubu.faction_id, lubu.id, lubu.city_id)
  check("rebellion logged to emergent_log with source=intrigue",
    ok_r == true and st_n.emergent_log[#st_n.emergent_log].source == "intrigue")
end

-- 2. 120-turn (10-year) deep soak across s184 and s208
for _, sc in ipairs({ { id = "s184", seed = 18419 }, { id = "s208", seed = 20819 } }) do
  local st = engine.new({ scenario = sc.id, player_faction = "shu", seed = sc.seed })
  local snap = {}
  for i, g in ipairs(st.generals) do
    snap[i] = {}
    for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
  end

  local errs = 0
  local turns_run = 0
  for _ = 1, 120 do
    st.active_dialogue = nil
    local ok, ok_t = pcall(engine.end_turn, st)
    if not ok then
      errs = errs + 1
      io.stderr:write("ERR " .. sc.id .. ": " .. tostring(ok_t) .. "\n")
      break
    end
    turns_run = turns_run + 1
    if st.status ~= "playing" then break end
  end
  check(sc.id .. " zero Lua errors over " .. turns_run .. " turns", errs == 0)

  -- Check NaN/inf on cities & generals
  local bad_nums = 0
  for _, c in ipairs(st.cities) do
    for _, k in ipairs({ "gold", "food", "troops", "pop", "dev", "commerce", "agri", "defense" }) do
      if not is_finite(c[k]) then bad_nums = bad_nums + 1 end
    end
    if c.unrest ~= nil and not is_finite(c.unrest) then bad_nums = bad_nums + 1 end
  end
  for _, g in ipairs(st.generals) do
    if not is_finite(g.loyalty) or not is_finite(g.age) then bad_nums = bad_nums + 1 end
    for _, k in ipairs({ "war", "int", "pol", "ldr", "cha" }) do
      if not is_finite(g.stats[k]) then bad_nums = bad_nums + 1 end
    end
  end
  check(sc.id .. " zero NaN/inf", bad_nums == 0, tostring(bad_nums))

  -- Strict 6-axis trait immutability
  local mut = 0
  for i, g in ipairs(st.generals) do
    for _, ax in ipairs(pers.AXES) do
      if g.traits[ax] ~= snap[i][ax] then mut = mut + 1 end
    end
  end
  check(sc.id .. " traits 100% immutable over 10 years", mut == 0, tostring(mut))

  -- Log & queue bounds
  check(sc.id .. " event_queue <= 12", #(st.event_queue or {}) <= 12, tostring(#(st.event_queue or {})))
  check(sc.id .. " emergent_log <= 60", #(st.emergent_log or {}) <= 60, tostring(#(st.emergent_log or {})))
  check(sc.id .. " encounter_log <= 40", #(st.encounter_log or {}) <= 40, tostring(#(st.encounter_log or {})))

  -- Every living faction has >= 1 alive officer
  local empty_f = 0
  for _, f in ipairs(engine.state.alive_factions(st)) do
    if #lc.alive_generals(st, f.id) < 1 then empty_f = empty_f + 1 end
  end
  check(sc.id .. " every living faction has >= 1 alive officer", empty_f == 0, tostring(empty_f))

  -- Clean save/load round-trip at turn 120
  local dump = engine.save.dumps(st)
  local loaded, lerr = engine.save.loads(dump)
  check(sc.id .. " save/load at turn " .. turns_run .. " ok", loaded ~= nil, tostring(lerr))
end

print(string.format("ROTTK-1 P19 10-year deep soak tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
