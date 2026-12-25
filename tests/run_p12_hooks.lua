-- tests/run_p12_hooks.lua — P12 (v0.122.14) dialogue hooks & emergent combo tests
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
local dh = require("engine.dialogue_hooks")
local dh_data = require("data.dialogue_hooks")
local pers = require("engine.personality")
local emg = require("engine.emergent")

-- 1. Exports & data integrity
check("engine.dialogue_hooks exposed", engine.dialogue_hooks == dh)
check("engine.dialogue_hook_data exposed", engine.dialogue_hook_data == dh_data)

local famous_cnt = 0
for name, lines in pairs(dh_data.FAMOUS) do
  famous_cnt = famous_cnt + 1
  check("famous has >= 3 lines: " .. name, type(lines) == "table" and #lines >= 3, tostring(lines and #lines))
  for i, ln in ipairs(lines or {}) do
    check("famous utf8 " .. name .. "[" .. i .. "]", is_valid_utf8(ln) and #ln > 0)
  end
end
check("FAMOUS >= 30 officers", famous_cnt >= 30, tostring(famous_cnt))

local hook_keys = { "battle_win", "battle_lose", "city_capture", "officer_fall", "dip_ally", "dip_truce", "dip_betray", "dom_success", "dom_fail" }
for combo, pool in pairs(dh_data.BY_COMBO) do
  for _, hk in ipairs(hook_keys) do
    check("combo " .. combo .. " covers " .. hk, is_valid_utf8(pool[hk]) and #pool[hk] > 0)
  end
end

-- 2. Trait combo classification differentiation
local st = engine.new({ seed = 12345 })
local by_name = {}
for _, g in ipairs(st.generals) do by_name[g.name] = g end

local caocao = by_name["조조"]
local liubei = by_name["유비"]
local guanyu = by_name["관우"]
local zhuge  = by_name["제갈량"]
local simayi = by_name["사마의"]
local lubu   = by_name["여포"]

check("조조 combo is cold_opportunist", dh.classify_combo(caocao) == "cold_opportunist", dh.classify_combo(caocao))
check("사마의 combo is cold_opportunist", dh.classify_combo(simayi) == "cold_opportunist", dh.classify_combo(simayi))
check("유비 combo is warm_principle", dh.classify_combo(liubei) == "warm_principle", dh.classify_combo(liubei))
check("제갈량 combo is cold_principle", dh.classify_combo(zhuge) == "cold_principle", dh.classify_combo(zhuge))
check("여포 combo is daring_opportunist", dh.classify_combo(lubu) == "daring_opportunist", dh.classify_combo(lubu))
check("조조 combo ~= 유비 combo", dh.classify_combo(caocao) ~= dh.classify_combo(liubei))

-- 3. Snapshot traits before all hook calls (read-only invariant)
local snap = {}
for i, g in ipairs(st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

-- 4. Battle, Diplomacy, Domestic hooks return valid P2 schema + toast
for _, outcome in ipairs({ "win", "lose", "capture", "fall" }) do
  local r = dh.on_battle(st, liubei, guanyu, outcome)
  check("on_battle " .. outcome .. " returns P2 dialogue",
    type(r.dialogue) == "table" and r.dialogue.speaker.name == "유비" and #r.dialogue.lines == 2 and r.dialogue.index == 1)
  check("on_battle " .. outcome .. " toast valid", type(r.toast) == "string" and is_valid_utf8(r.toast))
end

for _, kind in ipairs({ "ally", "truce", "betray" }) do
  local r = dh.on_diplomacy(st, caocao, kind)
  check("on_diplomacy " .. kind .. " returns P2 dialogue",
    type(r.dialogue) == "table" and r.dialogue.speaker.name == "조조" and #r.dialogue.lines == 1)
end

local rd_ok = dh.on_domestic(st, zhuge, liubei, true)
check("on_domestic success includes peer comment", #rd_ok.dialogue.lines == 2)
local rd_fl = dh.on_domestic(st, zhuge, liubei, false)
check("on_domestic fail includes peer comment", #rd_fl.dialogue.lines == 2)

-- 5. Emergent combo actions
check("emergent pick_combo returns table for 조조/여포/관우",
  emg.pick_combo(caocao) ~= nil and emg.pick_combo(lubu) ~= nil and emg.pick_combo(guanyu) ~= nil)
check("emergent pick_combo differentiates archetypes",
  emg.pick_combo(lubu).kind ~= emg.pick_combo(guanyu).kind)

-- 6. Determinism check
local st_a = engine.new({ seed = 9876 })
local st_b = engine.new({ seed = 9876 })
local ra = dh.on_battle(st_a, st_a.generals[1], st_a.generals[2], "win")
local rb = dh.on_battle(st_b, st_b.generals[1], st_b.generals[2], "win")
check("on_battle deterministic", ra.toast == rb.toast)

-- 7. Verify strict trait immutability
local mutated = 0
for i, g in ipairs(st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits 100% read-only across all hooks", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P12 dialogue hooks tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
