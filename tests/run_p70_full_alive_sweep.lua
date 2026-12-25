-- tests/run_p70_full_alive_sweep.lua — P70 Final Engine alive~=false Sweep (74th Suite)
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
local tactics = engine.tactics
local enc = engine.encounters
local imp = engine.imperial
local pol = engine.policy
local pers = engine.personality

-- 1. tactics.start & tactics.finish skip dead officers
local st = engine.new({ player_faction = "shu", seed = 7001, scenario = "s190" })
local snap = {}
for i, g in ipairs(st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

local pc, tc = nil, nil
for _, c in ipairs(engine.state.faction_cities(st, "shu")) do
  for _, nb in ipairs(engine.state.neighbors(st, c.id)) do
    if nb.faction_id ~= "shu" then pc = c; tc = nb; break end
  end
  if tc then break end
end
if pc and tc then
  local dead_att = {
    id = "dead_att_p70", name = "고인공격", city_id = pc.id, faction_id = pc.faction_id,
    alive = false, loyalty = 90, stats = { war = 120, int = 120, pol = 120, ldr = 120, cha = 120 },
  }
  local dead_def = {
    id = "dead_def_p70", name = "고인수비", city_id = tc.id, faction_id = tc.faction_id,
    alive = false, loyalty = 15, stats = { war = 120, int = 120, pol = 120, ldr = 120, cha = 120 },
  }
  st.generals[#st.generals + 1] = dead_att
  st.generals[#st.generals + 1] = dead_def

  -- Dead officer must NOT raise imperial authority
  local auth_before = imp.compute_authority(st, "shu")
  st.generals[#st.generals + 1] = {
    id = "dead_auth_p70", name = "고인권위", city_id = pc.id, faction_id = "shu",
    alive = false, loyalty = 90, stats = { war = 120, int = 120, pol = 120, ldr = 120, cha = 120 },
  }
  check("imperial.compute_authority ignores dead officers",
    imp.compute_authority(st, "shu") == auth_before)

  -- Dead officer must NOT be drafted into tactics.start
  pc.troops = 20000; pc.acted = false
  local ok_s, b = tactics.start(st, pc.id, tc.id, 10000)
  check("tactics.start succeeds", ok_s == true and type(b) == "table")
  local drafted_dead = false
  for _, u in ipairs(b.units or {}) do
    if u.general_id == dead_att.id or u.general_id == dead_def.id then drafted_dead = true end
  end
  check("tactics.start never drafts dead officers", drafted_dead == false)

  -- Dead defender must NOT be dispersed/defected on tactics.finish
  local orig_fid, orig_cid, orig_loy = dead_def.faction_id, dead_def.city_id, dead_def.loyalty
  b.over = true
  b.winner = "attacker"
  for _, u in ipairs(b.units) do
    if u.side == "defender" then u.hp = 0 end
  end
  tactics.finish(st, b)
  check("tactics.finish ignores dead defender",
    dead_def.faction_id == orig_fid and dead_def.city_id == orig_cid and dead_def.loyalty == orig_loy)

  -- policy.enact_decision('relief_grain') skips dead officers
  pc.food = 1000
  dead_att.loyalty = 40
  if pol and pol.enact_decision then
    local ok_p = pol.enact_decision(st, "shu", "relief_grain")
    check("policy relief_grain executes cleanly", ok_p == true)
    check("policy relief_grain skips dead officer loyalty boost", dead_att.loyalty == 40, tostring(dead_att.loyalty))
  end
end

-- 2. encounters.tick_turn never pairs dead officers
local st_e = engine.new({ player_faction = "shu", seed = 7010, scenario = "s208" })
local cid = st_e.cities[1].id
for _, g in ipairs(st_e.generals) do g.city_id = nil end
local g1 = st_e.generals[1]
local g2 = st_e.generals[2]
g1.city_id = cid; g1.faction_id = "shu"; g1.alive = false
g2.city_id = cid; g2.faction_id = "shu"; g2.alive = true
st_e.encounter_log = {}
for _ = 1, 5 do enc.tick_turn(st_e) end
check("encounters.tick_turn never pairs dead officer", #(st_e.encounter_log or {}) == 0)

-- 3. Traits strictly read-only
local mutated = 0
for i = 1, #snap do
  local g = st.generals[i]
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P70 full alive sweep tests (74th suite): %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
