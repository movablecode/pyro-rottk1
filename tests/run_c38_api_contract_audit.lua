-- tests/run_c38_api_contract_audit.lua — C38 Engine/UI API Contract Audit & Annual Settlement Fix
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
local input = require("src.input")

local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then
    pass = pass + 1
  else
    fail = fail + 1
    print("FAIL: " .. name .. (detail and (" — " .. tostring(detail)) or ""))
  end
end

-- 1. Verify all UI-called engine API functions exist
local required = {
  { engine.war, "exhaustion", "war.exhaustion" },
  { engine.war, "in_truce", "war.in_truce" },
  { engine.war, "get", "war.get" },
  { engine.war, "declare", "war.declare" },
  { engine.institutions, "list", "institutions.list" },
  { engine.institutions, "embrace", "institutions.embrace" },
  { engine.coalition, "is_active", "coalition.is_active" },
  { engine.coalition, "get_ae", "coalition.get_ae" },
  { engine.estates, "list", "estates.list" },
  { engine.estates, "granted_list", "estates.granted_list" },
  { engine.diplomacy, "get_relation", "diplomacy.get_relation" },
  { engine.diplomacy, "allied", "diplomacy.allied" },
  { engine.diplomacy, "truced", "diplomacy.truced" },
  { engine.policies, "get_stability", "policies.get_stability" },
  { engine.family, "active_civil_wars", "family.active_civil_wars" },
  { engine.family, "pacify_civil_war", "family.pacify_civil_war" },
  { engine.family, "clan_summary", "family.clan_summary" },
  { engine.marriage, "active_alliances", "marriage.active_alliances" },
  { engine.ambition, "reward", "ambition.reward" },
  { engine.event_chains, "catalog", "event_chains.catalog" },
}
for _, item in ipairs(required) do
  check("API exists: " .. item[3], item[1] ~= nil and type(item[1][item[2]]) == "function")
end

-- 2. Confirm annual settlement captures real war_exhaustion & embraced institution count
local st = engine.new({ seed = 338, player_faction = "wei" })
st.month = 12 -- next end_turn lands on January (annual settlement)
engine.war.add_exhaustion(st, "wei", 5.5)
local ilist = engine.institutions.list(st, "wei")
if ilist and ilist[1] then
  st.institutions = st.institutions or {}
  st.institutions.wei = st.institutions.wei or {}
  st.institutions.wei[ilist[1].id] = { progress = 100, embraced = true }
end
local ctx = input.new_ctx({ engine = engine })
ctx.st = st
input.commit_end_turn(ctx)
local ann = ctx.annual_report
check("annual settlement created on January", ann ~= nil)
if ann then
  local we = tonumber(ann.war_exhaustion) or 0
  check("annual settlement records real non-zero war_exhaustion", we > 4.0, tostring(we))
  local ic = tonumber(ann.institutions_adopted) or 0
  check("annual settlement counts embraced institutions (>=1)", ic >= 1, tostring(ic))
end

print(string.format("ROTTK-1 C38 API contract audit & annual fix tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
