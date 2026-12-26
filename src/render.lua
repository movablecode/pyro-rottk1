-- src/render.lua — 2D pixel renderer for ROTTK-1 using pyro.game (G6).
-- Pure Lua (LuaJIT 5.1 compatible). Zero dependency on pyro.tui.

local M = {}
M.__index = M

M.W = 640
M.H = 480
M.MAP_COLS = 27
M.MAP_ROWS = 22
M.TILE_SIZE = 16
M.MAP_RECT = { x = 8, y = 36, w = 432, h = 352 }
M.PANEL_RECT = { x = 448, y = 36, w = 184, h = 352 }
M.HUD_RECT = { x = 0, y = 0, w = 640, h = 30 }
M.CMD_RECT = { x = 0, y = 396, w = 640, h = 84 }

M.BUTTONS = {
  { id = "develop",  label = "[1]개발",    x = 8,   y = 402, w = 80,  h = 24 },
  { id = "commerce", label = "[2]상업",    x = 92,  y = 402, w = 80,  h = 24 },
  { id = "agri",     label = "[3]농업",    x = 176, y = 402, w = 80,  h = 24 },
  { id = "recruit",  label = "[4]징병",    x = 260, y = 402, w = 80,  h = 24 },
  { id = "fortify",  label = "[5]축성",    x = 344, y = 402, w = 80,  h = 24 },
  { id = "attack",   label = "[6]출진",    x = 428, y = 402, w = 80,  h = 24 },
  { id = "end_turn", label = "[Space]턴",  x = 512, y = 402, w = 120, h = 24 },
}

-- Color palette
local COL_BG          = "#0d1117"
local COL_PANEL       = "#161b22"
local COL_PANEL_ALT   = "#1c2333"
local COL_BORDER      = "#30363d"
local COL_BORDER_HI   = "#58a6ff"
local COL_GOLD        = "#e5c07b"
local COL_TEXT        = "#f0f6fc"
local COL_MUTED       = "#8b949e"
local COL_ROAD        = "#4f6a82"
local COL_ROAD_HI     = "#e5c07b"
local COL_PLAYER      = "#ffd400"
local COL_ENEMY       = "#f85149"
local COL_NEUTRAL     = "#8b949e"
local COL_GREEN       = "#56d364"
local COL_BLUE        = "#388bfd"
local COL_WARN_BG     = "#3a1414"
local COL_BTN_BG      = "#21262d"
local COL_BTN_TURN    = "#1f3a5f"

-- Fallback tile colors (1..16) if tileset PNG cannot be loaded
local TILE_COLORS = {
  [1]  = "#b29a65", -- central plains (ochre)
  [2]  = "#4e7f3a", -- fertile grassland
  [3]  = "#838544", -- dry steppe
  [4]  = "#9f8450", -- farmland
  [5]  = "#3c6630", -- light forest
  [6]  = "#214622", -- dense forest
  [7]  = "#5c753d", -- rolling hills
  [8]  = "#4c5c36", -- low mountains
  [9]  = "#5a564c", -- high craggy mountains
  [10] = "#505d6b", -- snow peaks
  [11] = "#2c82b5", -- river h
  [12] = "#2c82b5", -- river v
  [13] = "#287cb0", -- river bend
  [14] = "#c2aa72", -- coast / beach
  [15] = "#2277a3", -- shallow sea
  [16] = "#124168", -- deep sea
}

-- Secondary dot/dither accent color for procedural fallback (no flat squares)
local TILE_ACCENTS = {
  [1]  = "#cbb680", [2]  = "#6fa24f", [3]  = "#989650", [4]  = "#6e5630",
  [5]  = "#5e9846", [6]  = "#3d7434", [7]  = "#758b49", [8]  = "#8f8558",
  [9]  = "#a69c88", [10] = "#eef4fb", [11] = "#7ed4f2", [12] = "#7ed4f2",
  [13] = "#88daf5", [14] = "#dceff5", [15] = "#5bb9d8", [16] = "#2c6d99",
}

local FACTION_COLORS = {
  shu  = "#56d364",
  wei  = "#58a6ff",
  wu   = "#ff7b72",
  yuan = "#e5c07b",
  dong = "#d2a8ff",
  liu  = "#79c0ff",
  ma   = "#ffa657",
}

local DIFF_LABELS = {
  easy   = "쉬움",
  normal = "보통",
  hard   = "어려움",
}

-- UTF-8 continuation-byte-safe substring (LuaJIT / Lua 5.1 compatible)
local function u8sub(s, max_chars)
  if type(s) ~= "string" then
    s = tostring(s or "")
  end
  if max_chars <= 0 then
    return ""
  end
  local i = 1
  local len = #s
  local count = 0
  while i <= len and count < max_chars do
    local b = string.byte(s, i)
    if b < 0x80 then
      i = i + 1
    elseif b < 0xE0 then
      i = i + 2
    elseif b < 0xF0 then
      i = i + 3
    else
      i = i + 4
    end
    count = count + 1
  end
  -- Guard against slicing mid-sequence on malformed tail
  while i <= len do
    local b = string.byte(s, i)
    if b and b >= 0x80 and b < 0xC0 then
      i = i + 1
    else
      break
    end
  end
  return string.sub(s, 1, i - 1)
end

local function trim_slash(path)
  if type(path) ~= "string" or path == "" then
    return "."
  end
  return (path:gsub("[/\\]+$", ""))
end

local function join_path(root, rel)
  if root == "." then
    return rel
  end
  return root .. "/" .. rel
end

local function short_city_name(name)
  return u8sub(name or "?", 2)
end

local function format_num(n)
  n = math.floor(tonumber(n) or 0)
  if n >= 10000 then
    return string.format("%.1fk", n / 1000)
  end
  return tostring(n)
end

-- Deterministic 16-tile China-inspired terrain generator (v0.121.2)
-- Uses all tile indices 1..16 with clamping guard.
local function hash2(c, r)
  local v = math.sin(c * 12.9898 + r * 78.233) * 43758.5453
  return v - math.floor(v)
end

