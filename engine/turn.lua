-- engine/turn.lua — Monthly economy settlement, AI execution, win/loss check

local state = require("engine.state")
local ai = require("engine.ai")

local M = {}

local function settle_city(st, city)
  if not city.faction_id then
    city.acted = false
    return
  end

  -- Monthly gold income: commerce + population factor
  local gold_in = math.floor(city.commerce * 5 + (city.pop / 160))
  -- Monthly food harvest: agri factor (higher in autumn months 9..10).
  -- M8 balance: harvest scales with population as well, so a large city
  -- can feed its garrison; upkeep stays proportional but a bit gentler.
  local season_mult = 1.0
  if st.month == 9 or st.month == 10 then season_mult = 1.35
  elseif st.month == 12 or st.month == 1 or st.month == 2 then season_mult = 0.85 end
  local food_in = math.floor((city.agri * 13 + city.pop / 90) * season_mult)
  -- Monthly troop upkeep
  local food_cost = math.floor(city.troops * 0.06)
  local gold_cost = math.floor(city.troops * 0.02)

  city.gold = math.max(0, city.gold + gold_in - gold_cost)
  city.food = city.food + food_in - food_cost

  -- Desertion if food runs out
  if city.food < 0 then
    local deficit = -city.food
    local desert = math.min(math.floor(city.troops * 0.15), math.max(50, math.floor(deficit * 0.4)))
    city.food = 0
    city.troops = math.max(0, city.troops - desert)
    if desert > 0 and city.faction_id == st.player_faction then
      state.log(st, string.format("%s: 식량 부족으로 병사 %d명이 이탈했습니다.", city.name, desert))
    end
  end

  -- Gentle population growth when well-fed
  if city.food > 500 then
    city.pop = city.pop + math.floor(100 + city.dev * 3)
  end

  city.acted = false
end

local function check_end_condition(st)
  local alive = state.alive_factions(st)
  local player_cities = state.faction_cities(st, st.player_faction)

  if #player_cities == 0 then
    st.status = "defeat"
    st.winner = alive[1] and alive[1].id or nil
    state.log(st, "모든 도시를 잃었습니다. 패배!")
    return true
  end

  if #alive == 1 and alive[1].id == st.player_faction then
    st.status = "victory"
    st.winner = st.player_faction
    state.log(st, "천하를 통일했습니다! 승리!")
    return true
  end

  if st.turn_count >= st.max_turns then
    -- M26: score-based tie-breaker: cities*100 + troops/100 + gold/1000
    local best_f, best_score = nil, -1
    for _, f in ipairs(alive) do
      local score = 0
      for _, c in ipairs(state.faction_cities(st, f.id)) do
        score = score + 100 + math.floor(c.troops / 100) + math.floor(c.gold / 1000)
      end
      if score > best_score then best_f, best_score = f, score end
    end
    st.winner = best_f and best_f.id or nil
    st.final_score = best_score
    st.status = (st.winner == st.player_faction) and "victory" or "defeat"
    state.log(st, string.format("최대 턴(%d) 도달 — 최종 판정: %s (점수 %d)", st.max_turns, st.status, best_score))
    return true
  end

  return false
end

