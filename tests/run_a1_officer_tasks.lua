-- tests/run_a1_officer_tasks.lua — A1 Officer-centric tasks, stacked teams, autonomous mode & UI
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
local asgs = engine.assignments
local save = require("engine.save")
local input = require("src.input")
local render = require("src.render")

-- 1. Full label & basic officer-centric API
check("full_label(agri) == 도시개발:농업", asgs.full_label("agri") == "도시개발:농업")
check("MAX_TEAM_SIZE == 3", asgs.MAX_TEAM_SIZE == 3)

local st = engine.new({ player_faction = "shu", seed = 4242 })
local city = state.get_city(st, "c01")
local gens = state.city_generals(st, "c01", "shu")
check("c01 has >= 4 officers for team cap test", #gens >= 4, tostring(#gens))

-- Ensure 4 officers in c01 for clean test
local g1, g2, g3, g4 = gens[1], gens[2], gens[3], gens[4]
check("initially idle", asgs.is_idle(st, g1.id) == true)

-- Assign g1 -> agri; check get_officer_task & idle flag
local ok1, r1 = asgs.assign(st, "c01", "agri", g1.id)
check("assign g1 agri ok", ok1 == true and r1.full_label == "도시개발:농업")
check("g1 no longer idle", asgs.is_idle(st, g1.id) == false)
check("get_officer_task returns agri", asgs.get_officer_task(st, g1.id).task == "agri")

-- Reassigning g1 -> develop clears agri (1 officer = 1 task)
local ok_re = asgs.assign(st, "c01", "develop", g1.id)
check("reassign g1 develop ok", ok_re == true)
check("agri team empty after g1 moved", #asgs.get_task_team(st, "c01", "agri") == 0)
check("develop team has 1 officer", #asgs.get_task_team(st, "c01", "develop") == 1)

-- 2. Stacked multi-officer team (cap = 3)
local ok2 = asgs.assign(st, "c01", "develop", g2.id)
local ok3 = asgs.assign(st, "c01", "develop", g3.id)
local ok4, err4 = asgs.assign(st, "c01", "develop", g4.id)
check("2nd officer stacked on develop", ok2 == true)
check("3rd officer stacked on develop", ok3 == true)
check("4th officer rejected by cap=3", ok4 == false and tostring(err4):find("3", 1, true) ~= nil, tostring(err4))
check("team size == 3", #asgs.get_task_team(st, "c01", "develop") == 3)

-- 3. Diminishing returns verification (equal officers, deterministic rng)
local function run_team_size(n)
  local sx = engine.new({ player_faction = "shu", seed = 777 })
  local cx = state.get_city(sx, "c01")
  cx.dev = 10
  local gs = state.city_generals(sx, "c01", "shu")
  for i = 1, n do
    gs[i].stats = { war = 70, int = 70, pol = 70, ldr = 70, cha = 70 }
    gs[i].traits = { social = 50, daring = 50, cold = 50, principle = 50, dominance = 50, suspicion = 50 }
    asgs.assign(sx, "c01", "develop", gs[i].id)
  end
  -- Fixed neutral roll via stub rng
  sx.rng = { float = function() return 0.5 end }
  local reps = asgs.resolve_turn(sx)
  return reps[1] and reps[1].delta or 0, reps[1] and reps[1].team_size or 0
end
local d1, sz1 = run_team_size(1)
local d2, sz2 = run_team_size(2)
local d3, sz3 = run_team_size(3)
check("team sizes reported correctly", sz1 == 1 and sz2 == 2 and sz3 == 3, string.format("%d/%d/%d", sz1, sz2, sz3))
check("team output scales with headcount", d1 < d2 and d2 < d3, string.format("d1=%d d2=%d d3=%d", d1, d2, d3))
check("diminishing returns (d3 < 3*d1)", d3 < d1 * 3, string.format("d3=%d vs 3*d1=%d", d3, d1 * 3))

-- 4. Ability stats dominate over traits
local function run_single(stat_val, trait_val)
  local sx = engine.new({ player_faction = "shu", seed = 888 })
  local cx = state.get_city(sx, "c01")
  cx.dev = 10
  local g = state.city_generals(sx, "c01", "shu")[1]
  g.stats = { war = 50, int = 50, pol = stat_val, ldr = 50, cha = 50 }
  g.traits = { social = trait_val, daring = 50, cold = trait_val, principle = trait_val, dominance = 100 - trait_val, suspicion = 100 - trait_val }
  asgs.assign(sx, "c01", "develop", g.id)
  sx.rng = { float = function() return 0.5 end }
  local reps = asgs.resolve_turn(sx)
  return reps[1].delta
end
local s_hi = run_single(95, 50)
local s_lo = run_single(20, 50)
local t_hi = run_single(60, 95)
local t_lo = run_single(60, 5)
check("high stat >> low stat", s_hi > s_lo + 2, string.format("s_hi=%d s_lo=%d", s_hi, s_lo))
check("traits have modest effect compared to stats", (t_hi - t_lo) <= (s_hi - s_lo),
  string.format("trait_diff=%d stat_diff=%d", t_hi - t_lo, s_hi - s_lo))

-- 5. Autonomous task selection & resolution
local sa = engine.new({ player_faction = "shu", seed = 999 })
local ca = state.get_city(sa, "c01")
ca.unrest = 0
local ga = state.city_generals(sa, "c01", "shu")[1]
ga.stats = { war = 30, int = 99, pol = 30, ldr = 30, cha = 30 }
local oka, ra = asgs.assign(sa, "c01", "autonomous", ga.id)
check("assign autonomous ok", oka == true and ra.autonomous == true)
check("autonomous picks commerce for int=99", ra.chosen_task == "commerce", tostring(ra.chosen_task))
local reps_a = asgs.resolve_turn(sa)
check("autonomous resolves and logs [자율]",
  #reps_a == 1 and reps_a[1].autonomous == true and reps_a[1].msg:find("[자율]", 1, true) ~= nil,
  reps_a[1] and reps_a[1].msg or "nil")
check("progress incremented after turn", asgs.get_officer_task(sa, ga.id).progress == 1)

-- 6. Officer-based W auto-assign covers all idle officers
local sw = engine.new({ player_faction = "shu", seed = 1111 })
local w_gens = state.city_generals(sw, "c01", "shu")
local n_auto = asgs.auto_assign_faction(sw, "shu", { city_id = "c01" })
check("auto_assign_faction assigns all idle officers (up to cap)", n_auto == #w_gens, string.format("%d/%d", n_auto, #w_gens))
local roster_w = asgs.get_city_roster(sw, "c01")
local idle_after = 0
for _, row in ipairs(roster_w) do if row.idle then idle_after = idle_after + 1 end end
check("zero idle officers after W auto-assign", idle_after == 0, tostring(idle_after))

-- 7. Save compatibility: persists officer_tasks & migrates legacy city.assignments
local dumped = save.dumps(st)
local loaded = save.loads(dumped)
check("save roundtrip preserves officer_tasks",
  loaded ~= nil and asgs.get_officer_task(loaded, g1.id) ~= nil and asgs.get_officer_task(loaded, g1.id).task == "develop")
check("save roundtrip preserves 3-officer team", #asgs.get_task_team(loaded, "c01", "develop") == 3)

local leg_st = engine.new({ player_faction = "shu", seed = 2222 })
local leg_c = state.get_city(leg_st, "c01")
local leg_g = state.city_generals(leg_st, "c01", "shu")[1]
leg_st.officer_tasks = nil
leg_c.assignments = { agri = leg_g.id }
local leg_loaded = save.loads(save.dumps(leg_st))
check("legacy city.assignments migrates to officer_tasks on load",
  asgs.get_officer_task(leg_loaded, leg_g.id) ~= nil and asgs.get_officer_task(leg_loaded, leg_g.id).task == "agri")

-- 8. UI: detail (장수일람) rendering, idle badge, keyboard & mouse multi-select
local texts = {}
local noop = function() end
local mock_game = {
  key_mode = function() return false end,
  clear = noop, pixel = noop, fill = noop, fill_rect = noop,
  rect = noop, line = noop, circle = noop, fill_circle = noop,
  clip = noop, blend = noop, alpha = noop, present = noop,
  load_sprite = function() return 1, 64, 64 end,
  free_sprite = noop, sprite = noop,
  tilemap = function() return 1 end, tiles = noop,
  text = function(x, y, s)
    assert(x >= 0 and x < 640 and y >= 0 and y < 480, "out of bounds: " .. tostring(x) .. "," .. tostring(y))
    texts[#texts + 1] = tostring(s)
    return #tostring(s) * 8
  end,
  text_width = function(s) return #tostring(s) * 8 end,
}
local ctx = input.new_ctx({ engine = engine, skip_start = true, seed = 3333 })
ctx.mode = "detail"
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })
r:render(ctx)
local saw_roster, saw_idle = false, false
for _, s in ipairs(texts) do
  if s:find("장수일람", 1, true) then saw_roster = true end
  if s:find("[유휴]", 1, true) then saw_idle = true end
end
check("detail renders 장수일람 header", saw_roster == true)
check("detail renders [유휴] badge for idle officers", saw_idle == true)

-- Multi-select first two officers with Space + ArrowDown, assign to agri with '3'
input.on_key(ctx, "Space")
input.on_key(ctx, "ArrowDown")
input.on_key(ctx, "Space")
input.on_key(ctx, "3")
local cur = input.cur_city(ctx)
check("keyboard multi-select + '3' assigns 2 officers to agri",
  #asgs.get_task_team(ctx.st, cur.id, "agri") == 2,
  tostring(#asgs.get_task_team(ctx.st, cur.id, "agri")))

-- Unassign via '0' clears selected officer
input.on_key(ctx, "0")
check("key '0' unassigns selected officer", #asgs.get_task_team(ctx.st, cur.id, "agri") == 1)

-- Mouse click on task bar 'W자동' (last button)
local auto_hit = r:hit_detail_task(80 + 14 + 8 * 51 + 10, 56 + 368 - 18)
check("hit_detail_task hits W자동", auto_hit == "auto_all", tostring(auto_hit))
input.on_mouse(ctx, 80 + 14 + 8 * 51 + 10, 56 + 368 - 18, "left", true, r)
local idle_ui = 0
for _, row in ipairs(asgs.get_city_roster(ctx.st, cur.id)) do if row.idle then idle_ui = idle_ui + 1 end end
check("mouse click W자동 assigns all idle officers", idle_ui == 0, tostring(idle_ui))

print(string.format("ROTTK-1 A1 officer-centric task tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
