-- tests/run_c1_family.lua — C1 CK-style Family / Bloodline layer test suite
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
local family = require("engine.family")
local intrigue = require("engine.intrigue")

local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then
    pass = pass + 1
  else
    fail = fail + 1
    print("FAIL: " .. name .. (detail and (" — " .. tostring(detail)) or ""))
  end
end

local st = engine.new({ seed = 42, player_faction = "shu" })

-- 1. Gender & female officer roster checks
local m_cnt, f_cnt, missing_gender, court_cnt = 0, 0, 0, 0
for _, g in ipairs(st.generals) do
  if g.gender == "M" then m_cnt = m_cnt + 1
  elseif g.gender == "F" then f_cnt = f_cnt + 1
  else missing_gender = missing_gender + 1 end
  if g.role == "court" then court_cnt = court_cnt + 1 end
end
check("all generals have gender field", missing_gender == 0, tostring(missing_gender))
check("total generals >= 678", #st.generals >= 678, tostring(#st.generals))
check("female officers >= 150", f_cnt >= 150, tostring(f_cnt))
check("court-only female officers >= 150", court_cnt >= 150, tostring(court_cnt))

local chosun = engine.state.get_general(st, "g028")
check("g028 초선 is female", chosun and chosun.gender == "F")

local ssk = engine.state.get_general(st, "g531")
check("g531 손상향 is female court role", ssk and ssk.gender == "F" and ssk.role == "court")
check("court officer excluded from military command", family.is_military_eligible(ssk) == false)
check("standard officer eligible for military command", family.is_military_eligible(engine.state.get_general(st, "g002")) == true)

-- 2. Historical family records via family.of
local cao = family.of(st, "g011")
check("조조 family_id is fam_cao", cao and cao.family_id == "fam_cao")
check("조조 spouse is 변부인 (g543)", cao and cao.spouse_id == "g543")
check("조조 has children >= 3", cao and #cao.children >= 3, cao and #cao.children or 0)

local sun_q = family.of(st, "g021")
check("손권 father is 손견 (g064)", sun_q and sun_q.father_id == "g064")
local q_sibs = family.siblings(st, "g021")
check("손권 has siblings (손책, 손상향)", #q_sibs >= 2, #q_sibs)

local liu_s = family.of(st, "g147")
check("유선 father is 유비 (g001)", liu_s and liu_s.father_id == "g001")

-- 3. Kinship distance checks
local rel, dist
rel, dist = family.kin(st, "g011", "g011")
check("kin self", rel == "self" and dist == 0, tostring(rel) .. ":" .. tostring(dist))
rel, dist = family.kin(st, "g011", "g543")
check("kin 조조-변부인 spouse", rel == "spouse" and dist == 1, tostring(rel))
rel, dist = family.kin(st, "g011", "g088")
check("kin 조조-조비 child", rel == "child" and dist == 1, tostring(rel))
rel, dist = family.kin(st, "g088", "g011")
check("kin 조비-조조 parent", rel == "parent" and dist == 1, tostring(rel))
rel, dist = family.kin(st, "g088", "g089")
check("kin 조비-조식 sibling", rel == "sibling" and dist == 2, tostring(rel))
rel, dist = family.kin(st, "g002", "g038")
check("kin 관우-관평 child", rel == "child" and dist == 1, tostring(rel))
rel, dist = family.kin(st, "g012", "g052")
check("kin 사마의-사마사 child", rel == "child" and dist == 1, tostring(rel))
rel, dist = family.kin(st, "g072", "g071")
check("kin 제갈근-제갈각 child", rel == "child" and dist == 1, tostring(rel))
rel, dist = family.kin(st, "g027", "g541")
check("kin 여포-여령기 child", rel == "child" and dist == 1, tostring(rel))
rel, dist = family.kin(st, "g011", "g001")
check("kin 조조-유비 none", rel == "none" and dist == 99, tostring(rel))

-- 4. Virtual officer assigned default faction clan
local vfam = family.of(st, "g500")
check("virtual officer assigned family_id", vfam and vfam.family_id ~= nil)

-- 5. Bloodline heir priority & intrigue.handle_succession integration
local wei = engine.state.get_faction(st, "wei")
wei.ruler_id = "g011" -- 조조
local heirs = family.heirs(st, "wei")
check("family.heirs returns ranked list", #heirs > 0)
check("top wei heir is close blood kin (child)", heirs[1].relation == "child", tostring(heirs[1].relation) .. ":" .. tostring(heirs[1].id))

local heir, old_r = intrigue.handle_succession(st, "wei")
check("handle_succession elects blood heir", heir and (heir.id == "g088" or heir.id == "g089" or heir.id == "g550"), heir and heir.id or "nil")
check("old ruler recorded", old_r == "g011")

-- 6. tick_turn
local t1 = family.tick_turn(st)
local t2 = family.tick_turn(st)
check("family.tick_turn increments counter", t1 == 1 and t2 == 2, tostring(t1) .. "," .. tostring(t2))

-- 7. engine.init facade exposes family
check("engine.family exported", engine.family ~= nil and type(engine.family.of) == "function")

print(string.format("ROTTK-1 C1 family/bloodline tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
