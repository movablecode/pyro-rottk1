-- engine/diplomacy.lua — M3: relations, alliances, non-aggression, tribute.
--
-- Relations are stored per faction pair in st.relations[fa][fb] = -100..100.
-- Alliances and truces are stored in st.diplomacy with expiry turns.

local state = require("engine.state")

local M = {}

M.REL_MIN = -100
M.REL_MAX = 100
M.ALLIANCE_TURNS = 24
M.TRUCE_TURNS = 12

local function clamp(v, lo, hi)
  v = tonumber(v) or lo
  if v ~= v then return lo end
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

local function pair_key(a, b)
  a = tostring(a or "?")
  b = tostring(b or "?")
  if a < b then return a .. "|" .. b end
  return b .. "|" .. a
end

function M.init(st)
  st.relations = st.relations or {}
  st.diplomacy = st.diplomacy or {}
  for _, a in ipairs(st.factions) do
    for _, b in ipairs(st.factions) do
      if a.id ~= b.id then
        st.relations[pair_key(a.id, b.id)] = st.relations[pair_key(a.id, b.id)] or 0
      end
    end
  end
end

function M.get_relation(st, a, b)
  st.relations = st.relations or {}
  return st.relations[pair_key(a, b)] or 0
end

function M.add_relation(st, a, b, delta)
  st.relations = st.relations or {}
  local k = pair_key(a, b)
  st.relations[k] = clamp((st.relations[k] or 0) + delta, M.REL_MIN, M.REL_MAX)
  return st.relations[k]
end

local function dip(st)
  st.diplomacy = st.diplomacy or {}
  return st.diplomacy
end

function M.allied(st, a, b)
  local d = dip(st)[pair_key(a, b)]
  if not d then return false end
  if d.alliance and (d.alliance_until or 0) >= (st.turn_count or 0) then return true end
  return false
end

function M.truced(st, a, b)
  local d = dip(st)[pair_key(a, b)]
  if not d then return false end
  return (d.truce_until or 0) >= (st.turn_count or 0)
end

-- M61: the AI decides whether to accept the player's proposal.
-- Accept if relation is high enough, or the AI is threatened (truce).
function M.ai_accepts(st, a, b, kind)
  local rel = M.get_relation(st, a, b)
  local mod = 0
  local fp_used = false
  local okfp, fp = pcall(require, "engine.foreign_policy")
  if okfp and type(fp) == "table" and type(fp.acceptance_mod) == "function" then
    local okm, v = pcall(fp.acceptance_mod, st, a, b, kind)
    if okm and type(v) == "number" and v == v then
      mod = clamp(math.floor(v), -25, 25)
      fp_used = true
    end
  end
  -- Fallback: apply imperial legitimacy mod directly only if foreign_policy was unavailable (no double-counting).
  if not fp_used then
    local okimp, imp = pcall(require, "engine.imperial")
    if okimp and type(imp) == "table" and type(imp.diplomacy_mod) == "function" then
      local okm, v = pcall(imp.diplomacy_mod, st, a)
      if okm and type(v) == "number" and v == v then
        mod = clamp(math.floor(v), -15, 15)
      end
    end
  end
  local okid, ideas = pcall(require, "engine.ideas")
  if okid and type(ideas) == "table" and type(ideas.modifiers) == "function" then
    local oki, im = pcall(ideas.modifiers, st, a)
    if oki and type(im) == "table" and type(im.dip_bonus) == "number" and im.dip_bonus == im.dip_bonus then
      mod = mod + math.floor(im.dip_bonus)
    end
  end
  local eff = rel + mod
  if kind == "alliance" then return eff >= 45 end
  if kind == "truce" then return eff >= 15 end
  return true
end

local function find_faction_rep(st, fid)
  if not st or not fid then return nil end
  local f = state.get_faction(st, fid)
  if f and f.ruler_id then
    local g = state.get_general(st, f.ruler_id)
    if g and g.alive ~= false then return g end
  end
  for _, g in ipairs(st.generals or {}) do
    if g.faction_id == fid and g.alive ~= false then
      return g
    end
  end
  return nil
end

local function fire_dip_hook(st, fid, kind)
  local rep_g = find_faction_rep(st, fid)
  if not rep_g then return end
  local okdh, dh = pcall(require, "engine.dialogue_hooks")
  if okdh and type(dh) == "table" and type(dh.on_diplomacy) == "function" then
    pcall(dh.on_diplomacy, st, rep_g, kind)
  end
end

function M.propose_alliance(st, a, b)
  if not st or not a or not b then return false, "잘못된 요청입니다." end
  if a == b then return false, "자기 세력과는 동맹할 수 없습니다." end
  if not state.get_faction(st, a) or not state.get_faction(st, b) then
    return false, "존재하지 않는 세력입니다."
  end
  if (a == st.player_faction or b == st.player_faction) then
    local other = (a == st.player_faction) and b or a
    if not M.ai_accepts(st, st.player_faction, other, "alliance") then
      return false, "상대 세력이 동맹을 거부했습니다."
    end
  end
  local rel = M.get_relation(st, a, b)
  local need = 40
  if rel < need then
    return false, string.format("관계가 우호적이지 않습니다. (관계 %d, 필요 %d)", rel, need)
  end
  if M.allied(st, a, b) then return false, "이미 동맹 중입니다." end
  dip(st)[pair_key(a, b)] = dip(st)[pair_key(a, b)] or {}
  dip(st)[pair_key(a, b)].alliance = true
  dip(st)[pair_key(a, b)].alliance_until = (st.turn_count or 0) + M.ALLIANCE_TURNS
  M.add_relation(st, a, b, 10)
  state.log(st, string.format("동맹 체결: %s ↔ %s (%d턴)", a, b, M.ALLIANCE_TURNS))
  fire_dip_hook(st, a, "ally")
  return true, "동맹을 체결했습니다."
