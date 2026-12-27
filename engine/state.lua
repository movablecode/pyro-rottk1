-- engine/state.lua — Game state container, deep-copy loader, query helpers, ring log

local rng_mod = require("engine.rng")

local M = {}

local MAX_LOG_ENTRIES = 50
local MAX_BATTLE_HISTORY = 40
local VALID_DIFFICULTIES = { easy = true, normal = true, hard = true }

local function deep_copy(val, seen)
  if type(val) ~= "table" then
    return val
  end
  seen = seen or {}
  if seen[val] then
    return seen[val]
  end
  local out = {}
  seen[val] = out
  for k, v in pairs(val) do
    out[deep_copy(k, seen)] = deep_copy(v, seen)
  end
  return out
end

local function load_default_data()
  return {
    factions = require("data.factions"),
    cities = require("data.cities"),
    generals = require("data.generals"),
  }
end

local function normalize_city(c)
  c.dev = math.max(0, math.min(100, math.floor(tonumber(c.dev) or 0)))
  c.commerce = math.max(0, math.min(100, math.floor(tonumber(c.commerce) or 0)))
  c.agri = math.max(0, math.min(100, math.floor(tonumber(c.agri) or 0)))
  c.defense = math.max(0, math.min(100, math.floor(tonumber(c.defense) or 0)))
  c.gold = math.max(0, math.floor(tonumber(c.gold) or 0))
  c.food = math.max(0, math.floor(tonumber(c.food) or 0))
  c.troops = math.max(0, math.floor(tonumber(c.troops) or 0))
  c.pop = math.max(0, math.floor(tonumber(c.pop) or 0))
  c.neighbors = c.neighbors or {}
  c.acted = c.acted and true or false
  return c
end

local function normalize_general(g)
  g.stats = g.stats or {}
  for _, k in ipairs({ "war", "int", "pol", "ldr", "cha" }) do
    g.stats[k] = math.max(1, math.min(100, math.floor(tonumber(g.stats[k]) or 50)))
  end
  g.loyalty = math.max(0, math.min(100, math.floor(tonumber(g.loyalty) or 70)))
  return g
end

local function index_by_id(list)
  local idx = {}
  for _, item in ipairs(list) do
    if item and item.id then
      idx[item.id] = item
    end
  end
  return idx
end

local function resolve_scenario(scenario_opt)
  if not scenario_opt then return nil end
  if type(scenario_opt) == "table" then
    return scenario_opt
  end
  if type(scenario_opt) ~= "string" then
    return nil
  end
  local lookup_id = scenario_opt
  if lookup_id == "middle" then
    lookup_id = "s208"
  elseif lookup_id == "late" then
    lookup_id = "s220"
  end
  local ok, list = pcall(require, "data.scenarios")
  if ok and type(list) == "table" then
    for _, sc in ipairs(list) do
      if sc.id == lookup_id then
        return sc
      end
    end
  end
  return nil
end

