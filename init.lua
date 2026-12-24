-- init.lua — ROTTK-1 UI shell (Popup TUI). Rules live in engine/.
-- Loads as a pyro main-VM plugin and as a plain LuaJIT chunk for tests.

local engine
do
  local ok, mod = pcall(require, "engine")
  if ok then engine = mod end
end

local M = {}

M.COLS = 80
M.ROWS = 26
M.TICK_MS = 120

-- 64-color palette (index -> "#rrggbb"), from data/palette.lua
local function palette()
  local ok, p = pcall(require, "data.palette")
  if ok and type(p) == "table" then return p.colors or p end
  return {}
end

local COL = {
  bg = 0, ink = 1, dim = 2, gold = 3, red = 4, green = 5, blue = 6, white = 7,
  panel = 8, line = 9, sel = 10, warn = 11, city = 12, enemy = 13, neutral = 14,
}

local function tui() return pyro.tui end

-- ---------------------------------------------------------------- state

M._st = nil
M._sel = 1          -- selected city index in player's city list
M._mode = "map"     -- "map" | "city" | "help"
M._msg = ""
M._msg_kind = "info"
M._timer = nil
M._open = false

local function player_cities()
  if not M._st then return {} end
  return engine.state.faction_cities(M._st, M._st.player_faction)
end

