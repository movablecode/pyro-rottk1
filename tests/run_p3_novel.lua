-- tests/run_p3_novel.lua — P3 (v0.122.2) Romance of the Three Kingdoms novel events tests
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

local function is_valid_utf8(s)
  if type(s) ~= "string" then return false end
  local i, len = 1, #s
  while i <= len do
    local b = s:byte(i)
    if b < 0x80 then i = i + 1
    elseif b >= 0xC2 and b <= 0xDF then
      local b2 = s:byte(i + 1)
      if not b2 or b2 < 0x80 or b2 > 0xBF then return false end
      i = i + 2
    elseif b >= 0xE0 and b <= 0xEF then
      local b2, b3 = s:byte(i + 1), s:byte(i + 2)
      if not b2 or not b3 or b2 < 0x80 or b2 > 0xBF or b3 < 0x80 or b3 > 0xBF then return false end
      i = i + 3
    elseif b >= 0xF0 and b <= 0xF4 then
      local b2, b3, b4 = s:byte(i + 1), s:byte(i + 2), s:byte(i + 3)
      if not b2 or not b3 or not b4 or b2 < 0x80 or b2 > 0xBF or b3 < 0x80 or b3 > 0xBF or b4 < 0x80 or b4 > 0xBF then return false end
      i = i + 4
    else return false end
  end
  return true
end

local engine = require("engine")
local nov = require("engine.novel_events")
local dlg = require("engine.dialogue")
local nov_data = require("data.novel_events")

