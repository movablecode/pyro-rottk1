-- engine/battle.lua — Deterministic numeric battle resolution with seeded luck (±15%)

local state = require("engine.state")

local M = {}

local function general_combat_bonus(gen)
  if not gen or not gen.stats then
    return 1.0
  end
  local ldr = gen.stats.ldr or 50
  local war = gen.stats.war or 50
  -- 0.70..1.45 range
  return 0.70 + ((ldr * 0.65 + war * 0.35) / 100) * 0.75
end

local function luck_factor(rng)
  -- [0.85, 1.15]
  return 0.85 + rng:float() * 0.30
end

-- M90: rough win probability for an attack (0..100) for UI display
function M.estimate(st, from_city_id, to_city_id, troops, attacker_general_id)
  if not st or not from_city_id or not to_city_id then return 50 end
  local from_c = state.get_city(st, from_city_id)
  local to_c = state.get_city(st, to_city_id)
  if not from_c or not to_c then return 50 end
  local send = math.floor(tonumber(troops) or 0)
  local att_gen = attacker_general_id and state.get_general(st, attacker_general_id)
    or state.best_general(st, from_city_id, "ldr")
  local def_gen = state.best_general(st, to_city_id, "ldr")
  local ap = send * general_combat_bonus(att_gen)
  local dp = math.max(1, to_c.troops) * general_combat_bonus(def_gen) * (1.0 + (to_c.defense / 100) * 0.55)
  local ratio = ap / math.max(1, dp)
  return math.max(1, math.min(99, math.floor(50 * ratio + 10)))
end

