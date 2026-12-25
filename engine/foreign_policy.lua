-- engine/foreign_policy.lua — P24: 지도자 기질(6축 read-only) 기반 외교 성향
-- Traits are strictly READ-ONLY. Never mutates g.traits. Deterministic via st.rng.

local state = require("engine.state")
local pers = require("engine.personality")

local M = {}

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

-- Resolve representative leader general for faction `fid`.
function M.get_leader(st, fid)
  if not st or not fid then return nil end
  local f = state.get_faction(st, fid)
  if f and f.ruler_id then
    local g = state.get_general(st, f.ruler_id)
    if g and g.alive ~= false then return g end
  end
  local best, best_score = nil, -1
  for _, g in ipairs(st.generals or {}) do
    if g.faction_id == fid and g.alive ~= false then
      local s = g.stats or {}
      local score = (s.ldr or 50) + (s.int or 50) + (s.cha or 50)
      if score > best_score or (score == best_score and (best == nil or tostring(g.id) < tostring(best.id))) then
        best, best_score = g, score
      end
    end
  end
  return best
end

-- Compute read-only foreign policy profile from leader's 6 MBTI-like axes.
function M.profile(st, fid)
  local leader = M.get_leader(st, fid)
  local t = pers.get(leader)
  local aggression = clamp(t.dominance * 0.65 + t.daring * 0.35, 0, 100)
  local betrayal_risk = clamp(t.suspicion * 0.45 + t.cold * 0.45 + (100 - t.principle) * 0.35 - 15, 0, 100)
  local honor = clamp(t.principle * 0.85 + (100 - t.suspicion) * 0.15, 0, 100)
  local opportunism = clamp(t.cold * 0.60 + (100 - t.principle) * 0.40, 0, 100)

  local archetype = "균형형"
  if t.dominance >= 70 and aggression >= 65 then
    archetype = "패권형"
  elseif t.suspicion >= 70 then
    archetype = "의심형"
  elseif t.principle >= 72 and betrayal_risk <= 40 then
    archetype = "신의형"
  elseif t.cold >= 70 and opportunism >= 60 then
    archetype = "실리형"
  end

  return {
    faction_id = fid,
    leader_id = leader and leader.id or nil,
    leader_name = leader and leader.name or "군주",
    aggression = math.floor(aggression),
    betrayal_risk = math.floor(betrayal_risk),
    honor = math.floor(honor),
    opportunism = math.floor(opportunism),
    archetype = archetype,
  }
end

-- Relation acceptance modifier for alliance / truce proposals (-25..+25).
-- Positive means easier to accept; negative means harder.
function M.acceptance_mod(st, from_fid, to_fid, kind)
  local p = M.profile(st, to_fid)
  local mod = 0
  if kind == "alliance" then
    mod = mod + math.floor((p.honor - 50) * 0.20)
    mod = mod - math.floor((p.betrayal_risk - 50) * 0.15)
  elseif kind == "truce" then
    mod = mod + math.floor((p.opportunism - 50) * 0.20)
    mod = mod - math.floor((p.aggression - 50) * 0.15)
  end
  local ok_imp, imp = pcall(require, "engine.imperial")
  if ok_imp and type(imp) == "table" and type(imp.diplomacy_mod) == "function" then
    mod = mod + imp.diplomacy_mod(st, from_fid)
  end
  return math.floor(clamp(mod, -25, 25))
end

-- Monthly probability (0..0.5) that faction `a` breaks an active alliance with `b`.
function M.break_chance(st, a, b)
  local p = M.profile(st, a)
  local base = (p.betrayal_risk - 45) * 0.0025 - (p.honor - 50) * 0.0015
  local ok_imp, imp = pcall(require, "engine.imperial")
  if ok_imp and type(imp) == "table" and imp.is_claimant then
    if imp.is_claimant(st, a) and imp.is_claimant(st, b) then
      base = base + 0.12
    end
  end
  return clamp(base, 0, 0.5)
end

function M.should_break_alliance(st, a, b)
  local ok_dip, dip = pcall(require, "engine.diplomacy")
  if not ok_dip or not dip.allied or not dip.allied(st, a, b) then return false end
  local chance = M.break_chance(st, a, b)
  if chance <= 0 then return false end
  local r = (st.rng and st.rng:float()) or 0.5
  return r < chance
end

function M.should_demand_alliance(st, a, b)
  local p = M.profile(st, a)
  if p.aggression < 62 then return false end
  local ok_dip, dip = pcall(require, "engine.diplomacy")
  if not ok_dip or dip.allied(st, a, b) then return false end
  local rel = dip.get_relation(st, a, b)
  return rel >= 20 and rel < 45
end

function M.tick_turn(st)
  if not st or not st.diplomacy then return end
  local ok_dip, dip = pcall(require, "engine.diplomacy")
  if not ok_dip then return end
  local alive = state.alive_factions(st)
  for i = 1, #alive do
    for j = i + 1, #alive do
      local a, b = alive[i].id, alive[j].id
      if dip.allied(st, a, b) then
        if M.should_break_alliance(st, a, b) or M.should_break_alliance(st, b, a) then
          local k = pair_key(a, b)
          if st.diplomacy[k] then
            st.diplomacy[k].alliance = false
            st.diplomacy[k].alliance_until = 0
            dip.add_relation(st, a, b, -20)
            local fa = state.get_faction(st, a)
            local fb = state.get_faction(st, b)
            state.log(st, string.format("[외교] %s-%s 동맹 파기 (지도자 성향)",
              fa and fa.name or a, fb and fb.name or b))
          end
        end
      end
    end
  end
end

return M