-- 1. Exports & schema integrity
check("engine.novel_events exposed", engine.novel_events == nov)
check("novel_events count >= 10", #nov_data >= 10, tostring(#nov_data))

local seen_ids = {}
for _, ev in ipairs(nov_data) do
  check("unique id: " .. tostring(ev.id), type(ev.id) == "string" and not seen_ids[ev.id])
  seen_ids[ev.id] = true
  check("title utf8: " .. ev.id, is_valid_utf8(ev.title) and #ev.title > 0)
  check("speaker utf8: " .. ev.id, is_valid_utf8(ev.speaker) and #ev.speaker > 0)
  check("lines >= 1: " .. ev.id, type(ev.lines) == "table" and #ev.lines >= 1)
  for i, ln in ipairs(ev.lines or {}) do
    check("line utf8 " .. ev.id .. "[" .. i .. "]", is_valid_utf8(ln.speaker) and is_valid_utf8(ln.text) and #ln.text > 0)
  end
  check("choices >= 2: " .. ev.id, type(ev.choices) == "table" and #ev.choices >= 2)
  for i, ch in ipairs(ev.choices or {}) do
    check("choice label utf8 " .. ev.id .. "[" .. i .. "]", is_valid_utf8(ch.label) and type(ch.effect) == "table")
  end
end

-- 2. Year-specific triggers & deduplication
local st184 = engine.new({ scenario = "s184", seed = 100 })
local e184 = nov.check(st184)
check("s184 triggers 도원결의", e184 ~= nil and e184.id == "nov_oath_peach_garden", e184 and e184.id)
check("novel event sets is_novel=true", e184 and e184.is_novel == true)
check("novel event sets active_dialogue", st184.active_dialogue == e184)
-- Deduplication: checking again with cleared active_dialogue must NOT re-trigger same event
st184.active_dialogue = nil
local e184_2 = nov.check(st184)
check("s184 does not repeat 도원결의", not e184_2 or e184_2.id ~= "nov_oath_peach_garden")

local st200 = engine.new({ scenario = "s200", seed = 200 })
-- R2: battle_type events must NOT fire without a matching recent battle
local e200_bare = nov.check(st200)
check("s200 bare does not trigger 관도대전 병량 소각", not e200_bare or e200_bare.id ~= "nov_guandu_supply_burn", e200_bare and e200_bare.id)
-- Inject matching recent battle between 조조 and 원소
local cc200, ys200
for _, g in ipairs(st200.generals) do
  if g.name == "조조" and g.faction_id then cc200 = g end
  if g.name == "원소" and g.faction_id then ys200 = g end
end
st200.active_dialogue = nil
engine.state.record_battle(st200, {
  turn = st200.turn_count or 0, year = st200.year, month = st200.month,
  attacker_faction = cc200.faction_id, defender_faction = ys200.faction_id,
  attacker_general = cc200.name, attacker_general_id = cc200.id,
  defender_general = ys200.name, defender_general_id = ys200.id,
  winner = "attacker", captured = false,
})
local e200 = nov.check(st200)
check("s200 triggers 관도대전 병량 소각 after battle", e200 ~= nil and e200.id == "nov_guandu_supply_burn", e200 and e200.id)

local st208 = engine.new({ scenario = "s208", seed = 300 })
local zhouyu208, caocao208
for _, g in ipairs(st208.generals) do
  if g.name == "주유" and g.faction_id then zhouyu208 = g end
  if g.name == "조조" and g.faction_id then caocao208 = g end
end
engine.state.record_battle(st208, {
  turn = st208.turn_count or 0, year = st208.year, month = st208.month,
  attacker_faction = zhouyu208.faction_id, defender_faction = caocao208.faction_id,
  attacker_general = zhouyu208.name, attacker_general_id = zhouyu208.id,
  defender_general = caocao208.name, defender_general_id = caocao208.id,
  winner = "attacker", captured = false,
})
local seen208 = {}
for _ = 1, 3 do
  local ev = nov.check(st208)
  if ev then
    seen208[ev.id] = true
    st208.active_dialogue = nil
  end
end
check("s208 triggers 삼고초려", seen208["nov_three_visits"] == true)
check("s208 triggers 적벽대전 after battle", seen208["nov_red_cliffs_fire"] == true)

local st234 = engine.new({ scenario = "s234", seed = 400 })
local seen234 = {}
for _ = 1, 3 do
  local ev = nov.check(st234)
  if ev then
    seen234[ev.id] = true
    st234.active_dialogue = nil
  end
end
check("s234 triggers 오장원의 별", seen234["nov_wuzhangyuan_star"] == true)

-- 3. Apply choice via engine.dialogue.choose (delegation to novel_events.apply_choice)
local st_eff = engine.new({ scenario = "s184", player_faction = "shu", seed = 500 })
local ev_eff = nov.check(st_eff)
check("triggered 도원결의 for effect test", ev_eff ~= nil and ev_eff.id == "nov_oath_peach_garden")

local pcs = engine.state.faction_cities(st_eff, st_eff.player_faction)
local city = pcs[1]
local before_gold = city.gold
local before_troops = city.troops
local liubei = nil
for _, g in ipairs(st_eff.generals) do if g.name == "유비" then liubei = g; break end end
local before_daring = liubei.traits.daring
local before_dom = liubei.traits.dominance

-- Choice 2: gold +300, troops +1200 (traits are read-only)
local ok_c, ch = dlg.choose(st_eff, 2)
check("dialogue.choose delegates novel event cleanly", ok_c == true and ch ~= nil)
check("active_dialogue cleared after choose", st_eff.active_dialogue == nil)
check("city gold increased by 300", city.gold == before_gold + 300, city.gold .. " vs " .. before_gold)
check("city troops increased by 1200", city.troops == before_troops + 1200, city.troops .. " vs " .. before_troops)
check("trait daring unchanged (read-only)", liubei.traits.daring == before_daring, tostring(liubei.traits.daring) .. " vs " .. tostring(before_daring))
check("trait dominance unchanged (read-only)", liubei.traits.dominance == before_dom, tostring(liubei.traits.dominance) .. " vs " .. tostring(before_dom))

-- 4. Choice 1 loyalty + benevolence + troops
local st_loy = engine.new({ scenario = "s208", player_faction = "shu", seed = 600 })
local ev_loy = nov.check(st_loy) -- nov_three_visits
check("s208 first novel event is 삼고초려", ev_loy ~= nil and ev_loy.id == "nov_three_visits")
local city2 = engine.state.faction_cities(st_loy, "shu")[1]
local b_food = city2.food
local b_gold = city2.gold
local ok_c2 = nov.apply_choice(st_loy, ev_loy, 1)
check("apply_choice(1) ok", ok_c2 == true)
check("city food increased by 600", city2.food == b_food + 600)
check("city gold increased by 400", city2.gold == b_gold + 400)

print(string.format("ROTTK-1 P3 novel events tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
