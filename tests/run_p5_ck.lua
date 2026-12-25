-- tests/run_p5_ck.lua — P5 (v0.122.4) CK relation network, plots, rebellion, and succession tests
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
local intr = require("engine.intrigue")

check("engine.intrigue exposed", engine.intrigue == intr)

local st = engine.new({ seed = 424242 })
local by_name = {}
for _, g in ipairs(st.generals) do by_name[g.name] = g end

-- 1. Historical relation seeds
local r_lg = intr.get_relation(st, by_name["유비"].id, by_name["관우"].id)
check("유비-관우 sworn", r_lg ~= nil and r_lg.kind == "sworn" and r_lg.score >= 90)
local r_gl = intr.get_relation(st, by_name["관우"].id, by_name["유비"].id)
check("relation lookup is symmetric", r_gl == r_lg)

local r_lz = intr.get_relation(st, by_name["유비"].id, by_name["제갈량"].id)
check("유비-제갈량 friend", r_lz ~= nil and r_lz.kind == "friend")

local r_cs = intr.get_relation(st, by_name["조조"].id, by_name["사마의"].id)
check("조조-사마의 rival", r_cs ~= nil and r_cs.kind == "rival")

local r_cy = intr.get_relation(st, by_name["조조"].id, by_name["원소"].id)
check("조조-원소 grudge", r_cy ~= nil and r_cy.kind == "grudge")

-- 2. set_relation clamping
intr.set_relation(st, "g001", "g010", "friend", 999)
check("score clamped to 100", intr.get_relation(st, "g001", "g010").score == 100)
intr.set_relation(st, "g001", "g010", "grudge", -999)
check("score clamped to -100", intr.get_relation(st, "g001", "g010").score == -100)

-- 3. Plot evaluation (high ambition/scheme + low loyalty flagged; sworn high-loyalty safe)
local lubu = by_name["여포"]
lubu.loyalty = 25
local plots = intr.eval_plots(st)
local saw_lubu, saw_guanyu = false, false
for _, p in ipairs(plots) do
  if p.leader_name == "여포" then saw_lubu = true end
  if p.leader_name == "관우" then saw_guanyu = true end
end
check("high-ambition low-loyalty 여포 detected in plots", saw_lubu)
check("sworn high-loyalty 관우 NOT in plots", not saw_guanyu)

-- 4. Rebellion & cooldown guard
local dong_city = engine.state.get_city(st, lubu.city_id)
local before_tr = dong_city.troops
local ok_reb, reb = intr.trigger_rebellion(st, lubu.faction_id, lubu.id, lubu.city_id)
check("rebellion triggers cleanly", ok_reb == true and dong_city.troops < before_tr)
local ok_reb2, err2 = intr.trigger_rebellion(st, lubu.faction_id, lubu.id, lubu.city_id)
check("rebellion cooldown blocks immediate repeat", ok_reb2 == false and err2 == "cooldown")

-- 5. Succession
local old_ruler = engine.state.get_faction(st, "shu").ruler_id
local heir, prev = intr.handle_succession(st, "shu")
check("handle_succession elects new ruler", heir ~= nil and heir.id ~= old_ruler and prev == old_ruler)
check("faction ruler_id updated", engine.state.get_faction(st, "shu").ruler_id == heir.id)
check("heir loyalty set to 100", heir.loyalty == 100)

-- 6. Deterministic tick_turn
local st_a = engine.new({ seed = 8888 })
local st_b = engine.new({ seed = 8888 })
for _ = 1, 5 do
  intr.tick_turn(st_a)
  intr.tick_turn(st_b)
end
local r_a = intr.get_relation(st_a, "g001", "g002").score
local r_b = intr.get_relation(st_b, "g001", "g002").score
check("tick_turn deterministic", r_a == r_b and #st_a.active_plots == #st_b.active_plots)

print(string.format("ROTTK-1 P5 CK intrigue tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
