-- tests/run_p11_ui.lua — P11 UI integration tests for lifecycle (P10) & emergent_log (P9)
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
  text = function(x, y, s, col)
    assert(is_valid_utf8(tostring(s)), "invalid utf-8 in text: " .. tostring(s))
    assert(x >= 0 and x < 640 and y >= 0 and y < 480, "out of bounds text: " .. x .. "," .. y)
    texts[#texts + 1] = tostring(s)
    return #tostring(s) * 8
  end,
  text_width = function(s) return #tostring(s) * 8 end,
}

local function saw(substr)
  for _, t in ipairs(texts) do
    if t:find(substr, 1, true) then return true end
  end
  return false
end

local ctx = input.new_ctx({ engine = engine, skip_start = true, seed = 190 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

local g1 = engine.state.get_general(ctx.st, "g001") -- 유비 in c01
g1.age = 29
g1.alive = true

-- Snapshot traits to verify read-only invariant
local snap = {}
for _, ax in ipairs(pers.AXES) do snap[ax] = g1.traits[ax] end

ctx.st.emergent_log = {
  { year = 190, month = 2, general_id = g1.id, general_name = g1.name, line = "백성을 살피는 것이 우선이오." },
  { year = 190, month = 3, general_id = g1.id, general_name = g1.name, line = "함께 뜻을 모읍시다." },
  { year = 190, month = 4, general_id = g1.id, general_name = g1.name, line = "오늘도 평안한 하루구려." },
}
ctx.st.last_assign_reports = nil

-- 1. Map view shows latest emergent_log entry without overlap
texts = {}
ctx.mode = "map"
r:render(ctx)
check("map renders latest emergent_log line", saw("오늘도 평안한 하루구려"))

-- 2. Bio view shows age, alive status, bio_summary, and up to 3 emergent_log lines
texts = {}
ctx.mode = "bio"
ctx.bio_idx = 1
r:render(ctx)
check("bio shows age & alive status", saw("29세") and saw("생존"))
check("bio shows lifecycle bio_summary", saw("주된 기질"))
check("bio shows emergent_log entries", saw("오늘도 평안한 하루구려") and saw("함께 뜻을 모읍시다") and saw("백성을 살피는 것이 우선이오"))

-- 3. Relations view shows age for alive officer
texts = {}
ctx.mode = "relations"
ctx.rel_idx = 1
r:render(ctx)
check("relations shows officer age", saw("29세"))

-- 4. Dead/retired officer tags in relations & bio
g1.age = 75
g1.alive = false
texts = {}
ctx.mode = "relations"
r:render(ctx)
check("relations tags dead officer", saw("사망"))
texts = {}
ctx.mode = "bio"
r:render(ctx)
check("bio tags dead officer", saw("사망"))

g1.age = 64
g1.alive = false
texts = {}
ctx.mode = "bio"
r:render(ctx)
check("bio tags retired officer", saw("은퇴"))

-- 5. Traits strictly immutable
local mutated = false
for _, ax in ipairs(pers.AXES) do
  if g1.traits[ax] ~= snap[ax] then mutated = true end
end
check("traits remained read-only", not mutated)

print(string.format("ROTTK-1 P11 UI tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
