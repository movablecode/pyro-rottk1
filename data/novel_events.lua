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
      { label = "의형제의 맹세를 굳게 다진다", effect = { loyalty = 4, troops = 800, relation = 15 } },
      { label = "의병을 크게 일으켜 군비를 모은다", effect = { gold = 300, troops = 1200 } },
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
      { label = "엄격한 위세로 조정을 장악한다", effect = { gold = 500, loyalty = -2 } },
      { label = "백성과 문신을 달래어 안정을 꾀한다", effect = { food = 600, defense = 5 } },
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
      { label = "천하삼분지계를 받아들인다", effect = { loyalty = 3, gold = 400, food = 600, relation = 20 } },
      { label = "내정과 민생부터 굳건히 다진다", effect = { food = 900, defense = 6 } },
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
      { label = "조운의 충절을 크게 포상한다", effect = { loyalty = 5, troops = 600, relation = 15 } },
      { label = "군심을 추슬러 전열을 재정비한다", effect = { defense = 8, food = 500 } },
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
      { label = "화공을 전면 결행한다", effect = { troops = 1000, gold = 400 } },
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
      { label = "야간 기습으로 군량고를 불태운다", effect = { food = 900, troops = 700 } },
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
      { label = "의리를 높이 기려 사기를 북돋운다", effect = { loyalty = 5, troops = 600 } },
      { label = "군수 물자를 보충해 행군을 돕는다", effect = { food = 700, gold = 300 } },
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
      { label = "수공을 펼쳐 적군을 격퇴한다", effect = { troops = 800 } },
      { label = "성벽을 보강하고 백성을 대피시킨다", effect = { defense = 10, food = 500 } },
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
      { label = "전군을 북벌로 진격시킨다", effect = { loyalty = 4, troops = 1200, food = 800 } },
      { label = "병참과 내정을 먼저 탄탄히 한다", effect = { gold = 600, food = 1000, defense = 5 } },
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
      { label = "끝까지 전선을 지키며 결의를 다진다", effect = { loyalty = 5, defense = 10, troops = 800 } },
      { label = "질서 있게 철수해 후일을 도모한다", effect = { food = 900, gold = 500 } },
    },
  },
  {
    id = "nov_changban_bridge",
    title = "장판교의 일갈",
    min_year = 205, max_year = 215,
    required_generals = { "장비" },
    speaker = "장비",
    listener = nil,
    lines = {
      { speaker = "장비", text = "나는 연인 장익덕이다! 나와 죽음을 걸고 싸울 자는 앞으로 나와라!" },
      { speaker = "장비", text = "다리 뒤의 숲에 먼지를 일으켜 대군이 매복한 듯 보이게 하라!" },
    },
    choices = {
      { label = "호통으로 적의 기세를 꺾는다", effect = { loyalty = 4, troops = 700, defense = 6 } },
      { label = "신속히 퇴로를 정비한다", effect = { food = 600, defense = 8 } },
    },
  },
  {
    id = "nov_huarong_mercy",
    title = "화용도의 의리",
    min_year = 208, max_year = 216,
    required_generals = { "관우", "조조" },
    speaker = "조조",
    listener = "관우",
    lines = {
      { speaker = "조조", text = "장군, 지난날 오관육장의 인연을 잊지 않으셨을 줄 믿소." },
      { speaker = "관우", text = "군령은 무거우나, 입은 은혜를 저버릴 수도 없는 노릇이로구나." },
    },
    choices = {
      { label = "은의를 갚고 길을 열어 준다", effect = { relation = 20, loyalty = 2, gold = 300 } },
      { label = "군령을 따라 엄히 포박한다", effect = { troops = 900, gold = 500, relation = -20 } },
    },
  },
  {
    id = "nov_chicken_rib",
    title = "계륵의 탄식",
    min_year = 218, max_year = 224,
    required_generals = { "조조" },
    speaker = "조조",
    listener = nil,
    lines = {
      { speaker = "조조", text = "계륵이라... 먹자니 살이 없고, 버리자니 아깝구나." },
      { speaker = "조조", text = "한중을 둘러싼 이 긴 대치를 이제 결단할 때가 되었다." },
    },
    choices = {
      { label = "병력을 보존하고 철군한다", effect = { food = 900, defense = 6 } },
      { label = "마지막 공세로 승부를 본다", effect = { troops = 1000, loyalty = -1, gold = -200 } },
    },
  },
  {
    id = "nov_empty_fort",
    title = "공성계",
    min_year = 226, max_year = 236,
    required_generals = { "제갈량", "사마의" },
    speaker = "제갈량",
    listener = "사마의",
    lines = {
      { speaker = "제갈량", text = "성문을 활짝 열고 거문고 줄을 고르노라. 흔들리지 마라." },
      { speaker = "사마의", text = "평생 신중한 공명이 저리 여유로울 리 없다. 분명 복병이 있다!" },
    },
    choices = {
      { label = "침착히 거문고를 이어 탄다", effect = { defense = 10, loyalty = 4 } },
      { label = "후방 병력을 신속히 집결한다", effect = { troops = 800, food = 400 } },
    },
  },
  {
    id = "nov_seven_captures",
    title = "칠종칠금",
    min_year = 223, max_year = 232,
    required_generals = { "제갈량" },
    speaker = "제갈량",
    listener = nil,
    lines = {
      { speaker = "제갈량", text = "일곱 번 사로잡고 일곱 번 놓아주는 것이 진정으로 마음을 얻는 길입니다." },
      { speaker = "제갈량", text = "남방이 안정되어야 비로소 중원을 바라볼 수 있습니다." },
    },
    choices = {
      { label = "관대함으로 남방을 귀순시킨다", effect = { loyalty = 4, food = 800, gold = 400 } },
      { label = "군사 주둔으로 방비를 굳힌다", effect = { troops = 900, defense = 8 } },
    },
  },
  {
    id = "nov_ten_ambushes",
    title = "십면매복",
    min_year = 198, max_year = 208,
    required_generals = { "조조" },
    speaker = "조조",
    listener = nil,
    lines = {
      { speaker = "조조", text = "열 겹의 복병을 숨겨 두었으니, 적이 어느 길로 달아나든 빠져나가지 못하리라." },
    },
    choices = {
      { label = "매복을 발동해 대승을 거둔다", effect = { troops = 1000, gold = 500 } },
      { label = "항복을 유도해 피해를 줄인다", effect = { loyalty = 3, food = 700 } },
    },
  },
  {
    id = "nov_yellow_turban",
    title = "황건적의 봉기",
    min_year = 184, max_year = 191,
    required_generals = { "유비" },
    speaker = "유비",
    listener = nil,
    lines = {
      { speaker = "유비", text = "사방에서 백성들이 흩어지고 있소. 의병을 일으켜 질서를 바로잡아야 하오." },
      { speaker = "유비", text = "난세를 외면하지 않는 것이 곧 한실의 후예가 갈 길이지요." },
    },
    choices = {
      { label = "의병을 모아 토벌에 나선다", effect = { troops = 1100, loyalty = 3 } },
      { label = "피난민을 구휼하며 민심을 얻는다", effect = { food = 600, order = 5 } },
    },
  },
  {
    id = "nov_dongzhuo_deposition",
    title = "동탁의 폐립",
    min_year = 189, max_year = 195,
    required_generals = { "동탁" },
    speaker = "동탁",
    listener = nil,
    lines = {
      { speaker = "동탁", text = "약한 군주는 천하를 감당할 수 없다. 조정의 주인을 새로 세우겠다!" },
      { speaker = "동탁", text = "감히 내 뜻에 토를 다는 자가 있다면 칼로 답해 주마!" },
    },
    choices = {
      { label = "강압으로 조정을 장악한다", effect = { gold = 600, troops = 800, loyalty = -2 } },
      { label = "문신들의 반발을 달랜다", effect = { order = 4, food = 500 } },
    },
  },
  {
    id = "nov_anti_dong_coalition",
    title = "반동탁 연합",
    min_year = 189, max_year = 196,
    required_generals = { "원소", "조조" },
    speaker = "원소",
    listener = "조조",
    lines = {
      { speaker = "원소", text = "각지의 제후들이 모두 모였으니, 이제 맹세를 세워 동탁을 토벌하자!" },
      { speaker = "조조", text = "말로만 외치지 말고 먼저 칼을 뽑는 자가 진짜 영웅이지요." },
    },
    choices = {
      { label = "연합의 기세를 끌어올린다", effect = { troops = 1000, relation = 10 } },
      { label = "군량과 보급을 착실히 챙긴다", effect = { food = 800, gold = 300 } },
    },
  },
  {
    id = "nov_sishui_pass",
    title = "사수관의 화웅",
    min_year = 189, max_year = 196,
    required_generals = { "관우", "조조" },
    speaker = "조조",
    listener = "관우",
    lines = {
      { speaker = "관우", text = "술 한 잔을 따라 두십시오. 적장의 목을 베고 곧 돌아오겠습니다." },
      { speaker = "조조", text = "과연 천하의 용장이로다! 이 술이 식기도 전에 돌아왔구나!" },
    },
    choices = {
      { label = "관우의 공을 크게 치하한다", effect = { loyalty = 4, relation = 15, troops = 600 } },
      { label = "전군의 사기를 정비해 진격한다", effect = { troops = 900, gold = 300 } },
    },
  },
  {
    id = "nov_thousand_li_ride",
    title = "천리주단기",
    min_year = 196, max_year = 205,
    required_generals = { "관우", "조조" },
    speaker = "관우",
    listener = "조조",
    lines = {
      { speaker = "관우", text = "형님의 소식을 들었으니 황금과 봉작을 돌려드리고 떠나겠습니다." },
      { speaker = "조조", text = "진정한 의리를 지닌 사내다. 관문마다 길을 열어 주어라!" },
    },
    choices = {
      { label = "신의를 기려 보내 준다", effect = { relation = 20, order = 4 } },
      { label = "끝까지 만류하며 예우한다", effect = { loyalty = 3, gold = -150 } },
    },
  },
  {
    id = "nov_baidi_entrust",
    title = "백제성의 탁고",
    min_year = 220, max_year = 230,
    required_generals = { "유비", "제갈량" },
    speaker = "유비",
    listener = "제갈량",
    lines = {
      { speaker = "유비", text = "공명의 재주는 조비보다 열 배나 뛰어나다. 후사를 그대에게 맡기겠소." },
      { speaker = "제갈량", text = "신이 어찌 감히 충성을 다하지 않겠습니까! 목숨으로 보답하겠습니다." },
    },
    choices = {
      { label = "유지를 받들어 내정을 굳힌다", effect = { loyalty = 5, order = 6, food = 700 } },
      { label = "중원 회복의 군비를 다진다", effect = { troops = 1100, defense = 5 } },
    },
  },
  {
    id = "nov_plum_wine_heroes",
    title = "청매자주 논영웅",
    min_year = 195, max_year = 205,
    required_generals = { "조조", "유비" },
    speaker = "조조",
    listener = "유비",
    lines = {
      { speaker = "조조", text = "천하의 영웅은 오직 현덕 공과 나 조맹덕뿐이라오." },
      { speaker = "유비", text = "어이쿠, 천둥 소리에 젓가락을 떨어뜨리고 말았소." },
    },
    choices = {
      { label = "겸손으로 의심을 거둔다", effect = { order = 4, loyalty = 3 } },
      { label = "기상을 보여 위엄을 세운다", effect = { troops = 800, relation = -10 } },
    },
  },
  {
    id = "nov_single_blade",
    title = "단도부회",
    min_year = 212, max_year = 220,
    required_generals = { "관우" },
    speaker = "관우",
    listener = nil,
    lines = {
      { speaker = "관우", text = "칼 한 자루만 들고 건너가 형주의 일을 담판 짓겠다!" },
      { speaker = "관우", text = "의리와 기백이 서 있다면 천 명의 복병도 두렵지 않소." },
    },
    choices = {
      { label = "기세로 담판을 주도한다", effect = { loyalty = 4, gold = 300 } },
      { label = "우호적인 경계를 합의한다", effect = { relation = 15, food = 500 } },
    },
  },
  {
    id = "nov_hefei_800",
    title = "합비의 팔백 기병",
    min_year = 212, max_year = 222,
    required_generals = { "장료" },
    speaker = "장료",
    listener = nil,
    lines = {
      { speaker = "장료", text = "동트기 전에 적의 본진을 쳐서 십만 대군의 기를 꺾는다!" },
      { speaker = "장료", text = "정예 팔백이면 합비의 성문을 지키기에 넉넉하다!" },
    },
    choices = {
      { label = "기습 돌파를 감행한다", effect = { troops = 900, loyalty = 4 } },
      { label = "성곽 방비를 굳건히 한다", effect = { defense = 10 } },
    },
  },
  {
    id = "nov_yiling_fire",
    title = "이릉의 화염",
    min_year = 219, max_year = 226,
    required_generals = { "육손", "유비" },
    speaker = "육손",
    listener = "유비",
    lines = {
      { speaker = "육손", text = "숲에 이어 세운 영채는 불길 하나면 족합니다." },
      { speaker = "유비", text = "분노에 눈이 멀어 지형을 살피지 못했구나..." },
    },
    choices = {
      { label = "냉정히 방어선을 물린다", effect = { defense = 8, food = 600 } },
      { label = "결사 항전으로 병력을 모은다", effect = { troops = 1000, loyalty = 2 } },
    },
  },
  -- P16 expanded iconic scenes (27..30 -> total 30 scenes)
  {
    id = "nov_liubei_enters_shu",
    title = "유비의 입촉",
    min_year = 211, max_year = 218,
    required_generals = { "유비", "방통" },
    speaker = "유비",
    listener = "방통",
    lines = {
      { speaker = "방통", text = "천부의 땅 익주를 얻어야 천하삼분의 기틀이 완성됩니다." },
      { speaker = "유비", text = "백성의 피해를 줄이고 인덕으로 민심을 얻으라." },
    },
    choices = {
      { label = "민심을 얻으며 평정한다", effect = { food = 800, order = 6, loyalty = 3 } },
      { label = "신속히 성도를 압박한다", effect = { troops = 1000, gold = 300 } },
    },
  },
  {
    id = "nov_dingjunshan",
    title = "정군산의 황충",
    min_year = 216, max_year = 222,
    required_generals = { "황충" },
    speaker = "황충",
    listener = nil,
    lines = {
      { speaker = "황충", text = "이 백발의 노장이 정군산 고지를 단숨에 탈취해 보이겠소!" },
      { speaker = "황충", text = "아래로 굽어치는 기세를 누가 막을 수 있겠느냐!" },
    },
    choices = {
      { label = "고지를 점령하고 총공세한다", effect = { troops = 1000, loyalty = 4 } },
      { label = "보루를 굳혀 한중을 지킨다", effect = { defense = 10, food = 500 } },
    },
  },
  {
    id = "nov_chushibiao_v2",
    title = "출사표",
    min_year = 225, max_year = 232,
    required_generals = { "제갈량" },
    speaker = "제갈량",
    listener = nil,
    lines = {
      { speaker = "제갈량", text = "먼저 떠난 선제의 뜻을 받들어 몸이 다할 때까지 충성을 바치겠습니다." },
      { speaker = "제갈량", text = "전군, 한실 회복의 대의를 품고 북쪽으로 나아가라!" },
    },
    choices = {
      { label = "결연히 북벌을 출진한다", effect = { troops = 1200, loyalty = 5 } },
      { label = "군량과 내정을 다진다", effect = { food = 900, gold = 500 } },
    },
  },
  {
    id = "nov_jiangwei_north",
    title = "강유의 북벌",
    min_year = 240, max_year = 264,
    required_generals = { "강유" },
    speaker = "강유",
    listener = nil,
    lines = {
      { speaker = "강유", text = "승상의 유지가 아직 내 가슴에 살아 숨 쉬고 있습니다!" },
      { speaker = "강유", text = "기산의 바람을 가르며 중원 회복의 불씨를 이어 가겠다." },
    },
    choices = {
      { label = "강공으로 전선을 돌파한다", effect = { troops = 1000, loyalty = 3 } },
      { label = "관문 방어와 보급을 굳힌다", effect = { defense = 8, food = 700 } },
    },
  },
}
