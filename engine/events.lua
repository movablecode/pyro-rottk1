-- engine/events.lua — M3/M6: historical events with player choices.
--
-- An event fires once when the year reaches its trigger year. Some events
-- present 1..2 choices to the player faction; the AI applies the default
-- effect. Events are narrative nudges only — they never force a win or loss.

local state = require("engine.state")

local M = {}

-- Each event: id, year, month, title, text, choices = { {label, effect} ... }
-- effect(st) returns a log message. `default` is the AI's pick.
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
    choices = {
      {
        label = "동탁을 지지한다 (금 +800, 방어 +5)",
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
        label = "동탁을 규탄한다 (관계 -20, 민심 +5)",
        effect = function(st)
          for _, f in ipairs(st.factions) do
            if f.id ~= "dong" then
              st.relations = st.relations or {}
              local k = (f.id < "dong") and (f.id .. "|dong") or ("dong|" .. f.id)
              st.relations[k] = math.max(-100, (st.relations[k] or 0) - 20)
            end
          end
          for _, c in ipairs(st.cities) do
            c.unrest = math.max(0, (c.unrest or 0) - 5)
          end
          return "반동탁 규탄: 동탁과의 관계 -20, 민심 +5"
        end,
      },
    },
  },
  {
    id = "red_cliffs",
    year = 208,
    month = 10,
    title = "적벽대전",
    text = "장강에서 대규모 수전이 벌어진다.",
    choices = {
      {
        label = "화공에 대비한다 (형주·강동 병력 -5%)",
        effect = function(st)
          for _, c in ipairs(st.cities) do
            if c.region == "형주" or c.region == "강동" then
              c.troops = math.max(100, math.floor(c.troops * 0.95))
            end
          end
          return "적벽대전: 형주·강동 병력 -5%"
        end,
      },
      {
        label = "무시한다 (형주·강동 병력 -10%, 금 +500)",
        effect = function(st)
          for _, c in ipairs(st.cities) do
            if c.region == "형주" or c.region == "강동" then
              c.troops = math.max(100, math.floor(c.troops * 0.90))
              c.gold = c.gold + 500
            end
          end
          return "적벽대전: 형주·강동 병력 -10%, 금 +500"
        end,
      },
    },
  },
  {
    id = "spring_festival",
    year = 196,
    month = 3,
    title = "봄 축제",
    text = "각 도시에서 봄 축제가 열린다.",
    effect = function(st)
      for _, c in ipairs(st.cities) do
        c.unrest = math.max(0, (c.unrest or 0) - 8)
        c.pop = c.pop + 500
      end
      return "봄 축제: 민심 -8, 인구 +500"
    end,
  },
  {
    id = "harsh_winter",
    year = 201,
    month = 1,
    title = "혹한",
    text = "혹독한 겨울이 덮친다.",
    effect = function(st)
      for _, c in ipairs(st.cities) do
        c.food = math.max(0, math.floor(c.food * 0.90))
        c.troops = math.max(0, math.floor(c.troops * 0.98))
      end
      return "혹한: 식량 -10%, 병력 -2%"
    end,
  },
  {
    id = "great_flood",
    year = 219,
    month = 7,
    title = "대홍수",
    text = "큰 물이 범람해 농지가 침수된다.",
    effect = function(st)
      for _, c in ipairs(st.cities) do
        c.agri = math.max(0, c.agri - 6)
        c.food = math.max(0, math.floor(c.food * 0.85))
      end
      return "대홍수: 농업 -6, 식량 -15%"
    end,
  },
  {
    id = "three_visits",
    year = 207,
    month = 3,
    title = "삼고초려",
    text = "현명한 선비를 세 번 찾아가 모셔온다는 소문이 돈다.",
    choices = {
      {
        label = "초빙한다 (지력 높은 장수 1명 충성 +10)",
        effect = function(st)
          local best, bv = nil, -1
          for _, g in ipairs(st.generals) do
            if g.faction_id == st.player_faction and (g.stats.int or 0) > bv then best, bv = g, g.stats.int end
          end
          if best then
            best.loyalty = math.min(100, (best.loyalty or 70) + 10)
            return string.format("삼고초려: %s 충성 +10", best.name)
          end
          return "삼고초려: 초빙할 인재 없음"
        end,
      },
      {
        label = "무시한다 (금 +300)",
        effect = function(st)
          for _, c in ipairs(state.faction_cities(st, st.player_faction)) do c.gold = c.gold + 300 end
          return "삼고초려 무시: 금 +300"
        end,
      },
    },
  },
  {
    id = "guandu",
    year = 200,
    month = 10,
    title = "관도대전",
    text = "원소와 조조가 관도에서 결전을 벌인다.",
    effect = function(st)
      for _, c in ipairs(st.cities) do
        if c.region == "기주" or c.region == "예주" then
          c.troops = math.max(100, math.floor(c.troops * 0.92))
        end
      end
      return "관도대전: 기주·예주 병력 -8%"
    end,
  },
  {
    id = "wuzhangyuan",
    year = 234,
    month = 8,
    title = "오장원",
    text = "서쪽 전선에서 큰 별이 떨어진다.",
    choices = {
      {
        label = "군을 물린다 (병력 보존)",
        effect = function(st)
          for _, c in ipairs(st.cities) do
            if c.region == "익주" or c.region == "관중" then
              c.troops = math.max(100, math.floor(c.troops * 0.98))
            end
          end
          return "오장원: 서쪽 병력 -2%"
        end,
      },
      {
        label = "계속 진군한다 (병력 -12%, 금 +800)",
        effect = function(st)
          for _, c in ipairs(st.cities) do
            if c.region == "익주" or c.region == "관중" then
              c.troops = math.max(100, math.floor(c.troops * 0.88))
              c.gold = c.gold + 400
            end
          end
          return "오장원: 서쪽 병력 -12%, 금 +400"
        end,
      },
    },
  },
}

function M.init(st)
  st.events_seen = st.events_seen or {}
  st.event_pending = st.event_pending or nil
end

-- Fire any events whose year/month has been reached and not yet fired.
-- If an event has choices and the player faction is alive, it is parked in
-- st.event_pending for the UI to resolve (engine.events.resolve).
function M.tick(st)
  M.init(st)
  local fired = {}
  for _, ev in ipairs(M.EVENTS) do
    if not st.events_seen[ev.id] then
      local reached = (st.year > ev.year) or (st.year == ev.year and st.month >= ev.month)
      if reached then
        st.events_seen[ev.id] = true
        if ev.choices and not st.event_pending then
          st.event_pending = { id = ev.id, title = ev.title, text = ev.text,
            choices = ev.choices, event = ev }
          fired[#fired + 1] = { id = ev.id, title = ev.title, text = ev.text, pending = true }
        else
          local msg = ev.effect and ev.effect(st) or ev.text
          state.log(st, string.format("[%s] %s", ev.title, msg))
          fired[#fired + 1] = { id = ev.id, title = ev.title, text = ev.text, msg = msg }
        end
      end
    end
  end
  return fired
end

-- Resolve a pending player choice (1-based). Applies the chosen effect.
function M.resolve(st, choice_index)
  local p = st.event_pending
  if not p then return false, "대기 중인 이벤트가 없습니다." end
  local ch = p.choices[choice_index] or p.choices[1]
  local msg = ch.effect and ch.effect(st) or ch.label
  state.log(st, string.format("[%s] %s", p.title, msg))
  st.event_pending = nil
  return true, msg
end

-- If a pending event is never resolved, apply the default (first choice).
function M.resolve_default(st)
  if st.event_pending then
    return M.resolve(st, 1)
  end
  return false
end

return M
