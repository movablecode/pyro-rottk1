-- tests/run_c9_density.lua — C9 Event Chain Expansion (12 chains), Annual CK Summary & Help Refresh
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
local ec = require("engine.event_chains")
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

-- 1. All 12 event chains exist and every chain plays cleanly from s1 to completion
local cat = ec.catalog()
check("12 narrative chains in catalog", #cat == 12, tostring(#cat))

local seen_ids = {}
for _, def in ipairs(cat) do
  check("unique chain id " .. tostring(def.id), def.id and not seen_ids[def.id])
  seen_ids[def.id] = true
  local st = engine.new({ seed = 909, player_faction = "shu" })
  local ok_s = ec.start(st, def.id, { faction_id = "shu" })
  check("start " .. def.id, ok_s == true)
  local steps_taken = 0
  local completed = false
  while steps_taken < 10 and not completed do
    local ok_c, res = ec.choose(st, def.id, 1)
    if not ok_c then
      check("choose " .. def.id .. " step " .. steps_taken, false, res)
      break
    end
    steps_taken = steps_taken + 1
    completed = (res.completed == true)
  end
  check("complete " .. def.id .. " cleanly", completed and steps_taken >= 2, tostring(steps_taken))
end

-- 2. Render annual modal & help view with CK summaries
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
ctx.st = engine.new({ seed = 910, player_faction = "wei" })
ctx.annual_report = { year = 191, prev_year = 190, cities = 8, troops = 10000, gold = 5000, food = 8000, war_exhaustion = 0, institutions_adopted = 0, idle_count = 0, notes = {} }
ctx.mode = "annual"
check("render annual modal with CK summary succeeds", pcall(r.render, r, ctx))
ctx.mode = "help_view"
check("render help view with [T] key succeeds", pcall(r.render, r, ctx))

print(string.format("ROTTK-1 C9 density tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
