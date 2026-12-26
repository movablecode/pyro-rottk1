-- tests/run_c4_ambition.lua — C4 Personal Ambition, Favor & Betrayal Risk tests
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
local ambition = require("engine.ambition")

local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then
    pass = pass + 1
  else
    fail = fail + 1
    print("FAIL: " .. name .. (detail and (" — " .. tostring(detail)) or ""))
  end
end

local st = engine.new({ seed = 77, player_faction = "wei" })
local wei = engine.state.get_faction(st, "wei")
wei.ruler_id = "g011" -- 조조

-- 1. Exported in engine facade
check("engine.ambition exported", engine.ambition ~= nil and type(engine.ambition.get) == "function")

-- 2. Ruler has zero betrayal risk
local ruler_r = ambition.betrayal_risk(st, "g011")
check("ruler has 0 betrayal risk", ruler_r == 0, tostring(ruler_r))

-- 3. Close blood kin has lower betrayal risk than unrelated officer at same loyalty
local jo_bi = engine.state.get_general(st, "g088")   -- 조비 (child)
local sima = engine.state.get_general(st, "g012")    -- 사마의 (non-kin)
jo_bi.loyalty = 50
sima.loyalty = 50
local r_kin = ambition.betrayal_risk(st, "g088")
local r_non = ambition.betrayal_risk(st, "g012")
check("blood child lower betrayal risk than non-kin", r_kin < r_non, tostring(r_kin) .. " vs " .. tostring(r_non))

-- 4. ambition.get returns complete struct & never mutates traits
local traits_before = sima.traits and sima.traits.dominance or nil
local info = ambition.get(st, "g012")
check("ambition.get returns fields", info and info.ambition ~= nil and info.goal ~= nil and info.betrayal_risk == r_non)
local traits_after = sima.traits and sima.traits.dominance or nil
check("6-axis traits strictly read-only", traits_before == traits_after)

-- 5. reward grants favor & loyalty, reduces betrayal risk
local risk_before = ambition.betrayal_risk(st, "g012")
local loy_before = sima.loyalty
local ok_rw, rw_info = ambition.reward(st, "g012", 400)
check("reward succeeds", ok_rw and rw_info and rw_info.favor > 0)
check("reward increases loyalty", sima.loyalty > loy_before)
check("reward lowers betrayal risk", rw_info.betrayal_risk < risk_before, tostring(risk_before) .. " -> " .. tostring(rw_info.betrayal_risk))

-- 6. at_risk lists high-risk officers sorted desc
sima.loyalty = 20
local list = ambition.at_risk(st, "wei", 40)
check("at_risk returns sorted list", #list >= 1 and list[1].betrayal_risk >= 40)
if #list >= 2 then
  check("at_risk sorted descending", list[1].betrayal_risk >= list[2].betrayal_risk)
end

-- 7. tick_turn decays favor slowly and counts warnings
local fav_before = ambition.get(st, "g012").favor
local warn_n = ambition.tick_turn(st)
check("tick_turn decays favor by 1", ambition.get(st, "g012").favor == math.max(0, fav_before - 1))
check("tick_turn returns warning count", type(warn_n) == "number" and st.ambition_tick_count == 1)

print(string.format("ROTTK-1 C4 ambition/loyalty tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