function M.new(opts)
  opts = opts or {}
  local raw = opts.data or load_default_data()

  local factions = deep_copy(raw.factions or {})
  local cities = deep_copy(raw.cities or {})
  local generals = deep_copy(raw.generals or {})

  for _, c in ipairs(cities) do
    normalize_city(c)
  end
  for _, g in ipairs(generals) do
    normalize_general(g)
  end

  local sc = resolve_scenario(opts.scenario)

  local diff = opts.difficulty or "normal"
  if not VALID_DIFFICULTIES[diff] then
    diff = "normal"
  end

  local player_faction = opts.player_faction or (sc and sc.default_faction)
  if not player_faction then
    for _, f in ipairs(factions) do
      if f.is_player_default then
        player_faction = f.id
        break
      end
    end
  end
  if not player_faction and factions[1] then
    player_faction = factions[1].id
  end

  local default_year = (sc and sc.year)
    or (opts.scenario == "middle" and 208 or opts.scenario == "late" and 220 or 190)
  local default_month = (sc and sc.month) or 1

  local st = {
    seed = tonumber(opts.seed) or 20261225,
    rng = rng_mod.new(opts.seed or 20261225),
    year = math.floor(tonumber(opts.year) or default_year),
    month = math.floor(tonumber(opts.month) or default_month),
    scenario_id = sc and sc.id or (type(opts.scenario) == "string" and opts.scenario or nil),
    scenario_name = sc and sc.name or nil,
    turn_count = 1,
    max_turns = math.floor(tonumber(opts.max_turns) or (opts.length == "short" and 240 or opts.length == "long" and 900 or 600)),
    difficulty = diff,
    player_faction = player_faction,
    status = "playing", -- "playing" | "victory" | "defeat"
    winner = nil,
    factions = factions,
    cities = cities,
    generals = generals,
    _faction_map = index_by_id(factions),
    _city_map = index_by_id(cities),
    _general_map = index_by_id(generals),
    logs = {},
    battle_history = {},
    stats = { captures = 0, battles = 0, losses = 0 },
  }

  -- Apply scenario city overrides (and re-normalize)
  if sc and type(sc.cities) == "table" then
    for cid, ov in pairs(sc.cities) do
      local city = st._city_map[cid]
      if city and type(ov) == "table" then
        for k, v in pairs(ov) do
          city[k] = v
        end
        normalize_city(city)
      end
    end
  elseif opts.scenario == "middle" then
    for _, c in ipairs(st.cities) do
      if c.faction_id == "dong" then c.faction_id = "wei" end
    end
  elseif opts.scenario == "late" then
    for _, c in ipairs(st.cities) do
      if c.faction_id == "yuan" or c.faction_id == "dong" then c.faction_id = "wei" end
      if c.faction_id == "liu" then c.faction_id = "wu" end
      if c.faction_id == "ma" then c.faction_id = "wei" end
    end
  end

  -- M3 subsystems init
  local okd, dip = pcall(require, "engine.diplomacy")
  if okd and dip.init then dip.init(st) end
  local oke, ev = pcall(require, "engine.events")
  if oke and ev.init then ev.init(st) end
  local okm, dom = pcall(require, "engine.domain")
  if okm and dom.init then dom.init(st) end
  local okg, gr = pcall(require, "engine.growth")
  if okg and gr.init then gr.init(st) end
  local okb, bd = pcall(require, "engine.bonds")
  if okb and bd.init then bd.init(st) end
  -- P1: 6-axis personality traits init
  local okp, pers = pcall(require, "engine.personality")
  if okp and pers.init_traits then pers.init_traits(st) end
  -- P5: CK relation network & intrigue init
  local oki, intr = pcall(require, "engine.intrigue")
  if oki and intr.init_relations then intr.init_relations(st) end
  -- P6: EU4 policies & stability init
  local okpol, pol = pcall(require, "engine.policies")
  if okpol and pol.init then pol.init(st) end
  local okpol2, pol2 = pcall(require, "engine.policy")
  if okpol2 and pol2.init then pol2.init(st) end
  -- P7: Victoria regional economy init
  local okeco, eco = pcall(require, "engine.economy")
  if okeco and eco.init then eco.init(st) end
  -- P10: Officer lifecycle (age, alive, death_year) init
  local oklc, lc = pcall(require, "engine.lifecycle")
  if oklc and lc.init then lc.init(st) end

  local pf = M.get_faction(st, player_faction)
  if sc and sc.name then
    M.log(st, string.format("%d년 %d월 [%s] — %s 세력으로 시작합니다.", st.year, st.month, sc.name, pf and pf.name or tostring(player_faction)))
  else
    M.log(st, string.format("%d년 %d월 — %s 세력으로 시작합니다.", st.year, st.month, pf and pf.name or tostring(player_faction)))
  end

  return st
end

function M.get_city(st, city_id)
  if not city_id then return nil end
  return st._city_map[city_id]
end

function M.get_faction(st, faction_id)
  if not faction_id then return nil end
  return st._faction_map[faction_id]
end

function M.get_general(st, general_id)
  if not general_id then return nil end
  return st._general_map[general_id]
end

