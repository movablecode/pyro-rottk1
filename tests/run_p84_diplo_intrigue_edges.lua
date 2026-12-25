-- tests/run_p84_diplo_intrigue_edges.lua — P84: Diplomacy, Alliances & Intrigue Edge-Case Audit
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
local dip = engine.diplomacy
local intr = engine.intrigue
local state = engine.state
local pers = engine.personality
local traits_data = require("data.traits")

local famous_count = 0
for _ in pairs(traits_data.FAMOUS or {}) do famous_count = famous_count + 1 end
check("data.traits FAMOUS count == 129", famous_count == 129, tostring(famous_count))

local st = engine.new({ scenario = "s190", player_faction = "shu", seed = 8401 })
local snap = {}
for _, g in ipairs(st.generals) do
  snap[g.id] = {}
  for _, ax in ipairs(pers.AXES) do snap[g.id][ax] = g.traits[ax] end
end

local alive = state.alive_factions(st)
local other_fid = (alive[1].id ~= "shu" and alive[1].id or alive[2].id)

-- 1. Self-alliance / self-truce / self-gift / bogus IDs rejected cleanly
check("propose_alliance rejects self", dip.propose_alliance(st, "shu", "shu") == false)
check("propose_truce rejects self", dip.propose_truce(st, "shu", "shu") == false)
check("send_gift rejects self", dip.send_gift(st, "shu", "shu", 200) == false)
check("propose_alliance rejects bogus", dip.propose_alliance(st, "shu", "bogus_xyz") == false)
check("propose_truce rejects bogus", dip.propose_truce(st, "bogus_a", "bogus_b") == false)
check("send_gift rejects cityless/bogus sender", dip.send_gift(st, "bogus_xyz", "shu", 200) == false)

-- 2. Dead-leader faction diplomacy handled safely (no nil crash)
do
  local ds = engine.new({ scenario = "s190", player_faction = "shu", seed = 8402 })
  local of = state.get_faction(ds, other_fid)
  local old_ruler = of and of.ruler_id and state.get_general(ds, of.ruler_id)
  if old_ruler then old_ruler.alive = false end
  local ok_acc = pcall(dip.ai_accepts, ds, "shu", other_fid, "alliance")
  local ok_tr = pcall(dip.propose_truce, ds, "shu", other_fid)
  check("dead-leader ai_accepts no crash", ok_acc == true)
  check("dead-leader propose_truce no crash", ok_tr == true)
end

-- 3. Double-alliance / double-betrayal / truce expiry & symmetry
do
  local s = engine.new({ scenario = "s190", player_faction = "shu", seed = 8403 })
  dip.add_relation(s, "shu", other_fid, 100 - dip.get_relation(s, "shu", other_fid))
  local ok1 = dip.propose_alliance(s, "shu", other_fid)
  check("initial alliance succeeds", ok1 == true)
  check("alliance symmetry A->B == B->A", dip.allied(s, "shu", other_fid) == true and dip.allied(s, other_fid, "shu") == true)
  check("can_attack blocked while allied", dip.can_attack(s, "shu", other_fid) == false and dip.can_attack(s, other_fid, "shu") == false)

  local ok_dup = dip.propose_alliance(s, "shu", other_fid)
  check("double-alliance rejected", ok_dup == false)

  local ok_brk1 = dip.break_alliance(s, "shu", other_fid)
  check("break_alliance succeeds", ok_brk1 == true)
  check("broken alliance symmetry", dip.allied(s, "shu", other_fid) == false and dip.allied(s, other_fid, "shu") == false)

  local ok_brk2 = dip.break_alliance(s, "shu", other_fid)
  check("double-betrayal rejected", ok_brk2 == false)

  -- Truce expiry cleanup
  dip.add_relation(s, "shu", other_fid, 100 - dip.get_relation(s, "shu", other_fid))
  local ok_tr = dip.propose_truce(s, "shu", other_fid)
  check("propose_truce succeeds", ok_tr == true and dip.truced(s, "shu", other_fid) == true and dip.truced(s, other_fid, "shu") == true)
  s.turn_count = (s.turn_count or 0) + dip.TRUCE_TURNS + 5
  dip.tick(s)
  check("truce expires cleanly after TRUCE_TURNS", dip.truced(s, "shu", other_fid) == false and dip.truced(s, other_fid, "shu") == false)
