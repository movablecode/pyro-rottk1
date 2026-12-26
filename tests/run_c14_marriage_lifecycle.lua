-- tests/run_c14_marriage_lifecycle.lua — C14 Marriage Alliance Lifecycle, Relation Drift & Bereavement Tests
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
local marriage = require("engine.marriage")
local diplomacy = require("engine.diplomacy")
local family = require("engine.family")

local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then
    pass = pass + 1
  else
    fail = fail + 1
    print("FAIL: " .. name .. (detail and (" — " .. tostring(detail)) or ""))
  end
end

local st = engine.new({ seed = 314, player_faction = "wei" })
diplomacy.init(st)
family.init(st)

-- Pick an unmarried male from wei and an unmarried female from shu
local m_list = marriage.candidates(st, "wei", { same_faction = true, gender = "M" })
local f_list = marriage.candidates(st, "wei", { other_factions = true, gender = "F" })
local a, b = nil, nil
for _, gm in ipairs(m_list) do
  for _, gf in ipairs(f_list) do
    if marriage.can_marry(st, gm.id, gf.id) then
      a, b = gm, gf
      break
    end
  end
  if a and b then break end
end
check("found eligible cross-faction pair", a ~= nil and b ~= nil)

-- Set initial relation so alliance forms immediately
diplomacy.add_relation(st, a.faction_id, b.faction_id, 10)
local ok, rec = marriage.propose(st, a.id, b.id, { force = true, dowry = 300 })
check("cross-faction marriage proposed", ok and rec and rec.cross_faction == true)
check("marriage alliance formed", rec and rec.alliance_formed == true)
check("active_alliances returns 1", #marriage.active_alliances(st, a.faction_id) == 1)

-- 1. Relation drift (+1 every 6 ticks, capped at 60)
local rel0 = diplomacy.get_relation(st, a.faction_id, b.faction_id)
for _ = 1, 5 do marriage.tick_turn(st) end
local rel5 = diplomacy.get_relation(st, a.faction_id, b.faction_id)
check("relation unchanged after 5 ticks", rel5 == rel0)
marriage.tick_turn(st)
local rel6 = diplomacy.get_relation(st, a.faction_id, b.faction_id)
check("relation improved by +1 on tick 6", rel6 == math.min(60, rel0 + 1), tostring(rel0) .. "->" .. tostring(rel6))

-- 2. Alliance expiration when turn_count >= alliance_until
local key = (a.faction_id < b.faction_id) and (a.faction_id .. "|" .. b.faction_id) or (b.faction_id .. "|" .. a.faction_id)
st.turn_count = st.diplomacy[key].alliance_until
marriage.tick_turn(st)
check("marriage alliance expired at alliance_until", st.diplomacy[key].alliance == false and st.diplomacy[key].marriage_alliance == false)
check("active_alliances returns 0 after expiry", #marriage.active_alliances(st, a.faction_id) == 0)

-- 3. Bereavement clears spouse_id & marks marriage inactive
b.alive = false
marriage.tick_turn(st)
local fa = family.of(st, a.id)
check("bereavement cleared survivor spouse_id", fa == nil or fa.spouse_id == nil)
check("bereavement marked marriage inactive", rec.active == false and rec.ended_reason == "bereavement")

print(string.format("ROTTK-1 C14 marriage lifecycle tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
