-- tests/run_p51_trait_ui.lua — P51 Trait Tag Visibility & Readability Suite (57th Suite)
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
    draws[#draws + 1] = { x = x, y = y, s = tostring(s), col = col }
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

local ctx = input.new_ctx({ engine = engine, skip_start = true, seed = 5151, scenario = "s190" })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

local snap = {}
for i, g in ipairs(ctx.st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

-- 1. City detail modal shows compact dominant trait tag per officer row
ctx.mode = "detail"
draws = {}
local ok_d, err_d = pcall(function() r:render(ctx) end)
check("detail modal renders cleanly", ok_d == true, tostring(err_d))

local trait_tags = 0
local valid_tags = { ["[사교]"]=true, ["[대담]"]=true, ["[냉철]"]=true, ["[원칙]"]=true, ["[지배]"]=true, ["[의심]"]=true }
for _, d in ipairs(draws) do
  if valid_tags[d.s] and d.x >= 470 and d.x <= 510 then
    trait_tags = trait_tags + 1
  end
end
check("detail modal renders right-aligned dominant trait tags", trait_tags >= 1, tostring(trait_tags))

-- 2. Policy view shows foreign_policy archetype cleanly
ctx.mode = "policy"
draws = {}
local ok_p, err_p = pcall(function() r:render(ctx) end)
check("policy view renders cleanly", ok_p == true, tostring(err_p))
check("policy view displays 외교성향 archetype", saw("외교성향:") ~= nil)

-- 3. Traits strictly read-only
local mutated = 0
for i, g in ipairs(ctx.st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only", mutated == 0, tostring(mutated))

print(string.format("[p51] detail_trait_tags=%d", trait_tags))
print(string.format("ROTTK-1 P51 trait UI tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
