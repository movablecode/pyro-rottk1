-- engine/tactics.lua — M2 tactical battle: turn-based, per-unit control.
--
-- A battle is opened from a city attack. Each side has up to 5 units on a
-- 12x8 grid. Units move (up to their movement) and attack adjacent enemies.
-- Turns alternate attacker/defender. The battle ends when one side has no
-- units left or the turn limit is reached.
--
-- Pure Lua, deterministic: all randomness comes from the injected st.rng.

local state = require("engine.state")

local M = {}

M.GRID_W = 12
M.GRID_H = 8
M.MAX_TURNS = 30
M.MAX_UNITS = 5
M.MOVE_RANGE = 3
M.ATTACK_RANGE = 1

local UNIT_TYPES = {
  { key = "inf", name = "보병", atk = 10, def = 8, move = 2, hp = 100, cost = 100 },
  { key = "cav", name = "기병", atk = 14, def = 6, move = 3, hp = 90, cost = 150 },
  { key = "arc", name = "궁병", atk = 9, def = 5, move = 2, hp = 80, cost = 120 },
}

M.UNIT_TYPES = UNIT_TYPES

local function clamp(v, lo, hi)
  v = tonumber(v) or lo
  if v ~= v then return lo end
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

local function unit_type(key)
  for _, t in ipairs(UNIT_TYPES) do
    if t.key == key then return t end
  end
  return UNIT_TYPES[1]
end

-- Terrain grid: 0 plain, 1 forest (def +20%, move -1), 2 hill (def +35%),
-- 3 river (atk -20%). Generated deterministically from the RNG.
function M.make_terrain(st)
  local t = {}
  for y = 0, M.GRID_H - 1 do
    t[y] = {}
    for x = 0, M.GRID_W - 1 do
      local r = st.rng:float()
      local v = 0
      if r > 0.90 then v = 3
      elseif r > 0.75 then v = 2
      elseif r > 0.60 then v = 1 end
      t[y][x] = v
    end
  end
  return t
end

function M.terrain_at(b, x, y)
  local row = b.terrain and b.terrain[y]
  if not row then return 0 end
  return row[x] or 0
end

function M.terrain_def_mod(b, x, y)
  local t = M.terrain_at(b, x, y)
  if t == 1 then return 1.20 elseif t == 2 then return 1.35 elseif t == 3 then return 1.0 end
  return 1.0
end

function M.terrain_atk_mod(b, x, y)
  if M.terrain_at(b, x, y) == 3 then return 0.80 end
  return 1.0
end

local function make_unit(side, idx, key, general, troops)
  local t = unit_type(key)
  local ldr = general and general.stats and general.stats.ldr or 50
  local war = general and general.stats and general.stats.war or 50
  local bonus = 0.85 + ((ldr * 0.6 + war * 0.4) / 100) * 0.35 -- 0.85..1.20
  local scale = clamp(troops / 1000, 0.6, 2.0)
  return {
    id = string.format("%s%d", side, idx),
    side = side,
    type = t.key,
    name = (general and general.name or "부대") .. " " .. t.name,
    general_id = general and general.id or nil,
    x = 0, y = 0,
    hp = math.floor(t.hp * scale),
    max_hp = math.floor(t.hp * scale),
    atk = math.floor(t.atk * bonus * scale),
    def = math.floor(t.def * bonus * scale),
    move = t.move,
    moved = false,
    acted = false,
    morale = 100,
  }
end

local function place_units(units, side, ox, oy, dir)
  local n = 0
  for _, u in ipairs(units) do
    if u.side == side then
      local col = math.floor(n / M.GRID_H)
      local row = n % M.GRID_H
      u.x = clamp(ox + col * dir, 0, M.GRID_W - 1)
      u.y = clamp(oy + row, 0, M.GRID_H - 1)
      n = n + 1
    end
  end
end

