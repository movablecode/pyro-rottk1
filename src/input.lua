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
  ctx.intro_step = ctx.skip_start and 0 or 1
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
    title_idx = 1,       -- 1 = NEW GAME, 2 = LOAD GAME, 3 = 삽화 도감
    gallery_idx = 1,     -- 1..N selected scene entry in gallery
    gallery_cat = "all", -- "all" | "novel" | "pair" | "domestic" | "emergent"
    gallery_detail = false, -- S18: true when viewing fullscreen 2x '삽화 감상' detail
    gallery_celebrate = false, -- S40: true when viewing 100/100 reward celebration screen
    gallery_page_size = 12,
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
    skip_start = skip_start,
    intro_step = 0,
    map_ox = 0,
    map_oy = 0,
    map_dragging = false,
    idle_confirm = true,
    anim_speed = 1,
    map_mode = "political",
    phase = "action",
    briefing = nil,
    end_confirm_idle = 0,
    annual_report = nil,
    hub_tab = "domestic",
    rel_idx = 1,
    bio_idx = 1,
    detail_idx = 1,
    detail_multi = {},
    detail_scroll = 0,
    policy_idx = 1,
    policy_section = "policies",
    idea_idx = 1,
    log_scroll = 0,
    log_tab = 1,
    msg = "NEW GAME / LOAD GAME 을 선택하세요.",
    msg_kind = "info",
    portrait_warn = nil,
    anim_t = 0,
    dirty = true,
    running = true,
    cmd_buf = "",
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
    return M.commit_end_turn(ctx)
  elseif action == "end_turn_prompt" then
    return M.request_end_turn(ctx)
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

function M.count_idle_officers(ctx)
  local st = ctx and ctx.st
  local asgs = ctx and ctx.engine and ctx.engine.assignments
  if not st or not asgs or type(asgs.get_city_roster) ~= "function" then return 0 end
  local idle = 0
  for _, c in ipairs(M.player_cities(ctx)) do
    local ok, roster = pcall(asgs.get_city_roster, st, c.id)
    if ok and type(roster) == "table" then
      for _, row in ipairs(roster) do
        if row.idle then idle = idle + 1 end
      end
    end
  end
  return idle
end

function M.snapshot_faction_totals(ctx)
  local cities = M.player_cities(ctx)
  local gold, food, troops, pop, unrest_sum = 0, 0, 0, 0, 0
  for _, c in ipairs(cities) do
    gold = gold + (c.gold or 0)
    food = food + (c.food or 0)
    troops = troops + (c.troops or 0)
    pop = pop + (c.pop or 0)
    unrest_sum = unrest_sum + (c.unrest or 0)
  end
  local cnt = #cities
  return {
    gold = gold,
    food = food,
    troops = troops,
    pop = pop,
    unrest_avg = (cnt > 0) and math.floor(unrest_sum / cnt + 0.5) or 0,
    cities = cnt,
  }
end