function M.attack(st, from_city_id, to_city_id, troops, attacker_general_id, opts)
  opts = opts or {}
  if not st then
    return false, "잘못된 요청입니다."
  end
  if st.status ~= "playing" then
    return false, "게임이 이미 종료되었습니다."
  end
  if from_city_id == to_city_id then
    return false, "같은 도시는 공격할 수 없습니다."
  end

  local from_c = state.get_city(st, from_city_id)
  local to_c = state.get_city(st, to_city_id)
  if not from_c or not to_c then
    return false, "존재하지 않는 도시입니다."
  end
  if from_c.faction_id == nil then
    return false, "무주지에서는 출진할 수 없습니다."
  end
  if from_c.faction_id == to_c.faction_id then
    return false, "같은 세력의 도시는 공격할 수 없습니다."
  end
  if opts.faction_id and from_c.faction_id ~= opts.faction_id then
    return false, "소유하지 않은 도시에서 출진할 수 없습니다."
  end
  if from_c.acted then
    return false, from_c.name .. "은(는) 이번 달에 이미 행동했습니다."
  end
  if not state.is_neighbor(st, from_city_id, to_city_id) then
    return false, "인접한 도시만 공격할 수 있습니다."
  end

  local send_troops = math.floor(tonumber(troops) or 0)
  if send_troops < 100 then
    return false, "최소 100명 이상의 병력으로 출진해야 합니다."
  end
  local min_garrison = opts.allow_all and 0 or 100
  if from_c.troops - send_troops < min_garrison then
    return false, string.format("출진 병력이 부족합니다. (보유 %d, 최소 수비 %d)", from_c.troops, min_garrison)
  end

  local att_gen = nil
  if attacker_general_id then
    att_gen = state.get_general(st, attacker_general_id)
    if not att_gen or att_gen.city_id ~= from_city_id or att_gen.faction_id ~= from_c.faction_id then
      return false, "출진 도시에 소속된 장수가 아닙니다."
    end
  else
    att_gen = state.best_general(st, from_city_id, "ldr")
  end

  local def_gen = state.best_general(st, to_city_id, "ldr")
  local def_troops = to_c.troops

  -- Deduct marching troops from origin
  from_c.troops = math.max(0, from_c.troops - send_troops)
  from_c.acted = true

  -- Seeded luck factor in [0.85, 1.15]
  local luck_att = luck_factor(st.rng)
  local luck_def = luck_factor(st.rng)

  local att_bonus = general_combat_bonus(att_gen)
  local def_bonus = general_combat_bonus(def_gen)
  local fort_bonus = 1.0 + (to_c.defense / 100) * 0.55 -- 1.00..1.55

  -- P27: Faction ideas combat modifiers (atk_mult / def_mult, read-only on traits)
  local idea_atk_mult, idea_def_mult = 1.0, 1.0
  local okid, ideas = pcall(require, "engine.ideas")
  if okid and type(ideas) == "table" and type(ideas.modifiers) == "function" then
    local oka, ma = pcall(ideas.modifiers, st, from_c.faction_id)
    if oka and type(ma) == "table" and type(ma.atk_mult) == "number" then
      idea_atk_mult = math.max(0.5, 1.0 + ma.atk_mult)
    end
    local okd, md = pcall(ideas.modifiers, st, to_c.faction_id)
    if okd and type(md) == "table" and type(md.def_mult) == "number" then
      idea_def_mult = math.max(0.5, 1.0 + md.def_mult)
    end
  end

  local att_power = send_troops * att_bonus * idea_atk_mult * luck_att
  local def_power = math.max(1, def_troops) * def_bonus * fort_bonus * idea_def_mult * luck_def

  local att_loss, def_loss
  if def_troops <= 0 then
    att_loss = 0
    def_loss = 0
  else
    local ratio = att_power / math.max(1, def_power)
    -- Defender takes heavier loss when attacker power ratio is higher
    def_loss = math.floor(def_troops * math.min(1.0, 0.30 + ratio * 0.45))
    -- Attacker takes heavier loss when defender power ratio is higher
    att_loss = math.floor(send_troops * math.min(0.95, 0.25 + (1.0 / math.max(0.25, ratio)) * 0.35))
    if att_power > def_power and def_loss == def_troops and att_loss >= send_troops then
      att_loss = send_troops - 1
    end
  end

  local att_remain = math.max(0, send_troops - att_loss)
  local def_remain = math.max(0, def_troops - def_loss)

  -- Capture if defender reaches 0 and attacker has survivors (or undefended city)
  local captured = false
  local winner = "defender"
  local old_defender = to_c.faction_id
  local att_name = att_gen and att_gen.name or "선봉장"
  local def_name = def_gen and def_gen.name or "수비장"

  if def_remain <= 0 and att_remain > 0 then
    captured = true
    winner = "attacker"
    to_c.faction_id = from_c.faction_id
    to_c.troops = att_remain
    to_c.defense = math.max(10, to_c.defense - 10)
    to_c.acted = true
    -- M46: capture unrest — a freshly captured city is restless
    to_c.unrest = math.min(100, (to_c.unrest or 0) + 15)

    -- Transfer attacking general into captured city
    if att_gen then
      att_gen.city_id = to_c.id
    end

    -- Capture or disperse defending generals
    if old_defender then
      local fallback_city = state.faction_cities(st, old_defender)[1]
      local defectors = {}
      for _, g in ipairs(st.generals) do
        if g.alive ~= false and g.city_id == to_c.id and g.faction_id == old_defender then
          if fallback_city and st.rng:float() < 0.70 then
            g.city_id = fallback_city.id
          else
            -- M18: captured officers may join the captor if loyalty is low
            local join = (g.loyalty or 70) < 45 and st.rng:float() < 0.35
            if join then
              g.faction_id = to_c.faction_id
              g.city_id = to_c.id
              g.loyalty = 50
              defectors[#defectors + 1] = g
            else
              g.faction_id = nil
              g.loyalty = math.max(30, g.loyalty - 20)
            end
          end
        end
      end
      for _, g in ipairs(defectors) do
        state.log(st, string.format("%s 항복 → %s 에 합류", g.name, to_c.name))
      end
    end
  else
    -- Repelled: surviving attackers return to origin
    to_c.troops = def_remain
    from_c.troops = from_c.troops + att_remain
    if att_power > def_power then
      winner = "attacker"
    else
      winner = "defender"
    end
  end

  st.stats = st.stats or { captures = 0, battles = 0, losses = 0 }
  st.stats.battles = (st.stats.battles or 0) + 1
  if captured then
    st.stats.captures = (st.stats.captures or 0) + 1
    if from_c.faction_id == st.player_faction then
      st.stats.player_captures = (st.stats.player_captures or 0) + 1
    end
    -- P25: City capture boosts imperial legitimacy safely (read-only on traits)
    local okimp, imp = pcall(require, "engine.imperial")
    if okimp and type(imp) == "table" and type(imp.on_capture) == "function" then
      pcall(imp.on_capture, st, from_c.faction_id)
    end
  else
    if to_c.faction_id == st.player_faction then
      st.stats.losses = (st.stats.losses or 0) + 1
    end
  end
  local msg
  if captured then
    msg = string.format("[점령] %s(%s) → %s(%s) 함락! 아군 손실 %d / 적 손실 %d",
      from_c.name, att_name, to_c.name, def_name, att_loss, def_loss)
  else
    msg = string.format("[전투] %s(%s) → %s(%s) 교전 (%s 우세) 아군 손실 %d / 적 손실 %d",
      from_c.name, att_name, to_c.name, def_name,
      winner == "attacker" and "공격측" or "수비측",
      att_loss, def_loss)
  end
  state.log(st, msg)

  -- P13: Fire contextual battle reaction hook safely (read-only on traits)
  local hook_res = nil
  local okdh, dh = pcall(require, "engine.dialogue_hooks")
  if okdh and type(dh) == "table" and type(dh.on_battle) == "function" then
    local outcome = captured and "capture" or (winner == "attacker" and "win" or "lose")
    if att_gen or def_gen then
      local okh, h = pcall(dh.on_battle, st, att_gen or def_gen, (att_gen and def_gen) or nil, outcome)
      if okh then hook_res = h end
    end
  end

  if type(state.record_battle) == "function" then
    state.record_battle(st, {
      turn = st.turn_count or 0,
      year = st.year,
      month = st.month,
      from_city_id = from_c.id,
      to_city_id = to_c.id,
      attacker_faction = from_c.faction_id,
      defender_faction = old_defender,
      attacker_general = att_gen and att_gen.name or nil,
      defender_general = def_gen and def_gen.name or nil,
      attacker_general_id = att_gen and att_gen.id or nil,
      defender_general_id = def_gen and def_gen.id or nil,
      attacker_generals = att_gen and { { id = att_gen.id, name = att_gen.name } } or {},
      defender_generals = def_gen and { { id = def_gen.id, name = def_gen.name } } or {},
      winner = winner,
      captured = captured and true or false,
    })
  end

  return true, {
    from_city_id = from_c.id,
    to_city_id = to_c.id,
    attacker_general_id = att_gen and att_gen.id,
    defender_general_id = def_gen and def_gen.id,
    winner = winner,
    captured = captured,
    att_sent = send_troops,
    att_loss = att_loss,
    att_remain = att_remain,
    def_before = def_troops,
    def_loss = def_loss,
    def_remain = def_remain,
    luck_att = math.floor(luck_att * 1000) / 1000,
    luck_def = math.floor(luck_def * 1000) / 1000,
    msg = msg,
    hook = hook_res,
  }
end

return M
