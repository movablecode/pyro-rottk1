-- tests/run_p1_traits.lua — v0.122.7 MBTI-style 6-axis personality traits tests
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
local traits = require("data.traits")
local pers = require("engine.personality")

-- 1. New 6 axes, labels, poles
check("engine.personality exposed", engine.personality == pers)
check("engine.traits exposed", engine.traits == traits)
check("6 axes defined", #pers.AXES == 6)

local expected_axes = { "social", "daring", "cold", "principle", "dominance", "suspicion" }
for i, a in ipairs(expected_axes) do
  check("axis[" .. i .. "] == " .. a, pers.AXES[i] == a, tostring(pers.AXES[i]))
  check("label exists: " .. a, type(pers.LABELS[a]) == "string" and #pers.LABELS[a] > 0)
  check("pole exists: " .. a, type(pers.POLES[a]) == "string" and #pers.POLES[a] > 0)
end

local famous_count = 0
for name, p in pairs(traits.FAMOUS) do
  famous_count = famous_count + 1
  for _, a in ipairs(expected_axes) do
    local v = p[a]
    check("FAMOUS valid " .. name .. "." .. a, type(v) == "number" and v == math.floor(v) and v >= 0 and v <= 100)
  end
end
check("FAMOUS >= 120", famous_count >= 120, tostring(famous_count))

-- 2. All 528 generals initialized with integer 0..100 traits
local st = engine.new({ seed = 20261225 })
check("528+ generals loaded", #st.generals >= 528, tostring(#st.generals))

local by_name = {}
for _, g in ipairs(st.generals) do
  by_name[g.name] = g
  check("has traits table: " .. g.id, type(g.traits) == "table")
  for _, axis in ipairs(pers.AXES) do
    local v = g.traits[axis]
    check("trait int 0..100 " .. g.id .. "." .. axis,
      type(v) == "number" and v == math.floor(v) and v >= 0 and v <= 100,
      tostring(v))
  end
end

-- 3. Famous historical personality profiles
local liubei = by_name["유비"]
local caocao = by_name["조조"]
local guanyu = by_name["관우"]
local zhangfei = by_name["장비"]
local zhuge  = by_name["제갈량"]
local simayi = by_name["사마의"]
local lubu   = by_name["여포"]

check("조조 suspicion > 유비 suspicion", caocao.traits.suspicion > liubei.traits.suspicion)
check("조조 dominance > 유비 dominance", caocao.traits.dominance > liubei.traits.dominance)
check("조조 cold > 유비 cold", caocao.traits.cold > liubei.traits.cold)
check("관우 principle >= 90", guanyu.traits.principle >= 90, tostring(guanyu.traits.principle))
check("장비 daring >= 90", zhangfei.traits.daring >= 90, tostring(zhangfei.traits.daring))
check("제갈량 cold >= 90 and principle >= 90", zhuge.traits.cold >= 90 and zhuge.traits.principle >= 90)
check("사마의 suspicion >= 90 and cold >= 90", simayi.traits.suspicion >= 90 and simayi.traits.cold >= 90)
check("여포 principle <= 20 and daring >= 90 and dominance >= 90",
  lubu.traits.principle <= 20 and lubu.traits.daring >= 90 and lubu.traits.dominance >= 90)

-- 4. Derived tendency formulas
local d_lb = pers.derived(liubei)
local d_cc = pers.derived(caocao)
local d_gy = pers.derived(guanyu)
local d_lb_manual = math.floor(0.45 * liubei.traits.principle + 0.30 * (100 - liubei.traits.suspicion) + 0.25 * (100 - liubei.traits.dominance) + 0.5)
check("derived loyalty formula exact", d_lb.loyalty == d_lb_manual, d_lb.loyalty .. " vs " .. d_lb_manual)
check("유비 benevolence > 조조 benevolence", d_lb.benevolence > d_cc.benevolence, d_lb.benevolence .. " vs " .. d_cc.benevolence)
check("조조 scheme > 유비 scheme", d_cc.scheme > d_lb.scheme, d_cc.scheme .. " vs " .. d_lb.scheme)
check("조조 ambition > 유비 ambition", d_cc.ambition > d_lb.ambition)
check("관우 loyalty > 여포 loyalty", d_gy.loyalty > pers.derived(lubu).loyalty)

-- 5. Backward-compatible tendencies() keys & legacy adjust()
local tend_lb = pers.tendencies(liubei)
for _, k in ipairs({ "rebel_risk", "domestic_bonus", "battle_bonus", "loyalty_drift", "public_order_bonus", "speech_tone" }) do
  check("tendencies has key: " .. k, tend_lb[k] ~= nil)
end

local dom_axis, dom_label, dom_val = pers.dominant(zhuge)
check("제갈량 dominant is cold/냉철", dom_axis == "cold" and dom_label == "냉철" and dom_val == 94,
  tostring(dom_axis) .. "/" .. tostring(dom_label) .. "/" .. tostring(dom_val))

local default_t = pers.get(nil)
check("pers.get(nil) returns 50 default", default_t.social == 50 and default_t.suspicion == 50)

local dummy = { id = "g_test", name = "무명", traits = { social = 50, daring = 50, cold = 50, principle = 50, dominance = 50, suspicion = 50 } }
check("adjust clamp upper 100", pers.adjust(dummy, "dominance", 999) == 100)
check("adjust clamp lower 0", pers.adjust(dummy, "dominance", -999) == 0)
check("adjust legacy axis maps safely (loyalty -> principle)", pers.adjust(dummy, "loyalty", 15) == 65 and dummy.traits.principle == 65)
check("adjust invalid axis returns nil", pers.adjust(dummy, "nonexistent", 10) == nil)

-- 6. Read-only invariant: traits MUST NOT change across drift_turn or end_turn
local st_ro = engine.new({ seed = 99999 })
local snapshot = {}
for i, g in ipairs(st_ro.generals) do
  snapshot[i] = {}
  for _, axis in ipairs(pers.AXES) do
    snapshot[i][axis] = g.traits[axis]
  end
end

local drift_changed = 0
for _ = 1, 5 do
  drift_changed = drift_changed + pers.drift_turn(st_ro)
  engine.end_turn(st_ro)
end
check("drift_turn is no-op (returns 0)", drift_changed == 0, tostring(drift_changed))

local mutated = 0
for i, g in ipairs(st_ro.generals) do
  for _, axis in ipairs(pers.AXES) do
    if g.traits[axis] ~= snapshot[i][axis] then
      mutated = mutated + 1
    end
  end
end
check("all 528 generals traits remain strictly immutable across 5 turns", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 v0.122.7 MBTI traits tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
