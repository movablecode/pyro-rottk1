-- tests/run_p71_perf_determinism.lua — P71 75th Suite: Multi-Scenario Determinism & All-View Render Bench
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
local input = require("src.input")
local render = require("src.render")
local pers = engine.personality
local imp = engine.imperial
local ideas = engine.ideas

local SEED = 7100

local function run_digest(sc)
  local st = engine.new({ player_faction = "shu", seed = SEED, scenario = sc })
  local snap = {}
  for i, g in ipairs(st.generals) do
    snap[i] = {}
    for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
  end
  for _ = 1, 30 do
    if st.status ~= "playing" then break end
    engine.end_turn(st)
  end
  local alive, age_sum, loy_sum, loy_n = 0, 0, 0, 0
  for _, g in ipairs(st.generals) do
    if g.alive ~= false then
      alive = alive + 1
      age_sum = age_sum + (g.age or 0)
      if g.faction_id then loy_sum = loy_sum + (g.loyalty or 0); loy_n = loy_n + 1 end
    end
  end
  local ideas_open = 0
  for _, f in ipairs(st.factions) do
    for _, it in ipairs(ideas.list(st, f.id)) do if it.unlocked then ideas_open = ideas_open + 1 end end
  end
  local mutated = 0
  for i, g in ipairs(st.generals) do
    for _, ax in ipairs(pers.AXES) do
      if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
    end
  end
  local avg_loy = math.floor((loy_sum / math.max(1, loy_n)) * 100 + 0.5) / 100
  local digest = string.format("bat=%d cap=%d alive=%d age=%d emp=%s ideas=%d loy=%.2f emg=%d enc=%d",
    st.stats.battles or 0, st.stats.captures or 0, alive, age_sum,
    tostring(imp.get_emperor(st)), ideas_open, avg_loy,
    #(st.emergent_log or {}), #(st.encounter_log or {}))
  return digest, mutated, st
end

-- 1. Strict determinism across s190, s208, s220
local sample_st = nil
for _, sc in ipairs({ "s190", "s208", "s220" }) do
  local d1, m1, st1 = run_digest(sc)
  local d2, m2 = run_digest(sc)
  check(sc .. " 30-turn digest exact match", d1 == d2, d1 .. " VS " .. d2)
  check(sc .. " traits strictly read-only", m1 == 0 and m2 == 0)
  print(string.format("[p71 det %s] %s MATCH", sc, d1))
  if sc == "s190" then sample_st = st1 end
end

-- 2. All-view 200-frame render benchmark (8 views)
local oob, bad_utf8, calls = 0, 0, 0
local noop = function() calls = calls + 1 end
local mock_game = {
  key_mode = function() return false end,
  clear = noop, pixel = noop, fill = noop, fill_rect = noop,
  rect = noop, line = noop, circle = noop, fill_circle = noop,
  clip = noop, blend = noop, alpha = noop, present = noop,
  load_sprite = function() return 1, 64, 64 end,
  free_sprite = noop, sprite = noop,
  tilemap = function() return 1 end, tiles = noop,
  text = function(x, y, s)
    calls = calls + 1
    if x < 0 or x >= 640 or y < 0 or y >= 480 then oob = oob + 1 end
    if not is_valid_utf8(tostring(s)) then bad_utf8 = bad_utf8 + 1 end
    return #tostring(s) * 8
  end,
  text_width = function(s) return #tostring(s) * 8 end,
}

local ctx = input.new_ctx({ engine = engine, skip_start = true, seed = SEED })
ctx.st = sample_st
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })
local views = {
  { mode = "map" },
  { mode = "detail" },
  { mode = "log", log_tab = 1 },
  { mode = "policy", policy_section = "policies" },
  { mode = "policy", policy_section = "ideas" },
  { mode = "help" },
  { mode = "bio" },
  { mode = "relations" },
}
local r0 = os.clock()
local ok_r, err_r = pcall(function()
  for i = 1, 200 do
    local v = views[((i - 1) % #views) + 1]
    ctx.mode = v.mode
    if v.log_tab then ctx.log_tab = v.log_tab end
    if v.policy_section then ctx.policy_section = v.policy_section end
    r:render(ctx)
  end
end)
local render_ms = (os.clock() - r0) * 1000
check("200 all-view frames render without error", ok_r == true, tostring(err_r))
check("200 all-view frames under 2000ms", render_ms < 2000, string.format("%.1fms", render_ms))
check("zero out-of-bounds text calls", oob == 0, tostring(oob))
check("zero broken UTF-8 strings", bad_utf8 == 0, tostring(bad_utf8))

print(string.format("[p71 render200] wall=%.1fms calls=%d oob=%d bad_utf8=%d", render_ms, calls, oob, bad_utf8))
print(string.format("ROTTK-1 P71 perf & determinism tests (75th suite): %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
