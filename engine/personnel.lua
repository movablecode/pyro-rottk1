-- engine/personnel.lua — M3: officer recruitment, loyalty, free officers.
--
-- Free officers (faction_id == nil) sit in a city and can be recruited by the
-- city's owner when loyalty checks pass. Officers also drift in loyalty.

local state = require("engine.state")

local M = {}

local function clamp(v, lo, hi)
  v = tonumber(v) or lo
  if v ~= v then return lo end
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

-- Free officers currently in a city.
function M.free_officers(st, city_id)
  if not st or not st.generals or not city_id then return {} end
  local out = {}
  for _, g in ipairs(st.generals) do
    if g.alive ~= false and g.city_id == city_id and g.faction_id == nil then
      out[#out + 1] = g
    end
  end
  return out
end

-- Try to recruit a free officer into the city's faction.
-- Success = 35 + (ruler cha - 50)/2 + loyalty/4, clamped 10..90 (seeded roll).
function M.recruit(st, general_id, faction_id)
  if not st or not general_id then return false, "잘못된 요청입니다." end
  local g = state.get_general(st, general_id)
  if not g or g.alive == false then return false, "인물이 없습니다." end
  if faction_id ~= nil and not state.get_faction(st, faction_id) then
    return false, "존재하지 않는 세력입니다."
  end
  if g.faction_id then return false, "이미 다른 세력에 소속되어 있습니다." end
  local city = state.get_city(st, g.city_id)
  if not city or not city.faction_id then return false, "무주지의 인물은 등용할 수 없습니다." end
  if city.acted then return false, city.name .. "은(는) 이번 달에 이미 행동했습니다." end
  local target_faction = faction_id or city.faction_id
  if city.faction_id ~= target_faction then
    return false, "해당 도시를 소유하지 않았습니다."
  end

  local ruler
  for _, f in ipairs(st.factions) do
    if f.id == target_faction then
      ruler = state.get_general(st, f.ruler_id)
      break
    end
  end
  local cha = ruler and ruler.stats and ruler.stats.cha or 50
  local chance = clamp(35 + (cha - 50) / 2 + (g.loyalty or 60) / 4, 10, 90)
  local roll = st.rng:float() * 100
  city.acted = true
  if roll <= chance then
    g.faction_id = target_faction
    g.loyalty = clamp((g.loyalty or 60) + 10, 0, 100)
    state.log(st, string.format("%s 등용 성공 (%s)", g.name, city.name))
    return true, { general_id = g.id, name = g.name, msg = string.format("%s 등용 성공!", g.name) }
  end
  g.loyalty = clamp((g.loyalty or 60) - 3, 0, 100)
  state.log(st, string.format("%s 등용 실패 (%s)", g.name, city.name))
  return true, { general_id = g.id, name = g.name, msg = string.format("%s 등용 실패", g.name) }
end

-- Monthly loyalty drift: equilibrium shaped by read-only 6-axis traits & imperial legitimacy.
-- Prevents unconditional +1/mo inflation to 99 while keeping devoted retainers loyal.
function M.tick(st)
  if not st or not st.generals then return end
  local okp, pers = pcall(require, "engine.personality")
  local has_pers = okp and type(pers) == "table" and type(pers.get) == "function"
  local okimp, imp = pcall(require, "engine.imperial")
  local has_imp = okimp and type(imp) == "table" and type(imp.get_legitimacy) == "function"
  local leg_cache = {}

  for _, g in ipairs(st.generals) do
    if g.alive ~= false and g.faction_id then
      local f = state.get_faction(st, g.faction_id)
      if f and f.ruler_id ~= g.id then
        local leg = leg_cache[g.faction_id]
        if leg == nil then
          leg = 50
          if has_imp then
            local okl, v = pcall(imp.get_legitimacy, st, g.faction_id)
            if okl and type(v) == "number" and v == v then leg = v end
          end
          leg_cache[g.faction_id] = leg
        end

        local target = 70
        if has_pers then
          local t = pers.get(g)
          target = 68
            + ((t.principle or 50) - 50) * 0.35
            - ((t.suspicion or 50) - 50) * 0.25
            - ((t.dominance or 50) - 50) * 0.18
            + (leg - 50) * 0.15
          target = clamp(math.floor(target + 0.5), 32, 95)
        end

        local loy = tonumber(g.loyalty) or 70
        if loy ~= loy then loy = 70; g.loyalty = 70 end
        if loy < target - 3 then
          if st.rng and st.rng:float() < 0.35 then
            g.loyalty = clamp(loy + 1, 0, 100)
          end
        elseif loy > target + 3 then
          if st.rng and st.rng:float() < 0.25 then
            g.loyalty = clamp(loy - 1, 0, 100)
          end
        end

        if g.loyalty < 30 and st.rng:float() < 0.05 then
          local city = state.get_city(st, g.city_id)
          local neighbors = city and state.neighbors(st, city.id) or {}
          for _, nb in ipairs(neighbors) do
            if nb.faction_id and nb.faction_id ~= g.faction_id then
              g.faction_id = nb.faction_id
              g.city_id = nb.id
              g.loyalty = 50
              state.log(st, string.format("%s 가 %s 로 이탈", g.name, nb.faction_id))
              break
            end
          end
        end
      end
    end
  end
end

return M
