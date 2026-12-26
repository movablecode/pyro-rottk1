-- tests/run_c10_cross_marriage_playtest.lua — C10 Cross-Faction Marriage UI, Briefing CK Summary & 60-Turn Playtest
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
local input = require("src.input")
local render = require("src.render")

local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then
    pass = pass + 1
  else
    fail = fail + 1
    print("FAIL: " .. name .. (detail and (" — " .. tostring(detail)) or ""))
  end
end

local noop = function() end
local mock_g = {
  clear = noop, fill = noop, fill_rect = noop, rect = noop, line = noop,
  circle = noop, fill_circle = noop, clip = noop, sprite = noop, tiles = noop,
  text = function() return 10 end, text_width = function() return 10 end,
  alpha = noop, blend = noop, present = noop, key_mode = function() return false end,
  load_sprite = function() return nil, "mock" end, free_sprite = noop,
}
local r = render.new({ game = mock_g, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = engine.new({ seed = 2027, player_faction = "shu" })
engine.diplomacy.init(ctx.st)

-- 1. Cross-faction marriage toggle via key '3' in family_screen marriage tab
ctx.mode = "family_screen"
ctx.family_tab = "marriage"
ctx.family_idx = 1
input.on_key(ctx, "3")
check("key '3' toggles marriage_scope to other", ctx.marriage_scope == "other")
check("render other-faction marriage candidates succeeds", pcall(r.render, r, ctx))
input.on_key(ctx, "1")
local active_m = engine.marriage.list(ctx.st, "shu")
check("cross-faction marriage proposed via UI", #active_m >= 1 and active_m[1].cross_faction == true)
input.on_key(ctx, "3")
check("key '3' toggles marriage_scope back to same", ctx.marriage_scope == "same")

-- 2. Briefing modal renders CK health summary without error
ctx.mode = "briefing"
ctx.briefing = { year = 191, month = 2, delta_gold = 500, delta_food = 300, delta_troops = 100, delta_pop = 50, delta_unrest = -2, idle_count = 0, reports = {}, events = {}, ai_actions = 3 }
check("render briefing modal with CK health summary succeeds", pcall(r.render, r, ctx))

-- 3. 60-turn (5 full years) headless campaign playtest
local st60 = engine.new({ seed = 5555, player_faction = "wu" })
engine.diplomacy.init(st60)
local ok_turns = 0
local completed_chains = 0
for t = 1, 60 do
  engine.assignments.auto_assign_faction(st60, st60.player_faction)
  local ok, res = pcall(engine.turn.end_turn, st60)
  if not ok then
    check("60-turn playtest turn " .. t, false, res)
    break
  end
  ok_turns = ok_turns + 1
  for _, ch in ipairs(engine.event_chains.active(st60)) do
    local _, cr = engine.event_chains.choose(st60, ch.chain_id, 1)
    if cr and cr.completed then completed_chains = completed_chains + 1 end
  end
end
check("60 turns (5 years) completed cleanly", ok_turns == 60, tostring(ok_turns))
check("60-turn year advanced to 195", st60.year == 195, tostring(st60.year))
check("all C1-C5 tick counters == 60",
  st60.family_tick_count == 60 and st60.marriage_tick_count == 60
  and st60.ambition_tick_count == 60 and st60.event_chains_tick_count == 60)
check("chains auto-triggered & completed during 5-year run", completed_chains >= 1, tostring(completed_chains))
check("save/load after 60 turns succeeds", (engine.save.loads(engine.save.dumps(st60))) ~= nil)

print(string.format("ROTTK-1 C10 cross-marriage & 60-turn playtest tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
