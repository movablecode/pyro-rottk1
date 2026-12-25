-- src/input.lua — Input handling & screen state machine for ROTTK-1 (pyro.game G6).
-- Pure Lua (LuaJIT 5.1 compatible). Zero dependency on pyro.tui.

local M = {}

local DIFFICULTIES = { "easy", "normal", "hard" }
local DIFF_INDEX = { easy = 1, normal = 2, hard = 3 }
local CMD_STAT_KEY = {
  develop = "pol",
  commerce = "int",
  agri = "pol",
  fortify = "ldr",
  recruit = "cha",
}
local CMD_LABEL = {
  develop = "개발",
  commerce = "상업",
  agri = "농업",
  fortify = "축성",
  recruit = "징병",
}

local function set_msg(ctx, text, kind)
  ctx.msg = tostring(text or "")
  ctx.msg_kind = kind or "info"
  ctx.dirty = true
end

local function list_factions(ctx)
  if ctx.st and ctx.st.factions and #ctx.st.factions > 0 then
    return ctx.st.factions
  end
  local ok, f = pcall(require, "data.factions")
  if ok and type(f) == "table" and #f > 0 then
    return f
  end
  return { { id = "shu", name = "촉한" } }
end

local function list_scenarios(ctx)
  if ctx and ctx.engine and type(ctx.engine.scenarios) == "table" and #ctx.engine.scenarios > 0 then
    return ctx.engine.scenarios
  end
  local ok, sc = pcall(require, "data.scenarios")
  if ok and type(sc) == "table" and #sc > 0 then
    return sc
  end
  return { { id = "s190", year = 190, month = 1, name = "동탁의 난", default_faction = "shu" } }
end

local function default_save_slots()
  return {
    { exists = false, label = "슬롯 1" },
    { exists = false, label = "슬롯 2" },
    { exists = false, label = "슬롯 3" },
    { exists = false, label = "자동저장" },
  }
end

function M.refresh_save_slots(ctx)
  local slots = default_save_slots()
  if ctx and ctx.save_io and type(ctx.save_io.list) == "function" then
    local ok, res = pcall(ctx.save_io.list)
    if ok and type(res) == "table" then
      for i = 1, 4 do
        if type(res[i]) == "table" then
          slots[i] = res[i]
          if not slots[i].label then
            slots[i].label = (i == 4) and "자동저장" or ("슬롯 " .. tostring(i))
          end
        end
      end
    end
  end
  if ctx then
    ctx.save_slots = slots
  end
  return slots
end

function M.list_scenarios(ctx)
  return list_scenarios(ctx)
end

function M.save_slot(ctx, slot, is_auto)
  if not ctx or not ctx.st then
    if ctx then set_msg(ctx, "저장할 게임 상태가 없습니다.", "err") end
    return false, "no state"
  end
  slot = math.floor(tonumber(slot) or ctx.save_slot_idx or 1)
  if slot < 1 or slot > 4 then slot = 1 end
  if not ctx.engine or not ctx.engine.save or type(ctx.engine.save.dumps) ~= "function" then
    set_msg(ctx, "저장 모듈을 사용할 수 없습니다.", "err")
    return false, "no save module"
  end
  if not ctx.save_io or type(ctx.save_io.save) ~= "function" then
    if not is_auto then
      set_msg(ctx, "저장 기능이 연결되지 않았습니다.", "err")
    end
    return false, "no save_io"
  end
  local ok_d, text = pcall(ctx.engine.save.dumps, ctx.st)
  if not ok_d or type(text) ~= "string" then
    set_msg(ctx, "직렬화 실패: " .. tostring(text), "err")
    return false, tostring(text)
  end
  local ok_s, res, err = pcall(ctx.save_io.save, slot, text)
  if not ok_s or res == false then
    local msg = tostring((not ok_s and res) or err or "저장 실패")
    set_msg(ctx, "저장 실패: " .. msg, "err")
    return false, msg
  end
  M.refresh_save_slots(ctx)
  if is_auto then
    set_msg(ctx, string.format("자동저장 완료 (%d년 %d월)", ctx.st.year or 0, ctx.st.month or 0), "ok")
  else
    local label = (slot == 4) and "자동저장" or ("슬롯 " .. tostring(slot))
    set_msg(ctx, label .. " 저장 완료", "ok")
  end
  return true
end

