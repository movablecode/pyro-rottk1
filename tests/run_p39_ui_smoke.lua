-- tests/run_p39_ui_smoke.lua — P39 Full All-Mode UI Render Smoke Test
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

local calls = 0
local texts = 0
local noop = function() calls = calls + 1 end
local mock_game = {
  key_mode = function() return false end,
  clear = noop, pixel = noop, fill = noop, fill_rect = noop,
  rect = noop, line = noop, circle = noop, fill_circle = noop,
  clip = noop, blend = noop, alpha = noop, present = noop,
  load_sprite = function() return 1, 64, 64 end,
  free_sprite = noop, sprite = noop,
  tilemap = function() return 1 end, tiles = noop,
  text = function(x, y, s)
    assert(x >= 0 and x < 640 and y >= 0 and y < 480, "out of bounds: " .. tostring(x) .. "," .. tostring(y))
    calls = calls + 1
    texts = texts + 1
    return #tostring(s) * 8
  end,
  text_width = function(s) return #tostring(s) * 8 end,
}

local ctx = input.new_ctx({ engine = engine, skip_start = true, seed = 3939 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

-- Populate rich live game state across 12 turns
for _ = 1, 12 do
  if ctx.st.status ~= "playing" then break end
  engine.end_turn(ctx.st)
end
engine.imperial.init(ctx.st)
engine.ideas.init(ctx.st)
local pc = engine.state.faction_cities(ctx.st, ctx.st.player_faction)[1]
if pc then
  pc.gold = math.max(pc.gold or 0, 2000)
  pcall(engine.ideas.unlock, ctx.st, ctx.st.player_faction, "agri_reform")
end

local snap = {}
for i, g in ipairs(ctx.st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

local function smoke(label, setup_fn)
  if setup_fn then setup_fn() end
  calls, texts = 0, 0
  local ok, err = pcall(function() r:render(ctx) end)
  check(label .. " renders cleanly", ok == true, tostring(err))
  check(label .. " draws non-zero calls & text", calls > 0 and texts > 0,
    string.format("calls=%d texts=%d", calls, texts))
  print(string.format("  [mode %-18s] calls=%3d texts=%3d", label, calls, texts))
end

smoke("start", function() ctx.mode = "start"; ctx.start_step = "menu" end)
smoke("map", function() ctx.mode = "map" end)
smoke("detail", function() ctx.mode = "detail" end)
smoke("attack_select", function() ctx.mode = "attack_select"; ctx.target_idx = 1 end)

-- Open a real tactical battle if possible
smoke("battle", function()
  local pcs = input.player_cities(ctx)
  for i = 1, #pcs do
    ctx.sel = i
    if #input.attack_targets(ctx) > 0 then break end
  end
  local cur = input.cur_city(ctx)
  local tgts = input.attack_targets(ctx)
  if cur and tgts[1] then
    cur.troops = math.max(cur.troops or 0, 5000)
    cur.acted = false
    local ok, b = engine.tactics.start(ctx.st, cur.id, tgts[1].id, 2500)
    if ok and b then
      ctx.battle = b
      ctx.battle_unit = engine.tactics.side_units(b, "attacker")[1].id
    end
  end
  ctx.mode = "battle"
end)
if ctx.battle then
  ctx.battle.over = true
  ctx.battle.winner = "defender"
  pcall(engine.tactics.finish, ctx.st, ctx.battle)
  ctx.battle = nil
  ctx.st.battle = nil
end

smoke("dialogue", function()
  ctx.st.active_dialogue = ctx.st.active_dialogue or {
    title = "테스트 담판",
    speaker = { name = "유비", side = "left" },
    listener = { name = "제갈량", side = "right" },
    lines = { { speaker = "유비", side = "left", text = "선생의 뜻을 듣고 싶소." } },
    index = 1,
  }
  ctx.mode = "dialogue"
end)

smoke("relations", function() ctx.mode = "relations"; ctx.rel_idx = 1 end)
smoke("bio", function() ctx.mode = "bio"; ctx.bio_idx = 1 end)
smoke("policy:policies", function() ctx.mode = "policy"; ctx.policy_section = "policies"; ctx.policy_idx = 1 end)
smoke("policy:ideas", function() ctx.mode = "policy"; ctx.policy_section = "ideas"; ctx.idea_idx = 1 end)

for tab = 1, 4 do
  smoke("log:tab" .. tab, function() ctx.mode = "log"; ctx.log_tab = tab; ctx.log_scroll = 0 end)
end

smoke("help", function() ctx.mode = "help" end)
smoke("gameover:victory", function() ctx.mode = "gameover"; ctx.st.status = "victory" end)
smoke("gameover:defeat", function() ctx.mode = "gameover"; ctx.st.status = "defeat" end)

-- Strict read-only trait immutability
local mutated = 0
for i, g in ipairs(ctx.st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only across all UI renders", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P39 all-mode UI smoke tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
