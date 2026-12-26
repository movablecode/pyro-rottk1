-- tests/run_c26_war_ck_tags.lua — C26 War Screen Rival Civil War, Marriage Alliance & Legitimacy Tags
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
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

local st = engine.new({ seed = 326, player_faction = "wei" })
diplomacy.init(st)
family.init(st)

-- Trigger civil war in shu
local shu = engine.state.get_faction(st, "shu")
local shu_ruler = shu and shu.ruler_id
local shu_claimant = nil
for _, g in ipairs(st.generals) do
  if g.alive ~= false and g.faction_id == "shu" and g.id ~= shu_ruler then
    shu_claimant = g.id; break
  end
end
check("found shu claimant", shu_claimant ~= nil)
local ok_cw = family.attempt_usurp(st, "shu", shu_claimant)
check("shu civil war started", ok_cw == true)

-- Form marriage alliance with wu (or any non-shu rival)
local m_list = marriage.candidates(st, "wei", { same_faction = true, gender = "M" })
local f_list = marriage.candidates(st, "wei", { other_factions = true, gender = "F" })
local mar_fac = nil
for _, gm in ipairs(m_list) do
  for _, gf in ipairs(f_list) do
    if gf.faction_id ~= "shu" and marriage.can_marry(st, gm.id, gf.id) then
      diplomacy.add_relation(st, gm.faction_id, gf.faction_id, 10)
      local ok, rec = marriage.propose(st, gm.id, gf.id, { force = true, dowry = 300 })
      if ok and rec and rec.alliance_formed then
        mar_fac = gf.faction_id
        break
      end
    end
  end
  if mar_fac then break end
end
check("marriage alliance formed with non-shu rival", mar_fac ~= nil)

local r = render.new({ game = mock_g, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = st
ctx.mode = "war_screen"
check("render war_screen succeeds", pcall(r.render, r, ctx))

local saw_hdr, saw_cw, saw_mar, saw_leg = false, false, false, false
for _, s in ipairs(texts) do
  if s:find("동향", 1, true) then saw_hdr = true end
  if s == "[내전!]" then saw_cw = true end
  if s == "[혼인동맹]" then saw_mar = true end
  if s:match("^명분 %d+$") then saw_leg = true end
end
check("war header includes 동향 column", saw_hdr)
check("war screen shows [내전!] tag for shu", saw_cw)
check("war screen shows [혼인동맹] tag", saw_mar)
check("war screen shows 명분 N for other rivals", saw_leg)

print(string.format("ROTTK-1 C26 war screen CK tags tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