function M.load_slot(ctx, slot)
  if not ctx then return false, "no ctx" end
  slot = math.floor(tonumber(slot) or ctx.save_slot_idx or 1)
  if slot < 1 or slot > 4 then slot = 1 end
  if not ctx.save_io or type(ctx.save_io.load) ~= "function" then
    set_msg(ctx, "세이브 없음", "err")
    return false, "no save_io"
  end
  local ok_l, text, err = pcall(ctx.save_io.load, slot)
  if not ok_l or type(text) ~= "string" or text == "" then
    set_msg(ctx, "세이브 없음", "err")
    return false, tostring((not ok_l and text) or err or "empty")
  end
  if not ctx.engine or not ctx.engine.save or type(ctx.engine.save.loads) ~= "function" then
    set_msg(ctx, "로드 모듈을 사용할 수 없습니다.", "err")
    return false, "no save module"
  end
  local ok_d, st, derr = pcall(ctx.engine.save.loads, text)
  if not ok_d or type(st) ~= "table" then
    set_msg(ctx, "세이브 손상: " .. tostring((not ok_d and st) or derr or "load error"), "err")
    return false, tostring(derr or st)
  end
  ctx.st = st
  ctx.sel = 1
  ctx.target_idx = 1
  ctx.battle = nil
  ctx.battle_unit = 1
  ctx.mode = "map"
  set_msg(ctx, string.format("세이브 로드 완료 (%d년 %d월)", st.year or 0, st.month or 0), "ok")
  return true
end

local function clamp_sel(ctx)
  local cities = M.player_cities(ctx)
  if #cities == 0 then
    ctx.sel = 1
  elseif ctx.sel < 1 then
    ctx.sel = #cities
  elseif ctx.sel > #cities then
    ctx.sel = 1
  end
end

local function check_gameover(ctx)
  local st = ctx.st
  if not st then return false end
  if st.status == "victory" then
    ctx.mode = "gameover"
    set_msg(ctx, "천하를 통일했습니다! (R/Enter 재시작, Q 종료)", "ok")
    return true
  elseif st.status == "defeat" then
    ctx.mode = "gameover"
    set_msg(ctx, "세력이 멸망했습니다. (R/Enter 재시작, Q 종료)", "err")
    return true
  end
  return false
end

local function quit_game(ctx)
  ctx.running = false
  ctx.dirty = true
  if type(ctx.on_quit) == "function" then
    pcall(ctx.on_quit)
  end
end

