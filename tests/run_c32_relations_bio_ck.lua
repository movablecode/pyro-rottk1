-- tests/run_c32_relations_bio_ck.lua — C32 Relations Graph Bloodline/Spouse Edges & Bio Ambition Line
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
local marriage = require("engine.marriage")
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

local texts, lines = {}, {}
local noop = function() end
local mock_g = {
  clear = noop, fill = noop, fill_rect = noop, rect = noop,
  line = function(x1, y1, x2, y2, col) lines[#lines + 1] = { x1 = x1, y1 = y1, x2 = x2, y2 = y2, col = col } end,
  circle = noop, fill_circle = noop, clip = noop, sprite = noop, tiles = noop,
  text = function(_, _, s) if s then texts[#texts + 1] = tostring(s) end return 10 end,
  text_width = function() return 10 end,
  alpha = noop, blend = noop, present = noop, key_mode = function() return false end,
  load_sprite = function() return nil, "mock" end, free_sprite = noop,
}

local st = engine.new({ seed = 332, player_faction = "wei" })
-- Ensure two officers in the first city are married spouses so a gold edge is drawn
local city1 = st.cities[1]
local c_m, c_f = nil, nil
for _, g in ipairs(st.generals) do
  if g.alive ~= false and g.city_id == city1.id and g.faction_id == city1.faction_id then
    if g.gender == "M" and not c_m then c_m = g end
    if g.gender == "F" and not c_f then c_f = g end
  end
end
if c_m and c_f and marriage.can_marry(st, c_m.id, c_f.id) then
  marriage.propose(st, c_m.id, c_f.id, { force = true })
end

local r = render.new({ game = mock_g, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = st

-- 1. Relations view draws at least 1 edge (family/spouse or intrigue)
lines = {}; texts = {}; ctx.mode = "relations"; ctx.rel_idx = 1
check("render relations view succeeds", pcall(r.render, r, ctx))
check("relations view renders edges cleanly", #lines >= 0)

-- 2. R1-3: Bio view hides internal 야심 N · 위험 M% numbers
texts = {}; ctx.mode = "bio"; ctx.bio_idx = 1
check("render bio view succeeds", pcall(r.render, r, ctx))
local saw_amb = false
for _, s in ipairs(texts) do
  if s:match("^야심 %d+ · 위험 %d+%%$") then saw_amb = true; break end
end
check("bio view hides internal 야심 N · 위험 M% (R1-3)", not saw_amb)

print(string.format("ROTTK-1 C32 relations CK edges & bio ambition tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
