-- data/policies.lua — EU4-inspired national ideas/policies and one-shot decisions (P6, v0.122.5)

local M = {}

M.MAX_SLOTS = 3

M.POLICIES = {
  {
    id = "legalism",
    name = "법가 통치",
    category = "ideology",
    desc = "엄격한 법도로 국고 수입과 안정을 높이지만 민심은 다소 경직됩니다.",
    effects = { income_mult = 0.15, stability_drift = 1, unrest_delta = 1, rebel_mult = -0.15 },
  },
  {
    id = "confucianism",
    name = "유가 덕치",
    category = "ideology",
    desc = "예법과 인덕으로 백성의 마음을 안정시키고 충성심을 다집니다.",
    effects = { domestic_bonus = 0.10, stability_drift = 2, unrest_delta = -2, rebel_mult = -0.25 },
  },
  {
    id = "militarism",
    name = "병가 상무",
    category = "military",
    desc = "군기를 바로 세우고 정예병을 육성해 전투 효율을 끌어올립니다.",
    effects = { battle_bonus = 0.15, recruit_mult = 0.20, income_mult = -0.05 },
  },
  {
    id = "agrarian",
    name = "농본 정책",
    category = "economy",
    desc = "치수와 개간을 장려하여 식량 생산을 대폭 늘립니다.",
    effects = { food_mult = 0.25, unrest_delta = -1, domestic_bonus = 0.05 },
  },
  {
    id = "commerce_boom",
    name = "상업 진흥",
    category = "economy",
    desc = "시장을 열고 상단을 보호하여 매월 세입을 늘립니다.",
    effects = { income_mult = 0.25, stability_drift = -1, domestic_bonus = 0.05 },
  },
  {
    id = "military_reform",
    name = "군사 개혁",
    category = "military",
    desc = "편제와 보급 체계를 혁신해 징병 비용과 전투 효율을 개선합니다.",
    effects = { battle_bonus = 0.10, recruit_mult = 0.30, income_mult = -0.08 },
  },
  {
    id = "intelligence_net",
    name = "밀정망 구축",
    category = "intrigue",
    desc = "곳곳에 눈과 귀를 심어 반란과 음모 위험을 낮춥니다.",
    effects = { rebel_mult = -0.35, stability_drift = 1, income_mult = -0.05 },
  },
  {
    id = "benevolent_rule",
    name = "애민 시책",
    category = "ideology",
    desc = "구휼과 감세로 불안을 빠르게 가라앉히고 안정을 도모합니다.",
    effects = { unrest_delta = -3, stability_drift = 2, income_mult = -0.08, food_mult = 0.10 },
  },
}

M.DECISIONS = {
  {
    id = "move_capital",
    name = "천도 단행",
    desc = "방어와 행정의 중심을 정비해 국가 안정도와 주요 성의 방어를 높입니다.",
    cond = { min_gold = 600, min_cities = 3 },
    effect = { gold = -600, stability = 12, defense = 8 },
    line = "새로운 도읍에서 천하를 호령할 기틀을 다지겠소.",
  },
  {
    id = "imperial_edict",
    name = "안민 칙령 반포",
    desc = "칙령을 내려 민심을 진정시키고 모든 성의 불안을 완화합니다.",
    cond = { min_gold = 350, min_stability = 30 },
    effect = { gold = -350, stability = 10, unrest = -12 },
    line = "왕명을 받들어 백성의 짐을 덜어주어라.",
  },
  {
    id = "recruit_talent",
    name = "재야 인재 초빙",
    desc = "후한 예물로 인재를 맞아 군사력과 정치 기반을 강화합니다.",
    cond = { min_gold = 450, min_year = 185 },
    effect = { gold = -450, stability = 4, troops = 800 },
    line = "천하의 인재들이 우리 깃발 아래 모이고 있소!",
  },
  {
    id = "tax_relief",
    name = "감세 구휼령",
    desc = "식량과 자금을 풀어 불안을 크게 낮추고 안정도를 끌어올립니다.",
    cond = { min_food = 800, min_gold = 200 },
    effect = { gold = -200, food = -800, stability = 14, unrest = -15 },
    line = "백성이 살아야 나라도 산다. 곳간을 열어라!",
  },
  {
    id = "war_tax",
    name = "전시 특별징수",
    desc = "긴급 군자금을 확보하지만 국가 안정도가 하락합니다.",
    cond = { min_cities = 2, min_stability = 45 },
    effect = { gold = 900, stability = -12, unrest = 8 },
    line = "지금은 사정이 급하다. 군자금부터 모아야 한다.",
  },
  {
    id = "border_fortify",
    name = "변경 방어선 구축",
    desc = "국경 성채를 보강해 전 세력 도시의 방어도를 높입니다.",
    cond = { min_gold = 500, min_cities = 2 },
    effect = { gold = -500, defense = 10, stability = 5 },
    line = "성벽을 높이 쌓으면 어떤 적도 함부로 넘보지 못할 것이오.",
  },
}

return M
