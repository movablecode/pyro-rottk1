-- tests/run_c16_pacify_and_clan_summary.lua — C16 Manual Civil War Pacification & Clan Summary Tests
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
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

local st = engine.new({ seed = 316, player_faction = "wei" })
local wei = engine.state.get_faction(st, "wei")
wei.ruler_id = "g011"
-- Ensure at least one wei city has plenty of gold
for _, c in ipairs(st.cities) do
  if c.faction_id == "wei" then c.gold = 3000; break end
end

-- 1. clan_summary baseline
local cs0 = family.clan_summary(st, "wei")
check("clan_summary counts members == military + court",
  cs0.members > 0 and cs0.members == (cs0.military + cs0.court),
  string.format("%d != %d + %d", cs0.members, cs0.military, cs0.court))
check("clan_summary civil_wars == 0 initially", cs0.civil_wars == 0)

-- 2. Trigger civil war & check banner hit + click pacify
local ok_u = family.attempt_usurp(st, "wei", "g012")
check("civil war triggered", ok_u == true)
local cs1 = family.clan_summary(st, "wei")
check("clan_summary civil_wars == 1", cs1.civil_wars == 1)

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
local r = render.new({ game = mock_g, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = st
ctx.mode = "family_screen"
ctx.family_tab = "heirs"
ctx.mouse_x = 120
ctx.mouse_y = 44 + 80
check("render heirs tab with pacify banner succeeds", pcall(r.render, r, ctx))

local saw_pacify = false
for _, s in ipairs(texts) do
  if s:find("평정 500G", 1, true) then saw_pacify = true; break end
end
check("heirs tab banner shows 평정 500G", saw_pacify)

local kind = r:hit_family_screen(ctx, 120, 44 + 80)
check("hit_family_screen returns pacify", kind == "pacify", tostring(kind))

local gold_before = 0
for _, c in ipairs(st.cities) do if c.faction_id == "wei" then gold_before = gold_before + (c.gold or 0) end end
local leg_before = st.faction_legitimacy.wei or 0

input.on_mouse(ctx, 120, 44 + 80, "left", true, r)
check("civil war pacified by banner click", #family.active_civil_wars(st, "wei") == 0)
local gold_after = 0
for _, c in ipairs(st.cities) do if c.faction_id == "wei" then gold_after = gold_after + (c.gold or 0) end end
check("500G deducted for pacification", gold_before - gold_after == 500, tostring(gold_before - gold_after))
check("legitimacy recovered after pacification", (st.faction_legitimacy.wei or 0) > leg_before)

-- 3. Pacify when none active rejects cleanly without spending gold
local ok_p2, err_p2 = family.pacify_civil_war(st, "wei", 500)
check("pacify rejects when no active civil war", not ok_p2 and err_p2 == "no_active_civil_war")

print(string.format("ROTTK-1 C16 pacify & clan summary tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
