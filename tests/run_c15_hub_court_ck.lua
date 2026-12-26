-- tests/run_c15_hub_court_ck.lua — C15 Hub Court Tab Marriage Alliances & Civil War Status Tests
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
local marriage = require("engine.marriage")
local diplomacy = require("engine.diplomacy")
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

local st = engine.new({ seed = 315, player_faction = "wei" })
diplomacy.init(st)
family.init(st)
local wei = engine.state.get_faction(st, "wei")
wei.ruler_id = "g011"

-- Create an active marriage alliance
local m_list = marriage.candidates(st, "wei", { same_faction = true, gender = "M" })
local f_list = marriage.candidates(st, "wei", { other_factions = true, gender = "F" })
for _, gm in ipairs(m_list) do
  for _, gf in ipairs(f_list) do
    if marriage.can_marry(st, gm.id, gf.id) then
      diplomacy.add_relation(st, gm.faction_id, gf.faction_id, 10)
      marriage.propose(st, gm.id, gf.id, { force = true, dowry = 300 })
      break
    end
  end
  if #marriage.active_alliances(st, "wei") > 0 then break end
end
check("marriage alliance created", #marriage.active_alliances(st, "wei") >= 1)

-- Trigger active civil war
local ok_u = family.attempt_usurp(st, "wei", "g012")
check("civil war triggered", ok_u == true)

local r = render.new({ game = mock_g, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = st
ctx.mode = "hub"
ctx.hub_tab = "court"
check("render hub court tab succeeds", pcall(r.render, r, ctx))

local saw_ally, saw_cw, saw_t_hint = false, false, false
for _, s in ipairs(texts) do
  if s:find("동맹 1", 1, true) then saw_ally = true end
  if s:find("내전 진행 중", 1, true) then saw_cw = true end
  if s:find("[T] 가문", 1, true) then saw_t_hint = true end
end
check("hub court tab shows 동맹 1", saw_ally)
check("hub court tab shows 내전 진행 중", saw_cw)
check("hub court tab shows [T] 가문 hint", saw_t_hint)

print(string.format("ROTTK-1 C15 hub court CK status tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
