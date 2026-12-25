-- data/novel_events.lua — 10 conditional Romance of the Three Kingdoms novel events (P3, v0.122.2)
-- Reuses P2 dialogue schema (id, title, speaker, listener, lines, choices) so src/render.lua
-- renders them directly in the 2-portrait dialogue modal.

return {
  {
    id = "nov_oath_peach_garden",
    title = "도원결의",
    min_year = 184, max_year = 195,
    required_generals = { "유비", "관우", "장비" },
    speaker = "유비",
    listener = "관우",
    lines = {
      { speaker = "유비", text = "비록 성은 다르나 의를 맺어 형제가 되었으니, 한날한시에 죽기를 맹세하오." },
      { speaker = "관우", text = "위로는 나라에 보답하고 아래로는 백성을 편안하게 하겠습니다." },
      { speaker = "장비", text = "누구든 형님과 배신하는 놈이 있으면 이 장비의 창을 피하지 못할 거요!" },
    },
    choices = {
      { label = "의형제의 맹세를 굳게 다진다", effect = { loyalty = 4, benevolence = 3, troops = 800, relation = 15 } },
      { label = "의병을 크게 일으켜 군비를 모은다", effect = { valor = 3, ambition = 2, gold = 300, troops = 1200 } },
    },
  },
  {
    id = "nov_dongzhuo_luoyang",
    title = "십상시의 난 · 낙양 입성",
    min_year = 189, max_year = 192,
    required_generals = { "동탁" },
    speaker = "동탁",
    listener = nil,
    lines = {
      { speaker = "동탁", text = "환관들이 어지럽힌 낙양이 내 손에 들어왔다. 이제 천하의 호령은 내가 내린다!" },
      { speaker = "동탁", text = "반발하는 제후들이 있다면 서량의 철기로 짓밟아버려라." },
    },
    choices = {
      { label = "엄격한 위세로 조정을 장악한다", effect = { ambition = 4, scheme = 3, gold = 500, loyalty = -2 } },
      { label = "백성과 문신을 달래어 안정을 꾀한다", effect = { benevolence = 3, food = 600, defense = 5 } },
    },
  },
  {
    id = "nov_three_visits",
    title = "삼고초려",
    min_year = 207, max_year = 225,
    required_generals = { "유비", "제갈량" },
    speaker = "유비",
    listener = "제갈량",
    lines = {
      { speaker = "유비", text = "한실이 기울고 백성이 도탄에 빠졌습니다. 선생의 가르침을 청합니다." },
      { speaker = "제갈량", text = "주공께서 세 번이나 찾아주신 정성에 보답하여 천하삼분지계를 아뢰겠습니다." },
    },
    choices = {
      { label = "천하삼분지계를 받아들인다", effect = { cunning = 4, loyalty = 3, gold = 400, food = 600, relation = 20 } },
      { label = "내정과 민생부터 굳건히 다진다", effect = { benevolence = 4, food = 900, defense = 6 } },
    },
  },
  {
    id = "nov_changban_zhaoyun",
    title = "장판파의 조운",
    min_year = 208, max_year = 225,
    required_generals = { "조운", "유비" },
    speaker = "조운",
    listener = "유비",
    lines = {
      { speaker = "조운", text = "적군 수만 속을 뚫고 공자님을 모셔왔습니다! 주공, 무사하십니다." },
      { speaker = "유비", text = "자룡이여, 그대의 충의는 천하가 모두 기억할 것이오!" },
    },
    choices = {
      { label = "조운의 충절을 크게 포상한다", effect = { loyalty = 5, valor = 3, troops = 600, relation = 15 } },
      { label = "군심을 추슬러 전열을 재정비한다", effect = { cunning = 3, defense = 8, food = 500 } },
    },
  },
  {
    id = "nov_red_cliffs_fire",
    title = "적벽대전 화공",
    min_year = 208, max_year = 220,
    required_generals = { "주유", "제갈량", "조조" },
    speaker = "주유",
    listener = "제갈량",
    lines = {
      { speaker = "주유", text = "동남풍이 불기 시작했소! 화공선이 닿는 순간 조조의 함대는 불바다가 될 것이오." },
      { speaker = "제갈량", text = "하늘도 뜻이 있으니, 이제 강동을 지킬 결정적 순간입니다." },
    },
    choices = {
      { label = "화공을 전면 결행한다", effect = { cunning = 4, scheme = 3, troops = 1000, gold = 400 } },
      { label = "수군 방어선과 보급을 보전한다", effect = { loyalty = 3, defense = 8, food = 800 } },
    },
  },
  {
    id = "nov_guandu_supply_burn",
    title = "관도대전 병량 소각",
    min_year = 200, max_year = 210,
    required_generals = { "조조", "원소" },
    speaker = "조조",
    listener = nil,
    lines = {
      { speaker = "조조", text = "오소의 군량고를 불태우면 원소의 대군은 하루아침에 무너진다!" },
      { speaker = "조조", text = "기병을 뽑아 밤새 달려가라. 승패는 오늘 밤에 갈린다." },
    },
    choices = {
      { label = "야간 기습으로 군량고를 불태운다", effect = { scheme = 4, ambition = 3, food = 900, troops = 700 } },
      { label = "정면 보루를 굳히며 지구전에 임한다", effect = { defense = 10, loyalty = 2, gold = 300 } },
    },
  },
  {
    id = "nov_guanyu_thousand_li",
    title = "천리주단기",
    min_year = 200, max_year = 220,
    required_generals = { "관우" },
    speaker = "관우",
    listener = nil,
    lines = {
      { speaker = "관우", text = "다섯 관문을 넘고 여섯 장수를 베어서라도, 형님께 돌아가는 길은 멈추지 않겠다." },
      { speaker = "관우", text = "의리는 천 리를 가도 변하지 않는 법이다." },
    },
    choices = {
      { label = "의리를 높이 기려 사기를 북돋운다", effect = { loyalty = 5, valor = 3, troops = 600 } },
      { label = "군수 물자를 보충해 행군을 돕는다", effect = { food = 700, gold = 300, benevolence = 2 } },
    },
  },
  {
    id = "nov_jingzhou_flood",
    title = "형주 수호 · 칠군 수몰",
    min_year = 219, max_year = 230,
    required_generals = { "관우" },
    speaker = "관우",
    listener = nil,
    lines = {
      { speaker = "관우", text = "가을 장마로 강물이 불어났다! 제방을 터뜨리면 적의 칠군이 물길에 갇힐 것이다." },
      { speaker = "관우", text = "형주의 관문은 내가 온몸으로 지켜내리라." },
    },
    choices = {
      { label = "수공을 펼쳐 적군을 격퇴한다", effect = { cunning = 4, valor = 3, troops = 800 } },
      { label = "성벽을 보강하고 백성을 대피시킨다", effect = { benevolence = 4, defense = 10, food = 500 } },
    },
  },
  {
    id = "nov_northern_memorial",
    title = "출사표와 북벌",
    min_year = 227, max_year = 240,
    required_generals = { "제갈량" },
    speaker = "제갈량",
    listener = nil,
    lines = {
      { speaker = "제갈량", text = "몸을 바치고 마음을 다해, 죽은 뒤에야 멈추겠나이다." },
      { speaker = "제갈량", text = "선제의 유지를 받들어 이제 기산을 향해 출정할 때가 왔습니다." },
    },
    choices = {
      { label = "전군을 북벌로 진격시킨다", effect = { loyalty = 4, ambition = 3, troops = 1200, food = 800 } },
      { label = "병참과 내정을 먼저 탄탄히 한다", effect = { cunning = 3, gold = 600, food = 1000, defense = 5 } },
    },
  },
  {
    id = "nov_wuzhangyuan_star",
    title = "오장원의 별",
    min_year = 234, max_year = 245,
    required_generals = { "제갈량", "사마의" },
    speaker = "제갈량",
    listener = "사마의",
    lines = {
      { speaker = "제갈량", text = "바람이 차갑구나. 내 생애 마지막 기약을 이 오장원에 두노라." },
      { speaker = "사마의", text = "천하의 기재를 상대로 한 긴 대치였다. 경의 지혜는 영원히 회자될 것이오." },
    },
    choices = {
      { label = "끝까지 전선을 지키며 결의를 다진다", effect = { loyalty = 5, cunning = 3, defense = 10, troops = 800 } },
      { label = "질서 있게 철수해 후일을 도모한다", effect = { scheme = 3, benevolence = 3, food = 900, gold = 500 } },
    },
  },
}
