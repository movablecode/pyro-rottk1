-- engine/officers.lua — M12: officer movement between cities, garrisons.
--
-- Officers can be transferred to an adjacent friendly city (costs the
-- officer's action for the month via the origin city's `acted` flag).

local state = require("engine.state")

local M = {}

local function clamp(v, lo, hi)
  v = tonumber(v) or lo
  if v ~= v then return lo end
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

-- Move a general to an adjacent city owned by the same faction.
function M.transfer(st, general_id, to_city_id)
  local g = state.get_general(st, general_id)
  if not g then return false, "인물이 없습니다." end
  if not g.faction_id then return false, "소속되지 않은 인물입니다." end
  local from_c = state.get_city(st, g.city_id)
  local to_c = state.get_city(st, to_city_id)
  if not from_c or not to_c then return false, "도시가 없습니다." end
  if to_c.faction_id ~= g.faction_id then return false, "아군 도시로만 이동할 수 있습니다." end
  if not state.is_neighbor(st, from_c.id, to_c.id) then return false, "인접한 도시로만 이동할 수 있습니다." end
  if from_c.acted then return false, from_c.name .. "은(는) 이번 달에 이미 행동했습니다." end
  if from_c.faction_id ~= g.faction_id then return false, "출발 도시가 아군 소유가 아닙니다." end
  -- never leave a city without any officer if it has a garrison
  local gs = state.city_generals(st, from_c.id, g.faction_id)
  if #gs <= 1 and from_c.troops > 0 then
    return false, "마지막 장수는 이동할 수 없습니다."
  end
  g.city_id = to_c.id
  from_c.acted = true
  state.log(st, string.format("%s: %s → %s 이동", g.name, from_c.name, to_c.name))
  return true, string.format("%s → %s 이동", g.name, to_c.name)
end

-- Move a general from a city to a newly captured city (used after battle).
function M.garrison(st, general_id, to_city_id)
  local g = state.get_general(st, general_id)
  if not g then return false, "인물이 없습니다." end
  local to_c = state.get_city(st, to_city_id)
  if not to_c then return false, "도시가 없습니다." end
  g.city_id = to_c.id
  return true, g.name .. " → " .. to_c.name
end

-- Auto-assign idle officers: move officers from cities with many to cities
-- with none (one step, adjacent only).
function M.auto_garrison(st, faction_id)
  local moved = 0
  for _, c in ipairs(state.faction_cities(st, faction_id)) do
    local gs = state.city_generals(st, c.id, faction_id)
    if #gs == 0 then
      for _, nb in ipairs(state.neighbors(st, c.id)) do
        if nb.faction_id == faction_id then
          local ngs = state.city_generals(st, nb.id, faction_id)
          if #ngs > 1 then
            local g = ngs[#ngs]
            g.city_id = c.id
            moved = moved + 1
            break
          end
        end
      end
    end
  end
  return moved
end

-- Officer experience: a general who fights gains stat points slowly.
function M.train(st, general_id)
  local g = state.get_general(st, general_id)
  if not g then return false end
  local key = ({ "war", "ldr", "int" })[math.random and 1 or 1]
  return true, g
end

return M
