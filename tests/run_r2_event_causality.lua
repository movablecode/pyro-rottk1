-- tests/run_r2_event_causality.lua — R2 event causality tests (v0.122.340)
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
local state = require("engine.state")
local battle = require("engine.battle")
local nov = require("engine.novel_events")
local save = require("engine.save")
local nov_data = require("data.novel_events")

local function find_gen(st, name)
  for _, g in ipairs(st.generals) do
    if g.name == name and g.faction_id ~= nil then return g end
  end
  return nil
end

local function find_entry(id)
  for _, e in ipairs(nov_data) do
    if e.id == id then return e end
  end
  return nil
end

-- 1. Metadata: battle_type events present & lookback constant
local battle_count = 0
for _, e in ipairs(nov_data) do
  if e.battle_type == true then battle_count = battle_count + 1 end
end
check("BATTLE_LOOKBACK_TURNS == 6", nov.BATTLE_LOOKBACK_TURNS == 6, tostring(nov.BATTLE_LOOKBACK_TURNS))
check("battle_type events tagged >= 20", battle_count >= 20, tostring(battle_count))

local guandu_ev = find_entry("nov_guandu_supply_burn")
check("nov_guandu_supply_burn is battle_type", guandu_ev and guandu_ev.battle_type == true)
local three_visits_ev = find_entry("nov_three_visits")
check("nov_three_visits is NOT battle_type", three_visits_ev and not three_visits_ev.battle_type)

