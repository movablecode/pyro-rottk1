-- tests/run_s12_scene_polish.lua — S12 scene caption bar, 1px frame border, and M.TITLES coverage tests
package.path = "./?.lua;./?/init.lua;" .. package.path

local pass, fail = 0, 0
local function check(cond, msg)
  if cond then
    pass = pass + 1
  else
    fail = fail + 1
    io.stderr:write("FAIL: " .. tostring(msg) .. "\n")
  end
end

local sa = require("data.scene_art")
local keys = sa.list_keys()

-- 1. M.TITLES covers all 100 scene keys
check(type(sa.TITLES) == "table", "M.TITLES table exists")
local title_count = 0
local missing = {}
local mismatch = {}
for _, k in ipairs(keys) do
  local t = sa.TITLES[k]
  if type(t) ~= "string" or #t == 0 then
    missing[#missing + 1] = k
  else
    title_count = title_count + 1
    if sa.meta(k).title ~= t then
      mismatch[#mismatch + 1] = k
    end
  end
end
check(#keys == 100 and title_count == 100, "M.TITLES covers all 100 scene keys (got " .. tostring(title_count) .. ")")
check(#missing == 0, "no missing titles in M.TITLES (" .. table.concat(missing, ",") .. ")")
check(#mismatch == 0, "M.meta(k).title matches M.TITLES[k] for all 100 keys")

-- 2. Render polish checks: 1px frame border + one-line caption bar under 256x144 illustration
local Render = require("src.render")
local rects = {}
local texts = {}
local sprites = {}
local g = {
  clear = function() end,
  fill = function() end,
  rect = function(x, y, w, h, col)
    rects[#rects + 1] = { x = x, y = y, w = w, h = h, col = col }
  end,
  line = function() end,
  clip = function() end,
  blend = function() end,
  alpha = function() end,
  present = function() end,
  text = function(x, y, s, col)
    texts[#texts + 1] = { x = x, y = y, s = tostring(s or ""), col = col }
  end,
  load_sprite = function() return "HANDLE_TEST", 256, 144 end,
  free_sprite = function() end,
  sprite = function(h, x, y) sprites[#sprites + 1] = { h = h, x = x, y = y } end,
}

local r = Render.new({ game = g, asset_root = "." })
r:render_dialogue(g, {
  st = { seen_scenes = {} },
  dialogue = {
    id = "nov_oath_peach_garden",
    title = "이벤트 타이틀",
    speaker = { name = "유비" },
    lines = { { speaker = "유비", text = "의형제를 맺읍시다." } },
  },
})

check(#sprites >= 1 and sprites[1].x == 192 and sprites[1].y == 100, "illustration stays centered at (192,100)")

local has_1px_frame = false
local has_caption_rect = false
for _, rc in ipairs(rects) do
  if rc.x == 191 and rc.y == 99 and rc.w == 258 and rc.h == 146 then
    has_1px_frame = true
  end
  if rc.x == 191 and rc.y == 245 and rc.w == 258 and rc.h == 13 then
    has_caption_rect = true
  end
end
check(has_1px_frame, "subtle 1px frame border drawn around 256x144 illustration")
check(has_caption_rect, "one-line caption bar drawn directly under illustration above dialogue box")

local has_caption_text = false
for _, tx in ipairs(texts) do
  if tx.y == 246 and tx.s == sa.TITLES["peach_oath"] then
    has_caption_text = true
  end
end
check(has_caption_text, "caption bar displays Korean title from M.TITLES['peach_oath']")

r:dispose()

print(string.format("ROTTK-1 S12 scene polish tests: %d passed, %d failed (titles=%d)", pass, fail, title_count))
if fail > 0 then os.exit(1) end
