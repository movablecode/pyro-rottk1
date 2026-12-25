-- tests/run_p94_hooks_emergent_edges.lua — P94: Emergent Lines, Dialogue Hooks & Domestic Lines Audit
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

local function is_placeholder(s)
  if type(s) ~= "string" then return false end
  if s:find("TODO", 1, true) or s:find("TBD", 1, true) or s:find("FIXME", 1, true) then
    return true
  end
  if s:match("{[%a_][%w_]*}") then return true end
  return false
end

local engine = require("engine")
local em = require("engine.emergent")
local enc = require("engine.encounters")
local pers = engine.personality
local traits_data = require("data.traits")
local dh_data = require("data.dialogue_hooks")
local em_data = require("data.emergent_lines")
local dm_data = require("data.domestic_lines")

local st = engine.new({ scenario = "s190", player_faction = "shu", seed = 9401 })
local snap = {}
for _, g in ipairs(st.generals) do
  snap[g.id] = {}
  for _, ax in ipairs(pers.AXES) do snap[g.id][ax] = g.traits[ax] end
end

local ga = st.generals[1]
local gb = st.generals[2]

-- 1. engine/emergent.lua edge cases
do
  check("emergent.tick_turn(nil st) returns empty table", type(em.tick_turn(nil)) == "table" and #em.tick_turn(nil) == 0)
  check("emergent.events_since(nil st) returns empty table", type(em.events_since(nil, 5)) == "table" and #em.events_since(nil, 5) == 0)
  local ok_ax, ax = pcall(em.pick_axis, nil, nil)
  check("emergent.pick_axis(nil, nil) no crash", ok_ax == true and type(ax) == "string")
  local ok_w, w = pcall(em.action_weight, nil, "bogus_axis")
  check("emergent.action_weight(nil, bogus) finite >= 5", ok_w == true and type(w) == "number" and w >= 5)
  local ok_c = pcall(em.pick_combo, nil)
  check("emergent.pick_combo(nil) no crash", ok_c == true)
  local dead_g = { id = "p94_dead", name = "고인", alive = false, traits = { social = 80, daring = 80, cold = 80, principle = 80, dominance = 80, suspicion = 80 } }
  local ok_dw = pcall(em.action_weight, dead_g, "social")
  check("emergent.action_weight(dead_g) no crash", ok_dw == true)
end

-- 2. engine/encounters.lua edge cases
do
  check("encounters.tick_turn(nil st) returns empty table", type(enc.tick_turn(nil)) == "table" and #enc.tick_turn(nil) == 0)
  check("encounters.classify_pair(self) returns nil", enc.classify_pair(st, ga, ga) == nil)
  check("encounters.build_encounter(nil st) returns nil", enc.build_encounter(nil, ga, gb, "banquet") == nil)
  check("encounters.build_encounter(self) returns nil", enc.build_encounter(st, ga, ga, "banquet") == nil)

  local saved_alive = ga.alive
  ga.alive = false
  check("encounters.classify_pair rejects dead officer", enc.classify_pair(st, ga, gb) == nil)
  check("encounters.build_encounter rejects dead officer", enc.build_encounter(st, ga, gb, "banquet") == nil)
  ga.alive = saved_alive

  -- Uncurated pair fallback builds cleanly
  local u1 = { id = "p94_u1", name = "무명갑", alive = true, city_id = ga.city_id, loyalty = 70, traits = { social = 70, daring = 50, cold = 50, principle = 50, dominance = 50, suspicion = 50 } }
  local u2 = { id = "p94_u2", name = "무명을", alive = true, city_id = ga.city_id, loyalty = 70, traits = { social = 70, daring = 50, cold = 50, principle = 50, dominance = 50, suspicion = 50 } }
  local ev = enc.build_encounter(st, u1, u2, "banquet", nil)
  check("uncurated pair fallback builds valid encounter", type(ev) == "table" and type(ev.dialogue) == "table" and #(ev.dialogue.lines or {}) >= 1)
end

-- 3. All 129 curated officers across the 3 hero-voice pools
local curated = {}
for name in pairs(traits_data.FAMOUS or {}) do curated[#curated + 1] = name end
table.sort(curated)
check("curated count == 129", #curated == 129, tostring(#curated))

local function audit_pool(label, pool)
  local missing, empty_s, bad_utf8, ph = 0, 0, 0, 0
  local total_strings = 0
  local function scan(v)
    local t = type(v)
    if t == "string" then
      total_strings = total_strings + 1
      if #v == 0 then empty_s = empty_s + 1 end
      if not is_valid_utf8(v) then bad_utf8 = bad_utf8 + 1 end
      if is_placeholder(v) then ph = ph + 1 end
    elseif t == "table" then
      for _, val in pairs(v) do scan(val) end
    end
  end
  for _, name in ipairs(curated) do
    local entry = pool[name]
    if entry == nil then
      missing = missing + 1
    else
      local before = total_strings
      scan(entry)
      if total_strings == before then empty_s = empty_s + 1 end
    end
  end
  print(string.format("[p94 %s] missing=%d strings=%d empty=%d bad_utf8=%d placeholders=%d",
    label, missing, total_strings, empty_s, bad_utf8, ph))
  check(label .. " 129/129 present", missing == 0, tostring(missing))
  check(label .. " zero empty strings", empty_s == 0, tostring(empty_s))
  check(label .. " valid UTF-8", bad_utf8 == 0, tostring(bad_utf8))
  check(label .. " zero placeholders", ph == 0, tostring(ph))
end

audit_pool("dialogue_hooks.FAMOUS", dh_data.FAMOUS or {})
audit_pool("emergent_lines.FAMOUS", em_data.FAMOUS or {})
audit_pool("domestic_lines.FAMOUS", dm_data.FAMOUS or {})

-- 4. Traits strictly read-only
local mutated = 0
for _, g in ipairs(st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[g.id][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only (0 mutations)", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P94 hooks/emergent/domestic audit: %d passed, %d failed (traits=%d)",
  pass, fail, #curated))
os.exit(fail == 0 and 0 or 1)
