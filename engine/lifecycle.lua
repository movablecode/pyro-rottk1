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

-- 65+ additional curated historical (birth, death) estimates (pre-populated for roster expansion;
-- 악진 matches g501 in data/generals.lua).
local HISTORICAL_LIFE_BY_NAME = {
  ["악진"]   = { birth = 159, death = 218 },
  ["주유"]   = { birth = 175, death = 210 },
  ["육손"]   = { birth = 183, death = 245 },
  ["여몽"]   = { birth = 178, death = 219 },
  ["감녕"]   = { birth = 175, death = 219 },
  ["태사자"] = { birth = 166, death = 206 },
  ["황충"]   = { birth = 148, death = 220 },
  ["마초"]   = { birth = 176, death = 222 },
  ["위연"]   = { birth = 175, death = 234 },
  ["강유"]   = { birth = 202, death = 264 },
  ["방통"]   = { birth = 179, death = 214 },
  ["법정"]   = { birth = 176, death = 220 },
  ["가후"]   = { birth = 147, death = 223 },
  ["곽가"]   = { birth = 170, death = 207 },
  ["순욱"]   = { birth = 163, death = 212 },
  ["순유"]   = { birth = 157, death = 214 },
  ["정욱"]   = { birth = 141, death = 220 },
  ["전위"]   = { birth = 160, death = 197 },
  ["허저"]   = { birth = 165, death = 230 },
  ["장합"]   = { birth = 167, death = 231 },
  ["서황"]   = { birth = 169, death = 227 },
  ["우금"]   = { birth = 159, death = 221 },
  ["이전"]   = { birth = 174, death = 209 },
  ["조인"]   = { birth = 168, death = 223 },
  ["조홍"]   = { birth = 169, death = 232 },
  ["조비"]   = { birth = 187, death = 226 },
  ["조식"]   = { birth = 192, death = 232 },
  ["조창"]   = { birth = 189, death = 223 },
  ["사마의"] = { birth = 179, death = 251 },
  ["사마사"] = { birth = 208, death = 255 },
  ["사마소"] = { birth = 211, death = 265 },
  ["등애"]   = { birth = 197, death = 264 },
  ["종회"]   = { birth = 225, death = 264 },
  ["원술"]   = { birth = 155, death = 199 },
  ["유표"]   = { birth = 142, death = 208 },
  ["유장"]   = { birth = 162, death = 219 },
  ["공손찬"] = { birth = 152, death = 199 },
  ["마등"]   = { birth = 156, death = 212 },
  ["도겸"]   = { birth = 132, death = 194 },
  ["화타"]   = { birth = 145, death = 208 },
  ["초선"]   = { birth = 171, death = 225 },
  ["대교"]   = { birth = 176, death = 223 },
  ["소교"]   = { birth = 177, death = 223 },
  ["손책"]   = { birth = 175, death = 200 },
  ["손권"]   = { birth = 182, death = 252 },
  ["손견"]   = { birth = 155, death = 191 },
  ["황개"]   = { birth = 154, death = 215 },
  ["한당"]   = { birth = 158, death = 226 },
  ["정보"]   = { birth = 151, death = 215 },
  ["노숙"]   = { birth = 172, death = 217 },
  ["제갈근"] = { birth = 174, death = 241 },
  ["주태"]   = { birth = 163, death = 225 },
  ["능통"]   = { birth = 189, death = 217 },
  ["서성"]   = { birth = 178, death = 228 },
  ["정봉"]   = { birth = 190, death = 271 },
  ["장소"]   = { birth = 156, death = 236 },
  ["장굉"]   = { birth = 153, death = 212 },
  ["육항"]   = { birth = 226, death = 274 },
  ["제갈각"] = { birth = 203, death = 253 },
  ["하후연"] = { birth = 162, death = 219 },
  ["하후패"] = { birth = 188, death = 259 },
  ["방덕"]   = { birth = 170, death = 219 },
  ["곽회"]   = { birth = 187, death = 255 },
  ["만총"]   = { birth = 170, death = 242 },
  ["가규"]   = { birth = 174, death = 228 },
  ["진군"]   = { birth = 166, death = 237 },
  ["종요"]   = { birth = 151, death = 230 },
  ["양수"]   = { birth = 175, death = 219 },
  ["엄안"]   = { birth = 150, death = 218 },
  ["이엄"]   = { birth = 170, death = 234 },
  ["마속"]   = { birth = 190, death = 228 },
  ["왕평"]   = { birth = 185, death = 248 },
  ["비의"]   = { birth = 195, death = 253 },
  ["동윤"]   = { birth = 192, death = 246 },
  ["장완"]   = { birth = 187, death = 246 },
  ["관평"]   = { birth = 178, death = 219 },
  ["관흥"]   = { birth = 199, death = 234 },
  ["장포"]   = { birth = 198, death = 229 },
  ["요화"]   = { birth = 184, death = 264 },
  ["미축"]   = { birth = 165, death = 221 },
  ["간옹"]   = { birth = 164, death = 220 },
  ["손건"]   = { birth = 165, death = 215 },
  ["주창"]   = { birth = 162, death = 220 },
  ["유선"]   = { birth = 207, death = 271 },
  ["마량"]   = { birth = 187, death = 222 },
  ["맹획"]   = { birth = 185, death = 250 },
  ["축융"]   = { birth = 188, death = 252 },
  ["한수"]   = { birth = 155, death = 215 },
  ["장수"]   = { birth = 166, death = 207 },
  ["진궁"]   = { birth = 154, death = 199 },
  ["전풍"]   = { birth = 158, death = 200 },
  ["문추"]   = { birth = 165, death = 200 },
  ["안량"]   = { birth = 164, death = 200 },
  ["고순"]   = { birth = 162, death = 199 },
  ["장각"]   = { birth = 140, death = 184 },
  ["공융"]   = { birth = 153, death = 208 },
  ["유언"]   = { birth = 142, death = 194 },
  ["장임"]   = { birth = 168, death = 214 },
  ["왕윤"]   = { birth = 137, death = 192 },
  ["채옹"]   = { birth = 133, death = 192 },
  ["황보숭"] = { birth = 142, death = 195 },
  ["노식"]   = { birth = 139, death = 192 },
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
  if v ~= v then return lo end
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
    local hist = HISTORICAL_LIFE[g.id] or (g.name and HISTORICAL_LIFE[g.name]) or (g.name and HISTORICAL_LIFE_BY_NAME[g.name]) or nil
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

  -- P65: Safety sweep — ensure no faction's ruler_id points to a dead or missing officer.
  -- (Guards against succession picking an already-dead officer with faction_id still set,
  --  or a ruler who died while captured/unaffiliated with faction_id == nil.)
  for _, f in ipairs(st.factions or {}) do
    local rg = f.ruler_id and state.get_general(st, f.ruler_id) or nil
    if not rg or rg.alive == false then
      local best = nil
      local okf, fam = pcall(require, "engine.family")
      if okf and fam and type(fam.heirs) == "function" then
        local ranked = fam.heirs(st, f.id)
        if ranked and ranked[1] and ranked[1].gen then
          best = ranked[1].gen
        end
      end
      if not best then
        local best_score = -1
        for _, g in ipairs(st.generals) do
          if g.faction_id == f.id and g.alive ~= false then
            local d = pers.derived(g)
            local ldr = (g.stats and g.stats.ldr) or 50
            local score = ldr * 0.45 + (g.loyalty or 70) * 0.30 + d.ambition * 0.25
            if score > best_score or (score == best_score and (best == nil or tostring(g.id) < tostring(best.id))) then
              best, best_score = g, score
            end
          end
        end
      end
      if best then
        f.ruler_id = best.id
        best.loyalty = 100
        state.log(st, string.format("[계승] %s 세력의 새 군주로 %s(이)가 추대되었습니다.", f.name or f.id, best.name))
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
