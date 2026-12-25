-- engine/missions.lua — EU4-style Missions & Decision Chains
-- Pure Lua (LuaJIT 5.1 compatible).

local M = {}

M.CHAINS = {
  {
    id = "secure_base",
    name = "기반 안정화",
    desc = "아군 도시 2곳 이상 보유",
    prereq = nil,
    reward = { gold = 400, food = 300, stability = 1 },
    check = function(st, fid)
      local cnt = 0
      for _, c in ipairs(st.cities or {}) do
        if c.faction_id == fid then cnt = cnt + 1 end
      end
      return cnt >= 2
    end,
  },
  {
    id = "war_chest",
    name = "군자금 비축",
    desc = "총 보유 금 1,500 이상",
    prereq = "secure_base",
    reward = { food = 600, morale = 10 },
    check = function(st, fid)
      local total = 0
      for _, c in ipairs(st.cities or {}) do
        if c.faction_id == fid then total = total + (c.gold or 0) end
      end
      return total >= 1500
    end,
  },
  {
    id = "granary_network",
    name = "군량망 정비",
    desc = "총 보유 식량 2,000 이상",
    prereq = "secure_base",
    reward = { gold = 500, loyalty = 5 },
    check = function(st, fid)
      local total = 0
      for _, c in ipairs(st.cities or {}) do
        if c.faction_id == fid then total = total + (c.food or 0) end
      end
      return total >= 2000
    end,
  },
  {
    id = "regional_hegemon",
    name = "중원 패권",
    desc = "아군 도시 5곳 이상 보유",
    prereq = "war_chest",
    reward = { gold = 1200, food = 1000, stability = 1 },
    check = function(st, fid)
      local cnt = 0
      for _, c in ipairs(st.cities or {}) do
        if c.faction_id == fid then cnt = cnt + 1 end
      end
      return cnt >= 5
    end,
  },
}

local function by_id(id)
  for _, m in ipairs(M.CHAINS) do
    if m.id == id then return m end
  end
  return nil
end

local function ensure(st, fid)
  if type(st.missions) ~= "table" then st.missions = {} end
  if type(st.missions[fid]) ~= "table" then st.missions[fid] = { done = {} } end
  return st.missions[fid]
end

function M.list(st, fid)
  fid = fid or (st and st.player_faction)
  if not st or not fid then return {} end
  local rec = ensure(st, fid)
  local out = {}
  for _, def in ipairs(M.CHAINS) do
    local done = rec.done[def.id] == true
    local unlocked = (not def.prereq) or (rec.done[def.prereq] == true)
    local ready = unlocked and (not done) and def.check(st, fid)
    out[#out + 1] = {
      id = def.id,
      name = def.name,
      desc = def.desc,
      prereq = def.prereq,
      done = done,
      unlocked = unlocked,
      ready = ready,
      reward = def.reward,
    }
  end
  return out
end

function M.claim(st, fid, mission_id)
  fid = fid or (st and st.player_faction)
  if not st or not fid then return false, "invalid" end
  local def = by_id(mission_id)
  if not def then return false, "unknown_mission" end
  local rec = ensure(st, fid)
  if rec.done[mission_id] then return false, "already_claimed" end
  if def.prereq and not rec.done[def.prereq] then return false, "prereq_missing" end
  if not def.check(st, fid) then return false, "condition_not_met" end

  rec.done[mission_id] = true
  local rew = def.reward or {}
  for _, c in ipairs(st.cities or {}) do
    if c.faction_id == fid then
      c.gold = (c.gold or 0) + (rew.gold or 0)
      c.food = (c.food or 0) + (rew.food or 0)
      break
    end
  end
  return true, { id = def.id, name = def.name, reward = rew }
end

function M.tick_turn(st)
  if not st or not st.player_faction then return {} end
  local ready = {}
  for _, m in ipairs(M.list(st, st.player_faction)) do
    if m.ready then ready[#ready + 1] = m.id end
  end
  return ready
end

return M
