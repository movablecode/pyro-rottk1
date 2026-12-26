-- tests/run_office_bonus.lua — Verify domain.office_bonus() is wired into task outputs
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
local state = engine.state
local dom = require("engine.domain")
local asgs = engine.assignments

local function run_case(office_key, task, stat_key)
  local function sim(appoint)
    local st = engine.new({ player_faction = "shu", seed = 4242 })
    local c = state.get_city(st, "c01")
    c.dev, c.commerce, c.agri, c.defense = 10, 10, 10, 10
    local gs = state.city_generals(st, "c01", "shu")
    local w1, w2 = gs[1], gs[2]
    w1.stats = { war = 50, int = 90, pol = 90, ldr = 90, cha = 90 }
    w1.traits = { social = 50, daring = 50, cold = 50, principle = 50, dominance = 50, suspicion = 50 }
    w2.stats = { war = 50, int = 90, pol = 90, ldr = 90, cha = 90 }
    w2.traits = { social = 50, daring = 50, cold = 50, principle = 50, dominance = 50, suspicion = 50 }
    if appoint then
      local ok = dom.appoint(st, "shu", office_key, gs[3].id)
      assert(ok == true)
    end
    asgs.assign(st, "c01", task, w1.id)
    asgs.assign(st, "c01", task, w2.id)
    st.rng = { float = function() return 0.5 end }
    local reps = asgs.resolve_turn(st)
    return reps[1].delta, reps[1].office_bonus or 0
  end
  local base_d, base_b = sim(false)
  local off_d, off_b = sim(true)
  return base_d, base_b, off_d, off_b
end

local db, bb, doff, boff = run_case("chancellor", "develop", "pol")
check("chancellor office_bonus == 0.10", math.abs(boff - 0.10) < 1e-6 and bb == 0, tostring(boff))
check("chancellor boosts develop output", doff > db, string.format("%d -> %d", db, doff))

local ab, abb, aoff, aboff = run_case("chancellor", "agri", "pol")
check("chancellor boosts agri output", aoff > ab, string.format("%d -> %d", ab, aoff))

local cb, cbb, coff, cboff = run_case("strategist", "commerce", "int")
check("strategist office_bonus == 0.08", math.abs(cboff - 0.08) < 1e-6 and cbb == 0, tostring(cboff))
check("strategist boosts commerce output", coff > cb, string.format("%d -> %d", cb, coff))

local fb, fbb, foff, fboff = run_case("marshal", "fortify", "ldr")
check("marshal office_bonus == 0.08", math.abs(fboff - 0.08) < 1e-6 and fbb == 0, tostring(fboff))
check("marshal boosts fortify output", foff > fb, string.format("%d -> %d", fb, foff))

print(string.format("ROTTK-1 court office bonus tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
