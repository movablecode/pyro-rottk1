-- engine/imperial.lua — P24: 칭제(皇帝) 및 정통성(legitimacy) 시스템
-- Traits are strictly READ-ONLY. Deterministic via st.rng.

local state = require("engine.state")

local M = {}

M.MIN_CITIES = 5
M.MIN_STABILITY = 1
M.MIN_AUTHORITY = 60
M.LEGITIMACY_MIN = 0
M.LEGITIMACY_MAX = 100
M.MAX_EMERGENT_LOG = 60

local function clamp(v, lo, hi)
  v = tonumber(v) or lo
  if v ~= v then return lo end
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

local function default_legitimacy(fid)
  if fid == "shu" or fid == "han" or fid == "liubiao" then
    return 60
  elseif fid == "wei" or fid == "wu" or fid == "yuanshao" then
    return 52
  elseif fid == "yuanshu" or fid == "dongzhuo" then
    return 38
  end
  return 50
end

local function push_emergent(st, faction_id, title, line, action_kind)
  if not st then return end
  st.emergent_log = st.emergent_log or {}
  local f = state.get_faction(st, faction_id)
  local fname = f and f.name or tostring(faction_id or "천하")
  st.emergent_log[#st.emergent_log + 1] = {
    year = st.year or 190,
    month = st.month or 1,
    turn = st.turn_count or 0,
    general_id = f and f.ruler_id or nil,
    general_name = fname,
    action_kind = action_kind or "imperial",
    action_label = title,
    line = line,
  }
  while #st.emergent_log > M.MAX_EMERGENT_LOG do
    table.remove(st.emergent_log, 1)
  end
end

local function get_dip()
  local ok, dip = pcall(require, "engine.diplomacy")
  if ok and type(dip) == "table" then return dip end
  return nil
end

local function get_stability(st, fid)
  local ok, pol = pcall(require, "engine.policy")
  if ok and type(pol) == "table" and type(pol.get_stability) == "function" then
    return pol.get_stability(st, fid)
  end
  if st and st.stability then
    return math.floor(clamp(st.stability[fid] or 0, -3, 3))
  end
  return 0
end

local function find_leader(st, fid)
  local ok, fp = pcall(require, "engine.foreign_policy")
  if ok and type(fp) == "table" and type(fp.get_leader) == "function" then
    return fp.get_leader(st, fid)
  end
  local f = state.get_faction(st, fid)
  if f and f.ruler_id then
    local g = state.get_general(st, f.ruler_id)
    if g and g.alive ~= false then return g end
  end
  for _, g in ipairs(st.generals or {}) do
    if g.faction_id == fid and g.alive ~= false then return g end
  end
  return nil
end

function M.init(st)
  if not st then return end
  if type(st.imperial) ~= "table" then
    st.imperial = {}
  end
  local imp = st.imperial
  if type(imp.legitimacy) ~= "table" then imp.legitimacy = {} end
  if type(imp.claimants) ~= "table" then imp.claimants = {} end
  if type(imp.events_fired) ~= "table" then imp.events_fired = {} end
  for _, f in ipairs(st.factions or {}) do
    if type(imp.legitimacy[f.id]) ~= "number" or imp.legitimacy[f.id] ~= imp.legitimacy[f.id] then
      imp.legitimacy[f.id] = default_legitimacy(f.id)
    end
  end
end

function M.get_legitimacy(st, fid)
  if not st or not fid then return 50 end
  M.init(st)
  return math.floor(clamp(st.imperial.legitimacy[fid] or default_legitimacy(fid), M.LEGITIMACY_MIN, M.LEGITIMACY_MAX))
end

function M.adjust_legitimacy(st, fid, delta, reason)
  if not st or not fid then return 50 end
  M.init(st)
  local before = M.get_legitimacy(st, fid)
  local after = math.floor(clamp(before + (tonumber(delta) or 0), M.LEGITIMACY_MIN, M.LEGITIMACY_MAX))
  st.imperial.legitimacy[fid] = after
  if reason and math.abs(after - before) >= 5 then
    local f = state.get_faction(st, fid)
    local fname = f and f.name or tostring(fid)
    state.log(st, string.format("[정통성] %s 정통성 %d → %d (%s)", fname, before, after, reason))
  end
  return after
end

function M.is_claimant(st, fid)
  if not st or not fid then return false end
  M.init(st)
  return st.imperial.claimants[fid] ~= nil
