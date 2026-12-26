-- tests/run_c8_alerts_bio.lua — C8 CK alert pills, bio view family info, help refresh & 36-turn playtest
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

local function make_mock_g()
  local noop = function() end
  return {
    clear = noop, fill = noop, fill_rect = noop, rect = noop, line = noop,
    circle = noop, fill_circle = noop, clip = noop, sprite = noop, tiles = noop,
    text = function() return 10 end, text_width = function() return 10 end,
    alpha = noop, blend = noop, present = noop, key_mode = function() return false end,
    load_sprite = function() return nil, "mock" end, free_sprite = noop,
  }
end

local g = make_mock_g()
local r = render.new({ game = g, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = engine.new({ seed = 888, player_faction = "shu" })
ctx.mode = "map"

-- 1. Trigger active event chain & low-loyalty officer for alert pills
engine.event_chains.start(ctx.st, "chain_heir_education", { faction_id = "shu" })
local g003 = engine.state.get_general(ctx.st, "g003") -- 장비
g003.loyalty = 15

-- Render map to populate _last_alerts
check("render map with CK alerts succeeds", pcall(r.render, r, ctx))
local has_chain, has_betrayal = false, false
local chain_idx, betrayal_idx = nil, nil
for i, al in ipairs(r._last_alerts or {}) do
  if al.id == "chain" then has_chain = true; chain_idx = i end
  if al.id == "betrayal" then has_betrayal = true; betrayal_idx = i end
end
check("chain alert pill rendered", has_chain)
check("betrayal alert pill rendered", has_betrayal)

-- 2. Clicking chain alert pill opens family_screen on chains tab
if chain_idx then
  local ax = render.MAP_RECT.x + 4 + (chain_idx - 1) * 49 + 10
  local ay = render.MAP_RECT.y + 10
  input.on_mouse(ctx, ax, ay, "left", true, r)
  check("click chain alert opens family_screen chains tab",
    ctx.mode == "family_screen" and ctx.family_tab == "chains",
    tostring(ctx.mode) .. ":" .. tostring(ctx.family_tab))
end

-- 3. Clicking betrayal alert pill opens family_screen on ambition tab
ctx.mode = "map"
if betrayal_idx then
  local ax = render.MAP_RECT.x + 4 + (betrayal_idx - 1) * 49 + 10
  local ay = render.MAP_RECT.y + 10
  input.on_mouse(ctx, ax, ay, "left", true, r)
  check("click betrayal alert opens family_screen ambition tab",
    ctx.mode == "family_screen" and ctx.family_tab == "ambition",
    tostring(ctx.mode) .. ":" .. tostring(ctx.family_tab))
end

-- 4. Bio view renders CK family/spouse/role without error
ctx.mode = "bio"
ctx.bio_idx = 1
check("render bio view with CK family info succeeds", pcall(r.render, r, ctx))

-- 5. Help modal renders with [T] key without error
ctx.mode = "help"
check("render help modal succeeds", pcall(r.render, r, ctx))

-- 6. 36-turn (3 full years) headless campaign playtest
local st36 = engine.new({ seed = 1226, player_faction = "wei" })
local ok_turns = 0
for t = 1, 36 do
  engine.assignments.auto_assign_faction(st36, st36.player_faction)
  local ok, res = pcall(engine.turn.end_turn, st36)
  if not ok then
    check("36-turn playtest turn " .. t, false, res)
    break
  end
  ok_turns = ok_turns + 1
  -- Advance active event chains automatically during playtest
  for _, ch in ipairs(engine.event_chains.active(st36)) do
    engine.event_chains.choose(st36, ch.chain_id, 1)
  end
end
check("36 turns (3 years) completed cleanly", ok_turns == 36, tostring(ok_turns))
check("36-turn year advanced to 193", st36.year == 193, tostring(st36.year))
check("all C1-C5 tick counters == 36",
  st36.family_tick_count == 36 and st36.marriage_tick_count == 36
  and st36.ambition_tick_count == 36 and st36.event_chains_tick_count == 36,
  string.format("%s/%s/%s/%s",
    tostring(st36.family_tick_count), tostring(st36.marriage_tick_count),
    tostring(st36.ambition_tick_count), tostring(st36.event_chains_tick_count)))
check("save/load after 36 turns succeeds", (engine.save.loads(engine.save.dumps(st36))) ~= nil)

print(string.format("ROTTK-1 C8 alerts/bio/36-turn playtest tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
