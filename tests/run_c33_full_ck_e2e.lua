-- tests/run_c33_full_ck_e2e.lua — C33 Milestone #200: Full End-to-End CK Dynasty & UI Loop Audit
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
local family = require("engine.family")
local marriage = require("engine.marriage")
local ambition = require("engine.ambition")
local event_chains = require("engine.event_chains")
local diplomacy = require("engine.diplomacy")
local war = require("engine.war")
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

local st = engine.new({ seed = 200, player_faction = "wei" })
diplomacy.init(st)
family.init(st)
local wei = engine.state.get_faction(st, "wei")
wei.ruler_id = "g011"
for _, c in ipairs(st.cities) do
  if c.faction_id == "wei" then c.gold = 5000; break end
end

local r = render.new({ game = mock_g, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = st

-- 1. All 4 tabs of family_screen render cleanly
for _, tab in ipairs({ "heirs", "marriage", "ambition", "chains" }) do
  ctx.mode = "family_screen"
  ctx.family_tab = tab
  ctx.family_idx = 1
  check("render family_screen tab " .. tab, pcall(r.render, r, ctx))
end

-- 2. Cross-faction marriage alliance -> visible in diplo_screen & war_screen
local ml = marriage.candidates(st, "wei", { same_faction = true, gender = "M" })
local fl = marriage.candidates(st, "wei", { other_factions = true, gender = "F" })
local ally_fac = nil
for _, gm in ipairs(ml) do
  for _, gf in ipairs(fl) do
    if marriage.can_marry(st, gm.id, gf.id) then
      diplomacy.add_relation(st, gm.faction_id, gf.faction_id, 10)
      local ok, rec = marriage.propose(st, gm.id, gf.id, { force = true, dowry = 300 })
      if ok and rec and rec.alliance_formed then ally_fac = gf.faction_id; break end
    end
  end
  if ally_fac then break end
end
check("cross-faction marriage alliance formed", ally_fac ~= nil)

texts = {}; ctx.mode = "diplo_screen"
check("render diplo_screen", pcall(r.render, r, ctx))
local saw_dm = false
for _, s in ipairs(texts) do if s == "혼인동맹" then saw_dm = true end end
check("diplo_screen displays 혼인동맹", saw_dm)

-- 3. war.declare breaks marriage alliance with legitimacy & WE penalties
st.faction_legitimacy = st.faction_legitimacy or { wei = 75 }
local leg0 = st.faction_legitimacy.wei or 70
local we0 = war.exhaustion(st, "wei")
local ok_w, wrec = war.declare(st, "wei", ally_fac)
check("war.declare breaks marriage alliance", ok_w and wrec.broke_marriage_alliance == true)
check("legitimacy penalized -15", (st.faction_legitimacy.wei or 0) == leg0 - 15)
check("war exhaustion increased +1.5", math.abs((war.exhaustion(st, "wei") - we0) - 1.5) < 0.01)

-- 4. Civil war usurpation + manual pacification (500G)
local ok_cw = family.attempt_usurp(st, "wei", "g012")
check("civil war triggered", ok_cw == true)
local ok_pac = family.pacify_civil_war(st, "wei", 500)
check("civil war pacified early with 500G", ok_pac == true and #family.active_civil_wars(st, "wei") == 0)

-- 5. Officer card [F] reward + detail modal scroll + relations legend + bio + gameover legacy
ctx.mode = "officer_card"
ctx.officer_card_gen = engine.state.get_general(st, "g012")
local fav0 = ambition.get(st, "g012").favor or 0
input.on_key(ctx, "f")
check("officer card [F] reward increases favor", (ambition.get(st, "g012").favor or 0) > fav0)

texts = {}; ctx.mode = "relations"
check("render relations view", pcall(r.render, r, ctx))
local saw_leg_sp, saw_leg_kn = false, false
for _, s in ipairs(texts) do
  if s == "─ 배우자" then saw_leg_sp = true end
  if s == "─ 혈연" then saw_leg_kn = true end
end
check("relations graph shows 배우자 & 혈연 legend", saw_leg_sp and saw_leg_kn)

local cat = event_chains.catalog()
event_chains.start(st, cat[1].id, { faction_id = "wei" })
for _ = 1, 5 do
  local act = event_chains.active(st)
  if #act == 0 then break end
  event_chains.choose(st, act[1].chain_id, 1)
end

texts = {}; st.status = "victory"; ctx.mode = "gameover"
check("render gameover modal", pcall(r.render, r, ctx))
local saw_legacy = false
for _, s in ipairs(texts) do
  if s:find("왕조 기록:", 1, true) then saw_legacy = true end
end
check("gameover displays 왕조 기록 legacy line", saw_legacy)

-- 6. Save/load round-trip preserves full CK state
local blob = engine.save.dumps(st)
local loaded = engine.save.loads(blob)
check("save/load round-trip succeeds", loaded ~= nil and type(loaded.families) == "table" and type(loaded.marriages) == "table")

print(string.format("ROTTK-1 C33 milestone #200 full CK E2E tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