end

function M.get_emperor(st)
  if not st then return nil end
  M.init(st)
  return st.imperial.emperor
end

function M.compute_authority(st, fid)
  if not st or not fid then return 0 end
  local cities = state.faction_cities(st, fid)
  if #cities == 0 then return 0 end
  local total_troops = 0
  for _, c in ipairs(cities) do
    total_troops = total_troops + (c.troops or 0)
  end
  local officer_count = 0
  for _, g in ipairs(st.generals or {}) do
    if g.faction_id == fid and g.alive ~= false then
      officer_count = officer_count + 1
    end
  end
  local leader = find_leader(st, fid)
  local ldr = leader and leader.stats and leader.stats.ldr or 50
  local cha = leader and leader.stats and leader.stats.cha or 50
  local score = (#cities * 8)
    + math.min(24, officer_count * 2)
    + math.min(20, math.floor(total_troops / 2500))
    + math.floor((ldr + cha) / 10)
  return math.floor(clamp(score, 0, 100))
end

function M.can_claim(st, fid, opts)
  opts = opts or {}
  if not st or not fid then return false, "잘못된 요청입니다." end
  M.init(st)
  local f = state.get_faction(st, fid)
  if not f then return false, "존재하지 않는 세력입니다." end
  local cities = state.faction_cities(st, fid)
  if #cities == 0 then return false, "멸망한 세력입니다." end
  if st.imperial.claimants[fid] then
    return false, "이미 칭제한 세력입니다."
  end
  local min_cities = opts.min_cities or M.MIN_CITIES
  local min_stab = opts.min_stability or M.MIN_STABILITY
  local min_auth = opts.min_authority or M.MIN_AUTHORITY
  local stab = get_stability(st, fid)
  local auth = M.compute_authority(st, fid)
  local info = {
    cities = #cities,
    stability = stab,
    authority = auth,
    min_cities = min_cities,
    min_stability = min_stab,
    min_authority = min_auth,
  }
  if opts.force_historical then
    return true, nil, info
  end
  if #cities < min_cities then
    return false, string.format("도시 부족 (%d/%d)", #cities, min_cities), info
  end
  if stab < min_stab then
    return false, string.format("안정도 부족 (%d/%d)", stab, min_stab), info
  end
  if auth < min_auth then
    return false, string.format("권위 부족 (%d/%d)", auth, min_auth), info
  end
  return true, nil, info
end

function M.claim(st, fid, opts)
  opts = opts or {}
  local ok, reason, info = M.can_claim(st, fid, opts)
  if not ok then return false, reason, info end
  M.init(st)
  local imp = st.imperial
  local f = state.get_faction(st, fid)
  local fname = f and f.name or tostring(fid)
  local title = opts.title or "황제"
  local had_emperor = (imp.emperor ~= nil and imp.emperor ~= fid)

  imp.claimants[fid] = {
    year = st.year or 190,
    month = st.month or 1,
    turn = st.turn_count or 0,
    title = title,
  }
  if not imp.emperor or opts.usurp then
    imp.emperor = fid
  end

  local leg_delta = opts.legitimacy_delta
  if leg_delta == nil then
    leg_delta = had_emperor and 10 or 20
  end
  local new_leg = M.adjust_legitimacy(st, fid, leg_delta, title .. " 등극")

  local dip = get_dip()
  local dip_pen = opts.diplomacy_penalty or (had_emperor and -40 or -25)
  local broken_alliances = {}
  if dip then
    for _, other in ipairs(state.alive_factions(st)) do
      if other.id ~= fid then
        dip.add_relation(st, fid, other.id, dip_pen)
        -- Alliance crisis: rival claimants or steep diplomatic drop destabilizes alliances
        if dip.allied and dip.allied(st, fid, other.id) then
          local should_break = had_emperor
          if not should_break and st.rng and st.rng:float() < 0.45 then
            should_break = true
          end
          if should_break then
            local k = (fid < other.id) and (fid .. "|" .. other.id) or (other.id .. "|" .. fid)
            if st.diplomacy and st.diplomacy[k] then
              st.diplomacy[k].alliance = false
              st.diplomacy[k].alliance_until = 0
              broken_alliances[#broken_alliances + 1] = other.id
            end
          end
        end
      end
    end
  end

  local summary = string.format("%s이(가) %s를 칭했습니다! (정통성 %d, 외교 %d, 동맹 파기 %d건)",
    fname, title, new_leg, dip_pen, #broken_alliances)
  state.log(st, "[칭제] " .. summary)
  push_emergent(st, fid, title .. " 등극", summary, "imperial_claim")

  return true, {
    faction_id = fid,
    title = title,
    emperor = imp.emperor,
    legitimacy = new_leg,
    diplomacy_penalty = dip_pen,
    broken_alliances = broken_alliances,
    had_emperor = had_emperor,
  }
end

function M.rebel_risk_mod(st, fid)
  local leg = M.get_legitimacy(st, fid)
  if leg < 35 then
    return clamp((35 - leg) * 0.007, 0, 0.25)
  elseif leg >= 75 then
    return -clamp((leg - 75) * 0.006, 0, 0.15)
  end
  return 0
end

function M.diplomacy_mod(st, fid)
  local leg = M.get_legitimacy(st, fid)
  return math.floor(clamp((leg - 50) * 0.3, -15, 15))
end

function M.on_capture(st, fid)
  if not st or not fid then return 50 end
  return M.adjust_legitimacy(st, fid, 4, "도시 점령")
end

local function check_historical_events(st)
  local imp = st.imperial
  local year = st.year or 190
  local alive = state.alive_factions(st)
  local alive_map = {}
  for _, f in ipairs(alive) do alive_map[f.id] = true end

  -- 원술 칭제 (197+)
  if year >= 197 and alive_map["yuanshu"] and not imp.events_fired["yuanshu_emperor"] then
    imp.events_fired["yuanshu_emperor"] = true
    if not imp.claimants["yuanshu"] then
      M.claim(st, "yuanshu", {
        force_historical = true,
        title = "황제(중가)",
        legitimacy_delta = -15,
        diplomacy_penalty = -30,
      })
    end
  end

  -- 조조 위왕 진봉 (216+)
  if year >= 216 and alive_map["wei"] and not imp.events_fired["caocao_king_wei"] then
    imp.events_fired["caocao_king_wei"] = true
    M.adjust_legitimacy(st, "wei", 12, "위왕 진봉")
    local dip = get_dip()
    if dip then
      if alive_map["shu"] then dip.add_relation(st, "wei", "shu", -10) end
      if alive_map["wu"] then dip.add_relation(st, "wei", "wu", -10) end
    end
    local msg = "조조가 위왕(魏王)의 작위를 받았습니다. (위 정통성 +12)"
    state.log(st, "[역사] " .. msg)
    push_emergent(st, "wei", "위왕 진봉", msg, "imperial_event")
  end
end

function M.tick_turn(st)
  if not st then return end
  M.init(st)
  check_historical_events(st)

  for _, f in ipairs(state.alive_factions(st)) do
    local stab = get_stability(st, f.id)
    if stab >= 2 and st.rng and st.rng:float() < 0.15 then
      M.adjust_legitimacy(st, f.id, 1)
    elseif stab <= -2 and st.rng and st.rng:float() < 0.20 then
      M.adjust_legitimacy(st, f.id, -1)
    end
    -- Gentle AI stability stabilization when holding a large, authoritative realm
    -- (prevents AI from being permanently stuck at stab=0 and locked out of 칭제).
    local cities_n = #state.faction_cities(st, f.id)
    if f.id ~= st.player_faction and stab < M.MIN_STABILITY then
      if cities_n >= M.MIN_CITIES and M.compute_authority(st, f.id) >= 75 then
        local stab_chance = (cities_n >= 10) and 0.20 or 0.10
        if st.rng and st.rng:float() < stab_chance then
          local okp, pol = pcall(require, "engine.policy")
          if okp and type(pol) == "table" and type(pol.adjust_stability) == "function" then
            pcall(pol.adjust_stability, st, f.id, 1)
            stab = get_stability(st, f.id)
          end
        end
      end
    end
    -- Gentle AI imperial claim attempt if fully qualified
    if f.id ~= st.player_faction and not st.imperial.claimants[f.id] then
      local ok = M.can_claim(st, f.id)
      local claim_chance = (not st.imperial.emperor and cities_n >= 10) and 0.15 or 0.08
      if ok and st.rng and st.rng:float() < claim_chance then
        M.claim(st, f.id)
      end
    end
  end
end

return M