local function start_new_game(ctx)
  if not ctx.engine then
    set_msg(ctx, "엔진이 초기화되지 않았습니다", "err")
    return false
  end
  local scenarios = list_scenarios(ctx)
  local sc_idx = ((tonumber(ctx.scenario_idx) or 1) - 1) % #scenarios + 1
  local sc = scenarios[sc_idx]
  local factions = list_factions(ctx)
  local f_idx = ((ctx.start_faction - 1) % #factions) + 1
  local fid = factions[f_idx] and factions[f_idx].id or (sc and sc.default_faction) or "shu"
  local ok, st_or_err = pcall(ctx.engine.new, {
    player_faction = fid,
    difficulty = ctx.start_diff or "normal",
    seed = ctx.seed or 20261225,
    scenario = sc and sc.id or nil,
  })
  if not ok or type(st_or_err) ~= "table" then
    set_msg(ctx, "게임 시작 실패: " .. tostring(st_or_err), "err")
    return false
  end
  ctx.st = st_or_err
  ctx.sel = 1
  ctx.target_idx = 1
  ctx.battle = nil
  ctx.battle_unit = 1
  ctx.mode = "map"
  local sname = (sc and sc.name) and (sc.name .. " ") or ""
  set_msg(ctx, sname .. "새 캠페인을 시작했습니다.", "ok")
  return true
end

function M.new_ctx(opts)
  if type(opts) ~= "table" then opts = {} end
  local skip_start = (opts.skip_start == true)
  local ctx = {
    mode = "start",
    start_step = "menu", -- "menu" | "scenario" | "faction"
    title_idx = 1,       -- 1 = NEW GAME, 2 = LOAD GAME
    scenario_idx = 2,    -- default s190 (동탁의 난)
    save_slot_idx = 1,   -- 1..3 manual, 4 autosave
    save_slots = default_save_slots(),
    save_io = opts.save_io,
    no_dialogue = opts.no_dialogue and true or false,
    engine = opts.engine,
    st = nil,
    sel = 1,
    target_idx = 1,
    start_faction = 1,
    start_diff = opts.difficulty or "normal",
    start_grace = skip_start and 0 or ((opts.start_grace ~= nil) and opts.start_grace or 0.35),
    battle = nil,
    battle_unit = 1,
    rel_idx = 1,
    bio_idx = 1,
    policy_idx = 1,
    log_scroll = 0,
    log_tab = 1,
    msg = "NEW GAME / LOAD GAME 을 선택하세요.",
    msg_kind = "info",
    portrait_warn = nil,
    anim_t = 0,
    dirty = true,
    running = true,
    seed = opts.seed or 20261225,
    on_quit = opts.on_quit,
    key_mode_fn = opts.key_mode_fn,
  }

  local scenarios = list_scenarios(ctx)
  if ctx.scenario_idx > #scenarios then
    ctx.scenario_idx = 1
  end
  if opts.scenario then
    for i, sc in ipairs(scenarios) do
      if sc.id == opts.scenario then
        ctx.scenario_idx = i
        break
      end
    end
  end

  M.refresh_save_slots(ctx)

  -- Honor initial faction id or index if provided
  if opts.faction then
    local factions = list_factions(ctx)
    if type(opts.faction) == "number" then
      ctx.start_faction = math.max(1, math.min(#factions, opts.faction))
    else
      for i, f in ipairs(factions) do
        if f.id == opts.faction then
          ctx.start_faction = i
          break
        end
      end
    end
  end

  if not DIFF_INDEX[ctx.start_diff] then
    ctx.start_diff = "normal"
  end

  if opts.skip_start and ctx.engine then
    start_new_game(ctx)
  end

  return ctx
end

function M.player_cities(ctx)
  if not ctx or not ctx.st or not ctx.engine or not ctx.engine.state then
    return {}
  end
  local ok, list = pcall(ctx.engine.state.faction_cities, ctx.st, ctx.st.player_faction)
  if ok and type(list) == "table" then
    return list
  end
  return {}
end

function M.cur_city(ctx)
  local cities = M.player_cities(ctx)
  if #cities == 0 then return nil end
  local idx = ctx.sel
  if idx < 1 then idx = 1 elseif idx > #cities then idx = #cities end
  return cities[idx]
end

function M.attack_targets(ctx)
  if not ctx or not ctx.st or not ctx.engine or not ctx.engine.state then
    return {}
  end
  local city = M.cur_city(ctx)
  if not city then return {} end
  local ok, nbs = pcall(ctx.engine.state.neighbors, ctx.st, city.id)
  if not ok or type(nbs) ~= "table" then return {} end
  local targets = {}
  for _, n in ipairs(nbs) do
    local nc = n
    if type(n) == "string" then
      local okc, obj = pcall(ctx.engine.state.get_city, ctx.st, n)
      nc = okc and obj or nil
    end
    if nc and nc.faction_id ~= ctx.st.player_faction then
      targets[#targets + 1] = nc
    end
  end
  return targets
end

local function best_general_id(ctx, city_id, stat_key)
  if not ctx.engine or not ctx.engine.state or not ctx.engine.state.best_general then
    return nil
  end
  local ok, g = pcall(ctx.engine.state.best_general, ctx.st, city_id, stat_key)
  if ok and g then
    return g.id
  end
  return nil
end

local function run_domestic(ctx, action)
  local city = M.cur_city(ctx)
  if not city then
    set_msg(ctx, "선택된 도시가 없습니다.", "err")
    return false
  end
  local gid = best_general_id(ctx, city.id, CMD_STAT_KEY[action] or "pol")
  local ok, ok_cmd, res = pcall(ctx.engine.command, ctx.st, action, city.id, gid)
  if not ok then
    set_msg(ctx, (CMD_LABEL[action] or action) .. " 오류: " .. tostring(ok_cmd), "err")
    return false
  end
  if not ok_cmd then
    set_msg(ctx, tostring(res or "명령 실행 불가"), "err")
    return false
  end
  local label = CMD_LABEL[action] or action
  local detail = type(res) == "table" and (res.msg or res.summary) or nil
  set_msg(ctx, detail or (city.name .. " " .. label .. " 완료"), "ok")
  return true
end

local function launch_attack(ctx)
  local from_city = M.cur_city(ctx)
  local targets = M.attack_targets(ctx)
  if not from_city or #targets == 0 then
    ctx.mode = "map"
    set_msg(ctx, "출진 가능한 적 도시가 없습니다.", "err")
    return false
  end
  local idx = ctx.target_idx
  if idx < 1 then idx = 1 elseif idx > #targets then idx = #targets end
  local target = targets[idx]
  local troops = math.floor((from_city.troops or 0) * 0.7)
  if troops < 1 then
    ctx.mode = "map"
    set_msg(ctx, "출진할 병력이 부족합니다.", "err")
    return false
  end
  local gid = best_general_id(ctx, from_city.id, "war") or best_general_id(ctx, from_city.id, "ldr")
  local ok, ok_atk, report = pcall(ctx.engine.attack, ctx.st, from_city.id, target.id, troops, gid)
  if not ok then
    ctx.mode = "map"
    set_msg(ctx, "전투 오류: " .. tostring(ok_atk), "err")
    return false
  end
  if not ok_atk then
    ctx.mode = "map"
    set_msg(ctx, tostring(report or "출진 실패"), "err")
    return false
  end
  local won = type(report) == "table" and (report.captured or report.attacker_won or report.won)
  local summary = (type(report) == "table" and report.msg)
    or (from_city.name .. " → " .. target.name .. (won and " 점령!" or " 공격 실패"))
  ctx.mode = "map"
  clamp_sel(ctx)
  set_msg(ctx, summary, won and "ok" or "info")
  check_gameover(ctx)
  return true
end

function M.exec_action(ctx, action)
  if not ctx then return false end
  if action == "quit" then
    quit_game(ctx)
    return true
  end
  if action == "help" then
    ctx.mode = "help"
    ctx.dirty = true
    return true
  end
  if not ctx.st then
    set_msg(ctx, "먼저 게임을 시작하세요.", "err")
    return false
  end
  if action == "develop" or action == "commerce" or action == "agri"
     or action == "recruit" or action == "fortify" then
    return run_domestic(ctx, action)
  elseif action == "attack" then
    local targets = M.attack_targets(ctx)
    if #targets == 0 then
      ctx.mode = "map"
      set_msg(ctx, "인접한 적 도시가 없습니다.", "err")
      return false
    end
    ctx.target_idx = 1
    ctx.mode = "attack_select"
    set_msg(ctx, "공격 목표를 선택하고 Enter를 누르세요 (ESC 취소).", "info")
    return true
  elseif action == "end_turn" then
    local ok, ok_t, info = pcall(ctx.engine.end_turn, ctx.st)
    if not ok then
      set_msg(ctx, "턴 종료 오류: " .. tostring(ok_t), "err")
      return false
    end
    if ok_t == false then
      set_msg(ctx, tostring(info or "턴 종료 실패"), "err")
      return false
    end
    clamp_sel(ctx)
    local msg = string.format("%d년 %d월 턴 시작", ctx.st.year or 0, ctx.st.month or 0)
    set_msg(ctx, msg, "info")
    if (ctx.st.turn_count or 0) % 5 == 0 and ctx.save_io and type(ctx.save_io.save) == "function" then
      M.save_slot(ctx, 4, true)
    end
    if not check_gameover(ctx) and not ctx.no_dialogue and ctx.st.active_dialogue then
      ctx.mode = "dialogue"
      set_msg(ctx, ctx.st.active_dialogue.title or "대화 이벤트", "info")
    end
    return true
  elseif action == "save" then
    local ok_s = M.save_slot(ctx, ctx.save_slot_idx or 1, false)
    return ok_s
  elseif action == "load" then
    M.refresh_save_slots(ctx)
    ctx.mode = "load"
    set_msg(ctx, "불러올 슬롯을 선택하고 Enter를 누르세요 (ESC 복귀).", "info")
    return true
  elseif action == "detail" then
    if M.cur_city(ctx) then
      ctx.mode = "detail"
      ctx.dirty = true
      return true
    end
    set_msg(ctx, "선택된 도시가 없습니다.", "err")
    return false
  end
  return false
end

local function handle_start_key(ctx, key)
  local step = ctx.start_step or "menu"
  if step == "menu" then
    if key == "ArrowUp" or key == "w" or key == "k" or key == "ArrowDown" or key == "s" or key == "j" then
      ctx.title_idx = (ctx.title_idx == 1) and 2 or 1
      ctx.dirty = true
    elseif key == "Enter" or key == "Space" then
      if (ctx.anim_t or 0) < (ctx.start_grace or 0) then
        set_msg(ctx, "시작 화면 — 잠시 후 Enter로 선택", "info")
        return
      end
      if ctx.title_idx == 2 then
        M.refresh_save_slots(ctx)
        ctx.mode = "load"
        set_msg(ctx, "불러올 슬롯을 선택하고 Enter를 누르세요 (ESC 복귀).", "info")
      else
        ctx.start_step = "scenario"
        set_msg(ctx, "시나리오를 선택하고 Enter를 누르세요 (ESC 복귀).", "info")
      end
    elseif key == "Escape" or key == "q" then
      quit_game(ctx)
    end
    return
  end

  if step == "scenario" then
    local scenarios = list_scenarios(ctx)
    if key == "ArrowUp" or key == "w" or key == "k" then
      ctx.scenario_idx = ((ctx.scenario_idx - 2) % #scenarios) + 1
      ctx.dirty = true
    elseif key == "ArrowDown" or key == "s" or key == "j" then
      ctx.scenario_idx = (ctx.scenario_idx % #scenarios) + 1
      ctx.dirty = true
    elseif key == "Enter" or key == "Space" then
      if (ctx.anim_t or 0) < (ctx.start_grace or 0) then
        set_msg(ctx, "시작 화면 — 잠시 후 Enter로 진행", "info")
        return
      end
      local sc = scenarios[ctx.scenario_idx]
      if sc and sc.default_faction then
        local factions = list_factions(ctx)
        for i, f in ipairs(factions) do
          if f.id == sc.default_faction then
            ctx.start_faction = i
            break
          end
        end
      end
      ctx.start_step = "faction"
      set_msg(ctx, "세력과 난이도를 선택하고 Enter를 누르세요.", "info")
    elseif key == "Escape" then
      ctx.start_step = "menu"
      set_msg(ctx, "NEW GAME / LOAD GAME 을 선택하세요.", "info")
    elseif key == "q" then
      quit_game(ctx)
    end
    return
  end

  -- step == "faction"
  local factions = list_factions(ctx)
  if key == "ArrowUp" or key == "w" or key == "k" then
    ctx.start_faction = ((ctx.start_faction - 2) % #factions) + 1
    ctx.dirty = true
  elseif key == "ArrowDown" or key == "s" or key == "j" then
    ctx.start_faction = (ctx.start_faction % #factions) + 1
    ctx.dirty = true
  elseif key == "d" then
    local idx = DIFF_INDEX[ctx.start_diff] or 2
    ctx.start_diff = DIFFICULTIES[(idx % #DIFFICULTIES) + 1]
    set_msg(ctx, "난이도: " .. ctx.start_diff, "info")
  elseif key == "Enter" or key == "Space" then
    if (ctx.anim_t or 0) < (ctx.start_grace or 0) then
      set_msg(ctx, "시작 화면 — 잠시 후 Enter로 시작", "info")
      return
    end
    start_new_game(ctx)
  elseif key == "Escape" then
    ctx.start_step = "scenario"
    set_msg(ctx, "시나리오를 선택하고 Enter를 누르세요 (ESC 복귀).", "info")
  elseif key == "q" then
    quit_game(ctx)
  end
end

local function handle_load_key(ctx, key)
  if key == "ArrowUp" or key == "w" or key == "k" then
    ctx.save_slot_idx = ((ctx.save_slot_idx - 2) % 4) + 1
    ctx.dirty = true
  elseif key == "ArrowDown" or key == "s" or key == "j" then
    ctx.save_slot_idx = (ctx.save_slot_idx % 4) + 1
    ctx.dirty = true
  elseif key == "Enter" or key == "Space" then
    M.load_slot(ctx, ctx.save_slot_idx)
  elseif key == "Escape" then
    ctx.mode = "start"
    ctx.start_step = "menu"
    set_msg(ctx, "NEW GAME / LOAD GAME 을 선택하세요.", "info")
  elseif key == "q" then
    quit_game(ctx)
  end
end

local function handle_map_key(ctx, key)
  if key == "ArrowLeft" then
    ctx.sel = ctx.sel - 1
    clamp_sel(ctx)
    ctx.dirty = true
  elseif key == "ArrowRight" or key == "Tab" then
    ctx.sel = ctx.sel + 1
    clamp_sel(ctx)
    ctx.dirty = true
  elseif key == "l" or key == "L" then
    ctx.mode = "log"
    ctx.log_scroll = 0
    ctx.log_tab = 1
    set_msg(ctx, "연대기 · 기록 (Tab 분류, ↑/↓ 스크롤, ESC 지도)", "info")
  elseif key == "1" or key == "d" then
    M.exec_action(ctx, "develop")
  elseif key == "2" or key == "c" then
    M.exec_action(ctx, "commerce")
  elseif key == "3" or key == "a" then
    M.exec_action(ctx, "agri")
  elseif key == "4" or key == "r" then
    M.exec_action(ctx, "recruit")
  elseif key == "5" or key == "f" then
    M.exec_action(ctx, "fortify")
  elseif key == "6" or key == "x" then
    M.exec_action(ctx, "attack")
  elseif key == "Space" or key == "n" then
    M.exec_action(ctx, "end_turn")
  elseif key == "s" then
    M.exec_action(ctx, "save")
  elseif key == "w" then
    local cur = M.cur_city(ctx)
    local asgs = ctx.engine and ctx.engine.assignments
    if cur and asgs and asgs.auto_assign_faction then
      local n = asgs.auto_assign_faction(ctx.st, ctx.st.player_faction, { city_id = cur.id })
      set_msg(ctx, string.format("%s 자동 담당 배정 (%d건)", cur.name, n), "ok")
    else
      set_msg(ctx, "담당 배정 기능을 사용할 수 없습니다.", "err")
    end
  elseif key == "Enter" or key == "i" then
    M.exec_action(ctx, "detail")
  elseif key == "R" then
    ctx.mode = "relations"
    ctx.rel_idx = 1
    set_msg(ctx, "인물 관계망 (←/→ 선택, Enter 전기, ESC/R 복귀)", "info")
  elseif key == "B" or key == "b" then
    ctx.mode = "bio"
    ctx.bio_idx = 1
    set_msg(ctx, "인물 전기 (←/→ 선택, R 관계망, ESC/Enter/B 복귀)", "info")
  elseif key == "p" or key == "P" then
    ctx.mode = "policy"
    ctx.policy_idx = 1
    set_msg(ctx, "정책 · 경제 (↑/↓ 선택, Enter 발동, ESC 복귀)", "info")
  elseif key == "?" or key == "g" or key == "h" or key == "H" then
    M.exec_action(ctx, "help")
  elseif key == "Escape" or key == "q" then
    M.exec_action(ctx, "quit")
  end
end

local function scope_generals(ctx)
  local st = ctx and ctx.st
  if not st then return {} end
  local cur = M.cur_city(ctx)
  if cur and ctx.engine and ctx.engine.state and type(ctx.engine.state.city_generals) == "function" then
    local ok, list = pcall(ctx.engine.state.city_generals, st, cur.id, cur.faction_id)
    if ok and type(list) == "table" and #list > 0 then
      return list
    end
  end
  local out = {}
  for _, g in ipairs(st.generals or {}) do
    if not cur or g.city_id == cur.id then
      out[#out + 1] = g
    end
  end
  return out
end

local function handle_relations_key(ctx, key)
  local gens = scope_generals(ctx)
  local n = math.min(#gens, 10)
  if key == "Escape" or key == "R" then
    ctx.mode = "map"
    ctx.dirty = true
  elseif key == "Enter" then
    ctx.mode = "bio"
    ctx.bio_idx = math.max(1, tonumber(ctx.rel_idx) or 1)
    set_msg(ctx, "인물 전기 (←/→ 선택, R 관계망, ESC/Enter/B 복귀)", "info")
  elseif n > 0 and (key == "ArrowLeft" or key == "ArrowUp" or key == "h" or key == "k") then
    local cur = tonumber(ctx.rel_idx) or 1
    ctx.rel_idx = ((cur - 2) % n) + 1
    ctx.dirty = true
  elseif n > 0 and (key == "ArrowRight" or key == "ArrowDown" or key == "l" or key == "j" or key == "Tab") then
    local cur = tonumber(ctx.rel_idx) or 1
    ctx.rel_idx = (cur % n) + 1
    ctx.dirty = true
  elseif key == "q" then
    M.exec_action(ctx, "quit")
  end
end

local function handle_bio_key(ctx, key)
  local gens = scope_generals(ctx)
  local n = #gens
  if key == "Escape" or key == "Enter" or key == "B" or key == "b" then
    ctx.mode = "map"
    ctx.dirty = true
  elseif key == "R" then
    ctx.mode = "relations"
    local max_r = math.max(1, math.min(n, 10))
    ctx.rel_idx = math.max(1, math.min(tonumber(ctx.bio_idx) or 1, max_r))
    set_msg(ctx, "인물 관계망 (←/→ 선택, Enter 전기, ESC/R 복귀)", "info")
  elseif n > 0 and (key == "ArrowUp" or key == "ArrowLeft" or key == "k" or key == "h") then
    local cur = tonumber(ctx.bio_idx) or 1
    ctx.bio_idx = ((cur - 2) % n) + 1
    ctx.dirty = true
  elseif n > 0 and (key == "ArrowDown" or key == "ArrowRight" or key == "j" or key == "l" or key == "Tab") then
    local cur = tonumber(ctx.bio_idx) or 1
    ctx.bio_idx = (cur % n) + 1
    ctx.dirty = true
  elseif key == "q" then
    M.exec_action(ctx, "quit")
  end
end

local function handle_attack_select_key(ctx, key)
  local targets = M.attack_targets(ctx)
  if #targets == 0 then
    ctx.mode = "map"
    ctx.dirty = true
    return
  end
  if key == "ArrowLeft" or key == "h" then
    ctx.target_idx = ((ctx.target_idx - 2) % #targets) + 1
    ctx.dirty = true
  elseif key == "ArrowRight" or key == "l" or key == "Tab" then
    ctx.target_idx = (ctx.target_idx % #targets) + 1
    ctx.dirty = true
  elseif key == "Enter" then
    launch_attack(ctx)
  elseif key == "Escape" then
    ctx.mode = "map"
    set_msg(ctx, "출진을 취소했습니다.", "info")
  end
end

local function handle_detail_key(ctx, key)
  if key == "Escape" or key == "Enter" or key == "i" then
    ctx.mode = "map"
    ctx.dirty = true
  elseif key == "R" then
    ctx.mode = "relations"
    ctx.rel_idx = 1
    ctx.dirty = true
  elseif key == "B" or key == "b" then
    ctx.mode = "bio"
    ctx.bio_idx = 1
    ctx.dirty = true
  elseif key == "q" then
    M.exec_action(ctx, "quit")
  end
end

local function handle_battle_key(ctx, key)
  local b = ctx.battle
  if key == "Escape" or key == "f" then
    ctx.battle = nil
    ctx.mode = "map"
    set_msg(ctx, "전투 화면을 닫았습니다.", "info")
    return
  end
  if key == "Tab" then
    local units = (b and b.units) or {}
    if #units > 0 then
      ctx.battle_unit = (ctx.battle_unit % #units) + 1
    end
    ctx.dirty = true
  elseif key == "ArrowLeft" or key == "ArrowRight" or key == "ArrowUp" or key == "ArrowDown" then
    if ctx.engine and ctx.engine.tactics and ctx.engine.tactics.move and b then
      local dx = (key == "ArrowRight" and 1) or (key == "ArrowLeft" and -1) or 0
      local dy = (key == "ArrowDown" and 1) or (key == "ArrowUp" and -1) or 0
      pcall(ctx.engine.tactics.move, b, ctx.battle_unit, dx, dy)
    end
    ctx.dirty = true
  elseif key == "Enter" then
    if ctx.engine and ctx.engine.tactics and ctx.engine.tactics.attack and b then
      pcall(ctx.engine.tactics.attack, b, ctx.battle_unit)
    end
    ctx.dirty = true
  elseif key == "Space" then
    if ctx.engine and ctx.engine.tactics and ctx.engine.tactics.next_turn and b then
      pcall(ctx.engine.tactics.next_turn, b)
    end
    ctx.dirty = true
  end
end

local function handle_dialogue_key(ctx, key)
  local st = ctx.st
  local dlg_mod = ctx.engine and ctx.engine.dialogue
  if not st or not st.active_dialogue or not dlg_mod then
    ctx.mode = "map"
    ctx.dirty = true
    return
  end
  if key == "Escape" then
    dlg_mod.dismiss(st)
    ctx.mode = "map"
    ctx.dirty = true
  elseif key == "1" or key == "2" or key == "3" then
    local idx = tonumber(key)
    local dlg = st.active_dialogue
    if dlg.choices and dlg.choices[idx] then
      local ok, ch = dlg_mod.choose(st, idx)
      ctx.mode = "map"
      if ok and ch then
        set_msg(ctx, "선택: " .. tostring(ch.label or idx), "ok")
      end
      ctx.dirty = true
    end
  elseif key == "Enter" or key == "Space" then
    local res = dlg_mod.advance(st)
    if res == "done" then
      ctx.mode = "map"
    elseif res == "choices" then
      set_msg(ctx, "선택지를 고르세요 (1/2, ESC 닫기).", "info")
    end
    ctx.dirty = true
  end
end

local function build_policy_items(ctx)
  local items = {}
  local eng = ctx and ctx.engine
  local pd = eng and eng.policy_data
  if not pd then
    local ok, mod = pcall(require, "data.policies")
    if ok and type(mod) == "table" then pd = mod end
  end
  if pd then
    for _, p in ipairs(pd.POLICIES or {}) do
      items[#items + 1] = { kind = "policy", id = p.id, name = p.name }
    end
    for _, d in ipairs(pd.DECISIONS or {}) do
      items[#items + 1] = { kind = "decision", id = d.id, name = d.name }
    end
  end
  return items
end

local function handle_policy_key(ctx, key)
  if key == "Escape" or key == "p" or key == "P" then
    ctx.mode = "map"
    ctx.dirty = true
    return
  elseif key == "q" then
    M.exec_action(ctx, "quit")
    return
  end
  local items = build_policy_items(ctx)
  local n = #items
  if n == 0 then return end
  if key == "ArrowUp" or key == "k" or key == "w" then
    local cur = tonumber(ctx.policy_idx) or 1
    ctx.policy_idx = ((cur - 2) % n) + 1
    ctx.dirty = true
  elseif key == "ArrowDown" or key == "j" or key == "s" then
    local cur = tonumber(ctx.policy_idx) or 1
    ctx.policy_idx = (cur % n) + 1
    ctx.dirty = true
  elseif key == "Enter" or key == "Space" then
    local idx = ((math.floor(tonumber(ctx.policy_idx) or 1) - 1) % n) + 1
    local item = items[idx]
    local pol_mod = ctx.engine and ctx.engine.policies
    if not pol_mod then
      local ok, mod = pcall(require, "engine.policies")
      if ok and type(mod) == "table" then pol_mod = mod end
    end
    if item and pol_mod and ctx.st then
      local fid = ctx.st.player_faction
      if item.kind == "policy" and type(pol_mod.adopt_policy) == "function" then
        local ok, res, err = pcall(pol_mod.adopt_policy, ctx.st, fid, item.id)
        if ok and res then
          set_msg(ctx, "정책 채택: " .. tostring(item.name), "ok")
        else
          set_msg(ctx, tostring((not ok and res) or err or "채택 불가"), "err")
        end
      elseif item.kind == "decision" and type(pol_mod.enact_decision) == "function" then
        local ok, res, err = pcall(pol_mod.enact_decision, ctx.st, fid, item.id)
        if ok and res then
          set_msg(ctx, "디시전 시행: " .. tostring(item.name), "ok")
        else
          set_msg(ctx, tostring((not ok and res) or err or "시행 불가"), "err")
        end
      end
    else
      set_msg(ctx, "정책 모듈을 사용할 수 없습니다.", "err")
    end
    ctx.dirty = true
  end
end

local function handle_log_key(ctx, key)
  if key == "Escape" or key == "l" or key == "L" then
    ctx.mode = "map"
    ctx.dirty = true
  elseif key == "Tab" or key == "ArrowRight" then
    ctx.log_tab = ((tonumber(ctx.log_tab) or 1) % 4) + 1
    ctx.log_scroll = 0
    ctx.dirty = true
  elseif key == "ArrowLeft" then
    ctx.log_tab = (((tonumber(ctx.log_tab) or 1) - 2) % 4) + 1
    ctx.log_scroll = 0
    ctx.dirty = true
  elseif key == "ArrowUp" or key == "k" then
    ctx.log_scroll = math.max(0, (tonumber(ctx.log_scroll) or 0) - 1)
    ctx.dirty = true
  elseif key == "ArrowDown" or key == "j" then
    ctx.log_scroll = math.max(0, (tonumber(ctx.log_scroll) or 0) + 1)
    ctx.dirty = true
  elseif key == "q" then
    M.exec_action(ctx, "quit")
  end
end

local function handle_gameover_key(ctx, key)
  if key == "r" or key == "Enter" then
    ctx.mode = "start"
    ctx.start_step = "menu"
    ctx.st = nil
    ctx.battle = nil
    set_msg(ctx, "NEW GAME / LOAD GAME 을 선택하세요.", "info")
  elseif key == "Escape" or key == "q" then
    quit_game(ctx)
  end
end

-- pyro.game.on_key(key, mods, pressed) adapter
function M.on_key(ctx, key, mods, pressed)
  if not ctx or pressed == false then return false end
  if mods and mods.ctrl then
    -- Reserve Ctrl+0 / Ctrl+K and other ctrl chords for pyro host
    return false
  end
  local k = tostring(key or "")
  if ctx.mode == "start" then
    handle_start_key(ctx, k)
  elseif ctx.mode == "load" then
    handle_load_key(ctx, k)
  elseif ctx.mode == "dialogue" then
    handle_dialogue_key(ctx, k)
  elseif ctx.mode == "map" then
    handle_map_key(ctx, k)
  elseif ctx.mode == "attack_select" then
    handle_attack_select_key(ctx, k)
  elseif ctx.mode == "detail" then
    handle_detail_key(ctx, k)
  elseif ctx.mode == "relations" then
    handle_relations_key(ctx, k)
  elseif ctx.mode == "bio" then
    handle_bio_key(ctx, k)
  elseif ctx.mode == "policy" then
    handle_policy_key(ctx, k)
  elseif ctx.mode == "log" then
    handle_log_key(ctx, k)
  elseif ctx.mode == "battle" then
    handle_battle_key(ctx, k)
  elseif ctx.mode == "help" then
    ctx.mode = "map"
    ctx.dirty = true
  elseif ctx.mode == "gameover" then
    handle_gameover_key(ctx, k)
  end
  return true
end

-- pyro.game.on_mouse(x, y, button, pressed, renderer) adapter
function M.on_mouse(ctx, x, y, button, pressed, renderer)
  if not ctx or pressed == false or button ~= "left" then
    return false
  end
  if ctx.mode == "help" then
    ctx.mode = "map"
    ctx.dirty = true
    return true
  end
  if ctx.mode == "detail" then
    ctx.mode = "map"
    ctx.dirty = true
    return true
  end
  if renderer and type(renderer.hit_button) == "function" then
    local ok, action = pcall(renderer.hit_button, renderer, x, y)
    if ok and action then
      M.exec_action(ctx, action)
      return true
    end
  end
  if ctx.mode == "map" and ctx.st and renderer and type(renderer.hit_city) == "function" then
    local ok, hit = pcall(renderer.hit_city, renderer, ctx.st, x, y)
    local target_id = (type(hit) == "table") and hit.id or hit
    if ok and target_id then
      local cities = M.player_cities(ctx)
      for i, c in ipairs(cities) do
        if c.id == target_id then
          ctx.sel = i
          ctx.dirty = true
          return true
        end
      end
    end
  end
  return false
end

-- pyro.game.on_frame(dt) adapter
function M.on_frame(ctx, dt)
  if not ctx then return false end
  local d = tonumber(dt) or 0
  if d < 0 then d = 0 end
  local prev_bucket = math.floor((ctx.anim_t or 0) / 0.25)
  ctx.anim_t = (ctx.anim_t or 0) + d
  local next_bucket = math.floor(ctx.anim_t / 0.25)
  if next_bucket > prev_bucket then
    ctx.dirty = true
  end
  return ctx.dirty
end

return M
