-- engine/bonds.lua — M35: officer bonds (rivals and sworn friends).
--
-- Bonds are static per pair of officers and give small effects:
--   * sworn friend (의형제): +loyalty when in the same city, +5% combat power
--   * rival (라이벌): +combat power when fighting against the other's side
-- Data lives in data/bonds.lua (pair list). This module only applies effects.

local state = require("engine.state")

local M = {}

local function bonds_data()
  local ok, b = pcall(require, "data.bonds")
  if ok and type(b) == "table" then return b end
  return {}
end

M.BONDS = nil

function M.init(st)
  M.BONDS = bonds_data()
end

-- List the bond entries involving an officer.
function M.of(st, general_id)
  if not M.BONDS then M.init(st) end
  local out = {}
  for _, b in ipairs(M.BONDS) do
    if b.a == general_id or b.b == general_id then out[#out + 1] = b end
  end
  return out
end

-- Combat multiplier for a general (sworn friend present in the same battle).
function M.combat_mult(st, general_id, battle)
  if not general_id then return 1.0 end
  local mult = 1.0
  for _, b in ipairs(M.of(st, general_id)) do
    if b.kind == "sworn" then
      local other = (b.a == general_id) and b.b or b.a
      if battle then
        for _, u in ipairs(battle.units or {}) do
          if u.general_id == other and u.hp > 0 then
            mult = mult * 1.05
          end
        end
      end
    end
  end
  return mult
end

-- Monthly loyalty effect: sworn friends in the same city raise loyalty.
function M.tick(st)
  if not M.BONDS then M.init(st) end
  for _, b in ipairs(M.BONDS) do
    if b.kind == "sworn" then
      local a = state.get_general(st, b.a)
      local c = state.get_general(st, b.b)
      if a and c and a.city_id == c.city_id and a.faction_id == c.faction_id and a.faction_id then
        a.loyalty = math.min(100, (a.loyalty or 70) + 1)
        c.loyalty = math.min(100, (c.loyalty or 70) + 1)
      end
    end
  end
end

return M
