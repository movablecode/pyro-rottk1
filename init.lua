-- init.lua — ROTTK-1 UI shell (Popup TUI). Rules live in engine/.
-- Loads as a pyro main-VM plugin and as a plain LuaJIT chunk for tests.

local engine
do
  local ok, mod = pcall(require, "engine")
  if ok then engine = mod end
end

local M = {}

M.COLS = 120
M.ROWS = 36
M.TICK_MS = 120

-- 64-color palette (index -> "#rrggbb"), from data/palette.lua
local function palette()
  local ok, p = pcall(require, "data.palette")
  if ok and type(p) == "table" then return p.colors or p end
  return {}
end

local COL = {
  bg = 0, ink = 7, dim = 8, gold = 14, red = 12, green = 10, blue = 11, white = 15,
  panel = 1, line = 3, sel = 3, warn = 6, city = 14, enemy = 12, neutral = 8,
  info = 11,
}


-- UTF-8 safe truncate: take up to n bytes, dropping a trailing partial char
local function u8sub(sv, n)
  sv = tostring(sv or "")
  if #sv <= n then return sv end
  local cut = n
  -- back up while the next byte is a continuation (10xxxxxx)
  while cut > 0 do
    local b = sv:byte(cut + 1)
    if b and b >= 128 and b <= 191 then cut = cut - 1 else break end
  end
  return sv:sub(1, cut)
end

local function tui() return pyro.tui end

-- ---------------------------------------------------------------- state