local function generate_terrain(cols, rows)
  local map = {}
  local river_mask = {}
  local function set_cell(c, r, t)
    if c >= 0 and c < cols and r >= 0 and r < rows then
      if t < 1 then t = 1 elseif t > 16 then t = 16 end
      map[r * cols + c + 1] = t
    end
  end

  -- 1. Base continental landmass, coastline, mountains, plains, forests
  for r = 0, rows - 1 do
    for c = 0, cols - 1 do
      local nx = c / math.max(1, cols - 1)
      local ny = r / math.max(1, rows - 1)
      local n1 = math.sin(c * 0.41 + r * 0.29) * 0.5 + math.cos(c * 0.21 - r * 0.47) * 0.5
      local n2 = hash2(c, r)

      -- Curved eastern/southern coastline silhouette
      local coast_x = 0.87 + math.sin(ny * 4.8) * 0.045 - (ny > 0.65 and (ny - 0.65) * 0.28 or 0)
      local coast_y = 0.90 + math.cos(nx * 5.4) * 0.035

      local tile = 1 -- central plains
      if nx > coast_x + 0.11 or (ny > coast_y + 0.06 and nx > 0.52) then
        tile = 16 -- deep sea
      elseif nx > coast_x + 0.03 or (ny > coast_y and nx > 0.46) then
        tile = 15 -- shallow sea
      elseif nx > coast_x - 0.015 or (ny > coast_y - 0.035 and nx > 0.42) then
        tile = 14 -- coast / beach
      -- Far-west snow peaks (Kunlun / Hengduan)
      elseif nx < 0.09 and (ny < 0.34 or (ny > 0.42 and ny < 0.62)) then
        tile = 10
      -- Western & northwestern high craggy mountains
      elseif nx < 0.18 and ny < 0.72 then
        tile = (n1 > 0.15) and 9 or 8
      -- Qinling mountain pass across center-west
      elseif ny > 0.43 and ny < 0.51 and nx > 0.20 and nx < 0.46 then
        tile = (n1 > 0.20) and 9 or 8
      -- Northern border hills & dry steppe
      elseif ny < 0.16 then
        if nx < 0.42 then
          tile = (n2 > 0.45) and 3 or 7
        else
          tile = (n1 > 0.35) and 8 or 7
        end
      -- Southern dense forest / lush highlands (Jiangnan & Bashu)
      elseif ny > 0.62 then
        if nx < 0.28 then
          tile = (n1 > 0.25) and 8 or 6
        elseif n1 > 0.28 then
          tile = 6
        elseif n1 > -0.10 then
          tile = 5
        elseif n2 > 0.50 then
          tile = 7
        else
          tile = 2
        end
      -- Central plains (Zhongyuan): warm ochre, farmland, grass, light forest
      else
        if nx > 0.38 and nx < 0.78 and ny > 0.24 and ny < 0.58 then
          if n2 > 0.70 then
            tile = 4 -- farmland
          elseif n2 > 0.32 then
            tile = 1 -- central plains
          elseif n2 > 0.16 then
            tile = 2 -- fertile grass
          else
            tile = 5 -- light forest
          end
        elseif n1 > 0.42 then
          tile = 7 -- rolling hills
        elseif n1 > 0.16 then
          tile = 5 -- light forest
        elseif n1 < -0.35 then
          tile = 3 -- dry steppe
        else
          tile = (n2 > 0.45) and 2 or 1
        end
      end

      set_cell(c, r, tile)
    end
  end

  -- 2. Carve meandering Yellow River (upper) & Yangtze River (lower)
  local function carve_river(points)
    local prev_c, prev_r = nil, nil
    for i = 1, #points do
      local c, r = points[i][1], points[i][2]
      if prev_c ~= nil then
        local dc, dr = c - prev_c, r - prev_r
        local steps = math.max(math.abs(dc), math.abs(dr))
        for s = 0, steps do
          local cc = math.floor(prev_c + dc * s / math.max(1, steps) + 0.5)
          local rr = math.floor(prev_r + dr * s / math.max(1, steps) + 0.5)
          if cc >= 0 and cc < cols and rr >= 0 and rr < rows then
            local cur_t = map[rr * cols + cc + 1]
            if cur_t ~= 15 and cur_t ~= 16 then
              local key = rr * cols + cc + 1
              local is_vert = math.abs(dr) > math.abs(dc)
              if river_mask[key] then
                set_cell(cc, rr, 13) -- confluence / bend
              elseif (i < #points and s == 0) then
                set_cell(cc, rr, 13)
              else
                set_cell(cc, rr, is_vert and 12 or 11)
              end
              river_mask[key] = true
            end
          end
        end
      end
      prev_c, prev_r = c, r
    end
  end

  -- Yellow River path (cols 0..26, rows 0..21)
  carve_river({ { 3, 7 }, { 6, 6 }, { 9, 4 }, { 12, 5 }, { 15, 7 }, { 19, 6 }, { 23, 5 } })
  -- Yangtze River path
  carve_river({ { 4, 14 }, { 7, 15 }, { 11, 14 }, { 15, 13 }, { 19, 14 }, { 23, 13 } })
  -- Han tributary linking north-south
  carve_river({ { 11, 9 }, { 12, 11 }, { 13, 13 } })

  -- Final clamp guard
  for i = 1, cols * rows do
    local t = map[i]
    if type(t) ~= "number" or t < 1 or t > 16 then
      map[i] = 1
    end
  end
  return map
end

local function list_factions(ctx)
  if ctx and ctx.st and ctx.st.factions and #ctx.st.factions > 0 then
    return ctx.st.factions
  end
  local ok, f = pcall(require, "data.factions")
  if ok and type(f) == "table" and #f > 0 then
    return f
  end
  return { { id = "shu", name = "촉한", trait = "정치" } }
end

local function get_faction(st, faction_id)
  if not st or not faction_id then return nil end
  if st._faction_map and st._faction_map[faction_id] then
    return st._faction_map[faction_id]
  end
  if st.factions then
    for _, f in ipairs(st.factions) do
      if f.id == faction_id then return f end
    end
  end
  return nil
end

local function get_city(st, city_id)
  if not st or not city_id then return nil end
  if st._city_map and st._city_map[city_id] then
    return st._city_map[city_id]
  end
  if st.cities then
    for _, c in ipairs(st.cities) do
      if c.id == city_id then return c end
    end
  end
  return nil
end

local function is_capital(st, city)
  if not st or not city then return false end
  if city.is_capital then return true end
  local f = get_faction(st, city.faction_id)
  return f and f.capital_id == city.id or false
end

local function city_generals(engine, st, city_id, faction_id, include_dead)
  if engine and engine.state and type(engine.state.city_generals) == "function" then
    local ok, list = pcall(engine.state.city_generals, st, city_id, faction_id, include_dead)
    if ok and type(list) == "table" then
      return list
    end
  end
  local out = {}
  if st and st.generals then
    for _, g in ipairs(st.generals) do
      if (include_dead or g.alive ~= false) and g.city_id == city_id and (faction_id == nil or g.faction_id == faction_id) then
        out[#out + 1] = g
      end
    end
  end
  return out
end

local function player_cities(engine, st)
  if not st then return {} end
  if engine and engine.state and type(engine.state.faction_cities) == "function" then
    local ok, list = pcall(engine.state.faction_cities, st, st.player_faction)
    if ok and type(list) == "table" then
      return list
    end
  end
  local out = {}
  for _, c in ipairs(st.cities or {}) do
    if c.faction_id == st.player_faction then
      out[#out + 1] = c
    end
  end
  return out
end

local function selected_city(engine, ctx)
  local st = ctx and ctx.st
  if not st then return nil end
  local pcs = player_cities(engine, st)
  if #pcs == 0 then
    return st.cities and st.cities[1] or nil
  end
  local idx = math.floor(tonumber(ctx.sel) or 1)
  if idx < 1 then idx = 1 elseif idx > #pcs then idx = #pcs end
  return pcs[idx]
end

local function attack_targets(engine, ctx, cur)
  local st = ctx and ctx.st
  if not st or not cur then return {} end
  local out = {}
  for _, nid in ipairs(cur.neighbors or {}) do
    local nc = get_city(st, nid)
    if nc and nc.faction_id ~= st.player_faction then
      out[#out + 1] = nc
    end
  end
  return out
end

local function faction_summary(engine, st)
  local pcs = player_cities(engine, st)
  local troops, gold, food = 0, 0, 0
  for _, c in ipairs(pcs) do
    troops = troops + (c.troops or 0)
    gold = gold + (c.gold or 0)
    food = food + (c.food or 0)
  end
  return #pcs, troops, gold, food
end

local function read_plugin_version(asset_root)
  local path = join_path(asset_root or ".", "pyro-plugin.moon")
  local f = io.open(path, "r")
  if not f then
    return nil
  end
  local text = f:read("*a") or ""
  f:close()
  return text:match('version%s*:%s*"([^"]+)"')
end

function M.new(opts)
  opts = opts or {}
  local g = opts.game
  if not g and type(rawget(_G, "pyro")) == "table" then
    g = _G.pyro.game
  end
  local root = trim_slash(opts.asset_root or ".")
  local self = setmetatable({
    game = g,
    engine = opts.engine,
    asset_root = root,
    version = opts.version or read_plugin_version(root),
    tileset_handle = nil,
    tilemap_handle = nil,
    world_map_handle = nil,
    tiles_err = nil,
    assets_initialized = false,
    terrain = nil,
    portraits = {},
    scenes = {},
    gallery_cache = {},
  }, M)
  return self
end

function M:init_assets()
  if self.assets_initialized then
    return self.tilemap_handle ~= nil, self.tiles_err
  end
  self.assets_initialized = true
  self.terrain = generate_terrain(M.MAP_COLS, M.MAP_ROWS)

  local g = self.game
  if not g then
    self.tiles_err = "no game api"
    return false, self.tiles_err
  end

  local world_map_path = join_path(self.asset_root, "assets/tiles/world_map.png")
  if type(g.load_sprite) == "function" then
    local wm_h = g.load_sprite(world_map_path)
    if wm_h then
      self.world_map_handle = wm_h
    end
  end

  local tile_path = join_path(self.asset_root, "assets/tiles/world_tiles.png")
  if type(g.load_sprite) == "function" then
    local h, w_or_err = g.load_sprite(tile_path)
    if h then
      self.tileset_handle = h
      if type(g.tilemap) == "function" then
        local ok, tm = pcall(g.tilemap, {
          tileset = h,
          tile_w = M.TILE_SIZE,
          tile_h = M.TILE_SIZE,
          cols = M.MAP_COLS,
          rows = M.MAP_ROWS,
        })
        if ok and tm then
          self.tilemap_handle = tm
          self.tiles_err = nil
          return true, nil
        end
        self.tiles_err = "tilemap init failed"
      end
    else
      self.tiles_err = tostring(w_or_err or "world_tiles.png load failed")
    end
  else
    self.tiles_err = "load_sprite unavailable"
  end

  return false, self.tiles_err
end

function M:load_portrait(portrait_id)
  if not portrait_id or portrait_id == "" then
    return nil, "missing portrait_id"
  end
  local cached = self.portraits[portrait_id]
  if cached then
    return cached.handle, cached.err, cached.w, cached.h
  end
  local g = self.game
  if not g or type(g.load_sprite) ~= "function" then
    local err = "load_sprite unavailable"
    self.portraits[portrait_id] = { handle = nil, err = err }
    return nil, err
  end
  local path = join_path(self.asset_root, "assets/portraits/" .. tostring(portrait_id) .. ".png")
  local ok, h, w_or_err, h_px = pcall(g.load_sprite, path)
  if ok and h then
    local pw = tonumber(w_or_err) or 128
    local ph = tonumber(h_px) or pw
    self.portraits[portrait_id] = { handle = h, err = nil, w = pw, h = ph }
    return h, nil, pw, ph
  end
  local err
  if not ok then
    err = tostring(h)
  else
    err = tostring(w_or_err or "load failed")
  end
  self.portraits[portrait_id] = { handle = nil, err = err }
  return nil, err
end

function M:load_scene_art(scene_key)
  if not scene_key or scene_key == "" then
    return nil, "missing scene_key"
  end
  local cached = self.scenes[scene_key]
  if cached then
    return cached.handle, cached.err
  end
  local g = self.game
  if not g or type(g.load_sprite) ~= "function" then
    local err = "load_sprite unavailable"
    self.scenes[scene_key] = { handle = nil, err = err }
    return nil, err
  end
  local path = join_path(self.asset_root, "assets/scenes/" .. tostring(scene_key) .. ".png")
  local ok, h, w_or_err = pcall(g.load_sprite, path)
  if ok and h then
    self.scenes[scene_key] = { handle = h, err = nil }
    return h, nil
  end
  local err = (not ok) and tostring(h) or tostring(w_or_err or "load failed")
  self.scenes[scene_key] = { handle = nil, err = err }
  return nil, err
end

function M:city_pos(c)
  local mr = M.MAP_RECT
  local pad_x, pad_y = 20, 18
  local nx = tonumber(c and c.x) or 0.5
  local ny = tonumber(c and c.y) or 0.5
  local cx = math.floor(mr.x + pad_x + nx * (mr.w - pad_x * 2) + 0.5)
  local cy = math.floor(mr.y + pad_y + ny * (mr.h - pad_y * 2) + 0.5)
  return cx, cy
end

function M:hit_city(st, mx, my)
  if not st or not st.cities then return nil end
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  local best_city, best_d2 = nil, 14 * 14
  for _, c in ipairs(st.cities) do
    local cx, cy = self:city_pos(c)
    local dx = mx - cx
    local dy = my - cy
    local d2 = dx * dx + dy * dy
    if d2 <= best_d2 then
      best_d2 = d2
      best_city = c
    end
  end
  return best_city
end

function M:hit_button(mx, my)
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  for _, b in ipairs(M.BUTTONS) do
    if mx >= b.x and mx < b.x + b.w and my >= b.y and my < b.y + b.h then
      return b.id
    end
  end
  return nil
end

-- M1: Reusable screen-wide hit-test helpers
function M:hit_list_row(mx, my, x, y, w, row_h, count)
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  count = math.max(0, math.floor(tonumber(count) or 0))
  if count == 0 or row_h <= 0 then return nil end
  if mx < x or mx >= x + w or my < y then return nil end
  local row = math.floor((my - y) / row_h) + 1
  if row >= 1 and row <= count then return row end
  return nil
end

function M:hit_start_menu(mx, my)
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  if mx < 140 or mx >= 500 then return nil end
  local y = 156
  for i = 1, 3 do
    if my >= y and my < y + 42 then return i end
    y = y + 54
  end
  return nil
end

function M:hit_scenario(mx, my, count)
  return self:hit_list_row(mx, my, 76, 172, 488, 38, count or 6)
end

function M:hit_faction(mx, my, count)
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  if mx >= 360 and mx < 570 and my >= 200 and my < 240 then
    return "diff"
  end
  if mx >= 360 and mx < 570 and my >= 242 and my < 270 then
    return "start"
  end
  return self:hit_list_row(mx, my, 76, 172, 260, 26, count or 8)
end

function M:hit_load_slot(mx, my)
  return self:hit_list_row(mx, my, 90, 124, 460, 62, 4)
end

function M:hit_cmd_bar(mx, my)
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  if mx >= 8 and mx < 632 and my >= 428 and my < 448 then
    return "cmd"
  end
  return nil
end

function M:hit_dialogue_choice(mx, my, choice_count)
  choice_count = math.max(0, math.floor(tonumber(choice_count) or 0))
  if choice_count == 0 then return nil end
  return self:hit_list_row(mx, my, 64, 340, 512, 26, choice_count)
end

function M:hit_log_tab(mx, my)
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  if my < 60 or my > 84 then return nil end
  for i = 1, 4 do
    local tx = 18 + (i - 1) * 140
    if mx >= tx and mx < tx + 132 then return i end
  end
  return nil
end

function M:hit_policy_tab(mx, my)
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  if my >= 70 and my <= 412 and mx >= 12 and mx < 356 then return "policies" end
  if my >= 238 and my <= 322 and mx >= 364 and mx < 628 then return "ideas" end
  return nil
end

-- A1: Clickable task assignment bar buttons inside detail (장수일람) modal
local DETAIL_TASK_BTNS = {
  { id = "develop",    label = "1개발" },
  { id = "commerce",   label = "2상업" },
  { id = "agri",       label = "3농업" },
  { id = "recruit",    label = "4징병" },
  { id = "fortify",    label = "5축성" },
  { id = "order",      label = "6치안" },
  { id = "autonomous", label = "7자율" },
  { id = "clear",      label = "0해제" },
  { id = "auto_all",   label = "W자동" },
}
local DETAIL_BOX = { x = 80, y = 56, w = 480, h = 368 }

function M:hit_detail_task(mx, my)
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  local by = DETAIL_BOX.y + DETAIL_BOX.h - 28
  if my < by or my > by + 20 then return nil end
  local bx = DETAIL_BOX.x + 14
  local bw = 48
  local gap = 3
  for _, btn in ipairs(DETAIL_TASK_BTNS) do
    if mx >= bx and mx < bx + bw then
      return btn.id
    end
    bx = bx + bw + gap
  end
  return nil
end

local HUB_TAB_DEFS = {
  { id = "domestic",  label = "1 내정" },
  { id = "diplomacy", label = "2 외교" },
  { id = "military",  label = "3 군사" },
  { id = "court",     label = "4 궁정" },
  { id = "missions",  label = "5 미션" },
}

function M:hit_hub_tab(mx, my)
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  local x, y, w, h = 48, 42, 544, 396
  -- Top tab strip
  if my >= y + 36 and my <= y + 60 then
    local tx = x + 14
    for _, t in ipairs(HUB_TAB_DEFS) do
      if mx >= tx and mx < tx + 98 then return t.id end
      tx = tx + 102
    end
  end
  -- Bottom action buttons
  local by = y + h - 36
  if my >= by and my <= by + 24 then
    if mx >= x + 14 and mx < x + 134 then return "roster" end
    if mx >= x + 142 and mx < x + 262 then return "auto_assign" end
    if mx >= x + w - 216 and mx < x + w - 108 then return "end_turn" end
    if mx >= x + w - 100 and mx < x + w - 14 then return "close" end
  end
  return nil
end

local function draw_hub_modal(self, g, ctx, cur)
  local x, y, w, h = 48, 42, 544, 396
  local st = ctx and ctx.st
  local tab = (ctx and ctx.hub_tab) or "domestic"
  g.fill(x, y, w, h, COL_PANEL)
  g.rect(x, y, w, h, COL_GOLD)
  g.rect(x + 2, y + 2, w - 4, h - 4, COL_BORDER)

  g.text(x + 16, y + 12, string.format("행동 허브 — %s (%d년 %d월)",
    cur and u8sub(cur.name or "?", 6) or "?", st and st.year or 0, st and st.month or 0), COL_GOLD)
  g.text(x + w - 216, y + 12, "[T]가문 [Z]제도 [P]정책 [J]알림 [O]설정", COL_MUTED)
  -- UX_PROGRESSION_UI: Visible victory / unification progress bar
  if st and st.cities and #st.cities > 0 then
    local p_cnt, p_tr, p_g = faction_summary(self.engine, st)
    local total_c = #st.cities
    local score = p_cnt * 100 + math.floor(p_tr / 100) + math.floor(p_g / 1000)
    g.text(x + 18, y + h - 56, string.format("통일 진행: %d/%d 도시 (%d%%) · 점수 %d",
      p_cnt, total_c, math.floor(p_cnt * 100 / total_c), score), COL_PLAYER)
    local idle_tot = 0
    local asgs_h = self.engine and self.engine.assignments
    if asgs_h and type(asgs_h.get_city_roster) == "function" then
      for _, c in ipairs(st.cities) do
        if c.faction_id == st.player_faction then
          local okr, rr = pcall(asgs_h.get_city_roster, st, c.id)
          if okr and type(rr) == "table" then
            for _, row in ipairs(rr) do if row.idle then idle_tot = idle_tot + 1 end end
          end
        end
      end
    end
    local hint = (idle_tot > 0) and string.format("추천: 유휴 %d명 배정 [W/R]", idle_tot)
      or "추천: 외교[Y]·전쟁[V] 점검 후 턴 종료"
    g.text(x + w - 216, y + h - 56, hint, (idle_tot > 0) and COL_GOLD or COL_GREEN)
  end

  -- Tab strip
  local mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local mmy = tonumber(ctx and ctx.mouse_y) or -9999
  local tx = x + 14
  for _, t in ipairs(HUB_TAB_DEFS) do
    local active = (t.id == tab)
    local hov = (mmx >= tx and mmx < tx + 98 and mmy >= y + 36 and mmy <= y + 60)
    g.fill(tx, y + 36, 98, 24, (active or hov) and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
    g.rect(tx, y + 36, 98, 24, (active or hov) and COL_GOLD or COL_BORDER)
    g.text(tx + 14, y + 41, t.label, (active or hov) and COL_GOLD or COL_TEXT)
    tx = tx + 102
  end

  g.fill(x + 14, y + 66, w - 28, h - 130, COL_BG)
  g.rect(x + 14, y + 66, w - 28, h - 130, COL_BORDER)
  local cy = y + 74
  if tab == "domestic" then
    local asgs = self.engine and self.engine.assignments
    local roster = (cur and st and asgs and asgs.get_city_roster) and asgs.get_city_roster(st, cur.id) or {}
    local idle_n = 0
    for _, r_row in ipairs(roster) do if r_row.idle then idle_n = idle_n + 1 end end
    g.text(x + 18, cy, string.format("장수일람 요약: 총 %d명 · 유휴 %d명", #roster, idle_n), COL_GOLD)
    cy = cy + 24
    if cur then
      g.text(x + 18, cy, string.format("개발 %d  상업 %d  농업 %d  방어 %d  불안 %d",
        cur.dev or 0, cur.commerce or 0, cur.agri or 0, cur.defense or 0, cur.unrest or 0), COL_TEXT)
      cy = cy + 24
    end
    for i = 1, math.min(#roster, 8) do
      local row = roster[i]
      local tag = row.idle and "[유휴]" or (row.full_label or row.label or "?")
      local col = row.idle and COL_GOLD or COL_GREEN
      g.text(x + 22, cy, u8sub(string.format("%-4s", row.general_name or "?"), 4), COL_TEXT)
      g.text(x + 96, cy, u8sub(tag, 14), col)
      cy = cy + 20
    end
  elseif tab == "diplomacy" then
    g.text(x + 18, cy, "외교 현황 (Enter: 관계망 열기)", COL_GOLD)
    cy = cy + 24
    if st and st.factions then
      local fid = st.player_faction
      local dip = self.engine and self.engine.diplomacy
      local coal = self.engine and self.engine.coalition
      local fam = self.engine and self.engine.family
      for _, f in ipairs(st.factions) do
        if f.id ~= fid then
          local rel = (dip and dip.get_relation and dip.get_relation(st, fid, f.id))
            or (st.relations and st.relations[fid] and st.relations[fid][f.id]) or 0
          local ae = (coal and coal.get_ae) and coal.get_ae(st, fid, f.id) or 0
          local dkey = (fid and f.id) and ((fid < f.id) and (fid .. "|" .. f.id) or (f.id .. "|" .. fid)) or nil
          local mar_allied = dkey and st.diplomacy and st.diplomacy[dkey] and st.diplomacy[dkey].alliance and st.diplomacy[dkey].marriage_alliance == true
          local r_cw = (fam and fam.active_civil_wars and #fam.active_civil_wars(st, f.id) > 0) or false
          local extra = r_cw and " [내전!]" or (mar_allied and " [혼인동맹]" or "")
          local col = r_cw and COL_ENEMY or (mar_allied and COL_GOLD or COL_TEXT)
          g.text(x + 22, cy, string.format("%-6s 관계 %+d  AE %d%s", u8sub(f.name or f.id, 4), rel, ae, extra), col)
          cy = cy + 20
        end
      end
    end
  elseif tab == "military" then
    g.text(x + 18, cy, "군사 · 공성 현황 (Enter: 출진 선택)", COL_GOLD)
    cy = cy + 24
    if cur then
      g.text(x + 22, cy, string.format("현재 도시 병력 %d · 방어 %d", cur.troops or 0, cur.defense or 0), COL_TEXT)
      cy = cy + 22
    end
    local war = self.engine and self.engine.war
    local we = (war and war.exhaustion and st) and war.exhaustion(st, st.player_faction) or 0
    g.text(x + 22, cy, string.format("전쟁피로도: %.1f", tonumber(we) or 0), (we >= 10) and COL_ENEMY or COL_TEXT)
  elseif tab == "court" then
    g.text(x + 18, cy, "궁정 임명 · 정책 · 아이디어 (Enter: 정책 화면)", COL_GOLD)
    cy = cy + 24
    local fid = st and st.player_faction
    local court = (st and st.court and fid) and st.court[fid] or {}
    local dom = self.engine and self.engine.domain
    if dom and dom.OFFICES then
      for _, o in ipairs(dom.OFFICES) do
        local gid = court[o.key]
        local gobj = gid and self.engine.state.get_general(st, gid) or nil
        g.text(x + 22, cy, string.format("%s (%s +%d%%): %s",
          o.name, o.stat, math.floor(o.bonus * 100 + 0.5), gobj and gobj.name or "공석"), COL_TEXT)
        cy = cy + 22
      end
    end
    local pol = self.engine and self.engine.policies
    if pol and pol.get_stability and st then
      g.text(x + 22, cy + 8, string.format("국가 안정도: %+d", pol.get_stability(st, fid) or 0), COL_PLAYER)
      cy = cy + 30
    end
    -- C1-C5: CK dynastic / succession / marriage / ambition / chain summary
    g.line(x + 22, cy, x + w - 22, cy, COL_BORDER)
    cy = cy + 8
    local fam_m = self.engine and self.engine.family
    if fam_m and type(fam_m.heirs) == "function" and st and fid then
      local ranked = fam_m.heirs(st, fid)
      if ranked and ranked[1] and ranked[1].gen then
        local h1 = ranked[1]
        g.text(x + 22, cy, u8sub(string.format("후계 1순위: %s (%s · 명분 %d)",
          h1.gen.name or h1.id, h1.relation or "none", math.floor(h1.claim or 0)), 44), COL_GOLD)
        cy = cy + 20
      end
    end
    local mar_m = self.engine and self.engine.marriage
    local mar_n = (mar_m and mar_m.list and st and fid) and #mar_m.list(st, fid) or 0
    local ally_n = (mar_m and mar_m.active_alliances and st and fid) and #mar_m.active_alliances(st, fid) or 0
    local amb_m = self.engine and self.engine.ambition
    local risk_n = (amb_m and amb_m.at_risk and st and fid) and #amb_m.at_risk(st, fid, 55) or 0
    g.text(x + 22, cy, string.format("혼인 %d쌍 (동맹 %d)  ·  이탈 위험 %d명", mar_n, ally_n, risk_n),
      (risk_n > 0) and COL_ENEMY or COL_GREEN)
    cy = cy + 20
    local cw_list = (fam_m and fam_m.active_civil_wars and st and fid) and fam_m.active_civil_wars(st, fid) or {}
    if #cw_list > 0 then
      g.text(x + 22, cy, string.format("내전 진행 중 (%d턴 남음) — [T] 가문 화면", cw_list[1].turns_left or 0), COL_ENEMY)
      cy = cy + 20
    end
    local ec_m = self.engine and self.engine.event_chains
    if ec_m and type(ec_m.active) == "function" and st then
      local act = ec_m.active(st)
      if act and #act > 0 then
        g.text(x + 22, cy, u8sub("진행 연쇄 서사: " .. (act[1].title or act[1].chain_id), 44), COL_PLAYER)
      else
        g.text(x + 22, cy, "진행 연쇄 서사: 없음  ·  [T] 가문·혼인·야심", COL_MUTED)
      end
    end
  elseif tab == "missions" then
    g.text(x + 18, cy, "미션 · 결정", COL_GOLD)
    cy = cy + 24
    local mis = self.engine and self.engine.missions
    local list = (mis and mis.get_available and st) and mis.get_available(st, st.player_faction) or {}
    if #list == 0 then
      g.text(x + 22, cy, "진행 중인 미션 정보를 확인합니다.", COL_MUTED)
    else
      for i = 1, math.min(#list, 8) do
        local m = list[i]
        g.text(x + 22, cy, u8sub((m.title or m.name or m.id or "?"), 42), COL_TEXT)
        cy = cy + 20
      end
    end
  end

  -- Scroll range indicator inside content frame
  if scroll_hint ~= "" then
    g.text(x + w - 76, y + h - 62, scroll_hint, COL_MUTED)
  end

  -- Bottom action bar
  local by = y + h - 36
  local hov_r = (mmx >= x + 14 and mmx < x + 134 and mmy >= by and mmy <= by + 24)
  g.fill(x + 14, by, 120, 24, hov_r and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(x + 14, by, 120, 24, hov_r and COL_GOLD or COL_PLAYER)
  g.text(x + 26, by + 5, "장수일람 (R)", hov_r and COL_GOLD or COL_PLAYER)

  local hov_w = (mmx >= x + 142 and mmx < x + 262 and mmy >= by and mmy <= by + 24)
  g.fill(x + 142, by, 120, 24, hov_w and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(x + 142, by, 120, 24, hov_w and COL_GOLD or COL_GREEN)
  g.text(x + 150, by + 5, "유휴 자동배정(W)", hov_w and COL_GOLD or COL_GREEN)

  local hov_e = (mmx >= x + w - 216 and mmx < x + w - 108 and mmy >= by and mmy <= by + 24)
  g.fill(x + w - 216, by, 108, 24, hov_e and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(x + w - 216, by, 108, 24, COL_GOLD)
  g.text(x + w - 200, by + 5, "턴 종료 (Spc)", COL_GOLD)

  local hov_c = (mmx >= x + w - 100 and mmx < x + w - 14 and mmy >= by and mmy <= by + 24)
  g.fill(x + w - 100, by, 86, 24, hov_c and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(x + w - 100, by, 86, 24, hov_c and COL_GOLD or COL_BORDER)
  g.text(x + w - 84, by + 5, "닫기 (ESC)", hov_c and COL_TEXT or COL_MUTED)
end

function M:hit_end_confirm(mx, my)
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  local x, y, w, h = 130, 148, 380, 168
  local by = y + h - 42
  if my < by or my > by + 26 then return nil end
  if mx >= x + 22 and mx < x + 134 then return "roster" end
  if mx >= x + 144 and mx < x + 256 then return "confirm" end
  if mx >= x + 266 and mx < x + 358 then return "cancel" end
  return nil
end

function M:hit_briefing_roster(ctx, mx, my)
  local b = ctx and ctx.briefing
  if not b or (b.idle_count or 0) <= 0 then return false end
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  local x, y, w, h = 92, 68, 456, 336
  return (mx >= x + w - 266 and mx < x + w - 148 and my >= y + h - 40 and my <= y + h - 12)
end

function M:hit_briefing_next(mx, my)
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  local x, y, w, h = 92, 68, 456, 336
  return (mx >= x + w - 138 and mx < x + w - 20 and my >= y + h - 40 and my <= y + h - 12)
end

local function fmt_delta(v)
  v = tonumber(v) or 0
  if v > 0 then return "+" .. tostring(v), COL_GREEN end
  if v < 0 then return tostring(v), COL_ENEMY end
  return "0", COL_MUTED
end

local function draw_briefing_modal(self, g, ctx)
  local x, y, w, h = 92, 68, 456, 336
  local b = ctx and ctx.briefing or {}
  g.fill(x, y, w, h, COL_PANEL)
  g.rect(x, y, w, h, COL_GOLD)
  g.rect(x + 2, y + 2, w - 4, h - 4, COL_BORDER)

  local dg = tonumber(b.delta_gold) or 0
  local df = tonumber(b.delta_food) or 0
  local bal_lbl = (dg > 0 and df >= 0) and "흑자" or ((dg < 0 or df < 0) and "적자" or "균형")
  local bal_col = (bal_lbl == "흑자") and COL_GREEN or ((bal_lbl == "적자") and COL_ENEMY or COL_MUTED)
  g.text(x + 18, y + 14, string.format("%d년 %d월 결산 보고", b.year or 0, b.month or 0), COL_GOLD)
  g.text(x + w - 188, y + 14, "[" .. bal_lbl .. "]", bal_col)
  g.text(x + w - 126, y + 14,
    ((b.idle_count or 0) > 0) and string.format("유휴 %d명", b.idle_count or 0) or "배치 완료",
    ((b.idle_count or 0) > 0) and COL_GOLD or COL_GREEN)
  g.line(x + 14, y + 36, x + w - 14, y + 36, COL_BORDER)

  local metrics = {
    { "금", b.delta_gold or 0 },
    { "식량", b.delta_food or 0 },
    { "병력", b.delta_troops or 0 },
    { "인구", b.delta_pop or 0 },
    { "불안", b.delta_unrest or 0 },
  }
  local mx = x + 16
  for _, m in ipairs(metrics) do
    local ds, dcol = fmt_delta(m[2])
    g.fill(mx, y + 43, 80, 42, COL_PANEL_ALT)
    g.rect(mx, y + 43, 80, 42, COL_BORDER)
    g.text(mx + 6, y + 48, m[1], COL_MUTED)
    g.text(mx + 6, y + 66, ds, dcol)
    mx = mx + 86
  end

  g.line(x + 14, y + 92, x + w - 14, y + 92, COL_BORDER)
  g.text(x + 18, y + 98, "완료된 임무", COL_GOLD)
  g.fill(x + 16, y + 116, w - 32, 128, COL_BG)
  g.rect(x + 16, y + 116, w - 32, 128, COL_BORDER)
  local ry = y + 122
  local reps = b.reports or {}
  if #reps == 0 then
    g.text(x + 22, ry, "완료된 내정 임무가 없습니다.", COL_MUTED)
    ry = ry + 20
  else
    for i = 1, math.min(#reps, 6) do
      local rep = reps[i]
      local line = rep.msg or string.format("[%s] %s +%d", rep.city_name or "?", rep.full_label or rep.label or "?", rep.delta or 0)
      g.text(x + 22, ry, u8sub(line, 52), COL_TEXT)
      ry = ry + 20
    end
  end

  g.line(x + 14, y + h - 88, x + w - 14, y + h - 88, COL_BORDER)
  local ev_cnt = (type(b.events) == "table") and #b.events or 0
  g.text(x + 18, y + h - 78, string.format("사건 %d건 · AI 행동 %d건", ev_cnt, b.ai_actions or 0), COL_PLAYER)
  -- C10b: CK dynastic health summary in monthly briefing
  local st_b = ctx and ctx.st
  local pf_b = st_b and st_b.player_faction
  if st_b and pf_b then
    local leg_b = (st_b.faction_legitimacy and st_b.faction_legitimacy[pf_b]) or 70
    local risk_b = (self.engine and self.engine.ambition and self.engine.ambition.at_risk)
      and #self.engine.ambition.at_risk(st_b, pf_b, 60) or 0
    local ch_b = (self.engine and self.engine.event_chains and self.engine.event_chains.active)
      and #self.engine.event_chains.active(st_b) or 0
    g.text(x + w - 216, y + h - 78,
      string.format("명분 %d · 위험 %d · 서사 %d", math.floor(tonumber(leg_b) or 70), risk_b, ch_b),
      (risk_b > 0) and COL_ENEMY or COL_GOLD)
  end
  -- UX_PROGRESSION_UI: Clear next-action hint summarizing what to do next
  local next_hint = ((b.idle_count or 0) > 0)
    and string.format("다음 추천: 유휴 장수 %d명 임무 배정 ([유휴N]/W)", b.idle_count or 0)
    or "다음 추천: 허브([U])에서 외교·미션·전쟁 기회를 점검하세요."
  g.text(x + 18, y + h - 58, u8sub(next_hint, 52), COL_GREEN)

  local mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local mmy = tonumber(ctx and ctx.mouse_y) or -9999
  -- Optional direct jump to 장수일람 when idle officers remain
  if (b.idle_count or 0) > 0 then
    local rx, rby, rw, rh = x + w - 266, y + h - 40, 118, 28
    local hov_r = (mmx >= rx and mmx < rx + rw and mmy >= rby and mmy <= rby + rh)
    g.fill(rx, rby, rw, rh, hov_r and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
    g.rect(rx, rby, rw, rh, hov_r and COL_GOLD or COL_PLAYER)
    g.text(rx + 12, rby + 7, "유휴장수 (R)", hov_r and COL_GOLD or COL_PLAYER)
  end
  -- Next button
  local bx, by, bw, bh = x + w - 138, y + h - 40, 118, 28
  local hov_n = (mmx >= bx and mmx < bx + bw and mmy >= by and mmy <= by + bh)
  g.fill(bx, by, bw, bh, hov_n and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(bx, by, bw, bh, COL_GOLD)
  g.text(bx + 18, by + 7, "다음 (Enter)", COL_GOLD)
  g.text(x + 18, y + h - 32, "[Enter/Space/클릭] 행동 단계로 이동", COL_MUTED)
end

local function war_factions_list(engine, st)
  if not st or not st.factions then return {} end
  local out = {}
  for _, f in ipairs(st.factions) do
    if f.id ~= st.player_faction then
      local cs = (engine and engine.state and engine.state.faction_cities) and engine.state.faction_cities(st, f.id) or {}
      if #cs > 0 then out[#out + 1] = { fac = f, cities = #cs } end
    end
  end
  return out
end

-- UX_NOTIF_FEED: Recent notifications / alerts history feed
function M:hit_notif_row(ctx, mx, my)
  local st = ctx and ctx.st
  local logs = (st and type(st.logs) == "table") and st.logs or {}
  if #logs == 0 then return nil end
  local x, y, w = 56, 52, 528
  local ridx = self:hit_list_row(mx, my, x + 16, y + 46, w - 32, 24, 11)
  if not ridx then return nil end
  local scroll = math.max(0, (ctx and ctx.notif_scroll) or 0)
  local idx = (#logs - scroll) - (ridx - 1)
  if idx < 1 or idx > #logs then return nil end
  return tostring(logs[idx] or "")
end

local function draw_notif_feed_modal(g, ctx)
  local x, y, w, h = 56, 52, 528, 372
  local st = ctx and ctx.st
  local logs = (st and type(st.logs) == "table") and st.logs or {}
  local scroll = math.max(0, (ctx and ctx.notif_scroll) or 0)
  g.fill(x, y, w, h, COL_PANEL)
  g.rect(x, y, w, h, COL_GOLD)
  g.rect(x + 2, y + 2, w - 4, h - 4, COL_BORDER)
  g.text(x + 18, y + 14, string.format("알림 · 사건 기록 피드 (%d건)", #logs), COL_GOLD)
  g.line(x + 14, y + 36, x + w - 14, y + 36, COL_BORDER)

  g.fill(x + 12, y + 42, w - 24, 286, COL_BG)
  g.rect(x + 12, y + 42, w - 24, 286, COL_BORDER)
  local show = 11
  local last_idx = math.max(0, #logs - scroll)
  local ry = y + 48
  local mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local mmy = tonumber(ctx and ctx.mouse_y) or -9999
  if #logs == 0 then
    g.text(x + 22, ry, "아직 기록된 알림이 없습니다.", COL_MUTED)
  else
    for i = 0, show - 1 do
      local idx = last_idx - i
      if idx < 1 then break end
      local line = tostring(logs[idx] or "")
      local hov = (mmx >= x + 16 and mmx < x + w - 16 and mmy >= ry - 2 and mmy < ry + 20)
      if hov then
        g.fill(x + 16, ry - 2, w - 32, 22, COL_HILITE or COL_BORDER)
        g.rect(x + 16, ry - 2, w - 32, 22, COL_GOLD)
      elseif i % 2 == 1 then
        g.fill(x + 16, ry - 2, w - 32, 22, COL_PANEL_ALT)
      end
      local col = COL_TEXT
      if line:find("대성공", 1, true) or line:find("동맹", 1, true) or line:find("평정", 1, true) or line:find("포상", 1, true) or line:find("내전종결", 1, true) then
        col = COL_GREEN
      elseif line:find("함락", 1, true) or line:find("공격", 1, true) or line:find("음모", 1, true) or line:find("찬탈", 1, true) or line:find("내전", 1, true) then
        col = COL_ENEMY
      elseif line:find("혼인", 1, true) or line:find("외교", 1, true) then
        col = COL_GOLD
      elseif line:find("자율", 1, true) or line:find("서사", 1, true) then
        col = COL_PLAYER
      end
      g.text(x + 22, ry + 2, u8sub(line, 56), col)
      ry = ry + 24
    end
  end

  if #logs > show then
    local shown_hi = last_idx
    local shown_lo = math.max(1, last_idx - show + 1)
    g.text(x + w - 92, y + 14, string.format("%d-%d/%d", shown_lo, shown_hi, #logs), COL_MUTED)
  end
  g.text(x + 18, y + h - 32, "[↑/↓/휠] 스크롤   [ESC/우클릭/클릭] 닫기", COL_MUTED)
end

-- UX_SETTINGS_SAVE: Quick Settings / Save-Load screen
function M:hit_settings(mx, my)
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  local x, y, w, h = 110, 76, 420, 316
  local ridx = self:hit_list_row(mx, my, x + 20, y + 58, w - 40, 34, 5)
  if ridx then return ridx end
  if mx >= x + w - 126 and mx < x + w - 20 and my >= y + h - 42 and my <= y + h - 18 then
    return "close"
  end
  return nil
end

local function draw_settings_modal(g, ctx)
  local x, y, w, h = 110, 76, 420, 316
  local st = ctx and ctx.st
  local sa_on = not (st and st.settings and st.settings.scene_art == false)
  local sp = (ctx and ctx.anim_speed)
  if sp == nil then sp = 1 end
  local sp_lbl = (sp == 0) and "스킵" or (tostring(sp) .. "x")
  local ic_on = not (ctx and ctx.idle_confirm == false)
  local rows = {
    { "삽화 이벤트 표시", sa_on and "켜짐" or "꺼짐", sa_on and COL_GREEN or COL_MUTED },
    { "전황 연출 속도",   sp_lbl, (sp == 0) and COL_GOLD or COL_PLAYER },
    { "턴종료 유휴 확인", ic_on and "켜짐" or "꺼짐", ic_on and COL_GREEN or COL_MUTED },
    { "빠른 저장",        "슬롯 1", COL_GOLD },
    { "불러오기",         "슬롯 목록", COL_PLAYER },
  }
  local sel = math.max(1, math.min(5, (ctx and ctx.settings_idx) or 1))
  g.fill(x, y, w, h, COL_PANEL)
  g.rect(x, y, w, h, COL_GOLD)
  g.rect(x + 2, y + 2, w - 4, h - 4, COL_BORDER)
  g.text(x + 18, y + 16, "설정 · 저장 / 불러오기", COL_GOLD)
  g.line(x + 16, y + 40, x + w - 16, y + 40, COL_BORDER)

  local mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local mmy = tonumber(ctx and ctx.mouse_y) or -9999
  local ry = y + 58
  for i, row in ipairs(rows) do
    local is_sel = (i == sel)
    local hov = (mmx >= x + 20 and mmx < x + w - 20 and mmy >= ry - 1 and mmy < ry + 29)
    if is_sel or hov then
      g.fill(x + 20, ry - 1, w - 40, 30, COL_HILITE or COL_BORDER)
      if hov then g.rect(x + 20, ry - 1, w - 40, 30, COL_GOLD) end
    elseif i % 2 == 1 then
      g.fill(x + 20, ry - 1, w - 40, 30, COL_PANEL_ALT)
    end
    g.text(x + 28, ry + 7, (is_sel and ">" or " ") .. row[1], hov and COL_GOLD or COL_TEXT)
    g.text(x + w - 110, ry + 7, row[2], row[3])
    ry = ry + 34
  end

  g.text(x + 20, y + h - 37, "[↑/↓/클릭] 선택 · [Enter] 토글/실행", COL_MUTED)
  local hov_close = (mmx >= x + w - 126 and mmx < x + w - 20 and mmy >= y + h - 42 and mmy <= y + h - 18)
  g.fill(x + w - 126, y + h - 42, 106, 24, hov_close and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(x + w - 126, y + h - 42, 106, 24, hov_close and COL_GOLD or COL_BORDER)
  g.text(x + w - 102, y + h - 37, "ESC 닫기", hov_close and COL_GOLD or COL_MUTED)
end

-- C7: Interactive Family / Marriage / Ambition / Event-Chain Modal (T key)
local FAMILY_TAB_DEFS = {
  { id = "heirs",    label = "후계·명분" },
  { id = "marriage", label = "혼인·동맹" },
  { id = "ambition", label = "야심·포상" },
  { id = "chains",   label = "연쇄 서사" },
}

function M:hit_family_screen(ctx, mx, my)
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  local x, y, w, h = 48, 44, 544, 388
  -- Tab strip
  if my >= y + 36 and my <= y + 60 then
    local tx = x + 16
    for _, t in ipairs(FAMILY_TAB_DEFS) do
      if mx >= tx and mx < tx + 124 then return "tab", t.id end
      tx = tx + 128
    end
  end
  -- Bottom buttons
  local by = y + h - 38
  if my >= by and my <= by + 24 then
    if mx >= x + 16 and mx < x + 196 then return "action", "primary" end
    if mx >= x + 206 and mx < x + 366 then return "action", "secondary" end
    if mx >= x + w - 126 and mx < x + w - 16 then return "action", "close" end
  end
  -- Heirs tab rows shift down +24 when civil war banner is active, adjusted for scroll window
  if ctx and ctx.family_tab == "heirs" and ctx.st then
    local fam = self.engine and self.engine.family
    local cws = (fam and fam.active_civil_wars and ctx.st.player_faction) and fam.active_civil_wars(ctx.st, ctx.st.player_faction) or {}
    local start_y = y + 72
    if #cws > 0 then
      if mx >= x + 18 and mx < x + w - 18 and my >= y + 72 and my <= y + 92 then
        return "pacify"
      end
      start_y = y + 96
    end
    local ridx = self:hit_list_row(mx, my, x + 16, start_y, w - 32, 26, 9)
    if ridx then
      local list = (fam and fam.heirs and ctx.st.player_faction) and fam.heirs(ctx.st, ctx.st.player_faction) or {}
      local s = math.min(math.max(1, ctx.family_idx or 1), math.max(1, #list))
      local first = math.max(1, math.min(s - 8, math.max(1, #list - 8)))
      local abs_idx = first + ridx - 1
      if abs_idx <= #list then return "row", abs_idx end
    end
    return nil
  end
  -- Marriage tab candidate rows shift down below header + active marriages list, adjusted for 5-row scroll window
  if ctx and ctx.family_tab == "marriage" and ctx.st then
    local mar = self.engine and self.engine.marriage
    local active = (mar and mar.list and ctx.st.player_faction) and mar.list(ctx.st, ctx.st.player_faction) or {}
    local start_y = y + 72 + 24
    if #active > 0 then
      start_y = start_y + math.min(#active, 4) * 22 + 10
    end
    local ridx = self:hit_list_row(mx, my, x + 16, start_y, w - 32, 24, 5)
    if ridx then
      local is_other = (ctx.marriage_scope == "other")
      local cands = (mar and mar.candidates and ctx.st.player_faction)
        and mar.candidates(ctx.st, ctx.st.player_faction, is_other and { gender = "F", other_factions = true } or { gender = "F", same_faction = true }) or {}
      local s = math.min(math.max(1, ctx.family_idx or 1), math.max(1, #cands))
      local first = math.max(1, math.min(s - 4, math.max(1, #cands - 4)))
      local abs_idx = first + ridx - 1
      if abs_idx <= #cands then return "row", abs_idx end
    end
    return nil
  end
  -- Choice cards when chains tab has an active chain
  if ctx and ctx.family_tab == "chains" and ctx.st then
    local ec = self.engine and self.engine.event_chains
    local active = (ec and ec.active) and ec.active(ctx.st) or {}
    if active and #active > 0 then
      local step = ec.current_step and ec.current_step(ctx.st, active[1].chain_id) or nil
      if step and step.choices then
        local cy = y + 72 + 32 + (step.text and 26 or 0)
        for i = 1, #step.choices do
          if mx >= x + 22 and mx < x + w - 22 and my >= cy and my <= cy + 28 then
            return "choice", i
          end
          cy = cy + 34
        end
      end
    end
  end
  -- Catalog rows when chains tab has no active chain (offset +28 for header line, adjusted for scroll window)
  if ctx and ctx.family_tab == "chains" and ctx.st then
    local ec = self.engine and self.engine.event_chains
    local active = (ec and ec.active) and ec.active(ctx.st) or {}
    if not active or #active == 0 then
      local ridx = self:hit_list_row(mx, my, x + 16, y + 100, w - 32, 26, 6)
      if ridx then
        local cat = (ec and ec.catalog) and ec.catalog() or {}
        local s = math.min(math.max(1, ctx.family_idx or 1), math.max(1, #cat))
        local first = math.max(1, math.min(s - 5, math.max(1, #cat - 5)))
        local abs_idx = first + ridx - 1
        if abs_idx <= #cat then return "row", abs_idx end
      end
      return nil
    end
  end
  -- Ambition tab rows adjusted for sliding 9-row scroll window
  if ctx and ctx.family_tab == "ambition" and ctx.st then
    local ridx = self:hit_list_row(mx, my, x + 16, y + 72, w - 32, 26, 9)
    if ridx then
      local amb = self.engine and self.engine.ambition
      local list = (amb and amb.at_risk and ctx.st.player_faction) and amb.at_risk(ctx.st, ctx.st.player_faction, 0) or {}
      local s = math.min(math.max(1, ctx.family_idx or 1), math.max(1, #list))
      local first = math.max(1, math.min(s - 8, math.max(1, #list - 8)))
      local abs_idx = first + ridx - 1
      if abs_idx <= #list then return "row", abs_idx end
    end
    return nil
  end
  -- Rows
  local ridx = self:hit_list_row(mx, my, x + 16, y + 72, w - 32, 26, 9)
  if ridx then return "row", ridx end
  return nil
end

local function draw_family_screen_modal(self, g, ctx)
  local x, y, w, h = 48, 44, 544, 388
  local st = ctx and ctx.st
  local pf = st and st.player_faction
  local tab = (ctx and ctx.family_tab) or "heirs"
  local sel = math.max(1, (ctx and ctx.family_idx) or 1)
  local mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local mmy = tonumber(ctx and ctx.mouse_y) or -9999

  g.fill(x, y, w, h, COL_PANEL)
  g.rect(x, y, w, h, COL_GOLD)
  g.rect(x + 2, y + 2, w - 4, h - 4, COL_BORDER)
  local leg = (st and st.faction_legitimacy and pf and st.faction_legitimacy[pf]) or 70
  g.text(x + 18, y + 12, "가문 · 혼인 · 야심 · 서사", COL_GOLD)
  local fam_hdr = self.engine and self.engine.family
  if fam_hdr and type(fam_hdr.clan_summary) == "function" and st and pf then
    local cs = fam_hdr.clan_summary(st, pf)
    local fac_h = get_faction(st, pf)
    local r_obj = (fac_h and fac_h.ruler_id and self.engine and self.engine.state and self.engine.state.get_general) and self.engine.state.get_general(st, fac_h.ruler_id) or nil
    local h_txt = (r_obj and ("군주 " .. u8sub(r_obj.name or "?", 4) .. " · ") or "")
      .. string.format("일족 %d · 기혼 %d", cs.members or 0, cs.married or 0)
    if (cs.civil_wars or 0) > 0 then h_txt = h_txt .. string.format(" · 내전 %d", cs.civil_wars) end
    g.text(x + 196, y + 12, u8sub(h_txt, 38), (cs.civil_wars or 0) > 0 and COL_ENEMY or COL_MUTED)
  end
  g.text(x + w - 120, y + 12, string.format("명분 %d/100", math.floor(tonumber(leg) or 70)),
    (leg >= 60) and COL_GREEN or ((leg < 35) and COL_ENEMY or COL_PLAYER))

  -- Tabs
  local tx = x + 16
  for _, t in ipairs(FAMILY_TAB_DEFS) do
    local act = (t.id == tab)
    local hov = (mmx >= tx and mmx < tx + 124 and mmy >= y + 36 and mmy <= y + 60)
    g.fill(tx, y + 36, 124, 24, (act or hov) and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
    g.rect(tx, y + 36, 124, 24, (act or hov) and COL_GOLD or COL_BORDER)
    g.text(tx + 22, y + 41, t.label, (act or hov) and COL_GOLD or COL_TEXT)
    tx = tx + 128
  end

  -- Content frame
  g.fill(x + 14, y + 66, w - 28, h - 114, COL_BG)
  g.rect(x + 14, y + 66, w - 28, h - 114, COL_BORDER)

  local primary_lbl = "1/Enter 실행"
  local secondary_lbl = ""
  local scroll_hint = ""
  local ry = y + 72

  if tab == "heirs" then
    primary_lbl = "1/Enter 찬탈(내전)"
    secondary_lbl = "2 명분 부여(+15)"
    local fam = self.engine and self.engine.family
    local cws = (fam and fam.active_civil_wars and st and pf) and fam.active_civil_wars(st, pf) or {}
    if #cws > 0 then
      local hov_cw = (mmx >= x + 18 and mmx < x + w - 18 and mmy >= ry and mmy <= ry + 20)
      g.fill(x + 18, ry, w - 36, 20, hov_cw and (COL_HILITE or COL_BORDER) or COL_WARN_BG)
      g.rect(x + 18, ry, w - 36, 20, hov_cw and COL_GOLD or COL_ENEMY)
      g.text(x + 26, ry + 2, string.format("⚠ 내전 진행 중 (%s) · 잔여 %d턴  [클릭/P] 평정 500G", cws[1].war_kind or "civil_war", cws[1].turns_left or 0), hov_cw and COL_GOLD or COL_ENEMY)
      ry = ry + 24
    end
    local list = (fam and fam.heirs and st and pf) and fam.heirs(st, pf) or {}
    if #list == 0 then
      g.text(x + 24, ry + 8, "후계 후보가 없습니다.", COL_MUTED)
    else
      local s = math.min(sel, #list)
      local first = math.max(1, math.min(s - 8, math.max(1, #list - 8)))
      local last = math.min(#list, first + 8)
      if #list > 9 then scroll_hint = string.format("%d-%d/%d", first, last, #list) end
      for i = first, last do
        local h_row = list[i]
        local is_sel = (i == s)
        local hov = (mmx >= x + 16 and mmx < x + w - 16 and mmy >= ry - 1 and mmy < ry + 25)
        if is_sel or hov then
          g.fill(x + 16, ry - 1, w - 32, 25, COL_HILITE or COL_BORDER)
          if hov then g.rect(x + 16, ry - 1, w - 32, 25, COL_GOLD) end
        elseif (i - first) % 2 == 1 then
          g.fill(x + 16, ry - 1, w - 32, 25, COL_PANEL_ALT)
        end
        local gname = h_row.gen and h_row.gen.name or h_row.id
        local rel_c = (h_row.relation == "child" or h_row.relation == "sibling") and COL_GREEN
          or ((h_row.is_usurper) and COL_ENEMY or COL_PLAYER)
        g.text(x + 22, ry + 4, (is_sel and ">" or " ") .. u8sub(gname, 5), hov and COL_GOLD or COL_TEXT)
        g.text(x + 132, ry + 4, u8sub(h_row.relation or "none", 12), rel_c)
        g.text(x + 280, ry + 4, string.format("명분 %d", math.floor(h_row.claim or 0)), COL_GOLD)
        g.text(x + 380, ry + 4, string.format("통솔 %d · 충성 %d",
          (h_row.gen and h_row.gen.stats and h_row.gen.stats.ldr) or 0,
          (h_row.gen and h_row.gen.loyalty) or 0), COL_MUTED)
        ry = ry + 26
      end
    end
  elseif tab == "marriage" then
    local m_scope = (ctx and ctx.marriage_scope) or "same"
    local is_other = (m_scope == "other")
    primary_lbl = is_other and "1/Enter 동맹혼인" or "1/Enter 혼인 성사"
    secondary_lbl = "2 파기 · 3 전환"
    local mar = self.engine and self.engine.marriage
    local active = (mar and mar.list and st and pf) and mar.list(st, pf) or {}
    local cands = (mar and mar.candidates and st and pf)
      and mar.candidates(st, pf, is_other and { gender = "F", other_factions = true } or { gender = "F", same_faction = true }) or {}
    g.text(x + 22, ry + 2, string.format("[%s] 활성 혼인 %d쌍 · 후보 %d명 (3: 타국/자국 전환)",
      is_other and "타국 동맹" or "자국 혼인", #active, #cands), COL_GOLD)
    ry = ry + 24
    if #active > 0 then
      for i = 1, math.min(#active, 4) do
        local m = active[i]
        local tag = m.alliance_formed and " [동맹]" or (m.cross_faction and " [타국]" or "")
        g.text(x + 24, ry + 2, u8sub(string.format("%s ↔ %s%s", m.a_name or m.a_id, m.b_name or m.b_id, tag), 44), COL_GREEN)
        ry = ry + 22
      end
      g.line(x + 20, ry + 2, x + w - 20, ry + 2, COL_BORDER)
      ry = ry + 10
    end
    local s_m = math.min(sel, math.max(1, #cands))
    local first_m = math.max(1, math.min(s_m - 4, math.max(1, #cands - 4)))
    local last_m = math.min(#cands, first_m + 4)
    if #cands > 5 then scroll_hint = string.format("%d-%d/%d", first_m, last_m, #cands) end
    for i = first_m, last_m do
      local cg = cands[i]
      local is_sel = (i == s_m)
      local hov = (mmx >= x + 16 and mmx < x + w - 16 and mmy >= ry - 1 and mmy < ry + 24)
      if is_sel or hov then
        g.fill(x + 16, ry - 1, w - 32, 24, COL_HILITE or COL_BORDER)
        if hov then g.rect(x + 16, ry - 1, w - 32, 24, COL_GOLD) end
      elseif (i - first_m) % 2 == 1 then
        g.fill(x + 16, ry - 1, w - 32, 24, COL_PANEL_ALT)
      end
      local f_obj = is_other and st and get_faction(st, cg.faction_id) or nil
      local f_tag = f_obj and (" [" .. u8sub(f_obj.name or cg.faction_id, 2) .. "]") or " (미혼)"
      g.text(x + 24, ry + 3, (is_sel and ">" or " ") .. u8sub(cg.name or cg.id, 6) .. f_tag,
        (is_sel or hov) and COL_GOLD or (is_other and (FACTION_COLORS[cg.faction_id] or COL_TEXT) or COL_TEXT))
      g.text(x + 310, ry + 3, string.format("매력 %d · 정치 %d",
        (cg.stats and cg.stats.cha) or 0, (cg.stats and cg.stats.pol) or 0), COL_MUTED)
      ry = ry + 24
    end
  elseif tab == "ambition" then
    primary_lbl = "1/Enter 포상(200G)"
    local amb = self.engine and self.engine.ambition
    local list = (amb and amb.at_risk and st and pf) and amb.at_risk(st, pf, 0) or {}
    if #list == 0 then
      g.text(x + 24, ry + 8, "표시할 장수가 없습니다.", COL_MUTED)
    else
      local s = math.min(sel, #list)
      local first = math.max(1, math.min(s - 8, math.max(1, #list - 8)))
      local last = math.min(#list, first + 8)
      if #list > 9 then scroll_hint = string.format("%d-%d/%d", first, last, #list) end
      for i = first, last do
        local row = list[i]
        local is_sel = (i == s)
        local hov = (mmx >= x + 16 and mmx < x + w - 16 and mmy >= ry - 1 and mmy < ry + 25)
        if is_sel or hov then
          g.fill(x + 16, ry - 1, w - 32, 25, COL_HILITE or COL_BORDER)
          if hov then g.rect(x + 16, ry - 1, w - 32, 25, COL_GOLD) end
        elseif (i - first) % 2 == 1 then
          g.fill(x + 16, ry - 1, w - 32, 25, COL_PANEL_ALT)
        end
        local rcol = (row.betrayal_risk >= 60) and COL_ENEMY or ((row.betrayal_risk >= 35) and COL_GOLD or COL_GREEN)
        g.text(x + 22, ry + 4, (is_sel and ">" or " ") .. u8sub(row.name or row.id, 5), hov and COL_GOLD or COL_TEXT)
        g.text(x + 132, ry + 4, string.format("야심 %d (%s)", row.ambition or 0, row.goal or "-"), COL_PLAYER)
        g.text(x + 300, ry + 4, string.format("총애 %d · 충성 %d", row.favor or 0, row.loyalty or 0), COL_MUTED)
        g.text(x + w - 98, ry + 4, string.format("위험 %d%%", row.betrayal_risk or 0), rcol)
        ry = ry + 26
      end
    end
  elseif tab == "chains" then
    local ec = self.engine and self.engine.event_chains
    local active = (ec and ec.active and st) and ec.active(st) or {}
    if active and #active > 0 then
      local cur_c = active[1]
      local step, def = ec.current_step(st, cur_c.chain_id)
      primary_lbl = "1 선택지 1"
      secondary_lbl = (step and step.choices and #step.choices >= 2) and "2 선택지 2" or ""
      g.text(x + 24, ry + 6, u8sub((def and def.title or cur_c.chain_id) .. " — " .. (step and step.title or ""), 48), COL_GOLD)
      ry = ry + 32
      if step and step.text then
        g.text(x + 24, ry, u8sub(step.text, 52), COL_TEXT)
        ry = ry + 26
      end
      if step and step.choices then
        for i, ch in ipairs(step.choices) do
          local hov_ch = (mmx >= x + 22 and mmx < x + w - 22 and mmy >= ry and mmy <= ry + 28)
          g.fill(x + 22, ry, w - 44, 28, hov_ch and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
          g.rect(x + 22, ry, w - 44, 28, (hov_ch or i == 1) and COL_GOLD or COL_PLAYER)
          g.text(x + 32, ry + 6, string.format("[%d] %s", i, u8sub(ch.label or "", 44)), (hov_ch or i == 1) and COL_GOLD or COL_TEXT)
          ry = ry + 34
        end
      end
    else
      primary_lbl = "1/Enter 서사 시작"
      local cat = (ec and ec.catalog) and ec.catalog() or {}
      local hist = (ec and ec.history and st) and ec.history(st) or {}
      local done_map = {}
      for _, hrec in ipairs(hist) do
        if hrec and hrec.chain_id then done_map[hrec.chain_id] = true end
      end
      local done_cnt = 0
      for _ in pairs(done_map) do done_cnt = done_cnt + 1 end
      g.text(x + 24, ry + 4, string.format("완료 %d / %d · 진행 중인 연쇄 서사 없음 — 아래에서 시작:", done_cnt, #cat), COL_MUTED)
      ry = ry + 28
      local s = math.min(sel, math.max(1, #cat))
      local first = math.max(1, math.min(s - 5, math.max(1, #cat - 5)))
      local last = math.min(#cat, first + 5)
      if #cat > 6 then scroll_hint = string.format("%d-%d/%d", first, last, #cat) end
      for i = first, last do
        local d = cat[i]
        local is_sel = (i == s)
        local is_done = done_map[d.id] == true
        local hov = (mmx >= x + 16 and mmx < x + w - 16 and mmy >= ry - 1 and mmy < ry + 25)
        if is_sel or hov then
          g.fill(x + 16, ry - 1, w - 32, 25, COL_HILITE or COL_BORDER)
          if hov then g.rect(x + 16, ry - 1, w - 32, 25, COL_GOLD) end
        elseif (i - first) % 2 == 1 then
          g.fill(x + 16, ry - 1, w - 32, 25, COL_PANEL_ALT)
        end
        local badge = is_done and " [완료]" or ""
        g.text(x + 24, ry + 4, (is_sel and ">" or " ") .. u8sub((d.title or d.id) .. " [" .. (d.category or "") .. "]" .. badge, 44),
          (is_sel or hov) and COL_GOLD or (is_done and COL_GREEN or COL_TEXT))
        ry = ry + 26
      end
    end
  end

  -- Scroll range indicator inside content frame
  if scroll_hint ~= "" then
    g.text(x + w - 76, y + h - 62, scroll_hint, COL_MUTED)
  end

  -- Bottom action bar
  local by = y + h - 38
  local hov_p = (mmx >= x + 16 and mmx < x + 196 and mmy >= by and mmy <= by + 24)
  g.fill(x + 16, by, 180, 24, hov_p and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(x + 16, by, 180, 24, COL_GOLD)
  g.text(x + 24, by + 5, u8sub(primary_lbl, 20), COL_GOLD)

  if secondary_lbl ~= "" then
    local hov_s = (mmx >= x + 206 and mmx < x + 366 and mmy >= by and mmy <= by + 24)
    g.fill(x + 206, by, 160, 24, hov_s and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
    g.rect(x + 206, by, 160, 24, hov_s and COL_GOLD or COL_PLAYER)
    g.text(x + 216, by + 5, u8sub(secondary_lbl, 18), hov_s and COL_GOLD or COL_PLAYER)
  end

  local hov_c = (mmx >= x + w - 126 and mmx < x + w - 16 and mmy >= by and mmy <= by + 24)
  g.fill(x + w - 126, by, 110, 24, hov_c and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(x + w - 126, by, 110, 24, hov_c and COL_GOLD or COL_BORDER)
  g.text(x + w - 102, by + 5, "ESC 닫기", hov_c and COL_GOLD or COL_MUTED)
end

-- UX_INSTITUTIONS: Institutions / Tech Spread screen
function M:hit_inst_screen(ctx, mx, my)
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  local x, y, w, h = 56, 56, 528, 360
  local inst = self.engine and self.engine.institutions
  local list = (inst and inst.list and ctx and ctx.st) and inst.list(ctx.st, ctx.st.player_faction) or {}
  local ridx = self:hit_list_row(mx, my, x + 16, y + 66, w - 32, 32, math.min(#list, 7))
  if ridx then return "row", ridx end
  local by = y + h - 38
  if my >= by and my <= by + 24 then
    if mx >= x + 16 and mx < x + 166 then return "action", "embrace" end
    if mx >= x + w - 126 and mx < x + w - 16 then return "action", "close" end
  end
  return nil
end

local function draw_inst_screen_modal(self, g, ctx)
  local x, y, w, h = 56, 56, 528, 360
  local st = ctx and ctx.st
  local pf = st and st.player_faction
  local inst = self.engine and self.engine.institutions
  local list = (inst and inst.list and st) and inst.list(st, pf) or {}

  g.fill(x, y, w, h, COL_PANEL)
  g.rect(x, y, w, h, COL_GOLD)
  g.rect(x + 2, y + 2, w - 4, h - 4, COL_BORDER)
  local emb_cnt = 0
  for _, it in ipairs(list) do if it.embraced == true then emb_cnt = emb_cnt + 1 end end
  g.text(x + 18, y + 14, "제도 · 기술 전파", COL_GOLD)
  g.text(x + w - 120, y + 14, string.format("수용 %d/%d", emb_cnt, #list), (emb_cnt > 0) and COL_GREEN or COL_MUTED)
  g.line(x + 14, y + 36, x + w - 14, y + 36, COL_BORDER)
  g.text(x + 20, y + 44, "제도명               전파율          상태", COL_MUTED)

  local mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local mmy = tonumber(ctx and ctx.mouse_y) or -9999
  local sel = math.max(1, math.min(math.max(1, #list), (ctx and ctx.inst_idx) or 1))
  local ry = y + 66
  if #list == 0 then
    g.text(x + 22, ry + 8, "표시할 제도 정보가 없습니다.", COL_MUTED)
  end
  for i = 1, math.min(#list, 7) do
    local it = list[i]
    local is_sel = (i == sel)
    local hov = (mmx >= x + 16 and mmx < x + w - 16 and mmy >= ry - 1 and mmy < ry + 29)
    if is_sel or hov then
      g.fill(x + 16, ry - 1, w - 32, 30, COL_HILITE or COL_BORDER)
      if hov then g.rect(x + 16, ry - 1, w - 32, 30, COL_GOLD) end
    elseif i % 2 == 1 then
      g.fill(x + 16, ry - 1, w - 32, 30, COL_PANEL_ALT)
    end
    local pct = math.max(0, math.min(100, math.floor(tonumber(it.progress or it.spread) or 0)))
    local emb = (it.embraced == true)
    g.text(x + 20, ry + 7, (is_sel and ">" or " ") .. u8sub(it.name or it.id or "?", 12), hov and COL_GOLD or COL_TEXT)
    -- Progress bar
    g.fill(x + 168, ry + 9, 130, 12, COL_BG)
    local fw = math.floor(130 * pct / 100)
    if fw > 0 then g.fill(x + 168, ry + 9, fw, 12, emb and COL_GREEN or COL_PLAYER) end
    g.rect(x + 168, ry + 9, 130, 12, COL_BORDER)
    g.text(x + 306, ry + 7, string.format("%d%%", pct), COL_TEXT)
    g.text(x + w - 96, ry + 7, emb and "수용됨" or "전파중", emb and COL_GREEN or COL_GOLD)
    ry = ry + 32
  end

  local by = y + h - 38
  local hov_e = (mmx >= x + 16 and mmx < x + 166 and mmy >= by and mmy <= by + 24)
  g.fill(x + 16, by, 150, 24, hov_e and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(x + 16, by, 150, 24, COL_GOLD)
  g.text(x + 28, by + 5, "1/Enter 제도수용", COL_GOLD)
  local hov_c = (mmx >= x + w - 126 and mmx < x + w - 16 and mmy >= by and mmy <= by + 24)
  g.fill(x + w - 126, by, 110, 24, hov_c and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(x + w - 126, by, 110, 24, hov_c and COL_GOLD or COL_BORDER)
  g.text(x + w - 102, by + 5, "ESC 닫기", hov_c and COL_GOLD or COL_MUTED)
end

-- UX_MISSIONS: Missions & Decisions screen
function M:hit_missions_screen(ctx, mx, my)
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  local x, y, w, h = 56, 52, 528, 372
  local mis = self.engine and self.engine.missions
  local list = (mis and mis.list and ctx and ctx.st) and mis.list(ctx.st, ctx.st.player_faction) or {}
  local ridx = self:hit_list_row(mx, my, x + 16, y + 66, w - 32, 28, math.min(#list, 9))
  if ridx then return "row", ridx end
  local by = y + h - 38
  if my >= by and my <= by + 24 then
    if mx >= x + 16 and mx < x + 166 then return "action", "claim" end
    if mx >= x + w - 126 and mx < x + w - 16 then return "action", "close" end
  end
  return nil
end

local function draw_missions_screen_modal(self, g, ctx)
  local x, y, w, h = 56, 52, 528, 372
  local st = ctx and ctx.st
  local pf = st and st.player_faction
  local mis = self.engine and self.engine.missions
  local list = (mis and mis.list and st) and mis.list(st, pf) or {}

  g.fill(x, y, w, h, COL_PANEL)
  g.rect(x, y, w, h, COL_GOLD)
  g.rect(x + 2, y + 2, w - 4, h - 4, COL_BORDER)
  local m_ready, m_done = 0, 0
  for _, m in ipairs(list) do
    if m.claimed == true then m_done = m_done + 1
    elseif m.ready == true or m.completed == true then m_ready = m_ready + 1 end
  end
  local ec_m = self.engine and self.engine.event_chains
  local ch_done = (ec_m and ec_m.history and st) and #ec_m.history(st) or 0
  local ch_tot = (ec_m and ec_m.catalog) and #ec_m.catalog() or 0
  g.text(x + 18, y + 14, "미션 · 국가 결정", COL_GOLD)
  g.text(x + w - 246, y + 14, string.format("달성 %d · 완료 %d/%d · 서사 %d/%d", m_ready, m_done, #list, ch_done, ch_tot), (m_ready > 0) and COL_GREEN or COL_MUTED)
  g.line(x + 14, y + 36, x + w - 14, y + 36, COL_BORDER)
  g.text(x + 20, y + 44, "미션명                                상태", COL_MUTED)

  local mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local mmy = tonumber(ctx and ctx.mouse_y) or -9999
  local sel = math.max(1, math.min(math.max(1, #list), (ctx and ctx.mission_idx) or 1))
  local ry = y + 66
  if #list == 0 then
    g.text(x + 22, ry + 8, "진행 중인 미션이 없습니다.", COL_MUTED)
  end
  for i = 1, math.min(#list, 9) do
    local m = list[i]
    local is_sel = (i == sel)
    local hov = (mmx >= x + 16 and mmx < x + w - 16 and mmy >= ry - 1 and mmy < ry + 25)
    if is_sel or hov then
      g.fill(x + 16, ry - 1, w - 32, 26, COL_HILITE or COL_BORDER)
      if hov then g.rect(x + 16, ry - 1, w - 32, 26, COL_GOLD) end
    elseif i % 2 == 1 then
      g.fill(x + 16, ry - 1, w - 32, 26, COL_PANEL_ALT)
    end
    local done = (m.claimed == true)
    local ready = (m.ready == true or m.completed == true) and not done
    local st_lbl = done and "수령완료" or (ready and "달성!" or "진행 중")
    local st_col = done and COL_MUTED or (ready and COL_GREEN or COL_PLAYER)
    g.text(x + 20, ry + 5, (is_sel and ">" or " ") .. u8sub(m.title or m.name or m.id or "?", 30), hov and COL_GOLD or COL_TEXT)
    g.text(x + w - 108, ry + 5, st_lbl, st_col)
    ry = ry + 28
  end

  local by = y + h - 38
  local hov_c = (mmx >= x + 16 and mmx < x + 166 and mmy >= by and mmy <= by + 24)
  g.fill(x + 16, by, 150, 24, hov_c and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(x + 16, by, 150, 24, COL_GOLD)
  g.text(x + 28, by + 5, "1/Enter 보상수령", COL_GOLD)
  local hov_x = (mmx >= x + w - 126 and mmx < x + w - 16 and mmy >= by and mmy <= by + 24)
  g.fill(x + w - 126, by, 110, 24, hov_x and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(x + w - 126, by, 110, 24, hov_x and COL_GOLD or COL_BORDER)
  g.text(x + w - 102, by + 5, "ESC 닫기", hov_x and COL_GOLD or COL_MUTED)
end

-- UX_ESTATES: Estates / Court Factions screen (loyalty, influence, privileges)
local ESTATE_BTNS = {
  { id = "grant",  label = "1 특권부여" },
  { id = "revoke", label = "2 특권회수" },
  { id = "favor",  label = "3 충성우대" },
  { id = "close",  label = "ESC 닫기" },
}

function M:hit_estates_screen(ctx, mx, my)
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  local x, y, w, h = 56, 56, 528, 360
  local est = self.engine and self.engine.estates
  local list = (est and est.list and ctx and ctx.st) and est.list(ctx.st, ctx.st.player_faction) or {}
  local ridx = self:hit_list_row(mx, my, x + 16, y + 66, w - 32, 34, math.min(#list, 6))
  if ridx then return "row", ridx end
  local by = y + h - 38
  if my >= by and my <= by + 24 then
    local bx = x + 16
    for _, b in ipairs(ESTATE_BTNS) do
      if mx >= bx and mx < bx + 118 then return "action", b.id end
      bx = bx + 124
    end
  end
  return nil
end

local function draw_estates_screen_modal(self, g, ctx)
  local x, y, w, h = 56, 56, 528, 360
  local st = ctx and ctx.st
  local pf = st and st.player_faction
  local est = self.engine and self.engine.estates
  local list = (est and est.list and st) and est.list(st, pf) or {}

  g.fill(x, y, w, h, COL_PANEL)
  g.rect(x, y, w, h, COL_GOLD)
  g.rect(x + 2, y + 2, w - 4, h - 4, COL_BORDER)
  local priv_tot = 0
  for _, e in ipairs(list) do
    local gl = (est and est.granted_list and st) and est.granted_list(st, pf, e.id) or {}
    priv_tot = priv_tot + #gl
  end
  g.text(x + 18, y + 14, "조정 파벌 · 특권 관리", COL_GOLD)
  g.text(x + w - 156, y + 14, string.format("파벌 %d · 특권 %d개", #list, priv_tot), (priv_tot > 0) and COL_PLAYER or COL_MUTED)
  g.line(x + 14, y + 36, x + w - 14, y + 36, COL_BORDER)
  g.text(x + 20, y + 44, "파벌             충성도      영향력      특권", COL_MUTED)
  g.fill(x + 12, y + 61, w - 24, 212, COL_BG)
  g.rect(x + 12, y + 61, w - 24, 212, COL_BORDER)

  local mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local mmy = tonumber(ctx and ctx.mouse_y) or -9999
  local sel = math.max(1, math.min(math.max(1, #list), (ctx and ctx.estate_idx) or 1))
  local ry = y + 66
  for i = 1, math.min(#list, 6) do
    local e = list[i]
    local is_sel = (i == sel)
    local hov = (mmx >= x + 16 and mmx < x + w - 16 and mmy >= ry - 1 and mmy < ry + 31)
    if is_sel or hov then
      g.fill(x + 16, ry - 1, w - 32, 32, COL_HILITE or COL_BORDER)
      if hov then g.rect(x + 16, ry - 1, w - 32, 32, COL_GOLD) end
    elseif i % 2 == 1 then
      g.fill(x + 16, ry - 1, w - 32, 32, COL_PANEL_ALT)
    end
    local loy = math.floor(tonumber(e.loyalty) or 50)
    local inf = math.floor(tonumber(e.influence) or 30)
    local granted = (est and est.granted_list and st) and est.granted_list(st, pf, e.id) or {}
    g.text(x + 20, ry + 7, (is_sel and ">" or " ") .. u8sub(e.name or e.id, 8), COL_GOLD)
    local lcol = (loy >= 60) and COL_GREEN or ((loy < 30) and COL_ENEMY or COL_TEXT)
    local icol = (inf >= 80) and COL_ENEMY or COL_PLAYER
    g.fill(x + 140, ry + 11, 44, 8, COL_BG)
    if loy > 0 then g.fill(x + 140, ry + 11, math.floor(44 * math.min(100, math.max(0, loy)) / 100), 8, lcol) end
    g.rect(x + 140, ry + 11, 44, 8, COL_BORDER)
    g.text(x + 188, ry + 7, string.format("%d%%", loy), lcol)
    g.fill(x + 232, ry + 11, 44, 8, COL_BG)
    if inf > 0 then g.fill(x + 232, ry + 11, math.floor(44 * math.min(100, math.max(0, inf)) / 100), 8, icol) end
    g.rect(x + 232, ry + 11, 44, 8, COL_BORDER)
    g.text(x + 280, ry + 7, string.format("%d%%", inf), icol)
    g.text(x + 332, ry + 7, string.format("%d개 부여", #granted), COL_TEXT)
    if loy < 30 or inf >= 80 then
      g.text(x + w - 62, ry + 7, "위험!", COL_ENEMY)
    end
    ry = ry + 34
  end

  local by = y + h - 38
  local bx = x + 16
  for _, b in ipairs(ESTATE_BTNS) do
    local hov_b = (mmx >= bx and mmx < bx + 118 and mmy >= by and mmy <= by + 24)
    g.fill(bx, by, 118, 24, hov_b and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
    g.rect(bx, by, 118, 24, (hov_b or b.id ~= "close") and COL_GOLD or COL_BORDER)
    g.text(bx + 12, by + 5, b.label, hov_b and COL_GOLD or ((b.id == "close") and COL_MUTED or COL_TEXT))
    bx = bx + 124
  end
end

-- UX_DIPLOMACY: Dedicated Diplomacy & Aggressive Expansion / Coalition screen
local DIPLO_BTNS = {
  { id = "alliance",       label = "1 동맹제의" },
  { id = "gift",           label = "2 선물(300)" },
  { id = "truce",          label = "3 휴전제의" },
  { id = "break_alliance", label = "4 동맹파기" },
  { id = "close",          label = "ESC 닫기" },
}

function M:hit_diplo_screen(ctx, mx, my)
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  local x, y, w, h = 56, 48, 528, 384
  local list = war_factions_list(self.engine, ctx and ctx.st)
  local ridx = self:hit_list_row(mx, my, x + 16, y + 66, w - 32, 24, math.min(#list, 10))
  if ridx then return "row", ridx end
  local by = y + h - 38
  if my >= by and my <= by + 24 then
    local bx = x + 16
    for _, b in ipairs(DIPLO_BTNS) do
      if mx >= bx and mx < bx + 96 then return "action", b.id end
      bx = bx + 100
    end
  end
  return nil
end

local function draw_diplo_screen_modal(self, g, ctx)
  local x, y, w, h = 56, 48, 528, 384
  local st = ctx and ctx.st
  local pf = st and st.player_faction
  local dip = self.engine and self.engine.diplomacy
  local coal = self.engine and self.engine.coalition
  local coal_active = (coal and coal.is_active and st) and coal.is_active(st, pf) or false

  g.fill(x, y, w, h, COL_PANEL)
  g.rect(x, y, w, h, COL_GOLD)
  g.rect(x + 2, y + 2, w - 4, h - 4, COL_BORDER)

  g.text(x + 18, y + 14, "외교 · 반포위망", COL_GOLD)
  g.text(x + w - 180, y + 14, coal_active and "⚠ 반포위망 결성됨!" or "포위망: 평온",
    coal_active and COL_ENEMY or COL_GREEN)
  g.line(x + 14, y + 36, x + w - 14, y + 36, COL_BORDER)
  g.text(x + 20, y + 44, "세력         우호도       AE   상태          명분", COL_MUTED)
  g.fill(x + 12, y + 61, w - 24, 248, COL_BG)
  g.rect(x + 12, y + 61, w - 24, 248, COL_BORDER)

  local mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local mmy = tonumber(ctx and ctx.mouse_y) or -9999
  local list = war_factions_list(self.engine, st)
  local sel = math.max(1, math.min(math.max(1, #list), (ctx and ctx.diplo_idx) or 1))
  local ry = y + 66
  if #list == 0 then
    g.text(x + 22, ry + 8, "외교 대상 세력이 없습니다.", COL_MUTED)
  end
  for i = 1, math.min(#list, 10) do
    local f = list[i].fac
    local is_sel = (i == sel)
    local hov = (mmx >= x + 16 and mmx < x + w - 16 and mmy >= ry - 1 and mmy < ry + 23)
    if is_sel or hov then
      g.fill(x + 16, ry - 1, w - 32, 23, COL_HILITE or COL_BORDER)
      if hov then g.rect(x + 16, ry - 1, w - 32, 23, COL_GOLD) end
    elseif i % 2 == 1 then
      g.fill(x + 16, ry - 1, w - 32, 23, COL_PANEL_ALT)
    end
    local rel = (dip and dip.get_relation and st) and dip.get_relation(st, pf, f.id) or 0
    local ae = (coal and coal.get_ae and st) and coal.get_ae(st, pf, f.id) or 0
    local allied = (dip and dip.allied and st) and dip.allied(st, pf, f.id) or false
    local truced = (dip and dip.truced and st) and dip.truced(st, pf, f.id) or false
    local dkey = (pf and f.id) and ((pf < f.id) and (pf .. "|" .. f.id) or (f.id .. "|" .. pf)) or nil
    local mar_allied = allied and dkey and st and st.diplomacy and st.diplomacy[dkey] and st.diplomacy[dkey].marriage_alliance == true
    local status = mar_allied and "혼인동맹" or (allied and "동맹" or (truced and "휴전" or ((rel <= -20) and "적대" or "보통")))
    local scol = mar_allied and COL_GOLD or (allied and COL_GREEN or (truced and COL_GOLD or ((rel <= -20) and COL_ENEMY or COL_TEXT)))
    local f_leg = (st and st.faction_legitimacy and st.faction_legitimacy[f.id]) or 70
    g.text(x + 20, ry + 3, (is_sel and ">" or " ") .. u8sub(f.name or f.id, 6), FACTION_COLORS[f.id] or COL_TEXT)
    g.text(x + 132, ry + 3, string.format("%+d", rel), (rel >= 20) and COL_GREEN or ((rel <= -20) and COL_ENEMY or COL_TEXT))
    g.text(x + 228, ry + 3, tostring(math.floor(tonumber(ae) or 0)), (ae >= 50) and COL_ENEMY or COL_MUTED)
    g.text(x + 286, ry + 3, status, scol)
    g.text(x + 372, ry + 3, string.format("%d", math.floor(tonumber(f_leg) or 70)),
      (f_leg >= 60) and COL_GREEN or ((f_leg < 35) and COL_ENEMY or COL_MUTED))
    ry = ry + 24
  end

  local by = y + h - 38
  local bx = x + 16
  for _, b in ipairs(DIPLO_BTNS) do
    local hov_b = (mmx >= bx and mmx < bx + 96 and mmy >= by and mmy <= by + 24)
    g.fill(bx, by, 96, 24, hov_b and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
    g.rect(bx, by, 96, 24, hov_b and COL_GOLD or ((b.id == "alliance") and COL_GREEN or ((b.id == "close") and COL_BORDER or COL_GOLD)))
    g.text(bx + 6, by + 5, b.label, hov_b and COL_GOLD or ((b.id == "alliance") and COL_GREEN or ((b.id == "close") and COL_MUTED or COL_TEXT)))
    bx = bx + 100
  end
end

-- UX_WAR_PEACE: Dedicated War & Peace negotiation screen
local WAR_BTNS = {
  { id = "declare",     label = "1 선전포고" },
  { id = "white_peace", label = "2 백지강화" },
  { id = "tribute",     label = "3 조공요구" },
  { id = "cede_city",   label = "4 영토할양" },
  { id = "close",       label = "ESC 닫기" },
}

local function war_factions_list(engine, st)
  if not st or not st.factions then return {} end
  local out = {}
  for _, f in ipairs(st.factions) do
    if f.id ~= st.player_faction then
      local cs = (engine and engine.state and engine.state.faction_cities) and engine.state.faction_cities(st, f.id) or {}
      if #cs > 0 then out[#out + 1] = { fac = f, cities = #cs } end
    end
  end
  return out
end

function M:hit_war_screen(ctx, mx, my)
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  local x, y, w, h = 56, 48, 528, 384
  local list = war_factions_list(self.engine, ctx and ctx.st)
  local ridx = self:hit_list_row(mx, my, x + 16, y + 66, w - 32, 24, math.min(#list, 10))
  if ridx then return "row", ridx end
  local by = y + h - 38
  if my >= by and my <= by + 24 then
    local bx = x + 16
    for _, b in ipairs(WAR_BTNS) do
      if mx >= bx and mx < bx + 96 then return "action", b.id end
      bx = bx + 100
    end
  end
  return nil
end

local function draw_war_screen_modal(self, g, ctx)
  local x, y, w, h = 56, 48, 528, 384
  local st = ctx and ctx.st
  local pf = st and st.player_faction
  local war = self.engine and self.engine.war
  local we = (war and war.exhaustion and st) and war.exhaustion(st, pf) or 0
  g.fill(x, y, w, h, COL_PANEL)
  g.rect(x, y, w, h, COL_GOLD)
  g.rect(x + 2, y + 2, w - 4, h - 4, COL_BORDER)

  g.text(x + 18, y + 14, "전쟁 · 강화 협상", COL_GOLD)
  g.text(x + w - 160, y + 14, string.format("전쟁피로도: %.1f", tonumber(we) or 0),
    (we >= 10) and COL_ENEMY or COL_TEXT)
  g.line(x + 14, y + 36, x + w - 14, y + 36, COL_BORDER)
  g.text(x + 20, y + 44, "세력         도시   상태         승점     동향", COL_MUTED)
  g.fill(x + 12, y + 61, w - 24, 248, COL_BG)
  g.rect(x + 12, y + 61, w - 24, 248, COL_BORDER)

  local mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local mmy = tonumber(ctx and ctx.mouse_y) or -9999
  local list = war_factions_list(self.engine, st)
  local sel = math.max(1, math.min(math.max(1, #list), (ctx and ctx.war_idx) or 1))
  local ry = y + 66
  if #list == 0 then
    g.text(x + 22, ry + 8, "전쟁·강화 대상 세력이 없습니다.", COL_MUTED)
  end
  for i = 1, math.min(#list, 10) do
    local entry = list[i]
    local f = entry.fac
    local is_sel = (i == sel)
    local hov = (mmx >= x + 16 and mmx < x + w - 16 and mmy >= ry - 1 and mmy < ry + 23)
    if is_sel or hov then
      g.fill(x + 16, ry - 1, w - 32, 23, COL_HILITE or COL_BORDER)
      if hov then g.rect(x + 16, ry - 1, w - 32, 23, COL_GOLD) end
    elseif i % 2 == 1 then
      g.fill(x + 16, ry - 1, w - 32, 23, COL_PANEL_ALT)
    end
    local wobj = (war and war.get and st) and war.get(st, pf, f.id) or nil
    local active_war = wobj and wobj.active == true
    local truce = (war and war.in_truce and st) and war.in_truce(st, pf, f.id) or false
    local status = active_war and "전쟁 중" or (truce and "휴전 중" or "평화")
    local scol = active_war and COL_ENEMY or (truce and COL_GOLD or COL_GREEN)
    local score = active_war and (tonumber(wobj.score) or 0) or 0
    local fam = self.engine and self.engine.family
    local r_cw = (fam and fam.active_civil_wars and st) and #fam.active_civil_wars(st, f.id) > 0 or false
    local dkey = (pf and f.id) and ((pf < f.id) and (pf .. "|" .. f.id) or (f.id .. "|" .. pf)) or nil
    local mar_allied = dkey and st and st.diplomacy and st.diplomacy[dkey] and st.diplomacy[dkey].alliance and st.diplomacy[dkey].marriage_alliance == true
    local f_leg = (st and st.faction_legitimacy and st.faction_legitimacy[f.id]) or 70
    local ck_tag = r_cw and "[내전!]" or (mar_allied and "[혼인동맹]" or string.format("명분 %d", math.floor(tonumber(f_leg) or 70)))
    local ck_col = r_cw and COL_ENEMY or (mar_allied and COL_GOLD or ((f_leg < 35) and COL_ENEMY or ((f_leg >= 60) and COL_GREEN or COL_MUTED)))
    g.text(x + 20, ry + 3, (is_sel and ">" or " ") .. u8sub(f.name or f.id, 6), FACTION_COLORS[f.id] or COL_TEXT)
    g.text(x + 132, ry + 3, tostring(entry.cities), COL_TEXT)
    g.text(x + 188, ry + 3, status, scol)
    g.text(x + 292, ry + 3, string.format("%+d", score), (score > 0) and COL_GREEN or ((score < 0) and COL_ENEMY or COL_MUTED))
    g.text(x + 362, ry + 3, ck_tag, ck_col)
    ry = ry + 24
  end

  local by = y + h - 38
  local bx = x + 16
  for _, b in ipairs(WAR_BTNS) do
    local hov_b = (mmx >= bx and mmx < bx + 96 and mmy >= by and mmy <= by + 24)
    g.fill(bx, by, 96, 24, hov_b and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
    g.rect(bx, by, 96, 24, hov_b and COL_GOLD or ((b.id == "declare") and COL_ENEMY or ((b.id == "close") and COL_BORDER or COL_GOLD)))
    g.text(bx + 8, by + 5, b.label, hov_b and COL_GOLD or ((b.id == "declare") and COL_ENEMY or ((b.id == "close") and COL_MUTED or COL_TEXT)))
    bx = bx + 100
  end
end

-- U1f: War-room indicator animation overlay for AI & city-to-city wars
local function draw_war_anim_overlay(self, g, ctx)
  local list = ctx and ctx.war_anims
  local idx = (ctx and ctx.war_anim_idx) or 1
  local w = list and list[idx]
  local st = ctx and ctx.st
  if not w or not st then return end
  local c1 = get_city(st, w.from_city_id)
  local c2 = get_city(st, w.to_city_id)
  local t = math.max(0, math.min(1.2, (ctx and ctx.war_anim_t) or 0))
  local prog = math.min(1.0, t / 0.7)
  local impact = (t >= 0.7)

  if c1 and c2 then
    local x1, y1 = self:city_pos(c1)
    local x2, y2 = self:city_pos(c2)
    local fcol = FACTION_COLORS[w.attacker_faction] or COL_ENEMY
    -- Route line + dashed march path markers
    g.line(x1, y1, x2, y2, fcol)
    for d = 1, 5 do
      local df = d / 6
      local dx = math.floor(x1 + (x2 - x1) * df + 0.5)
      local dy = math.floor(y1 + (y2 - y1) * df + 0.5)
      g.fill(dx - 1, dy - 1, 2, 2, COL_TEXT)
    end
    -- Marching dots + lead unit flag pennant from attacker toward target
    for k = 0, 3 do
      local f = math.max(0, math.min(1, prog - k * 0.14))
      local mx = math.floor(x1 + (x2 - x1) * f + 0.5)
      local my = math.floor(y1 + (y2 - y1) * f + 0.5)
      g.fill_circle(mx, my, (k == 0) and 4 or 2, (k == 0) and COL_GOLD or fcol)
      if k == 0 then
        -- Unit flag pole & triangular/rectangular pennant
        g.line(mx, my - 2, mx, my - 13, COL_TEXT)
        g.fill(mx + 1, my - 13, 8, 6, fcol)
        g.rect(mx + 1, my - 13, 8, 6, COL_GOLD)
      end
    end
    -- Pulsing impact flash + shockwave ring at battle/siege city
    if impact then
      local blink = (math.floor(t * 16) % 2 == 0)
      local rad = blink and 14 or 9
      if type(g.alpha) == "function" then g.alpha(0.55) end
      g.fill_circle(x2, y2, rad, w.captured and COL_GOLD or COL_ENEMY)
      if type(g.alpha) == "function" then g.alpha(1.0) end
      g.circle(x2, y2, rad + 4, w.captured and COL_GOLD or COL_TEXT)
      local tag = w.captured and "함락!" or "격퇴"
      g.text(math.max(4, math.min(380, x2 - 14)), math.max(36, y2 - 24), tag, w.captured and COL_GOLD or COL_TEXT)
    end
    -- Casualty / troop number
    local troop_txt = string.format("%s", format_num(w.troops or 0))
    g.text(math.max(4, math.min(380, math.floor((x1 + x2) / 2) - 12)),
      math.max(36, math.floor((y1 + y2) / 2) - 12), troop_txt, COL_GOLD)
  end

  -- Brief ticker banner at top of map
  local function fmt_commas(n)
    local s = tostring(math.floor(tonumber(n) or 0))
    return (s:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
  end
  local outcome = w.captured and "함락!" or "격퇴"
  local ticker = string.format("[%d/%d] %s군 %s → %s성 공격 (%s)",
    idx, #list,
    u8sub(w.attacker_name or w.attacker_faction or "?", 4),
    fmt_commas(w.troops or 0),
    u8sub(w.to_name or "?", 4),
    outcome)
  local mr = M.MAP_RECT
  g.fill(mr.x + 8, mr.y + 6, mr.w - 16, 22, COL_PANEL)
  g.rect(mr.x + 8, mr.y + 6, mr.w - 16, 22, COL_GOLD)
  local pbw = math.floor((mr.w - 18) * math.max(0, math.min(1, t)))
  if pbw > 0 then
    g.fill(mr.x + 9, mr.y + 25, pbw, 2, COL_GOLD)
  end
  g.text(mr.x + 16, mr.y + 10, u8sub(ticker, 48), COL_GOLD)
  -- Visible skip indicator badge in bottom-right of map
  local sp = (ctx and ctx.anim_speed)
  if sp == nil then sp = 1 end
  local sx = mr.x + mr.w - 148
  local sy = mr.y + mr.h - 26
  g.fill(sx, sy, 140, 20, COL_PANEL)
  g.rect(sx, sy, 140, 20, COL_GOLD)
  g.text(sx + 8, sy + 3, string.format("클릭/키: 스킵 (%dx)", math.max(1, sp)), COL_GOLD)
  -- Impact casualty badge if reported
  if impact and c2 and ((tonumber(w.def_loss) or 0) > 0 or (tonumber(w.att_loss) or 0) > 0) then
    local x2, y2 = self:city_pos(c2)
    local loss_txt = string.format("피해 -%d", math.floor(tonumber(w.def_loss) or tonumber(w.att_loss) or 0))
    g.text(math.max(4, math.min(368, x2 - 18)), math.max(36, y2 + 12), loss_txt, COL_ENEMY)
  end
end

local function draw_annual_modal(g, ctx)
  local x, y, w, h = 92, 72, 456, 326
  local rep = (ctx and ctx.annual_report) or {}
  g.fill(x, y, w, h, COL_PANEL)
  g.rect(x, y, w, h, COL_GOLD)
  g.rect(x + 2, y + 2, w - 4, h - 4, COL_PLAYER)

  g.text(x + 18, y + 16, string.format("%d년 신년 결산 (%d년 마감)", rep.year or 0, rep.prev_year or 0), COL_GOLD)
  g.line(x + 14, y + 40, x + w - 14, y + 40, COL_BORDER)

  g.fill(x + 14, y + 46, w - 28, 54, COL_PANEL_ALT)
  g.rect(x + 14, y + 46, w - 28, 54, COL_BORDER)
  g.text(x + 22, y + 54, string.format("영토 %d개 · 병력 %d · 금 %d · 식량 %d",
    rep.cities or 0, rep.troops or 0, rep.gold or 0, rep.food or 0), COL_TEXT)
  g.text(x + 22, y + 78, string.format("전쟁피로도: %.1f   ·   수용 제도: %d개   ·   유휴 장수: %d명",
    tonumber(rep.war_exhaustion) or 0, rep.institutions_adopted or 0, rep.idle_count or 0), COL_PLAYER)

  g.line(x + 14, y + 106, x + w - 14, y + 106, COL_BORDER)
  g.text(x + 18, y + 114, "승계 · 제도 · 휴전 기록", COL_GOLD)
  local st_a = ctx and ctx.st
  local pf_a = st_a and st_a.player_faction
  if st_a and pf_a then
    local leg_a = (st_a.faction_legitimacy and st_a.faction_legitimacy[pf_a]) or 70
    local mar_c = 0
    for _, mr_rec in ipairs(st_a.marriages or {}) do
      if mr_rec.active and (mr_rec.a_faction == pf_a or mr_rec.b_faction == pf_a) then mar_c = mar_c + 1 end
    end
    local ch_c = 0
    if st_a.event_chains and type(st_a.event_chains.active) == "table" then
      for _ in pairs(st_a.event_chains.active) do ch_c = ch_c + 1 end
    end
    g.text(x + w - 220, y + 114, string.format("명분 %d · 혼인 %d · 서사 %d",
      math.floor(tonumber(leg_a) or 70), mar_c, ch_c), COL_PLAYER)
  end
  g.fill(x + 14, y + 134, w - 28, 128, COL_BG)
  g.rect(x + 14, y + 134, w - 28, 128, COL_BORDER)
  local ny = y + 142
  local notes = rep.notes or {}
  if #notes == 0 then
    g.text(x + 22, ny, "금년 특별한 승계·휴전 변동 사항이 없습니다.", COL_MUTED)
  else
    for i = 1, math.min(#notes, 4) do
      g.text(x + 22, ny, u8sub(notes[i], 50), COL_TEXT)
      ny = ny + 22
    end
  end

  local mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local mmy = tonumber(ctx and ctx.mouse_y) or -9999
  local bx, by, bw, bh = x + w - 148, y + h - 42, 128, 28
  local hov_b = (mmx >= bx and mmx < bx + bw and mmy >= by and mmy <= by + bh)
  g.fill(bx, by, bw, bh, hov_b and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(bx, by, bw, bh, COL_GOLD)
  g.text(bx + 14, by + 7, "새해 시작 (Enter)", COL_GOLD)
  g.text(x + 18, y + h - 34, "[Enter/Space/클릭] 1월 결산 보고로 이동", COL_MUTED)
end

local function draw_end_confirm_modal(self, g, ctx)
  local x, y, w, h = 130, 148, 380, 168
  local idle = (ctx and ctx.end_confirm_idle) or 0
  local st = ctx and ctx.st
  local gold_tot = 0
  if st and st.cities then
    for _, c in ipairs(st.cities) do
      if c.faction_id == st.player_faction then gold_tot = gold_tot + (c.gold or 0) end
    end
  end
  local plot_cnt = (st and type(st.active_plots) == "table") and #st.active_plots or 0
  local ch_cnt = 0
  if st and self.engine and self.engine.event_chains and type(self.engine.event_chains.active) == "function" then
    ch_cnt = #self.engine.event_chains.active(st)
  end
  local cw_cnt = 0
  if st and self.engine and self.engine.family and type(self.engine.family.active_civil_wars) == "function" then
    cw_cnt = #self.engine.family.active_civil_wars(st, st.player_faction)
  end
  local all_clear = (idle == 0 and plot_cnt == 0 and ch_cnt == 0 and cw_cnt == 0)
  g.fill(x, y, w, h, COL_PANEL)
  g.rect(x, y, w, h, COL_GOLD)
  g.rect(x + 2, y + 2, w - 4, h - 4, all_clear and COL_GREEN or COL_ENEMY)

  g.text(x + 22, y + 18, all_clear and "턴 종료 확인 · 준비 완료" or "턴 종료 확인 · 미처리 항목", all_clear and COL_GREEN or COL_GOLD)
  g.line(x + 16, y + 40, x + w - 16, y + 40, COL_BORDER)
  g.fill(x + 16, y + 46, w - 32, 62, COL_PANEL_ALT)
  g.rect(x + 16, y + 46, w - 32, 62, COL_BORDER)
  g.text(x + 24, y + 51, string.format("• 유휴 장수: %d명", idle), (idle > 0) and COL_GOLD or COL_GREEN)
  g.text(x + 24, y + 70, string.format("• 미사용 국고: 금 %s", format_num(gold_tot)), (gold_tot >= 2000) and COL_PLAYER or COL_TEXT)
  g.text(x + 24, y + 89, string.format("• 음모 징후: %d건 · 서사: %d · 내전: %d", plot_cnt, ch_cnt, cw_cnt),
    (plot_cnt > 0 or cw_cnt > 0) and COL_ENEMY or ((ch_cnt > 0) and COL_PLAYER or COL_MUTED))
  g.text(x + 22, y + 111, all_clear and "모든 준비 완료 — 바로 턴을 종료할 수 있습니다." or "그래도 이번 턴을 종료하시겠습니까?", all_clear and COL_GREEN or COL_MUTED)

  local mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local mmy = tonumber(ctx and ctx.mouse_y) or -9999
  local by = y + h - 42
  local hov_r = (mmx >= x + 22 and mmx < x + 134 and mmy >= by and mmy <= by + 26)
  g.fill(x + 22, by, 112, 26, hov_r and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(x + 22, by, 112, 26, hov_r and COL_GOLD or COL_PLAYER)
  g.text(x + 30, by + 6, "장수일람 (R)", hov_r and COL_GOLD or COL_PLAYER)

  local hov_e = (mmx >= x + 144 and mmx < x + 256 and mmy >= by and mmy <= by + 26)
  g.fill(x + 144, by, 112, 26, hov_e and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(x + 144, by, 112, 26, COL_GOLD)
  g.text(x + 154, by + 6, "턴 종료 (Enter)", COL_GOLD)

  local hov_c = (mmx >= x + 266 and mmx < x + 358 and mmy >= by and mmy <= by + 26)
  g.fill(x + 266, by, 92, 26, hov_c and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(x + 266, by, 92, 26, hov_c and COL_GOLD or COL_BORDER)
  g.text(x + 278, by + 6, "취소 (ESC)", hov_c and COL_GOLD or COL_MUTED)
end

function M:hit_detail_card_btn(mx, my)
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  local x, y, w = DETAIL_BOX.x, DETAIL_BOX.y, DETAIL_BOX.w
  return (mx >= x + w - 92 and mx <= x + w - 16 and my >= y + 14 and my <= y + 36)
end

function M:hit_detail_row(ctx, mx, my)
  if not ctx or not self._detail_row_rect then return nil end
  local r = self._detail_row_rect
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  local idx = self:hit_list_row(mx, my, r.x, r.y, r.w, r.row_h, r.count)
  if not idx then return nil end
  local is_check = (mx < r.x + 28)
  return (r.first or 1) + idx - 1, is_check
end

function M:hover_at(ctx, mx, my)
  if not ctx then return false end
  local changed = (ctx.mouse_x ~= mx or ctx.mouse_y ~= my)
  ctx.mouse_x = mx
  ctx.mouse_y = my
  local mode = ctx.mode or "map"
  local prev_btn = ctx.hover_btn
  local prev_city = ctx.hover_city
  local prev_start = ctx.hover_start_idx
  local prev_slot = ctx.hover_slot_idx
  ctx.hover_btn = nil
  ctx.hover_city = nil
  ctx.hover_start_idx = nil
  ctx.hover_slot_idx = nil
  if mode == "map" or mode == "attack_select" then
    ctx.hover_btn = self:hit_button(mx, my)
    local hc = ctx.st and self:hit_city(ctx.st, mx, my) or nil
    ctx.hover_city = hc and hc.id or nil
  elseif mode == "start" and (ctx.start_step or "menu") == "menu" then
    ctx.hover_start_idx = self:hit_start_menu(mx, my)
  elseif mode == "load" then
    ctx.hover_slot_idx = self:hit_load_slot(mx, my)
  end
  if prev_btn ~= ctx.hover_btn or prev_city ~= ctx.hover_city
     or prev_start ~= ctx.hover_start_idx or prev_slot ~= ctx.hover_slot_idx then
    ctx.dirty = true
    return true
  end
  return changed
end

-- S7: Lightweight lazy loader for gallery view (holds only currently opened gallery PNGs)
function M:load_gallery_art(scene_key)
  if not scene_key or scene_key == "" then
    return nil, "missing scene_key"
  end
  self.gallery_cache = self.gallery_cache or {}
  local cached = self.gallery_cache[scene_key]
  if cached then
    return cached.handle, cached.err
  end
  local g = self.game
  if not g or type(g.load_sprite) ~= "function" then
    local err = "load_sprite unavailable"
    self.gallery_cache[scene_key] = { handle = nil, err = err }
    return nil, err
  end
  local path = join_path(self.asset_root, "assets/scenes/" .. tostring(scene_key) .. ".png")
  local ok, h, w_or_err = pcall(g.load_sprite, path)
  if ok and h then
    self.gallery_cache[scene_key] = { handle = h, err = nil }
    return h, nil
  end
  local err = (not ok) and tostring(h) or tostring(w_or_err or "load failed")
  self.gallery_cache[scene_key] = { handle = nil, err = err }
  return nil, err
end

function M:clear_gallery_cache()
  local cache = self.gallery_cache
  if not cache then return end
  local g = self.game
  if g and type(g.free_sprite) == "function" then
    for _, entry in pairs(cache) do
      if entry.handle then
        pcall(g.free_sprite, entry.handle)
      end
    end
  end
  self.gallery_cache = {}
end

function M:dispose()
  local g = self.game
  if g and type(g.free_sprite) == "function" then
    for _, entry in pairs(self.portraits) do
      if entry.handle then
        pcall(g.free_sprite, entry.handle)
      end
    end
    for _, entry in pairs(self.scenes) do
      if entry.handle then
        pcall(g.free_sprite, entry.handle)
      end
    end
    if self.tileset_handle then
      pcall(g.free_sprite, self.tileset_handle)
    end
    if self.world_map_handle then
      pcall(g.free_sprite, self.world_map_handle)
    end
  end
  self:clear_gallery_cache()
  self.portraits = {}
  self.scenes = {}
  self.tileset_handle = nil
  self.tilemap_handle = nil
  self.world_map_handle = nil
  self.assets_initialized = false
end

local function draw_portrait_box(self, g, ctx, portrait_id, x, y, size)
  g.fill(x - 2, y - 2, size + 4, size + 4, COL_BG)
  local h, err, pw, ph = self:load_portrait(portrait_id)
  if h and type(g.sprite) == "function" then
    pw = tonumber(pw) or 128
    ph = tonumber(ph) or 128
    if pw == size and ph == size then
      g.sprite(h, x, y)
    else
      local ok = pcall(g.sprite, h, x, y, { sx = size / pw, sy = size / ph })
      if not ok then
        pcall(g.sprite, h, x, y)
      end
    end
    g.rect(x - 1, y - 1, size + 2, size + 2, COL_GOLD)
    if ctx then
      ctx.portrait_warn = nil
    end
  else
    -- Visual warning: never silently ignore missing/corrupt portraits
    g.fill(x, y, size, size, COL_WARN_BG)
    g.rect(x - 1, y - 1, size + 2, size + 2, COL_ENEMY)
    g.text(x + 8, y + 14, "초상화", COL_ENEMY)
    g.text(x + 16, y + 34, "없음", COL_ENEMY)
    if ctx then
      ctx.portrait_warn = tostring(portrait_id or "?") .. ": " .. tostring(err or "load failed")
    end
  end
end

function M:hit_top_bar(mx, my)
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  if my < 3 or my > 27 then return nil end
  if mx >= 412 and mx < 466 then return "idle_roster" end
  if mx >= 470 and mx < 516 then return "hub" end
  if mx >= 520 and mx < 578 then return "end_turn" end
  return nil
end

local function draw_hud(g, engine, ctx)
  local hr = M.HUD_RECT
  g.fill(hr.x, hr.y, hr.w, hr.h, COL_PANEL)
  g.line(0, hr.h - 1, M.W - 1, hr.h - 1, COL_BORDER)

  g.text(8, 7, "ROTTK-1", COL_GOLD)

  local st = ctx and ctx.st
  if st then
    local date_str = string.format("%d.%d", st.year or 190, st.month or 1)
    g.text(72, 7, date_str, COL_TEXT)

    local cnt, troops, gold, food = faction_summary(engine, st)
    local stab = 0
    if engine and engine.policies and type(engine.policies.get_stability) == "function" then
      local oks, sv = pcall(engine.policies.get_stability, st, st.player_faction)
      if oks and type(sv) == "number" then stab = sv end
    end
    local summary = string.format("도%d 병%s 금%s 식%s 안%+d",
      cnt, format_num(troops), format_num(gold), format_num(food), stab)
    g.text(122, 7, summary, COL_MUTED)

    -- U1d: Persistent idle officers count (clickable -> 장수일람)
    local idle_cnt = 0
    if engine and engine.assignments and type(engine.assignments.get_city_roster) == "function"
      and engine.state and type(engine.state.faction_cities) == "function" then
      local okc, pcs = pcall(engine.state.faction_cities, st, st.player_faction)
      if okc and type(pcs) == "table" then
        for _, c in ipairs(pcs) do
          local okr, roster = pcall(engine.assignments.get_city_roster, st, c.id)
          if okr and type(roster) == "table" then
            for _, row in ipairs(roster) do if row.idle then idle_cnt = idle_cnt + 1 end end
          end
        end
      end
    end
    local mx, my = tonumber(ctx and ctx.mouse_x) or -9999, tonumber(ctx and ctx.mouse_y) or -9999
    local hov_idle = (my >= 3 and my <= 27 and mx >= 412 and mx < 466)
    local hov_hub  = (my >= 3 and my <= 27 and mx >= 470 and mx < 516)
    local hov_end  = (my >= 3 and my <= 27 and mx >= 520 and mx < 578)
    local icol = (idle_cnt > 0) and COL_GOLD or COL_GREEN
    g.fill(412, 5, 54, 20, hov_idle and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
    g.rect(412, 5, 54, 20, hov_idle and COL_TEXT or icol)
    g.text(416, 7, string.format("유휴%d", idle_cnt), icol)

    -- U1d: One-click Action Hub button
    g.fill(470, 5, 46, 20, hov_hub and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
    g.rect(470, 5, 46, 20, hov_hub and COL_TEXT or COL_PLAYER)
    g.text(476, 7, "허브", COL_PLAYER)

    -- U1d: Prominent explicit TURN END button
    g.fill(520, 5, 58, 20, hov_end and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
    g.rect(520, 5, 58, 20, hov_end and COL_TEXT or COL_GOLD)
    g.text(525, 7, "턴종료", COL_GOLD)
  else
    g.text(84, 7, "삼국지 2D 전략", COL_MUTED)
  end

  local km = false
  if type(g.key_mode) == "function" then
    local ok, v = pcall(g.key_mode)
    if ok then km = v and true or false end
  end
  local bx, by, bw, bh = 582, 5, 50, 20
  g.fill(bx, by, bw, bh, km and COL_BLUE or COL_BTN_BG)
  g.rect(bx, by, bw, bh, km and COL_TEXT or COL_BORDER)
  g.text(bx + 5, by + 2, "[KEY]", km and COL_TEXT or COL_MUTED)
end

local function draw_tilemap_bg(self, g)
  local mr = M.MAP_RECT
  g.fill(mr.x, mr.y, mr.w, mr.h, "#124168")
  g.clip(mr.x, mr.y, mr.w, mr.h)

  if self.tilemap_handle and type(g.tiles) == "function" then
    g.tiles(self.tilemap_handle, self.terrain, -mr.x, -mr.y)
    if self.world_map_handle and type(g.sprite) == "function" then
      g.sprite(self.world_map_handle, mr.x, mr.y)
    end
  elseif self.world_map_handle and type(g.sprite) == "function" then
    g.sprite(self.world_map_handle, mr.x, mr.y)
  else
    -- Procedural dithered fallback when PNG tileset cannot be opened (no flat squares)
    local ts = M.TILE_SIZE
    local map = self.terrain or {}
    for r = 0, M.MAP_ROWS - 1 do
      for c = 0, M.MAP_COLS - 1 do
        local t = map[r * M.MAP_COLS + c + 1] or 1
        local x0, y0 = mr.x + c * ts, mr.y + r * ts
        g.fill(x0, y0, ts, ts, TILE_COLORS[t] or "#4e7f3a")
        local ac = TILE_ACCENTS[t] or "#6fa24f"
        for py = 0, ts - 1, 4 do
          for px = ((py / 4 + c + r) % 2) * 2, ts - 1, 4 do
            g.fill(x0 + px, y0 + py, 2, 2, ac)
          end
        end
      end
    end
  end
end

-- U1e: Sangokushi II style Voronoi faction territory fill over MAP_RECT (432x352)
M.TERRITORY_CELL = 8

local function territory_sig(st)
  if not st or not st.cities then return "" end
  local parts = { tostring(st.player_faction or "") }
  for _, c in ipairs(st.cities) do
    parts[#parts + 1] = tostring(c.id or "") .. ":" .. tostring(c.faction_id or "none")
  end
  return table.concat(parts, "|")
end

function M:compute_territory_grid(st, cell_size)
  local mr = M.MAP_RECT
  local cs = tonumber(cell_size) or M.TERRITORY_CELL
  local cols = math.ceil(mr.w / cs)
  local rows = math.ceil(mr.h / cs)
  local grid = {}
  local cities = (st and st.cities) or {}
  if #cities == 0 then
    return { cols = cols, rows = rows, cell = cs, cells = grid, sig = "" }
  end
  local pts = {}
  for _, c in ipairs(cities) do
    local cx, cy = self:city_pos(c)
    pts[#pts + 1] = { id = c.id, faction_id = c.faction_id, x = cx, y = cy }
  end
  for r = 0, rows - 1 do
    local py = mr.y + r * cs + cs * 0.5
    local row_t = {}
    for col = 0, cols - 1 do
      local px = mr.x + col * cs + cs * 0.5
      local best_fid, best_cid, best_d2 = nil, nil, math.huge
      for _, p in ipairs(pts) do
        local dx = px - p.x
        local dy = py - p.y
        local d2 = dx * dx + dy * dy
        if d2 < best_d2 then
          best_d2 = d2
          best_fid = p.faction_id
          best_cid = p.id
        end
      end
      row_t[col + 1] = { faction_id = best_fid, city_id = best_cid }
    end
    grid[r + 1] = row_t
  end
  return { cols = cols, rows = rows, cell = cs, cells = grid, sig = territory_sig(st) }
end

-- UX_MAP_MODES: EU4-style map modes strip in top-right of MAP_RECT
local MAP_MODES = {
  { id = "political", label = "정치" },
  { id = "dev",       label = "개발" },
  { id = "troops",    label = "병력" },
  { id = "unrest",    label = "불안" },
  { id = "diplomacy", label = "외교" },
}
M.MAP_MODES = MAP_MODES

function M:hit_map_mode(mx, my)
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  local mr = M.MAP_RECT
  local bx = mr.x + mr.w - (#MAP_MODES * 44) - 4
  local by = mr.y + 4
  if my < by or my > by + 18 then return nil end
  for i, mm in ipairs(MAP_MODES) do
    local px = bx + (i - 1) * 44
    if mx >= px and mx < px + 41 then
      return mm.id
    end
  end
  return nil
end

local function draw_map_mode_strip(g, ctx)
  local mr = M.MAP_RECT
  local cur_mm = (ctx and ctx.map_mode) or "political"
  local bx = mr.x + mr.w - (#MAP_MODES * 44) - 4
  local by = mr.y + 4
  local mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local mmy = tonumber(ctx and ctx.mouse_y) or -9999
  for i, mm in ipairs(MAP_MODES) do
    local px = bx + (i - 1) * 44
    local active = (mm.id == cur_mm)
    local hov = (mmy >= by and mmy <= by + 18 and mmx >= px and mmx < px + 41)
    if type(g.alpha) == "function" then g.alpha(0.92) end
    g.fill(px, by, 41, 18, (active or hov) and (COL_HILITE or COL_BORDER) or COL_PANEL)
    if type(g.alpha) == "function" then g.alpha(1.0) end
    g.rect(px, by, 41, 18, active and COL_GOLD or (hov and COL_TEXT or COL_BORDER))
    g.text(px + 5, by + 2, mm.label, active and COL_GOLD or COL_TEXT)
  end
end

local function city_mode_color(st, city, map_mode)
  if not city then return nil end
  if map_mode == "political" then
    return city.faction_id and FACTION_COLORS[city.faction_id] or nil
  elseif map_mode == "dev" then
    local avg = ((city.dev or 0) + (city.commerce or 0) + (city.agri or 0)) / 3
    if avg >= 80 then return "#22c55e"
    elseif avg >= 60 then return "#2e8b57"
    elseif avg >= 35 then return "#b8860b"
    else return "#6b4423" end
  elseif map_mode == "troops" then
    local tr = city.troops or 0
    if tr >= 7000 then return "#eab308"
    elseif tr >= 3500 then return "#0ea5e9"
    elseif tr >= 1500 then return "#2563eb"
    else return "#475569" end
  elseif map_mode == "unrest" then
    local u = city.unrest or 0
    if u >= 50 then return "#dc2626"
    elseif u >= 30 then return "#ea580c"
    elseif u >= 15 then return "#ca8a04"
    else return "#16a34a" end
  elseif map_mode == "diplomacy" then
    local pf = st and st.player_faction
    if city.faction_id == pf then return "#3b82f6" end
    if not city.faction_id then return "#64748b" end
    local rel = (st and st.relations and st.relations[pf] and st.relations[pf][city.faction_id]) or 0
    if rel >= 40 then return "#22c55e"
    elseif rel >= 15 then return "#14b8a6"
    elseif rel <= -20 then return "#ef4444"
    else return "#64748b" end
  end
  return city.faction_id and FACTION_COLORS[city.faction_id] or nil
end

local function draw_territory_overlay(self, g, st, map_mode)
  if not st or not st.cities or #st.cities == 0 then return end
  map_mode = map_mode or "political"
  local sig = territory_sig(st)
  if not self._territory_cache or self._territory_cache.sig ~= sig then
    self._territory_cache = self:compute_territory_grid(st, M.TERRITORY_CELL)
  end
  local cache = self._territory_cache
  local mr = M.MAP_RECT
  local cs = cache.cell
  local has_alpha = (type(g.alpha) == "function")
  local pfid = st.player_faction

  g.clip(mr.x, mr.y, mr.w, mr.h)
  for r = 1, cache.rows do
    local row_t = cache.cells[r]
    local py = mr.y + (r - 1) * cs
    for col = 1, cache.cols do
      local cell = row_t[col]
      local fid = cell and cell.faction_id
      local cid = cell and cell.city_id
      local cobj = (map_mode ~= "political" and cid) and get_city(st, cid) or nil
      local fcol = (map_mode == "political") and (fid and FACTION_COLORS[fid] or nil) or city_mode_color(st, cobj, map_mode)
      if fcol then
        local px = mr.x + (col - 1) * cs
        local is_player = (fid == pfid)
        -- Soft dithered edge check: cell borders another faction
        local n_up = (r > 1) and cache.cells[r - 1][col].faction_id or fid
        local n_dn = (r < cache.rows) and cache.cells[r + 1][col].faction_id or fid
        local n_lt = (col > 1) and row_t[col - 1].faction_id or fid
        local n_rt = (col < cache.cols) and row_t[col + 1].faction_id or fid
        local is_edge = (n_up ~= fid or n_dn ~= fid or n_lt ~= fid or n_rt ~= fid)

        if has_alpha then
          if map_mode == "political" then
            g.alpha(is_player and 0.68 or 0.56)
          else
            g.alpha(0.54)
          end
          g.fill(px, py, cs, cs, fcol)
          if is_edge then
            g.alpha(is_player and 1.0 or 0.90)
            local bcol = (map_mode == "political" and is_player) and COL_GOLD or fcol
            if n_up ~= fid then
              g.line(px, py, px + cs - 1, py, bcol)
              if map_mode == "political" and is_player then g.line(px, py + 1, px + cs - 1, py + 1, bcol) end
            end
            if n_dn ~= fid then
              g.line(px, py + cs - 1, px + cs - 1, py + cs - 1, bcol)
              if map_mode == "political" and is_player then g.line(px, py + cs - 2, px + cs - 1, py + cs - 2, bcol) end
            end
            if n_lt ~= fid then
              g.line(px, py, px, py + cs - 1, bcol)
              if map_mode == "political" and is_player then g.line(px + 1, py, px + 1, py + cs - 1, bcol) end
            end
            if n_rt ~= fid then
              g.line(px + cs - 1, py, px + cs - 1, py + cs - 1, bcol)
              if map_mode == "political" and is_player then g.line(px + cs - 2, py, px + cs - 2, py + cs - 1, bcol) end
            end
          end
        else
          -- Subtle checkerboard fallback when alpha blending unavailable
          if ((r + col) % 2 == 0) then
            g.fill(px, py, cs - 2, cs - 2, fcol)
          end
        end
      end
    end
  end
  if has_alpha then g.alpha(1.0) end
  g.clip()
end

-- UX_TOOLTIPS: Rich hover tooltips on map cities, top-bar pills, and map-mode pills
local MODE_TIPS = {
  political = "정치 지도 (F1): 세력별 영토 색상",
  dev       = "개발 지도 (F2): 개발·상업·농업 평균",
  troops    = "병력 지도 (F3): 도시별 주둔 병력",
  unrest    = "불안 지도 (F4): 민심 불안도",
  diplomacy = "외교 지도 (F5): 자국/동맹/우호/적대",
}
local TOP_TIPS = {
  idle_roster = "유휴 장수 수 (클릭: 장수일람 열기)",
  hub         = "행동 허브 열기 (U)",
  end_turn    = "턴 종료 (Space/N, 유휴 장수 확인)",
}

-- UX_SIDE_QUICKLINKS: Clickable EU4 screen pills + victory tracker above minimap
local SIDE_QL_BTNS = {
  { id = "diplo",    label = "외교" },
  { id = "war",      label = "전쟁" },
  { id = "estates",  label = "파벌" },
  { id = "missions", label = "미션" },
}

function M:hit_side_quicklink(mx, my)
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  local by = 272
  if my < by or my > by + 18 then return nil end
  local bx = 456
  for _, b in ipairs(SIDE_QL_BTNS) do
    if mx >= bx and mx < bx + 40 then return b.id end
    bx = bx + 42
  end
  return nil
end

local function draw_side_quicklinks(self, g, st, ctx)
  local by = 272
  local bx = 456
  local mx = tonumber(ctx and ctx.mouse_x) or -9999
  local my = tonumber(ctx and ctx.mouse_y) or -9999
  for _, b in ipairs(SIDE_QL_BTNS) do
    local hov = (my >= by and my <= by + 18 and mx >= bx and mx < bx + 40)
    g.fill(bx, by, 40, 18, hov and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
    g.rect(bx, by, 40, 18, hov and COL_TEXT or ((b.id == "war") and COL_ENEMY or COL_PLAYER))
    g.text(bx + 6, by + 2, b.label, (b.id == "war") and COL_ENEMY or COL_TEXT)
    bx = bx + 42
  end
  if st and st.cities and #st.cities > 0 then
    local p_cnt, p_tr, p_g = faction_summary(self.engine, st)
    local tot = #st.cities
    local score = p_cnt * 100 + math.floor(p_tr / 100) + math.floor(p_g / 1000)
    g.text(456, 294, u8sub(string.format("통일 %d/%d · %d점", p_cnt, tot, score), 22), COL_GOLD)
  end
end

-- UX_MINIMAP: Compact clickable faction-colored minimap in bottom of PANEL_RECT
local MINIMAP_RECT = { x = 456, y = 316, w = 168, h = 64 }
M.MINIMAP_RECT = MINIMAP_RECT

function M:minimap_city_pos(c)
  local cx, cy = self:city_pos(c)
  local mr = M.MAP_RECT
  local mm = MINIMAP_RECT
  local rx = math.max(0, math.min(1, (cx - mr.x) / mr.w))
  local ry = math.max(0, math.min(1, (cy - mr.y) / mr.h))
  return math.floor(mm.x + 6 + rx * (mm.w - 12) + 0.5),
         math.floor(mm.y + 6 + ry * (mm.h - 12) + 0.5)
end

function M:hit_minimap(st, mx, my)
  if not st or not st.cities then return nil end
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  local mm = MINIMAP_RECT
  if mx < mm.x or mx > mm.x + mm.w or my < mm.y or my > mm.y + mm.h then return nil end
  local best_id, best_d2 = nil, 144 -- 12px click radius
  for _, c in ipairs(st.cities) do
    local px, py = self:minimap_city_pos(c)
    local d2 = (mx - px) * (mx - px) + (my - py) * (my - py)
    if d2 < best_d2 then
      best_d2 = d2
      best_id = c.id
    end
  end
  return best_id
end

local function draw_minimap(self, g, st, cur, ctx)
  if not st or not st.cities then return end
  local mm = MINIMAP_RECT
  local mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local mmy = tonumber(ctx and ctx.mouse_y) or -9999
  local hov_mm = (mmx >= mm.x and mmx <= mm.x + mm.w and mmy >= mm.y and mmy <= mm.y + mm.h)
  g.fill(mm.x, mm.y, mm.w, mm.h, "#0b1420")
  g.rect(mm.x, mm.y, mm.w, mm.h, hov_mm and COL_GOLD or COL_BORDER)
  for _, c in ipairs(st.cities) do
    local px, py = self:minimap_city_pos(c)
    local col = FACTION_COLORS[c.faction_id] or COL_MUTED
    local is_cur = (cur and cur.id == c.id)
    local is_hov = (ctx and ctx.hover_city == c.id)
    if is_cur or is_hov then
      g.fill_circle(px, py, 4, is_hov and COL_TEXT or COL_GOLD)
    end
    g.fill_circle(px, py, 2, col)
  end
  local ox = (ctx and ctx.map_ox) or 0
  local oy = (ctx and ctx.map_oy) or 0
  if ox ~= 0 or oy ~= 0 then
    local vx = math.max(mm.x + 2, math.min(mm.x + mm.w - 30, mm.x + 6 - math.floor(ox * 0.25)))
    local vy = math.max(mm.y + 2, math.min(mm.y + mm.h - 20, mm.y + 6 - math.floor(oy * 0.25)))
    g.rect(vx, vy, 28, 18, COL_GOLD)
  end
end

-- UX_ENTRY_FLOW: Optional 2-screen skippable intro briefing overlay (rendered over map)
function M:hit_intro_brief(ctx, mx, my)
  if not ctx or (ctx.intro_step or 0) <= 0 then return nil end
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  local x, y, w, h = 92, 92, 456, 268
  local by = y + h - 42
  if my < by or my > by + 26 then return nil end
  if mx >= x + 22 and mx < x + 132 then return "skip" end
  if mx >= x + w - 142 and mx < x + w - 22 then return "next" end
  return nil
end

local function draw_intro_brief(self, g, ctx)
  local step = ctx and ctx.intro_step or 0
  if step <= 0 then return end
  local st = ctx and ctx.st
  local x, y, w, h = 92, 92, 456, 268
  g.fill(x, y, w, h, COL_PANEL)
  g.rect(x, y, w, h, COL_GOLD)
  g.rect(x + 2, y + 2, w - 4, h - 4, COL_PLAYER)

  local fac = st and get_faction(st, st.player_faction) or nil
  local fname = fac and fac.name or (st and st.player_faction or "?")
  local cnt, troops, gold, food = faction_summary(self.engine, st)

  if step == 1 then
    g.text(x + 18, y + 16, string.format("출사표 · %d년 %s (%d/2)", st and st.year or 190, u8sub(fname, 6), step), COL_GOLD)
    g.line(x + 14, y + 40, x + w - 14, y + 40, COL_BORDER)
    g.fill(x + 16, y + 48, w - 32, 122, COL_PANEL_ALT)
    g.rect(x + 16, y + 48, w - 32, 122, COL_BORDER)
    g.text(x + 20, y + 58, string.format("보유 도시: %d개   ·   병력: %s", cnt, format_num(troops)), COL_TEXT)
    g.text(x + 20, y + 82, string.format("국고: 금 %s   ·   군량: 식 %s", format_num(gold), format_num(food)), COL_TEXT)
    g.text(x + 20, y + 114, "목표: 모든 적 세력을 통합하여 천하를 통일하십시오.", COL_PLAYER)
    g.text(x + 20, y + 138, "매달 장수에게 임무를 맡기고, 결산을 거쳐 세력을 키우세요.", COL_MUTED)
  else
    g.text(x + 18, y + 16, string.format("첫 턴 안내 · 핵심 조작 (%d/2)", step), COL_GOLD)
    g.line(x + 14, y + 40, x + w - 14, y + 40, COL_BORDER)
    g.fill(x + 16, y + 48, w - 32, 122, COL_PANEL_ALT)
    g.rect(x + 16, y + 48, w - 32, 122, COL_BORDER)
    g.text(x + 20, y + 58, "1. 상단 [유휴N] 클릭 → 장수일람에서 임무 배정 (W 자동배정)", COL_TEXT)
    g.text(x + 20, y + 82, "2. [U] 행동 허브 · [V] 전쟁/강화 · [Y] 외교 · [E] 파벌 · [K] 미션", COL_TEXT)
    g.text(x + 20, y + 106, "3. [F1~F5] 지도 모드 · [J] 알림 피드 · [O] 설정/저장", COL_TEXT)
    g.text(x + 20, y + 138, "4. 준비가 끝나면 우상단 [턴종료] 또는 Space로 월말 결산!", COL_GOLD)
  end

  local mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local mmy = tonumber(ctx and ctx.mouse_y) or -9999
  local by = y + h - 42
  local hov_s = (mmx >= x + 22 and mmx < x + 132 and mmy >= by and mmy <= by + 26)
  g.fill(x + 22, by, 110, 26, hov_s and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(x + 22, by, 110, 26, hov_s and COL_GOLD or COL_BORDER)
  g.text(x + 36, by + 6, "건너뛰기", hov_s and COL_GOLD or COL_MUTED)
  local hov_n = (mmx >= x + w - 142 and mmx < x + w - 22 and mmy >= by and mmy <= by + 26)
  g.fill(x + w - 142, by, 120, 26, hov_n and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(x + w - 142, by, 120, 26, COL_GOLD)
  g.text(x + w - 116, by + 6, (step == 1) and "다음 →" or "캠페인 시작", COL_GOLD)
end

-- UX_ONBOARDING: Non-blocking first-turn flow hint banner (dismissible via [X])
function M:hit_onboarding_close(ctx, mx, my)
  if not ctx or ctx.onboarding_dismissed then return false end
  if not (ctx.st and (ctx.st.turn_count or 1) <= 1) then return false end
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  local mr = M.MAP_RECT
  local bx = mr.x + mr.w - 24
  local by = mr.y + mr.h - 46
  return (mx >= bx and mx <= bx + 18 and my >= by and my <= by + 18)
end

local function draw_onboarding_hint(self, g, ctx)
  if not ctx or ctx.onboarding_dismissed or (ctx.intro_step or 0) > 0 then return end
  if not (ctx.st and (ctx.st.turn_count or 1) <= 1) then return end
  local idle_cnt = 0
  if self.engine and self.engine.assignments and type(self.engine.assignments.get_city_roster) == "function"
    and self.engine.state and type(self.engine.state.faction_cities) == "function" then
    local okc, pcs = pcall(self.engine.state.faction_cities, ctx.st, ctx.st.player_faction)
    if okc and type(pcs) == "table" then
      for _, c in ipairs(pcs) do
        local okr, roster = pcall(self.engine.assignments.get_city_roster, ctx.st, c.id)
        if okr and type(roster) == "table" then
          for _, row in ipairs(roster) do if row.idle then idle_cnt = idle_cnt + 1 end end
        end
      end
    end
  end
  local mr = M.MAP_RECT
  local hx = mr.x + 6
  local hy = mr.y + mr.h - 46
  local hw = mr.w - 12
  if type(g.alpha) == "function" then g.alpha(0.92) end
  g.fill(hx, hy, hw, 18, COL_PANEL)
  if type(g.alpha) == "function" then g.alpha(1.0) end
  g.rect(hx, hy, hw, 18, (idle_cnt > 0) and COL_GOLD or COL_GREEN)
  local txt = (idle_cnt > 0)
    and string.format("1단계: 상단 [유휴%d] 클릭 → 장수일람 임무 배정 (W 자동)", idle_cnt)
    or  "2단계: 모든 장수 배치 완료! [Spc/턴종료]로 첫 달 결산하기"
  g.text(hx + 6, hy + 2, u8sub(txt, 46), (idle_cnt > 0) and COL_GOLD or COL_GREEN)
  local mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local mmy = tonumber(ctx and ctx.mouse_y) or -9999
  local bx = mr.x + mr.w - 24
  local hov_x = (mmx >= bx and mmx <= bx + 18 and mmy >= hy and mmy <= hy + 18)
  if hov_x then
    g.fill(bx, hy + 1, 16, 16, COL_HILITE or COL_BORDER)
    g.rect(bx, hy + 1, 16, 16, COL_GOLD)
  end
  g.text(hx + hw - 16, hy + 2, "X", hov_x and COL_GOLD or COL_MUTED)
end

-- UX_SPEED_BAR: Speed toggle (1x/2x/skip) & quick-save pills in bottom-right of MAP_RECT
function M:hit_speed_bar(mx, my)
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  local mr = M.MAP_RECT
  local by = mr.y + mr.h - 23
  if my < by or my > by + 18 then return nil end
  local sx = mr.x + mr.w - 114
  if mx >= sx and mx < sx + 54 then return "speed" end
  if mx >= sx + 58 and mx < sx + 110 then return "qsave" end
  return nil
end

local function draw_speed_bar(g, ctx)
  local mr = M.MAP_RECT
  local by = mr.y + mr.h - 23
  local sx = mr.x + mr.w - 114
  local sp = (ctx and ctx.anim_speed)
  if sp == nil then sp = 1 end
  local slbl = (sp == 0) and "스킵" or (tostring(sp) .. "x")
  local mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local mmy = tonumber(ctx and ctx.mouse_y) or -9999
  local hov_sp = (mmy >= by and mmy <= by + 18 and mmx >= sx and mmx < sx + 54)
  local hov_qs = (mmy >= by and mmy <= by + 18 and mmx >= sx + 58 and mmx < sx + 110)
  if type(g.alpha) == "function" then g.alpha(0.92) end
  g.fill(sx, by, 54, 18, hov_sp and (COL_HILITE or COL_BORDER) or COL_PANEL)
  g.fill(sx + 58, by, 52, 18, hov_qs and (COL_HILITE or COL_BORDER) or COL_PANEL)
  if type(g.alpha) == "function" then g.alpha(1.0) end
  g.rect(sx, by, 54, 18, hov_sp and COL_TEXT or ((sp == 0) and COL_GOLD or COL_PLAYER))
  g.text(sx + 8, by + 2, "속도:" .. slbl, (sp == 0) and COL_GOLD or COL_TEXT)
  g.rect(sx + 58, by, 52, 18, hov_qs and COL_TEXT or COL_GREEN)
  g.text(sx + 70, by + 2, "저장", COL_GREEN)
end

-- UX_NOTIFICATIONS: EU4-style clickable alert banners in top-left of MAP_RECT
local function build_alerts(self, ctx)
  local st = ctx and ctx.st
  if not st or not st.cities then return {} end
  local alerts = {}
  local pf = st.player_faction
  local pcs = {}
  if self.engine and self.engine.state and type(self.engine.state.faction_cities) == "function" then
    local ok, list = pcall(self.engine.state.faction_cities, st, pf)
    if ok and type(list) == "table" then pcs = list end
  end

  -- 1. Idle officers
  local idle_cnt = 0
  local asgs = self.engine and self.engine.assignments
  if asgs and type(asgs.get_city_roster) == "function" then
    for _, c in ipairs(pcs) do
      local okr, roster = pcall(asgs.get_city_roster, st, c.id)
      if okr and type(roster) == "table" then
        for _, row in ipairs(roster) do if row.idle then idle_cnt = idle_cnt + 1 end end
      end
    end
  end
  if idle_cnt > 0 then
    alerts[#alerts + 1] = {
      id = "idle",
      label = "유휴" .. tostring(idle_cnt),
      col = COL_GOLD,
      action = "roster",
      tip = string.format("유휴 장수 %d명 대기 중 (클릭: 장수일람)", idle_cnt),
    }
  end

  -- 2. High unrest city
  for _, c in ipairs(pcs) do
    if (c.unrest or 0) >= 30 then
      alerts[#alerts + 1] = {
        id = "unrest",
        label = "불안!",
        col = COL_ENEMY,
        action = "city_unrest",
        city_id = c.id,
        tip = string.format("%s 민심 불안 %d (클릭: 이동)", c.name or "?", c.unrest or 0),
      }
      break
    end
  end

  -- C11b: Active civil war alert
  local fam_a = self.engine and self.engine.family
  if fam_a and type(fam_a.active_civil_wars) == "function" then
    local cws = fam_a.active_civil_wars(st, pf)
    if cws and #cws > 0 then
      alerts[#alerts + 1] = {
        id = "civil_war",
        label = "내전!",
        col = COL_ENEMY,
        action = "family_heirs",
        tip = string.format("내전 진행 중 (잔여 %d턴, 클릭: [T] 후계·명분)", cws[1].turns_left or 0),
      }
    end
  end

  -- C8a: Active narrative event chain alert
  local ec_m = self.engine and self.engine.event_chains
  if ec_m and type(ec_m.active) == "function" then
    local act = ec_m.active(st)
    if act and #act > 0 then
      alerts[#alerts + 1] = {
        id = "chain",
        label = "서사!",
        col = COL_PLAYER,
        action = "family_chains",
        tip = string.format("연쇄 서사 진행 중: %s (클릭: [T] 서사)", act[1].title or act[1].chain_id),
      }
    end
  end

  -- C8a: High betrayal risk officer alert
  local amb_m = self.engine and self.engine.ambition
  if amb_m and type(amb_m.at_risk) == "function" then
    local risks = amb_m.at_risk(st, pf, 60)
    if risks and #risks > 0 then
      alerts[#alerts + 1] = {
        id = "betrayal",
        label = "배반" .. tostring(#risks),
        col = COL_ENEMY,
        action = "family_ambition",
        tip = string.format("배반 위험 장수 %d명 (클릭: [T] 포상)", #risks),
      }
    end
  end

  -- 3. Low food city
  for _, c in ipairs(pcs) do
    if (c.food or 0) < 400 then
      alerts[#alerts + 1] = {
        id = "food",
        label = "식량!",
        col = "#ea580c",
        action = "city_focus",
        city_id = c.id,
        tip = string.format("%s 식량 부족 %d (클릭: 이동)", c.name or "?", c.food or 0),
      }
      break
    end
  end

  -- 4. Active plot warning
  if type(st.active_plots) == "table" and #st.active_plots > 0 then
    for _, pl in ipairs(st.active_plots) do
      local pc = pl.city_id and get_city(st, pl.city_id)
      if pc and pc.faction_id == pf then
        alerts[#alerts + 1] = {
          id = "plot",
          label = "음모!",
          col = "#dc2626",
          action = "city_detail",
          city_id = pc.id,
          tip = string.format("%s 음모 징후 감지 (클릭: 확인)", pc.name or "?"),
        }
        break
      end
    end
  end

  -- 5. Available mission
  local mis = self.engine and self.engine.missions
  if mis and type(mis.get_available) == "function" then
    local okm, list = pcall(mis.get_available, st, pf)
    if okm and type(list) == "table" and #list > 0 then
      alerts[#alerts + 1] = {
        id = "mission",
        label = "임무",
        col = COL_PLAYER,
        action = "hub_missions",
        tip = string.format("수행 가능 임무 %d건 (클릭: 허브)", #list),
      }
    end
  end
  return alerts
end

function M:hit_alert(ctx, mx, my)
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  local mr = M.MAP_RECT
  local by = mr.y + 4
  if my < by or my > by + 18 then return nil end
  local alerts = build_alerts(self, ctx)
  local ax = mr.x + 4
  for _, al in ipairs(alerts) do
    if mx >= ax and mx < ax + 46 then
      return al
    end
    ax = ax + 49
  end
  return nil
end

local function draw_alerts_strip(self, g, ctx)
  local alerts = build_alerts(self, ctx)
  self._last_alerts = alerts
  if #alerts == 0 then return end
  local mr = M.MAP_RECT
  local mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local mmy = tonumber(ctx and ctx.mouse_y) or -9999
  local ax = mr.x + 4
  local ay = mr.y + 4
  for _, al in ipairs(alerts) do
    if ax + 46 > mr.x + mr.w - 224 then break end
    local hov = (mmx >= ax and mmx < ax + 46 and mmy >= ay and mmy <= ay + 18)
    if type(g.alpha) == "function" then g.alpha(0.92) end
    g.fill(ax, ay, 46, 18, hov and (COL_HILITE or COL_BORDER) or COL_PANEL)
    if type(g.alpha) == "function" then g.alpha(1.0) end
    g.rect(ax, ay, 46, 18, hov and COL_GOLD or (al.col or COL_GOLD))
    g.text(ax + 4, ay + 2, u8sub(al.label, 5), hov and COL_GOLD or (al.col or COL_TEXT))
    ax = ax + 49
  end
end

local function build_tooltip(self, ctx)
  if not ctx then return nil end
  local mx, my = tonumber(ctx.mouse_x), tonumber(ctx.mouse_y)
  if not mx or not my or mx < 0 or my < 0 then return nil end
  local st = ctx.st
  -- 1. Top bar pills & summary numbers explanation
  local top = self:hit_top_bar(mx, my)
  if top and TOP_TIPS[top] then
    return { title = "HUD 안내", lines = { TOP_TIPS[top] }, mx = mx, my = my }
  end
  if my >= 3 and my <= 27 and mx >= 120 and mx < 410 then
    return {
      title = "세력 자원 요약",
      lines = {
        "도: 보유 도시 수 (전 도시 통일 시 승리)",
        "병/금/식: 총 병력 · 국고 · 군량 합계",
        "안: 국가 안정도 (-3~+3, 수입/반란 영향)",
      },
      mx = mx,
      my = my,
    }
  end
  -- 2. Map mode pills
  local mm = self:hit_map_mode(mx, my)
  if mm and MODE_TIPS[mm] then
    return { title = "지도 모드", lines = { MODE_TIPS[mm] }, mx = mx, my = my }
  end
  -- 2b. Alert banner pills
  local al = self:hit_alert(ctx, mx, my)
  if al and al.tip then
    return { title = "알림", lines = { al.tip }, mx = mx, my = my }
  end
  -- 2c. Speed bar pills
  local sb = self:hit_speed_bar(mx, my)
  if sb == "speed" then
    return { title = "전황 연출 속도", lines = { "클릭: 1x → 2x → 스킵 전환" }, mx = mx, my = my }
  elseif sb == "qsave" then
    return { title = "빠른 저장", lines = { "클릭: 슬롯 1에 현재 진행 즉시 저장" }, mx = mx, my = my }
  end
  -- 2d. Side panel quick-link pills
  local ql = self:hit_side_quicklink(mx, my)
  if ql then
    local qtips = {
      diplo    = "외교·반포위망 화면 열기 [Y]",
      war      = "전쟁·강화 협상 화면 열기 [V]",
      estates  = "조정 파벌·특권 관리 화면 열기 [E]",
      missions = "미션·국가 결정 화면 열기 [K]",
    }
    if qtips[ql] then
      return { title = "바로가기", lines = { qtips[ql] }, mx = mx, my = my }
    end
  end
  -- 2e. Minimap hover tooltip
  local mr_mm = MINIMAP_RECT
  if mr_mm and mx >= mr_mm.x and mx <= mr_mm.x + mr_mm.w and my >= mr_mm.y and my <= mr_mm.y + mr_mm.h then
    return { title = "미니맵", lines = { "클릭: 해당 지역으로 도시 선택 이동", "[Home] 지도 원위치 복귀" }, mx = mx, my = my }
  end
  -- 2f. Bottom command bar button tooltips
  if my >= 402 and my <= 426 then
    local cmd_tips = {
      develop  = "개발 [1/d]: 정치력 기반 도시 개발도 상승 (세입 증가)",
      commerce = "상업 [2/c]: 지력 기반 상업도 상승 (금 수입 증가)",
      agri     = "농업 [3/a]: 정치력 기반 농업도 상승 (식량 수입 증가)",
      recruit  = "징병 [4/r]: 매력 기반 병력 모집 (금·식량 소모)",
      fortify  = "축성 [5/f]: 통솔 기반 방어력 상승 (공성 피해 감소)",
      attack   = "출진 [6/x]: 인접 적 도시로 공격 출진",
      end_turn = "턴 종료 [Space/n]: 월말 결산 · AI 턴 · 전황 연출 진행",
    }
    for _, b in ipairs(M.BUTTONS) do
      if mx >= b.x and mx <= b.x + b.w and cmd_tips[b.id] then
        return { title = b.label, lines = { cmd_tips[b.id] }, mx = mx, my = my }
      end
    end
  end
  -- 3. City marker
  if st and st.cities then
    local cid = self:hit_city(st, mx, my)
    if type(cid) == "table" then cid = cid.id end
    if cid then
      local c = get_city(st, cid)
      if c then
        local fac = get_faction(st, c.faction_id)
        local fname = fac and fac.name or "중립"
        local lines = {
          string.format("병 %s · 금 %s · 식 %s",
            format_num(c.troops or 0), format_num(c.gold or 0), format_num(c.food or 0)),
          string.format("개%d 상%d 농%d 방%d 불%d",
            c.dev or 0, c.commerce or 0, c.agri or 0, c.defense or 0, c.unrest or 0),
        }
        local asgs = self.engine and self.engine.assignments
        if asgs and type(asgs.get_city_roster) == "function" then
          local okr, roster = pcall(asgs.get_city_roster, st, c.id)
          if okr and type(roster) == "table" then
            local idle_n = 0
            for _, row in ipairs(roster) do if row.idle then idle_n = idle_n + 1 end end
            lines[#lines + 1] = string.format("장수 %d명 · 유휴 %d명", #roster, idle_n)
          end
        end
        return {
          title = u8sub(c.name or "?", 6) .. " (" .. u8sub(fname, 4) .. ")",
          lines = lines,
          mx = mx,
          my = my,
        }
      end
    end
  end
  return nil
end

local function draw_tooltip(self, g, ctx)
  local tip = build_tooltip(self, ctx)
  self._last_tooltip = tip
  if not tip then return end
  local w = 224
  local h = 24 + (#tip.lines * 15)
  local tx = tip.mx + 14
  local ty = tip.my + 14
  if tx + w > M.W - 4 then tx = math.max(4, tip.mx - w - 10) end
  if ty + h > M.H - 4 then ty = math.max(4, tip.my - h - 10) end
  if type(g.alpha) == "function" then g.alpha(0.94) end
  g.fill(tx, ty, w, h, COL_PANEL)
  if type(g.alpha) == "function" then g.alpha(1.0) end
  g.rect(tx, ty, w, h, COL_GOLD)
  g.text(tx + 8, ty + 5, u8sub(tip.title, 26), COL_GOLD)
  for i, ln in ipairs(tip.lines) do
    g.text(tx + 8, ty + 21 + (i - 1) * 15, u8sub(ln, 28), COL_TEXT)
  end
end

local function draw_faction_legend(g, st, map_mode)
  if not st or not st.cities then return end
  map_mode = map_mode or "political"
  local mr = M.MAP_RECT
  if map_mode ~= "political" then
    local scales = {
      dev = {
        { "#22c55e", "80+" }, { "#2e8b57", "60+" }, { "#b8860b", "35+" }, { "#6b4423", "<35" },
      },
      troops = {
        { "#eab308", "7k+" }, { "#0ea5e9", "3.5k" }, { "#2563eb", "1.5k" }, { "#475569", "<1.5k" },
      },
      unrest = {
        { "#dc2626", "50+" }, { "#ea580c", "30+" }, { "#ca8a04", "15+" }, { "#16a34a", "<15" },
      },
      diplomacy = {
        { "#3b82f6", "자국" }, { "#22c55e", "동맹" }, { "#14b8a6", "우호" }, { "#64748b", "중립" }, { "#ef4444", "적대" },
      },
    }
    local mode_titles = { dev = "개발도", troops = "병력", unrest = "치안불안", diplomacy = "외교" }
    local items = scales[map_mode] or {}
    if #items == 0 then return end
    local lx = mr.x + 6
    local lw = 78
    local lh = 22 + #items * 14
    local ly = mr.y + mr.h - lh - 6
    if type(g.alpha) == "function" then g.alpha(0.84) end
    g.fill(lx, ly, lw, lh, COL_PANEL)
    if type(g.alpha) == "function" then g.alpha(1.0) end
    g.rect(lx, ly, lw, lh, COL_GOLD)
    g.text(lx + 5, ly + 3, mode_titles[map_mode] or map_mode, COL_GOLD)
    for i, it in ipairs(items) do
      local iy = ly + 19 + (i - 1) * 14
      g.fill(lx + 5, iy + 2, 8, 8, it[1])
      g.text(lx + 18, iy, it[2], COL_TEXT)
    end
    return
  end
  local counts = {}
  local order = {}
  for _, c in ipairs(st.cities) do
    local fid = c.faction_id
    if fid then
      if not counts[fid] then
        counts[fid] = 0
        order[#order + 1] = fid
      end
      counts[fid] = counts[fid] + 1
    end
  end
  if #order == 0 then return end
  table.sort(order, function(a, b)
    if a == st.player_faction then return true end
    if b == st.player_faction then return false end
    return counts[a] > counts[b]
  end)
  local show = math.min(#order, 6)
  local mr = M.MAP_RECT
  local lx = mr.x + 6
  local lw = 90
  local lh = 8 + show * 14
  local ly = mr.y + mr.h - lh - 6
  if type(g.alpha) == "function" then g.alpha(0.82) end
  g.fill(lx, ly, lw, lh, COL_PANEL)
  if type(g.alpha) == "function" then g.alpha(1.0) end
  g.rect(lx, ly, lw, lh, COL_BORDER)
  for i = 1, show do
    local fid = order[i]
    local fac = get_faction(st, fid)
    local fname = fac and fac.name or fid
    local fcol = FACTION_COLORS[fid] or COL_MUTED
    local iy = ly + 5 + (i - 1) * 14
    g.fill(lx + 5, iy + 2, 8, 8, fcol)
    if fid == st.player_faction then
      g.rect(lx + 4, iy + 1, 10, 10, COL_GOLD)
    end
    g.text(lx + 18, iy, u8sub(fname, 3) .. " " .. tostring(counts[fid]),
      (fid == st.player_faction) and COL_GOLD or COL_TEXT)
  end
end

local function draw_map_view(self, g, ctx, cur, targets_map, active_target)
  local st = ctx and ctx.st
  local mr = M.MAP_RECT

  draw_tilemap_bg(self, g)
  draw_territory_overlay(self, g, st, ctx and ctx.map_mode or "political")

  if st and st.cities then
    -- 1. Road connections
    local drawn = {}
    for _, c in ipairs(st.cities) do
      local x1, y1 = self:city_pos(c)
      for _, nid in ipairs(c.neighbors or {}) do
        local key = c.id < nid and (c.id .. "-" .. nid) or (nid .. "-" .. c.id)
        if not drawn[key] then
          drawn[key] = true
          local nc = get_city(st, nid)
          if nc then
            local x2, y2 = self:city_pos(nc)
            local hi = cur and (c.id == cur.id or nc.id == cur.id)
            g.line(x1, y1, x2, y2, hi and COL_ROAD_HI or COL_ROAD)
          end
        end
      end
    end

    -- 2. Selected city glow using blend("add") + alpha(0.35), then restore
    if cur then
      local cx, cy = self:city_pos(cur)
      if type(g.blend) == "function" then g.blend("add") end
      if type(g.alpha) == "function" then g.alpha(0.35) end
      g.fill_circle(cx, cy, 12, COL_PLAYER)
      g.circle(cx, cy, 15, COL_TEXT)
      if type(g.blend) == "function" then g.blend("alpha") end
      if type(g.alpha) == "function" then g.alpha(1.0) end
    end

    -- 3. Attack target pulse highlight
    if targets_map then
      for tid, _ in pairs(targets_map) do
        local tc = get_city(st, tid)
        if tc then
          local tx, ty = self:city_pos(tc)
          local is_act = active_target and active_target.id == tid
          if type(g.blend) == "function" then g.blend("add") end
          if type(g.alpha) == "function" then g.alpha(is_act and 0.45 or 0.25) end
          g.fill_circle(tx, ty, is_act and 13 or 10, COL_ENEMY)
          if type(g.blend) == "function" then g.blend("alpha") end
          if type(g.alpha) == "function" then g.alpha(1.0) end
        end
      end
    end

    -- 4. City markers (per-faction colors from FACTION_COLORS, fallback for unknown factions)
    for _, c in ipairs(st.cities) do
      local cx, cy = self:city_pos(c)
      local color = COL_NEUTRAL
      if c.faction_id then
        color = FACTION_COLORS[c.faction_id] or COL_ENEMY
      end
      g.fill_circle(cx, cy, 5, color)
      g.circle(cx, cy, 6, COL_BG)
      if c.faction_id == st.player_faction then
        g.circle(cx, cy, 7, COL_PLAYER)
      end
      if is_capital(st, c) then
        g.circle(cx, cy, 8, COL_GOLD)
      end
      if cur and c.id == cur.id then
        g.circle(cx, cy, 9, COL_TEXT)
      end
      if ctx and ctx.hover_city == c.id then
        g.circle(cx, cy, 11, COL_GOLD)
      end
      if active_target and c.id == active_target.id then
        g.circle(cx, cy, 10, COL_GOLD)
      end
    end

    -- 5. City names clipped inside MAP_RECT
    for _, c in ipairs(st.cities) do
      local cx, cy = self:city_pos(c)
      local label = short_city_name(c.name)
      local lx = cx - 16
      local ly = cy + 7
      if lx < mr.x + 2 then lx = mr.x + 2 end
      if lx + 34 > mr.x + mr.w - 2 then lx = mr.x + mr.w - 36 end
      if ly + 16 > mr.y + mr.h - 2 then ly = cy - 22 end
      local is_hov = (ctx and ctx.hover_city == c.id)
      local is_cur = (cur and c.id == cur.id)
      g.fill(lx - 1, ly + 1, 34, 14, is_hov and "#1e293be0" or "#0d1117b0")
      if is_hov or is_cur then
        g.rect(lx - 1, ly + 1, 34, 14, is_hov and COL_GOLD or COL_BORDER_HI)
      end
      local tcol = (is_cur or is_hov) and COL_GOLD or COL_TEXT
      if active_target and c.id == active_target.id then
        tcol = COL_ENEMY
      end
      g.text(lx, ly, label, tcol)
    end
  end

  g.clip()
  g.rect(mr.x, mr.y, mr.w, mr.h, COL_BORDER)
end

local TRAIT_AXES = { "social", "daring", "cold", "principle", "dominance", "suspicion" }
local TRAIT_LABELS = {
  social    = "사교",
  daring    = "대담",
  cold      = "냉철",
  principle = "원칙",
  dominance = "지배욕",
  suspicion = "의심",
}
local TRAIT_COLORS = {
  social    = "#56d364",
  daring    = "#ffd400",
  cold      = "#7dd3fc",
  principle = "#56d364",
  dominance = "#f85149",
  suspicion = "#f85149",
}

local function dominant_trait(engine, g)
  if not g then return nil, nil, nil end
  if engine and engine.personality and type(engine.personality.dominant) == "function" then
    local ok, axis, label, val = pcall(engine.personality.dominant, g)
    if ok and axis then
      local lbl = label or TRAIT_LABELS[axis] or axis
      return axis, lbl, math.floor(tonumber(val) or 0)
    end
  end
  if type(g.traits) == "table" then
    local best_axis, best_val = nil, -1
    for _, ax in ipairs(TRAIT_AXES) do
      local v = tonumber(g.traits[ax])
      if v and v > best_val then
        best_axis, best_val = ax, v
      end
    end
    if best_axis then
      return best_axis, TRAIT_LABELS[best_axis] or best_axis, math.floor(best_val)
    end
  end
  return nil, nil, nil
end

local function draw_info_panel(self, g, ctx, cur)
  local pr = M.PANEL_RECT
  g.fill(pr.x, pr.y, pr.w, pr.h, COL_PANEL)
  g.rect(pr.x, pr.y, pr.w, pr.h, COL_BORDER)

  if not cur or not ctx or not ctx.st then
    g.text(pr.x + 12, pr.y + 24, "도시 없음", COL_MUTED)
    return
  end

  local st = ctx.st
  local gens = city_generals(self.engine, st, cur.id, cur.faction_id)
  local sel_idx = math.max(1, math.min(math.max(1, #gens), (ctx and ctx.detail_idx) or 1))
  local lead = gens[sel_idx] or gens[1]
  local pid = lead and (lead.portrait_id or lead.id) or nil

  -- Portrait slot 64x64 at (460, 48)
  draw_portrait_box(self, g, ctx, pid, 460, 48, 64)

  -- Right of portrait: city name & faction
  local fac = get_faction(st, cur.faction_id)
  local fcol = FACTION_COLORS[cur.faction_id] or COL_MUTED
  g.text(532, 48, u8sub(cur.name or "?", 5), COL_GOLD)
  g.text(532, 68, u8sub(fac and fac.name or "중립", 5), fcol)
  g.text(532, 88, u8sub(cur.region or "", 5), COL_MUTED)

  -- Divider
  g.line(pr.x + 8, 120, pr.x + pr.w - 8, 120, COL_BORDER)

  -- City stats
  local sx = pr.x + 10
  local y = 128
  local function stat_tier_col(v)
    v = tonumber(v) or 0
    if v >= 80 then return COL_GREEN end
    if v < 30 then return COL_GOLD end
    return COL_TEXT
  end
  local rows = {
    { "개발", cur.dev or 0,      "상업", cur.commerce or 0 },
    { "농업", cur.agri or 0,     "방어", cur.defense or 0 },
  }
  for _, row in ipairs(rows) do
    g.text(sx, y, row[1], COL_MUTED)
    g.text(sx + 38, y, tostring(row[2]), stat_tier_col(row[2]))
    g.text(sx + 88, y, row[3], COL_MUTED)
    g.text(sx + 126, y, tostring(row[4]), stat_tier_col(row[4]))
    y = y + 20
  end

  local res_rows = {
    { "병력", format_num(cur.troops), COL_PLAYER },
    { "자금", format_num(cur.gold),   COL_GOLD },
    { "식량", format_num(cur.food),   COL_GREEN },
    { "인구", format_num(cur.pop),    COL_TEXT },
  }
  for _, r in ipairs(res_rows) do
    g.text(sx, y, r[1], COL_MUTED)
    g.text(sx + 56, y, r[2], r[3])
    y = y + 20
  end

  -- Lead officer section
  g.line(pr.x + 8, y + 2, pr.x + pr.w - 8, y + 2, COL_BORDER)
  y = y + 10
  if lead then
    g.text(sx, y, "태수 " .. u8sub(lead.name or "?", 5), COL_GOLD)
    y = y + 20
    local st_g = lead.stats or {}
    g.text(sx, y, string.format("무%d 지%d 정%d", st_g.war or 0, st_g.int or 0, st_g.pol or 0), COL_TEXT)
    y = y + 18
    g.text(sx, y, string.format("통%d 매%d 충%d", st_g.ldr or 0, st_g.cha or 0, lead.loyalty or 0), COL_MUTED)
    y = y + 20
    g.text(sx, y, string.format("장수 %d명", #gens), COL_MUTED)
    local unr = math.floor(tonumber(cur.unrest) or 0)
    local ucol = (unr >= 35) and COL_ENEMY or ((unr >= 15) and COL_GOLD or COL_GREEN)
    g.text(sx + 84, y, (unr >= 15) and string.format("불안%d", unr) or "안정", ucol)
    local d_axis, d_label, d_val = dominant_trait(self.engine, lead)
    if d_axis then
      local tcol = TRAIT_COLORS[d_axis] or COL_GOLD
      y = y + 20
      local tag = string.format("[%s%d]", u8sub(d_label or d_axis, 4), d_val or 0)
      g.fill(sx, y - 1, 78, 17, COL_PANEL_ALT)
      g.rect(sx, y - 1, 78, 17, tcol)
      g.text(sx + 6, y, tag, tcol)
      if cur.faction_id == st.player_faction and self.engine and self.engine.assignments and type(self.engine.assignments.get_city_roster) == "function" then
        local okr, rr = pcall(self.engine.assignments.get_city_roster, st, cur.id)
        if okr and type(rr) == "table" then
          local ic = 0
          for _, rrow in ipairs(rr) do if rrow.idle then ic = ic + 1 end end
          if ic > 0 then
            g.fill(sx + 84, y - 1, 52, 17, COL_PANEL_ALT)
            g.rect(sx + 84, y - 1, 52, 17, COL_GOLD)
            g.text(sx + 89, y, string.format("유휴%d", ic), COL_GOLD)
          end
        end
      end
    end
  else
    g.text(sx, y, "배치 장수 없음", COL_MUTED)
  end

  if cur.acted then
    g.fill(pr.x + 10, pr.y + pr.h - 26, 76, 18, COL_BTN_BG)
    g.rect(pr.x + 10, pr.y + pr.h - 26, 76, 18, COL_BORDER)
    g.text(pr.x + 16, pr.y + pr.h - 25, "행동완료", COL_MUTED)
  end
end

local function draw_command_bar(g, ctx, extra_hint)
  local cr = M.CMD_RECT
  g.fill(cr.x, cr.y, cr.w, cr.h, COL_PANEL)
  g.line(0, cr.y, M.W - 1, cr.y, COL_BORDER)

  for _, b in ipairs(M.BUTTONS) do
    local is_hov = (ctx and ctx.hover_btn == b.id)
    local bg = b.id == "end_turn" and COL_BTN_TURN or COL_BTN_BG
    local bd = is_hov and COL_GOLD
      or (b.id == "attack" and COL_ENEMY or (b.id == "end_turn" and COL_BORDER_HI or COL_BORDER))
    g.fill(b.x, b.y, b.w, b.h, is_hov and COL_PANEL_ALT or bg)
    g.rect(b.x, b.y, b.w, b.h, bd)
    g.text(b.x + 8, b.y + 4, b.label, is_hov and COL_GOLD or COL_TEXT)
  end

  -- Last 2 log lines
  local log1, log2 = "", ""
  local st = ctx and ctx.st
  if st and st.logs and #st.logs > 0 then
    log1 = st.logs[#st.logs] or ""
    if #st.logs > 1 then
      log2 = st.logs[#st.logs - 1] or ""
    end
  end
  if ctx and ctx.msg and ctx.msg ~= "" then
    log2 = log1
    log1 = ctx.msg
  end
  if ctx and ctx.portrait_warn then
    log2 = "경고: " .. u8sub(ctx.portrait_warn, 32)
  end

  if st and type(st.last_assign_reports) == "table" and #st.last_assign_reports > 0 then
    if not (ctx and ctx.portrait_warn) then
      local rep = st.last_assign_reports[1]
      local rtxt = (type(rep) == "table") and (rep.msg or rep.line or tostring(rep.officer or "")) or tostring(rep)
      if rtxt ~= "" and rtxt ~= log1 then
        log2 = rtxt
      end
    end
  elseif st and type(st.emergent_log) == "table" and #st.emergent_log > 0 then
    if not (ctx and ctx.portrait_warn) then
      local ev = st.emergent_log[#st.emergent_log]
      if type(ev) == "table" and ev.line then
        local etxt = string.format("[%s] %s", tostring(ev.general_name or ev.general_id or "?"), tostring(ev.line))
        if etxt ~= log1 then
          log2 = etxt
        end
      end
    end
  end

  local mcol = (ctx and ctx.msg_kind == "err") and COL_ENEMY
    or (ctx and ctx.msg_kind == "ok") and COL_GREEN
    or COL_TEXT
  if ctx and ctx.mode == "cmd" then
    g.fill(8, 428, 624, 18, COL_BG)
    g.rect(8, 428, 624, 18, COL_GOLD)
    g.text(12, 429, "> " .. tostring(ctx.cmd_buf or "") .. "_", COL_GOLD)
    g.text(10, 447, "예: dev, com, agri, rec, fort, atk, end, save, help", COL_MUTED)
    g.text(10, 464, "[Enter] 실행 | [Backspace] 삭제 | [ESC] 취소", COL_MUTED)
    return
  end
  g.text(10, 430, u8sub(log1, 44), mcol)
  g.text(10, 447, u8sub(log2, 44), COL_MUTED)

  local hint = extra_hint or "←/→ 도시 | 1~6 명령 | / 명령입력 | P 정책 | S 저장 | Space 턴"
  g.text(10, 464, hint, COL_MUTED)
end

local function list_scenarios(engine)
  if engine and type(engine.scenarios) == "table" and #engine.scenarios > 0 then
    return engine.scenarios
  end
  local ok, sc = pcall(require, "data.scenarios")
  if ok and type(sc) == "table" and #sc > 0 then
    return sc
  end
  return { { id = "190", year = 190, name = "동탁의 난", desc = "반동탁 연합 결성" } }
end

local function draw_start(g, ctx, engine, version)
  g.clear(COL_BG)
  draw_hud(g, nil, ctx)

  -- Decorative frame
  g.fill(40, 46, 560, 396, COL_PANEL)
  g.rect(40, 46, 560, 396, COL_GOLD)
  g.rect(44, 50, 552, 388, COL_BORDER)

  -- Title
  g.text(200, 68, "ROTTK-1", COL_GOLD, { scale = 2 })
  g.text(232, 108, "삼국지 2D 전략", COL_TEXT)
  g.line(70, 134, 570, 134, COL_BORDER)

  local step = (ctx and ctx.start_step) or "menu"

  if step == "menu" then
    local seen_cnt, total_cnt = 0, 0
    local ok_sa_s, sa_s = pcall(require, "data.scene_art")
    if ok_sa_s and type(sa_s) == "table" and type(sa_s.list_keys) == "function" then
      local skeys = sa_s.list_keys()
      total_cnt = #skeys
      local seen_tbl = (ctx and type(ctx.st) == "table" and type(ctx.st.seen_scenes) == "table") and ctx.st.seen_scenes
        or (ctx and type(ctx.seen_scenes) == "table" and ctx.seen_scenes or {})
      for _, k in ipairs(skeys) do
        if seen_tbl[k] then seen_cnt = seen_cnt + 1 end
      end
    end
    local items = {
      { label = "NEW GAME  (새 게임)", desc = "시나리오·세력·난이도 선택" },
      { label = "LOAD GAME (불러오기)", desc = "저장된 슬롯에서 이어하기" },
      { label = "삽화 도감 (GALLERY)", desc = string.format("해금된 삼국지 명장면 %d선 감상", total_cnt > 0 and total_cnt or 130) },
    }
    local idx = ((tonumber(ctx and ctx.title_idx) or 1) - 1) % #items + 1
    local y = 160
    for i, it in ipairs(items) do
      local is_sel = (i == idx)
      local is_hov = (ctx and ctx.hover_start_idx == i)
      if is_sel or is_hov then
        g.fill(140, y - 4, 360, 42, COL_PANEL_ALT)
        g.rect(140, y - 4, 360, 42, is_sel and COL_GOLD or COL_BORDER_HI)
      else
        g.fill(140, y - 4, 360, 42, COL_BG)
        g.rect(140, y - 4, 360, 42, COL_BORDER)
      end
      g.text(164, y + 2, (is_sel and "▶ " or "  ") .. it.label, is_sel and COL_GOLD or COL_TEXT)
      g.text(182, y + 20, it.desc, COL_MUTED)
      y = y + 54
    end
    g.text(176, 326, string.format("삽화 해금 현황: 해금 %d/%d (총 %d종)", seen_cnt, total_cnt, total_cnt), COL_PLAYER)
    g.text(160, 356, "[↑/↓] 선택   [Enter] 결정   [Q/ESC] 종료", COL_MUTED)
  elseif step == "scenario" then
    g.text(80, 148, "시나리오 선택 (↑/↓)", COL_GOLD)
    local scs = list_scenarios(engine)
    g.text(390, 148, string.format("총 %d개 시대 · [Enter] 세력 선택", #scs), COL_MUTED)
    local sel = ((tonumber(ctx and ctx.scenario_idx) or 1) - 1) % #scs + 1
    local y = 176
    local mmx = tonumber(ctx and ctx.mouse_x) or -9999
    local mmy = tonumber(ctx and ctx.mouse_y) or -9999
    for i = 1, math.min(#scs, 7) do
      local sc = scs[i]
      local is_sel = (i == sel)
      local hov = (mmx >= 78 and mmx < 562 and mmy >= y - 3 and mmy < y + 25)
      if is_sel or hov then
        g.fill(78, y - 3, 484, 28, (is_sel or hov) and (COL_HILITE or COL_PANEL_ALT) or COL_PANEL_ALT)
        g.rect(78, y - 3, 484, 28, is_sel and COL_GOLD or COL_BORDER_HI)
      end
      local yr = sc.year and (tostring(sc.year) .. "년 ") or ""
      local label = (is_sel and "▶ " or "  ") .. yr .. u8sub(sc.name or sc.id, 14)
      g.text(86, y + 2, label, is_sel and COL_GOLD or COL_TEXT)
      local sub = sc.subtitle or sc.desc or ""
      if sub ~= "" then
        g.text(310, y + 2, u8sub(sub, 16), COL_MUTED)
      end
      y = y + 32
    end
    g.text(80, 382, "[↑/↓/휠] 이동   [Enter/클릭] 세력 선택   [ESC/우클릭] 메뉴", COL_PLAYER)
  else
    -- Faction list (step == "faction")
    g.text(80, 148, "세력 선택 (↑/↓)", COL_GOLD)
    local factions = list_factions(ctx)
    local sel = ((tonumber(ctx and ctx.start_faction) or 1) - 1) % #factions + 1
    local y = 172
    local mmx = tonumber(ctx and ctx.mouse_x) or -9999
    local mmy = tonumber(ctx and ctx.mouse_y) or -9999
    for i, f in ipairs(factions) do
      local is_sel = (i == sel)
      local hov = (mmx >= 78 and mmx < 338 and mmy >= y - 2 and mmy < y + 18)
      if is_sel or hov then
        g.fill(78, y - 2, 260, 20, COL_PANEL_ALT)
        g.rect(78, y - 2, 260, 20, is_sel and COL_GOLD or COL_BORDER_HI)
      end
      local fc = FACTION_COLORS[f.id] or COL_TEXT
      g.fill(82, y + 3, 8, 8, fc)
      local mark = is_sel and "▶" or " "
      g.text(94, y, mark .. " " .. u8sub(f.name or f.id, 6), is_sel and COL_GOLD or fc)
      g.text(220, y, u8sub(f.trait or "", 4), COL_MUTED)
      y = y + 24
    end

    -- UX_START_POLISH: Selected faction start summary + difficulty box
    local sf = factions[sel]
    local sfc = (sf and FACTION_COLORS[sf.id]) or COL_GOLD
    g.fill(360, 170, 210, 184, COL_PANEL_ALT)
    g.rect(360, 170, 210, 184, sfc)
    if sf then
      g.fill(374, 184, 10, 10, sfc)
      g.text(390, 182, u8sub(sf.name or sf.id, 8), sfc)
      local rname = sf.ruler or sf.leader or sf.name or "-"
      g.text(374, 204, "군주: " .. u8sub(tostring(rname), 8), COL_TEXT)
      if sf.trait and sf.trait ~= "" then
        g.text(374, 224, "특성: " .. u8sub(tostring(sf.trait), 10), COL_MUTED)
      end
      local ok_g, gdata = pcall(require, "data.generals")
      if ok_g and type(gdata) == "table" then
        local tot_n, mil_n, crt_n = 0, 0, 0
        for _, gg in ipairs(gdata) do
          if gg.faction_id == sf.id then
            tot_n = tot_n + 1
            if gg.role == "court" then crt_n = crt_n + 1 else mil_n = mil_n + 1 end
          end
        end
        if tot_n > 0 then
          g.text(374, 240, string.format("인물 %d명 (무장 %d · 궁정 %d)", tot_n, mil_n, crt_n), COL_PLAYER)
        end
      end
      g.line(370, 260, 560, 260, COL_BORDER)
    end
    local diff = (ctx and ctx.start_diff) or "normal"
    g.text(374, 266, "난이도 (D): " .. (DIFF_LABELS[diff] or diff), COL_GREEN)
    g.text(374, 288, "[Enter] 출사표 · 시작", COL_GOLD)
    g.text(374, 310, "[ESC/우클릭] 이전 화면", COL_MUTED)
    g.text(374, 330, "[Ctrl+K] 키모드 전환", COL_MUTED)
  end

  -- Footer
  g.text(80, 404, (ctx and ctx.msg) or "메뉴를 선택하고 Enter를 누르세요.", COL_MUTED)
  if version and version ~= "" then
    local vstr = "v" .. tostring(version)
    g.text(588 - #vstr * 8, 420, vstr, COL_MUTED)
  end
end

local function draw_load_screen(g, ctx)
  g.clear(COL_BG)
  draw_hud(g, nil, ctx)

  g.fill(60, 56, 520, 368, COL_PANEL)
  g.rect(60, 56, 520, 368, COL_GOLD)
  g.rect(64, 60, 512, 360, COL_BORDER)

  g.text(90, 78, "세이브 불러오기 (LOAD GAME)", COL_GOLD)
  g.line(82, 106, 558, 106, COL_BORDER)

  local slots = (ctx and ctx.save_slots) or {
    { id = 1, label = "슬롯 1", exists = false },
    { id = 2, label = "슬롯 2", exists = false },
    { id = 3, label = "슬롯 3", exists = false },
    { id = "auto", label = "자동저장", exists = false },
  }
  local mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local mmy = tonumber(ctx and ctx.mouse_y) or -9999
  local sel = ((tonumber(ctx and ctx.save_slot_idx) or 1) - 1) % math.max(1, #slots) + 1
  local y = 128
  for i, slot in ipairs(slots) do
    local is_sel = (i == sel)
    local hov = (mmx >= 88 and mmx < 552 and mmy >= y - 4 and mmy < y + 38)
    g.fill(88, y - 4, 464, 42, (is_sel or hov) and (COL_HILITE or COL_PANEL_ALT) or COL_BG)
    g.rect(88, y - 4, 464, 42, (is_sel or hov) and COL_GOLD or COL_BORDER)
    local title = (is_sel and "▶ " or "  ") .. (slot.label or ("슬롯 " .. tostring(i)))
    g.text(102, y + 2, title, (is_sel or hov) and COL_GOLD or COL_TEXT)
    if slot.exists then
      local info = slot.summary or (tostring(slot.year or "") .. "년 " .. tostring(slot.faction or ""))
      g.text(120, y + 20, u8sub(info, 34), COL_GREEN)
    else
      g.text(120, y + 20, "세이브 없음", COL_MUTED)
    end
    y = y + 54
  end

  local hov_back = (mmx >= 460 and mmx < 552 and mmy >= 376 and mmy <= 400)
  g.fill(460, 376, 92, 24, hov_back and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(460, 376, 92, 24, hov_back and COL_GOLD or COL_BORDER)
  g.text(476, 381, "ESC 뒤로", hov_back and COL_GOLD or COL_MUTED)
  g.text(90, 382, "[↑/↓] 슬롯 선택   [Enter] 불러오기", COL_MUTED)
end

-- UX_OFFICER_CARD: Detailed officer card (ability bars, 6-axis traits, loyalty, task)
function M:hit_officer_card(mx, my)
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  local x, y, w, h = 92, 52, 456, 376
  local by = y + h - 36
  if my >= by and my <= by + 24 then
    if mx >= x + 22 and mx < x + 136 then return "reward" end
    if mx >= x + 144 and mx < x + 230 then return "family" end
    if mx >= x + w - 108 and mx < x + w - 18 then return "close" end
  end
  return nil
end

local function draw_officer_card_modal(self, g, ctx)
  local x, y, w, h = 92, 52, 456, 376
  local st = ctx and ctx.st
  local gen = ctx and ctx.officer_card_gen
  g.fill(x, y, w, h, COL_PANEL)
  g.rect(x, y, w, h, COL_GOLD)
  g.rect(x + 2, y + 2, w - 4, h - 4, COL_BORDER)
  if not gen then
    g.text(x + 20, y + 24, "장수 정보 없음", COL_MUTED)
    return
  end

  local pid = gen.portrait_id or gen.id
  draw_portrait_box(self, g, ctx, pid, x + 18, y + 18, 64)
  local fac = st and get_faction(st, gen.faction_id)
  local city = st and gen.city_id and get_city(st, gen.city_id)
  local g_tag = (gen.role == "court") and " [궁정]" or ((gen.gender == "F") and " [여]" or "")
  g.text(x + 98, y + 18, u8sub((gen.name or "?") .. g_tag, 12), COL_GOLD)
  g.text(x + 98, y + 40, (fac and fac.name or "재야") .. " · " .. (city and city.name or "-"),
    FACTION_COLORS[gen.faction_id] or COL_MUTED)
  local loy = math.max(0, math.min(100, math.floor(tonumber(gen.loyalty) or 0)))
  g.text(x + 98, y + 62, string.format("충성 %d", loy), (loy < 50) and COL_ENEMY or COL_GREEN)
  g.fill(x + 172, y + 65, 160, 10, COL_BG)
  g.fill(x + 172, y + 65, math.floor(160 * loy / 100), 10, (loy < 50) and COL_ENEMY or COL_GREEN)
  g.rect(x + 172, y + 65, 160, 10, COL_BORDER)
  -- C1/C3: Family / clan & spouse summary
  local fam_m = self.engine and self.engine.family
  if fam_m and type(fam_m.of) == "function" and st then
    local f_info = fam_m.of(st, gen.id)
    if f_info then
      local sp_obj = f_info.spouse_id and self.engine.state.get_general(st, f_info.spouse_id) or nil
      local ftxt = "가문: " .. u8sub(f_info.family_name or "?", 8)
      if sp_obj then ftxt = ftxt .. " · 배우자: " .. u8sub(sp_obj.name or "?", 4) end
      g.text(x + 98, y + 78, u8sub(ftxt, 34), COL_MUTED)
    end
  end

  g.line(x + 14, y + 96, x + w - 14, y + 96, COL_BORDER)
  g.text(x + 18, y + 104, "능력치", COL_GOLD)
  local gs = gen.stats or {}
  local stat_rows = {
    { "무력", gs.war or 0, "#ef4444" },
    { "지력", gs.int or 0, "#38bdf8" },
    { "정치", gs.pol or 0, "#22c55e" },
    { "통솔", gs.ldr or 0, "#f59e0b" },
    { "매력", gs.cha or 0, "#a855f7" },
  }
  local sy = y + 124
  for _, sr in ipairs(stat_rows) do
    local v = math.max(0, math.min(100, math.floor(tonumber(sr[2]) or 0)))
    g.text(x + 22, sy, sr[1], COL_TEXT)
    g.fill(x + 70, sy + 3, 260, 10, COL_BG)
    if v > 0 then g.fill(x + 70, sy + 3, math.floor(260 * v / 100), 10, sr[3]) end
    g.rect(x + 70, sy + 3, 260, 10, COL_BORDER)
    g.text(x + 340, sy, tostring(v), sr[3])
    sy = sy + 18
  end

  -- 6-axis traits (read-only)
  g.line(x + 14, y + 218, x + w - 14, y + 218, COL_BORDER)
  g.text(x + 18, y + 226, "기질 (6축 성향)", COL_GOLD)
  if type(gen.traits) == "table" then
    local axes = (self.engine and self.engine.personality and self.engine.personality.AXES) or TRAIT_AXES
    local labels = (self.engine and self.engine.personality and self.engine.personality.LABELS) or TRAIT_LABELS
    for i = 1, math.min(#axes, 6) do
      local ax = axes[i]
      local val = math.max(0, math.min(100, math.floor(tonumber(gen.traits[ax]) or 0)))
      local col = TRAIT_COLORS[ax] or COL_TEXT
      local ci = (i - 1) % 2
      local ri = math.floor((i - 1) / 2)
      local tx = x + 22 + ci * 212
      local ty = y + 248 + ri * 20
      g.text(tx, ty, u8sub(labels[ax] or ax, 2), COL_MUTED)
      g.fill(tx + 38, ty + 3, 120, 10, COL_BG)
      if val > 0 then g.fill(tx + 38, ty + 3, math.floor(120 * val / 100), 10, col) end
      g.rect(tx + 38, ty + 3, 120, 10, COL_BORDER)
      g.text(tx + 164, ty, tostring(val), col)
    end
  end

  -- C4: Ambition, favor & betrayal risk summary
  local amb_m = self.engine and self.engine.ambition
  if amb_m and type(amb_m.get) == "function" and st then
    local ainfo = amb_m.get(st, gen.id)
    if ainfo then
      local rcol = (ainfo.betrayal_risk >= 60) and COL_ENEMY or ((ainfo.betrayal_risk >= 35) and COL_GOLD or COL_GREEN)
      g.text(x + 22, y + h - 72,
        string.format("야심 %d (%s) · 총애 %d · 배반위험 %d%%",
          ainfo.ambition or 0, ainfo.goal or "-", ainfo.favor or 0, ainfo.betrayal_risk or 0), rcol)
    end
  end

  -- Current task & footer
  local asgs = self.engine and self.engine.assignments
  local task_rec = (asgs and asgs.get_officer_task and st) and asgs.get_officer_task(st, gen.id) or nil
  local ttxt = task_rec and ("현재 임무: " .. (task_rec.full_label or task_rec.label or task_rec.task)) or "현재 임무: 유휴 (미배정)"
  g.text(x + 22, y + h - 54, u8sub(ttxt, 46), task_rec and COL_GREEN or COL_GOLD)
  local mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local mmy = tonumber(ctx and ctx.mouse_y) or -9999
  local by = y + h - 36
  local is_pf = (st and gen.faction_id == st.player_faction)
  local hov_r = is_pf and (mmx >= x + 22 and mmx < x + 136 and mmy >= by and mmy <= by + 24)
  g.fill(x + 22, by, 114, 24, hov_r and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(x + 22, by, 114, 24, is_pf and (hov_r and COL_GOLD or COL_GREEN) or COL_BORDER)
  g.text(x + 30, by + 5, "[F] 포상 200G", is_pf and (hov_r and COL_GOLD or COL_GREEN) or COL_MUTED)
  local hov_f = (mmx >= x + 144 and mmx < x + 230 and mmy >= by and mmy <= by + 24)
  g.fill(x + 144, by, 86, 24, hov_f and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(x + 144, by, 86, 24, hov_f and COL_GOLD or COL_PLAYER)
  g.text(x + 154, by + 5, "[T] 가문", hov_f and COL_GOLD or COL_PLAYER)
  local hov_c = (mmx >= x + w - 108 and mmx < x + w - 18 and mmy >= by and mmy <= by + 24)
  g.fill(x + w - 108, by, 90, 24, hov_c and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(x + w - 108, by, 90, 24, hov_c and COL_GOLD or COL_BORDER)
  g.text(x + w - 92, by + 5, "ESC 닫기", hov_c and COL_GOLD or COL_MUTED)
end

local function draw_detail_modal(self, g, ctx, cur)
  local x, y, w, h = 80, 56, 480, 368
  g.fill(x, y, w, h, COL_PANEL)
  g.rect(x, y, w, h, COL_GOLD)
  g.rect(x + 2, y + 2, w - 4, h - 4, COL_BORDER)

  if not cur or not ctx or not ctx.st then
    g.text(x + 20, y + 24, "도시 정보 없음", COL_MUTED)
    return
  end

  local st = ctx.st
  local gens = city_generals(self.engine, st, cur.id, cur.faction_id)
  local sel_idx = math.max(1, math.min(math.max(1, #gens), (ctx and ctx.detail_idx) or 1))
  local lead = gens[sel_idx] or gens[1]
  local pid = lead and (lead.portrait_id or lead.id) or nil

  draw_portrait_box(self, g, ctx, pid, x + 18, y + 18, 64)

  local fac = get_faction(st, cur.faction_id)
  local mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local mmy = tonumber(ctx and ctx.mouse_y) or -9999
  local hov_card = (mmx >= x + w - 92 and mmx <= x + w - 16 and mmy >= y + 14 and mmy <= y + 36)
  g.text(x + 96, y + 18, u8sub(cur.name or "?", 8), COL_GOLD)
  g.fill(x + w - 92, y + 14, 76, 22, hov_card and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(x + w - 92, y + 14, 76, 22, hov_card and COL_GOLD or COL_PLAYER)
  g.text(x + w - 82, y + 18, "상세카드(C)", hov_card and COL_GOLD or COL_PLAYER)
  g.text(x + 96, y + 40, (fac and fac.name or "중립") .. " | " .. (cur.region or ""), FACTION_COLORS[cur.faction_id] or COL_MUTED)
  g.text(x + 96, y + 62, string.format("병:%d 금:%d 식:%d 인구:%d",
    cur.troops or 0, cur.gold or 0, cur.food or 0, cur.pop or 0), COL_TEXT)

  g.line(x + 14, y + 96, x + w - 14, y + 96, COL_BORDER)
  -- UX_CITY_INCOME: EU4 monthly net gold/food forecast matching engine/turn.lua
  local m = (st and st.month) or 1
  local sm = (m == 9 or m == 10) and 1.35 or ((m == 12 or m == 1 or m == 2) and 0.85 or 1.0)
  local g_net = math.floor((cur.commerce or 0) * 5 + (cur.pop or 0) / 160) - math.floor((cur.troops or 0) * 0.02)
  local f_net = math.floor(((cur.agri or 0) * 13 + (cur.pop or 0) / 90) * sm) - math.floor((cur.troops or 0) * 0.06)
  g.text(x + 18, y + 104, string.format("개%d 상%d 농%d 방%d  월수지 금%+d 식%+d",
    cur.dev or 0, cur.commerce or 0, cur.agri or 0, cur.defense or 0, g_net, f_net),
    (g_net < 0 or f_net < 0) and COL_ENEMY or COL_TEXT)

  g.line(x + 14, y + 128, x + w - 14, y + 128, COL_BORDER)
  local gy_head = y + 136
  local max_show = 8
  local row_h = 20

  -- 6-axis personality trait mini bar chart for lead officer (P1)
  if lead and type(lead.traits) == "table" then
    local axes = (self.engine and self.engine.personality and self.engine.personality.AXES) or TRAIT_AXES
    local labels = (self.engine and self.engine.personality and self.engine.personality.LABELS) or TRAIT_LABELS
    local d_axis, d_label, d_val = dominant_trait(self.engine, lead)
    local role_lbl = (lead.role == "court") and " [궁정]" or ""
    local title = "기질 · " .. u8sub(lead.name or "?", 5) .. role_lbl
    if d_axis then
      title = title .. string.format(" [%s%d]", u8sub(d_label or d_axis, 4), d_val or 0)
    end
    g.text(x + 18, y + 134, title, COL_GOLD)

    local col_w = 224
    local bar_w = 132
    for i = 1, math.min(#axes, 6) do
      local ax = axes[i]
      local val = math.max(0, math.min(100, math.floor(tonumber(lead.traits[ax]) or 0)))
      local col = TRAIT_COLORS[ax] or COL_TEXT
      local ci = (i - 1) % 2
      local ri = math.floor((i - 1) / 2)
      local tx = x + 18 + ci * col_w
      local ty = y + 153 + ri * 18
      g.text(tx, ty, u8sub(labels[ax] or TRAIT_LABELS[ax] or ax, 2), COL_MUTED)
      g.fill(tx + 38, ty + 3, bar_w, 10, COL_BG)
      local fw = math.floor(bar_w * val / 100)
      if fw > 0 then
        g.fill(tx + 38, ty + 3, fw, 10, col)
      end
      g.rect(tx + 38, ty + 3, bar_w, 10, COL_BORDER)
      g.text(tx + 38 + bar_w + 6, ty, string.format("%3d", val), col)
    end

    g.line(x + 14, y + 209, x + w - 14, y + 209, COL_BORDER)
    gy_head = y + 215
    max_show = 6
    row_h = 18
  end

  -- A1: Officer-centric roster (장수일람) with task/progress/idle badge & multi-select
  local asgs = self.engine and self.engine.assignments
  local roster = nil
  if st and asgs and type(asgs.get_city_roster) == "function" then
    local ok, list = pcall(asgs.get_city_roster, st, cur.id)
    if ok and type(list) == "table" then roster = list end
  end
  local idle_count = 0
  if roster then
    for _, row in ipairs(roster) do if row.idle then idle_count = idle_count + 1 end end
  end
  local sel_idx = math.max(1, math.min(math.max(1, #gens), (ctx and ctx.detail_idx) or 1))
  local multi_map = (ctx and type(ctx.detail_multi) == "table") and ctx.detail_multi or {}
  local multi_cnt = 0
  for _ in pairs(multi_map) do multi_cnt = multi_cnt + 1 end

  local hdr = string.format("장수일람 (%d명 · 유휴 %d명)", #gens, idle_count)
  if multi_cnt > 0 then
    hdr = hdr .. string.format(" · 선택 %d명", multi_cnt)
  end
  g.text(x + 18, gy_head, u8sub(hdr, 44), COL_GOLD)

  local gy = gy_head + 21
  local first = math.max(1, math.min(sel_idx - (max_show - 1), math.max(1, #gens - (max_show - 1))))
  local last = math.min(#gens, first + max_show - 1)
  local visible = math.max(0, last - first + 1)
  if #gens > max_show then
    g.text(x + w - 76, gy_head, string.format("%d-%d/%d", first, last, #gens), COL_MUTED)
  end
  self._detail_row_rect = { x = x + 16, y = gy - 1, w = w - 32, row_h = row_h, count = visible, first = first }

  local mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local mmy = tonumber(ctx and ctx.mouse_y) or -9999
  for i = first, last do
    local r_entry = roster and roster[i] or nil
    local gen = (r_entry and r_entry.general) or gens[i]
    local gs = gen.stats or {}
    local loy = tonumber(gen.loyalty) or 0
    local is_sel = (i == sel_idx)
    local is_multi = (multi_map[gen.id] == true)
    local hov = (mmx >= x + 16 and mmx < x + w - 16 and mmy >= gy - 1 and mmy < gy - 1 + row_h)
    if is_sel or hov then
      g.fill(x + 16, gy - 1, w - 32, row_h - 1, COL_HILITE or COL_BORDER)
      if hov then g.rect(x + 16, gy - 1, w - 32, row_h - 1, COL_GOLD) end
    elseif (i - first) % 2 == 1 then
      g.fill(x + 16, gy - 1, w - 32, row_h - 1, COL_PANEL_ALT)
    end
    local mark = is_multi and "[✓]" or (is_sel and ">" or " ")
    local line = string.format("%s%-4s 무%2d 지%2d 정%2d 통%2d 매%2d 충%2d%s",
      mark,
      u8sub(gen.name or "?", 4),
      gs.war or 0, gs.int or 0, gs.pol or 0, gs.ldr or 0, gs.cha or 0, loy,
      (loy < 50) and " !" or "")
    g.text(x + 18, gy, line, (loy < 50) and COL_ENEMY or ((gen.role == "court") and COL_PLAYER or COL_TEXT))

    -- Officer task / team / progress / IDLE badge
    if r_entry then
      if r_entry.idle then
        g.text(x + w - 142, gy, "[유휴]", COL_GOLD)
      else
        local tlbl = r_entry.label or r_entry.task or "?"
        if r_entry.autonomous then tlbl = "자율" end
        local team_s = (r_entry.team_size and r_entry.team_size > 1) and ("x" .. r_entry.team_size) or ""
        local prog_s = (r_entry.progress and r_entry.progress > 0) and ("·" .. r_entry.progress) or ""
        local tcol = r_entry.autonomous and COL_PLAYER or COL_GREEN
        g.text(x + w - 142, gy, u8sub(tlbl .. team_s .. prog_s, 8), tcol)
      end
    end

    -- Dominant trait tag (read-only), right-aligned within modal
    local d_axis, d_label = dominant_trait(self.engine, gen)
    if d_axis and d_label then
      g.text(x + w - 76, gy, "[" .. u8sub(d_label, 2) .. "]", TRAIT_COLORS[d_axis] or COL_MUTED)
    end
    gy = gy + row_h
  end
  if #gens == 0 then
    g.text(x + 22, gy, "배치된 장수가 없습니다.", COL_MUTED)
  end

  -- A1: Clickable task assignment bar at bottom of detail modal
  if roster and roster[sel_idx] then
    local rr = roster[sel_idx]
    local blbl = (asgs and asgs.LABELS and asgs.LABELS[rr.best_task]) or tostring(rr.best_task or "?")
    local slbl = (asgs and asgs.STAT_LABELS and asgs.STAT_LABELS[rr.best_stat_key]) or tostring(rr.best_stat_key or "")
    local hint_txt = string.format("추천:%s(%s%d) · Spc선택 1-6배정 7자율 0해제 W자동",
      blbl, slbl, rr.best_stat_val or 0)
    g.text(x + 18, y + h - 46, u8sub(hint_txt, 56), COL_PLAYER)
  end
  do
    local by = y + h - 28
    local bx = x + 14
    local bw = 48
    local gap = 3
    for _, btn in ipairs(DETAIL_TASK_BTNS) do
      local hov_btn = (mmx >= bx and mmx < bx + bw and mmy >= by and mmy <= by + 20)
      g.fill(bx, by, bw, 20, hov_btn and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
      g.rect(bx, by, bw, 20, (hov_btn or btn.id == "auto_all") and COL_GOLD or COL_BORDER)
      g.text(bx + 4, by + 3, btn.label, (hov_btn or btn.id == "auto_all") and COL_GOLD or COL_TEXT)
      bx = bx + bw + gap
    end
  end

  -- P4: officer domestic assignment summary
  local assign_line = nil
  if st and self.engine and self.engine.assignments and type(self.engine.assignments.get_city_assignments) == "function" then
    local ok, list = pcall(self.engine.assignments.get_city_assignments, st, cur.id)
    if ok and type(list) == "table" and #list > 0 then
      local parts = {}
      for _, a in ipairs(list) do
        local name = (a.general_name and a.general_name ~= "") and u8sub(a.general_name, 3) or "-"
        parts[#parts + 1] = string.format("%s:%s", a.label or a.task or "?", name)
      end
      assign_line = table.concat(parts, " ")
    end
  end
  if assign_line and assign_line ~= "" and not (roster and roster[sel_idx]) then
    g.text(x + 18, y + h - 46, u8sub("내정담당 " .. assign_line, 56), COL_MUTED)
  end

  -- P5: CK active plot warning
  if st and type(st.active_plots) == "table" and #st.active_plots > 0 then
    local plot_cnt = 0
    for _, pl in ipairs(st.active_plots) do
      if pl.city_id == cur.id then plot_cnt = plot_cnt + 1 end
    end
    if plot_cnt > 0 then
      g.text(x + 18, y + h - 62, string.format("⚠ 음모 징후 %d건 감지", plot_cnt), COL_ENEMY)
    end
  end

  -- P6: EU4 stability display
  if st and self.engine and self.engine.policies and type(self.engine.policies.get_stability) == "function" then
    local ok, stab = pcall(self.engine.policies.get_stability, st, cur.faction_id or st.player_faction)
    if ok and stab ~= nil then
      local scol = (stab > 0) and COL_GREEN or ((stab < 0) and COL_ENEMY or COL_MUTED)
      g.text(x + w - 110, y + h - 62, string.format("안정도 %+d", stab), scol)
    end
  end

  -- P36: Imperial legitimacy & faction ideas count badge (nil-safe pcall)
  if st and self.engine then
    local fid_b = cur.faction_id or st.player_faction
    local parts = {}
    local imp_m = self.engine.imperial
    if imp_m and type(imp_m.get_legitimacy) == "function" then
      local okl, leg = pcall(imp_m.get_legitimacy, st, fid_b)
      if okl and type(leg) == "number" and leg == leg then
        parts[#parts + 1] = string.format("정통 %d", math.floor(leg))
      end
    end
    local idea_m = self.engine.ideas
    if idea_m and type(idea_m.list) == "function" then
      local oki, ilist = pcall(idea_m.list, st, fid_b)
      if oki and type(ilist) == "table" and #ilist > 0 then
        local open_n = 0
        for _, it in ipairs(ilist) do
          if type(it) == "table" and (it.unlocked == true or it.active == true) then
            open_n = open_n + 1
          end
        end
        parts[#parts + 1] = string.format("아이디어 %d/%d", open_n, #ilist)
      end
    end
    if #parts > 0 then
      g.text(x + w - 285, y + h - 62, u8sub(table.concat(parts, " · "), 24), COL_PLAYER)
    end
  end

  -- P7/P25: Victoria specialty/infra + strata summary
  if cur.specialty and cur.infra then
    local gname = cur.specialty
    if self.engine and self.engine.goods and self.engine.goods.GOODS and self.engine.goods.GOODS[cur.specialty] then
      gname = self.engine.goods.GOODS[cur.specialty].name or gname
    end
    local st_e = cur.estates or cur.strata or {}
    local g_pct = math.floor(tonumber(st_e.gentry or st_e.scholar or 20) + 0.5)
    local m_pct = math.floor(tonumber(st_e.merchant or 25) + 0.5)
    local p_pct = math.floor(tonumber(st_e.peasant or (100 - g_pct - m_pct)) + 0.5)
    g.text(x + 18, y + 206 - 38, string.format("특산:%s 도로Lv%d 시장Lv%d 수리Lv%d 세율%d%%",
      gname, cur.infra.road or 1, cur.infra.market or 1, cur.infra.irrigation or 1, math.floor((cur.tax_rate or 0.1) * 100 + 0.5)), COL_MUTED)
    g.text(x + 18, y + 206 - 20, string.format("계층 사족%d%% · 상인%d%% · 농민%d%%", g_pct, m_pct, p_pct), COL_PLAYER)
  end

  g.text(x + 18, y + h - 26, "[W] 자동 배정   [ESC/Enter] 닫기", COL_MUTED)
end

local TAC_TERRAIN_COLORS = {
  [0] = "#3d5a34", -- plain (평지)
  [1] = "#224226", -- forest (숲)
  [2] = "#6b5d3f", -- hill (구릉/산)
  [3] = "#1f5a85", -- river (하천)
  [4] = "#4f5560", -- fortress (성채)
}
local TAC_TERRAIN_LABELS = {
  [0] = "평지", [1] = "숲", [2] = "언덕", [3] = "하천", [4] = "성채",
}
local TAC_TYPE_SHORT = {
  inf = "보", cav = "기", arc = "궁",
}

local function is_att_side(side)
  return side == "attacker" or side == "atk"
end

local function unit_alive(tac, u)
  if not u then return false end
  if tac and type(tac.alive) == "function" then
    local ok, v = pcall(tac.alive, u)
    if ok then return v and true or false end
  end
  return (tonumber(u.hp or u.troops) or 0) > 0
end

-- S7/S29/S31: Shared helper to record scene unlocks & announce 25/50/75/100 milestones once
local function record_scene_unlock(ctx, scene_key)
  if not ctx or not scene_key or scene_key == "" then return end
  if type(ctx.st) == "table" then
    if type(ctx.st.seen_scenes) ~= "table" then ctx.st.seen_scenes = {} end
    local was_new = (ctx.st.seen_scenes[scene_key] ~= true)
    ctx.st.seen_scenes[scene_key] = true
    if was_new then
      if type(ctx.st.scene_milestones) ~= "table" then ctx.st.scene_milestones = {} end
      local cnt = 0
      for _, v in pairs(ctx.st.seen_scenes) do
        if v then cnt = cnt + 1 end
      end
      for _, m in ipairs({ 25, 50, 75, 100 }) do
        if cnt >= m and not ctx.st.scene_milestones[m] then
          ctx.st.scene_milestones[m] = true
          local notice = (m == 100)
            and "삽화 도감 100/100 해금! 모든 삽화를 감상했습니다"
            or string.format("삽화 도감 %d/100 해금!", m)
          ctx.msg = notice
          ctx.msg_kind = "ok"
          if type(ctx.st.logs) == "table" then
            ctx.st.logs[#ctx.st.logs + 1] = notice
          end
        end
      end
    end
  else
    if type(ctx.seen_scenes) ~= "table" then ctx.seen_scenes = {} end
    ctx.seen_scenes[scene_key] = true
  end
end

-- S52: Persisted '삽화 표시' toggle check (default: ON / true)
local function scene_art_enabled(ctx)
  if not ctx then return true end
  if ctx.scene_art_enabled == false then return false end
  if type(ctx.st) == "table" and type(ctx.st.settings) == "table" and ctx.st.settings.scene_art == false then
    return false
  end
  if type(ctx.settings) == "table" and ctx.settings.scene_art == false then
    return false
  end
  return true
end

-- S31/S32: Shared lazy scene illustration overlay (silent fallback if unmapped or missing)
local function draw_scene_event_overlay(renderer, g, ctx, ev, badge_label)
  if type(ev) ~= "table" or not renderer or type(renderer.load_scene_art) ~= "function" then
    return false
  end
  local skey = ev.scene_key
  if not skey then
    local ok_sa, sa = pcall(require, "data.scene_art")
    if ok_sa and type(sa) == "table" and type(sa.lookup) == "function" then
      local opts = (ev.kind or ev.task or ev.axis or ev.action_kind) and {
        kind = ev.kind, task = ev.task, axis = ev.axis, action_kind = ev.action_kind,
      } or nil
      skey = sa.lookup(ev.id or ev.event_id, ev.pair_key, opts)
    end
  end
  if not skey then
    return false
  end
  -- S52: Unlock tracking STILL runs even when '삽화 표시' is turned off
  record_scene_unlock(ctx, skey)
  if not scene_art_enabled(ctx) then
    return false
  end
  local handle = renderer:load_scene_art(skey)
  if not (handle and type(g.sprite) == "function") then
    return false
  end
  local ox, oy, ow, oh = 152, 62, 336, 268
  g.fill(ox, oy, ow, oh, COL_PANEL)
  g.rect(ox, oy, ow, oh, COL_GOLD)
  g.rect(ox + 2, oy + 2, ow - 4, oh - 4, COL_BORDER)
  local ok_sa, sa = pcall(require, "data.scene_art")
  local title = (ok_sa and type(sa.TITLES) == "table" and sa.TITLES[skey]) or ev.title or tostring(skey)
  g.text(ox + 16, oy + 10, "[" .. tostring(badge_label or "장면 회고") .. "] " .. u8sub(title, 18), COL_GOLD)
  local sx, sy, sw, sh = ox + 40, oy + 36, 256, 144
  g.rect(sx - 1, sy - 1, sw + 2, sh + 2, COL_GOLD)
  pcall(g.sprite, handle, sx, sy)
  local summary = ev.summary or ev.text or ""
  if summary == "" and ok_sa and type(sa.meta) == "function" then
    summary = sa.meta(skey).blurb or ""
  end
  g.text(ox + 18, sy + sh + 16, u8sub(summary, 28), COL_TEXT)
  g.text(ox + 18, oy + oh - 22, "[Enter/ESC] 복귀", COL_MUTED)
  return true
end

-- UX_BATTLE: Clickable tactical battle control buttons in right panel
local BATTLE_BTNS = {
  { id = "next_unit", label = "Tab 다음부대" },
  { id = "attack",    label = "Ent 공격실행" },
  { id = "end_turn",  label = "Spc 턴종료" },
  { id = "retreat",   label = "Esc 후퇴" },
}

function M:hit_battle_action(mx, my)
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  local px, py, pw = 456, 308, 174
  if mx < px + 8 or mx > px + pw - 8 then return nil end
  local by = py
  for _, b in ipairs(BATTLE_BTNS) do
    if my >= by and my <= by + 22 then return b.id end
    by = by + 25
  end
  return nil
end

local function draw_battle_buttons(g, ctx)
  local px, py, pw = 456, 308, 174
  local mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local mmy = tonumber(ctx and ctx.mouse_y) or -9999
  local by = py
  for _, b in ipairs(BATTLE_BTNS) do
    local hov = (mmx >= px + 8 and mmx <= px + pw - 8 and mmy >= by and mmy <= by + 22)
    g.fill(px + 8, by, pw - 16, 22, hov and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
    g.rect(px + 8, by, pw - 16, 22, hov and COL_GOLD or ((b.id == "retreat") and COL_ENEMY or ((b.id == "end_turn") and COL_GOLD or COL_PLAYER)))
    g.text(px + 18, by + 4, b.label, hov and COL_GOLD or ((b.id == "retreat") and COL_ENEMY or ((b.id == "end_turn") and COL_GOLD or COL_TEXT)))
    by = by + 25
  end
end

local function draw_battle_view(g, ctx, engine, renderer)
  g.clear(COL_BG)
  draw_hud(g, nil, ctx)

  local tac = engine and engine.tactics
  local cols, rows = (tac and tac.GRID_W) or 12, (tac and tac.GRID_H) or 8
  local cw, ch = 36, 36
  local ox, oy = 18, 48
  local b = ctx and ctx.battle
  local units = (b and b.units) or {}
  local sel_u = tonumber(ctx and ctx.battle_unit) or 1
  local active = units[sel_u]
  if active and not unit_alive(tac, active) then
    for i, u in ipairs(units) do
      if unit_alive(tac, u) then sel_u = i; active = u; break end
    end
  end

  g.fill(ox - 4, oy - 4, cols * cw + 8, rows * ch + 8, COL_PANEL)
  g.rect(ox - 4, oy - 4, cols * cw + 8, rows * ch + 8, COL_BORDER)

  -- 1. Terrain tiles + move range overlay
  for r = 0, rows - 1 do
    for c = 0, cols - 1 do
      local tx = ox + c * cw
      local ty = oy + r * ch
      local t = 0
      if tac and b and type(tac.terrain_at) == "function" then
        local ok, tv = pcall(tac.terrain_at, b, c, r)
        if ok and tv ~= nil then t = tv end
      elseif b and b.grid and b.grid[r + 1] and b.grid[r + 1][c + 1] then
        t = b.grid[r + 1][c + 1]
      end
      g.fill(tx, ty, cw - 1, ch - 1, TAC_TERRAIN_COLORS[t] or "#3d5a34")
      g.rect(tx, ty, cw - 1, ch - 1, "#1b2420")

      -- Subtle cyan move range highlight where can_move(b, active, c, r) is true
      if tac and b and active and unit_alive(tac, active) and type(tac.can_move) == "function" then
        local ok, can_m = pcall(tac.can_move, b, active, c, r)
        if ok and can_m then
          if type(g.blend) == "function" then g.blend("alpha") end
          if type(g.alpha) == "function" then g.alpha(0.28) end
          g.fill(tx + 1, ty + 1, cw - 3, ch - 3, "#58a6ff")
          if type(g.alpha) == "function" then g.alpha(1.0) end
          g.rect(tx + 1, ty + 1, cw - 3, ch - 3, "#7dd3fc")
        end
      end
      local mmx = tonumber(ctx and ctx.mouse_x) or -9999
      local mmy = tonumber(ctx and ctx.mouse_y) or -9999
      if mmx >= tx and mmx < tx + cw and mmy >= ty and mmy < ty + ch then
        g.rect(tx + 1, ty + 1, cw - 3, ch - 3, COL_GOLD)
      end
    end
  end

  -- 2. Units (attack target overlay + selected unit gold border + type label + HP bar)
  for i, u in ipairs(units) do
    local alive = unit_alive(tac, u)
    if alive then
      local ux = math.floor(tonumber(u.x) or (i - 1))
      local uy = math.floor(tonumber(u.y) or (is_att_side(u.side) and 2 or 5))
      if ux < 0 then ux = 0 elseif ux >= cols then ux = cols - 1 end
      if uy < 0 then uy = 0 elseif uy >= rows then uy = rows - 1 end
      local tx = ox + ux * cw
      local ty = oy + uy * ch
      local cx = tx + math.floor(cw / 2)
      local cy = ty + math.floor(ch / 2) - 2
      local is_atk = is_att_side(u.side)
      local col = is_atk and "#56d364" or COL_ENEMY

      -- Attack target highlight
      local is_target = false
      if active and active ~= u and tac and b and type(tac.can_attack) == "function" then
        local ok, can_a = pcall(tac.can_attack, b, active, u)
        if ok and can_a then is_target = true end
      end
      if is_target then
        g.rect(tx, ty, cw - 1, ch - 1, "#ff7b72")
        g.rect(tx + 1, ty + 1, cw - 3, ch - 3, "#ffa657")
      end

      -- Selected unit crisp gold highlight
      if i == sel_u then
        if type(g.blend) == "function" then g.blend("add") end
        if type(g.alpha) == "function" then g.alpha(0.32) end
        g.fill_circle(cx, cy, 13, COL_GOLD)
        if type(g.blend) == "function" then g.blend("alpha") end
        if type(g.alpha) == "function" then g.alpha(1.0) end
        g.rect(tx, ty, cw - 1, ch - 1, COL_PLAYER)
      end

      g.fill_circle(cx, cy, 10, col)
      local u_mmx = tonumber(ctx and ctx.mouse_x) or -9999
      local u_mmy = tonumber(ctx and ctx.mouse_y) or -9999
      local is_uhov = (u_mmx >= tx and u_mmx < tx + cw and u_mmy >= ty and u_mmy < ty + ch)
      g.circle(cx, cy, is_uhov and 12 or 10, is_uhov and COL_GOLD or COL_BG)
      local tshort = TAC_TYPE_SHORT[u.type] or (is_atk and "아" or "적")
      g.text(cx - 8, cy - 8, tshort, COL_BG)

      -- HP bar
      local hp = tonumber(u.hp or u.troops) or 100
      local max_hp = math.max(1, tonumber(u.max_hp or u.max_troops) or hp)
      local frac = math.max(0, math.min(1, hp / max_hp))
      g.fill(tx + 3, ty + ch - 7, cw - 7, 4, COL_BG)
      local hp_col = frac > 0.5 and COL_GREEN or (frac > 0.25 and COL_PLAYER or COL_ENEMY)
      g.fill(tx + 3, ty + ch - 7, math.floor((cw - 7) * frac), 4, hp_col)
    end
  end

  -- 3. Side battle info panel (header, terrain legend, selected unit details)
  local px, py, pw, ph = 462, 44, 168, 296
  g.fill(px, py, pw, ph, COL_PANEL)
  g.rect(px, py, pw, ph, COL_GOLD)
  local turn_num = (b and b.turn) or 1
  local side_lbl = (b and is_att_side(b.side or "attacker")) and "아군" or "적군"
  g.text(px + 10, py + 10, string.format("전술 전투 · 턴 %d", turn_num), COL_GOLD)
  g.text(px + 10, py + 32, "진영 차례: " .. side_lbl, side_lbl == "아군" and COL_GREEN or COL_ENEMY)
  g.line(px + 8, py + 52, px + pw - 8, py + 52, COL_BORDER)

  if active then
    local status_str = ((active.moved and "이동완료") or "이동가능") .. "/" .. ((active.acted and "행동완료") or "대기")
    local tname = TAC_TYPE_SHORT[active.type] or "부대"
    g.text(px + 10, py + 60, u8sub(active.name or "부대", 9), COL_GOLD)
    g.text(px + 10, py + 82, string.format("병종:%s  HP:%d/%d", tname, tonumber(active.hp or active.troops) or 0, tonumber(active.max_hp or active.max_troops) or 0), COL_TEXT)
    g.text(px + 10, py + 104, u8sub(status_str, 14), COL_MUTED)
    local cur_t = 0
    if tac and b and type(tac.terrain_at) == "function" then
      local ok, tv = pcall(tac.terrain_at, b, active.x or 0, active.y or 0)
      if ok and tv ~= nil then cur_t = tv end
    end
    g.text(px + 10, py + 126, "지형: " .. (TAC_TERRAIN_LABELS[cur_t] or "평지"), COL_MUTED)
  else
    g.text(px + 10, py + 60, "선택 부대 없음", COL_MUTED)
  end

  g.line(px + 8, py + 152, px + pw - 8, py + 152, COL_BORDER)
  g.text(px + 10, py + 162, "■ 평지  ■ 숲(방+)", "#56d364")
  g.text(px + 10, py + 182, "■ 언덕  ■ 하천(공-)", "#7dd3fc")
  g.text(px + 10, py + 206, "청색: 이동 가능", "#7dd3fc")
  g.text(px + 10, py + 226, "적색: 공격 가능", "#ff7b72")
  g.text(px + 10, py + 250, string.format("생존 부대: %d", #units), COL_MUTED)

  -- Bottom legend / hint strip
  draw_battle_buttons(g, ctx)
  draw_command_bar(g, ctx, "[Tab]부대  [↑↓←→]이동  [Enter]공격  [Space]턴종료  [Esc]후퇴")

  -- S31: Optional post-battle historical debrief illustration overlay (silent fallback if absent)
  local debrief = (ctx and type(ctx.battle_debrief) == "table" and ctx.battle_debrief)
    or (b and type(b.result_event) == "table" and b.result_event)
    or nil
  if debrief then
    draw_scene_event_overlay(renderer, g, ctx, debrief, "전후 회고")
  end
end

local function draw_help_modal(g)
  local x, y, w, h = 110, 74, 420, 320
  g.fill(x, y, w, h, COL_PANEL)
  g.rect(x, y, w, h, COL_GOLD)
  g.rect(x + 2, y + 2, w - 4, h - 4, COL_BORDER)

  g.text(x + 20, y + 16, "조작 안내", COL_GOLD)
  g.line(x + 16, y + 40, x + w - 16, y + 40, COL_BORDER)

  local lines = {
    "←/→, h/l, Tab   도시 선택 전환",
    "Enter / i       장수일람 (C 카드·F 포상·W 자동)",
    "U               행동 허브 (내정/외교/군사/궁정/미션)",
    "T               가문·혼인·야심·연쇄 서사 (P 평정)",
    "V / Y / E / K   전쟁·강화 / 외교 / 파벌 / 미션",
    "Z / P / J / O   제도 / 정책 / 알림 / 설정·저장",
    "F1~F5           지도 모드 (정치/개발/병력/불안/외교)",
    "1~6 / x         내정 단축키 / 인접 도시 출진",
    "Space / n       턴 종료 (유휴 장수 확인)",
    "마우스 / 휠     전체 클릭·호버·스크롤 (우클릭=뒤로)",
    "Ctrl+K / 0·2·3  키 모드 / 창 배율 (1x·2x·3x)",
    "Q / ESC         닫기 / 종료",
  }
  local ly = y + 52
  for _, line in ipairs(lines) do
    g.text(x + 24, ly, line, COL_TEXT)
    ly = ly + 19
  end
  g.text(x + 24, y + h - 28, "아무 키 또는 클릭으로 닫힙니다.", COL_MUTED)
end

function M:hit_gameover(mx, my)
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  local x, y = 140, 120
  if my < y + 162 or my > y + 188 then return nil end
  if mx >= x + 48 and mx < x + 178 then return "restart" end
  if mx >= x + 194 and mx < x + 312 then return "quit" end
  return nil
end

local function draw_gameover_modal(g, ctx)
  local x, y, w, h = 140, 120, 360, 220
  local st = ctx and ctx.st
  local won = st and st.status == "victory"
  g.fill(x, y, w, h, COL_PANEL)
  g.rect(x, y, w, h, won and COL_GOLD or COL_ENEMY)
  g.rect(x + 2, y + 2, w - 4, h - 4, COL_BORDER)

  g.text(x + 100, y + 32, won and "천하 통일" or "세력 멸망", won and COL_GOLD or COL_ENEMY, { scale = 2 })
  if st then
    g.text(x + 70, y + 88, string.format("%d년 %d월 종료 · 총 %d턴", st.year or 0, st.month or 0, st.turn_count or 1), COL_TEXT)
    local p_cnt, p_tr, p_g = 0, 0, 0
    if st.cities then
      for _, c in ipairs(st.cities) do
        if c.faction_id == st.player_faction then
          p_cnt = p_cnt + 1
          p_tr = p_tr + (c.troops or 0)
          p_g = p_g + (c.gold or 0)
        end
      end
    end
    local score = p_cnt * 100 + math.floor(p_tr / 100) + math.floor(p_g / 1000)
    g.text(x + 70, y + 112, string.format("전투:%d회  점령:%d성  최종점수:%d",
      (st.stats and st.stats.battles) or 0, (st.stats and st.stats.captures) or 0, score), COL_GOLD)
    local pf = st.player_faction
    local leg = (st.faction_legitimacy and pf and st.faction_legitimacy[pf]) or 70
    local mar_n = 0
    if type(st.marriages) == "table" then
      for _, m in ipairs(st.marriages) do
        if m.a_faction == pf or m.b_faction == pf then mar_n = mar_n + 1 end
      end
    end
    local ch_done = (st.event_chains and type(st.event_chains.history) == "table") and #st.event_chains.history or 0
    g.text(x + 70, y + 134, string.format("왕조 기록: 명분 %d · 혼인 %d쌍 · 서사 완결 %d",
      math.floor(tonumber(leg) or 70), mar_n, ch_done), COL_PLAYER)
  end
  local mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local mmy = tonumber(ctx and ctx.mouse_y) or -9999
  local hov_r = (mmx >= x + 48 and mmx < x + 178 and mmy >= y + 162 and mmy <= y + 188)
  local hov_q = (mmx >= x + 194 and mmx < x + 312 and mmy >= y + 162 and mmy <= y + 188)
  g.fill(x + 48, y + 162, 130, 26, hov_r and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(x + 48, y + 162, 130, 26, COL_GOLD)
  g.text(x + 62, y + 168, "[R/Enter] 재시작", COL_GOLD)
  g.fill(x + 194, y + 162, 118, 26, hov_q and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(x + 194, y + 162, 118, 26, hov_q and COL_GOLD or COL_BORDER)
  g.text(x + 216, y + 168, "[Q] 종료", hov_q and COL_GOLD or COL_MUTED)
end

-- UTF-8 safe line wrapper (LuaJIT / Lua 5.1 compatible)
local function wrap_u8(text, max_chars, max_lines)
  local s = tostring(text or "")
  if s == "" then return {} end
  local out = {}
  local chars = {}
  local i, len = 1, #s
  while i <= len do
    local b = string.byte(s, i)
    local n = (b < 0x80 and 1) or (b < 0xE0 and 2) or (b < 0xF0 and 3) or 4
    chars[#chars + 1] = string.sub(s, i, i + n - 1)
    i = i + n
  end
  local limit = math.max(4, max_chars or 30)
  local cap = max_lines or 4
  local cur = {}
  local last_space = nil
  for ci = 1, #chars do
    local ch = chars[ci]
    if ch == "\n" then
      out[#out + 1] = table.concat(cur)
      cur = {}
      last_space = nil
      if #out >= cap then return out end
    else
      cur[#cur + 1] = ch
      if ch == " " then last_space = #cur end
      if #cur >= limit then
        if last_space and last_space > math.floor(limit * 0.4) then
          local line = {}
          for k = 1, last_space - 1 do line[k] = cur[k] end
          out[#out + 1] = table.concat(line)
          local rem = {}
          for k = last_space + 1, #cur do rem[#rem + 1] = cur[k] end
          cur = rem
        else
          out[#out + 1] = table.concat(cur)
          cur = {}
        end
        last_space = nil
        if #out >= cap then return out end
      end
    end
  end
  if #cur > 0 and #out < cap then
    out[#out + 1] = table.concat(cur)
  end
  return out
end

local function draw_dialogue_portrait(self, g, ctx, actor, x, y, size, is_active)
  local border = is_active and COL_GOLD or COL_BORDER
  g.fill(x - 3, y - 3, size + 6, size + 6, is_active and "#2b2416" or COL_BG)

  local pid = actor and (actor.portrait_id or actor.id) or nil
  local h, err, pw, ph = nil, "missing", 128, 128
  if pid and pid ~= "" then
    h, err, pw, ph = self:load_portrait(pid)
  end

  if h and type(g.sprite) == "function" then
    if type(g.blend) == "function" then g.blend("alpha") end
    if type(g.alpha) == "function" then g.alpha(is_active and 1.0 or 0.6) end
    pw = tonumber(pw) or 128
    ph = tonumber(ph) or 128
    if pw == size and ph == size then
      pcall(g.sprite, h, x, y)
    else
      local ok = pcall(g.sprite, h, x, y, { sx = size / pw, sy = size / ph })
      if not ok then
        pcall(g.sprite, h, x, y)
      end
    end
    if type(g.alpha) == "function" then g.alpha(1.0) end
    if not is_active then
      if type(g.alpha) == "function" then g.alpha(0.35) end
      g.fill(x, y, size, size, "#000000")
      if type(g.alpha) == "function" then g.alpha(1.0) end
    end
    g.rect(x - 2, y - 2, size + 4, size + 4, border)
  else
    -- Missing portrait: visible red warning box (never silent)
    g.fill(x, y, size, size, COL_WARN_BG)
    g.rect(x - 2, y - 2, size + 4, size + 4, COL_ENEMY)
    g.text(x + 28, y + 44, "초상화", COL_ENEMY)
    g.text(x + 36, y + 66, "없음", COL_ENEMY)
    if ctx and pid then
      ctx.portrait_warn = tostring(pid) .. ": " .. tostring(err or "load failed")
    end
  end

  -- Nameplate below portrait
  local name = u8sub(actor and actor.name or "?", 8)
  g.fill(x - 2, y + size + 4, size + 4, 18, is_active and COL_PANEL_ALT or COL_BG)
  g.rect(x - 2, y + size + 4, size + 4, 18, border)
  g.text(x + 8, y + size + 5, name, is_active and COL_GOLD or COL_MUTED)
end

local EFFECT_KEY_LABELS = {
  gold        = "금",
  food        = "식",
  troops      = "병",
  dev         = "개발",
  commerce    = "상업",
  agri        = "농업",
  defense     = "방어",
  pop         = "인구",
  loyalty     = "충성",
  social      = "사교",
  daring      = "대담",
  cold        = "냉철",
  principle   = "원칙",
  dominance   = "지배욕",
  suspicion   = "의심",
}
local EFFECT_KEY_ORDER = {
  "gold", "troops", "food", "loyalty", "social", "daring",
  "cold", "principle", "dominance", "suspicion", "dev", "commerce", "agri", "defense", "pop",
}

local function format_choice_effect(ch)
  if type(ch) ~= "table" then return "" end
  local eff = ch.effect or ch.effects
  if type(eff) == "string" then
    return eff
  end
  if type(eff) ~= "table" then return "" end
  local parts = {}
  local seen = {}
  for _, k in ipairs(EFFECT_KEY_ORDER) do
    local v = tonumber(eff[k])
    if v and v ~= 0 then
      seen[k] = true
      local sign = v > 0 and "+" or ""
      parts[#parts + 1] = (EFFECT_KEY_LABELS[k] or k) .. sign .. tostring(math.floor(v))
      if #parts >= 3 then break end
    end
  end
  if #parts < 3 then
    for k, raw in pairs(eff) do
      if not seen[k] then
        local v = tonumber(raw)
        if v and v ~= 0 then
          local sign = v > 0 and "+" or ""
          parts[#parts + 1] = (EFFECT_KEY_LABELS[k] or tostring(k)) .. sign .. tostring(math.floor(v))
          if #parts >= 3 then break end
        end
      end
    end
  end
  return table.concat(parts, " ")
end

-- P2/P3: Large-screen dialogue / historical novel event presentation modal (640x480)
function M:render_dialogue(g, ctx)
  local dlg = (ctx and ctx.dialogue) or {}
  local is_novel = (dlg.is_novel == true)
  local x, y, w, h = 40, 60, 560, 360

  -- Dim semi-transparent full-screen overlay
  if type(g.blend) == "function" then g.blend("alpha") end
  if type(g.alpha) == "function" then g.alpha(0.72) end
  g.fill(0, 0, M.W, M.H, "#05070b")
  if type(g.alpha) == "function" then g.alpha(1.0) end

  -- Main framed modal panel (double gold border for historical novel events)
  g.fill(x, y, w, h, COL_PANEL)
  g.rect(x, y, w, h, is_novel and COL_PLAYER or COL_GOLD)
  g.rect(x + 2, y + 2, w - 4, h - 4, is_novel and COL_GOLD or COL_BORDER)

  -- Title / historical context header
  local title_max = is_novel and 20 or 30
  local title = u8sub(dlg.title or "이벤트 대화", title_max)
  g.fill(x + 4, y + 4, w - 8, 28, is_novel and "#2a2315" or COL_PANEL_ALT)
  g.line(x + 4, y + 32, x + w - 4, y + 32, is_novel and COL_GOLD or COL_BORDER)
  local title_x = x + 16
  if is_novel then
    g.fill(x + 10, y + 8, 108, 18, "#3d2f12")
    g.rect(x + 10, y + 8, 108, 18, COL_PLAYER)
    g.text(x + 16, y + 9, "[역사 이벤트]", COL_PLAYER)
    title_x = x + 126
  end
  g.text(title_x, y + 10, title, is_novel and COL_PLAYER or COL_GOLD)
  local yr = dlg.year or (ctx and ctx.st and ctx.st.year)
  local qlen = dlg.queue_len or (ctx and type(ctx.dialogue_queue) == "table" and #ctx.dialogue_queue) or 0
  if is_novel and yr then
    g.text(x + w - 68, y + 10, tostring(yr) .. "년", COL_GOLD)
  elseif qlen > 1 then
    g.text(x + w - 92, y + 10, string.format("[대기 %d]", qlen), COL_GREEN)
  elseif dlg.context and dlg.context ~= "" then
    g.text(x + w - 160, y + 10, u8sub(dlg.context, 12), COL_MUTED)
  end

  -- Determine active line & speaking side
  local lines = (type(dlg.lines) == "table" and dlg.lines) or {}
  local idx = math.floor(tonumber(dlg.index) or 1)
  if idx < 1 then idx = 1 end
  if #lines > 0 and idx > #lines then idx = #lines end
  local entry = lines[idx]

  local left_actor = dlg.speaker or { name = "화자" }
  local right_actor = dlg.listener or { name = "청자" }
  local active_side = "left"
  local active_name = left_actor.name or "화자"
  local line_text = ""

  if type(entry) == "table" then
    line_text = tostring(entry.text or "")
    if entry.side == "right" or entry.side == "left" then
      active_side = entry.side
    elseif entry.speaker and right_actor.name and entry.speaker == right_actor.name then
      active_side = "right"
    end
    active_name = entry.speaker or (active_side == "right" and right_actor.name or left_actor.name) or "화자"
  elseif type(entry) == "string" then
    line_text = entry
  end

  -- S1/S8: Lazy scene illustration (256x144 centered); event id first, then encounter pair_key; silent 2-portrait fallback
  local scene_handle = nil
  local scene_key = dlg.scene_key
  if not scene_key then
    local pair_key = dlg.pair_key
    if not pair_key and type(left_actor) == "table" and type(right_actor) == "table"
       and left_actor.name and left_actor.name ~= "" and left_actor.name ~= "화자"
       and right_actor.name and right_actor.name ~= "" and right_actor.name ~= "청자"
       and dlg.listener then
      local ok_el, el = pcall(require, "data.encounter_lines")
      if ok_el and type(el) == "table" and type(el.pair_key) == "function" then
        pair_key = el.pair_key(left_actor.name, right_actor.name)
      end
    end
    local ok_sa, sa = pcall(require, "data.scene_art")
    if ok_sa and type(sa) == "table" and type(sa.lookup) == "function" then
      local opts = nil
      if dlg.kind or dlg.task or dlg.axis or dlg.action_kind then
        opts = {
          kind = dlg.kind,
          task = dlg.task,
          axis = dlg.axis,
          action_kind = dlg.action_kind,
        }
      end
      scene_key = sa.lookup(dlg.id or dlg.event_id, pair_key, opts)
    end
  end
  if scene_key then
    -- S7/S29/S52: Unlock tracking ALWAYS runs even when '삽화 표시' is turned off
    record_scene_unlock(ctx, scene_key)
    if scene_art_enabled(ctx) then
      scene_handle = self:load_scene_art(scene_key)
    end
  end

  if scene_handle and type(g.sprite) == "function" then
    -- S13: Dedicated big-screen event stage (512x288 at 2x scale) when stage mode is active
    if (dlg.stage == true or (ctx and ctx.event_stage == true)) and type(self.render_event_stage) == "function" then
      self:render_event_stage(g, ctx, scene_handle, scene_key, dlg, active_name, line_text, idx, lines, is_novel)
      return
    end
    local sw, sh = 256, 144
    local sx = x + math.floor((w - sw) / 2)
    local sy = y + 40
    -- Outer backdrop + subtle 1px frame border around the 256x144 illustration
    g.fill(sx - 2, sy - 2, sw + 4, sh + 4, COL_BG)
    g.rect(sx - 2, sy - 2, sw + 4, sh + 4, is_novel and COL_PLAYER or COL_GOLD)
    g.rect(sx - 1, sy - 1, sw + 2, sh + 2, is_novel and COL_GOLD or COL_BORDER)
    pcall(g.sprite, scene_handle, sx, sy)
    -- S12: Short one-line scene caption bar under the illustration
    local cap_title = nil
    local ok_sa_cap, sa_cap = pcall(require, "data.scene_art")
    if ok_sa_cap and type(sa_cap) == "table" and type(sa_cap.TITLES) == "table" then
      cap_title = sa_cap.TITLES[scene_key]
    end
    cap_title = cap_title or dlg.title or tostring(scene_key or "")
    local cy = sy + sh + 1
    g.fill(sx - 1, cy, sw + 2, 13, COL_PANEL_ALT)
    g.rect(sx - 1, cy, sw + 2, 13, COL_BORDER)
    g.text(sx + 6, cy + 1, u8sub(cap_title, 22), is_novel and COL_PLAYER or COL_GOLD)
    -- Compact side actor badges so both participants remain clear
    local ltag = u8sub(left_actor.name or "화자", 6)
    local rtag = u8sub(right_actor.name or "청자", 6)
    g.fill(x + 18, y + 100, 120, 22, COL_PANEL_ALT)
    g.rect(x + 18, y + 100, 120, 22, active_side == "left" and (is_novel and COL_PLAYER or COL_GOLD) or COL_BORDER)
    g.text(x + 26, y + 104, ltag, active_side == "left" and COL_GOLD or COL_MUTED)
    if dlg.listener then
      g.fill(x + w - 138, y + 100, 120, 22, COL_PANEL_ALT)
      g.rect(x + w - 138, y + 100, 120, 22, active_side == "right" and (is_novel and COL_PLAYER or COL_GOLD) or COL_BORDER)
      g.text(x + w - 130, y + 104, rtag, active_side == "right" and COL_GOLD or COL_MUTED)
    end
  else
    -- Draw left & right 128x128 portraits
    draw_dialogue_portrait(self, g, ctx, left_actor, x + 44, y + 42, 128, active_side == "left")
    draw_dialogue_portrait(self, g, ctx, right_actor, x + w - 172, y + 42, 128, active_side == "right")
  end

  -- Dialogue box at bottom of modal
  local bx, by, bw, bh = x + 16, y + 198, w - 32, 148
  g.fill(bx, by, bw, bh, COL_PANEL_ALT)
  g.rect(bx, by, bw, bh, is_novel and COL_PLAYER or COL_GOLD)
  g.rect(bx + 2, by + 2, bw - 4, bh - 4, is_novel and COL_GOLD or COL_BORDER)

  -- Active speaker name header
  g.text(bx + 14, by + 10, u8sub(active_name, 10), COL_GOLD)
  if #lines > 1 then
    g.text(bx + bw - 56, by + 10, string.format("%d/%d", idx, #lines), COL_MUTED)
  end
  g.line(bx + 10, by + 30, bx + bw - 10, by + 30, COL_BORDER)

  -- Wrapped dialogue lines (~30 chars/line)
  local has_choices = (type(dlg.choices) == "table" and #dlg.choices > 0 and idx >= math.max(1, #lines))
  local max_text_lines = has_choices and 2 or 4
  local wrapped = wrap_u8(line_text, 30, max_text_lines)
  local ty = by + 38
  for i = 1, #wrapped do
    g.text(bx + 16, ty, wrapped[i], COL_TEXT)
    ty = ty + 20
  end

  -- Choices (with optional effect preview tags & mouse hover highlight) or blinking continue indicator
  if has_choices then
    local cidx = ((math.floor(tonumber(dlg.choice_idx) or 1) - 1) % #dlg.choices) + 1
    local mmx = tonumber(ctx and ctx.mouse_x) or -9999
    local mmy = tonumber(ctx and ctx.mouse_y) or -9999
    local cy = by + 84
    for i = 1, math.min(#dlg.choices, 3) do
      local ch = dlg.choices[i]
      local clabel = type(ch) == "table" and (ch.label or ch.text or ch.id) or tostring(ch)
      local eff_txt = format_choice_effect(ch)
      local is_hov = (mmx >= bx + 14 and mmx <= bx + bw - 14 and mmy >= cy - 2 and mmy <= cy + 16)
      local is_sel = (i == cidx) or is_hov
      if is_sel then
        g.fill(bx + 14, cy - 2, bw - 28, 18, is_hov and "#33445e" or "#2a3548")
        g.rect(bx + 14, cy - 2, bw - 28, 18, is_hov and COL_TEXT or (is_novel and COL_PLAYER or COL_GOLD))
      end
      local label_max = (eff_txt ~= "") and 18 or 28
      g.text(bx + 22, cy, (is_sel and "▶ " or "  ") .. tostring(i) .. ". " .. u8sub(clabel, label_max), is_sel and COL_GOLD or COL_TEXT)
      if eff_txt ~= "" then
        g.text(bx + bw - 190, cy, u8sub(eff_txt, 16), COL_GREEN)
      end
      cy = cy + 20
    end
  else
    local blink_on = (math.floor((tonumber(ctx and ctx.anim_t) or 0) * 2) % 2) == 0
    if blink_on then
      g.text(bx + bw - 168, by + bh - 22, "▼ 계속 (Enter/Space)", COL_GOLD)
    else
      g.text(bx + bw - 168, by + bh - 22, "  계속 (Enter/Space)", COL_MUTED)
    end
  end
end

-- P8: Derive a crisp 1-line Korean personality summary from the 6 read-only MBTI axes
local function trait_summary_sentence(gen)
  local tr = gen and gen.traits
  if type(tr) ~= "table" then
    return "성향 정보 없음."
  end
  local phrases = {}
  local function val(k) return tonumber(tr[k]) or 50 end
  if val("cold") >= 68 then phrases[#phrases + 1] = "냉철하고"
  elseif val("cold") <= 35 then phrases[#phrases + 1] = "감정적이고" end
  if val("suspicion") >= 68 then phrases[#phrases + 1] = "의심이 많으며"
  elseif val("suspicion") <= 35 then phrases[#phrases + 1] = "타인을 잘 믿으며" end
  if val("daring") >= 68 then phrases[#phrases + 1] = "대담하게"
  elseif val("daring") <= 35 then phrases[#phrases + 1] = "신중하게" end
  if val("principle") >= 68 then phrases[#phrases + 1] = "원칙을 지키고"
  elseif val("principle") <= 35 then phrases[#phrases + 1] = "기회에 밝고" end
  if val("social") >= 68 then phrases[#phrases + 1] = "사교적이며"
  elseif val("social") <= 35 then phrases[#phrases + 1] = "과묵하며" end
  if val("dominance") >= 68 then phrases[#phrases + 1] = "권력을 좇는다."
  elseif val("dominance") <= 35 then phrases[#phrases + 1] = "묵묵히 섬긴다."
  else phrases[#phrases + 1] = "균형을 중시한다." end
  if #phrases > 3 then
    return table.concat({ phrases[1], phrases[2], phrases[#phrases] }, " ")
  end
  return table.concat(phrases, " ")
end

local function collect_scope_generals(engine, st, cur)
  if not st then return {} end
  local list = cur and city_generals(engine, st, cur.id, cur.faction_id, true) or {}
  if #list == 0 and st.generals then
    for _, gen in ipairs(st.generals) do
      if gen.faction_id == st.player_faction then
        list[#list + 1] = gen
      end
    end
  end
  if #list == 0 and st.generals then
    for i = 1, math.min(#st.generals, 10) do
      list[i] = st.generals[i]
    end
  end
  return list
end

local function rel_style(kind, val)
  local lk = tostring(kind or ""):lower()
  local v = tonumber(val) or 0
  if lk:find("sworn", 1, true) or lk:find("의형제", 1, true) or v >= 75 then
    return "#ffd400", "의형제"
  elseif lk:find("friend", 1, true) or lk:find("우정", 1, true) or v >= 30 then
    return "#56d364", "우정"
  elseif lk:find("grudge", 1, true) or lk:find("원한", 1, true) or v <= -50 then
    return "#f85149", "원한"
  elseif lk:find("rival", 1, true) or lk:find("라이벌", 1, true) or v <= -20 then
    return "#ffa657", "라이벌"
  end
  return nil, nil
end

local function query_relation(engine, st, id_a, id_b)
  if not engine or not engine.intrigue then return nil, nil end
  if type(engine.intrigue.get_relation) == "function" then
    local ok, val, kind = pcall(engine.intrigue.get_relation, st, id_a, id_b)
    if ok and (val ~= nil or kind ~= nil) then
      if type(val) == "table" then
        return val.score or val.value or val.val or 0, val.kind or val.type or val.label
      end
      return tonumber(val) or 0, kind
    end
  end
  return nil, nil
end

local function list_officer_relations(engine, st, officer_id, gens)
  local out = {}
  if not officer_id then return out end
  if engine and engine.intrigue and type(engine.intrigue.get_officer_relations) == "function" then
    local ok, rels = pcall(engine.intrigue.get_officer_relations, st, officer_id)
    if ok and type(rels) == "table" then
      for k, r in pairs(rels) do
        local tid = (type(r) == "table" and (r.target_id or r.other_id or r.id)) or k
        local score = (type(r) == "table" and (r.score or r.value or r.val)) or tonumber(r) or 0
        local kind = (type(r) == "table" and (r.kind or r.type or r.label)) or nil
        local col, lbl = rel_style(kind, score)
        if col and tostring(tid) ~= tostring(officer_id) then
          local tname = tostring(tid)
          for _, gg in ipairs(gens or {}) do
            if gg.id == tid then tname = gg.name or tname; break end
          end
          out[#out + 1] = { id = tid, name = tname, score = score, label = lbl, color = col }
        end
      end
      return out
    end
  end
  for _, gg in ipairs(gens or {}) do
    if gg.id ~= officer_id then
      local score, kind = query_relation(engine, st, officer_id, gg.id)
      local col, lbl = rel_style(kind, score)
      if col then
        out[#out + 1] = { id = gg.id, name = gg.name or gg.id, score = score, label = lbl, color = col }
      end
    end
  end
  return out
end

-- P8: Officer relationship network screen (640x480)
function M:hit_relations_node(ctx, mx, my)
  mx = tonumber(mx) or -9999
  my = tonumber(my) or -9999
  local st = ctx and ctx.st
  local cur = (ctx and ctx.cur_city) or nil
  local gens = collect_scope_generals(self.engine, st, cur)
  local n = math.min(#gens, 10)
  if n == 0 then return nil end
  local cx, cy, rad = 12 + 196, 40 + 178, 114
  for i = 1, n do
    local ang = ((i - 1) / math.max(1, n)) * math.pi * 2 - math.pi * 0.5
    local px = math.floor(cx + math.cos(ang) * rad + 0.5)
    local py = math.floor(cy + math.sin(ang) * rad + 0.5)
    local dx, dy = mx - px, my - py
    if dx * dx + dy * dy <= 18 * 18 then return i end
  end
  return nil
end

local function draw_relations_view(self, g, ctx, cur)
  g.clear(COL_BG)
  draw_hud(g, self.engine, ctx)

  local st = ctx and ctx.st
  local gens = collect_scope_generals(self.engine, st, cur)
  local n = math.min(#gens, 10)
  local sel = (n > 0) and (((math.floor(tonumber(ctx and ctx.rel_idx) or 1) - 1) % n) + 1) or 0

  -- Graph panel on left
  local gx, gy, gw, gh = 12, 40, 392, 340
  g.fill(gx, gy, gw, gh, COL_PANEL)
  g.rect(gx, gy, gw, gh, COL_BORDER)
  g.text(gx + 12, gy + 8, "인물 관계망" .. (cur and (" · " .. u8sub(cur.name or "", 6)) or ""), COL_GOLD)
  local r_mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local r_mmy = tonumber(ctx and ctx.mouse_y) or -9999
  local hov_rclose = (r_mmx >= gx + gw - 96 and r_mmx < gx + gw - 8 and r_mmy >= gy + 5 and r_mmy <= gy + 25)
  g.fill(gx + gw - 96, gy + 5, 88, 20, hov_rclose and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(gx + gw - 96, gy + 5, 88, 20, hov_rclose and COL_GOLD or COL_BORDER)
  g.text(gx + gw - 84, gy + 7, "[Esc] 지도", hov_rclose and COL_GOLD or COL_MUTED)

  local cx, cy, rad = gx + 196, gy + 178, 114
  local pos = {}
  for i = 1, n do
    local ang = ((i - 1) / math.max(1, n)) * math.pi * 2 - math.pi * 0.5
    pos[i] = {
      x = math.floor(cx + math.cos(ang) * rad + 0.5),
      y = math.floor(cy + math.sin(ang) * rad + 0.5),
    }
  end

  local edge_count = 0
  local fam_r = self.engine and self.engine.family
  for i = 1, n do
    for j = i + 1, n do
      local score, kind = query_relation(self.engine, st, gens[i].id, gens[j].id)
      local col = rel_style(kind, score)
      if not col and fam_r and type(fam_r.kin) == "function" then
        local kin = fam_r.kin(st, gens[i].id, gens[j].id)
        if kin == "spouse" then col = COL_GOLD
        elseif kin == "parent" or kin == "child" or kin == "sibling" then col = COL_PLAYER end
      end
      if col then
        g.line(pos[i].x, pos[i].y, pos[j].x, pos[j].y, col)
        edge_count = edge_count + 1
      end
    end
  end

  if n == 0 then
    g.text(gx + 130, gy + 160, "표시할 장수가 없습니다", COL_MUTED)
  elseif edge_count == 0 then
    g.text(gx + 148, gy + 168, "관계 없음", COL_MUTED)
  end

  local mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local mmy = tonumber(ctx and ctx.mouse_y) or -9999
  for i = 1, n do
    local gen = gens[i]
    local p = pos[i]
    local is_sel = (i == sel)
    local is_dead = (gen.alive == false)
    local dx, dy = mmx - p.x, mmy - p.y
    local is_hov = (dx * dx + dy * dy <= 18 * 18)
    local fill_c = (is_sel or is_hov) and "#2a3548" or (is_dead and "#14181f" or COL_PANEL_ALT)
    local ring_c = (is_sel or is_hov) and COL_GOLD or (is_dead and COL_BORDER or COL_BORDER_HI)
    local text_c = (is_sel or is_hov) and COL_GOLD or (is_dead and COL_MUTED or COL_TEXT)
    g.fill_circle(p.x, p.y, (is_sel or is_hov) and 16 or 13, fill_c)
    g.circle(p.x, p.y, (is_sel or is_hov) and 17 or 13, ring_c)
    g.text(p.x - 16, p.y - 7, u8sub(gen.name or "?", 2), text_c)
  end

  -- Legend at bottom of graph panel
  g.text(gx + 12, gy + gh - 22, "의형제", "#ffd400")
  g.text(gx + 68, gy + gh - 22, "우정", "#56d364")
  g.text(gx + 114, gy + gh - 22, "라이벌", "#ffa657")
  g.text(gx + 170, gy + gh - 22, "원한", "#f85149")

  -- Detail panel on right
  local px, py, pw, ph = 414, 40, 214, 340
  g.fill(px, py, pw, ph, COL_PANEL)
  g.rect(px, py, pw, ph, COL_GOLD)

  local active = (sel > 0) and gens[sel] or nil
  if active then
    local name_lbl = u8sub(active.name or "?", 5)
    if active.age then
      name_lbl = name_lbl .. string.format(" (%d세)", math.floor(tonumber(active.age) or 0))
    end
    if active.alive == false then
      name_lbl = name_lbl .. " ·" .. ((tonumber(active.age) or 0) >= 72 and "사망" or "은퇴")
    end
    g.text(px + 12, py + 10, u8sub(name_lbl, 14), active.alive == false and COL_MUTED or COL_GOLD)
    g.line(px + 8, py + 32, px + pw - 8, py + 32, COL_BORDER)
    local tr = active.traits or {}
    local ty = py + 42
    for _, ax in ipairs(TRAIT_AXES) do
      local val = math.max(0, math.min(100, math.floor(tonumber(tr[ax]) or 0)))
      local col = TRAIT_COLORS[ax] or COL_TEXT
      g.text(px + 12, ty, u8sub(TRAIT_LABELS[ax] or ax, 2), COL_MUTED)
      g.fill(px + 50, ty + 3, 118, 9, COL_BG)
      local fw = math.floor(118 * val / 100)
      if fw > 0 then g.fill(px + 50, ty + 3, fw, 9, col) end
      g.rect(px + 50, ty + 3, 118, 9, COL_BORDER)
      g.text(px + 174, ty, string.format("%3d", val), col)
      ty = ty + 18
    end
    g.line(px + 8, ty + 4, px + pw - 8, ty + 4, COL_BORDER)
    ty = ty + 12
    g.text(px + 12, ty, "주요 관계", COL_GOLD)
    ty = ty + 20
    local rels = list_officer_relations(self.engine, st, active.id, gens)
    if #rels == 0 then
      g.text(px + 12, ty, "관계 없음", COL_MUTED)
    else
      for i = 1, math.min(#rels, 6) do
        local r = rels[i]
        g.text(px + 12, ty, u8sub(r.name, 4) .. " · " .. r.label, r.color)
        ty = ty + 18
      end
    end
  else
    g.text(px + 12, py + 24, "관계 없음", COL_MUTED)
  end

  -- Bottom footer bar
  g.text(gx + 12, gy + gh - 18, "─ 배우자", COL_GOLD)
  g.text(gx + 86, gy + gh - 18, "─ 혈연", COL_PLAYER)
  g.fill(0, 396, M.W, 84, COL_PANEL)
  g.line(0, 396, M.W - 1, 396, COL_BORDER)
  if active then
    g.text(14, 412, u8sub(trait_summary_sentence(active), 42), COL_TEXT)
  end
  g.text(14, 450, "[←/→/↑/↓] 장수 선택   [Enter] 인물 전기   [ESC/R] 복귀", COL_MUTED)
  -- S32: Optional diplomacy event scene illustration overlay (silent fallback if absent)
  if ctx and type(ctx.diplomacy_event) == "table" then
    draw_scene_event_overlay(self, g, ctx, ctx.diplomacy_event, "외교 회고")
  end
end

-- P8: Officer biography / narrative screen (640x480)
local function draw_bio_view(self, g, ctx, cur)
  g.clear(COL_BG)
  draw_hud(g, self.engine, ctx)

  local st = ctx and ctx.st
  local gens = collect_scope_generals(self.engine, st, cur)
  local n = #gens
  local sel = (n > 0) and (((math.floor(tonumber(ctx and ctx.bio_idx) or 1) - 1) % n) + 1) or 0
  local active = (sel > 0) and gens[sel] or nil

  local x, y, w, h = 24, 44, 592, 392
  g.fill(x, y, w, h, COL_PANEL)
  g.rect(x, y, w, h, COL_GOLD)
  g.rect(x + 2, y + 2, w - 4, h - 4, COL_BORDER)

  if not active then
    local b_mmx = tonumber(ctx and ctx.mouse_x) or -9999
    local b_mmy = tonumber(ctx and ctx.mouse_y) or -9999
    local hov_cls = (b_mmx >= x + w - 108 and b_mmx < x + w - 16 and b_mmy >= y + h - 34 and b_mmy <= y + h - 10)
    g.text(x + 20, y + 24, "표시할 인물 정보가 없습니다.", COL_MUTED)
    g.fill(x + w - 108, y + h - 34, 92, 24, hov_cls and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
    g.rect(x + w - 108, y + h - 34, 92, 24, hov_cls and COL_GOLD or COL_BORDER)
    g.text(x + w - 94, y + h - 29, "ESC 복귀", hov_cls and COL_GOLD or COL_MUTED)
    return
  end

  -- Header
  local fac = get_faction(st, active.faction_id)
  local life_tag = ""
  if active.age then
    local st_lbl = (active.alive == false) and (((tonumber(active.age) or 0) >= 72) and "사망" or "은퇴") or "생존"
    life_tag = string.format("  %d세·%s", math.floor(tonumber(active.age) or 0), st_lbl)
  end
  g.text(x + 18, y + 12, string.format("인물 전기 · %s%s (%d/%d)", u8sub(active.name or "?", 6), life_tag, sel, n), COL_GOLD)
  g.text(x + w - 120, y + 12, u8sub(fac and fac.name or "재야", 6), FACTION_COLORS[active.faction_id] or COL_MUTED)
  g.line(x + 10, y + 36, x + w - 10, y + 36, COL_BORDER)

  -- Left column: 128x128 portrait + core stats
  draw_dialogue_portrait(self, g, ctx, active, x + 22, y + 50, 128, true)
  local gs = active.stats or {}
  g.text(x + 20, y + 210, string.format("무:%2d  지:%2d  정:%2d", gs.war or 0, gs.int or 0, gs.pol or 0), COL_TEXT)
  g.text(x + 20, y + 230, string.format("통:%2d  매:%2d  충:%2d", gs.ldr or 0, gs.cha or 0, active.loyalty or 0), COL_MUTED)
  -- C8b: CK family / spouse / role summary in bio view
  local fam_b = self.engine and self.engine.family
  if fam_b and type(fam_b.of) == "function" and st then
    local fi = fam_b.of(st, active.id)
    if fi then
      local rtag = (active.role == "court") and " [궁정]" or ((active.gender == "F") and " [여]" or "")
      g.text(x + 20, y + 252, u8sub((fi.family_name or "?") .. rtag, 18), COL_GOLD)
      local sp = fi.spouse_id and self.engine.state.get_general(st, fi.spouse_id) or nil
      if sp then
        g.text(x + 20, y + 270, u8sub("배우자: " .. (sp.name or fi.spouse_id), 16), COL_PLAYER)
      elseif fi.children and #fi.children > 0 then
        g.text(x + 20, y + 270, string.format("자녀: %d명", #fi.children), COL_PLAYER)
      end
    end
  end
  local amb_b = self.engine and self.engine.ambition
  if amb_b and type(amb_b.get) == "function" and st then
    local ab = amb_b.get(st, active.id)
    if ab then
      local rcol = (ab.betrayal_risk >= 60) and COL_ENEMY or ((ab.betrayal_risk >= 35) and COL_GOLD or COL_GREEN)
      g.text(x + 20, y + 288, string.format("야심 %d · 위험 %d%%", ab.ambition or 0, ab.betrayal_risk or 0), rcol)
    end
  end

  -- Right column: lifecycle bio summary + personality summary + 6-axis trait bars
  local rx = x + 178
  local bio_line = trait_summary_sentence(active)
  local oklc, lc = pcall(require, "engine.lifecycle")
  if oklc and type(lc) == "table" and type(lc.bio_summary) == "function" then
    local okb, btxt = pcall(lc.bio_summary, active)
    if okb and type(btxt) == "string" and btxt ~= "" then
      bio_line = btxt
    end
  end
  g.text(rx, y + 48, u8sub(bio_line, 34), COL_GOLD)
  local tr = active.traits or {}
  local ty = y + 74
  for i, ax in ipairs(TRAIT_AXES) do
    local val = math.max(0, math.min(100, math.floor(tonumber(tr[ax]) or 0)))
    local col = TRAIT_COLORS[ax] or COL_TEXT
    local ci = (i - 1) % 2
    local ri = math.floor((i - 1) / 2)
    local tx = rx + ci * 198
    local py = ty + ri * 20
    g.text(tx, py, u8sub(TRAIT_LABELS[ax] or ax, 2), COL_MUTED)
    g.fill(tx + 38, py + 3, 114, 10, COL_BG)
    local fw = math.floor(114 * val / 100)
    if fw > 0 then g.fill(tx + 38, py + 3, fw, 10, col) end
    g.rect(tx + 38, py + 3, 114, 10, COL_BORDER)
    g.text(tx + 158, py, string.format("%3d", val), col)
  end

  -- Relationships section
  g.line(rx, y + 142, x + w - 16, y + 142, COL_BORDER)
  g.text(rx, y + 150, "관계", COL_GOLD)
  local rels = list_officer_relations(self.engine, st, active.id, gens)
  if #rels == 0 then
    g.text(rx, y + 170, "관계 없음", COL_MUTED)
  else
    local ry = y + 170
    for i = 1, math.min(#rels, 3) do
      local r = rels[i]
      g.text(rx, ry, u8sub(r.name, 5) .. " · " .. r.label .. string.format(" (%+d)", r.score), r.color)
      ry = ry + 18
    end
  end

  -- Recent emergent lines, encounter line & logs / deeds matching officer
  g.line(x + 16, y + 256, x + w - 16, y + 256, COL_BORDER)
  g.text(x + 20, y + 264, "최근 행적 · 발언", COL_GOLD)
  local deeds = {}
  if st and type(st.encounter_log) == "table" and active.id then
    for i = #st.encounter_log, 1, -1 do
      local ev = st.encounter_log[i]
      if type(ev) == "table" and (ev.actor_id == active.id or ev.peer_id == active.id) and ev.title then
        deeds[#deeds + 1] = string.format("[%d.%02d] 조우: %s", ev.year or 0, ev.month or 0, tostring(ev.title))
        break
      end
    end
  end
  if #deeds < 3 and st and type(st.emergent_log) == "table" and active.id then
    for i = #st.emergent_log, 1, -1 do
      local ev = st.emergent_log[i]
      if type(ev) == "table" and (ev.general_id == active.id or ev.id == active.id) and ev.line then
        deeds[#deeds + 1] = string.format("[%d.%02d] %s", ev.year or 0, ev.month or 0, tostring(ev.line))
        if #deeds >= 3 then break end
      end
    end
  end
  if #deeds < 3 and st and type(st.logs) == "table" and active.name and active.name ~= "" then
    for i = #st.logs, 1, -1 do
      local entry = st.logs[i]
      if type(entry) == "string" and entry:find(active.name, 1, true) then
        deeds[#deeds + 1] = entry
        if #deeds >= 3 then break end
      end
    end
  end
  if #deeds == 0 then
    g.text(x + 20, y + 286, "기록된 행적 없음", COL_MUTED)
  else
    local dy = y + 286
    for i = 1, #deeds do
      g.text(x + 20, dy, u8sub(deeds[i], 46), COL_TEXT)
      dy = dy + 18
    end
  end

  local b_mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local b_mmy = tonumber(ctx and ctx.mouse_y) or -9999
  local hov_rel = (b_mmx >= x + w - 216 and b_mmx < x + w - 116 and b_mmy >= y + h - 34 and b_mmy <= y + h - 10)
  local hov_cls = (b_mmx >= x + w - 108 and b_mmx < x + w - 16 and b_mmy >= y + h - 34 and b_mmy <= y + h - 10)
  g.fill(x + w - 216, y + h - 34, 100, 24, hov_rel and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(x + w - 216, y + h - 34, 100, 24, hov_rel and COL_GOLD or COL_PLAYER)
  g.text(x + w - 204, y + h - 29, "관계망 (R)", hov_rel and COL_GOLD or COL_PLAYER)
  g.fill(x + w - 108, y + h - 34, 92, 24, hov_cls and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(x + w - 108, y + h - 34, 92, 24, hov_cls and COL_GOLD or COL_BORDER)
  g.text(x + w - 94, y + h - 29, "ESC 복귀", hov_cls and COL_GOLD or COL_MUTED)
  g.text(x + 20, y + h - 26, "[↑/↓] 인물 전환", COL_MUTED)
end

-- P16: Interactive EU4 Policies/Decisions + Victoria City Economy screen (640x480)
local function draw_policy_view(self, g, ctx, cur)
  g.clear(COL_BG)
  draw_hud(g, self.engine, ctx)

  local st = ctx and ctx.st
  local fid = st and st.player_faction or "shu"
  local fac = get_faction(st, fid)

  -- Safe module resolution
  local pol_mod = self.engine and self.engine.policies
  if not pol_mod then
    local ok, m = pcall(require, "engine.policies")
    if ok and type(m) == "table" then pol_mod = m end
  end
  local pol_data = self.engine and self.engine.policy_data
  if not pol_data then
    local ok, m = pcall(require, "data.policies")
    if ok and type(m) == "table" then pol_data = m end
  end
  local goods_data = self.engine and self.engine.goods
  if not goods_data then
    local ok, m = pcall(require, "data.goods")
    if ok and type(m) == "table" then goods_data = m end
  end

  local stab = (pol_mod and pol_mod.get_stability and st) and pol_mod.get_stability(st, fid) or 65
  local active_set = {}
  if pol_mod and pol_mod.get_policies and st then
    for _, pid in ipairs(pol_mod.get_policies(st, fid)) do active_set[pid] = true end
  end

  -- Top header bar
  local hx, hy, hw, hh = 12, 36, 616, 28
  g.fill(hx, hy, hw, hh, COL_PANEL)
  g.rect(hx, hy, hw, hh, COL_GOLD)
  g.text(hx + 10, hy + 6, u8sub((fac and fac.name or fid) .. " · 정책/디시전", 16), COL_GOLD)

  -- P24: Imperial title & legitimacy (nil-safe pcall)
  local imp_str = nil
  local imp_mod = self.engine and self.engine.imperial
  if not imp_mod then
    local okm, m = pcall(require, "engine.imperial")
    if okm and type(m) == "table" then imp_mod = m end
  end
  if st and (imp_mod or st.imperial) then
    local title_lbl = nil
    local legit = nil
    if imp_mod and type(imp_mod.status) == "function" then
      local ok, info = pcall(imp_mod.status, st, fid)
      if ok and type(info) == "table" then
        title_lbl = info.title or info.rank_label or (info.is_emperor and "황제" or nil)
        legit = info.legitimacy
      elseif ok and type(info) == "string" then
        title_lbl = info
      end
    end
    if not legit and imp_mod and type(imp_mod.get_legitimacy) == "function" then
      local ok, v = pcall(imp_mod.get_legitimacy, st, fid)
      if ok and v ~= nil then legit = v end
    end
    if not title_lbl and type(st.imperial) == "table" then
      if st.imperial.emperor == fid then title_lbl = "황제"
      elseif st.imperial.titles and st.imperial.titles[fid] then title_lbl = tostring(st.imperial.titles[fid]) end
    end
    if not legit and type(st.imperial) == "table" and st.imperial.legitimacy then
      legit = st.imperial.legitimacy[fid]
    end
    if title_lbl or legit ~= nil then
      imp_str = string.format("칭제:%s 정통:%s", u8sub(title_lbl or "제후", 4), legit ~= nil and tostring(math.floor(tonumber(legit) or 0)) or "-")
    end
  end

  if imp_str then
    g.text(hx + 204, hy + 6, imp_str, COL_PLAYER)
  end
  local stab_col = (stab >= 70) and COL_GREEN or ((stab <= 35) and COL_ENEMY or COL_PLAYER)
  g.text(hx + 392, hy + 6, string.format("안정도:%d", stab), stab_col)
  local p_mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local p_mmy = tonumber(ctx and ctx.mouse_y) or -9999
  local hov_pclose = (p_mmx >= hx + 486 and p_mmx < hx + hw - 6 and p_mmy >= hy + 3 and p_mmy <= hy + 25)
  g.fill(hx + 486, hy + 3, hw - 492, 22, hov_pclose and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(hx + 486, hy + 3, hw - 492, 22, hov_pclose and COL_GOLD or COL_BORDER)
  g.text(hx + 494, hy + 6, "[P/Esc] 지도", hov_pclose and COL_GOLD or COL_MUTED)

  local sec = (ctx and ctx.policy_section == "ideas") and "ideas" or "policies"

  -- Left column: Policies & Decisions list
  local lx, ly, lw, lh = 12, 70, 344, 342
  g.fill(lx, ly, lw, lh, COL_PANEL)
  g.rect(lx, ly, lw, lh, (sec == "policies") and COL_GOLD or COL_BORDER)

  local items = {}
  if pol_data then
    for _, p in ipairs(pol_data.POLICIES or {}) do
      local status = active_set[p.id] and "활성" or "가능"
      items[#items + 1] = { kind = "정책", id = p.id, name = p.name, status = status, active = active_set[p.id] }
    end
    for _, d in ipairs(pol_data.DECISIONS or {}) do
      local avail, status = false, "대기"
      if pol_mod and pol_mod.check_decision and st then
        local ok, res = pcall(pol_mod.check_decision, st, fid, d.id)
        avail = ok and res == true
        status = avail and "가능" or "잠김"
      end
      items[#items + 1] = { kind = "결정", id = d.id, name = d.name, status = status, avail = avail }
    end
  end

  local n = #items
  local sel = (n > 0) and (((math.floor(tonumber(ctx and ctx.policy_idx) or 1) - 1) % n) + 1) or 0
  if n == 0 then
    g.text(lx + 14, ly + 20, "정책/디시전 데이터 없음", COL_MUTED)
  else
    local mmx = tonumber(ctx and ctx.mouse_x) or -9999
    local mmy = tonumber(ctx and ctx.mouse_y) or -9999
    local y = ly + 10
    for i = 1, math.min(n, 14) do
      local it = items[i]
      local is_sel = (sec == "policies" and i == sel)
      local hov = (mmx >= lx + 6 and mmx < lx + lw - 6 and mmy >= y - 2 and mmy < y + 18)
      if is_sel or hov then
        g.fill(lx + 6, y - 2, lw - 12, 20, COL_PANEL_ALT)
        g.rect(lx + 6, y - 2, lw - 12, 20, (is_sel or hov) and COL_GOLD or COL_BORDER)
      end
      local sc = it.active and COL_GREEN or (it.avail and COL_PLAYER or COL_MUTED)
      g.text(lx + 12, y, string.format("[%s] %s", it.kind, u8sub(it.name or it.id, 10)), (is_sel or hov) and COL_GOLD or COL_TEXT)
      g.text(lx + lw - 54, y, it.status, sc)
      y = y + 23
    end
  end

  -- Right column: Victoria city economy snapshot
  local rx, ry, rw, rh = 364, 70, 264, 342
  g.fill(rx, ry, rw, rh, COL_PANEL)
  g.rect(rx, ry, rw, rh, COL_BORDER)
  g.text(rx + 12, ry + 10, "지방 경제 현황", COL_GOLD)
  g.line(rx + 8, ry + 32, rx + rw - 8, ry + 32, COL_BORDER)

  if cur then
    local spec_id = cur.specialty or "rice"
    local spec_name = (goods_data and goods_data.GOODS and goods_data.GOODS[spec_id] and goods_data.GOODS[spec_id].name) or spec_id
    local infra = cur.infra or {}
    local ey = ry + 38
    g.text(rx + 12, ey, u8sub(cur.name or "?", 8) .. "  특산: " .. u8sub(spec_name, 4), COL_TEXT)
    ey = ey + 18
    g.text(rx + 12, ey, string.format("도로 Lv.%d   시장 Lv.%d", infra.road or 1, infra.market or 1), COL_MUTED)
    ey = ey + 18
    g.text(rx + 12, ey, string.format("수리 Lv.%d   학당 Lv.%d", infra.irrigation or 1, infra.academy or 1), COL_MUTED)
    ey = ey + 18
    g.text(rx + 12, ey, string.format("세율: %d%%   인구: %s", math.floor((cur.tax_rate or 0.10) * 100 + 0.5), format_num(cur.pop)), COL_PLAYER)
    ey = ey + 18
    g.text(rx + 12, ey, string.format("자금: %s   식량: %s", format_num(cur.gold), format_num(cur.food)), COL_GREEN)
    ey = ey + 18
    local st_e = cur.estates or cur.strata or {}
    local g_pct = math.floor(tonumber(st_e.gentry or st_e.scholar or 20) + 0.5)
    local m_pct = math.floor(tonumber(st_e.merchant or 25) + 0.5)
    local p_pct = math.floor(tonumber(st_e.peasant or (100 - g_pct - m_pct)) + 0.5)
    g.text(rx + 12, ey, string.format("계층: 사%d 상%d 농%d%%", g_pct, m_pct, p_pct), COL_MUTED)
  else
    g.text(rx + 12, ry + 46, "선택된 도시 없음", COL_MUTED)
  end

  -- P25: Foreign policy archetype from read-only leader traits (nil-safe pcall)
  local fp_arch = nil
  local fp_mod = self.engine and self.engine.foreign_policy
  if not fp_mod then
    local okm, m = pcall(require, "engine.foreign_policy")
    if okm and type(m) == "table" then fp_mod = m end
  end
  if st and fp_mod and type(fp_mod.profile) == "function" then
    local ok, prof = pcall(fp_mod.profile, st, fid)
    if ok and type(prof) == "table" and prof.archetype then
      fp_arch = prof.archetype
    end
  end
  g.text(rx + 12, ry + 150, "외교성향: " .. u8sub(fp_arch or "균형형", 6), COL_PLAYER)

  -- P25/P28: Faction Ideas section (interactive selection with Tab focus, cost/unlocked status)
  g.line(rx + 8, ry + 170, rx + rw - 8, ry + 170, (sec == "ideas") and COL_GOLD or COL_BORDER)
  g.text(rx + 12, ry + 176, (sec == "ideas") and "▶ 세력 아이디어" or "세력 아이디어", (sec == "ideas") and COL_GOLD or COL_MUTED)
  local idea_list = {}
  local idea_mod = self.engine and self.engine.ideas
  if not idea_mod then
    local okm, m = pcall(require, "engine.ideas")
    if okm and type(m) == "table" then idea_mod = m end
  end
  if st and idea_mod and type(idea_mod.list) == "function" then
    local ok, res = pcall(idea_mod.list, st, fid)
    if ok and type(res) == "table" then idea_list = res end
  elseif st and type(st.ideas) == "table" and type(st.ideas[fid]) == "table" then
    idea_list = st.ideas[fid]
  elseif fac and type(fac.ideas) == "table" then
    idea_list = fac.ideas
  end
  if #idea_list == 0 then
    idea_list = {
      { name = "둔전 제법", effect = "식량+10%", unlocked = true },
      { name = "군기 정비", effect = "전투+5%", unlocked = (stab >= 60) },
      { name = "역참 확충", effect = "수입+8%", unlocked = false },
    }
  end
  local ni = #idea_list
  local isel = (ni > 0) and (((math.floor(tonumber(ctx and ctx.idea_idx) or 1) - 1) % ni) + 1) or 1
  local start_i = (isel > 3) and math.min(ni - 2, isel - 1) or 1
  if start_i < 1 then start_i = 1 end
  local iy = ry + 194
  for i = start_i, math.min(ni, start_i + 2) do
    local id_it = idea_list[i]
    if type(id_it) == "table" then
      local is_open = (id_it.unlocked == true or id_it.active == true)
      local is_cur_idea = (sec == "ideas" and i == isel)
      local hov_idea = (p_mmx >= rx + 6 and p_mmx < rx + rw - 6 and p_mmy >= iy - 1 and p_mmy < iy + 16)
      if is_cur_idea or hov_idea then
        g.fill(rx + 6, iy - 1, rw - 12, 17, COL_PANEL_ALT)
        g.rect(rx + 6, iy - 1, rw - 12, 17, COL_GOLD)
      end
      local badge = is_open and "[개방]" or (id_it.cost and string.format("금%d", math.floor(id_it.cost)) or "[미개]")
      local tcol = (is_cur_idea or hov_idea) and COL_GOLD or (is_open and COL_GREEN or COL_MUTED)
      g.text(rx + 12, iy, u8sub(id_it.name or id_it.id or "?", 6), tcol)
      g.text(rx + 108, iy, u8sub(id_it.effect or id_it.desc or "-", 8), is_open and COL_TEXT or COL_MUTED)
      g.text(rx + rw - 54, iy, u8sub(badge, 6), is_open and COL_GREEN or COL_PLAYER)
      iy = iy + 18
    end
  end

  -- Market prices snapshot
  g.line(rx + 8, ry + 250, rx + rw - 8, ry + 250, COL_BORDER)
  g.text(rx + 12, ry + 256, "시장 시세", COL_GOLD)
  local prices = st and st.market_prices
  local py = ry + 274
  if type(prices) == "table" then
    local g1 = { "rice", "salt", "silk" }
    local g2 = { "iron", "horse" }
    local function fmt_pair(list)
      local parts = {}
      for _, gid in ipairs(list) do
        local gname = (goods_data and goods_data.GOODS and goods_data.GOODS[gid] and goods_data.GOODS[gid].name) or gid
        parts[#parts + 1] = string.format("%s:%d", u8sub(gname, 2), math.floor(prices[gid] or 0))
      end
      return table.concat(parts, "  ")
    end
    g.text(rx + 12, py, fmt_pair(g1), COL_TEXT)
    g.text(rx + 12, py + 18, fmt_pair(g2), COL_TEXT)
  else
    g.text(rx + 12, py, "시세 정보 없음", COL_MUTED)
  end

  -- Footer bar
  g.fill(0, 420, M.W, 60, COL_PANEL)
  g.line(0, 420, M.W - 1, 420, COL_BORDER)
  if ctx and ctx.msg and ctx.msg ~= "" then
    local mc = (ctx.msg_kind == "err") and COL_ENEMY or ((ctx.msg_kind == "ok") and COL_GREEN or COL_TEXT)
    g.text(14, 428, u8sub(ctx.msg, 44), mc)
  end
  g.text(14, 452, "[Tab]영역 [↑↓]선택 [Enter]실행 [C]칭제 [Esc]지도", COL_MUTED)
  -- S32: Optional trade / policy event scene illustration overlay (silent fallback if absent)
  local tp_ev = ctx and ((type(ctx.trade_event) == "table" and ctx.trade_event)
    or (type(ctx.policy_event) == "table" and ctx.policy_event) or nil)
  if tp_ev then
    draw_scene_event_overlay(self, g, ctx, tp_ev, "교역·외교")
  end
end

-- P18: Chronicle / Event Log Viewer screen (640x480)
local function draw_log_view(self, g, ctx, _cur)
  g.clear(COL_BG)
  draw_hud(g, self.engine, ctx)

  local st = ctx and ctx.st
  local tab = math.floor(tonumber(ctx and ctx.log_tab) or 1)
  if tab < 1 or tab > 4 then tab = 1 end
  local scroll = math.max(0, math.floor(tonumber(ctx and ctx.log_scroll) or 0))

  -- Top header & filter tabs
  local hx, hy, hw, hh = 12, 36, 616, 30
  g.fill(hx, hy, hw, hh, COL_PANEL)
  g.rect(hx, hy, hw, hh, COL_GOLD)
  g.text(hx + 10, hy + 7, "연대기 / 기록", COL_GOLD)

  local mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local mmy = tonumber(ctx and ctx.mouse_y) or -9999
  local tab_labels = { "전체", "조우", "기질", "기록" }
  local tx = hx + 150
  for i, lbl in ipairs(tab_labels) do
    local is_act = (i == tab)
    local tw = 56
    local hov = (mmx >= tx and mmx < tx + tw and mmy >= hy + 4 and mmy <= hy + 26)
    g.fill(tx, hy + 4, tw, 22, (is_act or hov) and (COL_HILITE or COL_PANEL_ALT) or COL_BTN_BG)
    g.rect(tx, hy + 4, tw, 22, (is_act or hov) and COL_GOLD or COL_BORDER)
    g.text(tx + 12, hy + 7, lbl, (is_act or hov) and COL_GOLD or COL_MUTED)
    tx = tx + tw + 6
  end
  local hov_close = (mmx >= hx + 448 and mmx < hx + hw - 8 and mmy >= hy + 4 and mmy <= hy + 26)
  g.fill(hx + 448, hy + 4, hw - 456, 22, hov_close and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(hx + 448, hy + 4, hw - 456, 22, hov_close and COL_GOLD or COL_BORDER)
  g.text(hx + 458, hy + 7, "[L/Esc] 지도", hov_close and COL_GOLD or COL_MUTED)

  -- Collect reverse-chronological entries for selected tab
  local entries = {}
  if st then
    if (tab == 1 or tab == 2) and type(st.encounter_log) == "table" then
      for i = #st.encounter_log, 1, -1 do
        local ev = st.encounter_log[i]
        if type(ev) == "table" then
          local txt = string.format("[%d.%02d] %s (%s×%s)",
            ev.year or 0, ev.month or 0, tostring(ev.title or "조우"),
            tostring(ev.actor_name or "?"), tostring(ev.peer_name or "?"))
          entries[#entries + 1] = { tag = "[조우]", color = "#ffd400", text = txt }
        end
      end
    end
    if (tab == 1 or tab == 3) and type(st.emergent_log) == "table" then
      for i = #st.emergent_log, 1, -1 do
        local ev = st.emergent_log[i]
        if type(ev) == "table" and ev.line then
          local txt = string.format("[%d.%02d] %s: %s",
            ev.year or 0, ev.month or 0, tostring(ev.general_name or "?"), tostring(ev.line))
          entries[#entries + 1] = { tag = "[기질]", color = "#56d364", text = txt }
        end
      end
    end
    if (tab == 1 or tab == 4) and type(st.logs) == "table" then
      for i = #st.logs, 1, -1 do
        local ln = st.logs[i]
        if type(ln) == "string" and ln ~= "" then
          local tag, tcol = "[기록]", COL_TEXT
          if ln:find("[혼인]", 1, true) then tag, tcol = "[혼인]", COL_GOLD
          elseif ln:find("[서사]", 1, true) then tag, tcol = "[서사]", COL_PLAYER
          elseif ln:find("[찬탈]", 1, true) then tag, tcol = "[찬탈]", COL_ENEMY
          elseif ln:find("[내전종결]", 1, true) or ln:find("[평정]", 1, true) then tag, tcol = "[평정]", COL_GREEN
          elseif ln:find("[포상]", 1, true) then tag, tcol = "[포상]", COL_GREEN
          elseif ln:find("[외교]", 1, true) then tag, tcol = "[외교]", COL_GOLD end
          entries[#entries + 1] = { tag = tag, color = tcol, text = ln }
        end
      end
    end
  end

  -- Main log panel
  local lx, ly, lw, lh = 12, 72, 616, 344
  g.fill(lx, ly, lw, lh, COL_PANEL)
  g.rect(lx, ly, lw, lh, COL_BORDER)

  local total = #entries
  local per_page = 15
  local max_scroll = math.max(0, total - per_page)
  if scroll > max_scroll then scroll = max_scroll end

  if total == 0 then
    g.text(lx + 18, ly + 24, "기록된 항목이 없습니다.", COL_MUTED)
  else
    local y = ly + 10
    for i = scroll + 1, math.min(total, scroll + per_page) do
      local e = entries[i]
      local hov = (mmx >= lx + 6 and mmx < lx + lw - 6 and mmy >= y - 1 and mmy < y + 19)
      if hov then
        g.fill(lx + 6, y - 1, lw - 12, 20, COL_HILITE or COL_BORDER)
        g.rect(lx + 6, y - 1, lw - 12, 20, COL_GOLD)
      elseif i % 2 == 1 then
        g.fill(lx + 6, y - 1, lw - 12, 20, COL_PANEL_ALT)
      end
      g.text(lx + 12, y, e.tag, e.color)
      g.text(lx + 68, y, u8sub(e.text, 44), COL_TEXT)
      y = y + 22
    end
  end

  -- Footer
  g.fill(0, 422, M.W, 58, COL_PANEL)
  g.line(0, 422, M.W - 1, 422, COL_BORDER)
  g.text(14, 430, string.format("항목 %d건   위치 %d/%d", total, total > 0 and (scroll + 1) or 0, total), COL_MUTED)
  local stats = (st and type(st.stats) == "table") and st.stats or {}
  local n_bat = math.max(0, math.floor(tonumber(stats.battles) or 0))
  local n_cap = math.max(0, math.floor(tonumber(stats.captures) or 0))
  local n_pcap = math.max(0, math.floor(tonumber(stats.player_captures) or 0))
  g.text(320, 430, u8sub(string.format("전투 %d · 점령 %d (아군 %d)", n_bat, n_cap, n_pcap), 32), COL_PLAYER)
  g.text(14, 452, "[Tab/←/→] 분류   [↑/↓] 스크롤   [Esc/L] 지도", COL_MUTED)
end

-- P21: In-Game Help / Keybindings Overlay (640x480)
local function draw_help_view(self, g, ctx, _cur)
  g.clear(COL_BG)
  draw_hud(g, self.engine, ctx)

  -- Top header bar
  local hx, hy, hw, hh = 12, 36, 616, 28
  g.fill(hx, hy, hw, hh, COL_PANEL)
  g.rect(hx, hy, hw, hh, COL_GOLD)
  g.text(hx + 10, hy + 6, "도움말 / 조작 안내", COL_GOLD)
  local h_mmx = tonumber(ctx and ctx.mouse_x) or -9999
  local h_mmy = tonumber(ctx and ctx.mouse_y) or -9999
  local hov_hclose = (h_mmx >= hx + 430 and h_mmx < hx + hw - 6 and h_mmy >= hy + 3 and h_mmy <= hy + 25)
  g.fill(hx + 430, hy + 3, hw - 436, 22, hov_hclose and (COL_HILITE or COL_BORDER) or COL_PANEL_ALT)
  g.rect(hx + 430, hy + 3, hw - 436, 22, hov_hclose and COL_GOLD or COL_BORDER)
  g.text(hx + 440, hy + 6, "[Esc / H / ?] 지도", hov_hclose and COL_GOLD or COL_MUTED)

  -- Left column: keybindings reference
  local lx, ly, lw, lh = 12, 70, 304, 344
  g.fill(lx, ly, lw, lh, COL_PANEL)
  g.rect(lx, ly, lw, lh, COL_BORDER)
  g.text(lx + 12, ly + 10, "조작키 안내", COL_GOLD)
  g.line(lx + 8, ly + 32, lx + lw - 8, ly + 32, COL_BORDER)

  local keys = {
    { "←/→/Tab", "도시 / 항목 이동" },
    { "F1..F5/m","지도 모드 전환" },
    { "U / u",   "행동 허브 (5탭)" },
    { "T / t",   "가문·혼인·야심·서사" },
    { "Enter/i", "장수일람 · 임무 배정" },
    { "C / F",   "상세카드 · 포상 200G" },
    { "W",       "유휴 장수 자동 배정" },
    { "V / v",   "전쟁 · 강화 협상" },
    { "Y / y",   "외교 · 반포위망" },
    { "E / e",   "조정 파벌 · 특권" },
    { "K / k",   "미션 · 국가 결정" },
    { "Z / z",   "제도 · 기술 전파" },
    { "P / p",   "국가 정책 · 아이디어" },
    { "R / B",   "관계망 / 인물 열전" },
    { "Space/n", "턴 종료 (확인 후)" },
    { "Ctrl+0/2/3","창 1x/2x/3x 배율" },
  }
  local ky = ly + 42
  for _, row in ipairs(keys) do
    g.text(lx + 12, ky, row[1], COL_PLAYER)
    g.text(lx + 92, ky, u8sub(row[2], 14), COL_TEXT)
    ky = ky + 19
  end

  -- Right column: core game systems guide
  local rx, ry, rw, rh = 324, 70, 304, 344
  g.fill(rx, ry, rw, rh, COL_PANEL)
  g.rect(rx, ry, rw, rh, COL_BORDER)
  g.text(rx + 12, ry + 10, "핵심 시스템 안내", COL_GOLD)
  g.line(rx + 8, ry + 32, rx + rw - 8, ry + 32, COL_BORDER)

  local sections = {
    { "6축 기질 (고정·읽기 전용)", COL_GOLD,
      "사교·대담·냉철·원칙·지배욕·의심",
      "게임 중 변하지 않으며 행동과 대사 결정" },
    { "전술 전투 / 칭제·정통성", "#7dd3fc",
      "[1..5] 전술 부대 직접 선택 · [Enter] 직접 지휘",
      "[A] 자동 결전 · 칭제/정통성은 [P] 정책에서 확인" },
    { "조우 / 음모 (CK)", "#ffd400",
      "같은 도시 장수 간 설전·대련·탄핵 발생",
      "야심·의심·원한 높으면 반란·모반 주의" },
    { "정책 / 안정도 (EU4)", COL_GREEN,
      "세력 정책 채택과 일회성 디시전 발동",
      "안정도가 세수·민심·반란 위험에 영향" },
    { "지방 경제 (Victoria)", "#58a6ff",
      "도로·시장·수리·학당 인프라와 세율 조절",
      "지역 특산품과 계절 시세로 교역 수익" },
    { "가문 / 혼인 / 계승 (CK)", COL_TEXT,
      "[T] 후계·명분·혼인 동맹·연쇄 서사 관리",
      "군주 퇴장 시 혈연·명분 기반 후계 선출" },
  }
  local sy = ry + 38
  for _, sec in ipairs(sections) do
    g.text(rx + 12, sy, u8sub(sec[1], 18), sec[2])
    g.text(rx + 12, sy + 15, u8sub(sec[3], 22), COL_TEXT)
    g.text(rx + 12, sy + 30, u8sub(sec[4], 22), COL_MUTED)
    sy = sy + 49
  end

  -- Footer
  g.fill(0, 422, M.W, 58, COL_PANEL)
  g.line(0, 422, M.W - 1, 422, COL_BORDER)
  g.text(14, 434, "ROTTK-1 — 기질은 불변(읽기 전용), 창발성은 행동과 대사에서 피어납니다.", COL_TEXT)
  g.text(14, 456, "[Esc / H / ? / Enter / Space] 지도로 복귀", COL_MUTED)
end

function M:render(ctx)
  local g = self.game
  if not g then return end
  ctx = ctx or { mode = "start" }

  if not self.assets_initialized then
    self:init_assets()
  end

  local mode = ctx.mode or "map"

  -- S7: Free lazy gallery PNG cache whenever gallery is not open
  if mode ~= "gallery" and self.gallery_cache and next(self.gallery_cache) ~= nil then
    self:clear_gallery_cache()
  end

  if mode == "start" then
    draw_start(g, ctx, self.engine, self.version)
    g.clip()
    if type(g.blend) == "function" then g.blend("alpha") end
    if type(g.alpha) == "function" then g.alpha(1.0) end
    g.present()
    return
  end

  if mode == "gallery" then
    self:render_gallery(g, ctx)
    g.clip()
    if type(g.blend) == "function" then g.blend("alpha") end
    if type(g.alpha) == "function" then g.alpha(1.0) end
    g.present()
    return
  end

  if mode == "load" then
    draw_load_screen(g, ctx)
    g.clip()
    if type(g.blend) == "function" then g.blend("alpha") end
    if type(g.alpha) == "function" then g.alpha(1.0) end
    g.present()
    return
  end

  if mode == "battle" then
    draw_battle_view(g, ctx, self.engine, self)
    g.clip()
    if type(g.blend) == "function" then g.blend("alpha") end
    if type(g.alpha) == "function" then g.alpha(1.0) end
    g.present()
    return
  end

  if mode == "relations" then
    local cur = selected_city(self.engine, ctx)
    draw_relations_view(self, g, ctx, cur)
    g.clip()
    if type(g.blend) == "function" then g.blend("alpha") end
    if type(g.alpha) == "function" then g.alpha(1.0) end
    g.present()
    return
  end

  if mode == "bio" then
    local cur = selected_city(self.engine, ctx)
    draw_bio_view(self, g, ctx, cur)
    -- S34: Optional historical event scene illustration overlay on officer bio screen
    local off_ev = ctx and ((type(ctx.bio_event) == "table" and ctx.bio_event)
      or (type(ctx.officer_event) == "table" and ctx.officer_event) or nil)
    if off_ev then
      draw_scene_event_overlay(self, g, ctx, off_ev, "인물 일화")
    end
    g.clip()
    if type(g.blend) == "function" then g.blend("alpha") end
    if type(g.alpha) == "function" then g.alpha(1.0) end
    g.present()
    return
  end

  if mode == "policy" then
    local cur = selected_city(self.engine, ctx)
    draw_policy_view(self, g, ctx, cur)
    g.clip()
    if type(g.blend) == "function" then g.blend("alpha") end
    if type(g.alpha) == "function" then g.alpha(1.0) end
    g.present()
    return
  end

  if mode == "log" then
    local cur = selected_city(self.engine, ctx)
    draw_log_view(self, g, ctx, cur)
    g.clip()
    if type(g.blend) == "function" then g.blend("alpha") end
    if type(g.alpha) == "function" then g.alpha(1.0) end
    g.present()
    return
  end

  if mode == "help" then
    local cur = selected_city(self.engine, ctx)
    draw_help_view(self, g, ctx, cur)
    g.clip()
    if type(g.blend) == "function" then g.blend("alpha") end
    if type(g.alpha) == "function" then g.alpha(1.0) end
    g.present()
    return
  end

  if mode == "dialogue" and not ctx.st then
    g.clear(COL_BG)
    self:render_dialogue(g, ctx)
    g.clip()
    if type(g.blend) == "function" then g.blend("alpha") end
    if type(g.alpha) == "function" then g.alpha(1.0) end
    g.present()
    return
  end

  -- Map-backed screens: map, attack_select, detail, help, gameover, dialogue
  g.clear(COL_BG)
  draw_hud(g, self.engine, ctx)

  local cur = selected_city(self.engine, ctx)
  local targets_map, active_target = nil, nil
  if mode == "attack_select" and cur then
    local tlist = attack_targets(self.engine, ctx, cur)
    if #tlist > 0 then
      targets_map = {}
      for _, t in ipairs(tlist) do
        targets_map[t.id] = true
      end
      local tidx = math.floor(tonumber(ctx.target_idx) or 1)
      if tidx < 1 then tidx = 1 elseif tidx > #tlist then tidx = #tlist end
      active_target = tlist[tidx]
    end
  end

  draw_map_view(self, g, ctx, cur, targets_map, active_target)
  draw_info_panel(self, g, ctx, cur)

  local hint = nil
  if mode == "attack_select" and active_target then
    local f = get_faction(ctx.st, active_target.faction_id)
    hint = string.format("목표: %s (%s) 병:%d | [Enter] 직접 지휘  [A] 자동 결전  [ESC] 취소",
      u8sub(active_target.name or "?", 6),
      u8sub(f and f.name or "적", 4),
      active_target.troops or 0)
    -- Highlight bar on top of map bottom edge
    g.fill(M.MAP_RECT.x + 1, M.MAP_RECT.y + M.MAP_RECT.h - 24, M.MAP_RECT.w - 2, 23, COL_WARN_BG)
    g.rect(M.MAP_RECT.x + 1, M.MAP_RECT.y + M.MAP_RECT.h - 24, M.MAP_RECT.w - 2, 23, COL_ENEMY)
    g.text(M.MAP_RECT.x + 10, M.MAP_RECT.y + M.MAP_RECT.h - 21,
      string.format("출진 대상: %s  (병력 %d)", u8sub(active_target.name or "?", 6), active_target.troops or 0),
      COL_ENEMY)
    -- S45: Optional pre-battle historical scene illustration overlay (silent fallback if absent)
    local pb_ev = (ctx and type(ctx.prebattle_event) == "table" and ctx.prebattle_event)
      or (ctx and type(ctx.attack_event) == "table" and ctx.attack_event)
      or (active_target.scene_key and { scene_key = active_target.scene_key, title = active_target.name })
      or nil
    if not pb_ev and cur and ctx and ctx.st then
      local af = get_faction(ctx.st, cur.faction_id)
      local df = f
      local aname = af and (af.ruler_name or af.leader_name or af.name)
      local dname = df and (df.ruler_name or df.leader_name or df.name)
      if aname and dname and aname ~= dname then
        local ok_el, el = pcall(require, "data.encounter_lines")
        local ok_sa, sa = pcall(require, "data.scene_art")
        if ok_el and type(el.pair_key) == "function" and ok_sa and type(sa.lookup) == "function" then
          local pk = el.pair_key(aname, dname)
          local sk = sa.lookup(nil, pk)
          if sk then
            pb_ev = { pair_key = pk, scene_key = sk, title = active_target.name }
          end
        end
      end
    end
    if pb_ev then
      draw_scene_event_overlay(self, g, ctx, pb_ev, "출진 전야")
    end
  end

  draw_faction_legend(g, ctx and ctx.st, ctx and ctx.map_mode or "political")
  if mode == "map" or mode == "attack_select" then
    draw_alerts_strip(self, g, ctx)
    draw_map_mode_strip(g, ctx)
    draw_side_quicklinks(self, g, ctx and ctx.st, ctx)
    draw_minimap(self, g, ctx and ctx.st, cur, ctx)
    draw_onboarding_hint(self, g, ctx)
    draw_speed_bar(g, ctx)
    draw_intro_brief(self, g, ctx)
    draw_tooltip(self, g, ctx)
  end
  draw_command_bar(g, ctx, hint)

  if mode == "detail" then
    draw_detail_modal(self, g, ctx, cur)
    -- S34: Optional historical event scene illustration overlay on city/officer detail modal
    local det_ev = ctx and ((type(ctx.detail_event) == "table" and ctx.detail_event)
      or (type(ctx.officer_event) == "table" and ctx.officer_event) or nil)
    if det_ev then
      draw_scene_event_overlay(self, g, ctx, det_ev, "인사 회고")
    end
  elseif mode == "officer_card" then
    draw_officer_card_modal(self, g, ctx)
  elseif mode == "notif_feed" then
    draw_notif_feed_modal(g, ctx)
  elseif mode == "settings" then
    draw_settings_modal(g, ctx)
  elseif mode == "family_screen" then
    draw_family_screen_modal(self, g, ctx)
  elseif mode == "inst_screen" then
    draw_inst_screen_modal(self, g, ctx)
  elseif mode == "missions_screen" then
    draw_missions_screen_modal(self, g, ctx)
  elseif mode == "estates_screen" then
    draw_estates_screen_modal(self, g, ctx)
  elseif mode == "diplo_screen" then
    draw_diplo_screen_modal(self, g, ctx)
  elseif mode == "war_screen" then
    draw_war_screen_modal(self, g, ctx)
  elseif mode == "war_anim" then
    draw_war_anim_overlay(self, g, ctx)
  elseif mode == "hub" then
    draw_hub_modal(self, g, ctx, cur)
  elseif mode == "annual" then
    draw_annual_modal(g, ctx)
  elseif mode == "briefing" then
    draw_briefing_modal(self, g, ctx)
  elseif mode == "end_confirm" then
    draw_end_confirm_modal(self, g, ctx)
  elseif mode == "help" then
    draw_help_modal(g)
  elseif mode == "gameover" then
    draw_gameover_modal(g, ctx)
  elseif mode == "dialogue" then
    self:render_dialogue(g, ctx)
  end

  g.clip()
  if type(g.blend) == "function" then g.blend("alpha") end
  if type(g.alpha) == "function" then g.alpha(1.0) end
  g.present()
end

-- S13: Dedicated big-screen event stage (512x288 2x illustration, title bar, bottom dialogue panel, hints)
function M:render_event_stage(g, ctx, scene_handle, scene_key, dlg, active_name, line_text, idx, lines, is_novel)
  g.fill(0, 0, M.W, M.H, "#05070b")

  -- Top scene title bar
  g.fill(0, 0, M.W, 30, COL_PANEL)
  g.line(0, 30, M.W, 30, is_novel and COL_PLAYER or COL_GOLD)
  local title_x = 18
  if is_novel then
    g.fill(14, 6, 98, 18, "#3d2f12")
    g.rect(14, 6, 98, 18, COL_PLAYER)
    g.text(20, 7, "[역사 이벤트]", COL_PLAYER)
    title_x = 122
  end
  local stage_title = nil
  local ok_sa_t, sa_t = pcall(require, "data.scene_art")
  if ok_sa_t and type(sa_t) == "table" and type(sa_t.TITLES) == "table" then
    stage_title = sa_t.TITLES[scene_key]
  end
  stage_title = stage_title or (dlg and dlg.title) or tostring(scene_key or "이벤트")
  g.text(title_x, 8, u8sub(stage_title, 28), is_novel and COL_PLAYER or COL_GOLD)
  local yr = (dlg and dlg.year) or (ctx and ctx.st and ctx.st.year)
  if yr then
    g.text(M.W - 84, 8, tostring(yr) .. "년", COL_MUTED)
  end

  -- Centered 2x illustration (512x288)
  local sw, sh = 512, 288
  local sx = math.floor((M.W - sw) / 2)
  local sy = 40
  g.fill(sx - 2, sy - 2, sw + 4, sh + 4, COL_BG)
  g.rect(sx - 2, sy - 2, sw + 4, sh + 4, is_novel and COL_PLAYER or COL_GOLD)
  g.rect(sx - 1, sy - 1, sw + 2, sh + 2, is_novel and COL_GOLD or COL_BORDER)
  if scene_handle and type(g.sprite) == "function" then
    local ok = pcall(g.sprite, scene_handle, sx, sy, { scale = 2 })
    if not ok then
      pcall(g.sprite, scene_handle, sx, sy)
    end
  end

  -- Bottom dialogue panel
  local bx, by, bw, bh = 24, 340, 592, 114
  g.fill(bx, by, bw, bh, COL_PANEL_ALT)
  g.rect(bx, by, bw, bh, is_novel and COL_PLAYER or COL_GOLD)
  g.rect(bx + 2, by + 2, bw - 4, bh - 4, is_novel and COL_GOLD or COL_BORDER)

  g.text(bx + 14, by + 8, u8sub(active_name or "화자", 12), COL_GOLD)
  lines = lines or {}
  idx = idx or 1
  if #lines > 1 then
    g.text(bx + bw - 56, by + 8, string.format("%d/%d", idx, #lines), COL_MUTED)
  end
  g.line(bx + 10, by + 26, bx + bw - 10, by + 26, COL_BORDER)

  local has_choices = (type(dlg) == "table" and type(dlg.choices) == "table" and #dlg.choices > 0 and idx >= math.max(1, #lines))
  local wrapped = wrap_u8(line_text or "", 44, has_choices and 2 or 3)
  local ty = by + 34
  for i = 1, #wrapped do
    g.text(bx + 16, ty, wrapped[i], COL_TEXT)
    ty = ty + 20
  end

  if has_choices then
    local cidx = ((math.floor(tonumber(dlg.choice_idx) or 1) - 1) % #dlg.choices) + 1
    local cy = by + 76
    for i = 1, math.min(#dlg.choices, 2) do
      local ch = dlg.choices[i]
      local clabel = type(ch) == "table" and (ch.label or ch.text or ch.id) or tostring(ch)
      local is_sel = (i == cidx)
      if is_sel then
        g.fill(bx + 14, cy - 2, bw - 28, 17, "#2a3548")
        g.rect(bx + 14, cy - 2, bw - 28, 17, is_novel and COL_PLAYER or COL_GOLD)
      end
      g.text(bx + 22, cy, string.format("[%d] %s", i, u8sub(clabel, 32)), is_sel and COL_GOLD or COL_TEXT)
      cy = cy + 18
    end
  end

  -- Bottom keyboard hints bar
  local hint = has_choices
    and "[1/2] 선택   [ESC] 건너뛰기"
    or "[Enter/Space] 다음   [ESC] 건너뛰기"
  g.text(24, 462, hint, COL_MUTED)
end

-- S7/S17: Scene Gallery ('삽화 도감') — category filter tabs, per-category counts, next-locked hint, lazy PNG loading
function M:render_gallery(g, ctx)
  g.clear(COL_BG)
  draw_hud(g, nil, ctx)

  local ok_sa, sa = pcall(require, "data.scene_art")
  local cat_id = (ctx and ctx.gallery_cat) or "all"
  local keys = {}
  if ok_sa and type(sa.list_keys_by_category) == "function" then
    keys = sa.list_keys_by_category(cat_id) or {}
  elseif ok_sa and type(sa.list_keys) == "function" then
    keys = sa.list_keys() or {}
  end
  local total = #keys
  local seen = (ctx and type(ctx.st) == "table" and type(ctx.st.seen_scenes) == "table") and ctx.st.seen_scenes
    or (ctx and type(ctx.seen_scenes) == "table" and ctx.seen_scenes or {})

  local unlocked_count = 0
  for _, k in ipairs(keys) do
    if seen[k] then unlocked_count = unlocked_count + 1 end
  end

  local cats = (ok_sa and type(sa.CATEGORIES) == "table") and sa.CATEGORIES or { { id = "all", label = "전체" } }
  local cat_stats = (ok_sa and type(sa.category_stats) == "function") and sa.category_stats(seen) or {}
  local all_stats = cat_stats.all or { unlocked = unlocked_count, total = total }
  local all_done = (all_stats.total > 0 and all_stats.unlocked >= all_stats.total)

  -- S40: Special 100/100 celebration reward screen (golden frame, count, congratulation text)
  if ctx and ctx.gallery_celebrate == true and all_done then
    g.fill(0, 0, M.W, M.H, "#07090f")
    -- Outer double golden frame
    g.fill(40, 48, 560, 384, COL_PANEL)
    g.rect(40, 48, 560, 384, COL_GOLD)
    g.rect(44, 52, 552, 376, COL_PLAYER)
    g.rect(48, 56, 544, 368, COL_GOLD)
    g.rect(52, 60, 536, 360, COL_BORDER)

    g.text(196, 86, "삽화 도감 완전 제패", COL_GOLD, { scale = 2 })
    g.line(86, 134, 554, 134, COL_GOLD)

    -- Center golden badge with 100/100 count
    g.fill(200, 156, 240, 62, COL_PANEL_ALT)
    g.rect(200, 156, 240, 62, COL_GOLD)
    g.rect(203, 159, 234, 56, COL_PLAYER)
    g.text(242, 174, string.format("%d / %d", all_stats.unlocked, all_stats.total), COL_GOLD, { scale = 2 })

    -- Congratulation text
    g.text(132, 246, "축하합니다! 모든 삽화를 감상했습니다.", COL_TEXT)
    g.text(112, 274, "삼국지 영웅들의 백 가지 명장면이 도감에 새겨졌습니다.", COL_PLAYER)
    g.text(138, 304, "소설 204 · 조우 100 · 내정 36 · 창발 30 완전 정복", COL_MUTED)
    g.line(86, 344, 554, 344, COL_BORDER)
    g.text(204, 368, "[Enter / ESC / 클릭] 도감으로 복귀", COL_GOLD)
    return
  end

  -- Outer frame
  g.fill(16, 40, 608, 408, COL_PANEL)
  g.rect(16, 40, 608, 408, COL_GOLD)
  g.rect(20, 44, 600, 400, COL_BORDER)

  -- Header
  g.text(32, 50, "삽화 도감", COL_GOLD)
  g.text(124, 50, string.format("해금 %d / %d", unlocked_count, total), COL_TEXT)
  -- S56: Compact stats summary (total unlocks, % complete, categories fully unlocked)
  local full_cats, total_cats = 0, 0
  for _, cat in ipairs(cats) do
    if cat.id ~= "all" then
      total_cats = total_cats + 1
      local cs = cat_stats[cat.id]
      if cs and cs.total > 0 and cs.unlocked >= cs.total then
        full_cats = full_cats + 1
      end
    end
  end
  local pct = (all_stats.total > 0) and math.floor(all_stats.unlocked * 100 / all_stats.total + 0.5) or 0
  g.text(230, 50, string.format("총 %d/%d (%d%%) · 완료분류 %d/%d", all_stats.unlocked, all_stats.total, pct, full_cats, total_cats), COL_PLAYER)
  local page_size = (ctx and tonumber(ctx.gallery_page_size)) or 12
  local idx = (total > 0) and (((tonumber(ctx and ctx.gallery_idx) or 1) - 1) % total + 1) or 1
  local page = math.floor((idx - 1) / page_size) + 1
  local total_pages = math.max(1, math.ceil(total / page_size))
  g.text(510, 50, string.format("%d / %d쪽", page, total_pages), COL_MUTED)

  -- S17: Category tabs with per-category unlock counts
  local tx = 28
  for _, cat in ipairs(cats) do
    local is_active = (cat.id == cat_id)
    local st_info = cat_stats[cat.id] or { unlocked = 0, total = 0 }
    local lbl = string.format("%s %d/%d", cat.label, st_info.unlocked, st_info.total)
    local tw = 114
    g.fill(tx, 68, tw, 18, is_active and COL_PANEL_ALT or COL_BG)
    g.rect(tx, 68, tw, 18, is_active and COL_GOLD or COL_BORDER)
    g.text(tx + 6, 70, lbl, is_active and COL_GOLD or COL_MUTED)
    tx = tx + tw + 4
  end
  g.line(28, 88, 612, 88, COL_BORDER)

  -- Left column: paginated list of scene keys
  local first = (page - 1) * page_size + 1
  local last = math.min(total, first + page_size - 1)
  local ly = 96
  for i = first, last do
    local skey = keys[i]
    local is_sel = (i == idx)
    local is_unlocked = (seen[skey] == true)
    local meta = (ok_sa and type(sa.meta) == "function") and sa.meta(skey) or { key = skey, title = skey, hint = "" }
    if is_sel then
      g.fill(28, ly - 1, 300, 20, COL_PANEL_ALT)
      g.rect(28, ly - 1, 300, 20, COL_GOLD)
    end
    local mark = is_unlocked and "★ " or "· "
    local label = is_unlocked and u8sub(meta.title or skey, 12) or "???"
    local num = string.format("%03d ", i)
    g.text(34, ly + 2, num .. mark .. label, is_sel and COL_GOLD or (is_unlocked and COL_TEXT or COL_MUTED))
    ly = ly + 23
  end

  -- Right column: preview card (256x144 illustration or dark silhouette + hint)
  local px, py, pw, ph = 348, 92, 256, 144
  local cur_key = keys[idx]
  local cur_unlocked = cur_key and (seen[cur_key] == true) or false
  local cur_meta = (cur_key and ok_sa and type(sa.meta) == "function") and sa.meta(cur_key)
    or { key = cur_key or "", title = cur_key or "없음", hint = "잠긴 삽화", summary = "" }

  local art_on = scene_art_enabled(ctx)

  -- S18/S60: Fullscreen 2x '삽화 감상' detail recall view for unlocked entries (honors scene_art toggle)
  if ctx and ctx.gallery_detail == true and cur_key and cur_unlocked then
    g.fill(0, 0, M.W, M.H, "#05070b")
    g.fill(0, 0, M.W, 30, COL_PANEL)
    g.line(0, 30, M.W, 30, COL_GOLD)
    g.fill(14, 6, 86, 18, "#3d2f12")
    g.rect(14, 6, 86, 18, COL_PLAYER)
    g.text(20, 7, "[삽화 감상]", COL_PLAYER)
    g.text(110, 8, u8sub(cur_meta.title or cur_key, 26), COL_GOLD)
    g.text(M.W - 180, 8, tostring(cur_key), COL_MUTED)

    local sw, sh = 512, 288
    local sx = math.floor((M.W - sw) / 2)
    local sy = 40
    g.fill(sx - 2, sy - 2, sw + 4, sh + 4, COL_BG)
    g.rect(sx - 2, sy - 2, sw + 4, sh + 4, COL_PLAYER)
    g.rect(sx - 1, sy - 1, sw + 2, sh + 2, COL_GOLD)

    if art_on then
      -- Keep gallery cache tiny: keep only the currently viewed illustration loaded
      if self.gallery_cache then
        for ck in pairs(self.gallery_cache) do
          if ck ~= cur_key then
            local e = self.gallery_cache[ck]
            if e and e.handle and self.game and type(self.game.free_sprite) == "function" then
              pcall(self.game.free_sprite, e.handle)
            end
            self.gallery_cache[ck] = nil
          end
        end
      end
      local handle = self:load_gallery_art(cur_key)
      if handle and type(g.sprite) == "function" then
        local ok = pcall(g.sprite, handle, sx, sy, { scale = 2 })
        if not ok then
          pcall(g.sprite, handle, sx, sy)
        end
      else
        g.fill(sx, sy, sw, sh, COL_PANEL_ALT)
        g.text(sx + 200, sy + 136, "삽화 불러오기 실패", COL_MUTED)
      end
    else
      g.fill(sx, sy, sw, sh, COL_BG)
      g.fill(sx + 24, sy + 24, sw - 48, sh - 48, COL_PANEL_ALT)
      g.rect(sx + 24, sy + 24, sw - 48, sh - 48, COL_BORDER)
      g.text(sx + 248, sy + 112, "?", COL_MUTED, { scale = 2 })
      g.text(sx + 184, sy + 162, "삽화 표시 꺼짐 ([V]로 켜기)", COL_MUTED)
    end

    -- S18/S23: Event title + 1-2 line Korean flavor blurb panel
    local bx, by, bw, bh = 24, 344, 592, 92
    g.fill(bx, by, bw, bh, COL_PANEL_ALT)
    g.rect(bx, by, bw, bh, COL_GOLD)
    g.text(bx + 14, by + 8, u8sub(cur_meta.title or cur_key, 24), COL_GOLD)
    if cur_meta.event_id then
      g.text(bx + bw - 220, by + 8, "사건: " .. u8sub(tostring(cur_meta.event_id), 22), COL_MUTED)
    end
    g.line(bx + 10, by + 26, bx + bw - 10, by + 26, COL_BORDER)
    local blurb_txt = cur_meta.blurb or cur_meta.summary or cur_meta.hint or ""
    local sum_lines = wrap_u8(blurb_txt, 46, 2)
    for si = 1, #sum_lines do
      g.text(bx + 14, by + 34 + (si - 1) * 20, sum_lines[si], COL_TEXT)
    end

    g.text(24, 452, "[Enter / ESC] 도감으로 복귀", COL_MUTED)
    return
  end

  g.fill(px - 4, py - 4, pw + 8, ph + 8, COL_BG)
  g.rect(px - 4, py - 4, pw + 8, ph + 8, cur_unlocked and COL_GOLD or COL_BORDER)

  if cur_key and cur_unlocked and art_on then
    -- Keep gallery cache tiny: keep only the currently selected illustration loaded
    if self.gallery_cache then
      for ck in pairs(self.gallery_cache) do
        if ck ~= cur_key then
          local e = self.gallery_cache[ck]
          if e and e.handle and self.game and type(self.game.free_sprite) == "function" then
            pcall(self.game.free_sprite, e.handle)
          end
          self.gallery_cache[ck] = nil
        end
      end
    end
    local handle = self:load_gallery_art(cur_key)
    if handle and type(g.sprite) == "function" then
      pcall(g.sprite, handle, px, py)
    else
      g.fill(px, py, pw, ph, COL_PANEL_ALT)
      g.text(px + 84, py + 64, "삽화 불러오기 실패", COL_MUTED)
    end
    g.text(px, py + ph + 18, u8sub(cur_meta.title or cur_key, 18), COL_GOLD)
    g.text(px, py + ph + 40, "ID: " .. tostring(cur_key), COL_MUTED)
    if cur_meta.event_id then
      g.text(px, py + ph + 58, "사건: " .. u8sub(tostring(cur_meta.event_id), 24), COL_TEXT)
    end
  else
    -- Dark silhouette frame + hint
    g.fill(px, py, pw, ph, COL_BG)
    g.fill(px + 12, py + 12, pw - 24, ph - 24, COL_PANEL_ALT)
    g.rect(px + 12, py + 12, pw - 24, ph - 24, COL_BORDER)
    -- Simple silhouette emblem
    g.fill(px + 104, py + 36, 48, 48, COL_BG)
    g.rect(px + 104, py + 36, 48, 48, COL_BORDER)
    g.text(px + 120, py + 52, "?", COL_MUTED, { scale = 2 })
    g.text(px + 72, py + 100, cur_unlocked and "삽화 표시 꺼짐" or "미해금 삽화", COL_MUTED)
    g.text(px, py + ph + 18, "해금 힌트", COL_GOLD)
    local hlines = wrap_u8(cur_meta.hint or "연의 이벤트를 통해 해금됩니다.", 20, 3)
    for hi = 1, #hlines do
      g.text(px, py + ph + 38 + (hi - 1) * 18, hlines[hi], COL_TEXT)
    end
  end

  -- S17/S40: Next locked hint line (shows [G] celebration cue when all 100/100 are unlocked)
  local next_key = (ok_sa and type(sa.next_locked) == "function") and sa.next_locked(cat_id, seen) or nil
  if all_done then
    g.text(32, 384, "다음 미해금: 모든 삽화 해금 완료!  [G] 100/100 기념 화면", COL_GOLD)
  elseif next_key then
    local nmeta = (ok_sa and type(sa.meta) == "function") and sa.meta(next_key) or { hint = "" }
    g.text(32, 384, "다음 미해금: " .. u8sub(nmeta.hint or next_key, 42), COL_PLAYER)
  else
    g.text(32, 384, "다음 미해금: 모든 삽화 해금 완료!", COL_GOLD)
  end

  -- Footer
  g.line(28, 408, 612, 408, COL_BORDER)
  g.text(32, 416, string.format("[↑/↓]이동 [←/→]쪽 [Tab]분류 [V]삽화:%s [Enter]감상 [ESC]복귀", art_on and "ON" or "OFF"), COL_MUTED)
  if not art_on then
    g.text(32, 432, "[주의] 삽화 표시가 꺼져 있습니다 ([V]로 켜기)", COL_ENEMY)
  end
end

return M