end

-- 4. Intrigue cooldowns, dead/captured officers never plot or rebel or become ruler
do
  local s = engine.new({ scenario = "s190", player_faction = "shu", seed = 8404 })
  local shu_c = state.faction_cities(s, "shu")[1]
  local f_shu = state.get_faction(s, "shu")
  local non_ruler = nil
  for _, g in ipairs(s.generals) do
    if g.alive ~= false and g.faction_id == "shu" and g.id ~= f_shu.ruler_id then
      non_ruler = g
      break
    end
  end
  check("found non-ruler shu officer", non_ruler ~= nil)

  -- Dead officer cannot rebel
  if non_ruler then
    non_ruler.alive = false
    s.rebellion_cooldown = 0
    local ok_dead = intr.trigger_rebellion(s, "shu", non_ruler.id, shu_c.id)
    check("dead officer rejected by trigger_rebellion", ok_dead == false)

    -- Dead officer never appears in eval_plots
    local plots = intr.eval_plots(s)
    local dead_in_plots = false
    for _, p in ipairs(plots) do
      if p.leader_id == non_ruler.id then dead_in_plots = true end
    end
    check("dead officer excluded from eval_plots", dead_in_plots == false)

    -- Captured / wrong-faction officer cannot rebel in shu city
    non_ruler.alive = true
    non_ruler.faction_id = other_fid
    local ok_cap = intr.trigger_rebellion(s, "shu", non_ruler.id, shu_c.id)
    check("wrong-faction officer rejected by trigger_rebellion", ok_cap == false)

    -- Valid rebellion sets cooldown and blocks immediate repeat
    non_ruler.faction_id = "shu"
    non_ruler.city_id = shu_c.id
    shu_c.troops = 10000
    s.rebellion_cooldown = 0
    local ok_r1 = intr.trigger_rebellion(s, "shu", non_ruler.id, shu_c.id)
    check("valid rebellion triggers", ok_r1 == true and (s.rebellion_cooldown or 0) > 0)
    local ok_r2, reason_r2 = intr.trigger_rebellion(s, "shu", non_ruler.id, shu_c.id)
    check("rebellion cooldown enforced", ok_r2 == false and reason_r2 == "cooldown", tostring(reason_r2))
  end

  -- Succession never picks dead officer
  local dead_super = {
    id = "p84_dead_heir", name = "고인계승", faction_id = "shu", city_id = shu_c.id,
    alive = false, loyalty = 100, stats = { ldr = 120, war = 120, int = 120, pol = 120, cha = 120 },
    traits = { social = 50, daring = 50, cold = 50, principle = 50, dominance = 50, suspicion = 50 },
  }
  s.generals[#s.generals + 1] = dead_super
  local heir = intr.handle_succession(s, "shu")
  check("handle_succession never picks dead officer", heir ~= nil and heir.id ~= dead_super.id and heir.alive ~= false)
end

-- 5. Multi-year (24-turn) loop: zero NaN/negatives, zero dead rulers, zero trait mutations
do
  local bad_val, dead_rulers = 0, 0
  for _ = 1, 24 do
    if st.status ~= "playing" then break end
    engine.turn.end_turn(st)
    for _, v in pairs(st.relations or {}) do
      if not is_finite(v) or v < -100 or v > 100 then bad_val = bad_val + 1 end
    end
    for _, f in ipairs(state.alive_factions(st)) do
      if f.ruler_id then
        local r = state.get_general(st, f.ruler_id)
        if r and r.alive == false then dead_rulers = dead_rulers + 1 end
      end
    end
  end
  check("24-turn loop: zero out-of-bounds/NaN relations", bad_val == 0, tostring(bad_val))
  check("24-turn loop: zero dead-ruler leaks", dead_rulers == 0, tostring(dead_rulers))

  local mutated = 0
  for _, g in ipairs(st.generals) do
    if snap[g.id] then
      for _, ax in ipairs(pers.AXES) do
        if g.traits[ax] ~= snap[g.id][ax] then mutated = mutated + 1 end
      end
    end
  end
  check("24-turn loop: traits strictly read-only", mutated == 0, tostring(mutated))
end

print(string.format("ROTTK-1 P84 diplo/intrigue edges audit: %d passed, %d failed (traits=%d)",
  pass, fail, famous_count))
os.exit(fail == 0 and 0 or 1)