M._st = nil
M._sel = 1          -- selected city index in player's city list
M._mode = "map"     -- "start" | "map" | "city" | "help" | "battle" | "detail"
M._start_faction = 1
M._start_diff = "normal"
M._start_scenario = "early"
M._battle = nil
M._cur = 1          -- selected unit index within the current side's units
M._battle_target = nil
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
  if M._sel > #list then M._sel = #list end
  if M._sel < 1 then M._sel = 1 end
  return list[M._sel]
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
  local season = ({ [1] = "봄", [2] = "봄", [3] = "봄", [4] = "여름", [5] = "여름", [6] = "여름",
    [7] = "가을", [8] = "가을", [9] = "가을", [10] = "겨울", [11] = "겨울", [12] = "겨울" })[st.month] or ""
  local total = #st.cities
  local pct = total > 0 and math.floor(#engine.state.faction_cities(st, st.player_faction) * 100 / total) or 0
  local title = string.format(" ROTTK-1  %d년 %d월 %s  %s  통일 %d%%", st.year, st.month, season, pf and pf.name or "?", pct)
  t.fill(1, 1, cols, 1, " ", COL.ink, COL.panel)
  t.print(1, 1, title, COL.gold, COL.panel)
  if M._mode ~= "start" and M._mode ~= "battle" then
    local n = math.floor(pct / 5)
    t.print(2, 2, string.format("[%s%s] %d/%d 도시", string.rep("#", n), string.rep(".", 20 - n),
      #engine.state.faction_cities(st, st.player_faction), total), COL.ink, COL.bg)
  end
  local right = string.format("도시 %d  병력 %d  금 %d  식량 %d ", sum.cities, sum.troops, sum.gold, sum.food)
  t.print(math.max(1, cols - #right + 1), 1, right, COL.ink, COL.panel)
end

local function cell_px(px, cols, rows)
  if px and px.size then
    local tw, th = px.size()
    if tw and th and tw > 0 and th > 0 then
      return tw / cols, th / rows
    end
  end
  return 8.4, 20.0
end

local function city_xy(c, px0, py0, pw, ph)
  return px0 + math.floor(c.x * (pw - 24)) + 12, py0 + math.floor(c.y * (ph - 24)) + 12
end

local function draw_map(t, cols, rows, x0, y0, w, h)
  local st = M._st
  local px = t.px
  -- Map background & border on cell layer (px layer draws on top of cells)
  t.fill(x0, y0, w, h, " ", COL.ink, COL.bg)
  t.box(x0, y0, w, h, nil, COL.line, COL.bg)

  local cw, ch = cell_px(px, cols, rows)
  local px0 = (x0 - 1) * cw + 12
  local py0 = (y0 - 1) * ch + 18
  local pw = w * cw - 24
  local ph = h * ch - 52 -- leave space for bottom legend line

  local sel = cur_city()
  -- links between neighbors (drawn once per pair)
  local drawn = {}
  for _, c in ipairs(st.cities) do
    local ax, ay = city_xy(c, px0, py0, pw, ph)
    for _, nid in ipairs(c.neighbors or {}) do
      local key = (c.id < nid) and (c.id .. "|" .. nid) or (nid .. "|" .. c.id)
      if not drawn[key] then
        drawn[key] = true
        local nc = engine.state.get_city(st, nid)
        if nc then
          local bx, by = city_xy(nc, px0, py0, pw, ph)
          local hot = sel and (sel.id == c.id or sel.id == nid)
          px.line(ax, ay, bx, by, hot and "#6a8ab0" or "#2d4a63")
        end
      end
    end
  end
  -- draw cities and Korean labels in logical px coordinates
  for _, c in ipairs(st.cities) do
    local cx, cy = city_xy(c, px0, py0, pw, ph)
    local color = "#6e7681"
    if c.faction_id == st.player_faction then
      color = "#ffd400"
    elseif c.faction_id then
      local f = engine.state.get_faction(st, c.faction_id)
      color = f and f.color_idx and (palette()[f.color_idx] or "#f85149") or "#f85149"
    end
    local f = c.faction_id and engine.state.get_faction(st, c.faction_id)
    local is_cap = f and f.capital_id == c.id
    local is_sel = sel and c.id == sel.id
    if is_cap then
      px.fill_circle(cx, cy, 9, "#e5c07b")
      px.fill_circle(cx, cy, 6, color)
    end
    if is_sel then
      px.fill_circle(cx, cy, 10, "#f0f6fc")
      px.fill_circle(cx, cy, 7, color)
    elseif not is_cap then
      px.fill_circle(cx, cy, 5, color)
    end
    if px.text then
      local lx = math.max(px0 + 2, math.min(px0 + pw - 54, cx - 12))
      local ly = math.max(py0 + 2, math.min(py0 + ph - 16, cy + 8))
      px.text(lx, ly, u8sub(c.name, 12), is_sel and 13 or 11, is_sel and "#e5c07b" or "#f0f6fc")
    end
  end
  -- legend on bottom row of cell layer (no overlap with px map area)
  t.print(x0 + 2, y0 + h - 2, "● 내 도시  ", COL.gold, COL.bg)
  t.print(x0 + 13, y0 + h - 2, "● 적 도시  ", COL.red, COL.bg)
  t.print(x0 + 24, y0 + h - 2, "● 중립", COL.ink, COL.bg)
end

local function draw_city_panel(t, cols, rows, x, y, w, h)
  local st = M._st
  local c = cur_city()
  t.fill(x, y, w, h, " ", COL.ink, COL.panel)
  t.box(x, y, w, h, nil, COL.line, COL.panel)
  if not c then
    t.print(x + 2, y + 2, "보유 도시가 없습니다.", COL.warn, COL.panel)
    return
  end
  local tier = (c.dev or 0) >= 80 and "대도시" or (c.dev or 0) >= 60 and "중도시" or "소도시"
  t.print(x + 2, y + 1, string.format("%s (%s) %s", c.name, c.region or "-", tier), COL.gold, COL.panel)
  local f = engine.state.get_faction(st, c.faction_id)
  t.print(x + 2, y + 2, string.format("세력 %s", f and f.name or "-"), COL.dim, COL.panel)
  t.print(x + 2, y + 4, string.format("개발 %3d  상업 %3d  농업 %3d", c.dev, c.commerce, c.agri), COL.ink, COL.panel)
  local function bar(v) local n = math.floor((v or 0) / 10) return string.rep("=", n) .. string.rep(".", 10 - n) end
  t.print(x + 2, y + 3, string.format("발 %s 상 %s 농 %s", u8sub(bar(c.dev), 6), u8sub(bar(c.commerce), 6), u8sub(bar(c.agri), 6)), COL.dim, COL.panel)
  t.print(x + 2, y + 5, string.format("병력 %6d  성 %3d (+%d%%)", c.troops, c.defense, math.floor(c.defense * 0.55)), COL.ink, COL.panel)
  t.print(x + 2, y + 6, string.format("금 %6d  식량 %6d", c.gold, c.food), COL.ink, COL.panel)
  t.print(x + 2, y + 7, string.format("인구 %6d", c.pop), COL.dim, COL.panel)
  local acted = c.acted and "이번 달 행동 완료" or "행동 가능"
  t.print(x + 2, y + 8, acted, c.acted and COL.warn or COL.green, COL.panel)
  local unrest_col = (c.unrest or 0) >= 70 and COL.red or ((c.unrest or 0) >= 40 and COL.warn or COL.dim)
  t.print(x + 2, y + 9, string.format("세율 %d%%  식량 %s  민심 %d%s", c.tax or 20, c.food_policy or "normal", c.unrest or 0,
    (c.unrest or 0) >= 70 and " ⚠반란위험" or ""), unrest_col, COL.panel)
  local nbs = engine.state.neighbors(st, c.id)
  local nb_names = {}
  for i = 1, math.min(3, #nbs) do nb_names[#nb_names + 1] = nbs[i].name end
  t.print(x + 2, y + 10, "이웃 " .. table.concat(nb_names, ", "), COL.dim, COL.panel)
  for _, nb in ipairs(nbs) do
    if nb.faction_id and nb.faction_id ~= c.faction_id then
      local est = engine.battle.estimate(st, c.id, nb.id, math.floor(c.troops * 0.5), nil)
      t.print(x + 2, y + 15, string.format("→ %s 승산 약 %d%%", nb.name, est), COL.dim, COL.panel)
      break
    end
  end
  local gs = engine.state.city_generals(st, c.id, c.faction_id)
  t.print(x + 2, y + 11, string.format("장수 %d명", #gs), COL.dim, COL.panel)
  for i = 1, math.min(3, #gs) do
    local g = gs[i]
    t.print(x + 2, y + 11 + i, string.format(" %s 무%d 지%d 정%d 통%d 매%d",
      g.name, g.stats.war, g.stats.int, g.stats.pol, g.stats.ldr, g.stats.cha), COL.ink, COL.panel)
  end
end

local function draw_gameover(t, cols, rows)
  local st = M._st
  local w, h = 52, 10
  local x = math.floor((cols - w) / 2) + 1
  local y = math.floor((rows - h) / 2)
  t.fill(x, y, w, h, " ", COL.ink, COL.panel)
  t.box(x, y, w, h, nil, st.status == "victory" and COL.gold or COL.red, COL.panel)
  local title = st.status == "victory" and "천하 통일 — 승리!" or "패배"
  t.print(x + 2, y + 2, title, st.status == "victory" and COL.gold or COL.red, COL.panel)
  local s2 = engine.summary(st)
  t.print(x + 2, y + 4, string.format("%d년 %d월 · 도시 %d · 병력 %d", st.year, st.month, s2.cities, s2.troops), COL.ink, COL.panel)
  if st.final_score then
    t.print(x + 2, y + 5, string.format("최종 점수 %d", st.final_score), COL.gold, COL.panel)
  end
  local stt = st.stats or {}
  t.print(x + 2, y + 6, string.format("점령 %d · 전투 %d · 수성 %d", stt.captures or 0, stt.battles or 0, stt.losses or 0), COL.ink, COL.panel)
  t.print(x + 2, y + 7, "Q 종료   N 새 게임", COL.dim, COL.panel)
end

local function draw_logs(t, cols, rows)
  local st = M._st
  local logs = st.logs or {}
  local x, y = 4, 3
  t.fill(x - 1, y - 1, cols - 4, rows - 5, " ", COL.ink, COL.panel)
  t.box(x - 1, y - 1, cols - 4, rows - 5, nil, COL.gold, COL.panel)
  t.print(x + 1, y, string.format("최근 기록 — %d건", #logs), COL.gold, COL.panel)
  local start = math.max(1, #logs - (rows - 8))
  for i = start, #logs do
    t.print(x + 1, y + (i - start) + 2, u8sub(logs[i], cols - 8), COL.ink, COL.panel)
  end
  t.print(x + 1, y + (rows - 6), "아무 키나 누르면 돌아갑니다", COL.dim, COL.panel)
end

local function draw_detail(t, cols, rows)
  local st = M._st
  local c = cur_city()
  if not c then return end
  local w, h = 88, 26
  local x = math.floor((cols - w) / 2) + 1
  local y = 4
  t.fill(x, y, w, h, " ", COL.ink, COL.panel)
  t.box(x, y, w, h, nil, COL.gold, COL.panel)
  local f = engine.state.get_faction(st, c.faction_id)
  t.print(x + 2, y + 1, string.format("%s — %s", c.name, f and f.name or "-"), COL.gold, COL.panel)
  t.print(x + 2, y + 3, string.format("개발 %3d  상업 %3d  농업 %3d  성 %3d", c.dev, c.commerce, c.agri, c.defense), COL.ink, COL.panel)
  t.print(x + 2, y + 4, string.format("병력 %6d  인구 %6d", c.troops, c.pop), COL.ink, COL.panel)
  t.print(x + 2, y + 5, string.format("금 %6d  식량 %6d", c.gold, c.food), COL.ink, COL.panel)
  t.print(x + 2, y + 6, string.format("세율 %d%%  식량정책 %s  민심 %d", c.tax or 20, c.food_policy or "normal", c.unrest or 0), COL.ink, COL.panel)
  local gs = engine.state.city_generals(st, c.id, c.faction_id)
  -- M108: portrait of the first officer in the detail screen
  if #gs > 0 and t.px and t.px.image then
    local oi = ((M._detail_officer or 1) - 1) % #gs + 1
    local pxw, pxh = cell_px(t.px, cols, rows)
    t.px.image("assets/portraits/" .. gs[oi].id .. ".png", (x + w - 10) * pxw, (y + 1) * pxh, 64, 64)
  end
  t.print(x + 2, y + 8, string.format("장수 %d명", #gs), COL.gold, COL.panel)
  for i = 1, math.min(20, #gs) do
    local g = gs[i]
    local col_off = (i > 10) and 40 or 0
    local row = (i > 10) and (i - 10) or i
    t.print(x + 2 + col_off, y + 8 + row, string.format(" %s 무%2d 지%2d 정%2d 통%2d 매%2d 충%3d",
      u8sub(g.name, 12), g.stats.war, g.stats.int, g.stats.pol, g.stats.ldr, g.stats.cha, g.loyalty or 70), COL.ink, COL.panel)
  end
  local nbs = engine.state.neighbors(st, c.id)
  local nb = {}
  for i = 1, math.min(8, #nbs) do nb[#nb + 1] = nbs[i].name end
  t.print(x + 2, y + h - 2, "이웃: " .. table.concat(nb, ", "), COL.ink, COL.panel)
end

local function draw_diplomacy(t, cols, rows)
  local st = M._st
  local pf = st.player_faction
  local fs = {}
  for _, f in ipairs(st.factions) do
    if f.id ~= pf and #engine.state.faction_cities(st, f.id) > 0 then fs[#fs + 1] = f end
  end
  local x, y = math.floor((cols - 64) / 2) + 1, 5
  t.fill(x - 2, y - 2, 64, #fs + 8, " ", COL.ink, COL.panel)
  t.box(x - 2, y - 2, 64, #fs + 8, nil, COL.gold, COL.panel)
  t.print(x, y - 1, string.format("외교 현황 — %s", (engine.state.get_faction(st, pf) or {}).name or pf), COL.gold, COL.panel)
  for i, f in ipairs(fs) do
    local rel = engine.diplomacy.get_relation(st, pf, f.id)
    local stt = engine.diplomacy.allied(st, pf, f.id) and "동맹"
      or (engine.diplomacy.truced(st, pf, f.id) and "휴전" or "평화")
    local n = #engine.state.faction_cities(st, f.id)
    t.print(x, y + i, string.format("%-8s 도시 %2d  관계 %4d  %s", f.name, n, rel, stt), COL.ink, COL.panel)
  end
  t.print(x, y + #fs + 3, "아무 키나 누르면 돌아갑니다", COL.dim, COL.panel)
end

local function draw_citylist(t, cols, rows)
  local st = M._st
  local cities = engine.state.faction_cities(st, st.player_faction)
  local x, y = math.floor((cols - 80) / 2) + 1, 4
  local box_h = math.min(rows - 6, #cities + 8)
  t.fill(x - 2, y - 2, 80, box_h, " ", COL.ink, COL.panel)
  t.box(x - 2, y - 2, 80, box_h, nil, COL.gold, COL.panel)
  t.print(x, y - 1, string.format("내 도시 %d — %d년 %d월", #cities, st.year, st.month), COL.gold, COL.panel)
  for i, c in ipairs(cities) do
    local mark = (i == M._sel) and ">" or " "
    t.print(x, y + i, string.format("%s%2d %-10s 병력 %6d  성 %3d  금 %6d  식량 %6d  민심 %3d %s",
      mark, i, c.name, c.troops, c.defense, c.gold, c.food, c.unrest or 0, c.acted and "(행동완료)" or ""),
      i == M._sel and COL.white or COL.ink, COL.panel)
  end
  t.print(x, y + #cities + 2, "아무 키나 누르면 돌아갑니다", COL.dim, COL.panel)
end

local function draw_rank(t, cols, rows)
  local st = M._st
  local rowsd = {}
  for _, f in ipairs(st.factions) do
    local cs = engine.state.faction_cities(st, f.id)
    if #cs > 0 then
      local troops, gold = 0, 0
      for _, c in ipairs(cs) do troops = troops + c.troops; gold = gold + c.gold end
      rowsd[#rowsd + 1] = { name = f.name, cities = #cs, troops = troops, gold = gold, me = (f.id == st.player_faction) }
    end
  end
  table.sort(rowsd, function(a, b) return a.cities > b.cities end)
  local x, y = math.floor((cols - 68) / 2) + 1, 5
  t.fill(x - 2, y - 2, 68, #rowsd + 6, " ", COL.ink, COL.panel)
  t.box(x - 2, y - 2, 68, #rowsd + 6, nil, COL.gold, COL.panel)
  t.print(x, y - 1, string.format("세력 순위 — %d년 %d월", st.year, st.month), COL.gold, COL.panel)
  for i, r in ipairs(rowsd) do
    t.print(x, y + i, string.format("%d. %-8s 도시 %2d  병력 %7d  금 %7d", i, r.name, r.cities, r.troops, r.gold),
      r.me and COL.white or COL.ink, COL.panel)
  end
  local stt = st.stats or {}
  t.print(x, y + #rowsd + 1, string.format("내 전과: 점령 %d · 전투 %d · 수성 %d",
    stt.captures or 0, stt.battles or 0, stt.losses or 0), COL.gold, COL.panel)
  t.print(x, y + #rowsd + 3, "아무 키나 누르면 돌아갑니다", COL.dim, COL.panel)
end

local function draw_footer(t, cols, rows)
  local keys = " ←→ 도시 D/C/A/R 내정 B 출진 G 외교 E 등용 T 세율 Y 식량 U 임명 N 이동 S 저장 L 불러오기 Space 턴 H 도움 Q 종료"
  if M._st and M._st.offers and #M._st.offers > 0 then
    keys = string.format(" [제안 %d] P 수락 / X 거절   %s", #M._st.offers, keys)
  end
  t.fill(1, rows, cols, 1, " ", COL.ink, COL.panel)
  t.print(1, rows, u8sub(keys, cols - 1), COL.ink, COL.panel)
  if M._msg ~= "" then
    local col = (M._msg_kind == "err") and COL.red or (M._msg_kind == "ok" and COL.green or COL.gold)
    t.print(1, rows - 1, u8sub(M._msg, cols - 2), col, COL.bg)
  end
end

local function draw_help(t, cols, rows)
  local lines = {
    " ROTTK-1 — 조작",
    "",
    " ←→      도시 선택",
    " D        개발 (Shift+D 전체 도시)",
    " C        상업 투자 (Shift+C 전체 도시)",
    " A        농업 장려 (Shift+A 전체 도시)",
    " R        징병 500명 (Shift+R 2000명)",
    " Space    턴 종료 (월 정산 + AI 행동)",
    " W        자동 진행 (Shift+W 5턴, AI 가 내 세력 운영)",
    " G        외교 (휴전/동맹)",
    " E        인물 등용 (자유 인물)",
    " T        세율 순환 (10/20/30/40%)",
    " V        교역 (지역 특산품 판매)",
    " P        치안 강화 (금 80, 민심 하락)",
    " F        성 보수 (금 150, 방어 상승)",
    " J        선물 (인접 외국과 관계 +)",
    " Y        식량정책 순환 (normal/hoard/distribute)",
    " U        직위 임명 순환 (승상→대장군→군사)",
    " S        저장 (현재 슬롯)",
    " L        불러오기 (현재 슬롯)",
    " 0        저장 슬롯 순환 (1/2/3)",
    " N        인접 아군 도시로 장수 이동",
    " I        세력 순위 (통계)",
    " O        외교 현황 (관계·동맹)",
    " K        최근 기록 (로그)",
    " 1        내 도시 목록",
    " 9        인접 동맹 파기",
    " B        출진 50% (Shift+B 75%, 인접 적 도시 → 전투)",
    " Enter    도시 상세",
    " H        이 도움말",
    " Q / Esc  종료",
    "",
    " 전투: Tab 부대, 방향키 이동, Enter 공격, Space 턴, Z/X 자동, F 종료",
    " 외교 제안이 오면 P 수락 / X 거절, 이벤트 선택지는 1/2",
  }
  local w = 52
  local x = math.floor((cols - w) / 2) + 1
  local y = math.max(2, math.floor((rows - (#lines + 2)) / 2))
  t.fill(x, y, w, #lines + 2, " ", COL.ink, COL.panel)
  t.box(x, y, w, #lines + 2, nil, COL.gold, COL.panel)
  for i, ln in ipairs(lines) do
    t.print(x + 1, y + i, ln, i == 1 and COL.gold or COL.ink, COL.panel)
  end
end

local function side_units(b, side)
  local out = {}
  for _, u in ipairs(b.units) do
    if u.side == side and u.hp > 0 then out[#out + 1] = u end
  end
  return out
end

local function draw_battle(t, cols, rows)
  local b = M._battle
  if not b then return end
  local gx, gy, cw, ch = 2, 3, 4, 2
  local from_c = engine.state.get_city(M._st, b.from_city_id)
  local to_c = engine.state.get_city(M._st, b.to_city_id)
  t.print(2, 2, string.format("전투 %d턴 — %s 차례 (%s → %s)", b.turn,
    b.side == "attacker" and "공격측" or "수비측",
    from_c and from_c.name or "?", to_c and to_c.name or "?"), COL.gold, COL.bg)
  -- terrain tiles (semi-transparent px layer so cell unit glyphs remain legible)
  local pxw, pxh = cell_px(t.px, cols, rows)
  if t.px and t.px.fill_rect then
    local terra_col = { [1] = "#1e3a1e55", [2] = "#4a3a2055", [3] = "#14324a55" }
    for ty = 0, 7 do
      for tx = 0, 11 do
        local terr = engine.tactics.terrain_at(b, tx, ty)
        if terra_col[terr] then
          t.px.fill_rect((gx + tx * cw - 1) * pxw, (gy + ty * ch - 1) * pxh, cw * pxw, ch * pxh, terra_col[terr])
        end
      end
    end
  end
  -- grid cells
  for y = 0, 7 do
    for x = 0, 11 do
      local u = engine.tactics.unit_at(b, x, y)
      local terr = engine.tactics.terrain_at(b, x, y)
      local mark = ({ [0] = ".", [1] = "T", [2] = "^", [3] = "~" })[terr] or "."
      local ch2, col = mark, COL.dim
      if u then
        ch2 = u.type == "inf" and "I" or u.type == "cav" and "C" or u.type == "arc" and "A" or "?"
        col = u.side == "attacker" and COL.gold or COL.red
        local list = side_units(b, b.side)
        if list[M._cur] and list[M._cur].id == u.id then ch2 = "@" col = COL.white end
      else
        local list = side_units(b, b.side)
        local cu = list[M._cur]
        if cu and engine.tactics.can_move(b, cu, x, y) then
          ch2 = "+" col = COL.green
        end
      end
      t.print(gx + x * cw, gy + y * ch, ch2, col, COL.bg)
    end
  end
  -- selected unit portrait (px.image; sandboxed to the plugin dir)
  local slist = side_units(b, b.side)
  local su = slist[M._cur]
  if su and su.general_id and t.px and t.px.image then
    local path = "assets/portraits/" .. su.general_id .. ".png"
    t.px.image(path, 55 * pxw, 3 * pxh, 64, 64)
  end
  -- unit list
  local list = side_units(b, b.side)
  local ux = 68
  t.print(ux, 3, "부대", COL.gold, COL.bg)
  for i, u in ipairs(list) do
    local sel = (i == M._cur)
    local bar_n = math.max(0, math.floor((u.hp / math.max(1, u.max_hp)) * 8))
    local bar = string.rep("#", bar_n) .. string.rep("-", 8 - bar_n)
    local tname = u.type == "inf" and "보" or u.type == "cav" and "기" or "궁"
    t.print(ux, 3 + i, string.format("%s %s %-12s %s %d", sel and ">" or " ", tname, u8sub(u.name, 18), bar, u.hp), sel and COL.white or COL.ink, COL.bg)
  end
  local u = list[M._cur]
  if u then
    t.print(ux, 14, string.format("이동 %d  공격 %d  사기 %d", u.move, u.atk, u.morale or 100), COL.ink, COL.bg)
    t.print(ux, 15, string.format("위치 (%d,%d) 지형 %d", u.x, u.y, engine.tactics.terrain_at(b, u.x, u.y)), COL.ink, COL.bg)
  end
  -- log tail
  local lg = b.log[#b.log] or ""
  t.print(2, rows - 2, u8sub(lg, cols - 3), COL.info or COL.gold, COL.bg)
  t.print(2, rows - 1, "Tab 부대 방향키 이동 Enter 공격 Space 턴넘김 Z 이번측 자동 X 전체 자동 F 종료", COL.dim, COL.bg)
end

local function start_factions()
  local ok, f = pcall(require, "data.factions")
  if ok and type(f) == "table" then return f end
  return {}
end

local DIFFS = { "easy", "normal", "hard" }

local function draw_start(t, cols, rows)
  local fs = start_factions()
  local w = 54
  local x = math.floor((cols - w) / 2) + 1
  local y = math.max(3, math.floor((rows - (#fs + 9)) / 2))
  t.fill(x, y, w, #fs + 8, " ", COL.ink, COL.panel)
  t.box(x, y, w, #fs + 8, nil, COL.gold, COL.panel)
  t.print(x + 2, y + 1, "ROTTK-1 — 새 게임", COL.gold, COL.panel)
  t.print(x + 2, y + 2, "세력을 선택하세요", COL.dim, COL.panel)
  for i, f in ipairs(fs) do
    local sel = (i == M._start_faction)
    local cities = 0
    for _, c in ipairs(require("data.cities")) do
      if c.faction_id == f.id then cities = cities + 1 end
    end
    t.print(x + 2, y + 2 + i, string.format("%s %-8s 도시 %2d  특성 %s", sel and ">" or " ", f.name, cities, f.trait or "-"), sel and COL.white or COL.ink, COL.panel)
  end
  local dsel = (M._start_diff == "easy") and 1 or (M._start_diff == "normal") and 2 or 3
  local scen_name = ({ early = "190년 군웅할거", middle = "208년 적벽", late = "220년 삼국" })[M._start_scenario]
  local len_name = ({ short = "단기전 20년", normal = "표준 50년", long = "장기전 75년" })[M._start_length or "normal"]
  t.print(x + 2, y + 5 + #fs, string.format("난이도: %s (D)  시나리오: %s (S)", M._start_diff, scen_name), COL.gold, COL.panel)
  t.print(x + 2, y + 6 + #fs, string.format("게임 길이: %s (G)", len_name), COL.gold, COL.panel)
  t.print(x + 2, y + 7 + #fs, "↑↓ 세력  D 난이도  S 시나리오  G 길이  Enter 시작  Q 종료", COL.dim, COL.panel)
end

local function render()
  local t = tui()
  if not t then return end
  local cols, rows = M.COLS, M.ROWS
  t.clear(COL.ink, COL.bg)
  if M._mode == "start" then
    draw_start(t, cols, rows)
    draw_footer(t, cols, rows)
    return
  end
  if not M._st then return end

  draw_header(t, cols)
  if M._mode == "battle" then
    draw_battle(t, cols, rows)
    draw_footer(t, cols, rows)
    return
  end
  if M._mode == "rank" then
    draw_rank(t, cols, rows)
    return
  end
  if M._mode == "diplomacy" then
    draw_diplomacy(t, cols, rows)
    return
  end
  if M._mode == "detail" then
    draw_detail(t, cols, rows)
    return
  end
  if M._mode == "logs" then
    draw_logs(t, cols, rows)
    return
  end
  if M._mode == "citylist" then
    draw_citylist(t, cols, rows)
    return
  end
  if M._mode == "help" then
    draw_map(t, cols, rows, 1, 2, cols, rows - 4)
    draw_help(t, cols, rows)
  else
    local map_w = math.floor(cols * 0.70)
    draw_map(t, cols, rows, 1, 3, map_w, rows - 5)
    draw_city_panel(t, cols, rows, map_w + 1, 3, cols - map_w, rows - 5)
  end
  if M._st and M._st.event_pending then
    draw_event_modal(t, cols, rows, M._st.event_pending)
  end
  if M._st and M._st.status ~= "playing" then
    draw_gameover(t, cols, rows)
  end
  if M._st and M._st.offers and #M._st.offers > 0 then
    local o = M._st.offers[1]
    local f = engine.state.get_faction(M._st, o.from)
    t.print(2, rows - 2, string.format("[제안] %s — %s  (P 수락 / X 거절)",
      f and f.name or o.from, o.kind == "alliance" and "동맹" or "휴전"), COL.gold, COL.bg)
  end
  draw_footer(t, cols, rows)
end

local function draw_event_modal(t, cols, rows, p)
  local w = 64
  local x = math.floor((cols - w) / 2) + 1
  local y = math.floor((rows - (4 + #p.choices * 2)) / 2)
  local h = 4 + #p.choices * 2
  t.fill(x, y, w, h, " ", COL.ink, COL.panel)
  t.box(x, y, w, h, nil, COL.gold, COL.panel)
  t.print(x + 2, y + 1, "[이벤트] " .. p.title, COL.gold, COL.panel)
  t.print(x + 2, y + 2, u8sub(p.text, w - 4), COL.ink, COL.panel)
  for i, ch in ipairs(p.choices) do
    t.print(x + 2, y + 3 + i * 2, string.format("%d) %s", i, u8sub(ch.label, w - 6)), COL.white, COL.panel)
  end
  t.print(x + 2, y + h - 1, "1/2 로 선택", COL.dim, COL.panel)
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
  M._autosave = M._autosave or 0
  M._autosave = M._autosave + 1
  if M._autosave % 5 == 0 then
    local fs = pyro.fs
    if fs then
      local p = save_path and save_path() or nil
      if p then pcall(fs.write_text, p, engine.save.dumps(st)) end
    end
  end
  if ok and res then
    local list = player_cities()
    if M._sel > #list then M._sel = math.max(1, #list) end
    if res.events and #res.events > 0 then
      local ev = res.events[1]
      if ev.pending then
        say(string.format("[%s] %s — 1/2 로 선택하세요", ev.title, ev.text or ""), "info")
      else
        say(string.format("[%s] %s", ev.title, ev.msg or ev.text or ""), "info")
      end
    else
      local s2 = engine.summary(st)
      say(string.format("%d년 %d월 — 내 도시 %d · 병력 %d · 금 %d (AI 행동 %d건)",
        res.year, res.month, s2.cities, s2.troops, s2.gold, res.ai_actions or 0), "info")
    end
  end
  if st.status == "victory" then say("천하 통일! 승리!", "ok")
  elseif st.status == "defeat" then say("패배...", "err") end
end

M._slot = 1

local function save_path(slot)
  local fs = pyro.fs
  if not fs then return nil end
  local dir = fs.config_dir and fs.config_dir() or fs.cwd()
  return fs.join(dir, string.format("rottk1_save_%d.lua", slot or M._slot or 1))
end

local function do_transfer()
  local st = M._st
  if not st then return end
  local c = cur_city()
  if not c then say("도시가 없습니다.", "err"); return end
  local gs = engine.state.city_generals(st, c.id, st.player_faction)
  if #gs == 0 then say("이동할 장수가 없습니다.", "err"); return end
  local g = gs[#gs]
  local best, best_n = nil, math.huge
  for _, nb in ipairs(engine.state.neighbors(st, c.id)) do
    if nb.faction_id == st.player_faction then
      local n = #engine.state.city_generals(st, nb.id, st.player_faction)
      if n < best_n then best, best_n = nb, n end
    end
  end
  if best then
    local ok, res = engine.officers.transfer(st, g.id, best.id)
    say(ok and res or tostring(res), ok and "ok" or "err")
    return
  end
  say("인접 아군 도시가 없습니다.", "err")
end

local function do_save()
  local st = M._st
  if not st then say("게임이 없습니다.", "err"); return end
  local fs = pyro.fs
  if not fs then say("저장 기능을 사용할 수 없습니다.", "err"); return end
  local path = save_path(M._slot)
  local ok, res = pcall(fs.write_text, path, engine.save.dumps(st))
  if ok and res ~= false then
    say(string.format("%d년 %d월 저장 완료", st.year, st.month), "ok")
  else
    say("저장 실패", "err")
  end
end

local function do_load()
  local fs = pyro.fs
  if not fs then say("불러오기 기능을 사용할 수 없습니다.", "err"); return end
  local path = save_path(M._slot)
  local ok, text = pcall(fs.read_text, path)
  if not ok or type(text) ~= "string" or text == "" then
    say("저장 파일이 없습니다.", "err"); return
  end
  local st, err = engine.save.loads(text)
  if not st then say(tostring(err), "err"); return end
  M._st = st
  M._mode = "map"
  say(string.format("%d년 %d월 불러오기 완료", st.year, st.month), "ok")
end

local function do_diplomacy()
  local st = M._st
  if not st then return end
  local c = cur_city()
  if not c then say("도시가 없습니다.", "err"); return end
  local pf = st.player_faction
  for _, nb in ipairs(engine.state.neighbors(st, c.id)) do
    if nb.faction_id and nb.faction_id ~= pf then
      local rel = engine.diplomacy.get_relation(st, pf, nb.faction_id)
      local ok, res = engine.diplomacy.propose_truce(st, pf, nb.faction_id)
      if ok then
        say(string.format("%s 휴전 체결 (관계 %d)", nb.name, rel), "ok")
      else
        say(string.format("%s: %s", nb.name, tostring(res)), "err")
      end
      return
    end
  end
  say("인접한 외국 도시가 없습니다.", "err")
end

local function do_gift()
  local st = M._st
  if not st then return end
  local c = cur_city()
  if not c then say("도시가 없습니다.", "err"); return end
  for _, nb in ipairs(engine.state.neighbors(st, c.id)) do
    if nb.faction_id and nb.faction_id ~= st.player_faction then
      local ok, res = engine.diplomacy.send_gift(st, st.player_faction, nb.faction_id, 200)
      say(ok and res or tostring(res), ok and "ok" or "err")
      return
    end
  end
  say("인접한 외국 도시가 없습니다.", "err")
end

local function do_recruit_officer()
  local st = M._st
  if not st then return end
  local c = cur_city()
  if not c then say("도시가 없습니다.", "err"); return end
  local free = engine.personnel.free_officers(st, c.id)
  if #free == 0 then say(c.name .. ": 등용할 자유 인물이 없습니다.", "info"); return end
  local ok, res = engine.personnel.recruit(st, free[1].id, st.player_faction)
  if ok then say(res and res.msg or "등용 시도", "ok") else say(tostring(res), "err") end
end

function M.on_key(ev)
  local key = ev.key or ""
  local text = ev.text or ""
  if M._mode == "start" then
    local fs = start_factions()
    if key == "Up" then
      M._start_faction = ((M._start_faction - 2) % #fs) + 1
    elseif key == "Down" then
      M._start_faction = (M._start_faction % #fs) + 1
    elseif text == "d" or text == "D" then
      for i, d in ipairs(DIFFS) do
        if d == M._start_diff then
          M._start_diff = DIFFS[(i % #DIFFS) + 1]
          break
        end
      end
    elseif text == "s" or text == "S" then
      local order = { early = "middle", middle = "late", late = "early" }
      M._start_scenario = order[M._start_scenario] or "early"
    elseif text == "g" or text == "G" then
      local order = { short = "normal", normal = "long", long = "short" }
      M._start_length = order[M._start_length or "normal"] or "normal"
    elseif key == "Enter" then
      local f = fs[M._start_faction]
      M._st = engine.new({ player_faction = f and f.id or "shu", difficulty = M._start_diff, scenario = M._start_scenario, length = M._start_length or "normal", seed = M._seed or 20261225 })
      M._mode = "map"
      M._msg = "게임 시작 — ←→ 도시 선택, D/C/A/R 명령, Space 턴"
      M._msg_kind = "info"
    elseif key == "Escape" or text == "q" or text == "Q" then
      M.close()
      return
    end
    render()
    return
  end
  if M._st and M._st.offers and #M._st.offers > 0 and (text == "p" or text == "P" or text == "x" or text == "X") then
    if text == "p" or text == "P" then
      local ok, msg = engine.diplomacy.accept_offer(M._st, 1)
      say(tostring(msg), ok and "ok" or "err")
    else
      local ok, msg = engine.diplomacy.decline_offer(M._st, 1)
      say(tostring(msg), ok and "ok" or "err")
    end
    render()
    return
  end
  if M._st and M._st.event_pending then
    if text == "1" or text == "2" then
      local ok, msg = engine.events.resolve(M._st, tonumber(text))
      if ok then say(msg, "ok") else say(tostring(msg), "err") end
      render()
      return
    end
  end
  if M._mode == "detail" and key == "Tab" then
    local c = cur_city()
    if c then
      local gs = engine.state.city_generals(M._st, c.id, c.faction_id)
      if #gs > 0 then
        M._detail_officer = ((M._detail_officer or 1) % #gs) + 1
      end
    end
    render()
    return
  end
  if M._mode == "citylist" and text:match("^[1-9]$") then
    local n = tonumber(text)
    if n <= #player_cities() then M._sel = n end
    M._mode = "map"
    render()
    return
  end
  if M._mode == "rank" or M._mode == "diplomacy" or M._mode == "detail" or M._mode == "logs" or M._mode == "citylist" then
    M._mode = "map"
    render()
    return
  end
  if M._st and M._st.status ~= "playing" then
    if text == "n" or text == "N" then
      M._st = nil
      M._mode = "start"
    elseif key == "Escape" or text == "q" or text == "Q" then
      M.close()
      return
    end
    render()
    return
  end
  if M._mode == "battle" then
    M.on_battle_key(ev)
    return
  end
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
  if text == "d" or text == "D" then
    if ev.shift then
      local n = 0
      for _, c in ipairs(player_cities()) do
        if not c.acted then
          local ok = engine.command(M._st, "develop", c.id, nil)
          if ok then n = n + 1 end
        end
      end
      say(string.format("전체 개발 %d개 도시", n), "ok")
    else
      do_command("develop")
    end
  elseif text == "c" or text == "C" then
    if ev.shift then
      local n = 0
      for _, c in ipairs(player_cities()) do
        if not c.acted then
          local ok = engine.command(M._st, "commerce", c.id, nil)
          if ok then n = n + 1 end
        end
      end
      say(string.format("전체 상업 %d개 도시", n), "ok")
    else
      do_command("commerce")
    end
  elseif text == "a" or text == "A" then
    if ev.shift then
      local n = 0
      for _, c in ipairs(player_cities()) do
        if not c.acted then
          local ok = engine.command(M._st, "agri", c.id, nil)
          if ok then n = n + 1 end
        end
      end
      say(string.format("전체 농업 %d개 도시", n), "ok")
    else
      do_command("agri")
    end
  elseif text == "r" or text == "R" then
    if ev.shift then do_command("recruit", 2000) else do_command("recruit", 500) end
  elseif key == "Enter" then
    M._mode = "detail"
    render()
    return
  elseif text == "i" or text == "I" then
    M._mode = "rank"
    render()
    return
  elseif text == "f" or text == "F" then
    local c = cur_city()
    if c then
      local ok, res = engine.command(M._st, "fortify", c.id, nil)
      say(ok and (res and res.msg or "성 보수 완료") or tostring(res), ok and "ok" or "err")
    end
  elseif text == "p" or text == "P" then
    local c = cur_city()
    if c then
      local ok, res = engine.domain.pacify(M._st, c.id, M._st.player_faction)
      say(ok and res or tostring(res), ok and "ok" or "err")
    end
  elseif text == "v" or text == "V" then
    local c = cur_city()
    if c then
      local ok, res = engine.trade.trade(M._st, c.id, M._st.player_faction)
      say(ok and (res and res.msg or "교역 완료") or tostring(res), ok and "ok" or "err")
    end
  elseif text == "t" or text == "T" then
    local c = cur_city()
    if c then
      local next_tax = ({ [10] = 20, [20] = 30, [30] = 40, [40] = 10 })[c.tax or 20] or 20
      local ok, res = engine.domain.set_tax(M._st, c.id, next_tax)
      say(ok and res or tostring(res), ok and "ok" or "err")
    end
  elseif text == "y" or text == "Y" then
    local c = cur_city()
    if c then
      local order = { normal = "hoard", hoard = "distribute", distribute = "normal" }
      local nextp = order[c.food_policy or "normal"] or "normal"
      local ok, res = engine.domain.set_food_policy(M._st, c.id, nextp)
      say(ok and res or tostring(res), ok and "ok" or "err")
    end
  elseif text == "u" or text == "U" then
    local c = cur_city()
    if c then
      M._office = M._office or 1
      local offices = engine.domain.OFFICES
      local o = offices[((M._office - 1) % #offices) + 1]
      local g = engine.state.best_general(M._st, c.id, o.stat)
      if g then
        local ok, res = engine.domain.appoint(M._st, M._st.player_faction, o.key, g.id)
        say(ok and res or tostring(res), ok and "ok" or "err")
        M._office = M._office + 1
      else
        say("임명할 장수가 없습니다.", "err")
      end
    end
  elseif text == "n" or text == "N" then
    do_transfer()
  elseif text == "0" then
    M._slot = ((M._slot or 1) % 3) + 1
    say(string.format("저장 슬롯 %d", M._slot), "info")
  elseif text == "s" or text == "S" then
    do_save()
  elseif text == "l" or text == "L" then
    do_load()
  elseif text == "9" then
    local st = M._st
    local c = cur_city()
    if st and c then
      for _, nb in ipairs(engine.state.neighbors(st, c.id)) do
        if nb.faction_id and engine.diplomacy.allied(st, st.player_faction, nb.faction_id) then
          local ok, res = engine.diplomacy.break_alliance(st, st.player_faction, nb.faction_id)
          say(ok and res or tostring(res), ok and "ok" or "err")
          render()
          return
        end
      end
      say("동맹 중인 인접 세력이 없습니다.", "info")
    end
  elseif text == "1" and M._st then
    M._mode = "citylist"
    render()
    return
  elseif text == "k" or text == "K" then
    M._mode = "logs"
    render()
    return
  elseif text == "o" or text == "O" then
    M._mode = "diplomacy"
    render()
    return
  elseif text == "g" or text == "G" then
    do_diplomacy()
  elseif text == "j" or text == "J" then
    do_gift()
  elseif text == "e" or text == "E" then
    do_recruit_officer()
  elseif text == "b" or text == "B" then
    local c = cur_city()
    if c then
      for _, nid in ipairs(c.neighbors or {}) do
        local nc = engine.state.get_city(M._st, nid)
        if nc and nc.faction_id ~= c.faction_id then
          local ratio = ev.shift and 0.75 or 0.5
          M.start_battle(c.id, nid, math.floor(c.troops * ratio))
          return
        end
      end
      say("인접한 적 도시가 없습니다.", "err")
    end
  elseif text == "w" or text == "W" then
    -- M96/M97: AI runs the player's faction (W = 1 turn, Shift+W = 5 turns)
    local st = M._st
    local n = ev.shift and 5 or 1
    for i = 1, n do
      if st and st.status == "playing" then
        engine.ai.run_faction(st, st.player_faction)
        local ok, res = engine.end_turn(st)
        if ok and res and i == n then
          say(string.format("자동 진행 %d턴 — %d년 %d월", n, res.year, res.month), "info")
        end
      end
    end
  elseif key == "Space" or text == " " then end_turn()
  elseif key == "Left" then
    if #list > 0 then M._sel = ((M._sel - 2) % #list) + 1 end
  elseif key == "Right" then
    if #list > 0 then M._sel = (M._sel % #list) + 1 end
  end
  render()
end

function M.on_battle_key(ev)
  local key = ev.key or ""
  local text = ev.text or ""
  local b = M._battle
  if not b then M._mode = "map"; render(); return end
  if text == "f" or text == "F" then
    if b.over then
      local okf, resf = engine.tactics.finish(M._st, b)
      M._battle = nil
      M._mode = "map"
      if resf then
        say(string.format("전투 종료 — %s (공격측 잔존 %d)", resf.captured and "도시 점령!" or "격퇴", resf.att_remain or 0),
          resf.captured and "ok" or "info")
      else
        say("전투 종료", "info")
      end
    else
      say("전투가 끝나지 않았습니다.", "err")
    end
    render()
    return
  end
  if text == "h" or text == "H" then
    say("전투: Tab 부대 | 방향키 이동/공격 | Enter 최근접 공격 | Space 턴 | Z/X 자동 | F 종료", "info")
    render()
    return
  end
  if text == "x" or text == "X" then
    -- auto battle: both sides AI until finished (bounded)
    local guard = 0
    while not b.over and guard < 400 do
      guard = guard + 1
      engine.ai_tactics.run_side(b, engine.tactics)
    end
    M._cur = 1
    say(b.over and "전투 종료 — F 로 결과 반영" or "자동 전투 중단", "ok")
    render()
    return
  end
  if text == "z" or text == "Z" then
    -- AI plays the current side
    local ok, err = pcall(engine.ai_tactics.run_side, b, engine.tactics)
    if not ok then say(tostring(err), "err") end
    M._cur = 1
    if b.over then say("전투 종료 — F 로 결과 반영", "ok") end
    render()
    return
  end
  if key == "Tab" then
    local list = side_units(b, b.side)
    if #list > 0 then M._cur = (M._cur % #list) + 1 end
    render(); return
  end
  local list = side_units(b, b.side)
  local u = list[M._cur]
  if key == "Space" or text == " " then
    engine.tactics.end_side(b)
    M._cur = 1
    render(); return
  end
  if not u then render(); return end
  local dx, dy = 0, 0
  if key == "Left" then dx = -1 elseif key == "Right" then dx = 1
  elseif key == "Up" then dy = -1 elseif key == "Down" then dy = 1 end
  if dx ~= 0 or dy ~= 0 then
    local nx, ny = u.x + dx, u.y + dy
    if engine.tactics.can_move(b, u, nx, ny) then
      engine.tactics.move(b, u.id, nx, ny)
    else
      local tgt = engine.tactics.unit_at(b, nx, ny)
      if tgt and engine.tactics.can_attack(b, u, tgt) then
        engine.tactics.attack(b, u.id, tgt.id)
      else
        say("이동/공격 불가", "err")
      end
    end
  end
  if key == "Enter" then
    -- attack the nearest adjacent enemy
    local best, bd = nil, 99
    for _, v in ipairs(b.units) do
      if v.side ~= u.side and v.hp > 0 then
        local d = math.abs(v.x - u.x) + math.abs(v.y - u.y)
        if d < bd then best, bd = v, d end
      end
    end
    if best and engine.tactics.can_attack(b, u, best) then
      engine.tactics.attack(b, u.id, best.id)
    else
      say("인접한 적이 없습니다.", "err")
    end
  end
  if b.over then say("전투 종료 — F 로 결과 반영", "ok") end
  render()
end

function M.start_battle(from_id, to_id, troops)
  -- M71: an undefended city is occupied instantly (no tactical battle)
  local tc = engine.state.get_city(M._st, to_id)
  if tc and (tc.troops or 0) <= 0 then
    local fc = engine.state.get_city(M._st, from_id)
    local send = math.floor(tonumber(troops) or 2000)
    if fc and fc.troops >= send then
      fc.troops = fc.troops - send
      fc.acted = true
      tc.faction_id = fc.faction_id
      tc.troops = send
      tc.acted = true
      tc.unrest = math.min(100, (tc.unrest or 0) + 15)
      engine.state.log(M._st, string.format("%s 무혈 점령 (%s)", tc.name, fc.name))
      say(string.format("%s 무혈 점령!", tc.name), "ok")
      render()
      return true
    end
  end
  local est = engine.battle.estimate(M._st, from_id, to_id, troops or 2000, nil)
  local ok, b = engine.tactics.start(M._st, from_id, to_id, troops or 2000, nil)
  if not ok then say(tostring(b), "err"); return false end
  say(string.format("전투 시작 — 승산 약 %d%%", est), "ok")
  M._battle = b
  M._mode = "battle"
  M._cur = 1
  render()
  return true
end

function M.open(opts)
  opts = opts or {}
  if not engine then
    local err = "engine 모듈을 불러오지 못했습니다."
    if pyro and pyro.alert then pyro.alert("ROTTK-1", err) end
    return nil, err
  end
  M._seed = opts.seed or 20261225
  M._office = 1
  M._start_faction = 1
  M._start_diff = opts.difficulty or "normal"
  M._st = nil
  M._mode = opts.skip_start and "map" or "start"
  if opts.skip_start then
    M._st = engine.new({ player_faction = opts.faction or "shu", difficulty = M._start_diff, seed = M._seed })
  end
  M._sel = 1
  M._msg = "←→ 도시 선택, D/C/A/R 명령, Space 턴, H 도움말"
  M._msg_kind = "info"
  local t = tui()
  if not t then return M._st end
  local ok, err = pcall(t.open, { cols = M.COLS, rows = M.ROWS, title = "ROTTK-1", window = true }, M.on_key)
  if not ok then
    M._open = false
    local msg = "창 열기 실패: " .. tostring(err)
    if pyro and pyro.alert then pyro.alert("ROTTK-1", msg) end
    return nil, msg
  end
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

-- register the play command matching pyro-plugin.moon ("rottk1:play")
-- Use the explicit qualified name because plugin name is "rottk-1" while command id is "rottk1:play".
if pyro and pyro.command then
  pyro.command("rottk1:play", M.open, "ROTTK-1: Play")
end

return M
