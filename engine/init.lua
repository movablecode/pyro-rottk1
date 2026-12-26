-- engine/init.lua — Public facade for ROTTK-1 pure Lua engine

local rng = require("engine.rng")
local state = require("engine.state")
local commands = require("engine.commands")
local battle = require("engine.battle")
local ai = require("engine.ai")
local turn = require("engine.turn")
local tactics = require("engine.tactics")
local diplomacy = require("engine.diplomacy")
local personnel = require("engine.personnel")
local events = require("engine.events")
local ai_policy = require("engine.ai_policy")
local domain = require("engine.domain")
local ai_tactics = require("engine.ai_tactics")
local save = require("engine.save")
local officers = require("engine.officers")
local growth = require("engine.growth")
local bonds = require("engine.bonds")
local trade = require("engine.trade")
local ok_sc, scenarios = pcall(require, "data.scenarios")
local ok_pers, personality = pcall(require, "engine.personality")
local ok_tr, traits = pcall(require, "data.traits")
local ok_dlg, dialogue = pcall(require, "engine.dialogue")
local ok_dlgs, dialogues = pcall(require, "data.dialogues")
local ok_nov, novel_events = pcall(require, "engine.novel_events")
local ok_novd, novel_data = pcall(require, "data.novel_events")
local ok_asg, assign = pcall(require, "engine.assign")
local ok_asgs, assignments = pcall(require, "engine.assignments")
local ok_dml, domestic_lines = pcall(require, "data.domestic_lines")
local ok_int, intrigue = pcall(require, "engine.intrigue")
local ok_pol, policies = pcall(require, "engine.policies")
local ok_pold, policy_data = pcall(require, "data.policies")
local ok_pol2, policy = pcall(require, "engine.policy")
local ok_eco, economy = pcall(require, "engine.economy")
local ok_gds, goods = pcall(require, "data.goods")
local ok_emg, emergent = pcall(require, "engine.emergent")
local ok_emgl, emergent_lines = pcall(require, "data.emergent_lines")
local ok_lc, lifecycle = pcall(require, "engine.lifecycle")
local ok_dh, dialogue_hooks = pcall(require, "engine.dialogue_hooks")
local ok_dhd, dialogue_hook_data = pcall(require, "data.dialogue_hooks")
local ok_enc, encounters = pcall(require, "engine.encounters")
local ok_encd, encounter_lines = pcall(require, "data.encounter_lines")
local ok_eq, event_queue = pcall(require, "engine.event_queue")
local ok_imp, imperial = pcall(require, "engine.imperial")
local ok_fp, foreign_policy = pcall(require, "engine.foreign_policy")
local ok_id, ideas = pcall(require, "engine.ideas")
local ok_est, estates = pcall(require, "engine.estates")
local ok_war, war = pcall(require, "engine.war")
local ok_coal, coalition = pcall(require, "engine.coalition")
local ok_mis, missions = pcall(require, "engine.missions")
local ok_sg, siege = pcall(require, "engine.siege")
local ok_inst, institutions = pcall(require, "engine.institutions")
local ok_fam, family = pcall(require, "engine.family")
local ok_mar, marriage = pcall(require, "engine.marriage")
local ok_amb, ambition = pcall(require, "engine.ambition")
local ok_ec, event_chains = pcall(require, "engine.event_chains")