end

-- M48: send a gift (gold) to raise relations. Cost comes from the capital.
function M.send_gift(st, a, b, amount)
  if a == b then return false, "자기 세력에게 선물할 수 없습니다." end
  amount = math.floor(tonumber(amount) or 200)
  if amount < 50 then return false, "최소 50 금 이상 선물해야 합니다." end
  local cap = nil
  for _, c in ipairs(state.faction_cities(st, a)) do cap = c break end
  if not cap then return false, "선물할 금을 가진 도시가 없습니다." end
  if cap.gold < amount then return false, string.format("금이 부족합니다. (필요 %d)", amount) end
  cap.gold = cap.gold - amount
  local gain = math.min(30, math.floor(amount / 40))
  M.add_relation(st, a, b, gain)
  state.log(st, string.format("선물: %s → %s (금 -%d, 관계 +%d)", a, b, amount, gain))
  return true, string.format("선물 — 관계 +%d", gain)
end

function M.propose_truce(st, a, b)
  if not st or not a or not b then return false, "잘못된 요청입니다." end
  if a == b then return false, "자기 세력과는 휴전할 수 없습니다." end
  if not state.get_faction(st, a) or not state.get_faction(st, b) then
    return false, "존재하지 않는 세력입니다."
  end
  if (a == st.player_faction or b == st.player_faction) then
    local other = (a == st.player_faction) and b or a
    if not M.ai_accepts(st, st.player_faction, other, "truce") then
      return false, "상대 세력이 휴전을 거부했습니다."
    end
  end
  if M.truced(st, a, b) then return false, "이미 휴전 중입니다." end
  dip(st)[pair_key(a, b)] = dip(st)[pair_key(a, b)] or {}
  dip(st)[pair_key(a, b)].truce_until = (st.turn_count or 0) + M.TRUCE_TURNS
  M.add_relation(st, a, b, 5)
  state.log(st, string.format("휴전 협정: %s ↔ %s (%d턴)", a, b, M.TRUCE_TURNS))
  fire_dip_hook(st, a, "truce")
  return true, "휴전을 체결했습니다."
end

function M.break_alliance(st, a, b)
  local d = dip(st)[pair_key(a, b)]
  if not d or not d.alliance then return false, "동맹이 아닙니다." end
  d.alliance = false
  d.alliance_until = 0
  M.add_relation(st, a, b, -30)
  state.log(st, string.format("동맹 파기: %s ↔ %s", a, b))
  fire_dip_hook(st, a, "betray")
  return true, "동맹을 파기했습니다."
end

function M.can_attack(st, a, b)
  if not a or not b then return true end
  if M.allied(st, a, b) then return false, "동맹 중인 세력은 공격할 수 없습니다." end
  if M.truced(st, a, b) then return false, "휴전 중인 세력은 공격할 수 없습니다." end
  return true
end

-- AI may send the player an offer: stored in st.offers (list), the UI shows it.
function M.offer(st, from_faction, to_faction, kind)
  st.offers = st.offers or {}
  for _, o in ipairs(st.offers) do
    if o.from == from_faction and o.kind == kind then return false end
  end
  st.offers[#st.offers + 1] = { from = from_faction, to = to_faction, kind = kind }
  return true
end

function M.accept_offer(st, index)
  st.offers = st.offers or {}
  local o = st.offers[index]
  if not o then return false, "제안이 없습니다." end
  table.remove(st.offers, index)
  M.add_relation(st, o.from, o.to, 5)
  if o.kind == "truce" then
    return M.propose_truce(st, o.from, o.to)
  elseif o.kind == "alliance" then
    return M.propose_alliance(st, o.from, o.to)
  end
  return false, "알 수 없는 제안입니다."
end

function M.decline_offer(st, index)
  st.offers = st.offers or {}
  local o = st.offers[index]
  if not o then return false, "제안이 없습니다." end
  table.remove(st.offers, index)
  M.add_relation(st, o.from, o.to, -5)
  return true, "제안을 거절했습니다."
end

-- Monthly drift: relations move toward 0 slowly, alliances/truces expire.
function M.tick(st)
  st.relations = st.relations or {}
  for k, v in pairs(st.relations) do
    if v > 0 then st.relations[k] = math.max(0, v - 1)
    elseif v < 0 then st.relations[k] = math.min(0, v + 1) end
  end
  for _, d in pairs(dip(st)) do
    if d.alliance and (d.alliance_until or 0) < (st.turn_count or 0) then
      d.alliance = false
    end
  end
  -- P53: Gentle AI-to-AI alliance formation when truced/friendly non-player factions share goodwill
  local alive = state.alive_factions(st)
  if #alive >= 2 and st.rng then
    for i = 1, #alive do
      for j = i + 1, #alive do
        local a, b = alive[i].id, alive[j].id
        if a ~= st.player_faction and b ~= st.player_faction and not M.allied(st, a, b) then
          local rel = M.get_relation(st, a, b)
          if M.truced(st, a, b) and rel >= 10 and rel < 45 and st.rng:float() < 0.25 then
            M.add_relation(st, a, b, 3)
            rel = M.get_relation(st, a, b)
          end
          if rel >= 40 and st.rng:float() < 0.18 then
            M.propose_alliance(st, a, b)
          end
        end
      end
    end
  end
end

return M
