-- tests/run_p76_imperial_audit.lua — P76 (80th Suite Milestone): Imperial Claim & Legitimacy E2E Audit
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

local function is_finite(x)
  return type(x) == "number" and x == x and x ~= math.huge and x ~= -math.huge
end

local engine = require("engine")
local imp = engine.imperial
local pol = engine.policy
local save = engine.save
local state = engine.state
local pers = engine.personality
local traits_data = require("data.traits")

-- Verify traits count is 129
local famous_count = 0
for _ in pairs(traits_data.FAMOUS or {}) do famous_count = famous_count + 1 end
check("data.traits FAMOUS count == 129", famous_count == 129, tostring(famous_count))

local st = engine.new({ player_faction = "shu", seed = 7676, scenario = "s190" })
local snap = {}
for i, g in ipairs(st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

imp.init(st)
check("MIN_STABILITY == 1", imp.MIN_STABILITY == 1, tostring(imp.MIN_STABILITY))

-- 1. compute_authority, get_legitimacy, adjust_legitimacy clamping (0..100), diplomacy_mod, rebel_risk_mod
for _, fid in ipairs({ "shu", "wei", "wu", "yuanshao", "bogus_faction_xyz" }) do
  local auth = imp.compute_authority(st, fid)
  local leg = imp.get_legitimacy(st, fid)
  local dmod = imp.diplomacy_mod(st, fid)
  local rmod = imp.rebel_risk_mod(st, fid)
  check("finite authority for " .. fid, is_finite(auth) and auth >= 0 and auth <= 100, tostring(auth))
  check("finite legitimacy for " .. fid, is_finite(leg) and leg >= 0 and leg <= 100, tostring(leg))
  check("finite diplomacy_mod for " .. fid, is_finite(dmod) and dmod >= -15 and dmod <= 15, tostring(dmod))
  check("finite rebel_risk_mod for " .. fid, is_finite(rmod) and rmod >= -0.15 and rmod <= 0.25, tostring(rmod))
end

check("bogus faction authority == 0", imp.compute_authority(st, "bogus_faction_xyz") == 0)

-- Adjust legitimacy clamping tests (0..100)
local hi = imp.adjust_legitimacy(st, "shu", 500, "test clamp high")
check("adjust_legitimacy clamps high to 100", hi == 100 and imp.get_legitimacy(st, "shu") == 100, tostring(hi))
check("high legitimacy diplomacy_mod == +15", imp.diplomacy_mod(st, "shu") == 15)
check("high legitimacy rebel_risk_mod < 0", imp.rebel_risk_mod(st, "shu") < 0, tostring(imp.rebel_risk_mod(st, "shu")))

local lo = imp.adjust_legitimacy(st, "shu", -500, "test clamp low")
check("adjust_legitimacy clamps low to 0", lo == 0 and imp.get_legitimacy(st, "shu") == 0, tostring(lo))
check("low legitimacy diplomacy_mod == -15", imp.diplomacy_mod(st, "shu") == -15)
check("low legitimacy rebel_risk_mod > 0", imp.rebel_risk_mod(st, "shu") > 0, tostring(imp.rebel_risk_mod(st, "shu")))

-- Restore shu legitimacy to 60 for claim test
imp.adjust_legitimacy(st, "shu", 60)

-- 2. can_claim rejects unqualified factions (cities < MIN_CITIES or stab < MIN_STABILITY) and accepts qualified
local ok_bogus, r_bogus = imp.can_claim(st, "bogus_faction_xyz")
check("can_claim rejects bogus faction", ok_bogus == false, tostring(r_bogus))

-- Find a small faction with < MIN_CITIES (or shrink temporarily) to test cities < MIN_CITIES rejection
local small_fid = nil
for _, f in ipairs(state.alive_factions(st)) do
  if #state.faction_cities(st, f.id) < imp.MIN_CITIES then
    small_fid = f.id
    break
  end
end
if small_fid then
  local ok_small, r_small = imp.can_claim(st, small_fid)
  check("can_claim rejects cities < MIN_CITIES (" .. small_fid .. ")", ok_small == false, tostring(r_small))
else
  local saved_fids = {}
  local sc = state.faction_cities(st, "shu")
  for i = imp.MIN_CITIES, #sc do
    saved_fids[i] = sc[i].faction_id
    sc[i].faction_id = "wei"
  end
  local ok_small, r_small = imp.can_claim(st, "shu")
  check("can_claim rejects cities < MIN_CITIES", ok_small == false, tostring(r_small))
  for i = imp.MIN_CITIES, #sc do
    sc[i].faction_id = saved_fids[i]
  end
end

-- Give shu at least MIN_CITIES cities and high troops so authority >= MIN_AUTHORITY
local assigned = 0
for _, c in ipairs(st.cities) do
  if #state.faction_cities(st, "shu") >= imp.MIN_CITIES then break end
  if c.faction_id ~= "shu" then
    c.faction_id = "shu"
    c.troops = 15000
    assigned = assigned + 1
  end
end
for _, c in ipairs(state.faction_cities(st, "shu")) do
  c.troops = math.max(c.troops or 0, 15000)
end

-- Set stability to 0 (< MIN_STABILITY) and verify rejection
pol.init(st)
st.stability["shu"] = 0
local ok_stab, r_stab = imp.can_claim(st, "shu")
check("can_claim rejects stab < MIN_STABILITY", ok_stab == false, tostring(r_stab))

-- Set stability to MIN_STABILITY (1) and verify acceptance
st.stability["shu"] = imp.MIN_STABILITY
local ok_qual, r_qual, info = imp.can_claim(st, "shu")
check("can_claim accepts qualified faction", ok_qual == true, tostring(r_qual) .. " auth=" .. tostring(info and info.authority))

-- 3. claim sets Emperor cleanly, rejects double-claim, updates claimant table, survives save/load
local cok, cres = imp.claim(st, "shu")
check("claim succeeds for qualified faction", cok == true, tostring(cres))
check("emperor set to shu", imp.get_emperor(st) == "shu", tostring(imp.get_emperor(st)))
check("is_claimant(shu) == true", imp.is_claimant(st, "shu") == true)
check("claimants table updated", type(st.imperial.claimants["shu"]) == "table")

local cok_dup, r_dup = imp.claim(st, "shu")
check("double-claim rejected", cok_dup == false, tostring(r_dup))

-- Save/load round-trip preserves emperor, claimants, and legitimacy identically
local blob = save.dumps(st)
local loaded, lerr = save.loads(blob)
check("save/load round-trip succeeds", loaded ~= nil, tostring(lerr))
if loaded then
  check("round-trip preserves emperor", imp.get_emperor(loaded) == imp.get_emperor(st))
  check("round-trip preserves claimant status", imp.is_claimant(loaded, "shu") == true)
  check("round-trip preserves legitimacy", imp.get_legitimacy(loaded, "shu") == imp.get_legitimacy(st, "shu"))
  check("round-trip preserves claimant title",
    loaded.imperial.claimants["shu"] and loaded.imperial.claimants["shu"].title == st.imperial.claimants["shu"].title)
end

-- 4. Verify P47 AI stab=0 recovery gently lifts qualified large authoritative AI realms while preserving MIN_STABILITY = 1
local ai_st = engine.new({ player_faction = "shu", seed = 7690, scenario = "s190" })
imp.init(ai_st)
pol.init(ai_st)
local ai_fid = "wei"
-- Ensure wei exists in s190, else pick first alive non-shu faction
if not state.get_faction(ai_st, ai_fid) then
  for _, f in ipairs(state.alive_factions(ai_st)) do
    if f.id ~= "shu" then ai_fid = f.id; break end
  end
end
-- Grow AI realm to >= MIN_CITIES and authority >= 75, pinned at stab=0
for _, c in ipairs(ai_st.cities) do
  if #state.faction_cities(ai_st, ai_fid) >= imp.MIN_CITIES + 2 then break end
  if c.faction_id ~= "shu" and c.faction_id ~= ai_fid then
    c.faction_id = ai_fid
  end
end
for _, c in ipairs(state.faction_cities(ai_st, ai_fid)) do
  c.troops = 20000
end
ai_st.stability[ai_fid] = 0
local ai_auth = imp.compute_authority(ai_st, ai_fid)
check("AI test realm authority >= 75", ai_auth >= 75, tostring(ai_auth))
local lifted = false
for _ = 1, 100 do
  imp.tick_turn(ai_st)
  if pol.get_stability(ai_st, ai_fid) >= imp.MIN_STABILITY then
    lifted = true
    break
  end
end
check("P47 AI stab=0 recovery lifts qualified realm to >= MIN_STABILITY", lifted,
  "final_stab=" .. tostring(pol.get_stability(ai_st, ai_fid)))
check("MIN_STABILITY preserved == 1", imp.MIN_STABILITY == 1)

-- 5. Traits strictly read-only
local mutated = 0
for i, g in ipairs(st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only (0 mutations)", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P76 imperial audit (80th suite): %d passed, %d failed (traits=%d)",
  pass, fail, famous_count))
os.exit(fail == 0 and 0 or 1)
