-- tests/run_c24_scroll_indicators.lua — C24 Family Screen 4-Tab Scroll Range Indicator Tests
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

local st = engine.new({ seed = 324, player_faction = "wei" })
local r = render.new({ game = mock_g, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = st
ctx.mode = "family_screen"

local function has_range(pat)
  for _, s in ipairs(texts) do
    if s:match(pat) then return s end
  end
  return nil
end

-- 1. heirs
texts = {}; ctx.family_tab = "heirs"; ctx.family_idx = 1
check("render heirs", pcall(r.render, r, ctx))
check("heirs shows 1-9/N indicator", has_range("^1%-9/%d+$") ~= nil)

-- 2. marriage (other scope has many candidates)
texts = {}; ctx.family_tab = "marriage"; ctx.marriage_scope = "other"; ctx.family_idx = 1
check("render marriage", pcall(r.render, r, ctx))
check("marriage shows 1-5/N indicator", has_range("^1%-5/%d+$") ~= nil)

-- 3. ambition
texts = {}; ctx.family_tab = "ambition"; ctx.family_idx = 1
check("render ambition", pcall(r.render, r, ctx))
check("ambition shows 1-9/N indicator", has_range("^1%-9/%d+$") ~= nil)

-- 4. chains (scrolled to end -> 7-12/12)
texts = {}; ctx.family_tab = "chains"; ctx.family_idx = 12
check("render chains", pcall(r.render, r, ctx))
check("chains shows 7-12/12 indicator", has_range("^7%-12/12$") ~= nil)

print(string.format("ROTTK-1 C24 scroll indicator tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
