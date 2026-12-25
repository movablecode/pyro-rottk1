-- tests/run_p60_save_compat.lua — P60 Cross-Era Save Compatibility & Legacy Migration Audit (66th Suite)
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
local save = engine.save
local input = require("src.input")
local render = require("src.render")
local pers = engine.personality
local imp = engine.imperial
local ideas = engine.ideas

local scenarios = { "s184", "s190", "s200", "s208", "s220", "s234" }

-- 1. All 6 scenarios round-trip identically after 5 turns
for _, sc in ipairs(scenarios) do
  local st = engine.new({ player_faction = "shu", seed = 6000, scenario = sc })
  local snap = {}
  for i, g in ipairs(st.generals) do
    snap[i] = {}
    for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
  end
  for _ = 1, 5 do
    if st.status ~= "playing" then break end
    engine.end_turn(st)
  end

  local l, err = save.loads(save.dumps(st))
  check(sc .. " save/load succeeds", l ~= nil, tostring(err))
  if l then
    check(sc .. " core fields preserved (turn/year/month/faction/counts)",
      l.turn_count == st.turn_count and l.year == st.year and l.month == st.month and
      l.player_faction == st.player_faction and #l.cities == #st.cities and #l.generals == #st.generals)
    check(sc .. " subsystems preserved (imperial/ideas/logs/market_prices)",
      imp.get_legitimacy(l, "shu") == imp.get_legitimacy(st, "shu") and
      #ideas.list(l, "shu") == #ideas.list(st, "shu") and
      #(l.encounter_log or {}) == #(st.encounter_log or {}) and
      #(l.emergent_log or {}) == #(st.emergent_log or {}) and
      (l.market_prices and l.market_prices.rice) == (st.market_prices and st.market_prices.rice))
    local mutated = 0
    for i, g in ipairs(l.generals) do
      for _, ax in ipairs(pers.AXES) do
        if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
      end
    end
    check(sc .. " traits strictly read-only after round-trip", mutated == 0, tostring(mutated))
  end
end

-- 2. Stripped legacy save migration + 3 live turns + render map/policy/log/help
local legacy = engine.new({ player_faction = "shu", seed = 6099, scenario = "s190" })
legacy.imperial = nil
legacy.ideas = nil
legacy.encounter_log = nil
legacy.emergent_log = nil
legacy.lifecycle_log = nil
legacy.market_prices = nil
legacy.active_plots = nil
legacy.diplomacy = nil
if legacy.stats then legacy.stats.player_captures = nil end

local mig, merr = save.loads(save.dumps(legacy))
check("stripped legacy save loads cleanly", mig ~= nil, tostring(merr))
check("legacy save defaults initialized (imperial/ideas/logs/stats)",
  type(mig.imperial) == "table" and type(mig.ideas) == "table" and
  type(mig.encounter_log) == "table" and type(mig.emergent_log) == "table" and
  type(mig.active_plots) == "table" and type(mig.stats) == "table" and
  mig.stats.player_captures == 0)

local ok_t, err_t = pcall(function()
  for _ = 1, 3 do
    if mig.status ~= "playing" then break end
    engine.end_turn(mig)
  end
end)
check("migrated legacy save runs 3 live turns cleanly", ok_t == true, tostring(err_t))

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
local ctx = input.new_ctx({ engine = engine, skip_start = true, seed = 6099 })
ctx.st = mig
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })
for _, m in ipairs({ "map", "policy", "log", "help" }) do
  ctx.mode = m
  local ok_r, err_r = pcall(function() r:render(ctx) end)
  check("migrated legacy save renders " .. m .. " cleanly", ok_r == true, tostring(err_r))
end

-- 3. pyro-plugin.moon metadata audit
local mf = io.open("pyro-plugin.moon", "r")
local moon = mf and mf:read("*a") or ""
if mf then mf:close() end
check("pyro-plugin.moon readable", #moon > 0)
for _, field in ipairs({ "name", "version", "min_pyro", "entry", "standalone" }) do
  check("pyro-plugin.moon has field: " .. field, moon:find(field, 1, true) ~= nil)
end

print(string.format("ROTTK-1 P60 save compatibility tests (66th suite): %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
