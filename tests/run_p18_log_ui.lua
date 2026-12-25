-- tests/run_p18_log_ui.lua — P18 Chronicle / Event Log Viewer tests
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
local pers = require("engine.personality")

local texts = {}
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
    assert(is_valid_utf8(tostring(s)), "invalid utf-8: " .. tostring(s))
    assert(x >= 0 and x < 640 and y >= 0 and y < 480, "out of bounds: " .. x .. "," .. y)
    texts[#texts + 1] = tostring(s)
    return #tostring(s) * 8
  end,
  text_width = function(s) return #tostring(s) * 8 end,
}

local function saw(sub)
  for _, t in ipairs(texts) do
    if t:find(sub, 1, true) then return true end
  end
  return false
end

local ctx = input.new_ctx({ engine = engine, skip_start = true, seed = 1818 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

local snap = {}
for i, g in ipairs(ctx.st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

-- Populate logs
ctx.st.encounter_log = {
  { year = 190, month = 2, title = "도원의 재회", actor_name = "관우", peer_name = "장비" },
}
ctx.st.emergent_log = {
  { year = 190, month = 3, general_name = "유비", line = "백성과 함께 갑시다." },
}
ctx.st.logs = { "[190.01] 테스트 기록 항목" }

-- 1. L opens log mode
input.on_key(ctx, "L", {}, true)
check("L opens log mode", ctx.mode == "log" and ctx.log_tab == 1 and ctx.log_scroll == 0)

-- 2. Render tab 1 (전체) shows all 3 tags
texts = {}
r:render(ctx)
check("tab 1 shows title", saw("연대기 / 기록"))
check("tab 1 shows 조우/기질/기록", saw("[조우]") and saw("[기질]") and saw("[기록]"))

-- 3. Tab cycles tabs 1->2->3->4->1 and resets scroll
ctx.log_scroll = 5
input.on_key(ctx, "Tab", {}, true)
check("Tab moves to tab 2 and resets scroll", ctx.log_tab == 2 and ctx.log_scroll == 0)
texts = {}
r:render(ctx)
check("tab 2 shows 조우 only", saw("[조우]") and not saw("[기질]") and not saw("[기록]"))

input.on_key(ctx, "Tab", {}, true)
check("Tab moves to tab 3", ctx.log_tab == 3)
texts = {}
r:render(ctx)
check("tab 3 shows 기질 only", saw("[기질]") and not saw("[조우]"))

input.on_key(ctx, "Tab", {}, true)
check("Tab moves to tab 4", ctx.log_tab == 4)
input.on_key(ctx, "Tab", {}, true)
check("Tab wraps back to tab 1", ctx.log_tab == 1)

-- 4. Up/Down scroll clamped >= 0
input.on_key(ctx, "ArrowUp", {}, true)
check("scroll clamped >= 0", ctx.log_scroll == 0)
input.on_key(ctx, "ArrowDown", {}, true)
check("ArrowDown increments scroll", ctx.log_scroll == 1)
input.on_key(ctx, "ArrowUp", {}, true)
check("ArrowUp decrements scroll", ctx.log_scroll == 0)

-- 5. Escape returns to map
input.on_key(ctx, "Escape", {}, true)
check("Escape returns to map", ctx.mode == "map")

-- 6. Empty logs render cleanly
ctx.st.encounter_log = {}
ctx.st.emergent_log = {}
ctx.st.logs = {}
input.on_key(ctx, "l", {}, true)
check("lowercase l opens log mode", ctx.mode == "log")
texts = {}
r:render(ctx)
check("empty log message shown", saw("기록된 항목이 없습니다"))

-- 7. Traits strictly immutable
local mutated = 0
for i, g in ipairs(ctx.st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P18 log UI tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