local function cur_city()
  local list = player_cities()
  if #list == 0 then return nil end
  local i = ((M._sel - 1) % #list) + 1
  return list[i]
end

-- ---------------------------------------------------------------- drawing

local function say(msg, kind)
  M._msg = tostring(msg or "")
  M._msg_kind = kind or "info"
end

local function draw_header(t, cols)
  local st = M._st
  local pf = engine.state.get_faction(st, st.player_faction)
  local sum = engine.summary(st)
  local title = string.format(" ROTTK-1  %d년 %d월  %s", st.year, st.month, pf and pf.name or "?")
  t.fill(1, 1, cols, 1, COL.panel, COL.bg)
  t.print(1, 1, title, COL.gold, COL.panel)
  local right = string.format("도시 %d  병력 %d  금 %d  식량 %d ", sum.cities, sum.troops, sum.gold, sum.food)
  t.print(math.max(1, cols - #right + 1), 1, right, COL.dim, COL.panel)
end

local function draw_map(t, cols, rows, x0, y0, w, h)
  local st = M._st
  local px = t.px
  px.fill_rect(x0, y0, w, h, "#101820")
  px.rect(x0, y0, w, h, "#2a3a4a")
  local sel = cur_city()
  for _, c in ipairs(st.cities) do
    local cx = x0 + math.floor(c.x * (w - 8)) + 4
    local cy = y0 + math.floor(c.y * (h - 4)) + 2
    local color = "#5a6a7a"
    if c.faction_id == st.player_faction then
      color = "#ffd400"
    elseif c.faction_id then
      local f = engine.state.get_faction(st, c.faction_id)
      color = f and f.color_idx and (palette()[f.color_idx] or "#8899aa") or "#8899aa"
    end
    if sel and c.id == sel.id then
      px.fill_circle(cx, cy, 4, "#ffffff")
      px.fill_circle(cx, cy, 3, color)
    else
      px.fill_circle(cx, cy, 2, color)
    end
  end
end

local function draw_city_panel(t, cols, rows, x, y, w, h)
  local st = M._st
  local c = cur_city()
  t.fill(x, y, w, h, COL.panel, COL.bg)
  t.box(x, y, w, h, COL.line, COL.panel)
  if not c then
    t.print(x + 2, y + 2, "보유 도시가 없습니다.", COL.warn, COL.panel)
    return
  end
  t.print(x + 2, y + 1, string.format("%s (%s)", c.name, c.region or "-"), COL.gold, COL.panel)
  local f = engine.state.get_faction(st, c.faction_id)
  t.print(x + 2, y + 2, string.format("세력 %s", f and f.name or "-"), COL.dim, COL.panel)
  t.print(x + 2, y + 4, string.format("개발 %3d  상업 %3d  농업 %3d", c.dev, c.commerce, c.agri), COL.ink, COL.panel)
  t.print(x + 2, y + 5, string.format("병력 %6d  성 %3d", c.troops, c.defense), COL.ink, COL.panel)
  t.print(x + 2, y + 6, string.format("금 %6d  식량 %6d", c.gold, c.food), COL.ink, COL.panel)
  t.print(x + 2, y + 7, string.format("인구 %6d", c.pop), COL.dim, COL.panel)
  local acted = c.acted and "이번 달 행동 완료" or "행동 가능"
  t.print(x + 2, y + 8, acted, c.acted and COL.warn or COL.green, COL.panel)
  local gs = engine.state.city_generals(st, c.id, c.faction_id)
  t.print(x + 2, y + 10, string.format("장수 %d명", #gs), COL.dim, COL.panel)
  for i = 1, math.min(4, #gs) do
    local g = gs[i]
    t.print(x + 2, y + 10 + i, string.format(" %s 무%d 지%d 정%d 통%d 매%d",
      g.name, g.stats.war, g.stats.int, g.stats.pol, g.stats.ldr, g.stats.cha), COL.ink, COL.panel)
  end
end

local function draw_footer(t, cols, rows)
  local keys = " ←→ 도시  D 개발  C 상업  A 농업  R 징병  Space 턴  H 도움  Q 종료"
  t.fill(1, rows, cols, 1, COL.panel, COL.bg)
  t.print(1, rows, keys, COL.dim, COL.panel)
  if M._msg ~= "" then
    local col = (M._msg_kind == "err") and COL.red or (M._msg_kind == "ok" and COL.green or COL.gold)
    t.print(1, rows - 1, M._msg:sub(1, cols - 2), col, COL.bg)
  end
end

local function draw_help(t, cols, rows)
  local lines = {
    " ROTTK-1 — 조작",
    "",
    " ←→      도시 선택",
    " D        개발 (금 100, 정치력 비례)",
    " C        상업 투자 (금 120)",
    " A        농업 장려 (금 100)",
    " R        징병 500명 (금·식량 소모)",
    " Space    턴 종료 (월 정산 + AI 행동)",
    " Enter    도시 상세",
    " H        이 도움말",
    " Q / Esc  종료",
  }
  local w = 44
  local x = math.floor((cols - w) / 2) + 1
  local y = 4
  t.fill(x, y, w, #lines + 2, COL.panel, COL.bg)
  t.box(x, y, w, #lines + 2, COL.gold, COL.panel)
  for i, ln in ipairs(lines) do
    t.print(x + 1, y + i, ln, i == 1 and COL.gold or COL.ink, COL.panel)
  end
end

local function render()
  local t = tui()
  if not t then return end
  local cols, rows = M.COLS, M.ROWS
  t.clear(COL.bg, COL.ink)
  if not M._st then return end

  draw_header(t, cols)
  if M._mode == "help" then
    draw_map(t, cols, rows, 1, 2, cols, rows - 4)
    draw_help(t, cols, rows)
  else
    local map_w = math.floor(cols * 0.58)
    draw_map(t, cols, rows, 1, 2, map_w, rows - 4)
    draw_city_panel(t, cols, rows, map_w + 1, 2, cols - map_w, rows - 4)
  end
  draw_footer(t, cols, rows)
end

-- ---------------------------------------------------------------- actions

local function do_command(name, amount)
  local st = M._st
  if not st or st.status ~= "playing" then
    say("게임이 종료되었습니다.", "err")
    return
  end
  local c = cur_city()
  if not c then say("도시가 없습니다.", "err"); return end
  local ok, res = engine.command(st, name, c.id, nil, amount)
  if ok then
    say(res and res.msg or "명령 완료", "ok")
  else
    say(tostring(res), "err")
  end
end

local function end_turn()
  local st = M._st
  if not st then return end
  if st.status ~= "playing" then say("게임이 종료되었습니다.", "err"); return end
  local ok, res = engine.end_turn(st)
  if ok and res then
    say(string.format("%d년 %d월 시작 (AI 행동 %d건)", res.year, res.month, res.ai_actions or 0), "info")
  end
  if st.status == "victory" then say("천하 통일! 승리!", "ok")
  elseif st.status == "defeat" then say("패배...", "err") end
end

function M.on_key(ev)
  local key = ev.key or ""
  local text = ev.text or ""
  if key == "Escape" or text == "q" or text == "Q" then
    M.close()
    return
  end
  if text == "h" or text == "H" then
    M._mode = (M._mode == "help") and "map" or "help"
    render()
    return
  end
  if M._mode == "help" then
    M._mode = "map"
    render()
    return
  end
  local list = player_cities()
  if text == "d" or text == "D" then do_command("develop")
  elseif text == "c" or text == "C" then do_command("commerce")
  elseif text == "a" or text == "A" then do_command("agri")
  elseif text == "r" or text == "R" then do_command("recruit", 500)
  elseif key == "Space" or text == " " then end_turn()
  elseif key == "Left" then
    if #list > 0 then M._sel = ((M._sel - 2) % #list) + 1 end
  elseif key == "Right" then
    if #list > 0 then M._sel = (M._sel % #list) + 1 end
  end
  render()
end

function M.open(opts)
  opts = opts or {}
  if not engine then
    return nil, "engine 모듈을 불러오지 못했습니다."
  end
  M._st = engine.new({ player_faction = opts.faction or "shu", seed = opts.seed or 20261225 })
  M._sel = 1
  M._mode = "map"
  M._msg = "←→ 도시 선택, D/C/A/R 명령, Space 턴, H 도움말"
  M._msg_kind = "info"
  local t = tui()
  if not t then return M._st end
  t.open({ cols = M.COLS, rows = M.ROWS, title = "ROTTK-1", window = true }, M.on_key)
  M._open = true
  render()
  return M._st
end

function M.close()
  local t = tui()
  if t and t.close then t.close() end
  M._open = false
end

-- exposed for tests
M._render = render
M._player_cities = player_cities
M._cur_city = cur_city
M._engine = engine

return M
