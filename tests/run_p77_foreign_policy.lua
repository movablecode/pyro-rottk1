-- tests/run_p77_foreign_policy.lua — P77 (81st Suite): Foreign Policy Archetypes & Diplomacy Monotonicity Audit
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
local fp = engine.foreign_policy
local dip = engine.diplomacy
local state = engine.state
local pers = engine.personality
local traits_data = require("data.traits")

-- Verify traits count is 129
local famous_count = 0
for _ in pairs(traits_data.FAMOUS or {}) do famous_count = famous_count + 1 end
check("data.traits FAMOUS count == 129", famous_count == 129, tostring(famous_count))

local st = engine.new({ player_faction = "shu", seed = 7777, scenario = "s190" })
local snap = {}
for i, g in ipairs(st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

-- 1. All alive factions in s190 produce bounded, finite profiles with non-empty archetype
local profiles_by_leader = {}
local alive = state.alive_factions(st)
check("s190 has multiple alive factions", #alive >= 5, tostring(#alive))
for _, f in ipairs(alive) do
  local p = fp.profile(st, f.id)
  check("profile exists for " .. f.id, type(p) == "table")
  if p then
    for _, key in ipairs({ "aggression", "betrayal_risk", "honor", "opportunism" }) do
      local v = p[key]
      check(f.id .. "." .. key .. " finite in [0,100]",
        is_finite(v) and v >= 0 and v <= 100, tostring(v))
    end
    check(f.id .. " has non-empty archetype",
      type(p.archetype) == "string" and #p.archetype > 0, tostring(p.archetype))
    if p.leader_name then
      profiles_by_leader[p.leader_name] = p
    end
  end
end

-- Also explicitly inspect target major rulers (s190 uses 손견 for Wu; check whichever major rulers exist)
local checked_rulers = {}
for _, name in ipairs({ "유비", "조조", "손권", "손견", "원소", "동탁", "유표", "마등" }) do
  local p = profiles_by_leader[name]
  if p then
    checked_rulers[#checked_rulers + 1] = string.format("%s(%s:agg=%d,bet=%d,hon=%d,opp=%d)",
      name, p.archetype, p.aggression, p.betrayal_risk, p.honor, p.opportunism)
  end
end
check("major s190 rulers verified (>=5)", #checked_rulers >= 5, table.concat(checked_rulers, " "))

-- 2. Honor & betrayal contrast: 유비 honor > 동탁 honor; 동탁/조조 break_chance > 유비 break_chance
local p_liubei = profiles_by_leader["유비"]
local p_dongzhuo = profiles_by_leader["동탁"]
local p_caocao = profiles_by_leader["조조"]
check("유비, 동탁, 조조 profiles present in s190",
  p_liubei ~= nil and p_dongzhuo ~= nil and p_caocao ~= nil)
if p_liubei and p_dongzhuo and p_caocao then
  check("유비 honor > 동탁 honor", p_liubei.honor > p_dongzhuo.honor,
    string.format("%d vs %d", p_liubei.honor, p_dongzhuo.honor))
  local target = p_liubei.faction_id
  local bc_liubei = fp.break_chance(st, p_liubei.faction_id, p_dongzhuo.faction_id)
  local bc_dongzhuo = fp.break_chance(st, p_dongzhuo.faction_id, target)
  local bc_caocao = fp.break_chance(st, p_caocao.faction_id, target)
  check("break_chance finite in [0, 0.5]",
    is_finite(bc_liubei) and bc_liubei >= 0 and bc_liubei <= 0.5
    and is_finite(bc_dongzhuo) and bc_dongzhuo >= 0 and bc_dongzhuo <= 0.5
    and is_finite(bc_caocao) and bc_caocao >= 0 and bc_caocao <= 0.5)
  check("동탁 break_chance > 유비 break_chance", bc_dongzhuo > bc_liubei,
    string.format("%.4f vs %.4f", bc_dongzhuo, bc_liubei))
  check("조조 break_chance > 유비 break_chance", bc_caocao > bc_liubei,
    string.format("%.4f vs %.4f", bc_caocao, bc_liubei))
end

-- 3. propose_alliance & propose_truce reject self-target, nil, and bogus faction IDs safely
local ok_sa, r_sa = dip.propose_alliance(st, "shu", "shu")
local ok_st, r_st = dip.propose_truce(st, "shu", "shu")
check("propose_alliance rejects self-target", ok_sa == false, tostring(r_sa))
check("propose_truce rejects self-target", ok_st == false, tostring(r_st))

local ok_ba, r_ba = dip.propose_alliance(st, "shu", "bogus_faction_xyz")
local ok_ba2, r_ba2 = dip.propose_alliance(st, "bogus_a", "bogus_b")
local ok_bt, r_bt = dip.propose_truce(st, "shu", "bogus_faction_xyz")
local ok_bt2, r_bt2 = dip.propose_truce(st, "bogus_a", "bogus_b")
check("propose_alliance rejects bogus target", ok_ba == false, tostring(r_ba))
check("propose_alliance rejects both bogus", ok_ba2 == false, tostring(r_ba2))
check("propose_truce rejects bogus target", ok_bt == false, tostring(r_bt))
check("propose_truce rejects both bogus", ok_bt2 == false, tostring(r_bt2))

local ok_na = dip.propose_alliance(st, "shu", nil)
local ok_nt = dip.propose_truce(st, nil, "shu")
check("propose_alliance rejects nil", ok_na == false)
check("propose_truce rejects nil", ok_nt == false)

-- 4. Relations symmetry and -100..100 clamping under extreme +/-500
local a, b = "shu", (alive[1].id ~= "shu" and alive[1].id or alive[2].id)
dip.add_relation(st, a, b, 500)
local rab_hi = dip.get_relation(st, a, b)
local rba_hi = dip.get_relation(st, b, a)
check("relations clamp high to +100", rab_hi == 100, tostring(rab_hi))
check("relations symmetric at +100", rab_hi == rba_hi, tostring(rab_hi) .. " vs " .. tostring(rba_hi))

dip.add_relation(st, b, a, -500)
local rab_lo = dip.get_relation(st, a, b)
local rba_lo = dip.get_relation(st, b, a)
check("relations clamp low to -100", rab_lo == -100, tostring(rab_lo))
check("relations symmetric at -100", rab_lo == rba_lo, tostring(rab_lo) .. " vs " .. tostring(rba_lo))

-- 5. Traits strictly read-only
local mutated = 0
for i, g in ipairs(st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only (0 mutations)", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P77 foreign policy audit (81st suite): %d passed, %d failed (rulers=%d, traits=%d)",
  pass, fail, #checked_rulers, famous_count))
os.exit(fail == 0 and 0 or 1)
