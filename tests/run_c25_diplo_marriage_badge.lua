-- tests/run_c25_diplo_marriage_badge.lua — C25 Diplo Screen Marriage Alliance Badge & Faction Legitimacy Column
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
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

local st = engine.new({ seed = 325, player_faction = "wei" })
diplomacy.init(st)
local m_list = marriage.candidates(st, "wei", { same_faction = true, gender = "M" })
local f_list = marriage.candidates(st, "wei", { other_factions = true, gender = "F" })
local paired_fac = nil
for _, gm in ipairs(m_list) do
  for _, gf in ipairs(f_list) do
    if marriage.can_marry(st, gm.id, gf.id) then
      diplomacy.add_relation(st, gm.faction_id, gf.faction_id, 10)
      local ok, rec = marriage.propose(st, gm.id, gf.id, { force = true, dowry = 300 })
      if ok and rec and rec.alliance_formed then
        paired_fac = gf.faction_id
        break
      end
    end
  end
  if paired_fac then break end
end
check("marriage alliance formed for diplo badge", paired_fac ~= nil)

st.faction_legitimacy = st.faction_legitimacy or {}
st.faction_legitimacy[paired_fac] = 42

local r = render.new({ game = mock_g, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = st
ctx.mode = "diplo_screen"
check("render diplo_screen succeeds", pcall(r.render, r, ctx))

local saw_hdr, saw_mar_badge, saw_leg = false, false, false
for _, s in ipairs(texts) do
  if s:find("명분", 1, true) then saw_hdr = true end
  if s == "혼인동맹" then saw_mar_badge = true end
  if s == "42" then saw_leg = true end
end
check("diplo header includes 명분 column", saw_hdr)
check("diplo screen shows 혼인동맹 badge", saw_mar_badge)
check("diplo screen displays rival legitimacy value 42", saw_leg)

print(string.format("ROTTK-1 C25 diplo marriage badge & legitimacy tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
