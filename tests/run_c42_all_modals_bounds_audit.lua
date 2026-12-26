-- tests/run_c42_all_modals_bounds_audit.lua — C42 Automated Layout Bounds Audit Across All 15 Modals & Tabs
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

local st = engine.new({ seed = 342, player_faction = "wei" })
engine.diplomacy.init(st)
engine.family.init(st)
local wei = engine.state.get_faction(st, "wei")
wei.ruler_id = "g011"
engine.family.attempt_usurp(st, "wei", "g012")

local cases = {
  { mode = "hub", box = { 48, 42, 544, 396 }, field = "hub_tab", val = "domestic" },
  { mode = "hub", box = { 48, 42, 544, 396 }, field = "hub_tab", val = "diplomacy" },
  { mode = "hub", box = { 48, 42, 544, 396 }, field = "hub_tab", val = "military" },
  { mode = "hub", box = { 48, 42, 544, 396 }, field = "hub_tab", val = "court" },
  { mode = "hub", box = { 48, 42, 544, 396 }, field = "hub_tab", val = "missions" },
  { mode = "family_screen", box = { 48, 44, 544, 388 }, field = "family_tab", val = "heirs" },
  { mode = "family_screen", box = { 48, 44, 544, 388 }, field = "family_tab", val = "marriage" },
  { mode = "family_screen", box = { 48, 44, 544, 388 }, field = "family_tab", val = "ambition" },
  { mode = "family_screen", box = { 48, 44, 544, 388 }, field = "family_tab", val = "chains" },
  { mode = "inst_screen", box = { 56, 56, 528, 360 } },
  { mode = "missions_screen", box = { 56, 52, 528, 372 } },
  { mode = "estates_screen", box = { 56, 56, 528, 360 } },
  { mode = "diplo_screen", box = { 56, 48, 528, 384 } },
  { mode = "war_screen", box = { 56, 48, 528, 384 } },
  { mode = "settings", box = { 110, 76, 420, 316 } },
  { mode = "notif_feed", box = { 56, 52, 528, 372 } },
  { mode = "annual", box = { 92, 72, 456, 326 } },
  { mode = "briefing", box = { 92, 68, 456, 336 } },
  { mode = "end_confirm", box = { 130, 148, 380, 168 } },
  { mode = "officer_card", box = { 92, 52, 456, 376 } },
  { mode = "gameover", box = { 140, 120, 360, 220 } },
  { mode = "detail", box = { 80, 56, 480, 368 } },
}

local noop = function() end
for _, tc in ipairs(cases) do
  local b = tc.box
  local out, started = {}, false
  local mg = {
    clear = noop, fill_rect = noop, rect = noop, line = noop,
    circle = noop, fill_circle = noop, clip = noop, sprite = noop, tiles = noop,
    fill = function(x, y, w, h)
      if x == b[1] and y == b[2] and w == b[3] and h == b[4] then started = true end
    end,
    text = function(x, y, s)
      if started then out[#out + 1] = { x = x, y = y, s = tostring(s) } end
      return 10
    end,
    text_width = function() return 10 end,
    alpha = noop, blend = noop, present = noop, key_mode = function() return false end,
    load_sprite = function() return nil, "mock" end, free_sprite = noop,
  }
  local r = render.new({ game = mg, engine = engine, asset_root = "." })
  local ctx = input.new_ctx({ engine = engine })
  ctx.st = st
  ctx.mode = tc.mode
  if tc.field then ctx[tc.field] = tc.val end
  ctx.annual_report = { year = 191, prev_year = 190, cities = 3, troops = 10000, gold = 2000, food = 3000, war_exhaustion = 2.5, institutions_adopted = 1, idle_count = 4, lifelogs = { "a", "b", "c", "d" } }
  ctx.briefing = { year = 190, month = 2, delta_gold = 100, delta_food = 200, delta_troops = 50, delta_pop = 10, delta_unrest = -1, idle_count = 4, reports = { "r1", "r2", "r3" }, events = { "e1" }, ai_actions = 2 }
  ctx.officer_card_gen = engine.state.get_general(st, "g012")
  local ok_r = pcall(r.render, r, ctx)
  local oob = nil
  for _, t in ipairs(out) do
    if t.y > b[2] + b[4] - 14 or t.y < b[2] or t.x < b[1] or t.x > b[1] + b[3] - 12 then
      oob = string.format("(%d,%d) %s", t.x, t.y, t.s)
      break
    end
  end
  local label = tc.mode .. (tc.val and ("/" .. tc.val) or "")
  check(label .. " renders & stays in bounds", ok_r and started and oob == nil, oob or (not started and "no box fill" or nil))
end

print(string.format("ROTTK-1 C42 all-modals bounds audit tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
