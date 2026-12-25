-- tests/run_p4_assign.lua — P4 (v0.122.3) domestic officer assignment + trait dialogue tests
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

local function is_valid_utf8(s)
  if type(s) ~= "string" then return false end
  local i, len = 1, #s
  while i <= len do
    local b = s:byte(i)
    if b < 0x80 then i = i + 1
    elseif b >= 0xC2 and b <= 0xDF then
      local b2 = s:byte(i + 1)
      if not b2 or b2 < 0x80 or b2 > 0xBF then return false end
      i = i + 2
    elseif b >= 0xE0 and b <= 0xEF then
      local b2, b3 = s:byte(i + 1), s:byte(i + 2)
      if not b2 or not b3 or b2 < 0x80 or b2 > 0xBF or b3 < 0x80 or b3 > 0xBF then return false end
      i = i + 3
    elseif b >= 0xF0 and b <= 0xF4 then
      local b2, b3, b4 = s:byte(i + 1), s:byte(i + 2), s:byte(i + 3)
      if not b2 or not b3 or not b4 or b2 < 0x80 or b2 > 0xBF or b3 < 0x80 or b3 > 0xBF or b4 < 0x80 or b4 > 0xBF then return false end
      i = i + 4
    else return false end
  end
  return true
end

local engine = require("engine")
local assign = require("engine.assign")
local lines_data = require("data.domestic_lines")
local pers = require("engine.personality")

-- 1. Exports & domestic_lines integrity
check("engine.assign exposed", engine.assign == assign)
check("engine.domestic_lines exposed", engine.domestic_lines == lines_data)

local famous_cnt = 0
for name, pool in pairs(lines_data.FAMOUS) do
  famous_cnt = famous_cnt + 1
  check("famous utf8 " .. name,
    is_valid_utf8(pool.success) and is_valid_utf8(pool.fail) and is_valid_utf8(pool.followup))
end
check("domestic FAMOUS >= 20", famous_cnt >= 20, tostring(famous_cnt))

for _, axis in ipairs(pers.AXES) do
  local pool = lines_data.BY_AXIS[axis]
  check("BY_AXIS covers " .. axis, type(pool) == "table" and is_valid_utf8(pool.success) and is_valid_utf8(pool.fail) and is_valid_utf8(pool.followup))
  check("SILENCE_CHANCE covers " .. axis, type(lines_data.SILENCE_CHANCE[axis]) == "number")
end

-- 2. Assign / get / clear / validation errors
local st = engine.new({ player_faction = "shu", seed = 12345 })
local c01 = engine.state.get_city(st, "c01")
local c11 = engine.state.get_city(st, "c11") -- wei city
local zhuge = nil
for _, g in ipairs(st.generals) do if g.name == "제갈량" then zhuge = g; break end end
check("제갈량 in c01", zhuge ~= nil and zhuge.city_id == "c01")

local ok_bad_task = assign.assign(st, "c01", "invalid_task", zhuge.id)
check("reject invalid task", ok_bad_task == false)
local ok_bad_city = assign.assign(st, c11.id, "develop", zhuge.id)
check("reject enemy city", ok_bad_city == false)

