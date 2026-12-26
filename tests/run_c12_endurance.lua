-- tests/run_c12_endurance.lua — C12 End-Confirm Counts, Chain Choice Click & 120-Turn Endurance Playtest
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
local family = require("engine.family")
local event_chains = require("engine.event_chains")
local assignments = require("engine.assignments")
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

local function make_mock_g(captured)
  local noop = function() end
  return {
    clear = noop, fill = noop, fill_rect = noop, rect = noop, line = noop,
    circle = noop, fill_circle = noop, clip = noop, sprite = noop, tiles = noop,
    text = function(_, _, s)
      if captured and s then captured[#captured + 1] = tostring(s) end
      return 10
    end,
    text_width = function() return 10 end,
    alpha = noop, blend = noop, present = noop, key_mode = function() return false end,
    load_sprite = function() return nil, "mock" end, free_sprite = noop,
  }
end

-- 1. End-confirm modal displays active event_chains & civil_wars counts
local st = engine.new({ seed = 312, player_faction = "wei" })
local wei = engine.state.get_faction(st, "wei")
wei.ruler_id = "g011" -- 조조
local ok_u = family.attempt_usurp(st, "wei", "g012") -- 사마의
check("civil war started for end_confirm check", ok_u == true)

local cat = event_chains.catalog()
check("event_chains catalog non-empty", cat and #cat > 0)
local ok_ch = event_chains.start(st, cat[1].id, "wei")
check("event chain started", ok_ch == true)

local texts = {}
local r = render.new({ game = make_mock_g(texts), engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = st
ctx.mode = "end_confirm"
check("render end_confirm succeeds", pcall(r.render, r, ctx))

local found_summary = false
for _, s in ipairs(texts) do
  if s:find("서사: 1", 1, true) and s:find("내전: 1", 1, true) then
    found_summary = true
    break
  end
end
check("end_confirm shows 서사: 1 and 내전: 1", found_summary)

-- 2. family_screen chains tab direct click on choice card 1 advances/completes chain
ctx.mode = "family_screen"
ctx.family_tab = "chains"
local active_before = event_chains.active(st)
check("chain active before click", #active_before == 1)
local step_before = event_chains.current_step(st, active_before[1].chain_id)
local step_id_before = active_before[1].step_id
check("active chain step has choices", step_before and step_before.choices and #step_before.choices >= 1)

local x, y = 48, 44
local cy = y + 72 + 32 + (step_before and step_before.text and 26 or 0) + 10
local kind, val = r:hit_family_screen(ctx, x + 50, cy)
check("hit_family_screen returns choice 1", kind == "choice" and val == 1, tostring(kind) .. "," .. tostring(val))

-- Hover render check
ctx.mouse_x = x + 50
ctx.mouse_y = cy
check("render chains tab with choice hover succeeds", pcall(r.render, r, ctx))

-- Click choice 1 via input.on_mouse
input.on_mouse(ctx, x + 50, cy, "left", true, r)
local active_after = event_chains.active(st)
local advanced = (#active_after == 0) or (active_after[1].chain_id ~= active_before[1].chain_id) or (active_after[1].step_id ~= step_id_before)
check("clicking choice 1 advances or completes chain", advanced)

-- 3. 120-turn (10 full years) headless endurance playtest
local st2 = engine.new({ seed = 1200, player_faction = "shu" })
local start_year = st2.year
local chains_started = 0
local save_ok = false
local ok_run, run_err = pcall(function()
  for t = 1, 120 do
    if assignments.auto_assign_faction then
      assignments.auto_assign_faction(st2, st2.player_faction)
    end
    local act = event_chains.active(st2)
    if #act == 0 and t % 15 == 1 and #cat > 0 then
      local cid = cat[((t - 1) % #cat) + 1].id
      if event_chains.start(st2, cid, st2.player_faction) then
        chains_started = chains_started + 1
      end
    elseif #act > 0 then
      event_chains.choose(st2, act[1].chain_id, 1)
    end
    engine.turn.end_turn(st2)
    if t == 60 then
      local blob = engine.save.dumps(st2)
      local loaded = engine.save.loads(blob)
      save_ok = (loaded ~= nil and loaded.year == st2.year and loaded.month == st2.month)
    end
  end
end)
check("120-turn endurance playtest completes without error", ok_run, run_err)
check("120 turns advances ~10 years", (st2.year - start_year) >= 9, tostring(st2.year - start_year))
check("mid-campaign save/load round-trip succeeds", save_ok)
check("event chains progressed during 120 turns", chains_started >= 1, tostring(chains_started))
check("civil war/state invariants intact after 120 turns", type(st2.factions) == "table" and type(st2.generals) == "table")

print(string.format("ROTTK-1 C12 endurance & chain-click tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
