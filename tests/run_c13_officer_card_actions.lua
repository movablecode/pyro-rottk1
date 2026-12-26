-- tests/run_c13_officer_card_actions.lua — C13 Officer Card Direct Reward & Dynasty Quick-Link Tests
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
local ambition = require("engine.ambition")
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
local texts = {}
local mock_g = {
  clear = noop, fill = noop, fill_rect = noop, rect = noop, line = noop,
  circle = noop, fill_circle = noop, clip = noop, sprite = noop, tiles = noop,
  text = function(_, _, s) if s then texts[#texts + 1] = tostring(s) end return 10 end,
  text_width = function() return 10 end,
  alpha = noop, blend = noop, present = noop, key_mode = function() return false end,
  load_sprite = function() return nil, "mock" end, free_sprite = noop,
}

local st = engine.new({ seed = 313, player_faction = "wei" })
-- Find a player officer and a non-player officer
local pf_gen, other_gen = nil, nil
for _, g in ipairs(st.generals) do
  if g.alive ~= false and g.faction_id == "wei" and not pf_gen then pf_gen = g end
  if g.alive ~= false and g.faction_id == "shu" and not other_gen then other_gen = g end
  if pf_gen and other_gen then break end
end
check("found player and rival officers", pf_gen ~= nil and other_gen ~= nil)

local r = render.new({ game = mock_g, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = st
ctx.mode = "officer_card"
ctx.officer_card_gen = pf_gen

-- 1. Render buttons & labels
check("render officer_card succeeds", pcall(r.render, r, ctx))
local saw_r, saw_f, saw_c = false, false, false
for _, s in ipairs(texts) do
  if s:find("포상", 1, true) then saw_r = true end
  if s:find("가문", 1, true) then saw_f = true end
  if s:find("닫기", 1, true) then saw_c = true end
end
check("officer_card renders 포상, 가문, 닫기 buttons", saw_r and saw_f and saw_c)

-- 2. Hit test coords
local x, y, w, h = 92, 52, 456, 376
local by = y + h - 36 + 10
check("hit reward", r:hit_officer_card(x + 60, by) == "reward")
check("hit family", r:hit_officer_card(x + 170, by) == "family")
check("hit close", r:hit_officer_card(x + w - 50, by) == "close")

-- 3. Click reward button increases favor & stays in officer_card
local favor_before = ambition.get(st, pf_gen.id).favor or 0
ctx.mouse_x = x + 60; ctx.mouse_y = by
check("render reward hover succeeds", pcall(r.render, r, ctx))
input.on_mouse(ctx, x + 60, by, "left", true, r)
local favor_after = ambition.get(st, pf_gen.id).favor or 0
check("clicking reward increases favor", favor_after > favor_before, tostring(favor_before) .. "->" .. tostring(favor_after))
check("stays in officer_card after reward", ctx.mode == "officer_card")

-- 4. Rival officer reward rejected cleanly
ctx.officer_card_gen = other_gen
local o_favor_before = ambition.get(st, other_gen.id).favor or 0
input.on_key(ctx, "f")
local o_favor_after = ambition.get(st, other_gen.id).favor or 0
check("rival officer reward rejected", o_favor_after == o_favor_before)

-- 5. Click family button opens family_screen ambition tab
ctx.officer_card_gen = pf_gen
input.on_mouse(ctx, x + 170, by, "left", true, r)
check("clicking family opens family_screen ambition tab",
  ctx.mode == "family_screen" and ctx.family_tab == "ambition")

-- 6. Press 't' from officer_card opens family_screen
ctx.mode = "officer_card"
input.on_key(ctx, "t")
check("key 't' opens family_screen ambition tab",
  ctx.mode == "family_screen" and ctx.family_tab == "ambition")

-- 7. Click close returns to detail
ctx.mode = "officer_card"
input.on_mouse(ctx, x + w - 50, by, "left", true, r)
check("clicking close returns to detail", ctx.mode == "detail")

print(string.format("ROTTK-1 C13 officer card action tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
