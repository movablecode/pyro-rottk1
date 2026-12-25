-- tests/run_p28_ideas_ui.lua — P28 Interactive EU4 Ideas Unlock in Policy UI tests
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
local ideas = engine.ideas
local pers = engine.personality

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

local ctx = input.new_ctx({ engine = engine, skip_start = true, seed = 2828 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

local snap = {}
for i, g in ipairs(ctx.st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

-- 1. Open policy view -> default section is "policies"
input.on_key(ctx, "P", {}, true)
check("P opens policy mode", ctx.mode == "policy")
check("default policy_section is policies", ctx.policy_section == "policies")

-- 2. Tab toggles to ideas section
input.on_key(ctx, "Tab", {}, true)
check("Tab switches policy_section to ideas", ctx.policy_section == "ideas")
check("Tab msg mentions 아이디어", ctx.msg:find("아이디어", 1, true) ~= nil, tostring(ctx.msg))

-- 3. Up/Down navigation with wrap across 6 ideas
local list = ideas.list(ctx.st, ctx.st.player_faction)
check("ideas list has 6 items", #list == 6)
ctx.idea_idx = 1
input.on_key(ctx, "ArrowUp", {}, true)
check("ArrowUp from 1 wraps to 6", ctx.idea_idx == 6, tostring(ctx.idea_idx))
input.on_key(ctx, "ArrowDown", {}, true)
check("ArrowDown from 6 wraps to 1", ctx.idea_idx == 1, tostring(ctx.idea_idx))
input.on_key(ctx, "j", {}, true)
check("j advances idea_idx to 2", ctx.idea_idx == 2, tostring(ctx.idea_idx))
input.on_key(ctx, "k", {}, true)
check("k returns idea_idx to 1", ctx.idea_idx == 1, tostring(ctx.idea_idx))

-- 4. Enter unlock when low gold fails cleanly
for _, c in ipairs(engine.state.faction_cities(ctx.st, ctx.st.player_faction)) do c.gold = 0 end
input.on_key(ctx, "Enter", {}, true)
check("Enter with 0 gold reports 개방 불가", ctx.msg:find("개방 불가", 1, true) ~= nil, tostring(ctx.msg))
check("idea 1 remains locked", ideas.list(ctx.st, ctx.st.player_faction)[1].unlocked == false)

-- 5. Render while locked shows cost & focus highlight & new footer
texts = {}
r:render(ctx)
check("render highlights focused 아이디어 section", saw("▶ 세력 아이디어"))
check("render shows idea cost (금300)", saw("금300"))
check("render shows concise [Tab]영역 footer", saw("[Tab]영역"))

-- 6. Enter unlock when gold sufficient unlocks idea 1 & updates render to [개방]
engine.state.faction_cities(ctx.st, ctx.st.player_faction)[1].gold = 1000
input.on_key(ctx, "Enter", {}, true)
check("Enter with sufficient gold unlocks idea 1", ideas.list(ctx.st, ctx.st.player_faction)[1].unlocked == true)
check("unlock msg reports 아이디어 개방", ctx.msg:find("아이디어 개방", 1, true) ~= nil, tostring(ctx.msg))

texts = {}
r:render(ctx)
check("render shows [개방] after unlock", saw("[개방]"))

-- 7. Tab toggles back to policies and Esc returns to map
input.on_key(ctx, "Tab", {}, true)
check("second Tab returns to policies", ctx.policy_section == "policies")
input.on_key(ctx, "Escape", {}, true)
check("Escape returns to map", ctx.mode == "map")

-- 8. Traits strictly immutable
local mutated = 0
for i, g in ipairs(ctx.st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only after P28 UI tests", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P28 ideas UI tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
