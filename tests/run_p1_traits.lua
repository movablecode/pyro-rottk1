-- tests/run_p1_traits.lua — P1 (v0.122.0) 6-axis personality traits tests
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

-- 1. Module exports
check("engine.personality exposed", engine.personality == pers)
check("engine.traits exposed", engine.traits == traits)
check("6 axes defined", #pers.AXES == 6)

local famous_count = 0
for _ in pairs(traits.FAMOUS) do famous_count = famous_count + 1 end
check("FAMOUS >= 30", famous_count >= 30, tostring(famous_count))

-- 2. All 528 generals initialized with integer 0..100 traits
local st = engine.new({ seed = 20261225 })
check("528 generals loaded", #st.generals == 528, tostring(#st.generals))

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

-- 3. Famous historical trait ordering
local liubei = by_name["유비"]
local caocao = by_name["조조"]
local guanyu = by_name["관우"]
local zhuge  = by_name["제갈량"]
local lubu   = by_name["여포"]
local simayi = by_name["사마의"]

check("유비 인덕 > 조조 인덕", liubei.traits.benevolence > caocao.traits.benevolence,
  liubei.traits.benevolence .. " vs " .. caocao.traits.benevolence)
check("조조 권모 > 유비 권모", caocao.traits.scheme > liubei.traits.scheme,
  caocao.traits.scheme .. " vs " .. liubei.traits.scheme)
check("조조 야심 > 유비 야심", caocao.traits.ambition > liubei.traits.ambition)
check("관우 충의 >= 95", guanyu.traits.loyalty >= 95, tostring(guanyu.traits.loyalty))
check("제갈량 지략 >= 95", zhuge.traits.cunning >= 95, tostring(zhuge.traits.cunning))
check("여포 충의 <= 30", lubu.traits.loyalty <= 30, tostring(lubu.traits.loyalty))
check("여포 무용 >= 95", lubu.traits.valor >= 95, tostring(lubu.traits.valor))
check("사마의 권모 >= 95", simayi.traits.scheme >= 95, tostring(simayi.traits.scheme))

-- 4. dominant() & tendencies()
local dom_axis, dom_label, dom_val = pers.dominant(zhuge)
check("제갈량 dominant is cunning/지략", dom_axis == "cunning" and dom_label == "지략" and dom_val == 99,
  tostring(dom_axis) .. "/" .. tostring(dom_label) .. "/" .. tostring(dom_val))

local tend_lb = pers.tendencies(liubei)
local tend_cc = pers.tendencies(caocao)
local tend_lubu = pers.tendencies(lubu)
check("tendencies rebel_risk in 0..1", tend_lubu.rebel_risk >= 0 and tend_lubu.rebel_risk <= 1)
check("여포 rebel_risk > 관우 rebel_risk", tend_lubu.rebel_risk > pers.tendencies(guanyu).rebel_risk)
check("유비 public_order_bonus > 조조", tend_lb.public_order_bonus > tend_cc.public_order_bonus)
check("speech_tone populated", type(tend_lb.speech_tone) == "string" and #tend_lb.speech_tone > 0)

-- 5. get() fallback & adjust() clamp
local default_t = pers.get(nil)
check("pers.get(nil) returns 50 default", default_t.ambition == 50 and default_t.loyalty == 50)

local dummy = { id = "g_test", name = "무명", stats = { war = 50, int = 50, pol = 50, ldr = 50, cha = 50 }, loyalty = 50 }
dummy.traits = { ambition = 50, loyalty = 50, valor = 50, cunning = 50, benevolence = 50, scheme = 50 }
check("adjust clamp upper 100", pers.adjust(dummy, "ambition", 999) == 100)
check("adjust clamp lower 0", pers.adjust(dummy, "ambition", -999) == 0)
check("adjust invalid axis returns nil", pers.adjust(dummy, "nonexistent", 10) == nil)

-- 6. init_traits preserves existing traits
local st_keep = { generals = { dummy }, rng = engine.rng.new(1) }
pers.adjust(dummy, "valor", 23) -- 73
pers.init_traits(st_keep)
check("init_traits preserves existing traits", dummy.traits.valor == 73, tostring(dummy.traits.valor))

-- 7. Deterministic drift_turn across 5 turns
local st_a = engine.new({ seed = 99999 })
local st_b = engine.new({ seed = 99999 })
local total_changed = 0
for _ = 1, 5 do
  total_changed = total_changed + pers.drift_turn(st_a)
  pers.drift_turn(st_b)
end
check("drift_turn produces emergent changes over 5 turns", total_changed > 0, tostring(total_changed))

local mismatch = 0
for i = 1, #st_a.generals do
  for _, axis in ipairs(pers.AXES) do
    local va = st_a.generals[i].traits[axis]
    local vb = st_b.generals[i].traits[axis]
    if va ~= vb or va < 0 or va > 100 then
      mismatch = mismatch + 1
    end
  end
end
check("drift_turn is deterministic & stays in 0..100", mismatch == 0, tostring(mismatch))

print(string.format("ROTTK-1 P1 traits tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
