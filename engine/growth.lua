-- engine/growth.lua — M13: officer growth through battle experience.
--
-- Officers who fight gain a small amount of experience; at thresholds their
-- war/ldr stats improve by 1 (capped at 100). Deterministic per officer.

local state = require("engine.state")

local M = {}

M.XP_PER_BATTLE = 10
M.XP_THRESHOLD = 60   -- 6 battles -> +1 stat

function M.init(st)
  for _, g in ipairs(st.generals) do
    g.xp = g.xp or 0
  end
end

function M.gain(st, general_id, amount)
  local g = state.get_general(st, general_id)
  if not g then return nil end
  g.xp = (g.xp or 0) + (amount or M.XP_PER_BATTLE)
  local gained = {}
  while g.xp >= M.XP_THRESHOLD do
    g.xp = g.xp - M.XP_THRESHOLD
    -- alternate war and ldr growth
    local key = (g.xp % 2 == 0) and "war" or "ldr"
    if key == "war" and g.stats.war < 100 then
      g.stats.war = g.stats.war + 1
      gained[#gained + 1] = "무력"
      local stt = st
      if stt and stt.logs then state.log(stt, string.format("%s 성장 — 무력 %d", g.name, g.stats.war)) end
    elseif key == "ldr" and g.stats.ldr < 100 then
      g.stats.ldr = g.stats.ldr + 1
      gained[#gained + 1] = "통솔"
      local stt = st
      if stt and stt.logs then state.log(stt, string.format("%s 성장 — 통솔 %d", g.name, g.stats.ldr)) end
    else
      break
    end
  end
  return gained
end

-- Apply XP to the officers of a finished battle (both sides).
function M.apply_battle(st, battle)
  if not battle then return end
  for _, u in ipairs(battle.units or {}) do
    if u.general_id then
      M.gain(st, u.general_id, M.XP_PER_BATTLE)
    end
  end
end

return M
