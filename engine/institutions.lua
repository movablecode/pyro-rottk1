-- engine/institutions.lua — EU4-style Institutions / Technology Spread
-- Pure Lua (LuaJIT 5.1 compatible).

local M = {}

local function clamp(v, lo, hi)
  v = tonumber(v) or lo
  if v ~= v then return lo end
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

M.DEFS = {
  paper_bureaucracy = { id = "paper_bureaucracy", name = "제지·관료제",     min_year = 190, cost_gold = 600, bonus = { order = 0.08, gold = 0.06 } },
  water_engineering = { id = "water_engineering", name = "수리·관개 기술",   min_year = 200, cost_gold = 700, bonus = { food = 0.12 } },
  siege_machinery   = { id = "siege_machinery",   name = "공성·기계화",     min_year = 210, cost_gold = 800, bonus = { attack = 0.10, siege = 0.15 } },
  naval_compass     = { id = "naval_compass",     name = "항해·수군 전술",   min_year = 220, cost_gold = 800, bonus = { trade = 0.14 } },
}

M.ORDER = { "paper_bureaucracy", "water_engineering", "siege_machinery", "naval_compass" }

local function ensure(st, fid)
  if type(st.institutions) ~= "table" then st.institutions = {} end
  if type(st.institutions[fid]) ~= "table" then
    local tbl = {}
    for _, id in ipairs(M.ORDER) do
      tbl[id] = { progress = 0, embraced = false }
    end
    st.institutions[fid] = tbl
  end
  return st.institutions[fid]
end

function M.list(st, fid)
  fid = fid or (st and st.player_faction)
  if not st or not fid then return {} end
  local tbl = ensure(st, fid)
  local out = {}
  for _, id in ipairs(M.ORDER) do
    local def = M.DEFS[id]
    out[#out + 1] = {
      id = id,
      name = def.name,
      min_year = def.min_year,
      cost_gold = def.cost_gold,
      progress = tbl[id].progress,
      embraced = tbl[id].embraced,
      bonus = def.bonus,
    }
  end
  return out
end

function M.embrace(st, fid, inst_id)
  fid = fid or (st and st.player_faction)
  if not st or not fid then return false, "invalid" end
  local def = M.DEFS[inst_id]
  if not def then return false, "unknown_institution" end
  local tbl = ensure(st, fid)
  local rec = tbl[inst_id]
  if rec.embraced then return false, "already_embraced" end
  if rec.progress < 100 then return false, "not_ready" end

  -- Check gold in first faction city
  local city = nil
  for _, c in ipairs(st.cities or {}) do
    if c.faction_id == fid then city = c; break end
  end
  if not city or (city.gold or 0) < def.cost_gold then
    return false, "insufficient_gold"
  end
  city.gold = city.gold - def.cost_gold
  rec.embraced = true
  return true, { id = inst_id, name = def.name, cost_gold = def.cost_gold }
end

function M.modifiers(st, fid)
  local mods = { order = 0, gold = 0, food = 0, attack = 0, siege = 0, trade = 0 }
  fid = fid or (st and st.player_faction)
  if not st or not fid then return mods end
  local tbl = ensure(st, fid)
  for _, id in ipairs(M.ORDER) do
    if tbl[id].embraced then
      for k, v in pairs(M.DEFS[id].bonus) do
        mods[k] = (mods[k] or 0) + v
      end
    end
  end
  return mods
end

function M.tick_turn(st)
  if not st or type(st.factions) ~= "table" then return {} end
  local year = tonumber(st.year) or 190
  local unlocked = {}
  for _, f in ipairs(st.factions) do
    local tbl = ensure(st, f.id)
    local cities = 0
    local dev_sum = 0
    for _, c in ipairs(st.cities or {}) do
      if c.faction_id == f.id then
        cities = cities + 1
        dev_sum = dev_sum + (tonumber(c.dev) or 30)
      end
    end
    local avg_dev = (cities > 0) and (dev_sum / cities) or 30
    for _, id in ipairs(M.ORDER) do
      local def = M.DEFS[id]
      local rec = tbl[id]
      if not rec.embraced and year >= def.min_year then
        local rate = clamp(2 + avg_dev * 0.08, 2, 12)
        rec.progress = clamp(rec.progress + rate, 0, 100)
        if rec.progress >= 100 then
          unlocked[#unlocked + 1] = { faction_id = f.id, id = id }
        end
      end
    end
  end
  return unlocked
end

return M