function M.commit_end_turn(ctx)
  if not ctx or not ctx.st or not ctx.engine then return false end
  local before = M.snapshot_faction_totals(ctx)
  local prev_month = ctx.st.month or 1
  local prev_year = ctx.st.year or 190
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
  local after = M.snapshot_faction_totals(ctx)
  local is_annual = (prev_month == 12 and (ctx.st.month or 1) == 1)
  local reps = (type(ctx.st.last_assign_reports) == "table") and ctx.st.last_assign_reports or {}
  local evs = (type(info) == "table" and type(info.events) == "table") and info.events or {}
  ctx.briefing = {
    year = ctx.st.year or prev_year,
    month = ctx.st.month or prev_month,
    delta_gold = after.gold - before.gold,
    delta_food = after.food - before.food,
    delta_troops = after.troops - before.troops,
    delta_pop = after.pop - before.pop,
    delta_unrest = after.unrest_avg - before.unrest_avg,
    reports = reps,
    events = evs,
    ai_actions = (type(info) == "table" and info.ai_actions) or 0,
    idle_count = M.count_idle_officers(ctx),
    is_annual = is_annual,
  }
  if is_annual then
    local we = 0
    if ctx.engine and ctx.engine.war and type(ctx.engine.war.exhaustion) == "function" then
      local okw, wv = pcall(ctx.engine.war.exhaustion, ctx.st, ctx.st.player_faction)
      if okw and type(wv) == "number" then we = wv end
    end
    local inst_cnt = 0
    if ctx.engine and ctx.engine.institutions and type(ctx.engine.institutions.list) == "function" then
      local oki, iv = pcall(ctx.engine.institutions.list, ctx.st, ctx.st.player_faction)
      if oki and type(iv) == "table" then
        for _, it in ipairs(iv) do if it and it.embraced == true then inst_cnt = inst_cnt + 1 end end
      end
    end
    local lifelogs = {}
    if type(ctx.st.logs) == "table" then
      for i = #ctx.st.logs, math.max(1, #ctx.st.logs - 12), -1 do
        local ln = tostring(ctx.st.logs[i] or "")
        if ln:find("은퇴", 1, true) or ln:find("승계", 1, true) or ln:find("노화", 1, true) or ln:find("휴전", 1, true) then
          lifelogs[#lifelogs + 1] = ln
          if #lifelogs >= 4 then break end
        end
      end
    end
    ctx.annual_report = {
      year = ctx.st.year or (prev_year + 1),
      prev_year = prev_year,
      cities = after.cities,
      troops = after.troops,
      gold = after.gold,
      food = after.food,
      idle_count = ctx.briefing.idle_count,
      war_exhaustion = we,
      institutions_adopted = inst_cnt,
      notes = lifelogs,
    }
  end
  local msg = string.format("%d년 %d월 턴 시작", ctx.st.year or 0, ctx.st.month or 0)
  set_msg(ctx, msg, "info")
  if (ctx.st.turn_count or 0) % 5 == 0 and ctx.save_io and type(ctx.save_io.save) == "function" then
    M.save_slot(ctx, 4, true)
  end
  if not check_gameover(ctx) then
    local next_mode = is_annual and "annual" or "briefing"
    local wars = (type(ctx.st.last_wars) == "table") and ctx.st.last_wars or {}
    if #wars > 0 then
      local capped = {}
      for i = 1, math.min(#wars, 4) do capped[i] = wars[i] end
      ctx.war_anims = capped
      ctx.war_anim_idx = 1
      ctx.war_anim_t = 0
      ctx.war_next_mode = next_mode
      ctx.phase = "war_anim"
      ctx.mode = "war_anim"
    else
      ctx.phase = next_mode
      ctx.mode = next_mode
    end
  end
  ctx.dirty = true
  return true
end

function M.request_end_turn(ctx)
  if not ctx or not ctx.st then return false end
  if ctx.idle_confirm == false then
    return M.commit_end_turn(ctx)
  end
  local idle = M.count_idle_officers(ctx)
  if idle > 0 then
    ctx.end_confirm_idle = idle
    ctx.phase = "end_confirm"
    ctx.mode = "end_confirm"
    set_msg(ctx, string.format("유휴 장수 %d명이 남아 있습니다. 턴을 종료하시겠습니까?", idle), "info")
    ctx.dirty = true
    return true
  end
  return M.commit_end_turn(ctx)
end

local function handle_briefing_key(ctx, key)
  if key == "r" or key == "R" then
    ctx.phase = "action"
    ctx.mode = "detail"
    ctx.dirty = true
    return
  end
  if key == "Enter" or key == "Space" or key == " " or key == "Escape" then
    ctx.phase = "action"
    if not ctx.no_dialogue and ctx.st and ctx.st.active_dialogue then
      ctx.mode = "dialogue"
      set_msg(ctx, ctx.st.active_dialogue.title or "대화 이벤트", "info")
    else
      ctx.mode = "map"
      set_msg(ctx, string.format("%d년 %d월 행동 단계 (유휴 장수 %d명)",
        ctx.st and ctx.st.year or 0, ctx.st and ctx.st.month or 0, M.count_idle_officers(ctx)), "info")
    end
    ctx.dirty = true
  end
end

local function handle_end_confirm_key(ctx, key)
  if key == "Enter" or key == "y" or key == "Y" then
    M.commit_end_turn(ctx)
  elseif key == "r" or key == "R" or key == "i" then
    ctx.phase = "action"
    ctx.mode = "detail"
    ctx.dirty = true
  elseif key == "Escape" or key == "n" or key == "N" then
    ctx.phase = "action"
    ctx.mode = "map"
    set_msg(ctx, "턴 종료를 취소했습니다.", "info")
    ctx.dirty = true
  end
end

local HUB_TABS = { "domestic", "diplomacy", "military", "court", "missions" }

local function handle_hub_key(ctx, key)
  local cur_idx = 1
  for i, t in ipairs(HUB_TABS) do if ctx.hub_tab == t then cur_idx = i; break end end
  if key == "ArrowLeft" then
    cur_idx = (cur_idx > 1) and (cur_idx - 1) or #HUB_TABS
    ctx.hub_tab = HUB_TABS[cur_idx]
    ctx.dirty = true
  elseif key == "ArrowRight" or key == "Tab" then
    cur_idx = (cur_idx < #HUB_TABS) and (cur_idx + 1) or 1
    ctx.hub_tab = HUB_TABS[cur_idx]
    ctx.dirty = true
  elseif key == "1" then ctx.hub_tab = "domestic"; ctx.dirty = true
  elseif key == "2" then ctx.hub_tab = "diplomacy"; ctx.dirty = true
  elseif key == "3" then ctx.hub_tab = "military"; ctx.dirty = true
  elseif key == "4" then ctx.hub_tab = "court"; ctx.dirty = true
  elseif key == "5" then ctx.hub_tab = "missions"; ctx.dirty = true
  elseif key == "r" or key == "R" or (key == "Enter" and ctx.hub_tab == "domestic") then
    ctx.mode = "detail"
    ctx.dirty = true
  elseif key == "Enter" then
    if ctx.hub_tab == "diplomacy" then ctx.mode = "diplo_screen"; ctx.diplo_idx = ctx.diplo_idx or 1
    elseif ctx.hub_tab == "military" then ctx.mode = "war_screen"; ctx.war_idx = ctx.war_idx or 1
    elseif ctx.hub_tab == "court" then ctx.mode = "estates_screen"; ctx.estate_idx = ctx.estate_idx or 1
    elseif ctx.hub_tab == "missions" then ctx.mode = "missions_screen"; ctx.mission_idx = ctx.mission_idx or 1
    else ctx.mode = "detail" end
    ctx.dirty = true
  elseif key == "Home" then
    M.reset_map_pan(ctx)
    set_msg(ctx, "지도 시점을 중앙으로 복귀했습니다.", "info")
  elseif key == "j" or key == "J" then
    ctx.mode = "notif_feed"
    ctx.notif_scroll = 0
    set_msg(ctx, "알림 기록 피드 (↑↓/휠 스크롤, ESC 지도)", "info")
  elseif key == "o" or key == "O" then
    ctx.mode = "settings"
    ctx.settings_idx = ctx.settings_idx or 1
    set_msg(ctx, "설정 · 저장/불러오기 (↑↓ 선택, Enter 변경, ESC 지도)", "info")
  elseif key == "z" or key == "Z" then
    ctx.mode = "inst_screen"; ctx.inst_idx = ctx.inst_idx or 1; ctx.dirty = true
  elseif key == "t" or key == "T" then
    ctx.mode = "family_screen"
    ctx.family_tab = ctx.family_tab or "heirs"
    ctx.family_idx = ctx.family_idx or 1
    set_msg(ctx, "가문 · 혼인 · 야심 · 서사 (←→탭, ↑↓선택, 1/2/Enter 실행, ESC 지도)", "info")
  elseif key == "p" or key == "P" then
    ctx.mode = "policy"; ctx.policy_idx = ctx.policy_idx or 1; ctx.dirty = true
  elseif key == "j" or key == "J" then
    ctx.mode = "notif_feed"; ctx.notif_scroll = 0; ctx.dirty = true
  elseif key == "o" or key == "O" then
    ctx.mode = "settings"; ctx.settings_idx = ctx.settings_idx or 1; ctx.dirty = true
  elseif key == "w" or key == "W" then
    local cur = M.cur_city(ctx)
    local asgs = ctx.engine and ctx.engine.assignments
    if cur and asgs and asgs.auto_assign_faction then
      local n = asgs.auto_assign_faction(ctx.st, ctx.st.player_faction, { city_id = cur.id })
      set_msg(ctx, string.format("%s 유휴 장수 자동 임무 배정 (%d명)", cur.name, n), "ok")
    end
  elseif key == "Space" or key == "n" then
    M.request_end_turn(ctx)
  elseif key == "Escape" or key == "u" or key == "U" then
    ctx.mode = "map"
    ctx.dirty = true
  end
end

local function war_factions(ctx)
  local st = ctx and ctx.st
  if not st or not st.factions then return {} end
  local out = {}
  local pf = st.player_faction
  for _, f in ipairs(st.factions) do
    if f.id ~= pf then
      local cities = ctx.engine and ctx.engine.state and ctx.engine.state.faction_cities(st, f.id) or {}
      if #cities > 0 then out[#out + 1] = f end
    end
  end
  return out
end

local function estates_rows(ctx)
  local est = ctx and ctx.engine and ctx.engine.estates
  local st = ctx and ctx.st
  if not st or not est or type(est.list) ~= "function" then return {} end
  local ok, list = pcall(est.list, st, st.player_faction)
  if ok and type(list) == "table" then return list end
  return {}
end

local function missions_rows(ctx)
  local mis = ctx and ctx.engine and ctx.engine.missions
  local st = ctx and ctx.st
  if not st or not mis or type(mis.list) ~= "function" then return {} end
  local ok, list = pcall(mis.list, st, st.player_faction)
  if ok and type(list) == "table" then return list end
  return {}
end

local function inst_rows(ctx)
  local inst = ctx and ctx.engine and ctx.engine.institutions
  local st = ctx and ctx.st
  if not st or not inst or type(inst.list) ~= "function" then return {} end
  local ok, list = pcall(inst.list, st, st.player_faction)
  if ok and type(list) == "table" then return list end
  return {}
end

function M.pan_map(ctx, dx, dy)
  if not ctx then return false end
  local ox = (ctx.map_ox or 0) + (tonumber(dx) or 0)
  local oy = (ctx.map_oy or 0) + (tonumber(dy) or 0)
  ctx.map_ox = math.max(-48, math.min(48, ox))
  ctx.map_oy = math.max(-48, math.min(48, oy))
  ctx.dirty = true
  return true
end

function M.reset_map_pan(ctx)
  if not ctx then return false end
  ctx.map_ox = 0
  ctx.map_oy = 0
  ctx.map_dragging = false
  ctx.dirty = true
  return true
end

local function handle_notif_feed_key(ctx, key)
  local max_lines = (ctx.st and type(ctx.st.logs) == "table") and #ctx.st.logs or 0
  local max_scroll = math.max(0, max_lines - 11)
  ctx.notif_scroll = math.max(0, math.min(max_scroll, ctx.notif_scroll or 0))
  if key == "ArrowUp" then
    ctx.notif_scroll = math.min(max_scroll, ctx.notif_scroll + 1); ctx.dirty = true
  elseif key == "ArrowDown" then
    ctx.notif_scroll = math.max(0, ctx.notif_scroll - 1); ctx.dirty = true
  elseif key == "Escape" or key == "j" or key == "J" then
    ctx.mode = "map"; ctx.dirty = true
  end
end

local function handle_settings_key(ctx, key)
  ctx.settings_idx = math.max(1, math.min(5, ctx.settings_idx or 1))
  if key == "ArrowUp" then
    ctx.settings_idx = (ctx.settings_idx > 1) and (ctx.settings_idx - 1) or 5; ctx.dirty = true
  elseif key == "ArrowDown" then
    ctx.settings_idx = (ctx.settings_idx < 5) and (ctx.settings_idx + 1) or 1; ctx.dirty = true
  elseif key == "Enter" or key == "Space" or key == " " then
    local idx = ctx.settings_idx
    if idx == 1 then
      ctx.st.settings = ctx.st.settings or {}
      local cur = (ctx.st.settings.scene_art ~= false)
      ctx.st.settings.scene_art = not cur
      set_msg(ctx, "삽화 표시: " .. (ctx.st.settings.scene_art and "켜짐" or "꺼짐"), "ok")
    elseif idx == 2 then
      local sp = (ctx.anim_speed == nil) and 1 or ctx.anim_speed
      ctx.anim_speed = (sp == 1) and 2 or ((sp == 2) and 0 or 1)
      set_msg(ctx, "전황 연출 속도: " .. ((ctx.anim_speed == 0) and "스킵" or (tostring(ctx.anim_speed) .. "x")), "ok")
    elseif idx == 3 then
      ctx.idle_confirm = (ctx.idle_confirm == false) and true or false
      set_msg(ctx, "유휴 장수 확인: " .. (ctx.idle_confirm and "켜짐" or "꺼짐"), "ok")
    elseif idx == 4 then
      M.exec_action(ctx, "save")
    elseif idx == 5 then
      M.exec_action(ctx, "load")
    end
    ctx.dirty = true
  elseif key == "Escape" or key == "o" or key == "O" then
    ctx.mode = "map"
    ctx.dirty = true
  end
end

local FAMILY_TABS = { "heirs", "marriage", "ambition", "chains" }

local function handle_family_screen_key(ctx, key)
  local st = ctx.st
  local pf = st and st.player_faction
  ctx.family_tab = ctx.family_tab or "heirs"
  ctx.family_idx = math.max(1, ctx.family_idx or 1)
  local tab = ctx.family_tab

  if key == "Escape" or key == "t" or key == "T" then
    ctx.mode = "map"; ctx.dirty = true; return
  elseif key == "Tab" or key == "ArrowRight" then
    local pi = 1
    for i, tid in ipairs(FAMILY_TABS) do if tid == tab then pi = i; break end end
    ctx.family_tab = FAMILY_TABS[(pi % #FAMILY_TABS) + 1]
    ctx.family_idx = 1; ctx.dirty = true; return
  elseif key == "ArrowLeft" then
    local pi = 1
    for i, tid in ipairs(FAMILY_TABS) do if tid == tab then pi = i; break end end
    ctx.family_tab = FAMILY_TABS[((pi - 2) % #FAMILY_TABS) + 1]
    ctx.family_idx = 1; ctx.dirty = true; return
  elseif key == "p" or key == "P" then
    if tab == "heirs" then
      local fam = ctx.engine and ctx.engine.family
      if fam and fam.pacify_civil_war and st and pf then
        local ok, res = fam.pacify_civil_war(st, pf, 500)
        set_msg(ctx, ok and "군자금 500 투입: 내전 조기 평정! (명분 +12)" or tostring(res), ok and "ok" or "err")
        ctx.dirty = true
      end
    end
  elseif key == "ArrowUp" then
    ctx.family_idx = math.max(1, ctx.family_idx - 1); ctx.dirty = true; return
  elseif key == "ArrowDown" then
    local max_idx = 9
    if tab == "chains" then
      local ec = ctx.engine and ctx.engine.event_chains
      local cat = (ec and ec.catalog) and ec.catalog() or {}
      if #cat > max_idx then max_idx = #cat end
    elseif tab == "heirs" then
      local fam = ctx.engine and ctx.engine.family
      local list = (fam and fam.heirs and st and pf) and fam.heirs(st, pf) or {}
      if #list > max_idx then max_idx = #list end
    elseif tab == "ambition" then
      local amb = ctx.engine and ctx.engine.ambition
      local list = (amb and amb.at_risk and st and pf) and amb.at_risk(st, pf, 0) or {}
      if #list > max_idx then max_idx = #list end
    elseif tab == "marriage" then
      local mar = ctx.engine and ctx.engine.marriage
      local is_other = (ctx.marriage_scope == "other")
      local cands = (mar and mar.candidates and st and pf)
        and mar.candidates(st, pf, is_other and { gender = "F", other_factions = true } or { gender = "F", same_faction = true }) or {}
      if #cands > max_idx then max_idx = #cands end
    end
    ctx.family_idx = math.min(max_idx, ctx.family_idx + 1); ctx.dirty = true; return
  end

  if key == "1" or key == "Enter" then
    if tab == "heirs" then
      local fam = ctx.engine and ctx.engine.family
      local list = (fam and fam.heirs and st and pf) and fam.heirs(st, pf) or {}
      local row = list[math.min(ctx.family_idx, math.max(1, #list))]
      if row and fam.attempt_usurp then
        local ok, res = fam.attempt_usurp(st, pf, row.id)
        set_msg(ctx, ok and ("찬탈 발발: " .. tostring(res and res.claimant_name or row.id)) or tostring(res), ok and "ok" or "err")
      end
    elseif tab == "marriage" then
      local mar = ctx.engine and ctx.engine.marriage
      if mar and st and pf then
        local is_other = (ctx.marriage_scope == "other")
        local fc = mar.candidates(st, pf, is_other and { gender = "F", other_factions = true } or { gender = "F", same_faction = true })
        local mc = mar.candidates(st, pf, { gender = "M", same_faction = true })
        local f_pick = fc[math.min(ctx.family_idx, math.max(1, #fc))]
        if f_pick then
          local chosen = nil
          for _, mg in ipairs(mc) do
            if mar.can_marry(st, mg.id, f_pick.id) then chosen = mg; break end
          end
          if chosen then
            local ok, res = mar.propose(st, chosen.id, f_pick.id, { dowry = is_other and 300 or 200, force = is_other })
            set_msg(ctx, ok and ("혼인 성사: " .. (chosen.name or "") .. " ↔ " .. (f_pick.name or "") .. (res and res.alliance_formed and " [동맹]" or "")) or tostring(res), ok and "ok" or "err")
          else
            set_msg(ctx, "혼인 가능한 배우자 후보 없음", "err")
          end
        end
      end
    elseif tab == "ambition" then
      local amb = ctx.engine and ctx.engine.ambition
      local list = (amb and amb.at_risk and st and pf) and amb.at_risk(st, pf, 0) or {}
      local row = list[math.min(ctx.family_idx, math.max(1, #list))]
      if row and amb.reward then
        local ok, res = amb.reward(st, row.id, 200)
        set_msg(ctx, ok and ("포상 완료: " .. tostring(row.name or row.id)) or tostring(res), ok and "ok" or "err")
      end
    elseif tab == "chains" then
      local ec = ctx.engine and ctx.engine.event_chains
      if ec and st then
        local act = ec.active(st)
        if act and #act > 0 then
          local ok, res = ec.choose(st, act[1].chain_id, 1)
          set_msg(ctx, ok and (res.completed and "연쇄 서사 완결!" or "다음 단계로 진행") or tostring(res), ok and "ok" or "err")
        else
          local cat = ec.catalog()
          local pick = cat[math.min(ctx.family_idx, math.max(1, #cat))]
          if pick then
            local ok, res = ec.start(st, pick.id, { faction_id = pf })
            set_msg(ctx, ok and ("연쇄 서사 시작: " .. (pick.title or pick.id)) or tostring(res), ok and "ok" or "err")
          end
        end
      end
    end
    ctx.dirty = true
  elseif key == "2" then
    if tab == "heirs" then
      local fam = ctx.engine and ctx.engine.family
      local list = (fam and fam.heirs and st and pf) and fam.heirs(st, pf) or {}
      local row = list[math.min(ctx.family_idx, math.max(1, #list))]
      if row and fam.grant_claim then
        fam.grant_claim(st, pf, row.id, 15, "조정 추대")
        set_msg(ctx, "명분 부여(+15): " .. tostring(row.gen and row.gen.name or row.id), "ok")
      end
    elseif tab == "marriage" then
      local mar = ctx.engine and ctx.engine.marriage
      local act = (mar and mar.list and st and pf) and mar.list(st, pf) or {}
      if act and #act > 0 then
        local ok = mar.divorce(st, act[1].a_id)
        set_msg(ctx, ok and "혼인 파기 완료" or "파기 실패", ok and "ok" or "err")
      end
    elseif tab == "chains" then
      local ec = ctx.engine and ctx.engine.event_chains
      local act = (ec and ec.active and st) and ec.active(st) or {}
      if act and #act > 0 then
        local ok, res = ec.choose(st, act[1].chain_id, 2)
        set_msg(ctx, ok and (res.completed and "연쇄 서사 완결!" or "다음 단계로 진행") or tostring(res), ok and "ok" or "err")
      end
    end
    ctx.dirty = true
  elseif key == "3" and tab == "marriage" then
    ctx.marriage_scope = (ctx.marriage_scope == "other") and "same" or "other"
    ctx.family_idx = 1
    set_msg(ctx, (ctx.marriage_scope == "other") and "타국 동맹 혼인 후보 표시" or "자국 혼인 후보 표시", "info")
    ctx.dirty = true
  end
end

local function handle_inst_screen_key(ctx, key)
  local list = inst_rows(ctx)
  local n = #list
  ctx.inst_idx = math.max(1, math.min(math.max(1, n), ctx.inst_idx or 1))
  local cur_i = list[ctx.inst_idx]
  local inst = ctx.engine and ctx.engine.institutions
  local pf = ctx.st and ctx.st.player_faction
  if key == "ArrowUp" then
    if n > 0 then ctx.inst_idx = (ctx.inst_idx > 1) and (ctx.inst_idx - 1) or n; ctx.dirty = true end
  elseif key == "ArrowDown" then
    if n > 0 then ctx.inst_idx = (ctx.inst_idx < n) and (ctx.inst_idx + 1) or 1; ctx.dirty = true end
  elseif (key == "1" or key == "Enter") and cur_i and inst and inst.embrace then
    local ok, msg = inst.embrace(ctx.st, pf, cur_i.id)
    set_msg(ctx, tostring(msg or (ok and "제도 수용 완료!" or "수용 조건 미달")), ok and "ok" or "err")
  elseif key == "Escape" or key == "z" or key == "Z" then
    ctx.mode = "map"
    ctx.dirty = true
  end
end

local function handle_missions_screen_key(ctx, key)
  local list = missions_rows(ctx)
  local n = #list
  ctx.mission_idx = math.max(1, math.min(math.max(1, n), ctx.mission_idx or 1))
  local cur_m = list[ctx.mission_idx]
  local mis = ctx.engine and ctx.engine.missions
  local pf = ctx.st and ctx.st.player_faction
  if key == "ArrowUp" then
    if n > 0 then ctx.mission_idx = (ctx.mission_idx > 1) and (ctx.mission_idx - 1) or n; ctx.dirty = true end
  elseif key == "ArrowDown" then
    if n > 0 then ctx.mission_idx = (ctx.mission_idx < n) and (ctx.mission_idx + 1) or 1; ctx.dirty = true end
  elseif (key == "1" or key == "Enter") and cur_m and mis and mis.claim then
    local ok, msg = mis.claim(ctx.st, pf, cur_m.id)
    set_msg(ctx, tostring(msg or (ok and "미션 보상 수령!" or "아직 달성하지 못했습니다.")), ok and "ok" or "err")
  elseif key == "Escape" or key == "k" or key == "K" then
    ctx.mode = "map"
    ctx.dirty = true
  end
end

local function handle_estates_screen_key(ctx, key)
  local list = estates_rows(ctx)
  local n = #list
  ctx.estate_idx = math.max(1, math.min(math.max(1, n), ctx.estate_idx or 1))
  local cur_e = list[ctx.estate_idx]
  local est = ctx.engine and ctx.engine.estates
  local pf = ctx.st and ctx.st.player_faction
  if key == "ArrowUp" or key == "k" then
    if n > 0 then ctx.estate_idx = (ctx.estate_idx > 1) and (ctx.estate_idx - 1) or n; ctx.dirty = true end
  elseif key == "ArrowDown" or key == "j" then
    if n > 0 then ctx.estate_idx = (ctx.estate_idx < n) and (ctx.estate_idx + 1) or 1; ctx.dirty = true end
  elseif key == "1" and cur_e and est and est.grant_privilege then
    local priv = (cur_e.privileges and cur_e.privileges[1] and cur_e.privileges[1].id) or "tax_relief"
    local ok, msg = est.grant_privilege(ctx.st, pf, cur_e.id, priv)
    set_msg(ctx, tostring(msg or (ok and "특권 부여 완료" or "특권 부여 불가")), ok and "ok" or "err")
  elseif key == "2" and cur_e and est and est.revoke_privilege then
    local granted = est.granted_list and est.granted_list(ctx.st, pf, cur_e.id) or {}
    local priv = granted[1] and (granted[1].id or granted[1])
    if priv then
      local ok, msg = est.revoke_privilege(ctx.st, pf, cur_e.id, priv)
      set_msg(ctx, tostring(msg or (ok and "특권 회수 완료" or "회수 불가")), ok and "ok" or "err")
    else
      set_msg(ctx, "회수할 특권이 없습니다.", "info")
    end
  elseif key == "3" and cur_e and est and est.adjust then
    est.adjust(ctx.st, pf, cur_e.id, 8, 4)
    set_msg(ctx, string.format("%s 우대 (충성 +8, 영향 +4)", cur_e.name or cur_e.id), "ok")
  elseif key == "Escape" or key == "e" or key == "E" then
    ctx.mode = "map"
    ctx.dirty = true
  end
end

local function handle_diplo_screen_key(ctx, key)
  local facs = war_factions(ctx)
  local n = #facs
  ctx.diplo_idx = math.max(1, math.min(math.max(1, n), ctx.diplo_idx or 1))
  local target = facs[ctx.diplo_idx]
  local dip = ctx.engine and ctx.engine.diplomacy
  local pf = ctx.st and ctx.st.player_faction
  if key == "ArrowUp" or key == "k" then
    if n > 0 then ctx.diplo_idx = (ctx.diplo_idx > 1) and (ctx.diplo_idx - 1) or n; ctx.dirty = true end
  elseif key == "ArrowDown" or key == "j" then
    if n > 0 then ctx.diplo_idx = (ctx.diplo_idx < n) and (ctx.diplo_idx + 1) or 1; ctx.dirty = true end
  elseif key == "1" and target and dip and dip.propose_alliance then
    local ok, msg = dip.propose_alliance(ctx.st, pf, target.id)
    set_msg(ctx, tostring(msg or (ok and "동맹 체결!" or "동맹 거절")), ok and "ok" or "err")
  elseif key == "2" and target and dip and dip.send_gift then
    local ok, msg = dip.send_gift(ctx.st, pf, target.id, 300)
    set_msg(ctx, tostring(msg or (ok and "선물 전달 (금 300)" or "선물 불가")), ok and "ok" or "err")
  elseif key == "3" and target and dip and dip.propose_truce then
    local ok, msg = dip.propose_truce(ctx.st, pf, target.id)
    set_msg(ctx, tostring(msg or (ok and "휴전 체결!" or "휴전 거절")), ok and "ok" or "err")
  elseif key == "4" and target and dip and dip.break_alliance then
    local ok, msg = dip.break_alliance(ctx.st, pf, target.id)
    set_msg(ctx, tostring(msg or (ok and "동맹 파기" or "동맹 아님")), ok and "ok" or "err")
  elseif key == "Escape" or key == "y" or key == "Y" then
    ctx.mode = "map"
    ctx.dirty = true
  end
end

local function handle_war_screen_key(ctx, key)
  local facs = war_factions(ctx)
  local n = #facs
  ctx.war_idx = math.max(1, math.min(math.max(1, n), ctx.war_idx or 1))
  local target = facs[ctx.war_idx]
  local war = ctx.engine and ctx.engine.war
  local pf = ctx.st and ctx.st.player_faction
  if key == "ArrowUp" or key == "k" then
    if n > 0 then ctx.war_idx = (ctx.war_idx > 1) and (ctx.war_idx - 1) or n; ctx.dirty = true end
  elseif key == "ArrowDown" or key == "j" then
    if n > 0 then ctx.war_idx = (ctx.war_idx < n) and (ctx.war_idx + 1) or 1; ctx.dirty = true end
  elseif key == "1" and target and war and war.declare then
    local ok, msg = war.declare(ctx.st, pf, target.id, "conquest")
    set_msg(ctx, tostring(msg or (ok and "선전포고!" or "선전포고 불가")), ok and "ok" or "err")
  elseif (key == "2" or key == "3" or key == "4") and target and war and war.negotiate_peace then
    local term = (key == "2") and "white_peace" or ((key == "3") and "tribute" or "cede_city")
    local ok, msg = war.negotiate_peace(ctx.st, pf, target.id, term)
    set_msg(ctx, tostring(msg or (ok and "강화 협상 완료" or "강화 실패")), ok and "ok" or "err")
  elseif key == "Escape" or key == "v" or key == "V" then
    ctx.mode = "map"
    ctx.dirty = true
  end
end

local function handle_annual_key(ctx, key)
  if key == "Enter" or key == "Space" or key == " " or key == "Escape" then
    ctx.phase = "briefing"
    ctx.mode = "briefing"
    ctx.dirty = true
  end
end

local function gallery_all_unlocked(ctx)
  local ok_sa, sa = pcall(require, "data.scene_art")
  if not (ok_sa and type(sa) == "table" and type(sa.list_keys) == "function") then
    return false, 0, 0
  end
  local all_keys = sa.list_keys()
  local seen = (type(ctx.st) == "table" and type(ctx.st.seen_scenes) == "table") and ctx.st.seen_scenes
    or (type(ctx.seen_scenes) == "table" and ctx.seen_scenes or {})
  local cnt = 0
  for _, k in ipairs(all_keys) do
    if seen[k] == true then cnt = cnt + 1 end
  end
  return (#all_keys > 0 and cnt >= #all_keys), cnt, #all_keys
end

local function handle_gallery_key(ctx, key)
  -- S40: 100/100 celebration screen returns to gallery on Escape/Enter/Space/q/Backspace/g/r
  if ctx.gallery_celebrate then
    if key == "Escape" or key == "Enter" or key == "Space" or key == "q" or key == "Backspace"
       or key == "g" or key == "G" or key == "r" or key == "R" then
      ctx.gallery_celebrate = false
      ctx.dirty = true
      set_msg(ctx, "삽화 도감으로 돌아왔습니다.", "info")
    end
    return
  end

  -- S18: Fullscreen '삽화 감상' detail view returns to gallery on Escape/Enter/Space/q/Backspace
  if ctx.gallery_detail then
    if key == "g" or key == "G" or key == "r" or key == "R" then
      local done = gallery_all_unlocked(ctx)
      if done then
        ctx.gallery_detail = false
        ctx.gallery_celebrate = true
        ctx.dirty = true
      end
      return
    end
    if key == "Escape" or key == "Enter" or key == "Space" or key == "q" or key == "Backspace" then
      ctx.gallery_detail = false
      ctx.dirty = true
      set_msg(ctx, "삽화 도감으로 돌아왔습니다.", "info")
    end
    return
  end

  local keys = nil
  local total = 100
  local cats = { "all", "novel", "pair", "domestic", "emergent" }
  local ok_sa, sa = pcall(require, "data.scene_art")
  if ok_sa and type(sa) == "table" then
    if type(sa.list_keys_by_category) == "function" then
      keys = sa.list_keys_by_category(ctx.gallery_cat or "all")
    elseif type(sa.list_keys) == "function" then
      keys = sa.list_keys()
    end
    if type(keys) == "table" and #keys > 0 then
      total = #keys
    end
  end
  local page = tonumber(ctx.gallery_page_size) or 12
  local idx = tonumber(ctx.gallery_idx) or 1
  if key == "Enter" or key == "Space" then
    local sel_idx = ((idx - 1) % total) + 1
    local cur_key = (type(keys) == "table") and keys[sel_idx] or nil
    local seen = (type(ctx.st) == "table" and type(ctx.st.seen_scenes) == "table") and ctx.st.seen_scenes
      or (type(ctx.seen_scenes) == "table" and ctx.seen_scenes or {})
    if cur_key and seen[cur_key] == true then
      ctx.gallery_detail = true
      ctx.dirty = true
    else
      set_msg(ctx, "아직 해금되지 않은 삽화입니다.", "info")
    end
  elseif key == "Tab" or key == "c" or key == "C" or key == "f" or key == "F" then
    local cur = ctx.gallery_cat or "all"
    local cidx = 1
    for i, cid in ipairs(cats) do
      if cid == cur then cidx = i; break end
    end
    ctx.gallery_cat = cats[(cidx % #cats) + 1]
    ctx.gallery_idx = 1
    ctx.dirty = true
  elseif key == "ArrowUp" or key == "w" or key == "k" then
    idx = ((idx - 2) % total) + 1
    ctx.gallery_idx = idx
    ctx.dirty = true
  elseif key == "ArrowDown" or key == "s" or key == "j" then
    idx = (idx % total) + 1
    ctx.gallery_idx = idx
    ctx.dirty = true
  elseif key == "ArrowLeft" or key == "a" or key == "h" or key == "PageUp" then
    idx = idx - page
    if idx < 1 then idx = total end
    ctx.gallery_idx = idx
    ctx.dirty = true
  elseif key == "ArrowRight" or key == "d" or key == "l" or key == "PageDown" then
    idx = idx + page
    if idx > total then idx = 1 end
    ctx.gallery_idx = idx
    ctx.dirty = true
  elseif key == "v" or key == "V" then
    -- S52: Toggle persisted '삽화 표시' (scene_art on/off, default on)
    if type(ctx.st) == "table" then
      if type(ctx.st.settings) ~= "table" then ctx.st.settings = {} end
      local cur = (ctx.st.settings.scene_art ~= false)
      ctx.st.settings.scene_art = not cur
      set_msg(ctx, "삽화 표시: " .. (ctx.st.settings.scene_art and "켜짐" or "꺼짐"), "info")
    else
      if type(ctx.settings) ~= "table" then ctx.settings = {} end
      local cur = (ctx.settings.scene_art ~= false)
      ctx.settings.scene_art = not cur
      set_msg(ctx, "삽화 표시: " .. (ctx.settings.scene_art and "켜짐" or "꺼짐"), "info")
    end
    ctx.dirty = true
  elseif key == "g" or key == "G" or key == "r" or key == "R" then
    local done, cnt, tot = gallery_all_unlocked(ctx)
    if done then
      ctx.gallery_celebrate = true
      ctx.dirty = true
    else
      set_msg(ctx, string.format("모든 삽화 해금 시 열립니다 (%d/%d).", cnt, tot), "info")
    end
  elseif key == "Home" then
    ctx.gallery_idx = 1
    ctx.dirty = true
  elseif key == "End" then
    ctx.gallery_idx = total
    ctx.dirty = true
  elseif key == "Escape" or key == "q" or key == "Backspace" then
    ctx.mode = "start"
    ctx.start_step = "menu"
    ctx.dirty = true
    set_msg(ctx, "메인 메뉴로 돌아왔습니다.", "info")
  end
end

local function handle_start_key(ctx, key)
  local step = ctx.start_step or "menu"
  if step == "menu" then
    if key == "ArrowUp" or key == "w" or key == "k" then
      ctx.title_idx = (((tonumber(ctx.title_idx) or 1) - 2) % 3) + 1
      ctx.dirty = true
    elseif key == "ArrowDown" or key == "s" or key == "j" then
      ctx.title_idx = ((tonumber(ctx.title_idx) or 1) % 3) + 1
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
      elseif ctx.title_idx == 3 then
        ctx.gallery_idx = tonumber(ctx.gallery_idx) or 1
        ctx.mode = "gallery"
        ctx.dirty = true
        set_msg(ctx, "삽화 도감 — [↑/↓] 이동 [←/→] 페이지 [ESC] 복귀", "info")
      else
        ctx.start_step = "scenario"
        set_msg(ctx, "시나리오를 선택하고 Enter를 누르세요 (ESC 복귀).", "info")
      end
    elseif key == "Escape" or key == "q" then
      -- R1-1: Never quit on a single ESC/q press; stay safely on start menu.
      set_msg(ctx, "시작 메뉴입니다. 새 게임 또는 불러오기를 선택하세요.", "info")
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
    elseif key == "Escape" or key == "q" then
      ctx.start_step = "menu"
      set_msg(ctx, "NEW GAME / LOAD GAME 을 선택하세요.", "info")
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
  elseif key == "Escape" or key == "q" then
    ctx.start_step = "scenario"
    set_msg(ctx, "시나리오를 선택하고 Enter를 누르세요 (ESC 복귀).", "info")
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
  elseif key == "Escape" or key == "q" then
    ctx.mode = "start"
    ctx.start_step = "menu"
    set_msg(ctx, "NEW GAME / LOAD GAME 을 선택하세요.", "info")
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
    M.request_end_turn(ctx)
  elseif key == "s" then
    M.exec_action(ctx, "save")
  elseif key == "w" or key == "W" then
    local cur = M.cur_city(ctx)
    local asgs = ctx.engine and ctx.engine.assignments
    if cur and asgs and asgs.auto_assign_faction then
      local n = asgs.auto_assign_faction(ctx.st, ctx.st.player_faction, { city_id = cur.id })
      set_msg(ctx, string.format("%s 유휴 장수 자동 임무 배정 (%d명)", cur.name, n), "ok")
    else
      set_msg(ctx, "담당 배정 기능을 사용할 수 없습니다.", "err")
    end
  elseif key == "Enter" or key == "i" then
    M.exec_action(ctx, "detail")
  elseif key == "m" or key == "M" then
    local modes = { "political", "dev", "troops", "unrest", "diplomacy" }
    local cur_i = 1
    for i, mm in ipairs(modes) do if (ctx.map_mode or "political") == mm then cur_i = i; break end end
    ctx.map_mode = modes[(cur_i % #modes) + 1]
    set_msg(ctx, "지도 모드: " .. ctx.map_mode, "info")
  elseif key == "F1" then ctx.map_mode = "political"; set_msg(ctx, "지도 모드: 정치", "info")
  elseif key == "F2" then ctx.map_mode = "dev"; set_msg(ctx, "지도 모드: 개발", "info")
  elseif key == "F3" then ctx.map_mode = "troops"; set_msg(ctx, "지도 모드: 병력", "info")
  elseif key == "F4" then ctx.map_mode = "unrest"; set_msg(ctx, "지도 모드: 불안", "info")
  elseif key == "F5" then ctx.map_mode = "diplomacy"; set_msg(ctx, "지도 모드: 외교", "info")
  elseif key == "Home" then
    M.reset_map_pan(ctx)
    set_msg(ctx, "지도 시점을 중앙으로 복귀했습니다.", "info")
  elseif key == "j" or key == "J" then
    ctx.mode = "notif_feed"
    ctx.notif_scroll = 0
    set_msg(ctx, "알림 기록 피드 (↑↓/휠 스크롤, ESC 지도)", "info")
  elseif key == "o" or key == "O" then
    ctx.mode = "settings"
    ctx.settings_idx = ctx.settings_idx or 1
    set_msg(ctx, "설정 · 저장/불러오기 (↑↓ 선택, Enter 변경, ESC 지도)", "info")
  elseif key == "z" or key == "Z" then
    ctx.mode = "inst_screen"
    ctx.inst_idx = ctx.inst_idx or 1
    set_msg(ctx, "제도 · 기술 전파 (↑↓ 선택, Enter/1 수용, ESC 지도)", "info")
  elseif key == "t" or key == "T" then
    ctx.mode = "family_screen"
    ctx.family_tab = ctx.family_tab or "heirs"
    ctx.family_idx = ctx.family_idx or 1
    set_msg(ctx, "가문 · 혼인 · 야심 · 서사 (←→탭, ↑↓선택, 1/2/Enter 실행, ESC 지도)", "info")
  elseif key == "k" or key == "K" then
    ctx.mode = "missions_screen"
    ctx.mission_idx = ctx.mission_idx or 1
    set_msg(ctx, "미션 · 결정 (↑↓ 선택, Enter/1 보상수령, ESC 지도)", "info")
  elseif key == "e" or key == "E" then
    ctx.mode = "estates_screen"
    ctx.estate_idx = ctx.estate_idx or 1
    set_msg(ctx, "조정 파벌 · 특권 (↑↓ 선택, 1부여 2회수 3우대, ESC 지도)", "info")
  elseif key == "y" or key == "Y" then
    ctx.mode = "diplo_screen"
    ctx.diplo_idx = ctx.diplo_idx or 1
    set_msg(ctx, "외교 · 포위망 (↑↓ 선택, 1동맹 2선물 3휴전 4파기, ESC 지도)", "info")
  elseif key == "v" or key == "V" then
    ctx.mode = "war_screen"
    ctx.war_idx = ctx.war_idx or 1
    set_msg(ctx, "전쟁 · 강화 화면 (↑↓ 선택, 1선전 2백지 3조공 4할양, ESC 지도)", "info")
  elseif key == "u" or key == "U" then
    ctx.mode = "hub"
    ctx.hub_tab = ctx.hub_tab or "domestic"
    set_msg(ctx, "행동 허브 (1~5/←→ 탭, Enter 이동, Space 턴종료, ESC 지도)", "info")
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
  elseif key == "/" or key == ":" then
    ctx.mode = "cmd"
    ctx.cmd_buf = ""
    set_msg(ctx, "명령 입력 (Enter 실행, Backspace 삭제, ESC 취소)", "info")
  elseif key == "?" or key == "g" or key == "h" or key == "H" then
    M.exec_action(ctx, "help")
  elseif key == "Escape" or key == "q" then
    -- R1-1: Never quit on ESC/q from map; open safe settings/pause menu instead.
    ctx.mode = "settings"
    ctx.settings_idx = ctx.settings_idx or 1
    ctx.dirty = true
    set_msg(ctx, "일시정지 / 설정 메뉴 (ESC: 지도로 복귀)", "info")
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
    ctx.mode = "map"
    ctx.dirty = true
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
    ctx.mode = "map"
    ctx.dirty = true
  end
end

local function first_alive_att_id(tactics, b)
  if not tactics or not b then return nil end
  local ok, list = pcall(tactics.side_units, b, "attacker")
  if ok and type(list) == "table" and list[1] then
    return list[1].id
  end
  return nil
end

local function find_battle_unit(b, unit_id)
  if not b or not b.units then return nil end
  for _, u in ipairs(b.units) do
    if u.id == unit_id then return u end
  end
  return nil
end

local function find_side_general(ctx, b, side)
  if not ctx or not ctx.engine or not ctx.engine.state or not ctx.engine.state.get_general then
    return nil
  end
  if not b or not b.units then return nil end
  for _, u in ipairs(b.units) do
    if u.side == side and u.general_id then
      local ok, g = pcall(ctx.engine.state.get_general, ctx.st, u.general_id)
      if ok and g then return g end
    end
  end
  return nil
end

local function finish_tactical_battle(ctx, b, retreated)
  local tactics = ctx.engine and ctx.engine.tactics
  local msg = retreated and "퇴각하여 지도로 복귀했습니다." or "전투를 종료했습니다."
  local kind = "info"
  local outcome = nil
  if tactics and type(tactics.finish) == "function" and ctx.st and b then
    if not b.over then
      b.over = true
      b.winner = b.winner or "defender"
    end
    local ok, ok_fin, res = pcall(tactics.finish, ctx.st, b)
    if ok and ok_fin and type(res) == "table" then
      if res.captured then
        outcome = "capture"
        msg = string.format("전투 승리! 점령 완료 (잔존 %d명)", res.att_remain or 0)
        kind = "ok"
      elseif res.winner == "attacker" then
        outcome = "win"
        msg = string.format("전투 승리! (잔존 %d명)", res.att_remain or 0)
        kind = "ok"
      elseif retreated then
        outcome = "lose"
        msg = string.format("전투 퇴각 (잔존 %d명 복귀)", res.att_remain or 0)
        kind = "info"
      else
        outcome = "lose"
        msg = string.format("전투 패배 (잔존 %d명 복귀)", res.att_remain or 0)
        kind = "info"
      end
    end
  end
  if outcome and ctx.st then
    local dh = ctx.engine and ctx.engine.dialogue_hooks
    if dh and type(dh.on_battle) == "function" then
      local actor_g = find_side_general(ctx, b, "attacker")
      local peer_g = find_side_general(ctx, b, "defender")
      pcall(dh.on_battle, ctx.st, actor_g, peer_g, outcome)
    end
  end
  ctx.battle = nil
  ctx.battle_unit = nil
  if ctx.st then ctx.st.battle = nil end
  ctx.mode = "map"
  clamp_sel(ctx)
  set_msg(ctx, msg, kind)
  check_gameover(ctx)
end

local function start_tactical_battle(ctx)
  local tactics = ctx.engine and ctx.engine.tactics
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
  if troops < 100 then
    ctx.mode = "map"
    set_msg(ctx, "출진할 병력이 부족합니다.", "err")
    return false
  end
  local gid = best_general_id(ctx, from_city.id, "war") or best_general_id(ctx, from_city.id, "ldr")
  if tactics and type(tactics.start) == "function" then
    local ok, ok_s, b_or_err = pcall(tactics.start, ctx.st, from_city.id, target.id, troops, gid)
    if ok and ok_s and type(b_or_err) == "table" and b_or_err.units and #b_or_err.units > 0 then
      ctx.battle = b_or_err
      ctx.battle_unit = first_alive_att_id(tactics, b_or_err) or b_or_err.units[1].id
      ctx.mode = "battle"
      set_msg(ctx, "전술 전투 시작 (Tab 전환, 방향키 이동, Enter 공격, Space 턴, Esc 퇴각)", "info")
      return true
    end
    ctx.mode = "map"
    set_msg(ctx, tostring((not ok and ok_s) or b_or_err or "전투 시작 실패"), "err")
    return false
  end
  -- Fallback to auto-resolve if tactics module is absent
  return launch_attack(ctx)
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
    start_tactical_battle(ctx)
  elseif key == "a" or key == "A" then
    launch_attack(ctx)
  elseif key == "Escape" then
    ctx.mode = "map"
    set_msg(ctx, "출진을 취소했습니다.", "info")
  end
end

local DETAIL_TASK_KEYS = {
  ["1"] = "develop",
  ["2"] = "commerce",
  ["3"] = "agri",
  ["4"] = "recruit",
  ["5"] = "fortify",
  ["6"] = "order",
  ["7"] = "autonomous",
  t = "autonomous",
  T = "autonomous",
}

local function detail_roster(ctx)
  local cur = M.cur_city(ctx)
  local asgs = ctx.engine and ctx.engine.assignments
  if not cur or not ctx.st or not asgs or type(asgs.get_city_roster) ~= "function" then
    return {}
  end
  local ok, list = pcall(asgs.get_city_roster, ctx.st, cur.id)
  if ok and type(list) == "table" then return list end
  return {}
end

local function detail_selected_ids(ctx, roster)
  local ids = {}
  if type(ctx.detail_multi) == "table" then
    for _, row in ipairs(roster) do
      if ctx.detail_multi[row.general_id] then
        ids[#ids + 1] = row.general_id
      end
    end
  end
  if #ids == 0 then
    local row = roster[ctx.detail_idx or 1]
    if row then ids[1] = row.general_id end
  end
  return ids
end

local function apply_detail_task(ctx, task)
  local cur = M.cur_city(ctx)
  local asgs = ctx.engine and ctx.engine.assignments
  if not cur or not asgs then return false end
  if task == "auto_all" then
    local n = asgs.auto_assign_faction and asgs.auto_assign_faction(ctx.st, ctx.st.player_faction, { city_id = cur.id }) or 0
    ctx.detail_multi = {}
    set_msg(ctx, string.format("%s 유휴 장수 자동 임무 배정 (%d명)", cur.name, n), "ok")
    return true
  end
  local roster = detail_roster(ctx)
  local ids = detail_selected_ids(ctx, roster)
  if #ids == 0 then
    set_msg(ctx, "배치할 장수가 없습니다.", "err")
    return false
  end
  if task == "clear" then
    local cleared = 0
    for _, gid in ipairs(ids) do
      if asgs.unassign_officer and asgs.unassign_officer(ctx.st, gid) then
        cleared = cleared + 1
      end
    end
    ctx.detail_multi = {}
    set_msg(ctx, string.format("%s 임무 해제 (%d명 유휴 전환)", cur.name, cleared), "ok")
    return true
  end
  local assigned, err = asgs.assign_team and asgs.assign_team(ctx.st, cur.id, task, ids) or 0, nil
  if assigned > 0 then
    local fl = asgs.full_label and asgs.full_label(task) or task
    set_msg(ctx, string.format("%s %s 배치 (%d명)", cur.name, fl, assigned), "ok")
    ctx.detail_multi = {}
    return true
  else
    set_msg(ctx, tostring(err or "배치할 수 없습니다."), "err")
    return false
  end
end

local function handle_officer_card_key(ctx, key)
  if key == "Escape" or key == "c" or key == "C" or key == "Enter" then
    ctx.mode = "detail"
    ctx.dirty = true
  elseif key == "f" or key == "F" then
    local st = ctx.st
    local gen = ctx.officer_card_gen
    local amb = ctx.engine and ctx.engine.ambition
    if st and gen and gen.faction_id == st.player_faction and amb and type(amb.reward) == "function" then
      local ok, res = amb.reward(st, gen.id, 200)
      if ok then
        set_msg(ctx, string.format("%s 포상 (금 200 · 총애 %d · 충성 %d)", gen.name or gen.id, res and res.favor or 0, gen.loyalty or 0), "ok")
      else
        set_msg(ctx, "포상 실패: " .. tostring(res or "자금 부족"), "err")
      end
      ctx.dirty = true
    else
      set_msg(ctx, "아군 장수만 포상할 수 있습니다.", "err")
    end
  elseif key == "t" or key == "T" then
    ctx.mode = "family_screen"
    ctx.family_tab = "ambition"
    ctx.family_idx = 1
    ctx.dirty = true
  end
end

local function handle_detail_key(ctx, key)
  local roster = detail_roster(ctx)
  local n = #roster
  if n > 0 then
    ctx.detail_idx = math.max(1, math.min(n, ctx.detail_idx or 1))
  else
    ctx.detail_idx = 1
  end

  if key == "ArrowUp" or key == "k" then
    if n > 0 then
      ctx.detail_idx = (ctx.detail_idx > 1) and (ctx.detail_idx - 1) or n
      ctx.dirty = true
    end
  elseif key == "ArrowDown" or key == "j" then
    if n > 0 then
      ctx.detail_idx = (ctx.detail_idx < n) and (ctx.detail_idx + 1) or 1
      ctx.dirty = true
    end
  elseif key == "Space" or key == " " then
    local row = roster[ctx.detail_idx]
    if row then
      ctx.detail_multi = ctx.detail_multi or {}
      if ctx.detail_multi[row.general_id] then
        ctx.detail_multi[row.general_id] = nil
      else
        local cnt = 0
        for _ in pairs(ctx.detail_multi) do cnt = cnt + 1 end
        if cnt < 3 then
          ctx.detail_multi[row.general_id] = true
        else
          set_msg(ctx, "한 팀에는 최대 3명까지 선택할 수 있습니다.", "err")
        end
      end
      ctx.dirty = true
    end
  elseif DETAIL_TASK_KEYS[key] then
    apply_detail_task(ctx, DETAIL_TASK_KEYS[key])
  elseif key == "0" or key == "u" or key == "U" or key == "Backspace" or key == "Delete" then
    apply_detail_task(ctx, "clear")
  elseif key == "w" or key == "W" then
    apply_detail_task(ctx, "auto_all")
  elseif key == "c" or key == "C" then
    local row = roster[ctx.detail_idx]
    if row and row.general then
      ctx.officer_card_gen = row.general
      ctx.mode = "officer_card"
      ctx.dirty = true
    end
  elseif key == "Escape" or key == "Enter" or key == "i" then
    ctx.detail_multi = {}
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
    ctx.detail_multi = {}
    ctx.mode = "map"
    ctx.dirty = true
  end
end

local function handle_battle_key(ctx, key)
  local b = ctx.battle
  local tactics = ctx.engine and ctx.engine.tactics
  if not b or not tactics then
    ctx.battle = nil
    ctx.mode = "map"
    ctx.dirty = true
    return
  end

  if key == "Escape" or key == "f" then
    finish_tactical_battle(ctx, b, true)
    return
  end

  local att_alive = tactics.side_units(b, "attacker")
  local def_alive = tactics.side_units(b, "defender")
  if b.over or #att_alive == 0 or #def_alive == 0 then
    finish_tactical_battle(ctx, b, false)
    return
  end

  local cur_u = find_battle_unit(b, ctx.battle_unit)
  if not cur_u or cur_u.side ~= "attacker" or (cur_u.hp or 0) <= 0 then
    ctx.battle_unit = att_alive[1].id
    cur_u = att_alive[1]
  end

  if key == "1" or key == "2" or key == "3" or key == "4" or key == "5" then
    local idx = tonumber(key)
    local u = att_alive[idx]
    if u then
      ctx.battle_unit = u.id
      set_msg(ctx, string.format("부대 %d 선택: %s", idx, tostring(u.name or u.id)), "info")
    else
      set_msg(ctx, string.format("부대 %d 없음", idx), "info")
    end
    ctx.dirty = true
  elseif key == "Tab" then
    local pos = 1
    for i, u in ipairs(att_alive) do
      if u.id == ctx.battle_unit then pos = i; break end
    end
    local nxt = att_alive[(pos % #att_alive) + 1]
    ctx.battle_unit = nxt.id
    set_msg(ctx, "선택 부대: " .. tostring(nxt.name or nxt.id), "info")
  elseif key == "ArrowLeft" or key == "ArrowRight" or key == "ArrowUp" or key == "ArrowDown"
      or key == "h" or key == "l" or key == "k" or key == "j" then
    local dx = ((key == "ArrowRight" or key == "l") and 1) or ((key == "ArrowLeft" or key == "h") and -1) or 0
    local dy = ((key == "ArrowDown" or key == "j") and 1) or ((key == "ArrowUp" or key == "k") and -1) or 0
    local nx = (cur_u.x or 0) + dx
    local ny = (cur_u.y or 0) + dy
    if tactics.can_move(b, cur_u, nx, ny) then
      local ok, ok_m = pcall(tactics.move, b, cur_u.id, nx, ny)
      if ok and ok_m then
        set_msg(ctx, string.format("%s 이동 (%d,%d)", cur_u.name or "부대", nx, ny), "info")
      end
    end
    ctx.dirty = true
  elseif key == "Enter" then
    local target = nil
    for _, d in ipairs(def_alive) do
      if tactics.can_attack(b, cur_u, d) then
        target = d
        break
      end
    end
    if target then
      local ok, ok_a, res = pcall(tactics.attack, b, cur_u.id, target.id)
      if ok and ok_a then
        local dmg = type(res) == "table" and res.dmg or 0
        set_msg(ctx, string.format("%s → %s 공격 (%d 피해)", cur_u.name or "아군", target.name or "적", dmg), "ok")
      else
        set_msg(ctx, tostring((not ok and ok_a) or res or "공격 불가"), "err")
      end
    else
      set_msg(ctx, "사거리 내 적 부대 없음", "info")
    end
    ctx.dirty = true
  elseif key == "Space" then
    local ok = pcall(tactics.end_side, b)
    if ok and not b.over and b.side == "defender" then
      local ai_t = ctx.engine and ctx.engine.ai_tactics
      if ai_t and type(ai_t.run_side) == "function" then
        pcall(ai_t.run_side, b, tactics)
      else
        pcall(tactics.end_side, b)
      end
    end
    if ok then
      set_msg(ctx, string.format("%d턴 아군 차례", b.turn or 1), "info")
    end
    local after_att = tactics.side_units(b, "attacker")
    if after_att[1] then
      ctx.battle_unit = after_att[1].id
    end
    ctx.dirty = true
  end

  -- Auto-finish check after any battle action
  if b.over or tactics.alive(b, "attacker") == 0 or tactics.alive(b, "defender") == 0 then
    if not b.over then
      b.over = true
      b.winner = (tactics.alive(b, "defender") == 0) and "attacker" or "defender"
    end
    finish_tactical_battle(ctx, b, false)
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
    ctx.mode = "map"
    ctx.dirty = true
    return
  elseif key == "c" or key == "C" then
    local imp = ctx.engine and ctx.engine.imperial
    if not imp then
      local ok, mod = pcall(require, "engine.imperial")
      if ok and type(mod) == "table" then imp = mod end
    end
    if imp and type(imp.claim) == "function" and ctx.st then
      local fid = ctx.st.player_faction
      local ok, ok_c, res = pcall(imp.claim, ctx.st, fid)
      if ok and ok_c then
        set_msg(ctx, "칭제 선포! 황제로 등극했습니다.", "ok")
      else
        local reason = (not ok and ok_c) or res or "칭제 조건 미달"
        set_msg(ctx, "칭제 불가: " .. tostring(reason), "err")
      end
    else
      set_msg(ctx, "칭제 모듈을 사용할 수 없습니다.", "err")
    end
    ctx.dirty = true
    return
  elseif key == "Tab" then
    if ctx.policy_section == "ideas" then
      ctx.policy_section = "policies"
      set_msg(ctx, "영역 전환: 정책/디시전", "info")
    else
      ctx.policy_section = "ideas"
      ctx.idea_idx = math.max(1, tonumber(ctx.idea_idx) or 1)
      set_msg(ctx, "영역 전환: 세력 아이디어", "info")
    end
    ctx.dirty = true
    return
  end
  if ctx.policy_section == "ideas" then
    local idea_mod = ctx.engine and ctx.engine.ideas
    if not idea_mod then
      local ok, mod = pcall(require, "engine.ideas")
      if ok and type(mod) == "table" then idea_mod = mod end
    end
    local idea_list = {}
    if idea_mod and type(idea_mod.list) == "function" and ctx.st then
      local ok, res = pcall(idea_mod.list, ctx.st, ctx.st.player_faction)
      if ok and type(res) == "table" then idea_list = res end
    end
    local n_i = #idea_list
    if n_i == 0 then return end
    if key == "ArrowUp" or key == "k" or key == "w" then
      local cur = tonumber(ctx.idea_idx) or 1
      ctx.idea_idx = ((cur - 2) % n_i) + 1
      ctx.dirty = true
    elseif key == "ArrowDown" or key == "j" or key == "s" then
      local cur = tonumber(ctx.idea_idx) or 1
      ctx.idea_idx = (cur % n_i) + 1
      ctx.dirty = true
    elseif key == "Enter" or key == "Space" then
      local idx = ((math.floor(tonumber(ctx.idea_idx) or 1) - 1) % n_i) + 1
      local it = idea_list[idx]
      if it and idea_mod and type(idea_mod.unlock) == "function" and ctx.st then
        local ok, ok_u, res = pcall(idea_mod.unlock, ctx.st, ctx.st.player_faction, it.id)
        if ok and ok_u then
          set_msg(ctx, "아이디어 개방: " .. tostring(it.name or it.id), "ok")
        else
          local reason = (not ok and ok_u) or res or "조건 미달"
          set_msg(ctx, "개방 불가: " .. tostring(reason), "err")
        end
      else
        set_msg(ctx, "아이디어 모듈을 사용할 수 없습니다.", "err")
      end
      ctx.dirty = true
    end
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
    ctx.mode = "map"
    ctx.dirty = true
  end
end

local function handle_gameover_key(ctx, key)
  if key == "r" or key == "Enter" or key == "Escape" or key == "q" then
    ctx.mode = "start"
    ctx.start_step = "menu"
    ctx.st = nil
    ctx.battle = nil
    set_msg(ctx, "NEW GAME / LOAD GAME 을 선택하세요.", "info")
  end
end

-- B3: Non-blocking multi-key text command line (accepts letters/digits/space/backspace/enter/escape)
local TEXT_CMD_ALIASES = {
  dev = "develop", develop = "develop", ["개발"] = "develop",
  com = "commerce", commerce = "commerce", ["상업"] = "commerce",
  agri = "agri", farm = "agri", ["농업"] = "agri",
  rec = "recruit", recruit = "recruit", ["징병"] = "recruit",
  fort = "fortify", fortify = "fortify", ["축성"] = "fortify",
  atk = "attack", attack = "attack", ["출진"] = "attack",
  ["end"] = "end_turn", next = "end_turn", turn = "end_turn", end_turn = "end_turn", ["턴"] = "end_turn",
  save = "save", ["저장"] = "save",
  load = "load", ["불러오기"] = "load",
  detail = "detail", info = "detail", ["정보"] = "detail",
  help = "help", ["?"] = "help", ["도움말"] = "help",
  quit = "quit", exit = "quit", ["종료"] = "quit",
}

function M.run_text_command(ctx, raw_line)
  if not ctx then return false, "no ctx" end
  local line = tostring(raw_line or "")
  line = line:match("^%s*(.-)%s*$") or ""
  if line == "" then
    return false, "empty"
  end
  local tok = line:match("^(%S+)") or line
  local low = tok:lower()
  if low == "log" or tok == "기록" then
    ctx.mode = "log"
    ctx.log_scroll = 0
    ctx.log_tab = 1
    set_msg(ctx, "연대기 · 기록 (Tab 분류, ↑/↓ 스크롤, ESC 지도)", "info")
    return true
  elseif low == "policy" or tok == "정책" then
    ctx.mode = "policy"
    ctx.policy_idx = 1
    set_msg(ctx, "정책 · 경제 (↑/↓ 선택, Enter 발동, ESC 복귀)", "info")
    return true
  elseif low == "rel" or low == "relations" or tok == "관계" then
    ctx.mode = "relations"
    ctx.rel_idx = 1
    set_msg(ctx, "인물 관계망 (←/→ 선택, Enter 전기, ESC/R 복귀)", "info")
    return true
  elseif low == "bio" or tok == "전기" then
    ctx.mode = "bio"
    ctx.bio_idx = 1
    set_msg(ctx, "인물 전기 (←/→ 선택, R 관계망, ESC/Enter/B 복귀)", "info")
    return true
  end
  local act = TEXT_CMD_ALIASES[low] or TEXT_CMD_ALIASES[tok]
  if act then
    local ok, res = pcall(M.exec_action, ctx, act)
    if not ok then
      set_msg(ctx, "명령 오류: " .. tostring(res), "err")
      return false, tostring(res)
    end
    return res and true or false
  end
  set_msg(ctx, "알 수 없는 명령: " .. tok, "err")
  return false, "unknown"
end

local function handle_cmd_key(ctx, key)
  local buf = tostring(ctx.cmd_buf or "")
  if key == "Escape" then
    ctx.cmd_buf = ""
    ctx.mode = "map"
    set_msg(ctx, "명령 입력을 취소했습니다.", "info")
    return
  elseif key == "Backspace" then
    if #buf > 0 then
      ctx.cmd_buf = buf:sub(1, #buf - 1)
    end
    ctx.dirty = true
    return
  elseif key == "Enter" or key == "Return" then
    ctx.cmd_buf = ""
    ctx.mode = "map"
    M.run_text_command(ctx, buf)
    ctx.dirty = true
    return
  elseif key == "Space" then
    if #buf < 40 then
      ctx.cmd_buf = buf .. " "
      ctx.dirty = true
    end
    return
  elseif #key == 1 and key:match("^[%w%-%_%?]$") then
    if #buf < 40 then
      ctx.cmd_buf = buf .. key
      ctx.dirty = true
    end
    return
  end
  ctx.dirty = true
end

-- pyro.game.on_key(key, mods, pressed) adapter
function M.on_key(ctx, key, mods, pressed)
  if not ctx or pressed == false then return false end
  if mods and mods.ctrl then
    -- Reserve Ctrl+0 / Ctrl+2 / Ctrl+3 / Ctrl+K and other ctrl chords for pyro host
    return false
  end
  local k = tostring(key or "")
  if ctx.mode == "cmd" then
    handle_cmd_key(ctx, k)
    return true
  end
  if ctx.mode == "start" then
    handle_start_key(ctx, k)
  elseif ctx.mode == "load" then
    handle_load_key(ctx, k)
  elseif ctx.mode == "gallery" then
    handle_gallery_key(ctx, k)
  elseif ctx.mode == "dialogue" then
    handle_dialogue_key(ctx, k)
  elseif ctx.mode == "map" then
    handle_map_key(ctx, k)
  elseif ctx.mode == "attack_select" then
    handle_attack_select_key(ctx, k)
  elseif ctx.mode == "notif_feed" then
    handle_notif_feed_key(ctx, k)
  elseif ctx.mode == "settings" then
    handle_settings_key(ctx, k)
  elseif ctx.mode == "family_screen" then
    handle_family_screen_key(ctx, k)
  elseif ctx.mode == "inst_screen" then
    handle_inst_screen_key(ctx, k)
  elseif ctx.mode == "missions_screen" then
    handle_missions_screen_key(ctx, k)
  elseif ctx.mode == "estates_screen" then
    handle_estates_screen_key(ctx, k)
  elseif ctx.mode == "diplo_screen" then
    handle_diplo_screen_key(ctx, k)
  elseif ctx.mode == "war_screen" then
    handle_war_screen_key(ctx, k)
  elseif ctx.mode == "war_anim" then
    -- Any key skips war-room animation immediately
    local nm = ctx.war_next_mode or "briefing"
    ctx.war_anims = nil
    ctx.war_anim_idx = 1
    ctx.war_anim_t = 0
    ctx.phase = nm
    ctx.mode = nm
    ctx.dirty = true
  elseif ctx.mode == "hub" then
    handle_hub_key(ctx, k)
  elseif ctx.mode == "briefing" then
    handle_briefing_key(ctx, k)
  elseif ctx.mode == "end_confirm" then
    handle_end_confirm_key(ctx, k)
  elseif ctx.mode == "annual" then
    handle_annual_key(ctx, k)
  elseif ctx.mode == "officer_card" then
    handle_officer_card_key(ctx, k)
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

-- S37: Gallery mouse wheel & click handler (tabs, list rows, preview card, detail exit)
local function handle_gallery_mouse(ctx, x, y, button)
  local btn = tostring(button or "")
  if btn == "wheel_up" or btn == "scroll_up" then
    handle_gallery_key(ctx, "ArrowUp")
    return true
  elseif btn == "wheel_down" or btn == "scroll_down" then
    handle_gallery_key(ctx, "ArrowDown")
    return true
  end
  if btn ~= "left" then
    return false
  end
  if ctx.gallery_celebrate then
    ctx.gallery_celebrate = false
    ctx.dirty = true
    return true
  end
  if ctx.gallery_detail then
    ctx.gallery_detail = false
    ctx.dirty = true
    return true
  end

  local mx = tonumber(x) or -1
  local my = tonumber(y) or -1
  local cats = { "all", "novel", "pair", "domestic", "emergent" }

  -- 1. Category tabs row (y=68..86, tx=28, tw=114, gap=4)
  if my >= 68 and my <= 86 then
    local tx = 28
    for _, cid in ipairs(cats) do
      if mx >= tx and mx < tx + 114 then
        ctx.gallery_cat = cid
        ctx.gallery_idx = 1
        ctx.dirty = true
        return true
      end
      tx = tx + 118
    end
  end

  -- Resolve active filtered key list
  local keys = nil
  local total = 100
  local ok_sa, sa = pcall(require, "data.scene_art")
  if ok_sa and type(sa) == "table" and type(sa.list_keys_by_category) == "function" then
    keys = sa.list_keys_by_category(ctx.gallery_cat or "all")
    if type(keys) == "table" and #keys > 0 then total = #keys end
  end
  local page_size = tonumber(ctx.gallery_page_size) or 12
  local cur_idx = (total > 0) and (((tonumber(ctx.gallery_idx) or 1) - 1) % total + 1) or 1
  local page = math.floor((cur_idx - 1) / page_size) + 1
  local first = (page - 1) * page_size + 1
  local seen = (type(ctx.st) == "table" and type(ctx.st.seen_scenes) == "table") and ctx.st.seen_scenes
    or (type(ctx.seen_scenes) == "table" and ctx.seen_scenes or {})

  -- 2. Left list rows (x=28..328, ly=96 + row*23, height=20)
  if mx >= 28 and mx <= 328 and my >= 95 then
    local row = math.floor((my - 95) / 23)
    local target = first + row
    if row >= 0 and row < page_size and target >= 1 and target <= total then
      local tkey = keys and keys[target] or nil
      if target == cur_idx and tkey and seen[tkey] == true then
        ctx.gallery_detail = true
      else
        ctx.gallery_idx = target
      end
      ctx.dirty = true
      return true
    end
  end

  -- 3. Right preview card (x=348..604, y=92..236) opens detail view if unlocked
  if mx >= 348 and mx <= 604 and my >= 92 and my <= 236 then
    local ckey = keys and keys[cur_idx] or nil
    if ckey and seen[ckey] == true then
      ctx.gallery_detail = true
      ctx.dirty = true
      return true
    end
  end

  return false
end

-- pyro.game.on_mouse(x, y, button, pressed, renderer) adapter (M1: full mouse system)
function M.on_mouse(ctx, x, y, button, pressed, renderer)
  if not ctx then return false end
  local btn = tostring(button or "")
  local mx = tonumber(x) or -1
  local my = tonumber(y) or -1

  -- Hover tracking (non-button motion or pressed == nil)
  if btn == "move" or btn == "motion" or btn == "none" or (btn == "" and pressed == nil) then
    if ctx.map_dragging and ctx.mode == "map" then
      local dx = mx - (ctx.map_drag_x or mx)
      local dy = my - (ctx.map_drag_y or my)
      ctx.map_drag_x = mx
      ctx.map_drag_y = my
      M.pan_map(ctx, dx, dy)
    end
    if renderer and type(renderer.hover_at) == "function" then
      local ok, changed = pcall(renderer.hover_at, renderer, ctx, mx, my)
      return ok and changed and true or false
    end
    return false
  end

  if pressed == false then
    return false
  end

  -- Mouse wheel scrolling across list screens and map city cycling
  if btn == "wheel_up" or btn == "scroll_up" or btn == "wheel_down" or btn == "scroll_down" then
    local up = (btn == "wheel_up" or btn == "scroll_up")
    local dir_key = up and "ArrowUp" or "ArrowDown"
    if ctx.mode == "gallery" then
      return handle_gallery_mouse(ctx, mx, my, btn)
    elseif ctx.mode == "log" then
      handle_log_key(ctx, dir_key)
      return true
    elseif ctx.mode == "policy" then
      handle_policy_key(ctx, dir_key)
      return true
    elseif ctx.mode == "relations" then
      handle_relations_key(ctx, up and "ArrowLeft" or "ArrowRight")
      return true
    elseif ctx.mode == "bio" then
      handle_bio_key(ctx, dir_key)
      return true
    elseif ctx.mode == "detail" then
      handle_detail_key(ctx, dir_key)
      return true
    elseif ctx.mode == "war_screen" then
      handle_war_screen_key(ctx, dir_key)
      return true
    elseif ctx.mode == "diplo_screen" then
      handle_diplo_screen_key(ctx, dir_key)
      return true
    elseif ctx.mode == "estates_screen" then
      handle_estates_screen_key(ctx, dir_key)
      return true
    elseif ctx.mode == "missions_screen" then
      handle_missions_screen_key(ctx, dir_key)
      return true
    elseif ctx.mode == "family_screen" then
      handle_family_screen_key(ctx, dir_key)
      return true
    elseif ctx.mode == "inst_screen" then
      handle_inst_screen_key(ctx, dir_key)
      return true
    elseif ctx.mode == "notif_feed" then
      handle_notif_feed_key(ctx, dir_key)
      return true
    elseif ctx.mode == "hub" then
      handle_hub_key(ctx, up and "ArrowLeft" or "ArrowRight")
      return true
    elseif ctx.mode == "start" then
      handle_start_key(ctx, dir_key)
      return true
    elseif ctx.mode == "load" then
      handle_load_key(ctx, dir_key)
      return true
    elseif ctx.mode == "map" then
      handle_map_key(ctx, up and "ArrowLeft" or "ArrowRight")
      return true
    elseif ctx.mode == "attack_select" then
      handle_attack_select_key(ctx, up and "ArrowLeft" or "ArrowRight")
      return true
    end
    return false
  end

  -- Right-click = universal back / cancel across all screens
  if btn == "right" then
    if ctx.mode == "cmd" then
      handle_cmd_key(ctx, "Escape")
      return true
    elseif ctx.mode == "gallery" then
      handle_gallery_key(ctx, "Escape")
      return true
    elseif ctx.mode == "load" then
      handle_load_key(ctx, "Escape")
      return true
    elseif ctx.mode == "start" then
      if (ctx.start_step or "menu") ~= "menu" then
        handle_start_key(ctx, "Escape")
        return true
      end
      return false
    elseif ctx.mode == "dialogue" then
      handle_dialogue_key(ctx, "Escape")
      return true
    elseif ctx.mode == "attack_select" then
      handle_attack_select_key(ctx, "Escape")
      return true
    elseif ctx.mode == "notif_feed" then
      handle_notif_feed_key(ctx, "Escape")
      return true
    elseif ctx.mode == "settings" then
      handle_settings_key(ctx, "Escape")
      return true
    elseif ctx.mode == "family_screen" then
      handle_family_screen_key(ctx, "Escape")
      return true
    elseif ctx.mode == "inst_screen" then
      handle_inst_screen_key(ctx, "Escape")
      return true
    elseif ctx.mode == "missions_screen" then
      handle_missions_screen_key(ctx, "Escape")
      return true
    elseif ctx.mode == "estates_screen" then
      handle_estates_screen_key(ctx, "Escape")
      return true
    elseif ctx.mode == "diplo_screen" then
      handle_diplo_screen_key(ctx, "Escape")
      return true
    elseif ctx.mode == "war_screen" then
      handle_war_screen_key(ctx, "Escape")
      return true
    elseif ctx.mode == "notif_feed" then
      handle_notif_feed_key(ctx, dir_key)
      return true
    elseif ctx.mode == "hub" then
      handle_hub_key(ctx, "Escape")
      return true
    elseif ctx.mode == "end_confirm" then
      handle_end_confirm_key(ctx, "Escape")
      return true
    elseif ctx.mode == "briefing" then
      handle_briefing_key(ctx, "Enter")
      return true
    elseif ctx.mode == "annual" then
      handle_annual_key(ctx, "Enter")
      return true
    elseif ctx.mode == "officer_card" then
      handle_officer_card_key(ctx, "Escape")
      return true
    elseif ctx.mode == "detail" then
      handle_detail_key(ctx, "Escape")
      return true
    elseif ctx.mode == "relations" then
      handle_relations_key(ctx, "Escape")
      return true
    elseif ctx.mode == "bio" then
      handle_bio_key(ctx, "Escape")
      return true
    elseif ctx.mode == "policy" then
      handle_policy_key(ctx, "Escape")
      return true
    elseif ctx.mode == "log" then
      handle_log_key(ctx, "Escape")
      return true
    elseif ctx.mode == "battle" then
      handle_battle_key(ctx, "Escape")
      return true
    elseif ctx.mode == "help" then
      ctx.mode = "map"
      ctx.dirty = true
      return true
    end
    return false
  end

  if btn ~= "left" then
    return false
  end

  -- Left-click dispatch per screen
  if ctx.mode == "gallery" then
    return handle_gallery_mouse(ctx, mx, my, btn)
  end

  if ctx.mode == "start" then
    local step = ctx.start_step or "menu"
    if step == "menu" then
      local idx = renderer and type(renderer.hit_start_menu) == "function" and renderer:hit_start_menu(mx, my) or nil
      if idx then
        ctx.title_idx = idx
        ctx.anim_t = math.max(ctx.anim_t or 0, ctx.start_grace or 0)
        handle_start_key(ctx, "Enter")
        return true
      end
    elseif step == "scenario" then
      local scenarios = list_scenarios(ctx)
      local row = renderer and type(renderer.hit_scenario) == "function" and renderer:hit_scenario(mx, my, #scenarios) or nil
      if row then
        ctx.scenario_idx = row
        ctx.anim_t = math.max(ctx.anim_t or 0, ctx.start_grace or 0)
        handle_start_key(ctx, "Enter")
        return true
      end
    elseif step == "faction" then
      local factions = list_factions(ctx)
      local hit = renderer and type(renderer.hit_faction) == "function" and renderer:hit_faction(mx, my, #factions) or nil
      if hit == "diff" then
        handle_start_key(ctx, "d")
        return true
      elseif hit == "start" then
        ctx.anim_t = math.max(ctx.anim_t or 0, ctx.start_grace or 0)
        handle_start_key(ctx, "Enter")
        return true
      elseif type(hit) == "number" then
        ctx.start_faction = hit
        ctx.dirty = true
        return true
      end
    end
    return false
  end

  if ctx.mode == "load" then
    if mx >= 460 and mx < 552 and my >= 376 and my <= 400 then
      handle_load_key(ctx, "Escape")
      return true
    end
    local slot = renderer and type(renderer.hit_load_slot) == "function" and renderer:hit_load_slot(mx, my) or nil
    if slot then
      ctx.save_slot_idx = slot
      M.load_slot(ctx, slot)
      return true
    end
    return false
  end

  if ctx.mode == "cmd" then
    if renderer and type(renderer.hit_cmd_bar) == "function" and renderer:hit_cmd_bar(mx, my) then
      return true
    end
    handle_cmd_key(ctx, "Escape")
    return true
  end

  if ctx.mode == "dialogue" then
    local dlg = ctx.st and ctx.st.active_dialogue
    local ccount = (dlg and type(dlg.choices) == "table") and #dlg.choices or 0
    if ccount > 0 and renderer and type(renderer.hit_dialogue_choice) == "function" then
      local ci = renderer:hit_dialogue_choice(mx, my, ccount)
      if ci then
        handle_dialogue_key(ctx, tostring(ci))
        return true
      end
    end
    handle_dialogue_key(ctx, "Enter")
    return true
  end

  if ctx.mode == "log" then
    if mx >= 460 and mx < 620 and my >= 40 and my <= 62 then
      handle_log_key(ctx, "Escape")
      return true
    end
    if renderer and type(renderer.hit_log_tab) == "function" then
      local tab = renderer:hit_log_tab(mx, my)
      if tab then
        ctx.log_tab = tab
        ctx.log_scroll = 0
        ctx.dirty = true
        return true
      end
    end
    return false
  end

  if ctx.mode == "policy" then
    if mx >= 498 and mx < 622 and my >= 39 and my <= 61 then
      handle_policy_key(ctx, "Escape")
      return true
    end
    if renderer and type(renderer.hit_list_row) == "function" then
      local row = renderer:hit_list_row(mx, my, 18, 78, 332, 23, 14)
      if row then
        ctx.policy_section = "policies"
        if ctx.policy_idx == row then
          handle_policy_key(ctx, "Enter")
        else
          ctx.policy_idx = row
          ctx.dirty = true
        end
        return true
      end
      local irow = renderer:hit_list_row(mx, my, 370, 263, 252, 18, 3)
      if irow then
        ctx.policy_section = "ideas"
        if ctx.idea_idx == irow then
          handle_policy_key(ctx, "Enter")
        else
          ctx.idea_idx = irow
          ctx.dirty = true
        end
        return true
      end
    end
    if renderer and type(renderer.hit_policy_tab) == "function" then
      local sec = renderer:hit_policy_tab(mx, my)
      if sec then
        ctx.policy_section = sec
        ctx.dirty = true
        return true
      end
    end
    return false
  end

  if ctx.mode == "relations" then
    if mx >= 308 and mx < 396 and my >= 45 and my <= 65 then
      handle_relations_key(ctx, "Escape")
      return true
    end
    if renderer and type(renderer.hit_relations_node) == "function" then
      local ok, node_i = pcall(renderer.hit_relations_node, renderer, ctx, mx, my)
      if ok and node_i then
        if ctx.rel_idx == node_i then
          handle_relations_key(ctx, "Enter")
        else
          ctx.rel_idx = node_i
          ctx.dirty = true
        end
        return true
      end
    end
    local gens = scope_generals(ctx)
    local row = renderer and type(renderer.hit_list_row) == "function" and renderer:hit_list_row(mx, my, 20, 88, 220, 26, math.min(#gens, 10)) or nil
    if row then
      if ctx.rel_idx == row then
        handle_relations_key(ctx, "Enter")
      else
        ctx.rel_idx = row
        ctx.dirty = true
      end
      return true
    end
    return false
  end

  if ctx.mode == "bio" then
    if mx >= 400 and mx < 500 and my >= 402 and my <= 426 then
      handle_bio_key(ctx, "r")
      return true
    end
    if mx >= 508 and mx < 600 and my >= 402 and my <= 426 then
      handle_bio_key(ctx, "Escape")
      return true
    end
    local gens = scope_generals(ctx)
    local row = renderer and type(renderer.hit_list_row) == "function" and renderer:hit_list_row(mx, my, 20, 88, 190, 26, math.min(#gens, 12)) or nil
    if row then
      ctx.bio_idx = row
      ctx.dirty = true
      return true
    end
    return false
  end

  if ctx.mode == "help" then
    ctx.mode = "map"
    ctx.dirty = true
    return true
  end

  if ctx.mode == "battle" then
    if renderer and type(renderer.hit_battle_action) == "function" then
      local ok, act = pcall(renderer.hit_battle_action, renderer, mx, my)
      if ok and act then
        if act == "next_unit" then handle_battle_key(ctx, "Tab")
        elseif act == "attack" then handle_battle_key(ctx, "Enter")
        elseif act == "end_turn" then handle_battle_key(ctx, "Space")
        elseif act == "retreat" then handle_battle_key(ctx, "Escape") end
        return true
      end
    end
    return false
  end

  if ctx.mode == "notif_feed" then
    if renderer and type(renderer.hit_notif_row) == "function" then
      local ok, line = pcall(renderer.hit_notif_row, renderer, ctx, mx, my)
      if ok and type(line) == "string" and line ~= "" then
        local cname = line:match("^%[(.-)%]")
        if cname then
          for i, c in ipairs(M.player_cities(ctx)) do
            if c.name == cname then
              ctx.sel = i
              ctx.mode = "map"
              set_msg(ctx, cname .. " 도시로 이동했습니다.", "ok")
              ctx.dirty = true
              return true
            end
          end
        end
      end
    end
    handle_notif_feed_key(ctx, "Escape")
    return true
  end

  if ctx.mode == "settings" then
    if renderer and type(renderer.hit_settings) == "function" then
      local ok, idx = pcall(renderer.hit_settings, renderer, mx, my)
      if ok and idx then
        if idx == "close" then
          handle_settings_key(ctx, "Escape")
        else
          ctx.settings_idx = idx
          handle_settings_key(ctx, "Enter")
        end
        return true
      end
    end
    return false
  end

  if ctx.mode == "family_screen" then
    if renderer and type(renderer.hit_family_screen) == "function" then
      local ok, kind, val = pcall(renderer.hit_family_screen, renderer, ctx, mx, my)
      if ok and kind then
        if kind == "tab" then
          ctx.family_tab = val; ctx.family_idx = 1; ctx.dirty = true
        elseif kind == "choice" then
          handle_family_screen_key(ctx, tostring(val))
        elseif kind == "pacify" then
          handle_family_screen_key(ctx, "p")
        elseif kind == "row" then
          ctx.family_idx = val; ctx.dirty = true
        elseif kind == "action" then
          if val == "primary" then handle_family_screen_key(ctx, "1")
          elseif val == "secondary" then handle_family_screen_key(ctx, "2")
          elseif val == "close" then handle_family_screen_key(ctx, "Escape") end
        end
        return true
      end
    end
    return false
  end

  if ctx.mode == "inst_screen" then
    if renderer and type(renderer.hit_inst_screen) == "function" then
      local ok, kind, val = pcall(renderer.hit_inst_screen, renderer, ctx, mx, my)
      if ok and kind then
        if kind == "row" then ctx.inst_idx = val; ctx.dirty = true
        elseif kind == "action" then
          if val == "embrace" then handle_inst_screen_key(ctx, "1")
          elseif val == "close" then handle_inst_screen_key(ctx, "Escape") end
        end
        return true
      end
    end
    return false
  end

  if ctx.mode == "missions_screen" then
    if renderer and type(renderer.hit_missions_screen) == "function" then
      local ok, kind, val = pcall(renderer.hit_missions_screen, renderer, ctx, mx, my)
      if ok and kind then
        if kind == "row" then ctx.mission_idx = val; ctx.dirty = true
        elseif kind == "action" then
          if val == "claim" then handle_missions_screen_key(ctx, "1")
          elseif val == "close" then handle_missions_screen_key(ctx, "Escape") end
        end
        return true
      end
    end
    return false
  end

  if ctx.mode == "estates_screen" then
    if renderer and type(renderer.hit_estates_screen) == "function" then
      local ok, kind, val = pcall(renderer.hit_estates_screen, renderer, ctx, mx, my)
      if ok and kind then
        if kind == "row" then ctx.estate_idx = val; ctx.dirty = true
        elseif kind == "action" then
          if val == "grant" then handle_estates_screen_key(ctx, "1")
          elseif val == "revoke" then handle_estates_screen_key(ctx, "2")
          elseif val == "favor" then handle_estates_screen_key(ctx, "3")
          elseif val == "close" then handle_estates_screen_key(ctx, "Escape") end
        end
        return true
      end
    end
    return false
  end

  if ctx.mode == "diplo_screen" then
    if renderer and type(renderer.hit_diplo_screen) == "function" then
      local ok, kind, val = pcall(renderer.hit_diplo_screen, renderer, ctx, mx, my)
      if ok and kind then
        if kind == "row" then
          ctx.diplo_idx = val
          ctx.dirty = true
        elseif kind == "action" then
          if val == "alliance" then handle_diplo_screen_key(ctx, "1")
          elseif val == "gift" then handle_diplo_screen_key(ctx, "2")
          elseif val == "truce" then handle_diplo_screen_key(ctx, "3")
          elseif val == "break_alliance" then handle_diplo_screen_key(ctx, "4")
          elseif val == "close" then handle_diplo_screen_key(ctx, "Escape") end
        end
        return true
      end
    end
    return false
  end

  if ctx.mode == "war_screen" then
    if renderer and type(renderer.hit_war_screen) == "function" then
      local ok, kind, val = pcall(renderer.hit_war_screen, renderer, ctx, mx, my)
      if ok and kind then
        if kind == "row" then
          ctx.war_idx = val
          ctx.dirty = true
        elseif kind == "action" then
          if val == "declare" then handle_war_screen_key(ctx, "1")
          elseif val == "white_peace" then handle_war_screen_key(ctx, "2")
          elseif val == "tribute" then handle_war_screen_key(ctx, "3")
          elseif val == "cede_city" then handle_war_screen_key(ctx, "4")
          elseif val == "close" then handle_war_screen_key(ctx, "Escape") end
        end
        return true
      end
    end
    return false
  end

  if ctx.mode == "war_anim" then
    -- Any click skips war-room animation immediately
    local nm = ctx.war_next_mode or "briefing"
    ctx.war_anims = nil
    ctx.war_anim_idx = 1
    ctx.war_anim_t = 0
    ctx.phase = nm
    ctx.mode = nm
    ctx.dirty = true
    return true
  end

  if ctx.mode == "hub" then
    if renderer and type(renderer.hit_hub_tab) == "function" then
      local ok, tab = pcall(renderer.hit_hub_tab, renderer, mx, my)
      if ok and tab then
        if tab == "end_turn" then
          M.request_end_turn(ctx)
        elseif tab == "roster" then
          ctx.mode = "detail"
          ctx.dirty = true
        elseif tab == "auto_assign" then
          handle_hub_key(ctx, "w")
        elseif tab == "close" then
          ctx.mode = "map"
          ctx.dirty = true
        else
          ctx.hub_tab = tab
          ctx.dirty = true
        end
        return true
      end
    end
    return false
  end

  if ctx.mode == "briefing" then
    if renderer and type(renderer.hit_briefing_roster) == "function" then
      local ok, hit = pcall(renderer.hit_briefing_roster, renderer, ctx, mx, my)
      if ok and hit then
        handle_briefing_key(ctx, "r")
        return true
      end
    end
    handle_briefing_key(ctx, "Enter")
    return true
  end

  if ctx.mode == "annual" then
    handle_annual_key(ctx, "Enter")
    return true
  end

  if ctx.mode == "end_confirm" then
    if renderer and type(renderer.hit_end_confirm) == "function" then
      local ok, act = pcall(renderer.hit_end_confirm, renderer, mx, my)
      if ok and act then
        if act == "confirm" then handle_end_confirm_key(ctx, "Enter")
        elseif act == "roster" then handle_end_confirm_key(ctx, "r")
        else handle_end_confirm_key(ctx, "Escape") end
        return true
      end
    end
    return false
  end

  if ctx.mode == "officer_card" then
    if renderer and type(renderer.hit_officer_card) == "function" then
      local ok, act = pcall(renderer.hit_officer_card, renderer, mx, my)
      if ok and act == "reward" then
        handle_officer_card_key(ctx, "f")
        return true
      elseif ok and act == "family" then
        handle_officer_card_key(ctx, "t")
        return true
      elseif ok and act == "close" then
        handle_officer_card_key(ctx, "Escape")
        return true
      end
    end
    handle_officer_card_key(ctx, "Escape")
    return true
  end

  if ctx.mode == "detail" then
    if renderer and type(renderer.hit_detail_card_btn) == "function" then
      local ok, hit = pcall(renderer.hit_detail_card_btn, renderer, mx, my)
      if ok and hit then
        handle_detail_key(ctx, "c")
        return true
      end
    end
    if renderer and type(renderer.hit_detail_task) == "function" then
      local ok, task = pcall(renderer.hit_detail_task, renderer, mx, my)
      if ok and task then
        apply_detail_task(ctx, task)
        return true
      end
    end
    if renderer and type(renderer.hit_detail_row) == "function" then
      local ok, row_idx, is_check = pcall(renderer.hit_detail_row, renderer, ctx, mx, my)
      if ok and row_idx then
        local roster = detail_roster(ctx)
        local row = roster[row_idx]
        if row then
          if is_check or ctx.detail_idx == row_idx then
            ctx.detail_idx = row_idx
            ctx.detail_multi = ctx.detail_multi or {}
            if ctx.detail_multi[row.general_id] then
              ctx.detail_multi[row.general_id] = nil
            else
              local cnt = 0
              for _ in pairs(ctx.detail_multi) do cnt = cnt + 1 end
              if cnt < 3 then ctx.detail_multi[row.general_id] = true end
            end
          else
            ctx.detail_idx = row_idx
          end
          ctx.dirty = true
          return true
        end
      end
    end
    ctx.detail_multi = {}
    ctx.mode = "map"
    ctx.dirty = true
    return true
  end

  if ctx.mode == "gameover" then
    if renderer and type(renderer.hit_gameover) == "function" then
      local ok, act = pcall(renderer.hit_gameover, renderer, mx, my)
      if ok and act == "quit" then
        handle_gameover_key(ctx, "q")
        return true
      elseif ok and act == "restart" then
        handle_gameover_key(ctx, "Enter")
        return true
      end
    end
    handle_gameover_key(ctx, "Enter")
    return true
  end

  -- U1d: Persistent top bar buttons (유휴N -> 장수일람, 허브 -> hub, 턴종료 -> end_turn_prompt)
  if (ctx.mode == "map" or ctx.mode == "attack_select") and renderer and type(renderer.hit_top_bar) == "function" then
    local ok, act = pcall(renderer.hit_top_bar, renderer, mx, my)
    if ok and act then
      if act == "idle_roster" then
        ctx.mode = "detail"
        ctx.dirty = true
      elseif act == "hub" then
        ctx.mode = "hub"
        ctx.hub_tab = ctx.hub_tab or "domestic"
        ctx.dirty = true
      elseif act == "end_turn" then
        M.request_end_turn(ctx)
      end
      return true
    end
  end

  -- UX_ENTRY_FLOW: optional 2-screen skippable intro briefing overlay
  if ctx.mode == "map" and (ctx.intro_step or 0) > 0 and renderer and type(renderer.hit_intro_brief) == "function" then
    local ok, act = pcall(renderer.hit_intro_brief, renderer, ctx, mx, my)
    if ok and act then
      if act == "skip" then
        ctx.intro_step = 0
      elseif act == "next" then
        ctx.intro_step = (ctx.intro_step == 1) and 2 or 0
      end
      ctx.dirty = true
      return true
    end
  end

  -- UX_SIDE_QUICKLINKS: clickable EU4 screen shortcuts in side panel
  if (ctx.mode == "map" or ctx.mode == "attack_select") and renderer and type(renderer.hit_side_quicklink) == "function" then
    local ok, act = pcall(renderer.hit_side_quicklink, renderer, mx, my)
    if ok and act then
      if act == "diplo" then ctx.mode = "diplo_screen"; ctx.diplo_idx = ctx.diplo_idx or 1
      elseif act == "war" then ctx.mode = "war_screen"; ctx.war_idx = ctx.war_idx or 1
      elseif act == "estates" then ctx.mode = "estates_screen"; ctx.estate_idx = ctx.estate_idx or 1
      elseif act == "missions" then ctx.mode = "missions_screen"; ctx.mission_idx = ctx.mission_idx or 1 end
      ctx.dirty = true
      return true
    end
  end

  -- UX_MINIMAP: click faction minimap dot to jump to player city
  if (ctx.mode == "map" or ctx.mode == "attack_select") and ctx.st and renderer and type(renderer.hit_minimap) == "function" then
    local ok, cid = pcall(renderer.hit_minimap, renderer, ctx.st, mx, my)
    if ok and cid then
      for i, c in ipairs(M.player_cities(ctx)) do
        if c.id == cid then
          ctx.sel = i
          ctx.dirty = true
          return true
        end
      end
      local target = ctx.engine and ctx.engine.state and ctx.engine.state.get_city(ctx.st, cid)
      if target then
        set_msg(ctx, string.format("%s (%s)", target.name or cid, target.faction_id or "중립"), "info")
        return true
      end
    end
  end

  -- UX_ONBOARDING: dismissible first-turn flow hint banner
  if (ctx.mode == "map" or ctx.mode == "attack_select") and renderer and type(renderer.hit_onboarding_close) == "function" then
    local ok, hit = pcall(renderer.hit_onboarding_close, renderer, ctx, mx, my)
    if ok and hit then
      ctx.onboarding_dismissed = true
      ctx.dirty = true
      return true
    end
  end

  -- UX_SPEED_BAR: speed toggle & quick-save pills
  if (ctx.mode == "map" or ctx.mode == "attack_select") and renderer and type(renderer.hit_speed_bar) == "function" then
    local ok, act = pcall(renderer.hit_speed_bar, renderer, mx, my)
    if ok and act then
      if act == "speed" then
        local sp = (ctx.anim_speed == nil) and 1 or ctx.anim_speed
        ctx.anim_speed = (sp == 1) and 2 or ((sp == 2) and 0 or 1)
        set_msg(ctx, "전황 연출 속도: " .. ((ctx.anim_speed == 0) and "스킵" or (tostring(ctx.anim_speed) .. "x")), "info")
      elseif act == "qsave" then
        M.exec_action(ctx, "save")
      end
      return true
    end
  end

  -- UX_NOTIFICATIONS: clickable alert banners
  if (ctx.mode == "map" or ctx.mode == "attack_select") and renderer and type(renderer.hit_alert) == "function" then
    local ok, al = pcall(renderer.hit_alert, renderer, ctx, mx, my)
    if ok and al then
      if al.city_id then
        for i, c in ipairs(M.player_cities(ctx)) do
          if c.id == al.city_id then ctx.sel = i; break end
        end
      end
      if al.action == "roster" or al.action == "city_detail" then
        ctx.mode = "detail"
      elseif al.action == "family_heirs" then
        ctx.mode = "family_screen"
        ctx.family_tab = "heirs"
        ctx.family_idx = 1
        ctx.dirty = true
        return true
      elseif al.action == "family_chains" then
        ctx.mode = "family_screen"
        ctx.family_tab = "chains"
        ctx.family_idx = 1
        ctx.dirty = true
        return true
      elseif al.action == "family_ambition" then
        ctx.mode = "family_screen"
        ctx.family_tab = "ambition"
        ctx.family_idx = 1
        ctx.dirty = true
        return true
      elseif al.action == "city_unrest" then
        ctx.map_mode = "unrest"
        ctx.mode = "map"
      elseif al.action == "hub_missions" then
        ctx.hub_tab = "missions"
        ctx.mode = "hub"
      else
        ctx.mode = "map"
      end
      ctx.dirty = true
      return true
    end
  end

  -- UX_MAP_MODES: clickable map mode pills
  if (ctx.mode == "map" or ctx.mode == "attack_select") and renderer and type(renderer.hit_map_mode) == "function" then
    local ok, mm = pcall(renderer.hit_map_mode, renderer, mx, my)
    if ok and mm then
      ctx.map_mode = mm
      set_msg(ctx, "지도 모드: " .. mm, "info")
      return true
    end
  end

  -- Map / attack_select bottom command bar buttons
  if renderer and type(renderer.hit_button) == "function" then
    local ok, action = pcall(renderer.hit_button, renderer, mx, my)
    if ok and action then
      M.exec_action(ctx, action)
      return true
    end
  end

  -- Map bottom message strip click opens non-blocking command line
  if ctx.mode == "map" and renderer and type(renderer.hit_cmd_bar) == "function" and renderer:hit_cmd_bar(mx, my) then
    ctx.mode = "cmd"
    ctx.cmd_buf = ""
    set_msg(ctx, "명령 입력 (Enter 실행, Backspace 삭제, ESC 취소)", "info")
    return true
  end

  -- Map / attack_select city marker click
  if (ctx.mode == "map" or ctx.mode == "attack_select") and ctx.st and renderer and type(renderer.hit_city) == "function" then
    local ok, hit = pcall(renderer.hit_city, renderer, ctx.st, mx, my)
    local target_id = (type(hit) == "table") and hit.id or hit
    if ok and target_id then
      local cities = M.player_cities(ctx)
      for i, c in ipairs(cities) do
        if c.id == target_id then
          ctx.sel = i
          ctx.mode = "map"
          ctx.dirty = true
          return true
        end
      end
      -- Clicking an adjacent enemy city opens/targets attack_select
      local targets = M.attack_targets(ctx)
      for ti, t in ipairs(targets) do
        if t.id == target_id then
          ctx.target_idx = ti
          ctx.mode = "attack_select"
          set_msg(ctx, "공격 대상: " .. tostring(t.name or t.id) .. " (Enter 출진, 우클릭/ESC 취소)", "info")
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
  if ctx.mode == "war_anim" then
    local list = ctx.war_anims or {}
    local idx = ctx.war_anim_idx or 1
    local sp = (ctx.anim_speed == nil) and 1 or ctx.anim_speed
    if #list == 0 or idx > #list or sp == 0 then
      local nm = ctx.war_next_mode or "briefing"
      ctx.war_anims = nil
      ctx.phase = nm
      ctx.mode = nm
      ctx.dirty = true
      return true
    end
    ctx.war_anim_t = (ctx.war_anim_t or 0) + d * sp
    ctx.dirty = true
    if ctx.war_anim_t >= 1.2 then
      ctx.war_anim_t = 0
      ctx.war_anim_idx = idx + 1
      if ctx.war_anim_idx > #list then
        local nm = ctx.war_next_mode or "briefing"
        ctx.war_anims = nil
        ctx.phase = nm
        ctx.mode = nm
      end
    end
    return true
  end
  return ctx.dirty
end

return M
