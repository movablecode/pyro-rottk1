-- tests/run_c2_succession.lua — C2 계승 2.0 (claim/legitimacy + usurpation civil war) tests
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

local st = engine.new({ seed = 99, player_faction = "wei" })
local wei = engine.state.get_faction(st, "wei")
wei.ruler_id = "g011" -- 조조

-- 1. Claim / legitimacy (명분) scoring
local c_pi, rel_pi = family.claim_score(st, "wei", "g088")   -- 조비 (child)
local c_shi, rel_shi = family.claim_score(st, "wei", "g089") -- 조식 (child)
local c_sima, rel_sima = family.claim_score(st, "wei", "g012") -- 사마의 (non-kin)
check("조비 is child with strong claim (>=80)", rel_pi == "child" and c_pi >= 80, tostring(rel_pi) .. ":" .. tostring(c_pi))
check("조식 is child with strong claim (>=80)", rel_shi == "child" and c_shi >= 80, tostring(rel_shi) .. ":" .. tostring(c_shi))
check("사마의 has lower base claim than 조비", c_sima < c_pi, tostring(c_sima) .. " vs " .. tostring(c_pi))

-- 2. grant_claim boosts claim score
local ok_gc = family.grant_claim(st, "wei", "g012", 40, "섭정 공적")
local c_sima2 = family.claim_score(st, "wei", "g012")
check("grant_claim increases claim score", ok_gc and c_sima2 > c_sima, tostring(c_sima) .. " -> " .. tostring(c_sima2))

-- 3. family.claims returns sorted list of meaningful claimants
local cl = family.claims(st, "wei")
check("family.claims non-empty", #cl >= 2, tostring(#cl))
check("family.claims sorted desc", cl[1].claim >= cl[2].claim)

-- 4. Enriched family.heirs includes claim / legitimacy_score / is_usurper
local heirs = family.heirs(st, "wei")
check("top heir has claim & legitimacy_score", heirs[1].claim ~= nil and heirs[1].legitimacy_score == heirs[1].claim)
check("top heir is blood child (not usurper)", heirs[1].relation == "child" and heirs[1].is_usurper == false)

-- 5. intrigue.handle_succession records legitimacy metadata
local heir, old_r, meta = intrigue.handle_succession(st, "wei")
check("handle_succession elects blood child", heir and (heir.id == "g088" or heir.id == "g089" or heir.id == "g550"))
check("old ruler recorded", old_r == "g011")
check("meta returned with claim", meta and meta.claim and meta.claim >= 80, meta and tostring(meta.claim) or "nil")
check("st.faction_legitimacy set", st.faction_legitimacy and st.faction_legitimacy.wei and st.faction_legitimacy.wei >= 80)
check("st.last_succession recorded", st.last_succession and st.last_succession.wei and st.last_succession.wei.heir_id == heir.id)

-- 6. Usurpation path (찬탈 -> 내전 / 명분 전쟁)
local st2 = engine.new({ seed = 101, player_faction = "wei" })
local wei2 = engine.state.get_faction(st2, "wei")
wei2.ruler_id = "g011" -- 조조

-- Low-claim usurpation by non-kin 사마의 (g012)
local ok_u, cw = family.attempt_usurp(st2, "wei", "g012")
check("attempt_usurp succeeds", ok_u and type(cw) == "table")
check("ruler replaced by usurper", wei2.ruler_id == "g012")
check("weak claim triggers usurpation civil war", cw and cw.war_kind == "usurpation", cw and tostring(cw.war_kind) or "nil")
check("civil_war recorded in st.civil_wars", st2.civil_wars and #st2.civil_wars == 1 and st2.civil_wars[1].active == true)
check("loyalist desertion occurred", cw and (cw.loyalist_loss or 0) > 0, cw and tostring(cw.loyalist_loss) or "nil")

-- Invalid usurpation guards
local ok_same, err_same = family.attempt_usurp(st2, "wei", "g012")
check("cannot usurp self", not ok_same and err_same == "already_ruler")

-- Strong-claim legitimacy war (조비 g088)
local ok_l, cw2 = family.attempt_usurp(st2, "wei", "g088")
check("strong-claim usurp records legitimacy_war", ok_l and cw2 and (cw2.war_kind == "legitimacy_war" or cw2.war_kind == "usurpation"))

-- Check log contains [찬탈]
local found_log = false
for _, ln in ipairs(st2.logs or {}) do
  if tostring(ln):find("찬탈", 1, true) then found_log = true; break end
end
check("usurpation log emitted", found_log)

print(string.format("ROTTK-1 C2 succession 2.0 tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
