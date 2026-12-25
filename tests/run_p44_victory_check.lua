-- tests/run_p44_victory_check.lua — P44 Victory / Defeat End-Game Suite (50th Suite)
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
local save = engine.save
local pers = engine.personality

local calls, texts = 0, 0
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

local function snap_traits(st)
  local s = {}
  for i, g in ipairs(st.generals) do
    s[i] = {}
    for _, ax in ipairs(pers.AXES) do s[i][ax] = g.traits[ax] end
  end
  return s
end

local function check_traits(st, snap)
  local mut = 0
  for i, g in ipairs(st.generals) do
    for _, ax in ipairs(pers.AXES) do
      if g.traits[ax] ~= snap[i][ax] then mut = mut + 1 end
    end
  end
  return mut
end

local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

-- 1. Victory condition (player owns all cities)
local ctx_v = input.new_ctx({ engine = engine, skip_start = true, seed = 4401, scenario = "s190" })
local snap_v = snap_traits(ctx_v.st)
for _, c in ipairs(ctx_v.st.cities) do
  c.faction_id = ctx_v.st.player_faction
end
engine.end_turn(ctx_v.st)
check("victory status triggered when player owns all cities",
  ctx_v.st.status == "victory", tostring(ctx_v.st.status))
check("victory winner equals player_faction",
  ctx_v.st.winner == ctx_v.st.player_faction, tostring(ctx_v.st.winner))

ctx_v.mode = "gameover"
calls, texts = 0, 0
local ok_rv, err_rv = pcall(function() r:render(ctx_v) end)
check("gameover victory screen renders cleanly", ok_rv == true and calls > 0 and texts > 0, tostring(err_rv))

local loaded_v, err_lv = save.loads(save.dumps(ctx_v.st))
check("victory save/load succeeds", loaded_v ~= nil, tostring(err_lv))
check("victory status & winner preserved across save/load",
  loaded_v.status == "victory" and loaded_v.winner == ctx_v.st.player_faction)
check("victory traits strictly read-only", check_traits(ctx_v.st, snap_v) == 0)

-- 2. Defeat condition (player owns 0 cities)
local ctx_d = input.new_ctx({ engine = engine, skip_start = true, seed = 4402, scenario = "s190" })
local snap_d = snap_traits(ctx_d.st)
local other_fid = nil
for _, f in ipairs(ctx_d.st.factions) do
  if f.id ~= ctx_d.st.player_faction then other_fid = f.id; break end
end
for _, c in ipairs(ctx_d.st.cities) do
  if c.faction_id == ctx_d.st.player_faction then
    c.faction_id = other_fid
  end
end
engine.end_turn(ctx_d.st)
check("defeat status triggered when player owns 0 cities",
  ctx_d.st.status == "defeat", tostring(ctx_d.st.status))

ctx_d.mode = "gameover"
calls, texts = 0, 0
local ok_rd, err_rd = pcall(function() r:render(ctx_d) end)
check("gameover defeat screen renders cleanly", ok_rd == true and calls > 0 and texts > 0, tostring(err_rd))

local loaded_d, err_ld = save.loads(save.dumps(ctx_d.st))
check("defeat save/load succeeds", loaded_d ~= nil, tostring(err_ld))
check("defeat status preserved across save/load", loaded_d.status == "defeat")
check("defeat traits strictly read-only", check_traits(ctx_d.st, snap_d) == 0)

print(string.format("ROTTK-1 P44 victory/defeat tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
