-- tests/run_c36_ruler_hdr_court_tint.lua — C36 Family Header Ruler Name & Detail Court Role Badge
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

local st = engine.new({ seed = 336, player_faction = "wei" })
local wei = engine.state.get_faction(st, "wei")
wei.ruler_id = "g011" -- 조조
local r_obj = engine.state.get_general(st, "g011")

local r = render.new({ game = mock_g, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = st

-- 1. family_screen header shows current ruler name
texts = {}; ctx.mode = "family_screen"; ctx.family_tab = "heirs"
check("render family_screen succeeds", pcall(r.render, r, ctx))
local saw_ruler = false
for _, s in ipairs(texts) do
  if s:find("군주 " .. (r_obj and r_obj.name or "?"), 1, true) then saw_ruler = true; break end
end
check("family_screen header displays current ruler name", saw_ruler)

-- 2. detail modal shows [궁정] in trait header when selecting a court officer
texts = {}; ctx.mode = "detail"
local court_idx = nil
local roster = engine.assignments.get_city_roster(st, st.cities[1].id)
for idx, row in ipairs(roster) do
  if row.general and row.general.role == "court" then court_idx = idx; break end
end
if court_idx then
  ctx.detail_idx = court_idx
  check("render detail on court officer succeeds", pcall(r.render, r, ctx))
  local saw_court_lbl = false
  for _, s in ipairs(texts) do
    if s:find("[궁정]", 1, true) then saw_court_lbl = true; break end
  end
  check("detail trait header displays [궁정] for court officer", saw_court_lbl)
else
  check("detail renders cleanly", pcall(r.render, r, ctx))
end

print(string.format("ROTTK-1 C36 ruler header & court role badge tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
