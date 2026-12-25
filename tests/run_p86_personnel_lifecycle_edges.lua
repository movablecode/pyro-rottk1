-- tests/run_p86_personnel_lifecycle_edges.lua — P86: Assignments, Personnel & Lifecycle Edge-Case Audit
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
local asgs = engine.assignments
local per = engine.personnel
local lc = engine.lifecycle
local state = engine.state
local pers = engine.personality
local traits_data = require("data.traits")

local famous_count = 0
for _ in pairs(traits_data.FAMOUS or {}) do famous_count = famous_count + 1 end
check("data.traits FAMOUS count == 129", famous_count == 129, tostring(famous_count))

local st = engine.new({ scenario = "s190", player_faction = "shu", seed = 8601 })
local shu_c = state.faction_cities(st, "shu")[1]
local shu_gs = state.city_generals(st, shu_c.id, "shu")
check("shu has at least 1 officer", #shu_gs >= 1)

-- 1. Assignments: dead / wrong-faction / double-assignment / clear / bogus IDs
do
  local g = shu_gs[1]
  local ok_d1 = asgs.assign(st, "bogus_city", "develop", g.id)
  local ok_d2 = asgs.assign(st, shu_c.id, "bogus_task", g.id)
  local ok_d3 = asgs.assign(st, shu_c.id, "develop", "bogus_gen")
  check("assign rejects bogus city", ok_d1 == false)
  check("assign rejects bogus task", ok_d2 == false)
  check("assign rejects bogus general", ok_d3 == false)

  -- Valid double-assignment moves officer to new task (1 officer = 1 task)
  check("assign develop succeeds", asgs.assign(st, shu_c.id, "develop", g.id) == true)
  check("re-assign commerce succeeds", asgs.assign(st, shu_c.id, "commerce", g.id) == true)
  local list = asgs.get_city_assignments(st, shu_c.id)
  local count_g = 0
  for _, e in ipairs(list) do
    if e.general_id == g.id then count_g = count_g + 1 end
  end
  check("double-assignment keeps 1 task per officer", count_g == 1, tostring(count_g))

  -- Dead officer cannot be assigned and disappears from get_city_assignments
  g.alive = false
  local ok_dead = asgs.assign(st, shu_c.id, "agri", g.id)
  check("assign rejects dead officer", ok_dead == false)
  local list_dead = asgs.get_city_assignments(st, shu_c.id)
  local found_dead = false
  for _, e in ipairs(list_dead) do
    if e.general_id == g.id then found_dead = true end
  end
  check("get_city_assignments excludes dead officer", found_dead == false)
  g.alive = true

  -- Wrong-faction officer cannot be assigned
  local orig_fid = g.faction_id
  g.faction_id = "wei"
  check("assign rejects wrong-faction officer", asgs.assign(st, shu_c.id, "agri", g.id) == false)
  g.faction_id = orig_fid

  -- Unassign twice safely
  check("unassign commerce returns true", asgs.unassign(st, shu_c.id, "commerce") == true)
  check("unassign commerce again returns false", asgs.unassign(st, shu_c.id, "commerce") == false)
end

-- 2. Personnel: dead/bogus recruitment rejected, NaN loyalty sanitized, [0, 100] bounds
do
  local g = shu_gs[1]
  local orig_fid, orig_alive = g.faction_id, g.alive
  g.faction_id = nil
  g.alive = false
  check("recruit rejects dead officer", per.recruit(st, g.id, "shu") == false)
  g.alive = orig_alive
  g.faction_id = orig_fid

  check("recruit rejects bogus officer", per.recruit(st, "bogus_gen", "shu") == false)

  local non_ruler = shu_gs[2] or shu_gs[1]
  local f_shu = state.get_faction(st, "shu")
  for _, og in ipairs(st.generals) do
    if og.alive ~= false and og.faction_id == "shu" and (not f_shu or og.id ~= f_shu.ruler_id) then
      non_ruler = og
      break
    end
  end
  non_ruler.loyalty = 0 / 0
  per.tick(st)
  check("personnel.tick sanitizes NaN loyalty", is_finite(non_ruler.loyalty) and non_ruler.loyalty >= 0 and non_ruler.loyalty <= 100, tostring(non_ruler.loyalty))
end

-- 3. Lifecycle aging across 15 simulated years
do
  local s = engine.new({ scenario = "s190", player_faction = "shu", seed = 8602 })
  lc.init(s)
  local snap = {}
  for _, g in ipairs(s.generals) do
    snap[g.id] = {}
    for _, ax in ipairs(pers.AXES) do snap[g.id][ax] = g.traits[ax] end
  end

  local died_ids = {}
  local resurrected = 0
  local dead_rulers = 0
  local total_retired = 0

  for y = 1, 15 do
    s.year = (s.year or 190) + 1
    total_retired = total_retired + lc.tick_year(s)
    for _, g in ipairs(s.generals) do
      if g.alive == false then
        died_ids[g.id] = true
      elseif died_ids[g.id] then
        resurrected = resurrected + 1
      end
    end
    for _, f in ipairs(state.alive_factions(s)) do
      if f.ruler_id then
        local r = state.get_general(s, f.ruler_id)
        if r and r.alive == false then dead_rulers = dead_rulers + 1 end
      end
    end
  end

  check("15-year aging retired at least 1 officer", total_retired >= 1, tostring(total_retired))
  check("zero resurrected officers", resurrected == 0, tostring(resurrected))
  check("zero dead-ruler leaks across 15 years", dead_rulers == 0, tostring(dead_rulers))

  local mutated = 0
  for _, g in ipairs(s.generals) do
    for _, ax in ipairs(pers.AXES) do
      if g.traits[ax] ~= snap[g.id][ax] then mutated = mutated + 1 end
    end
  end
  check("15-year aging traits strictly read-only", mutated == 0, tostring(mutated))
end

print(string.format("ROTTK-1 P86 personnel/lifecycle edges audit: %d passed, %d failed (traits=%d)",
  pass, fail, famous_count))
os.exit(fail == 0 and 0 or 1)