-- 2. Bare s200 scenario with NO battle_history must NOT fire nov_guandu_supply_burn
local st200 = engine.new({ scenario = "s200", seed = 200 })
check("state.new initializes battle_history={}", type(st200.battle_history) == "table" and #st200.battle_history == 0)
local seen200 = {}
for _ = 1, 20 do
  local ev = nov.check(st200)
  if not ev then break end
  seen200[ev.id] = true
  st200.active_dialogue = nil
end
check("bare s200 does NOT trigger nov_guandu_supply_burn", not seen200["nov_guandu_supply_burn"])
check("bare s200 triggers zero battle_type events", (function()
  for id, _ in pairs(seen200) do
    local e = find_entry(id)
    if e and e.battle_type == true then return false end
  end
  return true
end)())
check("nov_guandu_supply_burn NOT marked seen when skipped", not (st200.seen_novel_events and st200.seen_novel_events["nov_guandu_supply_burn"]))

-- 3. Real battle.attack records 1 entry with accurate pre-capture factions & general fields
local st_b = engine.new({ scenario = "s200", seed = 201 })
-- Find adjacent hostile cities
local from_c, to_c
for _, c in ipairs(st_b.cities) do
  if c.faction_id and (c.troops or 0) > 0 then
    for _, nid in ipairs(c.neighbors or {}) do
      local nb = state.get_city(st_b, nid)
      if nb and nb.faction_id and nb.faction_id ~= c.faction_id then
        from_c, to_c = c, nb
        break
      end
    end
  end
  if from_c then break end
end
check("found adjacent hostile cities for battle test", from_c ~= nil and to_c ~= nil)
local orig_att_fac = from_c.faction_id
local orig_def_fac = to_c.faction_id
-- Make attacker overwhelming so battle definitely succeeds and captures
from_c.troops = 50000
from_c.food = 50000
from_c.gold = 10000
to_c.troops = 100
to_c.defense = 10
local att_gens = state.city_generals(st_b, from_c.id)
local def_gens = state.city_generals(st_b, to_c.id)
local ok_atk, res = battle.attack(st_b, from_c.id, to_c.id, 10000, att_gens[1] and att_gens[1].id or nil)
check("battle.attack succeeded", ok_atk == true, tostring(res))
check("battle_history has 1 record", #st_b.battle_history == 1, tostring(#st_b.battle_history))
local rec = st_b.battle_history[1]
check("rec.turn matches st.turn_count", rec and rec.turn == (st_b.turn_count or 0))
check("rec.from_city_id correct", rec and rec.from_city_id == from_c.id)
check("rec.to_city_id correct", rec and rec.to_city_id == to_c.id)
check("rec.attacker_faction is pre-capture attacker", rec and rec.attacker_faction == orig_att_fac, tostring(rec and rec.attacker_faction))
check("rec.defender_faction is pre-capture defender", rec and rec.defender_faction == orig_def_fac, tostring(rec and rec.defender_faction))
check("rec.captured is true", rec and rec.captured == true)
if #att_gens > 0 then
  check("rec.attacker_general_id matches", rec.attacker_general_id == att_gens[1].id)
  check("rec.attacker_general matches", rec.attacker_general == att_gens[1].name)
end
if #def_gens > 0 then
  check("rec.defender_general_id set", rec.defender_general_id ~= nil)
  check("rec.defender_general set", rec.defender_general ~= nil)
end

-- 4. Matching battle immediately unlocks nov_guandu_supply_burn
local st_hit = engine.new({ scenario = "s200", seed = 202 })
local caocao = find_gen(st_hit, "조조")
local yuanshao = find_gen(st_hit, "원소")
check("found 조조 and 원소 in s200", caocao ~= nil and yuanshao ~= nil)
check("조조 and 원소 in different factions", caocao.faction_id ~= yuanshao.faction_id)
check("before battle: battle_causality_ok is false", nov.battle_causality_ok(st_hit, guandu_ev) == false)

state.record_battle(st_hit, {
  turn = st_hit.turn_count or 0,
  year = st_hit.year, month = st_hit.month,
  from_city_id = caocao.city_id, to_city_id = yuanshao.city_id,
  attacker_faction = caocao.faction_id, defender_faction = yuanshao.faction_id,
  attacker_general = caocao.name, defender_general = yuanshao.name,
  attacker_general_id = caocao.id, defender_general_id = yuanshao.id,
  winner = "attacker", captured = false,
})
check("after battle: battle_causality_ok is true", nov.battle_causality_ok(st_hit, guandu_ev) == true)
local ev_hit = nov.check(st_hit)
check("nov.check triggers nov_guandu_supply_burn after matching battle", ev_hit ~= nil and ev_hit.id == "nov_guandu_supply_burn", ev_hit and ev_hit.id)

-- 5. Same-faction required_generals blocks battle event
local st_same = engine.new({ scenario = "s200", seed = 203 })
local cc2 = find_gen(st_same, "조조")
local ys2 = find_gen(st_same, "원소")
local old_ys_fac = ys2.faction_id
ys2.faction_id = cc2.faction_id
state.record_battle(st_same, {
  turn = st_same.turn_count or 0,
  year = st_same.year, month = st_same.month,
  attacker_faction = cc2.faction_id, defender_faction = old_ys_fac,
  attacker_general = cc2.name, attacker_general_id = cc2.id,
  winner = "attacker", captured = false,
})
check("same faction blocks battle_causality_ok", nov.battle_causality_ok(st_same, guandu_ev) == false)

-- 6. Lookback expiry: battles older than 6 turns are excluded
local st_old = engine.new({ scenario = "s200", seed = 204 })
st_old.turn_count = 10
local cc3 = find_gen(st_old, "조조")
local ys3 = find_gen(st_old, "원소")
state.record_battle(st_old, {
  turn = 3, -- 10 - 3 = 7 > 6
  year = st_old.year, month = st_old.month,
  attacker_faction = cc3.faction_id, defender_faction = ys3.faction_id,
  attacker_general = cc3.name, attacker_general_id = cc3.id,
  defender_general = ys3.name, defender_general_id = ys3.id,
  winner = "attacker", captured = false,
})
check("battle 7 turns ago is excluded", nov.battle_causality_ok(st_old, guandu_ev) == false)
state.record_battle(st_old, {
  turn = 4, -- 10 - 4 = 6 <= 6
  year = st_old.year, month = st_old.month,
  attacker_faction = cc3.faction_id, defender_faction = ys3.faction_id,
  attacker_general = cc3.name, attacker_general_id = cc3.id,
  defender_general = ys3.name, defender_general_id = ys3.id,
  winner = "attacker", captured = false,
})
check("battle exactly 6 turns ago is accepted", nov.battle_causality_ok(st_old, guandu_ev) == true)

-- 7. Ring buffer cap at 40
local st_cap = engine.new({ scenario = "s200", seed = 205 })
for i = 1, 55 do
  state.record_battle(st_cap, {
    turn = i, year = 200, month = 1,
    attacker_faction = "wei", defender_faction = "shu",
    winner = "attacker", captured = false,
  })
end
check("battle_history capped at 40", #st_cap.battle_history == 40, tostring(#st_cap.battle_history))
check("oldest retained is turn 16", st_cap.battle_history[1].turn == 16, tostring(st_cap.battle_history[1].turn))
check("newest retained is turn 55", st_cap.battle_history[40].turn == 55, tostring(st_cap.battle_history[40].turn))

-- Save/load preserves & normalizes battle_history
local raw = save.dumps(st_cap)
local loaded, err = save.loads(raw)
check("save roundtrip ok", loaded ~= nil, tostring(err))
check("loaded battle_history length 40", loaded and type(loaded.battle_history) == "table" and #loaded.battle_history == 40)

-- 8. Non-battle event (nov_three_visits) still fires WITHOUT battle_history
local st208 = engine.new({ scenario = "s208", seed = 300 })
check("s208 has no battle_history", #st208.battle_history == 0)
local ev208 = nov.check(st208)
check("nov_three_visits fires without battle_history", ev208 ~= nil and ev208.id == "nov_three_visits", ev208 and ev208.id)

-- 9. R3-1: Same-faction co-battle rule (attacker_generals / defender_generals)
local baima_ev = find_entry("nov_caocao_baima_relief")
check("nov_caocao_baima_relief is battle_type", baima_ev and baima_ev.battle_type == true)
local st_co = engine.new({ scenario = "s200", seed = 400 })
local cc_co = find_gen(st_co, "조조")
local zl_co = find_gen(st_co, "장료")
local ys_co = find_gen(st_co, "원소")
check("조조 and 장료 share faction in s200", cc_co and zl_co and cc_co.faction_id == zl_co.faction_id)
-- Only 1 fought -> blocked
state.record_battle(st_co, {
  turn = st_co.turn_count or 0, year = st_co.year, month = st_co.month,
  attacker_faction = cc_co.faction_id, defender_faction = ys_co.faction_id,
  attacker_general = cc_co.name, attacker_general_id = cc_co.id,
  attacker_generals = { { id = cc_co.id, name = cc_co.name } },
  defender_generals = { { id = ys_co.id, name = ys_co.name } },
  winner = "attacker", captured = false,
})
check("same-faction co-battle blocked when only 1 fought", nov.battle_causality_ok(st_co, baima_ev) == false)
-- Opposite sides -> blocked
st_co.battle_history = {}
state.record_battle(st_co, {
  turn = st_co.turn_count or 0, year = st_co.year, month = st_co.month,
  attacker_faction = cc_co.faction_id, defender_faction = ys_co.faction_id,
  attacker_generals = { { id = cc_co.id, name = cc_co.name } },
  defender_generals = { { id = zl_co.id, name = zl_co.name } },
  winner = "attacker", captured = false,
})
check("same-faction co-battle blocked when on opposite sides", nov.battle_causality_ok(st_co, baima_ev) == false)
-- Both on attacker side -> allowed
st_co.battle_history = {}
state.record_battle(st_co, {
  turn = st_co.turn_count or 0, year = st_co.year, month = st_co.month,
  attacker_faction = cc_co.faction_id, defender_faction = ys_co.faction_id,
  attacker_general = cc_co.name, attacker_general_id = cc_co.id,
  attacker_generals = { { id = cc_co.id, name = cc_co.name }, { id = zl_co.id, name = zl_co.name } },
  defender_generals = { { id = ys_co.id, name = ys_co.name } },
  winner = "attacker", captured = false,
})
check("same-faction co-battle allowed when both on attacker side", nov.battle_causality_ok(st_co, baima_ev) == true)
-- Both on defender side -> allowed
st_co.battle_history = {}
state.record_battle(st_co, {
  turn = st_co.turn_count or 0, year = st_co.year, month = st_co.month,
  attacker_faction = ys_co.faction_id, defender_faction = cc_co.faction_id,
  defender_general = cc_co.name, defender_general_id = cc_co.id,
  attacker_generals = { { id = ys_co.id, name = ys_co.name } },
  defender_generals = { { id = cc_co.id, name = cc_co.name }, { id = zl_co.id, name = zl_co.name } },
  winner = "defender", captured = false,
})
check("same-faction co-battle allowed when both on defender side", nov.battle_causality_ok(st_co, baima_ev) == true)
-- Save roundtrip preserves attacker_generals / defender_generals
local co_loaded = save.loads(save.dumps(st_co))
check("save roundtrip preserves defender_generals", co_loaded and co_loaded.battle_history[1] and #co_loaded.battle_history[1].defender_generals == 2)
-- Also verify battle.attack populated attacker_generals
check("battle.attack populates attacker_generals", type(rec.attacker_generals) == "table" and (#att_gens == 0 or #rec.attacker_generals >= 1))

-- 10. R3-2: battle_require_win direction check
check("nov_guandu_supply_burn has battle_require_win", guandu_ev and guandu_ev.battle_require_win == true)
local st_win = engine.new({ scenario = "s200", seed = 401 })
local cc_w = find_gen(st_win, "조조")
local ys_w = find_gen(st_win, "원소")
-- Speaker(조조) loses -> blocked
state.record_battle(st_win, {
  turn = st_win.turn_count or 0, year = st_win.year, month = st_win.month,
  attacker_faction = cc_w.faction_id, defender_faction = ys_w.faction_id,
  attacker_general = cc_w.name, attacker_general_id = cc_w.id,
  defender_general = ys_w.name, defender_general_id = ys_w.id,
  winner = "defender", captured = false,
})
check("battle_require_win blocks when speaker(조조) loses", nov.battle_causality_ok(st_win, guandu_ev) == false)
-- Speaker(조조) wins -> allowed
st_win.battle_history = {}
state.record_battle(st_win, {
  turn = st_win.turn_count or 0, year = st_win.year, month = st_win.month,
  attacker_faction = cc_w.faction_id, defender_faction = ys_w.faction_id,
  attacker_general = cc_w.name, attacker_general_id = cc_w.id,
  defender_general = ys_w.name, defender_general_id = ys_w.id,
  winner = "attacker", captured = false,
})
check("battle_require_win allows when speaker(조조) wins", nov.battle_causality_ok(st_win, guandu_ev) == true)
-- Check total battle_type & battle_require_win counts
local bt_total, bw_total = 0, 0
for _, e in ipairs(nov_data) do
  if e.battle_type == true then bt_total = bt_total + 1 end
  if e.battle_require_win == true then bw_total = bw_total + 1 end
end
check("battle_type count == 28", bt_total == 28, tostring(bt_total))
check("battle_require_win count == 7", bw_total == 7, tostring(bw_total))

print(string.format("ROTTK-1 R2 event causality tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
