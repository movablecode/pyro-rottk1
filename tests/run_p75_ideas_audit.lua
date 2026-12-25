-- tests/run_p75_ideas_audit.lua — P75: EU4 Ideas Unlock, Modifiers & Save Round-Trip Audit (79th suite)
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
local ideas = engine.ideas
local save = engine.save
local state = engine.state
local pers = engine.personality
local traits_data = require("data.traits")

-- Verify traits count is 129
local famous_count = 0
for _ in pairs(traits_data.FAMOUS or {}) do famous_count = famous_count + 1 end
check("data.traits FAMOUS count == 129", famous_count == 129, tostring(famous_count))

-- Fresh s190 state
local st = engine.new({ player_faction = "shu", seed = 7575, scenario = "s190" })
local snap = {}
for i, g in ipairs(st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

local fid = "shu"
local cities = state.faction_cities(st, fid)
check("shu has at least 1 city in s190", #cities >= 1, tostring(#cities))
local pc = cities[1]

-- 1. List 6 ideas, all locked initially
local list0 = ideas.list(st, fid)
check("ideas.list returns 6 ideas", #list0 == 6, tostring(#list0))
local all_locked = true
for _, it in ipairs(list0) do
  if it.unlocked then all_locked = false end
end
check("all 6 ideas start locked on fresh s190", all_locked)

-- 2. Insufficient gold/mana rejects unlock
for _, c in ipairs(cities) do c.gold = 0 end
local ok_poor_c, r_poor_c = ideas.can_unlock(st, fid, "agri_reform")
local ok_poor_u, r_poor_u = ideas.unlock(st, fid, "agri_reform")
check("insufficient gold rejects can_unlock", ok_poor_c == false, tostring(r_poor_c))
check("insufficient gold rejects unlock", ok_poor_u == false, tostring(r_poor_u))

-- 3. Bogus idea ID rejects unlock
pc.gold = 10000
local ok_bogus_c, r_bogus_c = ideas.can_unlock(st, fid, "bogus_nonexistent_idea")
local ok_bogus_u, r_bogus_u = ideas.unlock(st, fid, "bogus_nonexistent_idea")
check("bogus idea id rejects can_unlock", ok_bogus_c == false, tostring(r_bogus_c))
check("bogus idea id rejects unlock", ok_bogus_u == false, tostring(r_bogus_u))

-- 4. Unlock each of the 6 ideas once, verify cost deduction & double-unlock rejection
local unlocked_ids = {}
for _, it in ipairs(ideas.IDEAS) do
  local before_gold = 0
  for _, c in ipairs(cities) do before_gold = before_gold + (c.gold or 0) end
  local ok_u, res = ideas.unlock(st, fid, it.id)
  check("unlock succeeds for " .. it.id, ok_u == true, tostring(res))
  local after_gold = 0
  for _, c in ipairs(cities) do after_gold = after_gold + (c.gold or 0) end
  check("exact cost deducted for " .. it.id, (before_gold - after_gold) == it.cost,
    tostring(before_gold - after_gold) .. " vs " .. tostring(it.cost))
  local ok_dup = ideas.unlock(st, fid, it.id)
  check("double-unlock rejected for " .. it.id, ok_dup == false)
  unlocked_ids[it.id] = true
end

-- 5. modifiers(st, fid) finite numeric values matching all 6 ideas
local mods = ideas.modifiers(st, fid)
local expected = {
  growth_mult = 0.15,
  atk_mult = 0.10,
  tax_mult = 0.15,
  def_mult = 0.12,
  dip_bonus = 10,
  order_bonus = 10,
}
local all_finite = true
local all_match = true
for k, ev in pairs(expected) do
  local v = mods[k]
  if not is_finite(v) then all_finite = false end
  if type(v) ~= "number" or math.abs(v - ev) > 1e-9 then
    all_match = false
    io.stderr:write(string.format("MOD MISMATCH %s: got=%s exp=%s\n", k, tostring(v), tostring(ev)))
  end
end
check("all modifiers finite numeric", all_finite)
check("all 6 modifiers match expected totals", all_match)

-- 6. Real gameplay integration: economy, battle, diplomacy
-- 6a. Economy (commerce_boom + agri_reform + civic_order)
local function run_econ(unlock_econ)
  local s = engine.new({ player_faction = "shu", seed = 7580, scenario = "s190" })
  local c = state.faction_cities(s, "shu")[1]
  c.gold = 5000
  c.pop = 100000
  c.tax_rate = 0.12
  c.unrest = 40
  if unlock_econ then
    ideas.unlock(s, "shu", "commerce_boom")
    ideas.unlock(s, "shu", "agri_reform")
    ideas.unlock(s, "shu", "civic_order")
  end
  local g0, p0, u0 = c.gold, c.pop, c.unrest
  engine.economy.tick_turn(s)
  return c.gold - g0, c.pop - p0, u0 - c.unrest
end
local dg_base, dp_base, du_base = run_econ(false)
local dg_idea, dp_idea, du_idea = run_econ(true)
check("economy tax_mult raises gold delta", dg_idea > dg_base,
  string.format("idea=%d base=%d", dg_idea, dg_base))
check("economy growth_mult raises pop growth", dp_idea > dp_base,
  string.format("idea=%d base=%d", dp_idea, dp_base))
check("economy order_bonus reduces unrest more", du_idea > du_base,
  string.format("idea=%d base=%d", du_idea, du_base))

-- 6b. Battle (martial_drill atk_mult vs fort_build def_mult)
local function find_border_pair(s)
  for _, c in ipairs(s.cities) do
    if c.faction_id == "shu" then
      for _, nid in ipairs(c.neighbors or {}) do
        local nc = state.get_city(s, nid)
        if nc and nc.faction_id and nc.faction_id ~= "shu" then
          return c.id, nc.id, nc.faction_id
        end
      end
    end
  end
  return nil
end

local function run_battle(unlock_atk, unlock_def)
  local s = engine.new({ player_faction = "shu", seed = 7585, scenario = "s190" })
  local fc_id, tc_id, def_fid = find_border_pair(s)
  if not fc_id then return nil end
  local fc = state.get_city(s, fc_id)
  local tc = state.get_city(s, tc_id)
  fc.gold = 2000
  tc.gold = 2000
  fc.troops = 50000
  tc.troops = 40000
  if unlock_atk then ideas.unlock(s, "shu", "martial_drill") end
  if unlock_def then ideas.unlock(s, def_fid, "fort_build") end
  local ok, res = engine.battle.attack(s, fc_id, tc_id, 30000)
  return ok and res or nil
end

local b_base = run_battle(false, false)
local b_atk  = run_battle(true, false)
local b_def  = run_battle(false, true)
check("battle border pair found in s190", b_base ~= nil and b_atk ~= nil and b_def ~= nil)
if b_base and b_atk and b_def then
  check("battle martial_drill improves attacker outcome",
    (b_atk.def_loss > b_base.def_loss) or (b_atk.att_loss < b_base.att_loss),
    string.format("atk=(-%d/-%d) base=(-%d/-%d)",
      b_atk.att_loss, b_atk.def_loss, b_base.att_loss, b_base.def_loss))
  check("battle fort_build improves defender outcome",
    (b_def.att_loss > b_base.att_loss) or (b_def.def_loss < b_base.def_loss),
    string.format("def=(-%d/-%d) base=(-%d/-%d)",
      b_def.att_loss, b_def.def_loss, b_base.att_loss, b_base.def_loss))
end

-- 6c. Diplomacy (diplomacy_art dip_bonus = +10)
local dip_s = engine.new({ player_faction = "shu", seed = 7590, scenario = "s190" })
local target_fid = nil
for _, f in ipairs(state.alive_factions(dip_s)) do
  if f.id ~= "shu" then target_fid = f.id; break end
end
check("diplomacy target faction found", target_fid ~= nil)
if target_fid then
  ideas.init(dip_s)
  -- Sweep relation to find a threshold where baseline is false and +10 flips to true
  local flipped = false
  for rel = -20, 80, 1 do
    local cur = engine.diplomacy.get_relation(dip_s, "shu", target_fid)
    engine.diplomacy.add_relation(dip_s, "shu", target_fid, rel - cur)
    dip_s.ideas["shu"] = {}
    local before = engine.diplomacy.ai_accepts(dip_s, "shu", target_fid, "alliance")
    dip_s.ideas["shu"] = { diplomacy_art = true }
    local after = engine.diplomacy.ai_accepts(dip_s, "shu", target_fid, "alliance")
    if (not before) and after then
      flipped = true
      break
    end
  end
  check("diplomacy_art (+10) flips borderline alliance acceptance", flipped)
end

-- 7. Save/load round-trip preserves exact unlocked set across all 6 ideas
local blob = save.dumps(st)
local loaded, lerr = save.loads(blob)
check("save/load round-trip succeeds", loaded ~= nil, tostring(lerr))
if loaded then
  local loaded_list = ideas.list(loaded, fid)
  local match_count = 0
  for _, it in ipairs(loaded_list) do
    if it.unlocked == (unlocked_ids[it.id] == true) then
      match_count = match_count + 1
    end
  end
  check("round-trip preserves exact unlocked set (6/6)", match_count == 6, tostring(match_count))
  local lmods = ideas.modifiers(loaded, fid)
  local lmods_ok = true
  for k, ev in pairs(expected) do
    if not is_finite(lmods[k]) or math.abs(lmods[k] - ev) > 1e-9 then lmods_ok = false end
  end
  check("round-trip modifiers match all 6 expected values", lmods_ok)
end

-- 8. Traits strictly read-only
local mutated = 0
for i, g in ipairs(st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only (0 mutations)", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P75 ideas audit: %d passed, %d failed (ideas=6, traits=%d)",
  pass, fail, famous_count))
os.exit(fail == 0 and 0 or 1)
