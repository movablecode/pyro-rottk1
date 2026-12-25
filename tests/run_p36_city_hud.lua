-- tests/run_p36_city_hud.lua — P36 Legitimacy & Ideas Count Badge in City Detail Panel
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
local pers = require("engine.personality")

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
    assert(x >= 0 and x < 640 and y >= 0 and y < 480, "out of bounds: " .. x .. "," .. y)
    texts[#texts + 1] = tostring(s)
    return #tostring(s) * 8
  end,
  text_width = function(s) return #tostring(s) * 8 end,
}

local function saw(sub)
  for _, t in ipairs(texts) do
    if t:find(sub, 1, true) then return true end
  end
  return false
end

local ctx = input.new_ctx({ engine = engine, skip_start = true, seed = 3636 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

local snap = {}
for i, g in ipairs(ctx.st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

input.on_key(ctx, "Enter", {}, true)
check("Enter opens city detail modal", ctx.mode == "detail")

-- 1. Active imperial & ideas badge
engine.imperial.init(ctx.st)
engine.imperial.adjust_legitimacy(ctx.st, ctx.st.player_faction, 10, "test")
engine.ideas.init(ctx.st)
local pc = engine.state.faction_cities(ctx.st, ctx.st.player_faction)[1]
pc.gold = 2000
engine.ideas.unlock(ctx.st, ctx.st.player_faction, "agri_reform")
engine.ideas.unlock(ctx.st, ctx.st.player_faction, "martial_drill")
local exp_leg = engine.imperial.get_legitimacy(ctx.st, ctx.st.player_faction)

texts = {}
r:render(ctx)
check("renders 정통 badge with live legitimacy", saw("정통 " .. tostring(exp_leg)), tostring(exp_leg))
check("renders 아이디어 2/6 badge", saw("아이디어 2/6"))

-- 2. Nil imperial / ideas degrade gracefully without error
local saved_imp, saved_id = engine.imperial, engine.ideas
engine.imperial = nil
engine.ideas = nil
texts = {}
local ok_nil, err_nil = pcall(function() r:render(ctx) end)
engine.imperial, engine.ideas = saved_imp, saved_id
check("renders cleanly when imperial & ideas are nil", ok_nil == true, tostring(err_nil))
check("omits 정통 when imperial is nil", not saw("정통 "))
check("omits 아이디어 when ideas is nil", not saw("아이디어 "))

-- 3. Traits strictly immutable
local mutated = 0
for i, g in ipairs(ctx.st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P36 city HUD badge tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
