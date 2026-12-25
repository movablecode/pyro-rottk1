-- tests/run_p57_pool_reachability.lua — P57 Pool Reachability & Longest-Line Modal Render Audit (63rd Suite)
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
local enc = require("data.encounter_lines")
local nov = require("data.novel_events")
local dlg = require("data.dialogues")

-- 1. Pool size & reachability (no hardcoded truncation)
local pair_n = 0
for _ in pairs(enc.PAIRS or {}) do pair_n = pair_n + 1 end
local nov_list = nov.EVENTS or nov
local nov_n = 0
local longest_line, longest_choice = "", ""
for _, ev in ipairs(nov_list) do
  if type(ev) == "table" and ev.id then
    nov_n = nov_n + 1
    for _, ln in ipairs(ev.lines or {}) do
      if type(ln) == "table" and type(ln.text) == "string" and #ln.text > #longest_line then
        longest_line = ln.text
      end
    end
    for _, ch in ipairs(ev.choices or {}) do
      local lbl = type(ch) == "table" and (ch.label or ch.text) or ""
      if type(lbl) == "string" and #lbl > #longest_choice then
        longest_choice = lbl
      end
    end
  end
end
local dlg_list = dlg.EVENTS or dlg
local dlg_n = 0
for _, ev in ipairs(dlg_list) do
  if type(ev) == "table" and ev.id then
    dlg_n = dlg_n + 1
    for _, ln in ipairs(ev.lines or {}) do
      if type(ln) == "table" and type(ln.text) == "string" and #ln.text > #longest_line then
        longest_line = ln.text
      end
    end
    for _, ch in ipairs(ev.choices or {}) do
      local lbl = type(ch) == "table" and (ch.label or ch.text) or ""
      if type(lbl) == "string" and #lbl > #longest_choice then
        longest_choice = lbl
      end
    end
  end
end

check("encounter pairs pool >= 400", pair_n >= 400, tostring(pair_n))
check("novel events pool >= 290", nov_n >= 290, tostring(nov_n))
check("dialogues pool >= 416", dlg_n >= 416, tostring(dlg_n))
check("found non-empty longest line & choice", #longest_line > 0 and #longest_choice > 0)

-- 2. Render longest line & choice inside 640x480 dialogue & log modals
local bad_utf8, oob = 0, 0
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
    if x < 0 or x >= 640 or y < 0 or y >= 480 then oob = oob + 1 end
    if not is_valid_utf8(tostring(s)) then bad_utf8 = bad_utf8 + 1 end
    return #tostring(s) * 8
  end,
  text_width = function(s) return #tostring(s) * 8 end,
}

local ctx = input.new_ctx({ engine = engine, skip_start = true, seed = 5757, scenario = "s190" })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

local snap = {}
for i, g in ipairs(ctx.st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

ctx.st.active_dialogue = {
  title = "최장 문장 렌더 점검",
  speaker = { name = "제갈량", side = "left" },
  listener = { name = "사마의", side = "right" },
  lines = { { speaker = "제갈량", side = "left", text = longest_line } },
  choices = { { label = longest_choice }, { label = longest_choice } },
  index = 1,
}
ctx.mode = "dialogue"
local ok_rd, err_rd = pcall(function() r:render(ctx) end)
check("dialogue modal renders longest line & choice cleanly", ok_rd == true, tostring(err_rd))

ctx.st.emergent_log = { { year = 191, month = 1, general_name = "제갈량", line = longest_line } }
ctx.mode = "log"; ctx.log_tab = 1; ctx.log_scroll = 0
local ok_rl, err_rl = pcall(function() r:render(ctx) end)
check("log modal renders longest line cleanly", ok_rl == true, tostring(err_rl))

check("zero out-of-bounds text calls", oob == 0, tostring(oob))
check("zero broken UTF-8 after truncation/wrapping", bad_utf8 == 0, tostring(bad_utf8))

-- 3. Strict read-only traits
local mutated = 0
for i, g in ipairs(ctx.st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only", mutated == 0, tostring(mutated))

print(string.format("[p57] pairs=%d novel=%d dialogues=%d max_line_bytes=%d max_choice_bytes=%d",
  pair_n, nov_n, dlg_n, #longest_line, #longest_choice))
print(string.format("ROTTK-1 P57 pool reachability tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
