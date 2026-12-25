-- tests/run_p90_grand_smoke.lua — P90: Grand End-to-End Smoke & Campaign Benchmark (All 6 Scenarios)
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

local function is_finite(x)
  return type(x) == "number" and x == x and x ~= math.huge and x ~= -math.huge
end

local engine = require("engine")
local save = engine.save
local state = engine.state
local asgs = engine.assignments
local imp = engine.imperial
local ideas = engine.ideas
local pers = engine.personality
local input = require("src.input")
local render = require("src.render")
local traits_data = require("data.traits")

local famous_count = 0
for _ in pairs(traits_data.FAMOUS or {}) do famous_count = famous_count + 1 end
check("data.traits FAMOUS count == 129", famous_count == 129, tostring(famous_count))

local noop = function() end
local mock_game = {
  key_mode = function() return false end,
  clear = noop, pixel = noop, fill = noop, fill_rect = noop,
  rect = noop, line = noop, circle = noop, fill_circle = noop,
  clip = noop, blend = noop, alpha = noop, present = noop,
  load_sprite = function() return 1, 64, 64 end,
  free_sprite = noop, sprite = noop,
  tilemap = function() return 1 end, tiles = noop,
  text = function() return 8 end,
  text_width = function(s) return #tostring(s or "") * 8 end,
}

local r = render.new({ game = mock_game, engine = engine, asset_root = "." })
local VIEWS = { "map", "detail", "policy", "diplomacy", "bio", "relations" }

local SCENARIOS = {
  { id = "s184", pf = "han", seed = 9001 },
  { id = "s190", pf = "shu", seed = 9002 },
  { id = "s200", pf = "shu", seed = 9003 },
  { id = "s208", pf = "shu", seed = 9004 },
  { id = "s220", pf = "shu", seed = 9005 },
  { id = "s234", pf = "shu", seed = 9006 },
}

print("scen  |  ms   | cities | fac | bat | cap |  emp  | ideas |  loy  | mut")
print("------+-------+--------+-----+-----+-----+-------+-------+-------+----")

for _, sc in ipairs(SCENARIOS) do
  local t0 = os.clock()
  local pf = sc.pf
  local st = engine.new({ scenario = sc.id, player_faction = pf, seed = sc.seed })
  if not state.get_faction(st, pf) then
    pf = st.factions[1].id
    st = engine.new({ scenario = sc.id, player_faction = pf, seed = sc.seed })
  end

  local snap = {}
  for _, g in ipairs(st.generals or {}) do
    snap[g.id] = {}
    for _, ax in ipairs(pers.AXES) do snap[g.id][ax] = g.traits and g.traits[ax] end
  end

  -- First 15 turns
  for _ = 1, 15 do
    if st.status ~= "playing" then break end
    engine.turn.end_turn(st)
  end

  -- Save + reload round-trip
  local blob, derr = save.dumps(st)
  check(sc.id .. " dumps ok", type(blob) == "string" and #blob > 0, tostring(derr))
  local loaded, lerr = save.loads(blob)
  check(sc.id .. " loads ok", type(loaded) == "table", tostring(lerr))
  st = loaded or st

  -- Next 15 turns (total 30)
  for _ = 1, 15 do
    if st.status ~= "playing" then break end
    engine.turn.end_turn(st)
  end

  -- Render key UI views with zero errors
  local ctx = input.new_ctx({ engine = engine, skip_start = true, seed = sc.seed, scenario = sc.id })
  ctx.st = st
  local r_err = 0
  local first_err = nil
  for _, v in ipairs(VIEWS) do
    ctx.mode = v
    local ok_r, err_r = pcall(function() r:render(ctx) end)
    if not ok_r then
      r_err = r_err + 1
      if not first_err then first_err = v .. ": " .. tostring(err_r) end
    end
  end
  check(sc.id .. " all 6 UI views render cleanly", r_err == 0, first_err)

  -- Invariants
  local bad_city = 0
  for _, c in ipairs(st.cities or {}) do
    for _, f in ipairs({ "gold", "food", "troops", "pop", "unrest", "order" }) do
      if c[f] ~= nil and (not is_finite(c[f]) or c[f] < 0) then
        bad_city = bad_city + 1
      end
    end
  end
  check(sc.id .. " city resources finite >= 0", bad_city == 0, tostring(bad_city))

  local dead_rulers = 0
  local alive_fac = state.alive_factions(st)
  for _, f in ipairs(alive_fac) do
    if f.ruler_id then
      local rg = state.get_general(st, f.ruler_id)
      if rg and rg.alive == false then dead_rulers = dead_rulers + 1 end
    end
  end
  check(sc.id .. " zero dead-ruler leaks", dead_rulers == 0, tostring(dead_rulers))

  local dead_asg = 0
  for _, c in ipairs(st.cities or {}) do
    for _, entry in ipairs(asgs.get_city_assignments(st, c.id)) do
      local g = state.get_general(st, entry.general_id)
      if not g or g.alive == false then dead_asg = dead_asg + 1 end
    end
  end
  check(sc.id .. " zero dead officers in assignments", dead_asg == 0, tostring(dead_asg))

  local bad_loy, loy_sum, loy_n = 0, 0, 0
  for _, g in ipairs(st.generals or {}) do
    if g.alive ~= false then
      local loy = g.loyalty
      if loy ~= nil and (not is_finite(loy) or loy < 0 or loy > 100) then bad_loy = bad_loy + 1 end
      loy_sum = loy_sum + (tonumber(loy) or 70)
      loy_n = loy_n + 1
    end
  end
  check(sc.id .. " loyalty finite in [0,100]", bad_loy == 0, tostring(bad_loy))
  local loy_mean = (loy_n > 0) and (loy_sum / loy_n) or 70

  local bad_leg = 0
  local idea_total = 0
  for _, f in ipairs(st.factions or {}) do
    local leg = imp.get_legitimacy(st, f.id)
    if not is_finite(leg) or leg < 0 or leg > 100 then bad_leg = bad_leg + 1 end
    for _, it in ipairs(ideas.list(st, f.id)) do
      if it.unlocked then idea_total = idea_total + 1 end
    end
  end
  check(sc.id .. " legitimacy finite in [0,100]", bad_leg == 0, tostring(bad_leg))

  local mutated = 0
  for _, g in ipairs(st.generals or {}) do
    local sn = snap[g.id]
    if sn then
      for _, ax in ipairs(pers.AXES) do
        if (g.traits and g.traits[ax]) ~= sn[ax] then mutated = mutated + 1 end
      end
    end
  end
  check(sc.id .. " traits strictly read-only", mutated == 0, tostring(mutated))

  local elapsed_ms = (os.clock() - t0) * 1000
  local battles = (st.stats and st.stats.battles) or 0
  local captures = (st.stats and st.stats.captures) or 0
  local emperor = imp.get_emperor(st) or "-"

  print(string.format("%-5s | %5.1f | %6d | %3d | %3d | %3d | %-5s | %5d | %5.2f | %2d",
    sc.id, elapsed_ms, #(st.cities or {}), #alive_fac, battles, captures, tostring(emperor), idea_total, loy_mean, mutated))
end

print(string.format("\nROTTK-1 P90 grand smoke benchmark: %d passed, %d failed (scenarios=%d, traits=%d)",
  pass, fail, #SCENARIOS, famous_count))
os.exit(fail == 0 and 0 or 1)
