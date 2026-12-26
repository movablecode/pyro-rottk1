-- tests/run_ux_officer_card.lua — UX_OFFICER_CARD dedicated Officer Detail Card
package.path = "./?/init.lua;./?.lua;" .. package.path

local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then pass = pass + 1
  else fail = fail + 1; io.stderr:write("FAIL: " .. name .. (detail and (" — " .. tostring(detail)) or "") .. "\n") end
end

local engine = require("engine")
local input = require("src.input")
local render = require("src.render")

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
    assert(x >= 0 and x < 640 and y >= 0 and y < 480, "out of bounds: " .. tostring(x) .. "," .. tostring(y))
    texts[#texts + 1] = tostring(s)
    return #tostring(s) * 8
  end,
  text_width = function(s) return #tostring(s) * 8 end,
}

local ctx = input.new_ctx({ engine = engine, skip_start = true, no_dialogue = true, seed = 70721 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

ctx.mode = "detail"
input.on_key(ctx, "c")
check("key 'c' in detail opens officer_card", ctx.mode == "officer_card" and ctx.officer_card_gen ~= nil)

texts = {}
r:render(ctx)
local joined = table.concat(texts, " | ")
check("officer_card renders 능력치 bars", joined:find("능력치", 1, true) ~= nil)
check("R1-3 officer_card hides internal 기질 bars", joined:find("기질", 1, true) == nil)
check("officer_card renders qualitative 인물 평판", joined:find("인물 평판:", 1, true) ~= nil)
check("officer_card renders task status", joined:find("현재 임무:", 1, true) ~= nil)

input.on_mouse(ctx, 200, 200, "right", true, r)
check("right-click closes officer_card back to detail", ctx.mode == "detail")

-- Clickable [상세카드(C)] button in detail modal header
check("hit_detail_card_btn detects button", r:hit_detail_card_btn(80 + 480 - 50, 56 + 24) == true)
input.on_mouse(ctx, 80 + 480 - 50, 56 + 24, "left", true, r)
check("clicking 상세카드(C) opens officer_card", ctx.mode == "officer_card")

print(string.format("ROTTK-1 UX_OFFICER_CARD tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
