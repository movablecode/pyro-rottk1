-- engine/personnel.lua — M3: officer recruitment, loyalty, free officers.
--
-- Free officers (faction_id == nil) sit in a city and can be recruited by the
-- city's owner when loyalty checks pass. Officers also drift in loyalty.

local state = require("engine.state")

local M = {}

local function clamp(v, lo, hi)
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

-- Free officers currently in a city.
function M.free_officers(st, city_id)
  local out = {}
  for _, g in ipairs(st.generals) do
    if g.city_id == city_id and g.faction_id == nil then
      out[#out + 1] = g
    end
  end
  return out
end

-- Try to recruit a free officer into the city's faction.
-- Success = 35 + (ruler cha - 50)/2 + loyalty/4, clamped 10..90 (seeded roll).
function M.recruit(st, general_id, faction_id)
  local g = state.get_general(st, general_id)
  if not g then return false, "인물이 없습니다." end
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

-- Monthly loyalty drift: low-loyalty officers may defect to a neighbor faction.
function M.tick(st)
  for _, g in ipairs(st.generals) do
    if g.faction_id then
      local f = state.get_faction(st, g.faction_id)
      if f then
        -- rulers never defect
        if f.ruler_id ~= g.id then
          g.loyalty = clamp((g.loyalty or 70) + 1, 0, 100)
          if g.loyalty < 30 and st.rng:float() < 0.05 then
            local city = state.get_city(st, g.city_id)
            local neighbors = city and state.neighbors(st, city.id) or {}
            for _, nb in ipairs(neighbors) do
              if nb.faction_id and nb.faction_id ~= g.faction_id then
                local old = g.faction_id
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
end

return M