-- Pick the up to MAX_UNITS best generals in the city for the battle.
local function pick_generals(st, city_id, faction_id, limit)
  local gs = state.city_generals(st, city_id, faction_id)
  table.sort(gs, function(a, b)
    local sa = (a.stats.ldr or 0) + (a.stats.war or 0)
    local sb = (b.stats.ldr or 0) + (b.stats.war or 0)
    if sa == sb then return a.id < b.id end
    return sa > sb
  end)
  local out = {}
  for i = 1, math.min(limit, #gs) do
    out[#out + 1] = gs[i]
  end
  return out
end

function M.start(st, from_city_id, to_city_id, troops, attacker_general_id, opts)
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
  if from_c.faction_id == to_c.faction_id then
    return false, "같은 세력의 도시는 공격할 수 없습니다."
  end
  -- M52: an unowned (revolted) city can be occupied by sending troops
  local unowned = (to_c.faction_id == nil)
  if from_c.acted then
    return false, from_c.name .. "은(는) 이번 달에 이미 행동했습니다."
  end
  if not state.is_neighbor(st, from_city_id, to_city_id) then
    return false, "인접한 도시만 공격할 수 있습니다."
  end
  local send = math.floor(tonumber(troops) or 0)
  if send < 100 then
    return false, "최소 100명 이상의 병력으로 출진해야 합니다."
  end
  if from_c.troops - send < 100 then
    return false, string.format("출진 병력이 부족합니다. (보유 %d)", from_c.troops)
  end

  local att_gs = pick_generals(st, from_city_id, from_c.faction_id, M.MAX_UNITS)
  local def_gs = pick_generals(st, to_city_id, to_c.faction_id, M.MAX_UNITS)

  local b = {
    _st = st,
    from_city_id = from_c.id,
    to_city_id = to_c.id,
    attacker_faction = from_c.faction_id,
    defender_faction = to_c.faction_id,
    turn = 1,
    side = "attacker",
    units = {},
    log = {},
    over = false,
    winner = nil,
    captured = false,
    att_sent = send,
    att_loss = 0,
    def_loss = 0,
    terrain = M.make_terrain(st),
  }

  local att_per = math.floor(send / math.max(1, #att_gs))
  local def_per = math.floor(to_c.troops / math.max(1, #def_gs))
  local keys = { "inf", "cav", "arc" }
  for i, g in ipairs(att_gs) do
    b.units[#b.units + 1] = make_unit("attacker", i, keys[((i - 1) % 3) + 1], g, att_per)
  end
  for i, g in ipairs(def_gs) do
    b.units[#b.units + 1] = make_unit("defender", i, keys[((i - 1) % 3) + 1], g, def_per)
  end
  if #att_gs == 0 then
    -- no officers: a single nameless unit
    b.units[#b.units + 1] = make_unit("attacker", 1, "inf", nil, send)
  end
  if #def_gs == 0 then
    b.units[#b.units + 1] = make_unit("defender", 1, "inf", nil, to_c.troops)
  end

  place_units(b.units, "attacker", 1, 1, 1)
  place_units(b.units, "defender", M.GRID_W - 2, 1, -1)

  from_c.troops = math.max(0, from_c.troops - send)
  from_c.acted = true

  b.log[#b.log + 1] = string.format("%s → %s 전투 시작 (%d명)", from_c.name, to_c.name, send)
  st.battle = b
  return true, b
end

function M.unit_at(b, x, y)
  for _, u in ipairs(b.units) do
    if u.hp > 0 and u.x == x and u.y == y then return u end
  end
  return nil
end

function M.side_units(b, side)
  local out = {}
  for _, u in ipairs(b.units) do
    if u.side == side and u.hp > 0 then out[#out + 1] = u end
  end
  return out
end

function M.alive(b, side)
  return #M.side_units(b, side)
end

local function dist(a, b2)
  return math.abs(a.x - b2.x) + math.abs(a.y - b2.y)
end

function M.can_move(b, u, x, y)
  if u.moved or u.hp <= 0 then return false end
  if x < 0 or y < 0 or x >= M.GRID_W or y >= M.GRID_H then return false end
  local cost = dist(u, { x = x, y = y })
  if M.terrain_at(b, x, y) == 1 then cost = cost + 1 end -- forest slows
  if cost > u.move then return false end
  if M.unit_at(b, x, y) then return false end
  return true
end

function M.move(b, unit_id, x, y)
  if b.over then return false, "전투가 끝났습니다." end
  local u
  for _, v in ipairs(b.units) do
    if v.id == unit_id then u = v break end
  end
  if not u then return false, "유닛이 없습니다." end
  if u.side ~= b.side then return false, "지금은 아군 차례가 아닙니다." end
  if not M.can_move(b, u, x, y) then return false, "이동할 수 없습니다." end
  u.x, u.y = x, y
  u.moved = true
  return true
end

function M.can_attack(b, u, target)
  if u.acted or u.hp <= 0 then return false end
  if not target or target.hp <= 0 then return false end
  if target.side == u.side then return false end
  local rng = M.ATTACK_RANGE
  if u.type == "arc" then rng = 2 end   -- M31: archers shoot 2 tiles
  return dist(u, target) <= rng
end

function M.attack(b, unit_id, target_id)
  if b.over then return false, "전투가 끝났습니다." end
  local u, t
  for _, v in ipairs(b.units) do
    if v.id == unit_id then u = v end
    if v.id == target_id then t = v end
  end
  if not u or not t then return false, "유닛이 없습니다." end
  if u.side ~= b.side then return false, "지금은 아군 차례가 아닙니다." end
  if not M.can_attack(b, u, t) then return false, "공격할 수 없습니다." end

  -- M32: rock-paper-scissors unit advantage
  local advantage = ({ inf = "cav", cav = "arc", arc = "inf" })[u.type] == t.type and 1.20 or 1.0
  -- M36: bond bonus (sworn friend in the same battle)
  local okb, bonds = pcall(require, "engine.bonds")
  if okb and bonds.combat_mult and u.general_id then
    advantage = advantage * bonds.combat_mult(b._st or {}, u.general_id, b)
  end
  local atk = u.atk * M.terrain_atk_mod(b, u.x, u.y) * (0.75 + (u.morale or 100) / 400) * advantage
  local def = t.def * M.terrain_def_mod(b, t.x, t.y)
  local dmg = math.max(1, math.floor(atk - def * 0.5))
  t.hp = math.max(0, t.hp - dmg)
  t.morale = math.max(0, (t.morale or 100) - 8)
  u.morale = math.min(100, (u.morale or 100) + 2)
  u.acted = true
  b.log[#b.log + 1] = string.format("%s → %s %d 피해", u.name, t.name, dmg)
  if t.hp <= 0 then
    b.log[#b.log + 1] = string.format("%s 부대 궤멸", t.name)
  end
  return true, { dmg = dmg, killed = t.hp <= 0 }
end

function M.end_side(b)
  if b.over then return false, "전투가 끝났습니다." end
  local next_side = (b.side == "attacker") and "defender" or "attacker"
  b.side = next_side
  for _, u in ipairs(b.units) do
    if u.side == next_side then
      u.moved = false
      u.acted = false
    end
  end
  if next_side == "attacker" then
    b.turn = b.turn + 1
    if b.turn > M.MAX_TURNS then
      b.over = true
      b.winner = (M.alive(b, "attacker") >= M.alive(b, "defender")) and "attacker" or "defender"
      b.log[#b.log + 1] = "턴 제한 도달 — 병력 우세측 승리"
    end
  end
  if M.alive(b, "attacker") == 0 then
    b.over = true
    b.winner = "defender"
  elseif M.alive(b, "defender") == 0 then
    b.over = true
    b.winner = "attacker"
  end
  return true
end

-- Apply the outcome to the world state.
function M.finish(st, b)
  if not st or not b or not b.over then return false, "전투가 끝나지 않았습니다." end
  local from_c = state.get_city(st, b.from_city_id)
  local to_c = state.get_city(st, b.to_city_id)
  if not from_c or not to_c then return false, "도시가 없습니다." end

  local att_hp, def_hp = 0, 0
  for _, u in ipairs(b.units) do
    if u.side == "attacker" then att_hp = att_hp + u.hp else def_hp = def_hp + u.hp end
  end
  local att_remain = 0
  for _, u in ipairs(b.units) do
    if u.side == "attacker" and u.hp > 0 then
      att_remain = att_remain + math.floor(b.att_sent * (u.hp / math.max(1, u.max_hp)) / math.max(1, #M.side_units(b, "attacker")))
    end
  end
  att_remain = math.max(0, math.min(b.att_sent, att_remain))
  b.att_loss = b.att_sent - att_remain

  if b.winner == "attacker" then
    b.captured = true
    to_c.faction_id = from_c.faction_id
    to_c.troops = att_remain
    to_c.defense = math.max(10, to_c.defense - 10)
    to_c.acted = true
    for _, u in ipairs(b.units) do
      if u.side == "attacker" and u.general_id then
        local g = state.get_general(st, u.general_id)
        if g and g.alive ~= false then g.city_id = to_c.id end
      end
    end
    -- M114: guarantee an officer in the captured city
    local has_officer = false
    for _, g in ipairs(st.generals) do
      if g.alive ~= false and g.city_id == to_c.id and g.faction_id == to_c.faction_id then has_officer = true break end
    end
    if not has_officer then
      for _, u in ipairs(b.units) do
        if u.side == "attacker" and u.general_id then
          local g = state.get_general(st, u.general_id)
          if g and g.alive ~= false then g.city_id = to_c.id has_officer = true break end
        end
      end
    end
    local old = b.defender_faction
    if old then
      local fallback = state.faction_cities(st, old)[1]
      for _, g in ipairs(st.generals) do
        if g.alive ~= false and g.city_id == to_c.id and g.faction_id == old then
          if fallback and st.rng:float() < 0.70 then
            g.city_id = fallback.id
          else
            g.faction_id = nil
            g.loyalty = math.max(30, (g.loyalty or 70) - 20)
          end
        end
      end
    end
    state.log(st, string.format("[점령] %s 함락! (공격측 잔존 %d)", to_c.name, att_remain))
  else
    from_c.troops = from_c.troops + att_remain
    state.log(st, string.format("[전투] %s 공격 격퇴 (공격측 잔존 %d)", to_c.name, att_remain))
  end
  st.stats = st.stats or { captures = 0, battles = 0, player_captures = 0, losses = 0 }
  st.stats.battles = (st.stats.battles or 0) + 1
  if b.captured then
    st.stats.captures = (st.stats.captures or 0) + 1
    if from_c.faction_id == st.player_faction then
      st.stats.player_captures = (st.stats.player_captures or 0) + 1
    end
  elseif to_c.faction_id == st.player_faction then
    st.stats.losses = (st.stats.losses or 0) + 1
  end
  -- M88: units destroyed in battle — a small chance the officer is wounded
  -- (loses 1 war/ldr stat point, min 1) rather than killed.
  for _, u in ipairs(b.units) do
    if u.hp <= 0 and u.general_id then
      local g = state.get_general(st, u.general_id)
      if g and st.rng:float() < 0.25 then
        local key = st.rng:float() < 0.5 and "war" or "ldr"
        if (g.stats[key] or 0) > 10 then
          g.stats[key] = g.stats[key] - 1
          state.log(st, string.format("%s 부상 — %s -1", g.name, key == "war" and "무력" or "통솔"))
        end
      end
    end
  end
  -- R2-1 / R3-1: Record completed tactical battle into st.battle_history
  local att_g, def_g = b.att_general, b.def_general
  local att_list, def_list = {}, {}
  local att_seen, def_seen = {}, {}
  local function push_g(list, seen, g)
    if not g then return end
    local key = g.id or g.name
    if key and not seen[key] then
      seen[key] = true
      list[#list + 1] = { id = g.id, name = g.name }
    end
  end
  push_g(att_list, att_seen, att_g)
  push_g(def_list, def_seen, def_g)
  for _, u in ipairs(b.units or {}) do
    if u.general_id then
      local ug = state.get_general(st, u.general_id)
      if u.side == "attacker" then
        if not att_g then att_g = ug end
        push_g(att_list, att_seen, ug)
      elseif u.side == "defender" then
        if not def_g then def_g = ug end
        push_g(def_list, def_seen, ug)
      end
    end
  end
  if not att_g and b.attacker_general_id then
    att_g = state.get_general(st, b.attacker_general_id)
    push_g(att_list, att_seen, att_g)
  end
  if not def_g and b.defender_general_id then
    def_g = state.get_general(st, b.defender_general_id)
    push_g(def_list, def_seen, def_g)
  end
  if type(state.record_battle) == "function" then
    state.record_battle(st, {
      turn = st.turn_count or 0,
      year = st.year,
      month = st.month,
      from_city_id = from_c.id,
      to_city_id = to_c.id,
      attacker_faction = b.attacker_faction or from_c.faction_id,
      defender_faction = b.defender_faction or to_c.faction_id,
      attacker_general = att_g and att_g.name or nil,
      defender_general = def_g and def_g.name or nil,
      attacker_general_id = att_g and att_g.id or nil,
      defender_general_id = def_g and def_g.id or nil,
      attacker_generals = att_list,
      defender_generals = def_list,
      winner = b.winner,
      captured = b.captured and true or false,
    })
  end

  -- M13: officers who fought gain experience
  local okg, growth = pcall(require, "engine.growth")
  if okg and growth.apply_battle then growth.apply_battle(st, b) end
  st.battle = nil
  return true, { captured = b.captured, winner = b.winner, att_remain = att_remain }
end

return M
