-- tests/run_p16_policy_ui.lua — P16 interactive policy & economy screen tests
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

local function is_valid_utf8(s)
  if type(s) ~= "string" then return false end
  local i, len = 1, #s
  while i <= len do
    local b = s:byte(i)
    if b < 0x80 then i = i + 1
    elseif b >= 0xC2 and b <= 0xDF then
      local b2 = s:byte(i + 1)
      if not b2 or b2 < 0x80 or b2 > 0xBF then return false end
      i = i + 2
    elseif b >= 0xE0 and b <= 0xEF then
      local b2, b3 = s:byte(i + 1), s:byte(i + 2)
      if not b2 or not b3 or b2 < 0x80 or b2 > 0xBF or b3 < 0x80 or b3 > 0xBF then return false end
      i = i + 3
    elseif b >= 0xF0 and b <= 0xF4 then
      local b2, b3, b4 = s:byte(i + 1), s:byte(i + 2), s:byte(i + 3)
      if not b2 or not b3 or not b4 or b2 < 0x80 or b2 > 0xBF or b3 < 0x80 or b3 > 0xBF or b4 < 0x80 or b4 > 0xBF then return false end
      i = i + 4
    else return false end
  end
  return true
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
    assert(is_valid_utf8(tostring(s)), "invalid utf-8: " .. tostring(s))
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

local ctx = input.new_ctx({ engine = engine, skip_start = true, seed = 1616 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

local snap = {}
for i, g in ipairs(ctx.st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

-- 1. P opens policy mode
input.on_key(ctx, "p", {}, true)
check("p opens policy mode", ctx.mode == "policy" and ctx.policy_idx == 1)

-- 2. Render policy view shows EU4 stability & Victoria city economy
texts = {}
r:render(ctx)
check("policy view renders stability", saw("안정도"))
check("policy view renders economy section", saw("지방 경제 현황"))
check("policy view renders market prices", saw("시장 시세"))

-- 3. Up/Down wrap navigation
input.on_key(ctx, "ArrowUp", {}, true)
check("ArrowUp wraps policy_idx to end", ctx.policy_idx > 1, tostring(ctx.policy_idx))
input.on_key(ctx, "ArrowDown", {}, true)
check("ArrowDown wraps back to 1", ctx.policy_idx == 1, tostring(ctx.policy_idx))

-- 4. Enter enacts policy #1 (legalism)
input.on_key(ctx, "Enter", {}, true)
check("Enter adopted first policy", #engine.policies.get_policies(ctx.st, ctx.st.player_faction) == 1)
check("Enter set ok status msg", ctx.msg_kind == "ok", tostring(ctx.msg))

-- 5. Escape returns to map
input.on_key(ctx, "Escape", {}, true)
check("Escape returns to map", ctx.mode == "map")

-- 6. Render policy view safely when policies/economy tables are nil
local r_bare = render.new({ game = mock_game, engine = {}, asset_root = "." })
local bare_ctx = { mode = "policy", st = { player_faction = "shu", cities = { { id = "c01", name = "성도", faction_id = "shu" } } }, policy_idx = 1 }
r_bare:render(bare_ctx)
check("policy view renders cleanly with bare engine/state", true)

-- 7. Bio view displays latest encounter_log entry
ctx.st.encounter_log = {
  { year = 190, month = 3, actor_id = "g001", peer_id = "g002", title = "도원의 재회" },
}
texts = {}
ctx.mode = "bio"
ctx.bio_idx = 1
r:render(ctx)
check("bio view shows encounter_log title", saw("도원의 재회"))

-- 8. Traits strictly read-only
local mutated = 0
for i, g in ipairs(ctx.st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P16 policy UI tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
