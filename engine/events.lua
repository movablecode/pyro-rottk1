-- engine/events.lua — M3: historical events (scripted, year-gated).
--
-- An event fires once when the year reaches its trigger year. Effects are
-- numeric nudges only — events never force a win or loss (design §8).

local state = require("engine.state")

local M = {}

-- Event table: id, year, month, title, text, effect(st) -> log message
M.EVENTS = {
  {
    id = "yellow_turban",
    year = 184,
    month = 1,
    title = "황건의 난",
    text = "민심이 흔들린다. 각지의 반란으로 혼란이 커진다.",
    effect = function(st)
      for _, c in ipairs(st.cities) do
        c.pop = math.max(1000, math.floor(c.pop * 0.96))
      end
      return "황건의 난: 각 도시 인구 -4%"
    end,
  },
  {
    id = "dong_zhuo",
    year = 190,
    month = 4,
    title = "동탁의 집권",
    text = "동탁이 조정을 장악하고 폭정을 휘두른다.",
    effect = function(st)
      for _, f in ipairs(st.factions) do
        if f.id == "dong" then
          for _, c in ipairs(state.faction_cities(st, f.id)) do
            c.gold = c.gold + 800
            c.defense = math.min(100, c.defense + 5)
          end
        end
      end
      return "동탁 세력이 금 800·방어 +5"
    end,
  },
  {
    id = "coalition",
    year = 190,
    month = 7,
    title = "반동탁 연합",
    text = "제후들이 연합해 동탁에 맞선다.",
    effect = function(st)
      for _, f in ipairs(st.factions) do
        if f.id ~= "dong" then
          st.relations = st.relations or {}
          local k = (f.id < "dong") and (f.id .. "|dong") or ("dong|" .. f.id)
          st.relations[k] = math.max(-100, (st.relations[k] or 0) - 20)
        end
      end
      return "반동탁 연합: 동탁과의 관계 -20"
    end,
  },
  {
    id = "red_cliffs",
    year = 208,
    month = 10,
    title = "적벽대전",
    text = "장강에서 대규모 수전이 벌어진다.",
    effect = function(st)
      for _, c in ipairs(st.cities) do
        if c.region == "형주" or c.region == "강동" then
          c.troops = math.max(100, math.floor(c.troops * 0.9))
        end
      end
      return "적벽대전: 형주·강동 병력 -10%"
    end,
  },
}

function M.init(st)
  st.events_seen = st.events_seen or {}
end

-- Fire any events whose year/month has been reached and not yet fired.
function M.tick(st)
  M.init(st)
  local fired = {}
  for _, ev in ipairs(M.EVENTS) do
    if not st.events_seen[ev.id] then
      local reached = (st.year > ev.year) or (st.year == ev.year and st.month >= ev.month)
      if reached then
        st.events_seen[ev.id] = true
        local msg = ev.effect and ev.effect(st) or ev.text
        state.log(st, string.format("[%s] %s", ev.title, msg))
        fired[#fired + 1] = { id = ev.id, title = ev.title, text = ev.text, msg = msg }
      end
    end
  end
  return fired
end

return M