function M.end_turn(st)
  if st.status ~= "playing" then
    return false, "게임이 이미 종료되었습니다."
  end

  -- 0. P4: Execute any assigned domestic tasks for player faction (no-op if none)
  local okeq, eq = pcall(require, "engine.event_queue")
  if okeq and eq.reset_turn then
    eq.reset_turn(st)
  end
  if st.assignments then
    local okas, assign = pcall(require, "engine.assign")
    if okas and assign.run_all then
      assign.run_all(st, st.player_faction)
    end
  end

  -- 1. AI factions act (skip player)
  st.last_wars = {}
  local ai_actions = 0
  for _, f in ipairs(state.alive_factions(st)) do
    if f.id ~= st.player_faction then
      local acts = ai.run_faction(st, f.id)
      ai_actions = ai_actions + #acts
    end
  end

  -- 1b. M3 subsystems: diplomacy drift, personnel, historical events
  local okb, bal = pcall(require, "engine.ai_policy")
  if okb and bal.balance_relations then bal.balance_relations(st) end
  local okd, dip = pcall(require, "engine.diplomacy")
  if okd and dip.tick then dip.tick(st) end
  local okimp, imp = pcall(require, "engine.imperial")
  if okimp and imp.tick_turn then imp.tick_turn(st) end
  local okfp, fp = pcall(require, "engine.foreign_policy")
  if okfp and fp.tick_turn then fp.tick_turn(st) end
  local okp, per = pcall(require, "engine.personnel")
  if okp and per.tick then per.tick(st) end
  local okpers, pers = pcall(require, "engine.personality")
  if okpers and pers.drift_turn then pers.drift_turn(st) end
  local oki, intr = pcall(require, "engine.intrigue")
  if oki and intr.tick_turn then intr.tick_turn(st) end
  local okpol, pol = pcall(require, "engine.policies")
  if okpol and pol.tick_turn then pol.tick_turn(st) end
  local okpol2, pol2 = pcall(require, "engine.policy")
  if okpol2 and pol2.tick_turn then pol2.tick_turn(st) end
  local okid, ideas = pcall(require, "engine.ideas")
  if okid and ideas.tick_turn then ideas.tick_turn(st) end
  local okest, est = pcall(require, "engine.estates")
  if okest and est.tick_turn then est.tick_turn(st) end
  local okwar, war = pcall(require, "engine.war")
  if okwar and war.tick_turn then war.tick_turn(st) end
  local okcoal, coal = pcall(require, "engine.coalition")
  if okcoal and coal.tick_turn then coal.tick_turn(st) end
  local okmis, mis = pcall(require, "engine.missions")
  if okmis and mis.tick_turn then mis.tick_turn(st) end
  local oksg, sg = pcall(require, "engine.siege")
  if oksg and sg.tick_turn then sg.tick_turn(st) end
  local okinst, inst = pcall(require, "engine.institutions")
  if okinst and inst.tick_turn then inst.tick_turn(st) end
  local okfam, fam = pcall(require, "engine.family")
  if okfam and fam.tick_turn then fam.tick_turn(st) end
  local okmar, mar = pcall(require, "engine.marriage")
  if okmar and mar.tick_turn then mar.tick_turn(st) end
  local okamb, amb = pcall(require, "engine.ambition")
  if okamb and amb.tick_turn then amb.tick_turn(st) end
  local okec, ec = pcall(require, "engine.event_chains")
  if okec and ec.tick_turn then ec.tick_turn(st) end
  local okeco, eco = pcall(require, "engine.economy")
  if okeco and eco.tick_turn then eco.tick_turn(st) end
  local okenc, enc = pcall(require, "engine.encounters")
  if okenc and enc.tick_turn then enc.tick_turn(st) end
  local okemg, emg = pcall(require, "engine.emergent")
  if okemg and emg.tick_turn then emg.tick_turn(st) end
  local okb2, bd = pcall(require, "engine.bonds")
  if okb2 and bd.tick then bd.tick(st) end
  local okm, dom = pcall(require, "engine.domain")
  if okm and dom.tick then dom.tick(st) end
  local okt, tr = pcall(require, "engine.trade")
  if okt and tr.tick then tr.tick(st) end
  local oke, ev = pcall(require, "engine.events")
  local fired = {}
  if oke and ev.tick then fired = ev.tick(st) or {} end

  -- 2. Monthly settlement and reset acted flags
  for _, city in ipairs(st.cities) do
    settle_city(st, city)
  end

  -- 2b. P4: Resolve multi-task per-city officer assignments
  local okasg, asgs = pcall(require, "engine.assignments")
  if okasg and asgs.resolve_turn then
    asgs.resolve_turn(st)
  end

  -- 3. Advance calendar
  st.month = st.month + 1
  if st.month > 12 then
    st.month = 1
    st.year = st.year + 1
    -- P10: Annual officer age & retirement/succession tick every January
    local oklc, lc = pcall(require, "engine.lifecycle")
    if oklc and lc.tick_year then
      lc.tick_year(st)
    end
  end
  st.turn_count = st.turn_count + 1

  -- 4. Check victory / defeat
  check_end_condition(st)

  -- P3/P2: Prefer conditional novel event, fallback to character dialogue event
  if st.status == "playing" and not st.active_dialogue then
    local okn, nov = pcall(require, "engine.novel_events")
    if okn and nov.check then
      nov.check(st)
    end
    if not st.active_dialogue then
      local okdl, dlg = pcall(require, "engine.dialogue")
      if okdl and dlg.roll_event then
        dlg.roll_event(st, "turn")
      end
    end
  end

  state.log(st, string.format("%d년 %d월 시작 (AI 행동 %d건)", st.year, st.month, ai_actions))
  return true, {
    events = fired,
    year = st.year,
    month = st.month,
    turn_count = st.turn_count,
    ai_actions = ai_actions,
    status = st.status,
    winner = st.winner,
  }
end

return M
