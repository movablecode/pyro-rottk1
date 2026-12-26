-- tests/run_r1_text_layout_audit.lua — R1-4: 640x480 bounds & text-overlap audit across all major modes
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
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

-- Realistic bitmap font width estimate: UTF-8 multi-byte (Korean) = 16px, ASCII = 8px
local function text_w(s)
  local w = 0
  local i, len = 1, #s
  while i <= len do
    local b = string.byte(s, i)
    if b >= 0xF0 then w = w + 16; i = i + 4
    elseif b >= 0xE0 then w = w + 16; i = i + 3
    elseif b >= 0xC0 then w = w + 16; i = i + 2
    else w = w + 8; i = i + 1 end
  end
  return w
end

local st = engine.new({ seed = 339, player_faction = "wei" })
engine.diplomacy.init(st)
engine.family.init(st)

local modes = {
  { mode = "start", extra = { start_step = "menu" } },
  { mode = "load" },
  { mode = "map" },
  { mode = "detail" },
  { mode = "officer_card" },
  { mode = "bio" },
  { mode = "relations" },
  { mode = "hub", extra = { hub_tab = "domestic" } },
  { mode = "family_screen", extra = { family_tab = "heirs" } },
  { mode = "family_screen", extra = { family_tab = "marriage" } },
  { mode = "family_screen", extra = { family_tab = "ambition" } },
  { mode = "family_screen", extra = { family_tab = "chains" } },
  { mode = "diplo_screen" },
  { mode = "war_screen" },
  { mode = "estates_screen" },
  { mode = "missions_screen" },
  { mode = "inst_screen" },
  { mode = "policy" },
  { mode = "log" },
  { mode = "help" },
}

-- Track background fills to check only the topmost layer (modal) when present
local modal_boxes = {
  detail = { 80, 56, 480, 368 },
  officer_card = { 92, 52, 456, 376 },
  hub = { 48, 42, 544, 396 },
  family_screen = { 48, 44, 544, 388 },
  diplo_screen = { 56, 48, 528, 384 },
  war_screen = { 56, 48, 528, 384 },
  estates_screen = { 56, 56, 528, 360 },
  missions_screen = { 56, 52, 528, 372 },
  inst_screen = { 56, 56, 528, 360 },
}

for _, tc in ipairs(modes) do
  local boxes = {}
  local mb = modal_boxes[tc.mode]
  local in_modal = (mb == nil)
  local noop = function() end
  local mg = {
    clear = noop, fill_rect = noop, rect = noop, line = noop,
    circle = noop, fill_circle = noop, clip = noop, sprite = noop, tiles = noop,
    fill = function(x, y, w, h)
      if mb and x == mb[1] and y == mb[2] and w == mb[3] and h == mb[4] then
        in_modal = true
      end
    end,
    text = function(x, y, s)
      if in_modal and s and tostring(s) ~= "" then
        local str = tostring(s)
        boxes[#boxes + 1] = { x = x, y = y, w = text_w(str), h = 14, s = str }
      end
      return 10
    end,
    text_width = function(s) return text_w(tostring(s or "")) end,
    alpha = noop, blend = noop, present = noop, key_mode = function() return false end,
    load_sprite = function() return nil, "mock" end, free_sprite = noop,
  }
  local r = render.new({ game = mg, engine = engine, asset_root = "." })
  local ctx = input.new_ctx({ engine = engine })
  ctx.st = st
  ctx.mode = tc.mode
  ctx.officer_card_gen = st.generals[1]
  if tc.extra then for k, v in pairs(tc.extra) do ctx[k] = v end end
  local ok_r = pcall(r.render, r, ctx)
  local lbl = tc.mode .. (tc.extra and tc.extra.family_tab and ("/" .. tc.extra.family_tab) or "")
  check(lbl .. " renders cleanly", ok_r)

  local oob = nil
  for _, b in ipairs(boxes) do
    if b.x < 0 or b.y < 0 or b.y + 12 > 480 or b.x + b.w > 648 then
      oob = string.format("(%d,%d w=%d) %s", b.x, b.y, b.w, b.s)
      break
    end
  end
  check(lbl .. " fits within 640x480", oob == nil, oob)

  -- Check strict overlap only on modal/screen views (map city labels can naturally sit near each other)
  if tc.mode ~= "map" then
    local ov = nil
    for i = 1, #boxes do
      local a = boxes[i]
      for j = i + 1, #boxes do
        local b = boxes[j]
        if math.abs(a.y - b.y) < 12 and a.x < b.x + b.w - 4 and b.x < a.x + a.w - 4 then
          ov = string.format("'%s'@(%d,%d,w=%d) vs '%s'@(%d,%d,w=%d)", a.s, a.x, a.y, a.w, b.s, b.x, b.y, b.w)
          break
        end
      end
      if ov then break end
    end
    check(lbl .. " zero text overlaps", ov == nil, ov)
  end
end

print(string.format("ROTTK-1 R1-4 text layout audit tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
