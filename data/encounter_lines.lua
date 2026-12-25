-- data/encounter_lines.lua — P15 Pairwise officer encounter dialogue corpus (Korean)
-- Traits are strictly read-only. Pure LuaJIT 5.1.

local M = {}

local function pair_key(a, b)
  if a < b then return a .. "|" .. b end
  return b .. "|" .. a
end
M.pair_key = pair_key

M.PAIRS = {
  [pair_key("관우", "장비")] = {
    title = "도원의 형제",
    lines = {
      { speaker = "장비", text = "둘째 형님! 오늘도 술 한 잔 나누며 몸 좀 풀어 볼까요?" },
      { speaker = "관우", text = "익덕아, 경계를 늦추어선 안 되네. 그래도 한 잔쯤은 나쁘지 않겠구나." },
    },
  },
  [pair_key("유비", "조조")] = {
    title = "청매자주 논영웅",
    lines = {
      { speaker = "조조", text = "천하의 영웅이라 부를 만한 이는 오직 그대와 나뿐이오." },
      { speaker = "유비", text = "승상께서 과찬하십니다. 소인은 천둥에도 놀라는 범부일 뿐이오." },
    },
  },
  [pair_key("제갈량", "주유")] = {
    title = "지혜의 대결",
    lines = {
      { speaker = "주유", text = "공명, 조조의 수군을 무엇으로 깨뜨릴 수 있겠소?" },
      { speaker = "제갈량", text = "바람이 바뀌는 밤, 불꽃 하나면 장강이 대답할 것입니다." },
    },
  },
  [pair_key("사마의", "제갈량")] = {
    title = "천하의 호적수",
    lines = {
      { speaker = "제갈량", text = "중달은 왜 높은 성채 안에서만 움직이지 않는 것이오?" },
      { speaker = "사마의", text = "기다릴 줄 아는 자가 최후의 한 수를 거두는 법이오." },
    },
  },
  [pair_key("여포", "장비")] = {
    title = "호뢰관의 숙적",
    lines = {
      { speaker = "장비", text = "여포 네놈! 내 장팔사모가 다시 근질근질하다!" },
      { speaker = "여포", text = "흥, 덤빌 만한 사내가 그래도 한 명은 남아 있었구나." },
    },
  },
  [pair_key("손책", "주유")] = {
    title = "강동의 벗",
    lines = {
      { speaker = "손책", text = "공근아, 오늘도 우리 함께 강동의 새 아침을 열어 보자!" },
      { speaker = "주유", text = "백부의 뜻이 곧 나의 뜻이니 언제든 함께하겠습니다." },
    },
  },
  [pair_key("관우", "조조")] = {
    title = "은의와 군령",
    lines = {
      { speaker = "조조", text = "운장의 그 곧은 절개를 보면 내 마음도 늘 흔들리오." },
      { speaker = "관우", text = "입은 은혜는 잊지 않으나, 형님을 향한 뜻은 바꿀 수 없소." },
    },
  },
  [pair_key("조운", "유비")] = {
    title = "변치 않는 충절",
    lines = {
      { speaker = "조운", text = "주공께서 가시는 길이라면 백만 대군 속이라도 길을 열겠습니다." },
      { speaker = "유비", text = "자룡이 곁에 있어 나는 천 군을 얻은 것보다 든든하오." },
    },
  },
  [pair_key("강유", "제갈량")] = {
    title = "유지의 계승",
    lines = {
      { speaker = "제갈량", text = "백약아, 급한 공세보다 병사와 백성의 숨을 먼저 살펴라." },
      { speaker = "강유", text = "승상의 가르침을 가슴 깊이 새겨 따르겠습니다." },
    },
  },
  [pair_key("육손", "유비")] = {
    title = "이릉의 교훈",
    lines = {
      { speaker = "육손", text = "감정이 앞선 진형은 숲의 작은 불씨에도 무너지는 법입니다." },
      { speaker = "유비", text = "분노가 눈을 가렸음을 뼈저리게 깨달았노라..." },
    },
  },
  [pair_key("하후돈", "조조")] = {
    title = "맹덕의 방패",
    lines = {
      { speaker = "하후돈", text = "맹덕, 전선 걱정은 말게. 이 한 눈으로 두 배 더 살피겠네." },
      { speaker = "조조", text = "원양 자네만큼 믿을 수 있는 형제가 또 어디 있겠는가." },
    },
  },
}

M.FAMOUS_PAIRS = M.PAIRS

M.BY_TYPE = {
  sworn_reunion = {
    title = "도원의 재회",
    rel_delta = 10,
    loyalty_a = 2,
    loyalty_b = 2,
    lines = {
      { side = "left",  text = "오랜만에 다시 마주 앉았구나. 우리의 맹세는 여전히 단단하다." },
      { side = "right", text = "어려울 때일수록 서로의 등을 지켜 주자꾸나!" },
    },
  },
  rival_debate = {
    title = "맞수의 설전",
    rel_delta = -5,
    lines = {
      { side = "left",  text = "그대의 방식으로는 이 난세를 오래 버티지 못할 것이오." },
      { side = "right", text = "말이 아니라 결과로 누가 옳은지 증명해 보이겠소." },
    },
  },
  impeach = {
    title = "엄정한 탄핵",
    rel_delta = -10,
    loyalty_a = 1,
    loyalty_b = -2,
    lines = {
      { side = "left",  text = "기강을 어지럽힌 처사를 더는 눈감아 줄 수 없습니다." },
      { side = "right", text = "원칙만 내세우다가는 정작 큰 기회를 놓치게 될 것이오." },
    },
  },
  power_clash = {
    title = "권력의 충돌",
    rel_delta = -8,
    loyalty_a = -1,
    loyalty_b = -1,
    lines = {
      { side = "left",  text = "이 성의 지휘권을 두고 둘로 갈릴 수는 없소." },
      { side = "right", text = "내가 물러설 이유는 없소. 실력으로 결단을 냅시다." },
    },
  },
  banquet = {
    title = "화합의 주연",
    rel_delta = 8,
    loyalty_a = 1,
    loyalty_b = 1,
    lines = {
      { side = "left",  text = "모두 고생이 많았소. 오늘 밤엔 술잔을 들며 마음을 풉시다." },
      { side = "right", text = "덕분에 진영 분위기가 한층 따뜻해졌습니다!" },
    },
  },
  spar = {
    title = "무예 비무",
    rel_delta = 6,
    troops_delta = 100,
    lines = {
      { side = "left",  text = "칼날이 녹슬지 않았는지 가볍게 한 합 겨뤄 보겠소!" },
      { side = "right", text = "좋소! 병사들도 보고 있으니 기백을 제대로 보여 줍시다!" },
    },
  },
}

function M.get(name_a, name_b)
  if not name_a or not name_b then return nil end
  return M.PAIRS[pair_key(name_a, name_b)]
end

return M
