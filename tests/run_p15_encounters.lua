-- tests/run_p15_encounters.lua — P15 two-officer encounter events tests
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
local enc = require("engine.encounters")
local enc_data = require("data.encounter_lines")
local pers = require("engine.personality")

-- 1. Exports & data integrity
check("engine.encounters exposed", engine.encounters == enc)
check("engine.encounter_lines exposed", engine.encounter_lines == enc_data)

local type_cnt = 0
for kind, spec in pairs(enc_data.BY_TYPE) do
  type_cnt = type_cnt + 1
  check("BY_TYPE title utf8: " .. kind, is_valid_utf8(spec.title) and #spec.title > 0)
  check("BY_TYPE lines >= 2: " .. kind, type(spec.lines) == "table" and #spec.lines >= 2)
  for i, ln in ipairs(spec.lines or {}) do
    check("BY_TYPE line utf8 " .. kind .. "[" .. i .. "]", is_valid_utf8(ln.text) and #ln.text > 0)
  end
end
check("BY_TYPE >= 6 types", type_cnt >= 6, tostring(type_cnt))

local fp_cnt = 0
for key, fp in pairs(enc_data.FAMOUS_PAIRS) do
  fp_cnt = fp_cnt + 1
  check("FAMOUS_PAIRS title utf8: " .. key, is_valid_utf8(fp.title) and #fp.title > 0)
  check("FAMOUS_PAIRS lines >= 2: " .. key, type(fp.lines) == "table" and #fp.lines >= 2)
end
check("FAMOUS_PAIRS >= 8 pairs", fp_cnt >= 8, tostring(fp_cnt))

-- 2. classify_pair triggers
local st = engine.new({ seed = 151515 })
local by_name = {}
for _, g in ipairs(st.generals) do by_name[g.name] = g end

local k_lb_cc, fp_lb_cc = enc.classify_pair(st, by_name["유비"], by_name["조조"])
check("유비×조조 matches famous pair 청매자주", k_lb_cc == "rival_debate" and fp_lb_cc ~= nil and fp_lb_cc.title == "청매자주 논영웅")

local k_gy_zf = enc.classify_pair(st, by_name["관우"], by_name["장비"])
check("관우×장비 matches sworn_reunion", k_gy_zf == "sworn_reunion")

-- Synthetic trait-based pairs
local g_imp_a = { id = "t_a", name = "갑", traits = { social = 40, daring = 50, cold = 60, principle = 85, dominance = 40, suspicion = 70 } }
local g_imp_b = { id = "t_b", name = "을", traits = { social = 50, daring = 60, cold = 70, principle = 20, dominance = 70, suspicion = 50 } }
check("impeach triggered by principle+suspicion vs low principle", enc.classify_pair(st, g_imp_a, g_imp_b) == "impeach")

local g_ban_a = { id = "t_c", name = "병", traits = { social = 80, daring = 50, cold = 40, principle = 60, dominance = 40, suspicion = 30 } }
local g_ban_b = { id = "t_d", name = "정", traits = { social = 78, daring = 45, cold = 45, principle = 60, dominance = 45, suspicion = 35 } }
check("banquet triggered by two high-social", enc.classify_pair(st, g_ban_a, g_ban_b) == "banquet")

local g_sp_a = { id = "t_e", name = "무", traits = { social = 40, daring = 85, cold = 40, principle = 60, dominance = 50, suspicion = 40 } }
local g_sp_b = { id = "t_f", name = "기", traits = { social = 40, daring = 80, cold = 40, principle = 60, dominance = 50, suspicion = 40 } }
check("spar triggered by two high-daring", enc.classify_pair(st, g_sp_a, g_sp_b) == "spar")

local g_pw_a = { id = "t_g", name = "경", traits = { social = 40, daring = 50, cold = 80, principle = 50, dominance = 80, suspicion = 50 } }
local g_pw_b = { id = "t_h", name = "신", traits = { social = 40, daring = 50, cold = 75, principle = 50, dominance = 75, suspicion = 50 } }
check("power_clash triggered by cold+dominance pair", enc.classify_pair(st, g_pw_a, g_pw_b) == "power_clash")

-- 3. Snapshot traits before tick_turn (read-only invariant)
local snap = {}
for i, g in ipairs(st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

local evs = enc.tick_turn(st, { chance = 1.0, max_per_turn = 2 })
check("tick_turn returns 1..2 encounters at chance=1.0", #evs >= 1 and #evs <= 2, tostring(#evs))
check("encounter dialogue follows P2 schema",
  type(evs[1].dialogue) == "table" and evs[1].dialogue.speaker ~= nil and evs[1].dialogue.listener ~= nil and #evs[1].dialogue.lines >= 2)

-- 4. Determinism
local st_a = engine.new({ seed = 77777 })
local st_b = engine.new({ seed = 77777 })
local ea = enc.tick_turn(st_a, { chance = 1.0, max_per_turn = 2 })
local eb = enc.tick_turn(st_b, { chance = 1.0, max_per_turn = 2 })
check("tick_turn deterministic", #ea == #eb and ea[1].title == eb[1].title and ea[1].actor_id == eb[1].actor_id)

-- 5. Save/load compatibility & strict trait immutability
local dump = engine.save.dumps(st)
local loaded, lerr = engine.save.loads(dump)
check("save/load preserves encounter_log", loaded ~= nil and #loaded.encounter_log == #st.encounter_log, tostring(lerr))

local mutated = 0
for i, g in ipairs(st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("all 528 generals traits strictly immutable", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P15 encounters tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
