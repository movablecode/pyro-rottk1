-- engine/state.lua — Game state container, deep-copy loader, query helpers, ring log

local rng_mod = require("engine.rng")

local M = {}

local MAX_LOG_ENTRIES = 50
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

  local diff = opts.difficulty or "normal"
  if not VALID_DIFFICULTIES[diff] then
    diff = "normal"
  end

  local player_faction = opts.player_faction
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

  local st = {
    seed = tonumber(opts.seed) or 20261225,
    rng = rng_mod.new(opts.seed or 20261225),
    year = math.floor(tonumber(opts.year) or (opts.scenario == "middle" and 208 or opts.scenario == "late" and 220 or 190)),
    month = math.floor(tonumber(opts.month) or 1),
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
    stats = { captures = 0, battles = 0, losses = 0 },
  }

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

  -- M73: scenario setup (208 적벽: 동탁 소멸, 220 삼국: 원소 소멸)
  if opts.scenario == "middle" then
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

  local pf = M.get_faction(st, player_faction)
  M.log(st, string.format("%d년 %d월 — %s 세력으로 시작합니다.", st.year, st.month, pf and pf.name or tostring(player_faction)))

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

function M.city_generals(st, city_id, faction_id)
  local out = {}
  for _, g in ipairs(st.generals) do
    if g.city_id == city_id then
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
    if g.city_id == city_id and g.faction_id == city.faction_id then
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

return M
