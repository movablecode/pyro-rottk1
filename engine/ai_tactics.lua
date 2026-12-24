-- engine/ai_tactics.lua — M7: tactical AI for the battle grid.
--
-- Each AI side moves its units toward the nearest enemy and attacks when
-- adjacent. Deterministic; all randomness comes from st.rng.

local M = {}

local function dist(a, b)
  return math.abs(a.x - b.x) + math.abs(a.y - b.y)
end

-- Pick the best enemy to attack (lowest hp within range).
function M.pick_target(b, u)
  local best, best_hp = nil, math.huge
  for _, v in ipairs(b.units) do
    if v.side ~= u.side and v.hp > 0 then
      local range = (u.type == "arc") and 2 or 1
      if dist(u, v) <= range then
        if v.hp < best_hp then best, best_hp = v, v.hp end
      end
    end
  end
  return best
end

-- One AI action for a single unit: attack if possible, else step closer.
function M.act_unit(b, u, tactics)
  if u.hp <= 0 then return end
  local tgt = M.pick_target(b, u)
  if tgt then
    tactics.attack(b, u.id, tgt.id)
    return
  end
  local enemy
  local bd = math.huge
  for _, v in ipairs(b.units) do
    if v.side ~= u.side and v.hp > 0 then
      local d = dist(u, v)
      if d < bd then enemy, bd = v, d end
    end
  end
  if not enemy then return end
  local dx = enemy.x - u.x
  local dy = enemy.y - u.y
  local nx, ny = u.x, u.y
  if math.abs(dx) >= math.abs(dy) then
    nx = u.x + (dx > 0 and 1 or -1)
  else
    ny = u.y + (dy > 0 and 1 or -1)
  end
  if tactics.can_move(b, u, nx, ny) then
    tactics.move(b, u.id, nx, ny)
  end
  tgt = M.pick_target(b, u)
  if tgt then tactics.attack(b, u.id, tgt.id) end
end

-- Run the AI side's whole turn (all units), then end the side.
function M.run_side(b, tactics)
  local side = b.side
  for _, u in ipairs(b.units) do
    if u.side == side and u.hp > 0 then
      M.act_unit(b, u, tactics)
    end
  end
  tactics.end_side(b)
end

return M