function M.city_generals(st, city_id, faction_id, include_dead)
  local out = {}
  for _, g in ipairs(st.generals) do
    if (include_dead or g.alive ~= false) and g.city_id == city_id then
      if faction_id == nil or g.faction_id == faction_id then
        out[#out + 1] = g
      end
    end
  end
  return out
end

function M.faction_cities(st, faction_id)
  local out = {}
  for _, c in ipairs(st.cities) do
    if c.faction_id == faction_id then
      out[#out + 1] = c
    end
  end
  return out
end

function M.neighbors(st, city_id)
  local city = M.get_city(st, city_id)
  if not city then return {} end
  local out = {}
  for _, nid in ipairs(city.neighbors or {}) do
    local nc = M.get_city(st, nid)
    if nc then
      out[#out + 1] = nc
    end
  end
  return out
end

function M.is_neighbor(st, from_city_id, to_city_id)
  local city = M.get_city(st, from_city_id)
  if not city then return false end
  for _, nid in ipairs(city.neighbors or {}) do
    if nid == to_city_id then
      return true
    end
  end
  return false
end

function M.alive_factions(st)
  local has_city = {}
  for _, c in ipairs(st.cities) do
    if c.faction_id and st._faction_map[c.faction_id] then
      has_city[c.faction_id] = true
    end
  end
  local out = {}
  for _, f in ipairs(st.factions) do
    if has_city[f.id] then
      out[#out + 1] = f
    end
  end
  return out
end

function M.best_general(st, city_id, stat_key)
  local city = M.get_city(st, city_id)
  if not city then return nil end
  stat_key = stat_key or "pol"
  local best, best_val = nil, -1
  for _, g in ipairs(st.generals) do
    if g.alive ~= false and g.city_id == city_id and g.faction_id == city.faction_id then
      local val = (g.stats and g.stats[stat_key]) or 0
      if val > best_val or (val == best_val and (best == nil or g.id < best.id)) then
        best = g
        best_val = val
      end
    end
  end
  return best
end

function M.log(st, msg)
  local entry = string.format("[%d.%02d] %s", st.year or 0, st.month or 0, tostring(msg))
  st.logs[#st.logs + 1] = entry
  while #st.logs > MAX_LOG_ENTRIES do
    table.remove(st.logs, 1)
  end
  return entry
end

local function normalize_battle_generals(list, fallback_id, fallback_name)
  local out, seen = {}, {}
  if type(list) == "table" then
    for _, item in ipairs(list) do
      if type(item) == "table" then
        local gid = item.id
        local gname = item.name
        local key = gid or gname
        if key and not seen[key] then
          seen[key] = true
          out[#out + 1] = { id = gid, name = gname }
        end
      end
    end
  end
  if fallback_id or fallback_name then
    local key = fallback_id or fallback_name
    if not seen[key] then
      out[#out + 1] = { id = fallback_id, name = fallback_name }
    end
  end
  return out
end

-- R2-1 / R3-1: Record a completed battle in st.battle_history (ring cap 40)
function M.record_battle(st, rec)
  if not st or type(rec) ~= "table" then return nil end
  if type(st.battle_history) ~= "table" then st.battle_history = {} end
  local att_list = normalize_battle_generals(rec.attacker_generals, rec.attacker_general_id, rec.attacker_general)
  local def_list = normalize_battle_generals(rec.defender_generals, rec.defender_general_id, rec.defender_general)
  local entry = {
    turn = rec.turn or st.turn_count or 0,
    year = rec.year or st.year,
    month = rec.month or st.month,
    from_city_id = rec.from_city_id,
    to_city_id = rec.to_city_id,
    attacker_faction = rec.attacker_faction,
    defender_faction = rec.defender_faction,
    attacker_general = rec.attacker_general,
    defender_general = rec.defender_general,
    attacker_general_id = rec.attacker_general_id,
    defender_general_id = rec.defender_general_id,
    attacker_generals = att_list,
    defender_generals = def_list,
    winner = rec.winner,
    captured = rec.captured and true or false,
  }
  st.battle_history[#st.battle_history + 1] = entry
  while #st.battle_history > MAX_BATTLE_HISTORY do
    table.remove(st.battle_history, 1)
  end
  return entry
end

return M
