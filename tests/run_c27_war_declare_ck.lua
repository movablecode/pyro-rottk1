-- tests/run_c27_war_declare_ck.lua — C27 War Declaration Marriage-Alliance Break & Civil War Opportunity Bonus
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
local war = require("engine.war")
local family = require("engine.family")
local marriage = require("engine.marriage")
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

local st = engine.new({ seed = 327, player_faction = "wei" })
diplomacy.init(st)
family.init(st)
st.faction_legitimacy = st.faction_legitimacy or {}
st.faction_legitimacy.wei = 75

-- 1. Breaking a marriage alliance by declaring war applies -15 legitimacy & +1.5 exhaustion
local m_list = marriage.candidates(st, "wei", { same_faction = true, gender = "M" })
local f_list = marriage.candidates(st, "wei", { other_factions = true, gender = "F" })
local mar_fac = nil
for _, gm in ipairs(m_list) do
  for _, gf in ipairs(f_list) do
    if marriage.can_marry(st, gm.id, gf.id) then
      diplomacy.add_relation(st, gm.faction_id, gf.faction_id, 10)
      local ok, rec = marriage.propose(st, gm.id, gf.id, { force = true, dowry = 300 })
      if ok and rec and rec.alliance_formed then mar_fac = gf.faction_id; break end
    end
  end
  if mar_fac then break end
end
check("marriage alliance formed", mar_fac ~= nil)

local we0 = war.exhaustion(st, "wei")
local leg0 = st.faction_legitimacy.wei
local ok_w1, w1 = war.declare(st, "wei", mar_fac)
check("war declared against marriage ally", ok_w1 and w1 and w1.broke_marriage_alliance == true)
check("attacker legitimacy dropped by 15", st.faction_legitimacy.wei == leg0 - 15, tostring(st.faction_legitimacy.wei))
check("attacker war exhaustion rose by 1.5", math.abs((war.exhaustion(st, "wei") - we0) - 1.5) < 0.01)
local dkey = ("wei" < mar_fac) and ("wei|" .. mar_fac) or (mar_fac .. "|wei")
check("marriage alliance flag cleared on war", st.diplomacy[dkey].alliance == false and st.diplomacy[dkey].marriage_alliance == false)

-- 2. Declaring war on a rival in active civil war grants +5 opening score & claim_war cb
local rival = (mar_fac == "shu") and "wu" or "shu"
local r_fac = engine.state.get_faction(st, rival)
local claimant = nil
for _, g in ipairs(st.generals) do
  if g.alive ~= false and g.faction_id == rival and g.id ~= (r_fac and r_fac.ruler_id) then
    claimant = g.id; break
  end
end
family.attempt_usurp(st, rival, claimant)
local ok_w2, w2 = war.declare(st, "wei", rival)
check("war declared against civil-war rival", ok_w2 and w2 ~= nil)
check("opening score bonus +5 and claim_war cb applied", w2.score == 5 and w2.cb == "claim_war", tostring(w2.score) .. "," .. tostring(w2.cb))

print(string.format("ROTTK-1 C27 war declare CK consequence tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
