-- tests/run_c43_final_soak_traits.lua — C43 Milestone #210: 10-Year CK Soak, Trait Immutability & Court-Role Guard
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
local family = require("engine.family")
local marriage = require("engine.marriage")
local ambition = require("engine.ambition")
local event_chains = require("engine.event_chains")
local diplomacy = require("engine.diplomacy")
local war = require("engine.war")
local assignments = require("engine.assignments")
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

local st = engine.new({ seed = 4343, player_faction = "wei" })
diplomacy.init(st)
family.init(st)
local axes = { "social", "daring", "cold", "principle", "dominance", "suspicion" }

-- Snapshot every officer's 6-axis traits at turn 0
local trait_snap = {}
local court_count = 0
for _, g in ipairs(st.generals) do
  if g.role == "court" then court_count = court_count + 1 end
  if type(g.traits) == "table" then
    local cp = {}
    for _, ax in ipairs(axes) do cp[ax] = g.traits[ax] end
    trait_snap[g.id] = cp
  end
end
check("roster has >= 678 officers & >= 150 court officers", #st.generals >= 678 and court_count >= 150,
  string.format("total=%d court=%d", #st.generals, court_count))

-- Run 120 turns (10 full years) exercising CK systems
local cat = event_chains.catalog()
local chains_done = 0
local ok_soak, err_soak = pcall(function()
  for t = 1, 120 do
    assignments.auto_assign_faction(st, st.player_faction)
    local act = event_chains.active(st)
    if #act == 0 and t % 8 == 1 then
      event_chains.start(st, cat[((t - 1) % #cat) + 1].id, { faction_id = st.player_faction })
    elseif #act > 0 then
      local _, cr = event_chains.choose(st, act[1].chain_id, 1)
      if cr and cr.completed then chains_done = chains_done + 1 end
    end
    if t == 12 then
      local mc = marriage.candidates(st, "wei", { same_faction = true, gender = "M" })
      local fc = marriage.candidates(st, "wei", { other_factions = true, gender = "F" })
      if mc[1] and fc[1] and marriage.can_marry(st, mc[1].id, fc[1].id) then
        marriage.propose(st, mc[1].id, fc[1].id, { force = true, dowry = 200 })
      end
    end
    if t == 24 then
      local wei = engine.state.get_faction(st, "wei")
      local cl = nil
      for _, g in ipairs(st.generals) do
        if g.alive ~= false and g.faction_id == "wei" and g.id ~= (wei and wei.ruler_id) then cl = g.id; break end
      end
      if cl then
        family.attempt_usurp(st, "wei", cl)
        ambition.reward(st, cl, 200)
      end
    end
    if t == 26 and #family.active_civil_wars(st, "wei") > 0 then
      family.pacify_civil_war(st, "wei", 500)
    end
    engine.turn.end_turn(st)
  end
end)
check("120-turn CK soak completed without error", ok_soak, err_soak)
check("event chains completed during soak", chains_done >= 1, tostring(chains_done))

-- Verify zero trait mutations across all 678 officers
local mutated = 0
for _, g in ipairs(st.generals) do
  local snap = trait_snap[g.id]
  if snap and type(g.traits) == "table" then
    for _, ax in ipairs(axes) do
      if g.traits[ax] ~= snap[ax] then mutated = mutated + 1 end
    end
  end
end
check("zero 6-axis trait mutations after 10 years", mutated == 0, tostring(mutated))

-- Verify no court officer is military-eligible
local court_mil = 0
for _, g in ipairs(st.generals) do
  if g.role == "court" and family.is_military_eligible(g) then court_mil = court_mil + 1 end
end
check("zero court officers became military-eligible", court_mil == 0, tostring(court_mil))

-- Verify save/load round-trip preserves CK stores
local blob = engine.save.dumps(st)
local loaded = engine.save.loads(blob)
check("save/load round-trip succeeds post-10-year soak", loaded ~= nil)
check("loaded state retains families & event_chains",
  loaded and type(loaded.families) == "table" and type(loaded.event_chains) == "table")

-- Verify key UI views still render cleanly on post-soak state
local noop = function() end
local mg = {
  clear = noop, fill = noop, fill_rect = noop, rect = noop, line = noop,
  circle = noop, fill_circle = noop, clip = noop, sprite = noop, tiles = noop,
  text = function() return 10 end, text_width = function() return 10 end,
  alpha = noop, blend = noop, present = noop, key_mode = function() return false end,
  load_sprite = function() return nil, "mock" end, free_sprite = noop,
}
local r = render.new({ game = mg, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = loaded
for _, m in ipairs({ "map", "hub", "family_screen", "diplo_screen", "war_screen", "detail", "relations", "bio", "log", "notif_feed", "help" }) do
  ctx.mode = m
  check("post-soak render " .. m, pcall(r.render, r, ctx))
end

print(string.format("ROTTK-1 C43 milestone #210 final soak & trait-immutability tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
