-- tests/run_c11_civil_war.lua — C11 Civil War Resolution Loop, Alert Pill & Banner tests
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
local family = require("engine.family")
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

local st = engine.new({ seed = 311, player_faction = "wei" })
local wei = engine.state.get_faction(st, "wei")
wei.ruler_id = "g011" -- 조조

-- 1. Usurpation creates active civil war with turns_left == 6
local ok_u, cw = family.attempt_usurp(st, "wei", "g012") -- 사마의
check("attempt_usurp creates active civil war", ok_u and cw and cw.active == true and cw.turns_left == 6)
check("active_civil_wars returns 1", #family.active_civil_wars(st, "wei") == 1)

-- 2. Alert pill & heirs tab banner render and click-route
local noop = function() end
local mock_g = {
  clear = noop, fill = noop, fill_rect = noop, rect = noop, line = noop,
  circle = noop, fill_circle = noop, clip = noop, sprite = noop, tiles = noop,
  text = function() return 10 end, text_width = function() return 10 end,
  alpha = noop, blend = noop, present = noop, key_mode = function() return false end,
  load_sprite = function() return nil, "mock" end, free_sprite = noop,
}
local r = render.new({ game = mock_g, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = st
ctx.mode = "map"
check("render map with civil war alert succeeds", pcall(r.render, r, ctx))
local cw_idx = nil
for i, al in ipairs(r._last_alerts or {}) do
  if al.id == "civil_war" then cw_idx = i; break end
end
check("civil_war alert pill rendered", cw_idx ~= nil)
if cw_idx then
  local ax = render.MAP_RECT.x + 4 + (cw_idx - 1) * 49 + 10
  local ay = render.MAP_RECT.y + 10
  input.on_mouse(ctx, ax, ay, "left", true, r)
  check("click civil_war alert opens family_screen heirs tab",
    ctx.mode == "family_screen" and ctx.family_tab == "heirs")
end
check("render heirs tab with active civil war banner succeeds", pcall(r.render, r, ctx))

-- 3. Auto-resolution after 6 ticks
local leg_before = st.faction_legitimacy.wei or 0
for _ = 1, 5 do family.tick_turn(st) end
check("civil war still active after 5 ticks", #family.active_civil_wars(st, "wei") == 1)
family.tick_turn(st)
check("civil war auto-resolved after 6 ticks", #family.active_civil_wars(st, "wei") == 0)
check("legitimacy recovered after resolution", (st.faction_legitimacy.wei or 0) > leg_before)

-- 4. Manual resolve_civil_war guard when none active
local ok_none, err_none = family.resolve_civil_war(st, "wei")
check("resolve_civil_war rejects when none active", not ok_none and err_none == "no_active_civil_war")

print(string.format("ROTTK-1 C11 civil war loop & alert tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