local ok_a, entry = assign.assign(st, "c01", "develop", zhuge.id)
check("assign develop to 제갈량", ok_a == true and entry.general_id == zhuge.id)
check("get returns assignment", assign.get(st, "c01") == entry)
check("list returns 1 assignment", #assign.list(st, "shu") == 1)

-- 3. Execute assigned task -> effect + toast + P2_DIALOGUE_SCHEMA dialogue
local before_dev = c01.dev
local ok_r, res = assign.run_city(st, "c01", { force_speak = true })
check("run_city develop succeeds", ok_r == true and res.success == true)
check("city dev increased", c01.dev > before_dev, before_dev .. " -> " .. c01.dev)
check("not silent when force_speak", res.silent == false)
check("toast string returned", type(res.toast) == "string" and res.toast:find("제갈량", 1, true) ~= nil)
check("dialogue matches P2 schema",
  type(res.dialogue) == "table"
  and type(res.dialogue.title) == "string"
  and type(res.dialogue.speaker) == "table"
  and res.dialogue.speaker.name == "제갈량"
  and res.dialogue.speaker.side == "left"
  and type(res.dialogue.lines) == "table"
  and #res.dialogue.lines == 1
  and res.dialogue.index == 1)
check("famous line used for 제갈량", res.dialogue.lines[1].text == lines_data.FAMOUS["제갈량"].success)
check("bonus_delta > 0 for high-trait 제갈량", (res.bonus_delta or 0) > 0, tostring(res.bonus_delta))

-- 4. Followup continuity on consecutive turn
c01.acted = false
st.turn_count = 2
local ok_f, res_f = assign.run_city(st, "c01", { task = "commerce", general_id = zhuge.id, force_speak = true })
check("consecutive turn succeeds", ok_f == true and res_f.is_followup == true)
check("followup line used", res_f.dialogue.lines[1].text == lines_data.FAMOUS["제갈량"].followup)

-- 5. Silence case (explicit + natural distribution)
c01.acted = false
local ok_s, res_s = assign.run_city(st, "c01", { task = "agri", general_id = zhuge.id, force_silent = true })
check("force_silent suppresses dialogue & toast", ok_s == true and res_s.silent == true and res_s.dialogue == nil and res_s.toast == nil)

local saw_speak, saw_silent = false, false
local st_dist = engine.new({ player_faction = "shu", seed = 555 })
local cd = engine.state.get_city(st_dist, "c01")
for i = 1, 30 do
  cd.acted = false
  cd.gold = 9999
  cd.food = 9999
  local _, rr = assign.run_city(st_dist, "c01", { task = "order", general_id = "g001" })
  if rr.silent then saw_silent = true else saw_speak = true end
end
check("natural roll produces both speech and silence", saw_speak and saw_silent,
  "speak=" .. tostring(saw_speak) .. " silent=" .. tostring(saw_silent))

-- 6. Special task 'order' (치안) reduces unrest
local st_ord = engine.new({ player_faction = "shu", seed = 77 })
local co = engine.state.get_city(st_ord, "c01")
co.unrest = 40
local ok_o, res_o = assign.run_city(st_ord, "c01", { task = "order", general_id = "g001", force_speak = true })
check("order task reduces unrest", ok_o == true and co.unrest < 40, tostring(co.unrest))

-- 7. Trait difference: high-trait officer gets higher bonus than low-trait officer
local st_hi = engine.new({ player_faction = "shu", seed = 88 })
local st_lo = engine.new({ player_faction = "shu", seed = 88 })
local g_hi = engine.state.get_general(st_hi, "g001")
local g_lo = engine.state.get_general(st_lo, "g001")
g_hi.traits = { ambition = 50, loyalty = 95, valor = 50, cunning = 95, benevolence = 95, scheme = 50 }
g_lo.traits = { ambition = 50, loyalty = 10, valor = 50, cunning = 10, benevolence = 10, scheme = 50 }
local _, r_hi = assign.run_city(st_hi, "c01", { task = "develop", general_id = g_hi.id, force_silent = true })
local _, r_lo = assign.run_city(st_lo, "c01", { task = "develop", general_id = g_lo.id, force_silent = true })
check("high trait yields larger bonus_delta than low trait", r_hi.bonus_delta > r_lo.bonus_delta,
  r_hi.bonus_delta .. " vs " .. r_lo.bonus_delta)

-- 8. Backward compatibility: direct engine.command works with no assignment
local st_bc = engine.new({ player_faction = "shu", seed = 99 })
local cbc = engine.state.get_city(st_bc, "c01")
local b_dev = cbc.dev
local ok_bc = engine.command(st_bc, "develop", "c01", "g001")
check("backward compat engine.command works without assignment", ok_bc == true and cbc.dev > b_dev)
local ok_turn = engine.end_turn(st_bc)
check("backward compat engine.end_turn works without assignments", ok_turn == true)

-- 9. Clear removes assignment; run_all clears after running
local st_all = engine.new({ player_faction = "shu", seed = 101 })
assign.assign(st_all, "c01", "develop", "g004")
assign.assign(st_all, "c02", "fortify", "g005")
local results, dlgs = assign.run_all(st_all, "shu", { force_speak = true })
check("run_all executed 2 assignments", #results == 2 and #dlgs == 2)
check("run_all cleared assignments", #assign.list(st_all, "shu") == 0)

-- 10. Multi-task per-city engine/assignments.lua tests
local asgs = require("engine.assignments")
check("engine.assignments exposed", engine.assignments == asgs)
local st_m = engine.new({ player_faction = "shu", seed = 31415 })
local cm = engine.state.get_city(st_m, "c01")
cm.unrest = 35
local ok_m1 = asgs.assign(st_m, "c01", "develop", "g004") -- 제갈량 -> develop
check("multi assign develop ok", ok_m1 == true)
-- Re-assigning same officer to commerce must auto-remove from develop (1 officer = 1 task)
local ok_m2 = asgs.assign(st_m, "c01", "commerce", "g004")
check("reassign same officer ok", ok_m2 == true)
local list_m = asgs.get_city_assignments(st_m, "c01")
check("1 officer = 1 task enforced", #list_m == 1 and list_m[1].task == "commerce", tostring(#list_m))
check("unassign works", asgs.unassign(st_m, "c01", "commerce") == true and #asgs.get_city_assignments(st_m, "c01") == 0)

local auto_n = asgs.auto_assign_faction(st_m, "shu", { city_id = "c01" })
check("auto_assign_faction assigns officers", auto_n >= 1, tostring(auto_n))
asgs.assign(st_m, "c01", "order", "g001")
local b_unrest = cm.unrest
local reps = asgs.resolve_turn(st_m)
check("resolve_turn produces reports", #reps >= 1 and st_m.last_assign_reports == reps)
check("resolve_turn order reduced unrest", cm.unrest < b_unrest, tostring(cm.unrest))

print(string.format("ROTTK-1 P4 assign tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
