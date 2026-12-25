-- tests/run_p46_perf_bench.lua — P46 Performance Benchmark Suite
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
local input = require("src.input")
local render = require("src.render")
local pers = engine.personality

local noop = function() end
local mock_game = {
  key_mode = function() return false end,
  clear = noop, pixel = noop, fill = noop, fill_rect = noop,
  rect = noop, line = noop, circle = noop, fill_circle = noop,
  clip = noop, blend = noop, alpha = noop, present = noop,
  load_sprite = function() return 1, 64, 64 end,
  free_sprite = noop, sprite = noop,
  tilemap = function() return 1 end, tiles = noop,
  text = function(_, _, s) return #tostring(s) * 8 end,
  text_width = function(s) return #tostring(s) * 8 end,
}

local ctx = input.new_ctx({ engine = engine, skip_start = true, seed = 4646, scenario = "s190" })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })
local st = ctx.st

local snap = {}
for i, g in ipairs(st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

-- 1. Benchmark 30 live turns on s190
local t0 = os.clock()
local ok_turns, err_turns = pcall(function()
  for _ = 1, 30 do
    if st.status ~= "playing" then break end
    engine.end_turn(st)
  end
end)
local turns_dt = os.clock() - t0
check("30 live turns complete without error", ok_turns == true, tostring(err_turns))
check("30 live turns finish under 5.0s", turns_dt < 5.0, string.format("%.3fs", turns_dt))
check("event_queue bounded <= 12", #(st.event_queue or {}) <= 12, tostring(#(st.event_queue or {})))
check("emergent_log bounded <= 60", #(st.emergent_log or {}) <= 60, tostring(#(st.emergent_log or {})))
check("encounter_log bounded <= 40", #(st.encounter_log or {}) <= 40, tostring(#(st.encounter_log or {})))

-- 2. Benchmark 100 full render frames across map, policy, log, help
local modes = { "map", "policy", "log", "help" }
local r0 = os.clock()
local ok_rend, err_rend = pcall(function()
  for i = 1, 100 do
    ctx.mode = modes[((i - 1) % #modes) + 1]
    r:render(ctx)
  end
end)
local rend_dt = os.clock() - r0
check("100 render frames complete without error", ok_rend == true, tostring(err_rend))
check("100 render frames finish under 2.0s", rend_dt < 2.0, string.format("%.3fs", rend_dt))

-- 3. Strict read-only trait immutability
local mutated = 0
for i, g in ipairs(st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only after perf bench", mutated == 0, tostring(mutated))

print(string.format("[perf] turns30=%.3fs render100=%.3fs", turns_dt, rend_dt))
print(string.format("ROTTK-1 P46 perf benchmark tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