local M = {
  version = "0.1.0",
  rng = rng,
  state = state,
  commands = commands,
  battle = battle,
  ai = ai,
  turn = turn,
  tactics = tactics,
  diplomacy = diplomacy,
  personnel = personnel,
  events = events,
  ai_policy = ai_policy,
  domain = domain,
  ai_tactics = ai_tactics,
  save = save,
  officers = officers,
  growth = growth,
  bonds = bonds,
  trade = trade,
  scenarios = (ok_sc and type(scenarios) == "table") and scenarios or {},
  personality = (ok_pers and type(personality) == "table") and personality or nil,
  traits = (ok_tr and type(traits) == "table") and traits or nil,
  dialogue = (ok_dlg and type(dialogue) == "table") and dialogue or nil,
  dialogues = (ok_dlgs and type(dialogues) == "table") and dialogues or {},
  novel_events = (ok_nov and type(novel_events) == "table") and novel_events or nil,
  novel_data = (ok_novd and type(novel_data) == "table") and novel_data or {},
  assign = (ok_asg and type(assign) == "table") and assign or nil,
  assignments = (ok_asgs and type(assignments) == "table") and assignments or nil,
  domestic_lines = (ok_dml and type(domestic_lines) == "table") and domestic_lines or nil,
  intrigue = (ok_int and type(intrigue) == "table") and intrigue or nil,
  policies = (ok_pol and type(policies) == "table") and policies or nil,
  policy_data = (ok_pold and type(policy_data) == "table") and policy_data or nil,
  policy = (ok_pol2 and type(policy) == "table") and policy or nil,
  economy = (ok_eco and type(economy) == "table") and economy or nil,
  goods = (ok_gds and type(goods) == "table") and goods or nil,
  emergent = (ok_emg and type(emergent) == "table") and emergent or nil,
  emergent_lines = (ok_emgl and type(emergent_lines) == "table") and emergent_lines or nil,
  lifecycle = (ok_lc and type(lifecycle) == "table") and lifecycle or nil,
  dialogue_hooks = (ok_dh and type(dialogue_hooks) == "table") and dialogue_hooks or nil,
  dialogue_hook_data = (ok_dhd and type(dialogue_hook_data) == "table") and dialogue_hook_data or nil,
  encounters = (ok_enc and type(encounters) == "table") and encounters or nil,
  encounter_lines = (ok_encd and type(encounter_lines) == "table") and encounter_lines or nil,
  event_queue = (ok_eq and type(event_queue) == "table") and event_queue or nil,
  imperial = (ok_imp and type(imperial) == "table") and imperial or nil,
  foreign_policy = (ok_fp and type(foreign_policy) == "table") and foreign_policy or nil,
  ideas = (ok_id and type(ideas) == "table") and ideas or nil,
  estates = (ok_est and type(estates) == "table") and estates or nil,
  war = (ok_war and type(war) == "table") and war or nil,
  coalition = (ok_coal and type(coalition) == "table") and coalition or nil,
  missions = (ok_mis and type(missions) == "table") and missions or nil,
  siege = (ok_sg and type(siege) == "table") and siege or nil,
  institutions = (ok_inst and type(institutions) == "table") and institutions or nil,
  family = (ok_fam and type(family) == "table") and family or nil,
  marriage = (ok_mar and type(marriage) == "table") and marriage or nil,
  ambition = (ok_amb and type(ambition) == "table") and ambition or nil,
  event_chains = (ok_ec and type(event_chains) == "table") and event_chains or nil,
}

function M.new(opts)
  return state.new(opts)
end

function M.command(st, cmd_name, city_id, general_id, amount)
  if cmd_name == "develop" then
    return commands.develop(st, city_id, general_id)
  elseif cmd_name == "commerce" then
    return commands.commerce(st, city_id, general_id)
  elseif cmd_name == "agri" then
    return commands.agri(st, city_id, general_id)
  elseif cmd_name == "fortify" then
    return commands.fortify(st, city_id, general_id)
  elseif cmd_name == "recruit" then
    return commands.recruit(st, city_id, general_id, amount)
  end
  return false, "알 수 없는 명령입니다: " .. tostring(cmd_name)
end

function M.attack(st, from_id, to_id, troops, general_id, opts)
  return battle.attack(st, from_id, to_id, troops, general_id, opts)
end

function M.end_turn(st)
  return turn.end_turn(st)
end

function M.summary(st)
  local cities = state.faction_cities(st, st.player_faction)
  local total_troops, total_gold, total_food = 0, 0, 0
  for _, c in ipairs(cities) do
    total_troops = total_troops + c.troops
    total_gold = total_gold + c.gold
    total_food = total_food + c.food
  end
  local pf = state.get_faction(st, st.player_faction)
  return {
    year = st.year,
    month = st.month,
    turn_count = st.turn_count,
    status = st.status,
    winner = st.winner,
    player_faction = st.player_faction,
    player_name = pf and pf.name or tostring(st.player_faction),
    cities = #cities,
    troops = total_troops,
    gold = total_gold,
    food = total_food,
    alive_factions = #state.alive_factions(st),
  }
end

return M
