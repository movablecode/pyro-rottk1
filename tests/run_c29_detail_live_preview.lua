-- tests/run_c29_detail_live_preview.lua — C29 Detail Modal Live Portrait & Trait Chart Preview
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

local st = engine.new({ seed = 329, player_faction = "wei" })
local r = render.new({ game = mock_g, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = st
ctx.mode = "detail"

local function trait_title()
  for _, s in ipairs(texts) do
    if s:find("기질 · ", 1, true) then return s end
  end
  return nil
end

texts = {}; ctx.detail_idx = 1
check("render detail_idx=1 succeeds", pcall(r.render, r, ctx))
local t1 = trait_title()
check("trait header rendered for officer 1", t1 ~= nil, tostring(t1))

texts = {}; ctx.detail_idx = 3
check("render detail_idx=3 succeeds", pcall(r.render, r, ctx))
local t3 = trait_title()
check("trait header rendered for officer 3", t3 ~= nil, tostring(t3))
check("trait header changes when selecting officer 3", t1 ~= t3, tostring(t1) .. " vs " .. tostring(t3))

print(string.format("ROTTK-1 C29 detail live preview tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
