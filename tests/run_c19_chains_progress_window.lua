-- tests/run_c19_chains_progress_window.lua — C19 Chains Completion Counter, [완료] Badge & Scroll Window
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
local event_chains = require("engine.event_chains")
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

local st = engine.new({ seed = 319, player_faction = "wei" })
local cat = event_chains.catalog()
check("catalog has 12 chains", #cat == 12, tostring(#cat))

local r = render.new({ game = mock_g, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = st
ctx.mode = "family_screen"
ctx.family_tab = "chains"
ctx.family_idx = 1

-- 1. Initially 0 / 12
check("initial render succeeds", pcall(r.render, r, ctx))
local saw_0 = false
for _, s in ipairs(texts) do
  if s:find("완료 0 / 12", 1, true) then saw_0 = true; break end
end
check("header shows 완료 0 / 12", saw_0)

-- 2. Complete chain 1 -> header shows 1 / 12 & [완료] badge
event_chains.start(st, cat[1].id, { faction_id = "wei" })
for _ = 1, 5 do
  local act = event_chains.active(st)
  if #act == 0 then break end
  event_chains.choose(st, act[1].chain_id, 1)
end
check("chain 1 completed", #event_chains.history(st) >= 1)

texts = {}
check("render after completion succeeds", pcall(r.render, r, ctx))
local saw_1, saw_badge = false, false
for _, s in ipairs(texts) do
  if s:find("완료 1 / 12", 1, true) then saw_1 = true end
  if s:find("[완료]", 1, true) then saw_badge = true end
end
check("header shows 완료 1 / 12", saw_1)
check("completed chain shows [완료] badge", saw_badge)

-- 3. Scroll window reaches chain 9
ctx.family_idx = 9
texts = {}
check("render with family_idx=9 succeeds", pcall(r.render, r, ctx))
local saw_9 = false
for _, s in ipairs(texts) do
  if s:find(cat[9].title, 1, true) then saw_9 = true; break end
end
check("scroll window displays chain 9 title", saw_9, cat[9].title)

print(string.format("ROTTK-1 C19 chains progress & scroll window tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
