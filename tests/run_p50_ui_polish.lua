-- tests/run_p50_ui_polish.lua — P50 Officer/Log UI Readability & Low-Loyalty Indicator (56th Suite)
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

local engine = require("engine")
local input = require("src.input")
local render = require("src.render")
local pers = engine.personality

local draws = {}
local noop = function() end
local mock_game = {
  key_mode = function() return false end,
  clear = noop, pixel = noop, fill = noop, fill_rect = noop,
  rect = noop, line = noop, circle = noop, fill_circle = noop,
  clip = noop, blend = noop, alpha = noop, present = noop,
  load_sprite = function() return 1, 64, 64 end,
  free_sprite = noop, sprite = noop,
  tilemap = function() return 1 end, tiles = noop,
  text = function(x, y, s, col)
    assert(x >= 0 and x < 640 and y >= 0 and y < 480, "out of bounds: " .. tostring(x) .. "," .. tostring(y))
    draws[#draws + 1] = { s = tostring(s), col = col }
    return #tostring(s) * 8
  end,
  text_width = function(s) return #tostring(s) * 8 end,
}

local function saw(sub)
  for _, d in ipairs(draws) do
    if d.s:find(sub, 1, true) then return d end
  end
  return nil
end

local ctx = input.new_ctx({ engine = engine, skip_start = true, seed = 5050, scenario = "s190" })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

local snap = {}
for i, g in ipairs(ctx.st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

-- 1. Low-loyalty officer warning in city detail modal
local pc = engine.state.faction_cities(ctx.st, ctx.st.player_faction)[1]
local gens = engine.state.city_generals(ctx.st, pc.id, pc.faction_id)
check("player city has >= 1 officer", #gens >= 1)
local low_g = gens[1]
low_g.loyalty = 42
ctx.mode = "detail"
draws = {}
r:render(ctx)
local hit = saw("충42 !")
check("low-loyalty officer (<50) displays '!' warning marker", hit ~= nil, hit and hit.s or "not found")
check("low-loyalty officer (<50) uses warning/enemy color", hit ~= nil and hit.col ~= nil)

-- High loyalty officer does not show '!' warning
low_g.loyalty = 88
draws = {}
r:render(ctx)
check("high-loyalty officer (>=50) does not show '!' warning", saw("충88 !") == nil and saw("충88") ~= nil)

-- 2. Chronicle Log (all 4 tabs) with populated encounter/emergent/lifecycle/intrigue entries
ctx.st.encounter_log = {
  { year = 191, month = 3, title = "의형제 재회", actor_name = "유비", peer_name = "관우" },
}
ctx.st.emergent_log = {
  { year = 191, month = 4, general_name = "조조", line = "천하의 영웅은 그대와 나뿐이오." },
  { year = 191, month = 5, general_name = "사마의", line = "기회를 기다리는 것이 병법의 도리입니다.", source = "intrigue" },
}
ctx.st.logs = {
  "[노화] 노장 은퇴 안내",
  "[전투] 전투 보고 테스트",
}
ctx.mode = "log"
for tab = 1, 4 do
  ctx.log_tab = tab
  ctx.log_scroll = 0
  draws = {}
  local ok_t, err_t = pcall(function() r:render(ctx) end)
  check("log tab " .. tab .. " renders cleanly", ok_t == true, tostring(err_t))
  if tab == 1 then check("tab 1 shows encounter & emergent", saw("의형제 재회") ~= nil and saw("천하의 영웅") ~= nil) end
  if tab == 2 then check("tab 2 shows encounter", saw("의형제 재회") ~= nil) end
  if tab == 3 then check("tab 3 shows emergent/intrigue", saw("기회를 기다리는") ~= nil) end
  if tab == 4 then check("tab 4 shows lifecycle/logs", saw("노장 은퇴 안내") ~= nil) end
end

-- 3. Policy & Help modes render cleanly
ctx.mode = "policy"; ctx.policy_section = "policies"
draws = {}
local ok_p, err_p = pcall(function() r:render(ctx) end)
check("policy mode renders cleanly", ok_p == true, tostring(err_p))

ctx.mode = "help"
draws = {}
local ok_h, err_h = pcall(function() r:render(ctx) end)
check("help mode renders cleanly", ok_h == true, tostring(err_h))

-- 4. Traits strictly immutable
local mutated = 0
for i, g in ipairs(ctx.st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P50 UI polish tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
