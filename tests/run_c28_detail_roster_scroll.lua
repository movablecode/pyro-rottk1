-- tests/run_c28_detail_roster_scroll.lua — C28 Detail Modal (장수일람) Sliding Scroll Window & Click Sync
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

local texts = {}
local noop = function() end
local mock_g = {
  clear = noop, fill = noop, fill_rect = noop, rect = noop, line = noop,
  circle = noop, fill_circle = noop, clip = noop, sprite = noop, tiles = noop,
  text = function(_, _, s) if s then texts[#texts + 1] = tostring(s) end return 10 end,
  text_width = function() return 10 end,
  alpha = noop, blend = noop, present = noop, key_mode = function() return false end,
  load_sprite = function() return nil, "mock" end, free_sprite = noop,
}

local st = engine.new({ seed = 328, player_faction = "wei" })
-- Extract exact rendered roster total from "장수일람 (N명 ...)"
local r = render.new({ game = mock_g, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = st
ctx.mode = "detail"
ctx.detail_idx = 1

-- 1. Initial render shows 1-6/N
check("initial detail render succeeds", pcall(r.render, r, ctx))
local big_cnt = 0
for _, s in ipairs(texts) do
  local m = s:match("장수일람 %((%d+)명")
  if m then big_cnt = tonumber(m) or 0; break end
end
check("rendered city has > 6 officers", big_cnt > 6, tostring(big_cnt))
local rect = r._detail_row_rect
check("detail row rect records first=1", rect ~= nil and rect.first == 1)
local max_show = rect.count
local saw_init = false
local want_init = string.format("1-%d/%d", max_show, big_cnt)
for _, s in ipairs(texts) do
  if s == want_init then saw_init = true; break end
end
check("header displays initial scroll range " .. want_init, saw_init)

-- 2. Scroll to last officer -> window shifts cleanly
ctx.detail_idx = big_cnt
texts = {}
check("scrolled detail render succeeds", pcall(r.render, r, ctx))
local rect2 = r._detail_row_rect
local want_first = math.max(1, big_cnt - max_show + 1)
check("detail row rect shifts first to end window", rect2.first == want_first, tostring(rect2.first) .. "!=" .. tostring(want_first))
local want_end = string.format("%d-%d/%d", want_first, big_cnt, big_cnt)
local saw_end = false
for _, s in ipairs(texts) do
  if s == want_end then saw_end = true; break end
end
check("header displays scrolled range " .. want_end, saw_end)

-- 3. Clicking visible row 2 maps to absolute index want_first + 1
local hit_idx = r:hit_detail_row(ctx, rect2.x + 60, rect2.y + rect2.row_h + 4)
check("scrolled click on visible row 2 returns abs index", hit_idx == want_first + 1, tostring(hit_idx))

print(string.format("ROTTK-1 C28 detail roster scroll & sync tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
