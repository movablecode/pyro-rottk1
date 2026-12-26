-- tests/run_c37_hub_diplo_mil_fix.lua — C37 Hub Diplomacy CK Tags & Military War Exhaustion Fix
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
local war = require("engine.war")
local family = require("engine.family")
local marriage = require("engine.marriage")
local diplomacy = require("engine.diplomacy")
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

local st = engine.new({ seed = 337, player_faction = "wei" })
diplomacy.init(st)
family.init(st)

-- Add war exhaustion and check hub military tab shows real non-zero value
war.add_exhaustion(st, "wei", 4.5)

local r = render.new({ game = mock_g, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = st
ctx.mode = "hub"

texts = {}; ctx.hub_tab = "military"
check("render hub military tab succeeds", pcall(r.render, r, ctx))
local saw_we = false
for _, s in ipairs(texts) do
  if s:find("전쟁피로도: 4.5", 1, true) then saw_we = true; break end
end
check("hub military tab displays real war.exhaustion 4.5", saw_we)

-- Trigger civil war in shu & marriage alliance with another rival
local shu = engine.state.get_faction(st, "shu")
for _, g in ipairs(st.generals) do
  if g.alive ~= false and g.faction_id == "shu" and g.id ~= (shu and shu.ruler_id) then
    family.attempt_usurp(st, "shu", g.id); break
  end
end
local ml = marriage.candidates(st, "wei", { same_faction = true, gender = "M" })
local fl = marriage.candidates(st, "wei", { other_factions = true, gender = "F" })
local done_mar = false
for _, gm in ipairs(ml) do
  for _, gf in ipairs(fl) do
    if gf.faction_id ~= "shu" and marriage.can_marry(st, gm.id, gf.id) then
      diplomacy.add_relation(st, gm.faction_id, gf.faction_id, 10)
      local ok, rec = marriage.propose(st, gm.id, gf.id, { force = true, dowry = 300 })
      if ok and rec and rec.alliance_formed then done_mar = true; break end
    end
  end
  if done_mar then break end
end
check("marriage alliance formed", done_mar)

texts = {}; ctx.hub_tab = "diplomacy"
check("render hub diplomacy tab succeeds", pcall(r.render, r, ctx))
local saw_cw, saw_mar = false, false
for _, s in ipairs(texts) do
  if s:find("[내전!]", 1, true) then saw_cw = true end
  if s:find("[혼인동맹]", 1, true) then saw_mar = true end
end
check("hub diplomacy tab shows [내전!]", saw_cw)
check("hub diplomacy tab shows [혼인동맹]", saw_mar)

print(string.format("ROTTK-1 C37 hub diplo & military fix tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
