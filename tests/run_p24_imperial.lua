-- tests/run_p24_imperial.lua — P24 Imperial (칭제/정통성) & Trait-Driven Foreign Policy tests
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

local engine = require("engine")
local imp = engine.imperial
local fp = engine.foreign_policy
local dip = engine.diplomacy
local save = engine.save
local pers = engine.personality

check("engine.imperial exposed", type(imp) == "table" and type(imp.claim) == "function")
check("engine.foreign_policy exposed", type(fp) == "table" and type(fp.profile) == "function")

-- 1. Imperial preconditions
local st = engine.new({ player_faction = "shu", seed = 2424, scenario = "s190" })
local snap = {}
for i, g in ipairs(st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

imp.init(st)
local shu_leg0 = imp.get_legitimacy(st, "shu")
check("initial shu legitimacy >= 55", shu_leg0 >= 55, tostring(shu_leg0))
check("initial emperor is nil", imp.get_emperor(st) == nil)

local ok0, r0 = imp.can_claim(st, "shu")
check("shu cannot claim initially (few cities/low stab)", ok0 == false, tostring(r0))

-- Give shu enough cities, stability, and authority
local assigned = 0
for _, c in ipairs(st.cities) do
  if c.faction_id == "shu" then
    assigned = assigned + 1
    c.troops = math.max(c.troops or 0, 12000)
  end
end
for _, c in ipairs(st.cities) do
  if assigned >= 6 then break end
  if c.faction_id ~= "shu" and c.faction_id ~= "wei" and c.faction_id ~= "wu" then
    c.faction_id = "shu"
    c.troops = 12000
    assigned = assigned + 1
  end
end
st.stability = st.stability or {}
st.stability["shu"] = 2

local auth = imp.compute_authority(st, "shu")
check("compute_authority returns positive score >= 60", auth >= 60, tostring(auth))
local ok1, r1 = imp.can_claim(st, "shu")
check("shu can claim once conditions met", ok1 == true, tostring(r1))

-- Set up an alliance before claiming to test alliance crisis
dip.init(st)
local rel_before = dip.get_relation(st, "shu", "wei")
st.diplomacy["shu|wei"] = { alliance = true, alliance_until = (st.turn_count or 0) + 24 }
local log_before = #(st.emergent_log or {})

local cok, info = imp.claim(st, "shu")
check("claim succeeds", cok == true and type(info) == "table", tostring(info))
check("emperor set to shu", imp.get_emperor(st) == "shu")
check("is_claimant true for shu", imp.is_claimant(st, "shu") == true)
check("legitimacy boosted after claim", imp.get_legitimacy(st, "shu") > shu_leg0)
check("diplomacy penalty applied to wei", dip.get_relation(st, "shu", "wei") == rel_before - 25,
  tostring(rel_before) .. " -> " .. tostring(dip.get_relation(st, "shu", "wei")))
check("claim logged to emergent_log", #(st.emergent_log or {}) == log_before + 1)

local cok_dup = imp.claim(st, "shu")
check("duplicate claim rejected", cok_dup == false)

-- Rival claimant incurs harsher penalty & breaks existing alliances
st.stability["wei"] = 2
for i, c in ipairs(st.cities) do
  if c.faction_id == "wei" then c.troops = 15000 end
end
st.diplomacy["shu|wei"] = { alliance = true, alliance_until = (st.turn_count or 0) + 24 }
local rel_pre_rival = dip.get_relation(st, "shu", "wei")
local rok, rinfo = imp.claim(st, "wei", { force_historical = true, title = "황제" })
check("rival claim succeeds", rok == true and rinfo.had_emperor == true)
check("rival claim incurs -40 diplomacy penalty", dip.get_relation(st, "shu", "wei") == rel_pre_rival - 40)
check("rival claim breaks alliance", dip.allied(st, "shu", "wei") == false)

-- 2. Legitimacy bounds, capture boost, rebel/diplomacy mods
local hi = imp.adjust_legitimacy(st, "shu", 999, "테스트")
check("legitimacy clamped to 100", hi == 100)
check("high legitimacy reduces rebel risk", imp.rebel_risk_mod(st, "shu") < 0)
check("high legitimacy boosts diplomacy mod", imp.diplomacy_mod(st, "shu") > 0)

local lo = imp.adjust_legitimacy(st, "wu", -999, "테스트")
check("legitimacy clamped to 0", lo == 0)
check("low legitimacy increases rebel risk", imp.rebel_risk_mod(st, "wu") > 0)
check("low legitimacy lowers diplomacy mod", imp.diplomacy_mod(st, "wu") < 0)

local wu_cap = imp.on_capture(st, "wu")
check("on_capture adds +4 legitimacy", wu_cap == 4, tostring(wu_cap))

-- 3. Historical events (one-shot)
local st_h = engine.new({ player_faction = "shu", seed = 2440, scenario = "s190" })
-- Ensure yuanshu and wei exist with cities
local has_ys, has_wei = false, false
for _, f in ipairs(st_h.factions) do
  if f.id == "yuanshu" then has_ys = true end
  if f.id == "wei" then has_wei = true end
end
st_h.year = 216
imp.tick_turn(st_h)
if has_ys then
  local ys_alive = #engine.state.faction_cities(st_h, "yuanshu") > 0
  if ys_alive then
    check("yuanshu_emperor historical event fires", st_h.imperial.events_fired["yuanshu_emperor"] == true)
  end
end
if has_wei then
  local wei_alive = #engine.state.faction_cities(st_h, "wei") > 0
  if wei_alive then
    check("caocao_king_wei historical event fires", st_h.imperial.events_fired["caocao_king_wei"] == true)
  end
end
local ev_log_n = #(st_h.emergent_log or {})
imp.tick_turn(st_h)
check("historical events are one-shot", st_h.imperial.events_fired["caocao_king_wei"] ~= nil and #(st_h.emergent_log or {}) == ev_log_n)

-- 4. Foreign policy profiles differ by leader traits (read-only)
local st_fp = engine.new({ player_faction = "shu", seed = 2450, scenario = "s190" })
local p_shu = fp.profile(st_fp, "shu")
local p_wei = fp.profile(st_fp, "wei")
check("shu foreign policy profile valid", type(p_shu.archetype) == "string" and p_shu.honor >= 0 and p_shu.honor <= 100)
check("wei foreign policy profile valid", type(p_wei.archetype) == "string" and p_wei.betrayal_risk >= 0 and p_wei.betrayal_risk <= 100)
check("different faction leaders have distinct policy metrics",
  p_shu.honor ~= p_wei.honor or p_shu.betrayal_risk ~= p_wei.betrayal_risk or p_shu.aggression ~= p_wei.aggression,
  string.format("shu=%d/%d/%d wei=%d/%d/%d", p_shu.honor, p_shu.betrayal_risk, p_shu.aggression,
    p_wei.honor, p_wei.betrayal_risk, p_wei.aggression))
local bc_shu = fp.break_chance(st_fp, "shu", "wei")
local bc_wei = fp.break_chance(st_fp, "wei", "shu")
check("break_chance within 0..0.5", bc_shu >= 0 and bc_shu <= 0.5 and bc_wei >= 0 and bc_wei <= 0.5)
local amod = fp.acceptance_mod(st_fp, "shu", "wei", "alliance")
check("acceptance_mod clamped -25..25", amod >= -25 and amod <= 25, tostring(amod))

-- 5. Determinism across identical seeds
local function run_sim(seed)
  local s = engine.new({ player_faction = "shu", seed = seed, scenario = "s190" })
  for _ = 1, 5 do engine.end_turn(s) end
  return imp.get_legitimacy(s, "shu"), imp.get_legitimacy(s, "wei"), imp.get_emperor(s), fp.profile(s, "shu").honor
end
local a1, a2, a3, a4 = run_sim(2499)
local b1, b2, b3, b4 = run_sim(2499)
check("deterministic imperial & foreign_policy across 5 turns", a1 == b1 and a2 == b2 and a3 == b3 and a4 == b4)

-- 6. Backward compatibility with older saves missing st.imperial
local st_old = engine.new({ player_faction = "shu", seed = 2477 })
st_old.imperial = nil
local dump = save.dumps(st_old)
local loaded, err = save.loads(dump)
check("old save without st.imperial loads cleanly", loaded ~= nil, tostring(err))
check("loaded save initializes st.imperial", type(loaded.imperial) == "table" and type(loaded.imperial.legitimacy) == "table")
check("loaded save has valid shu legitimacy", imp.get_legitimacy(loaded, "shu") >= 50)

-- 7. Round-trip preserves claimed emperor
imp.claim(loaded, "shu", { force_historical = true })
local loaded2 = save.loads(save.dumps(loaded))
check("save round-trip preserves emperor", imp.get_emperor(loaded2) == "shu" and imp.is_claimant(loaded2, "shu"))

-- 8. Traits strictly read-only
local mutated = 0
for i, g in ipairs(st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only after P24 tests", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P24 imperial tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
