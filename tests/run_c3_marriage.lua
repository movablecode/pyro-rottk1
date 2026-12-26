-- tests/run_c3_marriage.lua — C3 CK-style Marriage & Dynastic Alliance tests
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
local marriage = require("engine.marriage")
local family = require("engine.family")
local diplomacy = require("engine.diplomacy")

local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then
    pass = pass + 1
  else
    fail = fail + 1
    print("FAIL: " .. name .. (detail and (" — " .. tostring(detail)) or ""))
  end
end

local st = engine.new({ seed = 123, player_faction = "shu" })
diplomacy.init(st)
family.init(st)

-- 1. Exported in engine facade
check("engine.marriage exported", engine.marriage ~= nil and type(engine.marriage.propose) == "function")

-- 2. can_marry guards
local ok, err = marriage.can_marry(st, "g001", "g001")
check("cannot marry self", not ok and err == "same_person")

ok, err = marriage.can_marry(st, "g002", "g003") -- both male
check("cannot marry same gender", not ok and err == "same_gender")

ok, err = marriage.can_marry(st, "g002", "g545") -- 관우 ↔ 관은행 (father/daughter)
check("cannot marry close blood kin (parent/child)", not ok and err == "too_close_kin", tostring(err))

ok, err = marriage.can_marry(st, "g089", "g550") -- 조식 ↔ 조절 (siblings)
check("cannot marry sibling", not ok and err == "too_close_kin", tostring(err))

ok, err = marriage.can_marry(st, "g011", "g557") -- 조조 already married to 변부인
check("cannot marry if already married", not ok and err == "a_already_married", tostring(err))

-- 3. candidates query
local f_cands = marriage.candidates(st, "shu", { gender = "F", same_faction = true })
check("shu has unmarried female candidates", #f_cands >= 5, tostring(#f_cands))

local m_cands = marriage.candidates(st, "shu", { gender = "M", same_faction = true })
check("shu has unmarried male candidates", #m_cands >= 5, tostring(#m_cands))

-- 4. Same-faction marriage success (pick first eligible pair)
local a_id, b_id = nil, nil
for _, mg in ipairs(m_cands) do
  for _, fg in ipairs(f_cands) do
    if marriage.can_marry(st, mg.id, fg.id) then
      a_id, b_id = mg.id, fg.id
      break
    end
  end
  if a_id then break end
end
local sc, acc = marriage.acceptance_score(st, a_id, b_id)
check("same-faction acceptance score high", acc and sc >= 35, tostring(sc))

local ok_m, rec = marriage.propose(st, a_id, b_id)
check("same-faction marriage succeeds", ok_m and rec and rec.active == true)
check("spouse linked bidirectionally",
  family.of(st, a_id).spouse_id == b_id and family.of(st, b_id).spouse_id == a_id)
check("kin reports spouse after marriage", family.kin(st, a_id, b_id) == "spouse")

-- 5. Cross-faction marriage alliance
local wei_f = marriage.candidates(st, "wei", { gender = "F", same_faction = true })[1].id
local shu_m = marriage.candidates(st, "shu", { gender = "M", same_faction = true })[1].id
diplomacy.add_relation(st, "shu", "wei", 10)
local rel_before = diplomacy.get_relation(st, "shu", "wei")
local ok_cm, crec = marriage.propose(st, shu_m, wei_f, { dowry = 300, force = true })
check("cross-faction marriage succeeds", ok_cm and crec and crec.cross_faction == true)
check("cross-faction relation boosted (+25)", diplomacy.get_relation(st, "shu", "wei") == rel_before + 25)
check("marriage alliance formed when relation >= 20", crec and crec.alliance_formed == true)
check("diplomacy.allied true after marriage alliance", diplomacy.allied(st, "shu", "wei") == true)
check("marriage.list returns active marriages", #marriage.list(st, "shu") >= 2)

-- 6. Divorce dissolves spouse link & penalizes relation
local ok_d = marriage.divorce(st, shu_m)
check("divorce succeeds", ok_d == true)
check("spouse cleared after divorce", family.of(st, shu_m).spouse_id == nil and family.of(st, wei_f).spouse_id == nil)
check("cross-faction relation dropped after divorce", diplomacy.get_relation(st, "shu", "wei") < rel_before + 25)

-- 7. tick_turn
local t1 = marriage.tick_turn(st)
local t2 = marriage.tick_turn(st)
check("marriage.tick_turn increments", t1 == 1 and t2 == 2)

print(string.format("ROTTK-1 C3 marriage/alliance tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
