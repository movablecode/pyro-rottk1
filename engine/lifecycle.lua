-- engine/lifecycle.lua — Officer age, lifespan, retirement/death, and succession narrative (P10, v0.122.12)
-- Traits are strictly READ-ONLY (never modified here).

local state = require("engine.state")
local pers = require("engine.personality")

local M = {}

-- Historical birth/death estimates for famous officers in data/generals.lua (g001..g032).
local HISTORICAL_LIFE = {
  ["유비"]   = { birth = 161, death = 223 },
  ["관우"]   = { birth = 160, death = 220 },
  ["장비"]   = { birth = 167, death = 221 },
  ["제갈량"] = { birth = 181, death = 234 },
  ["조운"]   = { birth = 168, death = 229 },
  ["마초"]   = { birth = 176, death = 222 },
  ["황충"]   = { birth = 148, death = 220 },
  ["강유"]   = { birth = 202, death = 264 },
  ["방통"]   = { birth = 179, death = 214 },
  ["서서"]   = { birth = 168, death = 234 },
  ["조조"]   = { birth = 155, death = 220 },
  ["사마의"] = { birth = 179, death = 251 },
  ["하후돈"] = { birth = 157, death = 220 },
  ["장료"]   = { birth = 169, death = 222 },
  ["순욱"]   = { birth = 163, death = 212 },
  ["곽가"]   = { birth = 170, death = 207 },
  ["가후"]   = { birth = 147, death = 223 },
  ["전위"]   = { birth = 160, death = 197 },
  ["허저"]   = { birth = 165, death = 230 },
  ["장합"]   = { birth = 167, death = 231 },
  ["손권"]   = { birth = 182, death = 252 },
  ["주유"]   = { birth = 175, death = 210 },
  ["태사자"] = { birth = 166, death = 206 },
  ["감녕"]   = { birth = 175, death = 219 },
  ["육손"]   = { birth = 183, death = 245 },
  ["손책"]   = { birth = 175, death = 200 },
  ["여포"]   = { birth = 161, death = 199 },
  ["초선"]   = { birth = 171, death = 225 },
  ["원소"]   = { birth = 154, death = 202 },
  ["동탁"]   = { birth = 139, death = 192 },
  ["유표"]   = { birth = 142, death = 208 },
  ["마등"]   = { birth = 156, death = 212 },
}

local function hash_id(id)
  local s = tostring(id or "g000")
  local h = 5381
  for i = 1, #s do
    h = (h * 33 + string.byte(s, i)) % 2147483647
  end
  return h
end

local function clamp(v, lo, hi)
  v = tonumber(v) or lo
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

-- Initialize age, alive, death_year for every general (preserves already set fields).
function M.init(st)
  if not st or type(st.generals) ~= "table" then return 0 end
  local year = st.year or 190
  local count = 0
  for _, g in ipairs(st.generals) do
    local changed = false
    if g.alive == nil then
      g.alive = true
      changed = true
    end
    local hist = g.name and HISTORICAL_LIFE[g.name] or nil
    if g.age == nil then
      if hist then
        g.age = math.floor(clamp(year - hist.birth, 18, 72))
      else
        local h = hash_id(g.id)
        g.age = 25 + (h % 26) -- 25..50
      end
      changed = true
    end
    if g.death_year == nil then
      if hist then
        -- Ensure death_year is at least after start year when scenario begins late
        g.death_year = math.max(year + 2, hist.death)
      else
        local h = hash_id(g.id)
        local lifespan = 65 + ((h * 7) % 18) -- 65..82
        local birth = year - g.age
        g.death_year = birth + lifespan
      end
      changed = true
    end
    if changed then count = count + 1 end
  end
  return count
end

function M.alive_generals(st, faction_id)
  local out = {}
  if not st or type(st.generals) ~= "table" then return out end
  for _, g in ipairs(st.generals) do
    if g.alive ~= false then
      if faction_id == nil or g.faction_id == faction_id then
        out[#out + 1] = g
      end
    end
  end
  return out
end

local function farewell_line(g)
  local _, dom_label = pers.dominant(g)
  if dom_label == "원칙" then
    return "평생 지킨 도리를 부끄럽지 않게 내려놓고 떠나오."
  elseif dom_label == "냉철" then
    return "때가 되었군요. 남은 판세는 후대에게 맡기겠소."
  elseif dom_label == "대담" then
    return "거침없이 달렸으니 여한은 없다!"
  elseif dom_label == "사교" then
    return "함께했던 벗들과 백성들의 얼굴이 마지막으로 떠오르오."
  elseif dom_label == "지배욕" then
    return "천하의 끝을 보지 못한 것이 못내 아쉽구나."
  end
  return "조용히 물러나 후인의 앞날을 지켜보겠소."
end

-- Advance ages by 1 year (intended to be called every January / st.month == 1).
function M.tick_year(st)
  if not st or type(st.generals) ~= "table" then return 0 end
  M.init(st)
  local year = st.year or 190
  local rng = st.rng
  local retired = 0

  -- Track alive count per faction so no faction drops to 0 officers.
  local alive_count = {}
  for _, g in ipairs(st.generals) do
    if g.alive ~= false and g.faction_id then
      alive_count[g.faction_id] = (alive_count[g.faction_id] or 0) + 1
    end
  end

  for _, g in ipairs(st.generals) do
    if g.alive ~= false then
      g.age = (tonumber(g.age) or 30) + 1

      local fid = g.faction_id
      local can_retire = (not fid) or ((alive_count[fid] or 0) > 1)
      local should_end = false
      if can_retire then
        if g.death_year and year >= g.death_year and g.age >= 60 then
          should_end = true
        elseif g.age >= 60 and rng then
          local prob = math.min(0.18, (g.age - 58) * 0.012)
          if rng:float() < prob then
            should_end = true
          end
        end
      end

      if should_end then
        local was_ruler = false
        local f = fid and state.get_faction(st, fid) or nil
        if f and f.ruler_id == g.id then
          was_ruler = true
        end

        g.alive = false
        g.retired_year = year
        if fid then
          alive_count[fid] = math.max(0, (alive_count[fid] or 1) - 1)
        end
        retired = retired + 1

        local verb = (g.age >= 72) and "별세" or "은퇴"
        state.log(st, string.format("[서사] %s (%d세) %s — \"%s\"", g.name or g.id, g.age, verb, farewell_line(g)))

        if was_ruler and fid then
          local oki, intr = pcall(require, "engine.intrigue")
          if oki and intr.handle_succession then
            intr.handle_succession(st, fid)
          end
        end
      end
    end
  end

  return retired
end

-- One-line Korean biography summary (age, status, dominant trait).
function M.bio_summary(g)
  if not g then return "인물 정보 없음" end
  local age = tonumber(g.age) or 0
  local status = (g.alive == false) and "타계/은퇴" or "현역"
  local _, dom_label, dom_val = pers.dominant(g)
  return string.format("%s (%d세, %s) — 주된 기질: %s(%d)",
    g.name or g.id or "?", age, status, dom_label or "?", dom_val or 50)
end

return M
