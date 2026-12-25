-- tests/run_p89_ideas_commands_edges.lua — P89: Foreign Policy, Ideas, Commands & Assign Edge-Case Audit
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
local fp = engine.foreign_policy
local ideas = engine.ideas
local cmd = require("engine.commands")
local assign = require("engine.assign")
local state = engine.state
local pers = engine.personality
local traits_data = require("data.traits")

local famous_count = 0
for _ in pairs(traits_data.FAMOUS or {}) do famous_count = famous_count + 1 end
check("data.traits FAMOUS count == 129", famous_count == 129, tostring(famous_count))

local st = engine.new({ scenario = "s190", player_faction = "shu", seed = 8901 })
local snap = {}
for _, g in ipairs(st.generals) do
  snap[g.id] = {}
  for _, ax in ipairs(pers.AXES) do snap[g.id][ax] = g.traits[ax] end
end

local shu_c = state.faction_cities(st, "shu")[1]
local shu_g = state.city_generals(st, shu_c.id, "shu")[1]

-- 1. foreign_policy edge cases
do
  check("fp.get_leader(nil st) safe nil", fp.get_leader(nil, "shu") == nil)
  local p_nil = fp.profile(nil, "shu")
  check("fp.profile(nil st) finite table",
    type(p_nil) == "table" and is_finite(p_nil.aggression) and is_finite(p_nil.honor))
  local p_bogus = fp.profile(st, "bogus_faction_xyz")
  check("fp.profile(bogus fid) finite table",
    type(p_bogus) == "table" and is_finite(p_bogus.betrayal_risk) and is_finite(p_bogus.opportunism))

  -- Dead leader falls back cleanly
  local f_shu = state.get_faction(st, "shu")
  local orig_r = f_shu and f_shu.ruler_id and state.get_general(st, f_shu.ruler_id)
  if orig_r then orig_r.alive = false end
  local l_fb = fp.get_leader(st, "shu")
  check("fp.get_leader skips dead ruler", l_fb == nil or l_fb.alive ~= false)
  if orig_r then orig_r.alive = true end
end

-- 2. ideas edge cases
do
  check("ideas.can_unlock(nil st) returns false", ideas.can_unlock(nil, "shu", "agri_reform") == false)
  check("ideas.unlock(nil st) returns false", ideas.unlock(nil, "shu", "agri_reform") == false)
  check("ideas.unlock rejects bogus idea", ideas.unlock(st, "shu", "bogus_idea") == false)
  check("ideas.unlock rejects bogus faction", ideas.unlock(st, "bogus_faction", "agri_reform") == false)

  local saved_g = shu_c.gold
  for _, c in ipairs(state.faction_cities(st, "shu")) do c.gold = 0 end
  check("ideas.unlock rejects insufficient gold", ideas.unlock(st, "shu", "agri_reform") == false)
  shu_c.gold = 5000
  check("ideas.unlock succeeds with gold", ideas.unlock(st, "shu", "agri_reform") == true)
  check("ideas.unlock rejects duplicate unlock", ideas.unlock(st, "shu", "agri_reform") == false)
  shu_c.gold = saved_g

  local mods = ideas.modifiers(st, "shu")
  local ok_mods = true
  for _, v in pairs(mods) do
    if not is_finite(v) then ok_mods = false end
  end
  check("ideas.modifiers all finite", ok_mods)
end

-- 3. commands edge cases (nil st, bogus city/gen, dead officer, insufficient gold)
do
  check("commands.develop(nil st) returns false", cmd.develop(nil, shu_c.id, shu_g.id) == false)
  check("commands.commerce(nil st) returns false", cmd.commerce(nil, shu_c.id, shu_g.id) == false)
  check("commands.agri(nil st) returns false", cmd.agri(nil, shu_c.id, shu_g.id) == false)
  check("commands.recruit(nil st) returns false", cmd.recruit(nil, shu_c.id, shu_g.id, 500) == false)
  check("commands.fortify(nil st) returns false", cmd.fortify(nil, shu_c.id, shu_g.id) == false)

  check("commands.develop rejects bogus city", cmd.develop(st, "bogus_city", shu_g.id) == false)
  check("commands.develop rejects bogus general", cmd.develop(st, shu_c.id, "bogus_gen") == false)

  shu_c.acted = false
  shu_c.gold = 1000
  shu_g.alive = false
  check("commands.develop rejects dead officer", cmd.develop(st, shu_c.id, shu_g.id) == false)
  check("commands.fortify rejects dead officer", cmd.fortify(st, shu_c.id, shu_g.id) == false)
  shu_g.alive = true

  shu_c.gold = 0
  check("commands.develop rejects insufficient gold", cmd.develop(st, shu_c.id, shu_g.id) == false)
  check("commands.recruit rejects <100 troops", cmd.recruit(st, shu_c.id, shu_g.id, 50) == false)
end

-- 4. assign edge cases (nil st, dead officer, bogus task/city)
do
  check("assign.assign(nil st) returns false", assign.assign(nil, shu_c.id, "develop", shu_g.id) == false)
  check("assign.run_city(nil st) returns false", assign.run_city(nil, shu_c.id) == false)
  local r_all, d_all = assign.run_all(nil, "shu")
  check("assign.run_all(nil st) returns empty tables", type(r_all) == "table" and #r_all == 0 and type(d_all) == "table" and #d_all == 0)

  check("assign.assign rejects bogus task", assign.assign(st, shu_c.id, "bogus_task", shu_g.id) == false)
  check("assign.assign rejects bogus city", assign.assign(st, "bogus_city", "develop", shu_g.id) == false)
  shu_g.alive = false
  check("assign.assign rejects dead officer", assign.assign(st, shu_c.id, "develop", shu_g.id) == false)
  shu_g.alive = true
end

-- 5. Traits strictly read-only
local mutated = 0
for _, g in ipairs(st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[g.id][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only (0 mutations)", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P89 ideas/commands/assign edges audit: %d passed, %d failed (traits=%d)",
  pass, fail, famous_count))
os.exit(fail == 0 and 0 or 1)
