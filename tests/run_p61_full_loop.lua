-- tests/run_p61_full_loop.lua — P61 Full Keyboard Input Loop E2E Check (67th Suite)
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

local function is_finite(v)
  return type(v) == "number" and v == v and v ~= math.huge and v ~= -math.huge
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
  text = function(x, y, s)
    assert(x >= 0 and x < 640 and y >= 0 and y < 480, "out of bounds: " .. tostring(x) .. "," .. tostring(y))
    return #tostring(s) * 8
  end,
  text_width = function(s) return #tostring(s) * 8 end,
}

local ctx = input.new_ctx({ engine = engine, skip_start = true, seed = 6161, scenario = "s190" })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

local snap = {}
for i, g in ipairs(ctx.st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

local function press_and_render(key)
  local ok_k, err_k = pcall(input.on_key, ctx, key, {}, true)
  assert(ok_k, "on_key(" .. key .. ") failed: " .. tostring(err_k))
  local ok_r, err_r = pcall(function() r:render(ctx) end)
  assert(ok_r, "render after " .. key .. " failed: " .. tostring(err_r))
end

-- 1. Fresh s190 map renders
check("starts in map mode", ctx.mode == "map")
r:render(ctx)

-- 2. City Detail modal (Enter -> render -> Esc)
press_and_render("Enter")
check("Enter opens detail modal", ctx.mode == "detail")
press_and_render("Escape")
check("Escape closes detail modal back to map", ctx.mode == "map")

-- 3. Chronicle Log (L -> Tab x4 -> Esc)
press_and_render("L")
check("L opens log mode", ctx.mode == "log")
for i = 1, 4 do
  press_and_render("Tab")
  check("log Tab cycle " .. i .. " stays in log mode", ctx.mode == "log")
end
press_and_render("Escape")
check("Escape closes log mode back to map", ctx.mode == "map")

-- 4. Policy view (P -> Tab to ideas -> Tab back -> Esc)
press_and_render("P")
check("P opens policy mode", ctx.mode == "policy" and ctx.policy_section == "policies")
press_and_render("Tab")
check("Tab toggles to ideas section", ctx.mode == "policy" and ctx.policy_section == "ideas")
press_and_render("Tab")
check("Tab toggles back to policies section", ctx.mode == "policy" and ctx.policy_section == "policies")
press_and_render("Escape")
check("Escape closes policy mode back to map", ctx.mode == "map")

-- 5. Help overlay (H -> Esc)
press_and_render("H")
check("H opens help mode", ctx.mode == "help")
press_and_render("Escape")
check("Escape closes help mode back to map", ctx.mode == "map")

-- 6. Advance 3 turns (n / Space), dismissing any dialogue/novel modal cleanly
local turn0 = ctx.st.turn_count or 0
for step = 1, 3 do
  local tkey = (step % 2 == 1) and "n" or "Space"
  press_and_render(tkey)
  -- U1a/U1f: Confirm end-of-turn when idle officers remain, skip war_anim, then dismiss annual/briefing
  if ctx.mode == "end_confirm" then press_and_render("Enter") end
  if ctx.mode == "war_anim" then press_and_render("Enter") end
  if ctx.mode == "annual" then press_and_render("Enter") end
  if ctx.mode == "briefing" then press_and_render("Enter") end
  local guard = 0
  while ctx.mode == "dialogue" and guard < 10 do
    guard = guard + 1
    if ctx.st.active_dialogue and ctx.st.active_dialogue.choices then
      press_and_render("1")
    else
      press_and_render("Enter")
    end
  end
  if ctx.mode ~= "map" then press_and_render("Escape") end
  check("turn " .. step .. " ends cleanly on map (no stuck modal)", ctx.mode == "map", ctx.mode)
end
check("turn count advanced by 3", (ctx.st.turn_count or 0) == turn0 + 3,
  tostring(turn0) .. " -> " .. tostring(ctx.st.turn_count))

-- 7. Zero NaN/negative stats & 100% read-only traits
local bad_num = 0
for _, c in ipairs(ctx.st.cities) do
  for _, k in ipairs({ "gold", "food", "troops", "pop", "unrest" }) do
    if c[k] ~= nil and (not is_finite(c[k]) or c[k] < 0) then bad_num = bad_num + 1 end
  end
end
check("zero NaN/negative city stats", bad_num == 0, tostring(bad_num))

local mutated = 0
for i, g in ipairs(ctx.st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P61 full keyboard loop E2E tests (67th suite): %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
