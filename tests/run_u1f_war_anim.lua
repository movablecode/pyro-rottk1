-- tests/run_u1f_war_anim.lua — U1f War-room animation overlay & 30fps playback
package.path = "./?/init.lua;./?.lua;" .. package.path

local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then pass = pass + 1
  else fail = fail + 1; io.stderr:write("FAIL: " .. name .. (detail and (" — " .. tostring(detail)) or "") .. "\n") end
end

local engine = require("engine")
local input = require("src.input")
local render = require("src.render")

local texts, circles = {}, 0
local noop = function() end
local mock_game = {
  key_mode = function() return false end,
  clear = noop, pixel = noop, fill = noop, fill_rect = noop,
  rect = noop, line = noop, circle = noop,
  fill_circle = function() circles = circles + 1 end,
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

local ctx = input.new_ctx({ engine = engine, skip_start = true, no_dialogue = true, seed = 60606 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

local c1 = ctx.st.cities[1]
local c2 = ctx.st.cities[2]
ctx.war_anims = {
  { from_city_id = c1.id, to_city_id = c2.id, attacker_faction = c1.faction_id, attacker_name = "위", to_name = c2.name, troops = 3000, captured = true },
  { from_city_id = c2.id, to_city_id = c1.id, attacker_faction = c2.faction_id, attacker_name = "촉", to_name = c1.name, troops = 2200, captured = false },
}
ctx.war_anim_idx = 1
ctx.war_anim_t = 0.2
ctx.war_next_mode = "briefing"
ctx.mode = "war_anim"
ctx.phase = "war_anim"

-- 1. Marching phase renders dots + ticker
texts, circles = {}, 0
r:render(ctx)
local saw_ticker = false
for _, s in ipairs(texts) do if s:find("공격", 1, true) and s:find("3,000", 1, true) then saw_ticker = true end end
check("war_anim renders marching dots", circles >= 4, tostring(circles))
check("war_anim renders ticker line", saw_ticker)

-- 2. Impact phase renders 함락! flash + skip badge + casualty badge
ctx.war_anim_t = 0.9
ctx.war_anims[1].def_loss = 450
texts = {}
r:render(ctx)
local saw_cap, saw_skip, saw_loss = false, false, false
for _, s in ipairs(texts) do
  if s:find("함락!", 1, true) then saw_cap = true end
  if s:find("스킵", 1, true) then saw_skip = true end
  if s:find("피해 -450", 1, true) then saw_loss = true end
end
check("impact phase renders 함락! flash", saw_cap)
check("war_anim renders visible skip indicator", saw_skip)
check("impact phase renders casualty badge", saw_loss)

-- 3. 30fps stepping advances to war 2 and then briefing
for i = 1, 12 do input.on_frame(ctx, 1 / 30) end
check("advances to war #2 after 1.2s", ctx.mode == "war_anim" and ctx.war_anim_idx == 2, tostring(ctx.war_anim_idx))
for i = 1, 40 do input.on_frame(ctx, 1 / 30) end
check("exits cleanly to briefing after last war", ctx.mode == "briefing" and ctx.war_anims == nil)

-- 4. Any key skips immediately
ctx.war_anims = { { from_city_id = c1.id, to_city_id = c2.id, attacker_faction = c1.faction_id, troops = 1000 } }
ctx.war_anim_idx = 1; ctx.war_anim_t = 0; ctx.war_next_mode = "briefing"; ctx.mode = "war_anim"
input.on_key(ctx, "Escape")
check("key skips war_anim immediately", ctx.mode == "briefing" and ctx.war_anims == nil)

-- 5. Any click skips immediately
ctx.war_anims = { { from_city_id = c1.id, to_city_id = c2.id, attacker_faction = c1.faction_id, troops = 1000 } }
ctx.war_anim_idx = 1; ctx.war_anim_t = 0; ctx.war_next_mode = "annual"; ctx.mode = "war_anim"
input.on_mouse(ctx, 200, 200, "left", true, r)
check("click skips war_anim immediately to annual", ctx.mode == "annual" and ctx.war_anims == nil)

print(string.format("ROTTK-1 U1f war-room animation tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
