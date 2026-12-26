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
  -- P16 expanded iconic Romance pairs (12..20 -> total 20 pairs)
  [pair_key("유비", "관우")] = {
    title = "큰 형님과 둘째",
    kind = "sworn_reunion",
    lines = {
      { speaker = "유비", text = "운장, 험난한 길에서도 그대가 곁에 있어 마음을 놓소." },
      { speaker = "관우", text = "형님께서 가시는 곳이라면 천 리 밖이라도 기꺼이 따르겠습니다." },
    },
  },
  [pair_key("유비", "장비")] = {
    title = "형제의 다짐",
    kind = "sworn_reunion",
    lines = {
      { speaker = "장비", text = "형님! 앞길 막는 놈들은 이 장비가 먼저 쓸어버리겠소!" },
      { speaker = "유비", text = "익덕아, 용맹은 귀하나 백성과 군율도 함께 살펴 주구려." },
    },
  },
  [pair_key("조조", "사마의")] = {
    title = "늑대의 시선",
    kind = "power_clash",
    lines = {
      { speaker = "조조", text = "중달의 눈빛은 범상치 않구나. 곁에 두되 경계를 늦추지 않겠다." },
      { speaker = "사마의", text = "신은 오직 승상의 대업을 위해 묵묵히 힘을 보탤 뿐이옵니다." },
    },
  },
  [pair_key("손권", "주유")] = {
    title = "강동의 기둥",
    kind = "banquet",
    lines = {
      { speaker = "손권", text = "공근의 계책이 있어 장강의 물결이 든든하오." },
      { speaker = "주유", text = "주군께서 결단만 내려 주시면 강동의 함대는 곧장 나아갑니다." },
    },
  },
  [pair_key("손권", "노숙")] = {
    title = "자경의 큰 그림",
    kind = "banquet",
    lines = {
      { speaker = "노숙", text = "동쪽의 기반을 굳힌 뒤 유비와 손잡으면 천하의 균형이 섭니다." },
      { speaker = "손권", text = "자경의 안목은 언제나 나를 안심시키는구려." },
    },
  },
  [pair_key("손권", "육손")] = {
    title = "젊은 도독의 지략",
    kind = "banquet",
    lines = {
      { speaker = "손권", text = "백언, 그대의 침착함이 강동을 위기에서 구했소." },
      { speaker = "육손", text = "과찬이십니다. 신은 그저 때를 기다렸을 뿐입니다." },
    },
  },
  [pair_key("관우", "장료")] = {
    title = "두 무인의 신의",
    kind = "spar",
    lines = {
      { speaker = "장료", text = "적과 아군으로 마주해도 운장의 의리는 변함이 없군요." },
      { speaker = "관우", text = "문원 또한 진정한 무장이다. 다음 만남이 기대되는구려." },
    },
  },
  [pair_key("제갈량", "방통")] = {
    title = "와룡과 봉추",
    kind = "rival_debate",
    lines = {
      { speaker = "방통", text = "공명은 정석을 택하지만, 때론 파격이 더 빠른 법이지요." },
      { speaker = "제갈량", text = "사원의 날카로운 시선과 내 신중함이 합쳐지면 천하도 움직일 것입니다." },
    },
  },
  [pair_key("조조", "순욱")] = {
    title = "패도와 명분",
    kind = "impeach",
    lines = {
      { speaker = "순욱", text = "주공, 초심을 잊으시면 천하 선비의 마음이 떠날 것입니다." },
      { speaker = "조조", text = "문약의 뜻은 잘 아오. 허나 난세엔 결단이 필요할 때가 있소." },
    },
  },
  [pair_key("조조", "곽가")] = {
    title = "영웅과 기재",
    kind = "banquet",
    lines = {
      { speaker = "조조", text = "봉효가 곁에 있으니 백만 대군도 두렵지 않구나." },
      { speaker = "곽가", text = "주공의 결단이 빠르니 제 계책도 빛을 발합니다." },
    },
  },
  [pair_key("조조", "장료")] = {
    title = "합비의 믿음",
    kind = "banquet",
    lines = {
      { speaker = "조조", text = "문원, 동쪽 국경의 방비는 자네만 믿네." },
      { speaker = "장료", text = "신명을 바쳐 합비의 성문을 지키겠습니다." },
    },
  },
  [pair_key("황조", "유표")] = {
    title = "강하의 방패",
    kind = "banquet",
    lines = {
      { speaker = "유표", text = "강동 수군이 장강을 노리고 있소. 강하를 단단히 지켜 주시오." },
      { speaker = "황조", text = "제가 살아 있는 한 강동의 배 한 척도 들이지 않겠습니다." },
    },
  },
  [pair_key("관우", "황충")] = {
    title = "노장의 품격",
    kind = "spar",
    lines = {
      { speaker = "관우", text = "노장이라 부르지 마시오. 내 활은 아직 뜨겁소!" },
      { speaker = "황충", text = "과연 명불허전이군. 장부의 기개가 살아 있소." },
    },
  },
  [pair_key("주유", "노숙")] = {
    title = "강동의 뜻",
    kind = "banquet",
    lines = {
      { speaker = "주유", text = "자경, 내 뜻이 너무 앞서면 자네가 잡아 주구려." },
      { speaker = "노숙", text = "공근의 불꽃과 나의 균형이 강동을 지킬 것입니다." },
    },
  },
  [pair_key("주유", "감녕")] = {
    title = "수군의 쌍검",
    kind = "spar",
    lines = {
      { speaker = "주유", text = "흥패, 오늘 밤 강 위에서 선봉을 맡아 줄 수 있겠소?" },
      { speaker = "감녕", text = "도독께서 명하시면 불바다 속이라도 뚫어 보이겠소!" },
    },
  },
  [pair_key("원소", "전풍")] = {
    title = "충언과 체면",
    kind = "impeach",
    lines = {
      { speaker = "원소", text = "주공, 지금은 급히 강을 건널 때가 아닙니다!" },
      { speaker = "전풍", text = "사기를 꺾는 직언은 이제 그만두거라." },
    },
  },
  [pair_key("여포", "초선")] = {
    title = "달빛과 방천화극",
    kind = "banquet",
    lines = {
      { speaker = "여포", text = "그대만 곁에 있다면 천하의 어떤 적도 우습지!" },
      { speaker = "초선", text = "장군님의 마음이 흔들리지 않기를 바랄 뿐이에요." },
    },
  },
  [pair_key("마초", "장비")] = {
    title = "가맹관의 밤",
    kind = "spar",
    lines = {
      { speaker = "장비", text = "횃불을 밝혀라! 밤새도록 창을 맞대고 겨뤄 보자!" },
      { speaker = "마초", text = "과연 천하의 호걸이구나. 피가 끓어오른다!" },
    },
  },
  [pair_key("유종", "유표")] = {
    title = "형주의 계승",
    kind = "banquet",
    lines = {
      { speaker = "유표", text = "형이 어지러울수록 형주의 문맥을 지킬 줄 알아야 하느니라." },
      { speaker = "유종", text = "아버님의 뜻을 받들어 백성들을 편안히 지켜 내겠습니다." },
    },
  },
  [pair_key("손권", "감녕")] = {
    title = "강동의 칼날",
    kind = "banquet",
    lines = {
      { speaker = "손권", text = "조조에게 장료가 있다면 나에겐 흥패가 있소!" },
      { speaker = "감녕", text = "언제든 명만 내리시면 적진을 갈라 놓겠소!" },
    },
  },
  [pair_key("조조", "허저")] = {
    title = "호후의 맹세",
    kind = "sworn_reunion",
    lines = {
      { speaker = "조조", text = "호후, 오늘도 내 곁을 지켜 주어 고맙네." },
      { speaker = "허저", text = "주공이 계신 곳이 곧 신이 지킬 자리입니다!" },
    },
  },
  [pair_key("진궁", "조조")] = {
    title = "갈라진 길",
    kind = "impeach",
    lines = {
      { speaker = "진궁", text = "의리를 저버린 패업이 어찌 천하의 마음을 얻겠소!" },
      { speaker = "조조", text = "공대, 뜻을 달리했더라도 옛 정까지 버리기는 아쉽구나." },
    },
  },
  [pair_key("제갈량", "마속")] = {
    title = "산 위와 물길",
    kind = "rival_debate",
    lines = {
      { speaker = "제갈량", text = "지형을 잘 살피라 했거늘, 병법은 책 속에만 있지 않소." },
      { speaker = "마속", text = "소생의 판단으로 반드시 승리해 보이겠습니다." },
    },
  },
  [pair_key("유비", "제갈량")] = {
    title = "수어지교",
    kind = "sworn_reunion",
    lines = {
      { speaker = "유비", text = "공명이 곁에 있어 물고기가 물을 만난 듯하오." },
      { speaker = "제갈량", text = "주공의 인덕이 있기에 신의 계책도 빛납니다." },
    },
  },
  [pair_key("사마의", "사마소")] = {
    title = "조용한 계승",
    kind = "banquet",
    lines = {
      { speaker = "사마의", text = "서두르지 말고 때가 무르익을 때까지 숨을 죽여라." },
      { speaker = "사마소", text = "아버님의 뜻을 이어 흐름을 지켜보겠습니다." },
    },
  },
  [pair_key("관우", "관평")] = {
    title = "부자의 의리",
    kind = "sworn_reunion",
    lines = {
      { speaker = "관우", text = "평아, 무예보다 먼저 마음을 곧게 다듬어야 한다." },
      { speaker = "관평", text = "아버님의 가르침을 평생 잊지 않겠습니다." },
    },
  },
  [pair_key("조조", "전위")] = {
    title = "악래의 충혼",
    kind = "sworn_reunion",
    lines = {
      { speaker = "전위", text = "주공께서 편안히 쉬실 수 있다면 이 성문 앞은 제가 지키겠습니다!" },
      { speaker = "조조", text = "고마우이, 전위. 자네가 있어 밤잠을 편히 자네." },
    },
  },
  [pair_key("황충", "엄안")] = {
    title = "백발의 쌍벽",
    kind = "spar",
    lines = {
      { speaker = "황충", text = "우리 늙은이들이 앞장서면 젊은이들도 분발할 것이오!" },
      { speaker = "엄안", text = "하하, 백발의 기백이 아직 살아 있음을 보여 줍시다!" },
    },
  },
  [pair_key("원소", "조조")] = {
    title = "옛 벗의 결별",
    kind = "rival_debate",
    lines = {
      { speaker = "원소", text = "본초, 자네는 지나치게 망설이다 큰 기회를 놓치오." },
      { speaker = "조조", text = "맹덕이야말로 신의보다 권모만 앞세우는구나!" },
    },
  },
  [pair_key("손권", "장소")] = {
    title = "안팎의 기둥",
    kind = "banquet",
    lines = {
      { speaker = "손권", text = "자포 선생께서 계시니 강동의 내정이 흔들리지 않소." },
      { speaker = "장소", text = "안정을 지키는 것이 장기전의 뿌리입니다." },
    },
  },
  [pair_key("유비", "서서")] = {
    title = "눈물의 천거",
    kind = "sworn_reunion",
    lines = {
      { speaker = "유비", text = "어머니를 위해 떠나야 하는 그대의 효심을 막지 않겠소." },
      { speaker = "서서", text = "부디 와룡 제갈량을 세 번이라도 찾아 모시십시오." },
    },
  },
  [pair_key("조조", "가후")] = {
    title = "완성의 교훈",
    kind = "banquet",
    lines = {
      { speaker = "조조", text = "지난날 나를 가장 곤혹스럽게 만든 책사가 자네일세." },
      { speaker = "가후", text = "오직 살아남을 수를 두었을 뿐입니다, 승상." },
    },
  },
  [pair_key("관우", "주창")] = {
    title = "충직한 그림자",
    kind = "sworn_reunion",
    lines = {
      { speaker = "관우", text = "장군님께서 가시는 길이라면 끝까지 뒤를 따르겠습니다!" },
      { speaker = "주창", text = "자네의 그 변치 않는 의리를 높이 사네." },
    },
  },
  [pair_key("장비", "관흥")] = {
    title = "호랑이의 계승",
    kind = "spar",
    lines = {
      { speaker = "장비", text = "삼촌, 아버님과 나란히 선봉에 설 힘을 보여 드리겠습니다!" },
      { speaker = "관흥", text = "좋아, 어디 그 기백을 한 번 겨뤄 보자꾸나!" },
    },
  },
  [pair_key("맹획", "축융")] = {
    title = "남방의 부부",
    kind = "banquet",
    lines = {
      { speaker = "맹획", text = "불꽃 같은 그대가 곁에 있어 두려울 게 없구려!" },
      { speaker = "축융", text = "누구든 남방을 넘보면 비도로 맞서 주겠소." },
    },
  },
  [pair_key("강유", "등애")] = {
    title = "서방의 맞수",
    kind = "rival_debate",
    lines = {
      { speaker = "강유", text = "승상의 유지가 있는 한 북벌은 멈추지 않는다!" },
      { speaker = "등애", text = "서촉의 국력이 다할 때까지 나는 성문을 지키겠다." },
    },
  },
  [pair_key("조조", "조비")] = {
    title = "부자의 제업",
    kind = "power_clash",
    lines = {
      { speaker = "조조", text = "아비의 업적을 잇기엔 아직 시련이 많이 남았느니라." },
      { speaker = "조비", text = "반드시 부왕보다 더 굳건한 제국을 세우겠습니다." },
    },
  },
  [pair_key("조비", "조식")] = {
    title = "칠보의 그림자",
    kind = "impeach",
    lines = {
      { speaker = "조비", text = "재주는 귀하나 권력의 자리는 단 한 사람뿐이다." },
      { speaker = "조식", text = "형님의 뜻을 따르며 조용히 시를 읊겠나이다." },
    },
  },
  [pair_key("손견", "손책")] = {
    title = "강동의 호랑이 부자",
    kind = "sworn_reunion",
    lines = {
      { speaker = "손견", text = "아들아, 난세의 파도는 정면으로 가르며 나아가는 것이다!" },
      { speaker = "손책", text = "아버님의 호방한 기상을 평생 본받겠습니다!" },
    },
  },
  [pair_key("손책", "손권")] = {
    title = "강동의 유언",
    kind = "sworn_reunion",
    lines = {
      { speaker = "손책", text = "안의 일은 장소에게, 밖의 일은 주유에게 물어라." },
      { speaker = "손권", text = "형님의 유지를 받아 강동을 굳건히 지키겠습니다!" },
    },
  },
  [pair_key("육손", "육항")] = {
    title = "지략의 계승",
    kind = "banquet",
    lines = {
      { speaker = "육손", text = "조급함만 경계하면 어떤 강적도 스스로 무너진다." },
      { speaker = "육항", text = "아버님의 침착함을 가슴에 새기겠습니다." },
    },
  },
  [pair_key("동탁", "여포")] = {
    title = "파열의 서막",
    kind = "power_clash",
    lines = {
      { speaker = "동탁", text = "봉선, 너를 거둔 은혜를 잊지 마라!" },
      { speaker = "여포", text = "내 앞길을 가로막는다면 그 누구라도 용서치 않겠다!" },
    },
  },
  [pair_key("원소", "저수")] = {
    title = "굽히지 않는 충간",
    kind = "impeach",
    lines = {
      { speaker = "원소", text = "강을 건너는 대신 보급을 다져 지치게 만드십시오." },
      { speaker = "저수", text = "쓸데없는 소리로 대군의 기세를 꺾지 마라!" },
    },
  },
  [pair_key("황충", "위연")] = {
    title = "노장과 맹장의 대립",
    kind = "rival_debate",
    lines = {
      { speaker = "황충", text = "공적은 서두른 자가 아니라 끝까지 버틴 자의 것이다!" },
      { speaker = "위연", text = "앞장서 적진을 가른 건 바로 나 위연이오!" },
    },
  },
  [pair_key("조조", "정욱")] = {
    title = "냉혹한 참모",
    kind = "power_clash",
    lines = {
      { speaker = "조조", text = "중덕의 계책은 날카롭지만 때론 지나치게 매섭구나." },
      { speaker = "정욱", text = "난세에 무른 결단은 결국 아군만 해칠 뿐입니다." },
    },
  },
  [pair_key("조조", "순유")] = {
    title = "열두 가지 기책",
    kind = "banquet",
    lines = {
      { speaker = "조조", text = "공달의 계책은 소리가 없어도 늘 적의 정곡을 찌르는구려." },
      { speaker = "순유", text = "승상의 결단이 빠르니 작은 수도 큰 바람을 일으킵니다." },
    },
  },
  [pair_key("손권", "여몽")] = {
    title = "괄목상대의 신뢰",
    kind = "banquet",
    lines = {
      { speaker = "손권", text = "이제는 학식과 지략까지 갖추었으니 강동의 큰 기둥이오." },
      { speaker = "여몽", text = "주군께서 배움을 장려해 주신 덕분입니다." },
    },
  },
  [pair_key("유비", "법정")] = {
    title = "익주의 두뇌",
    kind = "banquet",
    lines = {
      { speaker = "유비", text = "효직의 냉철한 직언이 있어 한중의 길을 열었소." },
      { speaker = "법정", text = "주공의 인덕과 신의 실리가 함께 움직여야 천하가 열립니다." },
    },
  },
  [pair_key("관우", "방덕")] = {
    title = "관을 진 결전",
    kind = "spar",
    lines = {
      { speaker = "관우", text = "내 시신을 담을 관을 준비해 두었다. 물러서지 않겠다!" },
      { speaker = "방덕", text = "무서운 결기를 지닌 적장이로다. 전력을 다하겠다!" },
    },
  },
  [pair_key("장비", "엄안")] = {
    title = "의리에 감복한 노장",
    kind = "sworn_reunion",
    lines = {
      { speaker = "장비", text = "목을 벨지언정 항복은 없다!" },
      { speaker = "엄안", text = "호탕한 기개에 반했소! 묶은 줄을 풀고 어른으로 모시겠소!" },
    },
  },
  [pair_key("마초", "마대")] = {
    title = "서량의 마지막 불꽃",
    kind = "sworn_reunion",
    lines = {
      { speaker = "마초", text = "아우야, 우리가 지키는 한 서량의 기백은 사라지지 않는다." },
      { speaker = "마대", text = "형님의 뒤를 끝까지 따르겠습니다." },
    },
  },
  [pair_key("등애", "종회")] = {
    title = "성도 앞의 경쟁",
    kind = "power_clash",
    lines = {
      { speaker = "등애", text = "음평의 절벽을 넘어 성도에 먼저 닿은 것은 나다!" },
      { speaker = "종회", text = "공적을 독차지하려는 오만함은 오래가지 못할 것이다." },
    },
  },
  [pair_key("조조", "장합")] = {
    title = "지모의 귀순",
    kind = "banquet",
    lines = {
      { speaker = "조조", text = "준예, 자네가 합류해 준 덕분에 하북의 균형이 무너졌소." },
      { speaker = "장합", text = "현명한 주군을 만나 재주를 펼치게 되어 영광입니다." },
    },
  },
  [pair_key("손권", "주태")] = {
    title = "열두 흉터의 방패",
    kind = "sworn_reunion",
    lines = {
      { speaker = "손권", text = "유표군과 싸우던 날 자네가 내 목숨을 구해 주었지." },
      { speaker = "주태", text = "주군의 안위를 지키는 것이 신의 본분입니다." },
    },
  },
  [pair_key("유비", "간옹")] = {
    title = "고향 벗의 웃음",
    kind = "banquet",
    lines = {
      { speaker = "유비", text = "헌화, 난세에도 자네 덕분에 한 번씩 웃을 수 있구려." },
      { speaker = "간옹", text = "주공께서 편히 쉬셔야 백성도 기운을 내는 법입니다." },
    },
  },
  [pair_key("제갈량", "위연")] = {
    title = "자오곡의 논쟁",
    kind = "rival_debate",
    lines = {
      { speaker = "제갈량", text = "기습으로 장안을 치자는 뜻은 알겠으나 위험이 너무 큽니다." },
      { speaker = "위연", text = "안정만 따지다가는 평생 중원의 문을 못 엽니다!" },
    },
  },
  [pair_key("조조", "조홍")] = {
    title = "말을 내어 준 충의",
    kind = "sworn_reunion",
    lines = {
      { speaker = "조조", text = "자렴, 그날 자네가 말을 내주지 않았더라면 내가 없었을 걸세." },
      { speaker = "조홍", text = "주공만 무사하시다면 신은 걸어서라도 따라갑니다." },
    },
  },
  [pair_key("손권", "태사자")] = {
    title = "강동의 맹장",
    kind = "banquet",
    lines = {
      { speaker = "손권", text = "형의 뒤를 이어 자네에게 동쪽 변경을 맡기겠소." },
      { speaker = "태사자", text = "신명을 다해 강동의 울타리가 되겠습니다." },
    },
  },
  [pair_key("동탁", "이각")] = {
    title = "서량의 거친 칼",
    kind = "banquet",
    lines = {
      { speaker = "동탁", text = "장안의 성문은 네놈들이 단단히 틀어막아라!" },
      { speaker = "이각", text = "명령만 내리시면 반항하는 놈들은 모조리 베겠습니다." },
    },
  },
  [pair_key("원소", "안량")] = {
    title = "하북의 선봉",
    kind = "banquet",
    lines = {
      { speaker = "원소", text = "백마에서 조조의 기를 꺾고 돌아오너라!" },
      { speaker = "안량", text = "한 합에 적장의 목을 취해 바치겠습니다!" },
    },
  },
  [pair_key("유비", "마초")] = {
    title = "서량의 합류",
    kind = "sworn_reunion",
    lines = {
      { speaker = "유비", text = "금마초가 우리 진영에 와 주었으니 천하가 들썩이겠소!" },
      { speaker = "마초", text = "인덕의 군주 아래에서 명예롭게 싸우겠습니다." },
    },
  },
  [pair_key("유비", "황충")] = {
    title = "노장의 맹세",
    kind = "sworn_reunion",
    lines = {
      { speaker = "유비", text = "백발의 노장이 어찌 이리도 기개가 넘치는구려!" },
      { speaker = "황충", text = "주공의 은혜에 정군산 승리로 보답하겠습니다." },
    },
  },
  [pair_key("조조", "장수")] = {
    title = "과거를 묻지 않는 도량",
    kind = "banquet",
    lines = {
      { speaker = "조조", text = "지난 일은 묻지 않겠다. 재주 있는 자라면 기꺼이 쓰마." },
      { speaker = "장수", text = "관대한 도량에 감복하여 충성을 다하겠습니다." },
    },
  },
  [pair_key("조조", "악진")] = {
    title = "선봉의 작은 거인",
    kind = "banquet",
    lines = {
      { speaker = "조조", text = "가장 먼저 성벽을 오르는 그대의 용맹을 높이 사네." },
      { speaker = "악진", text = "앞으로도 맨 앞에서 길을 열겠습니다!" },
    },
  },
  [pair_key("손권", "정보")] = {
    title = "노장의 충언",
    kind = "banquet",
    lines = {
      { speaker = "손권", text = "덕모의 오랜 경험이 있어 강동이 흔들리지 않소." },
      { speaker = "정보", text = "젊은 주군을 받들어 끝까지 지키겠습니다." },
    },
  },
  [pair_key("주유", "황개")] = {
    title = "화공의 결의",
    kind = "sworn_reunion",
    lines = {
      { speaker = "주유", text = "노장군의 등이 상할 텐데 정말 괜찮으시겠소?" },
      { speaker = "황개", text = "강동의 승리만 얻을 수 있다면 무엇이 아깝겠소!" },
    },
  },
  [pair_key("여포", "진궁")] = {
    title = "엇갈린 지략",
    kind = "rival_debate",
    lines = {
      { speaker = "여포", text = "공대의 계책은 좋은데 너무 조심스럽지 않은가?" },
      { speaker = "진궁", text = "주군께서 제 말을 한 번만 들어주셨다면 상황이 달랐을 것입니다." },
    },
  },
  [pair_key("사마의", "곽회")] = {
    title = "서방 방어의 약속",
    kind = "banquet",
    lines = {
      { speaker = "사마의", text = "백제, 서방의 관문은 자네의 신중함을 믿겠소." },
      { speaker = "곽회", text = "강유의 기동에도 빈틈없이 대비해 두겠습니다." },
    },
  },
  [pair_key("유비", "방통")] = {
    title = "봉추의 출사",
    kind = "banquet",
    lines = {
      { speaker = "유비", text = "오랜 기다림 끝에 봉추를 얻었으니 천하가 머지않았소." },
      { speaker = "방통", text = "지휘봉을 쥐는 날까지 숨은 계책을 다 바치겠습니다." },
    },
  },
  [pair_key("관우", "조운")] = {
    title = "의리와 충직",
    kind = "spar",
    lines = {
      { speaker = "관우", text = "자룡의 창끝은 맑은 바람처럼 빈틈이 없구려." },
      { speaker = "조운", text = "운장 장군의 위엄이야말로 삼군의 기둥입니다." },
    },
  },
  [pair_key("주유", "여몽")] = {
    title = "선배와 후배",
    kind = "spar",
    lines = {
      { speaker = "주유", text = "자명, 무예뿐 아니라 병서도 가까이하면 대성할 것이오." },
      { speaker = "여몽", text = "도독의 가르침을 하루도 거르지 않고 새기겠습니다." },
    },
  },
  [pair_key("사마의", "장합")] = {
    title = "진영의 호흡",
    kind = "power_clash",
    lines = {
      { speaker = "사마의", text = "서촉의 험로에서도 그대의 기동력이 큰 힘이 되었소." },
      { speaker = "장합", text = "태위의 큰 판 아래 제 몫을 다할 뿐입니다." },
    },
  },
  [pair_key("조운", "황충")] = {
    title = "백마와 백발",
    kind = "spar",
    lines = {
      { speaker = "조운", text = "노장군의 활솜씨 덕분에 한중의 승기를 잡았소." },
      { speaker = "황충", text = "자룡과 함께 싸우니 이 늙은 몸도 젊어지는구나!" },
    },
  },
  [pair_key("동탁", "이유")] = {
    title = "권모의 밀담",
    kind = "power_clash",
    lines = {
      { speaker = "동탁", text = "천자를 움직이는 한 제후들은 모두 손바닥 안이다." },
      { speaker = "이유", text = "민심을 잃지 않도록 한 수 더 살피셔야 합니다." },
    },
  },
  [pair_key("강유", "종회")] = {
    title = "촉의 마지막 불꽃",
    kind = "power_clash",
    lines = {
      { speaker = "강유", text = "그대의 야심이 촉을 되살릴 마지막 불씨가 되길 바라오." },
      { speaker = "종회", text = "강유의 기개가 사그라들지 않은 줄 잘 알았소." },
    },
  },
  [pair_key("제갈량", "비의")] = {
    title = "부드러운 보좌",
    kind = "banquet",
    lines = {
      { speaker = "제갈량", text = "안팎의 균형을 잡는 일은 자네의 큰 도량이 필요하네." },
      { speaker = "비의", text = "승상의 뜻이 끊기지 않도록 온힘을 다하겠습니다." },
    },
  },

  [pair_key("유비", "손권")] = {
    title = "형주와 동맹의 무게",
    kind = "rival_debate",
    lines = {
      { speaker = "유비", text = "오나라와 촉이 손을 잡는 한 천하는 쉽게 기울지 않을 것이오." },
      { speaker = "손권", text = "신의를 지키는 동맹이라면 강동의 배들도 언제든 함께하겠소." },
    },
  },
  [pair_key("유비", "위연")] = {
    title = "한중 태수의 기개",
    kind = "sworn_reunion",
    lines = {
      { speaker = "유비", text = "한중이라는 천험의 요새를 문장에게 맡기오." },
      { speaker = "위연", text = "조조가 직접 대군을 이끌고 와도 문은 열리지 않을 것입니다!" },
    },
  },
  [pair_key("유비", "강유")] = {
    title = "젊은 인재의 뜻",
    kind = "banquet",
    lines = {
      { speaker = "유비", text = "서촉의 미래가 자네 같은 젊은 장수의 어깨에 달려 있소." },
      { speaker = "강유", text = "어르신들의 대업을 끝까지 이어 나가겠습니다." },
    },
  },
  [pair_key("유비", "노숙")] = {
    title = "대의의 중재자",
    kind = "banquet",
    lines = {
      { speaker = "유비", text = "자경의 너그러움이 있었기에 두 나라가 다시 손을 잡았소." },
      { speaker = "노숙", text = "큰 판을 지키려는 마음만은 예나 지금이나 같습니다." },
    },
  },
  [pair_key("조조", "서황")] = {
    title = "주아부의 풍모",
    kind = "banquet",
    lines = {
      { speaker = "조조", text = "진영이 흐트러지지 않으니 옛 명장 주아부를 보는 듯하오." },
      { speaker = "서황", text = "군율과 평정을 지키는 것이 장수의 본분입니다." },
    },
  },
  [pair_key("조조", "조인")] = {
    title = "난공불락의 수비",
    kind = "sworn_reunion",
    lines = {
      { speaker = "조조", text = "가장 위험한 성을 맡길 사람은 결국 자효뿐이네." },
      { speaker = "조인", text = "성이 무너져도 물러서지 않겠습니다." },
    },
  },
  [pair_key("관우", "여몽")] = {
    title = "강동과 형주의 대립",
    kind = "rival_debate",
    lines = {
      { speaker = "관우", text = "강동의 맹세가 변치 않는다면 창을 들 일은 없을 것이오." },
      { speaker = "여몽", text = "장군께서 방심하지 않으신다면 강동도 예를 지키겠소." },
    },
  },
  [pair_key("유비", "주유")] = {
    title = "장강의 미묘한 긴장",
    kind = "rival_debate",
    lines = {
      { speaker = "유비", text = "공근의 지략 덕분에 적벽에서 천하의 흐름이 바뀌었소." },
      { speaker = "주유", text = "현덕 공의 뜻도 크나 강동의 이익 또한 소중하오." },
    },
  },

  [pair_key("유비", "여몽")] = {
    title = "형주의 그림자",
    kind = "rival_debate",
    lines = {
      { speaker = "유비", text = "강동의 뜻은 잘 아나 신의 없는 기습은 천하의 비웃음을 살 뿐이오." },
      { speaker = "여몽", text = "군사는 오직 나라의 안위를 따라 움직일 뿐입니다." },
    },
  },
  [pair_key("유비", "감녕")] = {
    title = "강동의 호걸",
    kind = "banquet",
    lines = {
      { speaker = "유비", text = "흥패의 용맹이 과연 소문대로 호방하구려." },
      { speaker = "감녕", text = "현덕 공의 너그러운 인덕 또한 천하에 자자합니다." },
    },
  },
  [pair_key("유비", "주태")] = {
    title = "묵묵한 충신",
    kind = "banquet",
    lines = {
      { speaker = "유비", text = "말보다 행동으로 주군을 지키는 모습이 경이롭소." },
      { speaker = "주태", text = "신은 오직 주공의 곁을 지킬 뿐입니다." },
    },
  },
  [pair_key("유비", "황개")] = {
    title = "강동의 노장",
    kind = "banquet",
    lines = {
      { speaker = "유비", text = "노장군의 기백이 여전히 불꽃처럼 뜨겁구려." },
      { speaker = "황개", text = "적벽의 바람을 기억하며 오늘도 칼을 닦습니다." },
    },
  },
  [pair_key("관우", "태사자")] = {
    title = "무인의 예우",
    kind = "spar",
    lines = {
      { speaker = "관우", text = "강동의 명궁이라 들었는데 눈빛이 실로 맑구려." },
      { speaker = "태사자", text = "운장 공과 겨루어 본 것만으로 큰 영광입니다." },
    },
  },
  [pair_key("장비", "조운")] = {
    title = "형제의 든든한 벗",
    kind = "banquet",
    lines = {
      { speaker = "장비", text = "자룡, 자네와 함께 달릴 때면 백만 대군도 겁나지 않네!" },
      { speaker = "조운", text = "익덕 장군의 호쾌한 기세에 저도 힘이 납니다." },
    },
  },
  [pair_key("관우", "감녕")] = {
    title = "장강의 맞수",
    kind = "rival_debate",
    lines = {
      { speaker = "관우", text = "금방울을 차고 달려드는 담력은 실로 인정하오." },
      { speaker = "감녕", text = "언월도의 위명 아래서도 물러서지 않겠습니다." },
    },
  },
  [pair_key("장비", "여몽")] = {
    title = "거친 기백과 식견",
    kind = "rival_debate",
    lines = {
      { speaker = "장비", text = "잔꾀보다 정면 승부가 진짜 사내의 길 아니겠나!" },
      { speaker = "여몽", text = "용기 위에 식견이 더해져야 오래도록 이기는 법입니다." },
    },
  },

  [pair_key("유비", "서황")] = {
    title = "절도 있는 명장",
    kind = "banquet",
    lines = {
      { speaker = "유비", text = "진영이 흐트러짐 없으니 과연 옛 명장의 풍모로구려." },
      { speaker = "서황", text = "현덕 공의 덕망 또한 전장에 널리 알려져 있습니다." },
    },
  },
  [pair_key("유비", "조인")] = {
    title = "번성의 강자",
    kind = "rival_debate",
    lines = {
      { speaker = "유비", text = "포위 속에서도 흔들리지 않는 수비, 대단한 뚝심이오." },
      { speaker = "조인", text = "성을 지키는 것은 장수의 첫 번째 도리입니다." },
    },
  },
  [pair_key("유비", "하후돈")] = {
    title = "둔전의 의지",
    kind = "rival_debate",
    lines = {
      { speaker = "유비", text = "전장뿐 아니라 백성의 밭까지 직접 챙긴다는 말을 들었소." },
      { speaker = "하후돈", text = "살아남아 다시 싸우려면 군량이 우선 아니겠소." },
    },
  },
  [pair_key("유비", "장료")] = {
    title = "합비의 맹장",
    kind = "rival_debate",
    lines = {
      { speaker = "유비", text = "문원의 용맹과 예의는 적장으로서도 깊이 존중하오." },
      { speaker = "장료", text = "현덕 공의 인덕 또한 천하의 귀감이오." },
    },
  },
  [pair_key("유비", "장합")] = {
    title = "유연한 지장",
    kind = "rival_debate",
    lines = {
      { speaker = "유비", text = "험한 지형을 손바닥 보듯 다루는 솜씨가 놀랍소." },
      { speaker = "장합", text = "형세를 읽을 뿐, 특별할 것은 없습니다." },
    },
  },
  [pair_key("관우", "조인")] = {
    title = "번성 공방의 호적수",
    kind = "power_clash",
    lines = {
      { speaker = "관우", text = "굳센 방패로군. 이 언월도로 정면에서 가르리다." },
      { speaker = "조인", text = "성이 무너질 때까지 한 걸음도 물러서지 않겠다." },
    },
  },
  [pair_key("관우", "하후돈")] = {
    title = "오관의 재회",
    kind = "spar",
    lines = {
      { speaker = "관우", text = "한 눈을 잃고도 흔들림 없는 눈빛, 경의를 표하오." },
      { speaker = "하후돈", text = "운장 공의 칼솜씨와 다시 겨루어 보고 싶었소." },
    },
  },
  [pair_key("관우", "전위")] = {
    title = "쌍극과 언월도",
    kind = "spar",
    lines = {
      { speaker = "관우", text = "주공을 향한 충심이 칼끝에 고스란히 실려 있구려." },
      { speaker = "전위", text = "이 쌍극이 있는 한 누구도 막아 내리라!" },
    },
  },

  [pair_key("관우", "허저")] = {
    title = "묵직한 호적수",
    kind = "spar",
    lines = {
      { speaker = "관우", text = "태산처럼 묵직한 기세로군. 한 수 겨루어 봅시다." },
      { speaker = "허저", text = "좋소! 힘과 의리가 누가 더 큰지 봅시다!" },
    },
  },
  [pair_key("장비", "하후돈")] = {
    title = "거침없는 기백",
    kind = "spar",
    lines = {
      { speaker = "장비", text = "어디 내 장팔사모를 받아 볼 테냐!" },
      { speaker = "하후돈", text = "물러설 생각은 애초에 없다!" },
    },
  },
  [pair_key("장비", "전위")] = {
    title = "괴력의 대결",
    kind = "spar",
    lines = {
      { speaker = "장비", text = "힘깨나 쓴다는 놈을 드디어 만났구나!" },
      { speaker = "전위", text = "주먹이든 무기든 얼마든지 덤벼라!" },
    },
  },
  [pair_key("장비", "허저")] = {
    title = "호후와의 승부",
    kind = "spar",
    lines = {
      { speaker = "장비", text = "크하하, 오늘 밤은 술이 아니라 창으로 한판 붙어 보자!" },
      { speaker = "허저", text = "호후 허저가 피할 것 같으냐!" },
    },
  },
  [pair_key("조운", "장료")] = {
    title = "두 명장의 예우",
    kind = "spar",
    lines = {
      { speaker = "조운", text = "합비의 맹장 문원을 드디어 뵙는구려." },
      { speaker = "장료", text = "상산 조자룡의 창끝, 한 번 맞대 보고 싶었소." },
    },
  },
  [pair_key("조운", "서황")] = {
    title = "절도 있는 대결",
    kind = "spar",
    lines = {
      { speaker = "조운", text = "진형이 바위처럼 굳건하니 빈틈을 찾기 어렵소." },
      { speaker = "서황", text = "자룡의 기동력은 천하제일이라 들었소." },
    },
  },
  [pair_key("조운", "조인")] = {
    title = "공방의 고수들",
    kind = "power_clash",
    lines = {
      { speaker = "조운", text = "아군을 지키는 마음만큼은 서로 다를 게 없구려." },
      { speaker = "조인", text = "내 성문 앞에서 한 치도 물러서지 않겠다." },
    },
  },
  [pair_key("조운", "감녕")] = {
    title = "질주와 급습",
    kind = "spar",
    lines = {
      { speaker = "조운", text = "흥패의 기습 속도는 눈 깜짝할 사이로구려." },
      { speaker = "감녕", text = "백마의 기세도 만만치 않은 걸!" },
    },
  },

  [pair_key("조운", "주태")] = {
    title = "묵묵한 방패들",
    kind = "banquet",
    lines = {
      { speaker = "조운", text = "주군을 지키는 일에는 말수가 필요 없는 법이지." },
      { speaker = "주태", text = "깊은 뜻이 서로 통하는 것 같구려." },
    },
  },
  [pair_key("마초", "장료")] = {
    title = "기병의 자존심",
    kind = "spar",
    lines = {
      { speaker = "마초", text = "서량의 철기와 중원의 정예, 어디 겨루어 봅시다!" },
      { speaker = "장료", text = "창끝이 날카롭군! 좋은 승부가 되겠소." },
    },
  },
  [pair_key("마초", "조운")] = {
    title = "서량과 상산",
    kind = "banquet",
    lines = {
      { speaker = "마초", text = "함께 선봉에 서면 어떤 대군도 두렵지 않소!" },
      { speaker = "조운", text = "맹기 장군의 기백이 삼군의 사기를 끌어올립니다." },
    },
  },
  [pair_key("황충", "하후돈")] = {
    title = "노장들의 교감",
    kind = "spar",
    lines = {
      { speaker = "황충", text = "한 눈을 잃고도 흔들림 없으니 실로 대단하오." },
      { speaker = "하후돈", text = "백발에도 시위를 당기는 기백을 존경하오." },
    },
  },
  [pair_key("황충", "서황")] = {
    title = "백발과 철갑",
    kind = "spar",
    lines = {
      { speaker = "황충", text = "진형이 틈 하나 없이 단단하구려." },
      { speaker = "서황", text = "노장군의 활솜씨를 감히 얕볼 수 없소." },
    },
  },
  [pair_key("위연", "장료")] = {
    title = "선봉의 호적수",
    kind = "spar",
    lines = {
      { speaker = "위연", text = "한중의 문장이 합비의 맹장과 한판 겨루어 보고 싶소!" },
      { speaker = "장료", text = "기백이 대단하군! 어디 한 번 받아 보아라." },
    },
  },
  [pair_key("위연", "감녕")] = {
    title = "거친 기질의 공명",
    kind = "banquet",
    lines = {
      { speaker = "위연", text = "사내라면 먼저 칼을 뽑아 길을 여는 게 제맛이지!" },
      { speaker = "감녕", text = "크하하, 나랑 죽이 아주 잘 맞는구려!" },
    },
  },
  [pair_key("방통", "곽가")] = {
    title = "두 기인의 문답",
    kind = "rival_debate",
    lines = {
      { speaker = "방통", text = "기책은 빠를수록 빛나지만 퇴로 또한 잊어선 안 됩니다." },
      { speaker = "곽가", text = "병력이 아니라 결단의 속도가 천하를 가릅니다." },
    },
  },

  [pair_key("법정", "가후")] = {
    title = "날카로운 지략가",
    kind = "rival_debate",
    lines = {
      { speaker = "법정", text = "적의 틈을 보는 눈이 서로 닮았구려." },
      { speaker = "가후", text = "앞에 나서지 않고 뒤에서 판을 흔드는 법이지요." },
    },
  },
  [pair_key("서서", "순욱")] = {
    title = "선비의 품격",
    kind = "banquet",
    lines = {
      { speaker = "서서", text = "어지러운 세상에서도 지킬 예의와 양심이 있습니다." },
      { speaker = "순욱", text = "뜻을 굽히지 않는 선비의 마음이 곧 나라의 뿌리요." },
    },
  },
  [pair_key("강유", "육손")] = {
    title = "다음 세대의 기둥",
    kind = "rival_debate",
    lines = {
      { speaker = "강유", text = "선대의 큰 뜻을 이어 끝까지 싸울 뿐입니다." },
      { speaker = "육손", text = "형세를 읽고 참을 줄 아는 자가 끝내 남습니다." },
    },
  },
  [pair_key("마초", "허저")] = {
    title = "알몸의 격투",
    kind = "spar",
    lines = {
      { speaker = "마초", text = "갑옷까지 벗어던졌으니 이제 순수한 힘과 창술의 승부다!" },
      { speaker = "허저", text = "호후 허저가 한 발짝이라도 물러설 줄 아느냐!" },
    },
  },
  [pair_key("황충", "장료")] = {
    title = "백발과 합비의 호랑이",
    kind = "spar",
    lines = {
      { speaker = "황충", text = "시위를 당기는 소리만으로도 적진을 떨게 하겠소." },
      { speaker = "장료", text = "노장군의 예리한 기운이 대단하구려!" },
    },
  },
  [pair_key("위연", "조인")] = {
    title = "공격과 수비의 충돌",
    kind = "power_clash",
    lines = {
      { speaker = "위연", text = "아무리 두꺼운 성벽도 정면에서 뚫어 보이겠다!" },
      { speaker = "조인", text = "번성에서 배운 방패가 그리 쉽게 깨질 줄 아느냐." },
    },
  },
  [pair_key("방통", "순욱")] = {
    title = "왕좌와 기책",
    kind = "rival_debate",
    lines = {
      { speaker = "방통", text = "난세에는 정석만으로 풀리지 않는 매듭이 있습니다." },
      { speaker = "순욱", text = "그럼에도 대의의 뿌리만큼은 흔들어선 안 됩니다." },
    },
  },
  [pair_key("서서", "곽가")] = {
    title = "정면과 기습",
    kind = "rival_debate",
    lines = {
      { speaker = "서서", text = "진법은 사람을 살리는 그물이어야 합니다." },
      { speaker = "곽가", text = "승부는 결국 적의 계산을 깨뜨리는 순간에 갈립니다." },
    },
  },

  [pair_key("노숙", "순욱")] = {
    title = "동맹과 명분",
    kind = "banquet",
    lines = {
      { speaker = "노숙", text = "천하가 평온해지려면 서로 숨을 돌릴 여지가 필요합니다." },
      { speaker = "순욱", text = "충직한 마음이 있는 곳이라면 대화가 열릴 것입니다." },
    },
  },
  [pair_key("주유", "장료")] = {
    title = "적벽과 합비",
    kind = "rival_debate",
    lines = {
      { speaker = "주유", text = "강동의 불길을 막아 낼 자가 중원에 몇이나 되겠소." },
      { speaker = "장료", text = "전장은 끝날 때까지 승부를 알 수 없는 법입니다." },
    },
  },
  [pair_key("여몽", "장합")] = {
    title = "지모의 격돌",
    kind = "power_clash",
    lines = {
      { speaker = "여몽", text = "방심하는 순간이 바로 형주가 열리던 순간이었소." },
      { speaker = "장합", text = "변화를 멈추지 않는 진형에는 빈틈이 없습니다." },
    },
  },
  [pair_key("감녕", "장료")] = {
    title = "합비의 두 폭풍",
    kind = "spar",
    lines = {
      { speaker = "감녕", text = "백 기로 밤을 흔드는 게 누구인지 똑똑히 보여 주지!" },
      { speaker = "장료", text = "팔백 기로 아침을 가른 문원도 물러서지 않겠다!" },
    },
  },
  [pair_key("주태", "전위")] = {
    title = "말없는 두 방패",
    kind = "banquet",
    lines = {
      { speaker = "주태", text = "주공 앞에서는 칼보다 몸이 먼저 움직이는 법이지." },
      { speaker = "전위", text = "크하하, 마음 맞는 사내를 이제야 만났구나!" },
    },
  },
  [pair_key("황개", "하후돈")] = {
    title = "불굴의 노장들",
    kind = "spar",
    lines = {
      { speaker = "황개", text = "등에 난 상처쯤이야 강동의 영광이지." },
      { speaker = "하후돈", text = "눈 하나쯤이야 주공을 위한 값진 훈장일 뿐이오." },
    },
  },
  [pair_key("정보", "서황")] = {
    title = "절제와 연륜",
    kind = "banquet",
    lines = {
      { speaker = "정보", text = "오래된 군대는 규율 하나로도 위기를 버텨 냅니다." },
      { speaker = "서황", text = "노장군의 깊은 말씀에 고개가 숙여집니다." },
    },
  },
  [pair_key("태사자", "허저")] = {
    title = "궁술과 괴력",
    kind = "spar",
    lines = {
      { speaker = "태사자", text = "화살 세 발이면 그대의 어깨를 흔들어 놓겠소." },
      { speaker = "허저", text = "어디 한번 쏘아 보시오! 허저가 피할 것 같소?" },
    },
  },

  [pair_key("초선", "유비")] = {
    title = "달빛 아래의 당부",
    kind = "banquet",
    lines = {
      { speaker = "초선", text = "현덕 공의 인덕이 난세의 상처를 아물게 하길 바랍니다." },
      { speaker = "유비", text = "어지러운 세상에서도 진심을 잊지 않고 나아가겠소." },
    },
  },
  [pair_key("초선", "조조")] = {
    title = "냉철한 시선과 미소",
    kind = "rival_debate",
    lines = {
      { speaker = "초선", text = "천하의 주인이라 해도 사람의 마음만은 칼로 쥘 수 없습니다." },
      { speaker = "조조", text = "과연 범상치 않은 담력이로군. 마음에 새겨 두지." },
    },
  },
  [pair_key("여포", "유비")] = {
    title = "소패의 미묘한 동거",
    kind = "power_clash",
    lines = {
      { speaker = "여포", text = "천하무쌍 여포가 곁에 있으니 누구도 함부로 못 할 것이다!" },
      { speaker = "유비", text = "신의를 지켜 서로 해치는 일만 없다면 좋겠소." },
    },
  },
  [pair_key("여포", "관우")] = {
    title = "방천화극과 언월도",
    kind = "spar",
    lines = {
      { speaker = "여포", text = "네 언월도가 날카롭다고 들었으니 어디 한번 부딪혀 보자!" },
      { speaker = "관우", text = "삼군의 예를 깨는 자에게는 자비가 없다!" },
    },
  },
  [pair_key("여포", "조조")] = {
    title = "적토마와 패왕",
    kind = "power_clash",
    lines = {
      { speaker = "여포", text = "힘을 쥔 자가 천하의 주인이다! 날 써 볼 용기는 있느냐!" },
      { speaker = "조조", text = "재주는 아까우나 신의 없는 맹수는 곁에 두지 않는다." },
    },
  },
  [pair_key("원소", "유비")] = {
    title = "명문과 의형의 만남",
    kind = "banquet",
    lines = {
      { speaker = "원소", text = "현덕의 뜻이 크다면 하북의 기둥으로 삼아 주겠소." },
      { speaker = "유비", text = "황숙으로서 한실의 명분을 지키고자 할 뿐이오." },
    },
  },
  [pair_key("원술", "손책")] = {
    title = "옥새의 거래",
    kind = "power_clash",
    lines = {
      { speaker = "원술", text = "그 옥새로 병력 삼천을 빌려주마. 강동을 다 쓸어 보아라!" },
      { speaker = "손책", text = "빌린 은혜는 강동을 평정해 갚겠소." },
    },
  },
  [pair_key("유표", "조조")] = {
    title = "형주의 평온과 야망",
    kind = "rival_debate",
    lines = {
      { speaker = "유표", text = "형주의 백성은 전란보다 고요한 질서를 원하오." },
      { speaker = "조조", text = "난세에 고요함을 지키려면 강한 칼이 필요한 법이지." },
    },
  },

  [pair_key("유표", "손권")] = {
    title = "장강의 경계선",
    kind = "rival_debate",
    lines = {
      { speaker = "유표", text = "형주의 물길은 누구도 함부로 넘볼 수 없소." },
      { speaker = "손권", text = "강동 또한 오랜 원한과 국경을 가벼이 여기지 않겠소." },
    },
  },
  [pair_key("맹획", "관우")] = {
    title = "남방과 형주의 기개",
    kind = "spar",
    lines = {
      { speaker = "맹획", text = "남방의 전사는 어떤 명장 앞에서도 물러서지 않는다!" },
      { speaker = "관우", text = "굳센 기백이 실로 대단하구려. 예를 표하오." },
    },
  },
  [pair_key("등애", "서황")] = {
    title = "둔전과 군율",
    kind = "banquet",
    lines = {
      { speaker = "등애", text = "병참과 도로가 튼튼해야 원정도 흔들리지 않습니다." },
      { speaker = "서황", text = "규율과 보급을 함께 챙기는 안목이 돋보이는구려." },
    },
  },
  [pair_key("동탁", "원소")] = {
    title = "조정의 칼날",
    kind = "power_clash",
    lines = {
      { speaker = "동탁", text = "천하의 칼자루를 쥔 것은 이 동탁이다!" },
      { speaker = "원소", text = "사세삼공의 명문 앞에서 함부로 칼을 뽑지 마라!" },
    },
  },
  [pair_key("동탁", "조조")] = {
    title = "칠성도의 기억",
    kind = "power_clash",
    lines = {
      { speaker = "동탁", text = "그날의 칼을 바친 눈빛을 아직 잊지 않았다!" },
      { speaker = "조조", text = "난세를 끝낼 뜻이 있다면 두려울 것은 없다." },
    },
  },
  [pair_key("원소", "손견")] = {
    title = "반동탁의 맹주와 선봉",
    kind = "banquet",
    lines = {
      { speaker = "원소", text = "선봉에서 화웅을 베어 준 공로가 크오!" },
      { speaker = "손견", text = "군량만 제때 대어 주신다면 낙양 문도 열어 보이겠소." },
    },
  },
  [pair_key("원술", "손권")] = {
    title = "옛 거래의 그림자",
    kind = "rival_debate",
    lines = {
      { speaker = "원술", text = "형님의 시절과 달리 강동이 이제는 스스로 우뚝 섰구나." },
      { speaker = "손권", text = "명분 없는 욕심은 결국 스스로를 무너뜨릴 뿐입니다." },
    },
  },
  [pair_key("유표", "제갈량")] = {
    title = "형주의 젊은 학사",
    kind = "banquet",
    lines = {
      { speaker = "유표", text = "형주의 산하가 자네 같은 인재를 길러 낸 것이 자랑스럽소." },
      { speaker = "제갈량", text = "은혜에 보답하듯 천하를 돌보는 큰 뜻을 펼치겠습니다." },
    },
  },

  [pair_key("유표", "황충")] = {
    title = "장사의 노장",
    kind = "banquet",
    lines = {
      { speaker = "유표", text = "형주의 남쪽을 묵묵히 지켜 주는 노장군의 충의가 고맙소." },
      { speaker = "황충", text = "주군께서 맡기신 땅이니 끝까지 지켜 내겠소." },
    },
  },
  [pair_key("유표", "위연")] = {
    title = "기개의 젊은 무장",
    kind = "power_clash",
    lines = {
      { speaker = "유표", text = "눈빛이 사나우나 쓰기 나름이라면 든든한 칼날이 될 것이오." },
      { speaker = "위연", text = "전장에만 내보내 주신다면 공으로 답하겠습니다!" },
    },
  },
  [pair_key("맹획", "조운")] = {
    title = "남방의 존경",
    kind = "banquet",
    lines = {
      { speaker = "맹획", text = "백마를 타고 진영을 가르는 솜씨가 과연 하늘을 찌르는구려!" },
      { speaker = "조운", text = "남방의 굳센 의리 또한 깊이 존중합니다." },
    },
  },
  [pair_key("등애", "곽가")] = {
    title = "보급과 결단의 문답",
    kind = "rival_debate",
    lines = {
      { speaker = "등애", text = "긴 원정은 곡식과 길에서 승부가 납니다." },
      { speaker = "곽가", text = "그 길이 열렸을 때 지체 없이 치는 것이 승리의 비결이지요." },
    },
  },
  [pair_key("종회", "곽가")] = {
    title = "젊은 재사의 대화",
    kind = "rival_debate",
    lines = {
      { speaker = "종회", text = "큰 판을 단숨에 뒤집는 안목을 배우고 싶습니다." },
      { speaker = "곽가", text = "욕심을 잠시 내려놓을 때 비로소 수가 선명히 보이지요." },
    },
  },
  [pair_key("원소", "관우")] = {
    title = "백마의 위엄",
    kind = "banquet",
    lines = {
      { speaker = "원소", text = "운장 공의 명성이 과연 하늘을 찌르는구려." },
      { speaker = "관우", text = "하북의 대군이 흔들리지 않기를 바라오." },
    },
  },
  [pair_key("원소", "장비")] = {
    title = "연인의 호통",
    kind = "rival_debate",
    lines = {
      { speaker = "원소", text = "명문의 예를 알지 못하는 거친 목소리로구나." },
      { speaker = "장비", text = "예법이 밥 먹여 주나! 칼과 창으로 말하자구!" },
    },
  },
  [pair_key("원술", "여포")] = {
    title = "변덕과 힘의 교차",
    kind = "power_clash",
    lines = {
      { speaker = "원술", text = "내 군량으로 배불리 먹고도 등을 돌리겠다는 말이냐!" },
      { speaker = "여포", text = "약속을 먼저 어긴 건 그쪽이다!" },
    },
  },

  [pair_key("동탁", "손견")] = {
    title = "호랑이와 폭군",
    kind = "power_clash",
    lines = {
      { speaker = "동탁", text = "강동의 쥐새끼가 감히 낙양 문턱을 넘보는구나!" },
      { speaker = "손견", text = "역적의 목을 베어 한실의 원한을 갚아 주마!" },
    },
  },
  [pair_key("사마의", "유비")] = {
    title = "긴 그림자의 조우",
    kind = "rival_debate",
    lines = {
      { speaker = "사마의", text = "인덕만으로 이 거친 난세를 끝까지 버틸 수 있겠소?" },
      { speaker = "유비", text = "사람의 마음을 얻지 못한 힘은 오래가지 못하오." },
    },
  },
  [pair_key("제갈량", "조조")] = {
    title = "두 거인의 문답",
    kind = "rival_debate",
    lines = {
      { speaker = "제갈량", text = "천하를 쥐고도 백성의 신뢰를 잃으면 빈 껍데기일 뿐입니다." },
      { speaker = "조조", text = "현실을 다스리는 것은 이상이 아니라 법도와 질서요." },
    },
  },
  [pair_key("관우", "사마의")] = {
    title = "언월도와 냉철한 눈",
    kind = "rival_debate",
    lines = {
      { speaker = "관우", text = "한실의 대의 앞에 어떤 잔꾀도 통하지 않는다!" },
      { speaker = "사마의", text = "명장일수록 형세의 거친 파도를 조심해야 하는 법이지." },
    },
  },
  [pair_key("장비", "사마의")] = {
    title = "호통과 침묵",
    kind = "rival_debate",
    lines = {
      { speaker = "장비", text = "숨어만 있지 말고 정정당당하게 나와 한판 붙어 보자!" },
      { speaker = "사마의", text = "흥분한 맹수일수록 덫에 먼저 걸리는 법이지." },
    },
  },
  [pair_key("조운", "사마의")] = {
    title = "백마와 늑대",
    kind = "power_clash",
    lines = {
      { speaker = "조운", text = "빈틈없는 진형으로 그대의 계산을 깨뜨려 보이겠소!" },
      { speaker = "사마의", text = "침착한 무장이야말로 가장 까다로운 적이지." },
    },
  },
  [pair_key("주유", "조조")] = {
    title = "장강의 거울",
    kind = "rival_debate",
    lines = {
      { speaker = "주유", text = "대군이 강을 건너는 순간 승부는 이미 기울었습니다." },
      { speaker = "조조", text = "재주 아까운 젊은 도독이로군. 다만 세월은 내 편이다." },
    },
  },
  [pair_key("육손", "조조")] = {
    title = "지혜의 다음 세대",
    kind = "rival_debate",
    lines = {
      { speaker = "육손", text = "강동의 젊은 세대가 어찌 물러설 줄 알겠습니까." },
      { speaker = "조조", text = "병법을 아는 자라면 그 패기를 가벼이 여기지 않겠다." },
    },
  },

  [pair_key("여몽", "조조")] = {
    title = "숨겨진 발톱",
    kind = "rival_debate",
    lines = {
      { speaker = "여몽", text = "겉모습만 보고 사람을 재면 큰코다칠 것입니다." },
      { speaker = "조조", text = "글을 읽는 무장이라면 참으로 반갑고도 두렵군." },
    },
  },
  [pair_key("노숙", "조조")] = {
    title = "동맹의 저울",
    kind = "rival_debate",
    lines = {
      { speaker = "노숙", text = "천하가 셋으로 나뉘어야 백성도 숨을 돌립니다." },
      { speaker = "조조", text = "하나로 묶어야 비로소 긴 전란이 끝나는 법이오." },
    },
  },
  [pair_key("손권", "조조")] = {
    title = "아들 같은 군주",
    kind = "power_clash",
    lines = {
      { speaker = "손권", text = "중원의 위세에도 강동은 결코 고개를 숙이지 않겠소!" },
      { speaker = "조조", text = "아들을 낳으려면 마땅히 손중모 같아야 하는 법이지!" },
    },
  },
  [pair_key("감녕", "조조")] = {
    title = "강변의 금방울",
    kind = "power_clash",
    lines = {
      { speaker = "감녕", text = "밤하늘이 붉어지는 날 내 금방울 소리를 듣게 될 것이오!" },
      { speaker = "조조", text = "호기로운 적장이로군. 방비를 늦추지 마라." },
    },
  },
  [pair_key("황개", "조조")] = {
    title = "적벽의 불꽃",
    kind = "power_clash",
    lines = {
      { speaker = "황개", text = "이 노장의 거짓 항복이 조조의 대군을 불태웠소!" },
      { speaker = "조조", text = "방심한 순간에 당한 상처가 가장 깊은 법이지." },
    },
  },
  [pair_key("태사자", "조조")] = {
    title = "신의의 궁장",
    kind = "spar",
    lines = {
      { speaker = "태사자", text = "주군을 향한 한 발의 화살은 결코 빗나가지 않소." },
      { speaker = "조조", text = "기개와 신의가 함께 있는 장수는 언제나 귀한 법이지." },
    },
  },
  [pair_key("주태", "조조")] = {
    title = "흉터의 방패",
    kind = "power_clash",
    lines = {
      { speaker = "주태", text = "주공이 서 있는 곳이라면 내 목숨으로 막아 서겠소." },
      { speaker = "조조", text = "그런 충신을 둔 손권이 내심 부럽구나." },
    },
  },
  [pair_key("정보", "조조")] = {
    title = "강동의 원로",
    kind = "rival_debate",
    lines = {
      { speaker = "정보", text = "세 대를 이어 온 강동의 뿌리는 쉽게 뽑히지 않소." },
      { speaker = "조조", text = "노장의 무게감이 전선 전체를 떠받치고 있구려." },
    },
  },

  [pair_key("마초", "사마의")] = {
    title = "철기와 냉철함",
    kind = "rival_debate",
    lines = {
      { speaker = "마초", text = "서량의 기병이 달리는 곳엔 계산할 틈조차 없다!" },
      { speaker = "사마의", text = "사납게 몰아치는 바람일수록 멎는 순간을 기다리면 되지." },
    },
  },
  [pair_key("황충", "사마의")] = {
    title = "노장의 칼끝",
    kind = "power_clash",
    lines = {
      { speaker = "황충", text = "백발이라 얕보았다간 정군산의 전철을 밟을 것이오!" },
      { speaker = "사마의", text = "방심을 경계하는 것이 내 평생의 버릇이지." },
    },
  },
  [pair_key("위연", "사마의")] = {
    title = "예리한 공세",
    kind = "power_clash",
    lines = {
      { speaker = "위연", text = "성문을 열고 정면으로 맞서 볼 담력이 있느냐!" },
      { speaker = "사마의", text = "지키고 버티며 이기는 것이 진짜 병법이다." },
    },
  },
  [pair_key("강유", "조조")] = {
    title = "시대를 넘는 문답",
    kind = "rival_debate",
    lines = {
      { speaker = "강유", text = "끝내 무너져도 대의는 기록으로 남아 살아 숨 쉽니다." },
      { speaker = "조조", text = "현실 위에 질서를 세우는 자만이 난세를 닫을 수 있소." },
    },
  },
  [pair_key("방통", "사마의")] = {
    title = "봉추와 늑대",
    kind = "rival_debate",
    lines = {
      { speaker = "방통", text = "지키는 자가 아무리 굳건해도 틈은 반드시 생기기 마련이지요." },
      { speaker = "사마의", text = "그 틈조차 유인책일 수 있다는 점을 잊지 마시오." },
    },
  },
  [pair_key("법정", "사마의")] = {
    title = "칼날 같은 수",
    kind = "rival_debate",
    lines = {
      { speaker = "법정", text = "한 번의 결단으로 전장을 뒤집는 수가 있습니다." },
      { speaker = "사마의", text = "그 뒤의 긴 세월까지 계산해야 진정한 승자라 하오." },
    },
  },
  [pair_key("서서", "사마의")] = {
    title = "고요한 두 지모",
    kind = "banquet",
    lines = {
      { speaker = "서서", text = "전란의 끝을 바라는 마음만큼은 다르지 않을 것이오." },
      { speaker = "사마의", text = "그래서 나는 더 길게 참고 기다리는 법을 택했소." },
    },
  },
  [pair_key("제갈량", "장료")] = {
    title = "지략과 용맹의 예우",
    kind = "rival_debate",
    lines = {
      { speaker = "제갈량", text = "합비의 수호는 실로 명장의 귀감이오." },
      { speaker = "장료", text = "승상의 치밀한 용병 또한 천하가 경외하고 있습니다." },
    },
  },

  [pair_key("제갈량", "서황")] = {
    title = "절도 있는 대결",
    kind = "rival_debate",
    lines = {
      { speaker = "제갈량", text = "규율이 흐트러지지 않는 군대가 가장 상대하기 까다롭소." },
      { speaker = "서황", text = "승상의 진법 앞에서는 한 치의 방심도 허락되지 않소." },
    },
  },
  [pair_key("제갈량", "조인")] = {
    title = "공방의 거장",
    kind = "rival_debate",
    lines = {
      { speaker = "제갈량", text = "단단한 방패도 보급이 마르면 스스로 열리는 법이오." },
      { speaker = "조인", text = "그전에 승상의 군량이 먼저 다할 수도 있지." },
    },
  },
  [pair_key("제갈량", "하후돈")] = {
    title = "둔전과 농정",
    kind = "banquet",
    lines = {
      { speaker = "제갈량", text = "전장 밖의 백성을 돌보는 안목은 실로 귀하오." },
      { speaker = "하후돈", text = "승상께서도 같은 뜻을 품고 계시다는 걸 알고 있소." },
    },
  },
  [pair_key("제갈량", "곽가")] = {
    title = "하늘이 부른 지모",
    kind = "rival_debate",
    lines = {
      { speaker = "제갈량", text = "속전속결의 기세가 실로 날카롭습니다." },
      { speaker = "곽가", text = "큰 대업에는 지략만큼이나 결단이 필요한 법이지요." },
    },
  },
  [pair_key("제갈량", "순욱")] = {
    title = "왕좌와 출사의 길",
    kind = "rival_debate",
    lines = {
      { speaker = "제갈량", text = "지키는 명분과 여는 대의가 서로 닮아 있구려." },
      { speaker = "순욱", text = "그래서 난세 속에서도 예와 도리를 놓을 수 없습니다." },
    },
  },
  [pair_key("제갈량", "가후")] = {
    title = "빛과 그림자의 계책",
    kind = "rival_debate",
    lines = {
      { speaker = "제갈량", text = "숨어 있는 수가 많을수록 전장은 길어집니다." },
      { speaker = "가후", text = "가장 적은 피로 끝내는 것이 진정한 병법 아니겠소." },
    },
  },
  [pair_key("제갈량", "장합")] = {
    title = "지형의 싸움",
    kind = "rival_debate",
    lines = {
      { speaker = "제갈량", text = "기민하게 진형을 바꾸는 그대의 감각이 놀랍소." },
      { speaker = "장합", text = "승상의 깊은 수 앞에서는 한순간도 쉴 수 없습니다." },
    },
  },
  [pair_key("제갈량", "전위")] = {
    title = "충직한 호위의 기개",
    kind = "banquet",
    lines = {
      { speaker = "제갈량", text = "말보다 먼저 몸을 던지는 충심은 천하가 알아야 합니다." },
      { speaker = "전위", text = "주공을 지키는 게 전부일 뿐, 거창할 건 없소!" },
    },
  },
  [pair_key("제갈량", "허저")] = {
    title = "우직한 방패",
    kind = "banquet",
    lines = {
      { speaker = "제갈량", text = "산처럼 흔들리지 않는 충절을 높이 평가하오." },
      { speaker = "허저", text = "어려운 말은 모르지만 주공 명령은 끝까지 지키겠소." },
    },
  },
  [pair_key("관우", "서황")] = {
    title = "진영의 예우",
    kind = "spar",
    lines = {
      { speaker = "관우", text = "옛 벗이라 해도 전장에선 칼끝으로 예를 다하리다." },
      { speaker = "서황", text = "언월도의 무게를 정면으로 받아 보겠소." },
    },
  },
  [pair_key("관우", "장합")] = {
    title = "기동과 정면",
    kind = "power_clash",
    lines = {
      { speaker = "관우", text = "빠르게 움직여도 대의의 칼날은 피할 수 없을 것이오." },
      { speaker = "장합", text = "명장일수록 정면의 위압감을 경계해야 하는 법이지요." },
    },
  },
  [pair_key("관우", "곽가")] = {
    title = "예리한 통찰",
    kind = "rival_debate",
    lines = {
      { speaker = "관우", text = "한 번의 결단으로 대세를 기울이는 눈이 매섭구려." },
      { speaker = "곽가", text = "운장 공의 충의는 천하의 계산 너머에 있습니다." },
    },
  },

  [pair_key("관우", "순욱")] = {
    title = "한실의 두 기둥",
    kind = "banquet",
    lines = {
      { speaker = "관우", text = "서로 다른 자리에서 한실을 걱정하는 마음이 같구려." },
      { speaker = "순욱", text = "장군의 변치 않는 절개에 깊이 경의를 표합니다." },
    },
  },
  [pair_key("관우", "가후")] = {
    title = "조용한 경계",
    kind = "rival_debate",
    lines = {
      { speaker = "관우", text = "침묵 속에 감춘 칼날을 함부로 드러내지 않는구려." },
      { speaker = "가후", text = "운장 공의 위엄 앞에서 어찌 경솔할 수 있겠소." },
    },
  },
  [pair_key("장비", "장료")] = {
    title = "두 맹장의 교감",
    kind = "spar",
    lines = {
      { speaker = "장비", text = "합비의 호랑이라 불릴 만한 눈빛이로구나!" },
      { speaker = "장료", text = "장익덕의 우렁찬 호통, 한 번 맞대 보고 싶었소!" },
    },
  },
  [pair_key("장비", "서황")] = {
    title = "거침없음과 규율",
    kind = "spar",
    lines = {
      { speaker = "장비", text = "크하하, 딱딱하게 서 있지 말고 시원하게 한판 붙자!" },
      { speaker = "서황", text = "기세는 대단하나 진형은 결코 흔들리지 않습니다." },
    },
  },
  [pair_key("장비", "조인")] = {
    title = "돌격과 방패",
    kind = "power_clash",
    lines = {
      { speaker = "장비", text = "네 성벽이 아무리 두꺼워도 내 창으로 뚫어 주마!" },
      { speaker = "조인", text = "번성에서 배운 방패는 그리 쉽게 열리지 않는다." },
    },
  },
  [pair_key("장비", "장합")] = {
    title = "바위산의 맞수",
    kind = "power_clash",
    lines = {
      { speaker = "장비", text = "빠르게 돌아다녀 봐야 내 장팔사모를 피할 순 없지!" },
      { speaker = "장합", text = "지형을 읽고 흐름을 타면 거센 돌격도 빗겨 나갑니다." },
    },
  },
  [pair_key("장비", "곽가")] = {
    title = "호쾌함과 통찰",
    kind = "banquet",
    lines = {
      { speaker = "장비", text = "어려운 말 말고 술 한 잔 같이 들이켜세!" },
      { speaker = "곽가", text = "호방한 기개에 기꺼이 잔을 맞추겠습니다." },
    },
  },
  [pair_key("장비", "순욱")] = {
    title = "우직함과 예법",
    kind = "banquet",
    lines = {
      { speaker = "장비", text = "형님을 지키는 마음만큼은 예법보다 깊소이다!" },
      { speaker = "순욱", text = "그 변치 않는 충정이 바로 큰 힘의 뿌리입니다." },
    },
  },

  [pair_key("장비", "가후")] = {
    title = "불꽃과 안개",
    kind = "rival_debate",
    lines = {
      { speaker = "장비", text = "안개 뒤에 숨어 있지 말고 나와서 승부해 보게!" },
      { speaker = "가후", text = "바람이 불면 안개는 스스로 걷히는 법이지요." },
    },
  },
  [pair_key("조운", "곽가")] = {
    title = "속도와 침착",
    kind = "banquet",
    lines = {
      { speaker = "조운", text = "기습의 속도가 놀랍되 백성도 잊지 않기를 바라오." },
      { speaker = "곽가", text = "자룡 장군의 맑은 충심 또한 존중합니다." },
    },
  },
  [pair_key("조운", "순욱")] = {
    title = "맑은 충신들",
    kind = "banquet",
    lines = {
      { speaker = "조운", text = "어지러운 세상에도 곧은 마음을 지키는 벗이 있어 다행이오." },
      { speaker = "순욱", text = "흔들리지 않는 의리가 바로 난세의 등불이지요." },
    },
  },
  [pair_key("조운", "가후")] = {
    title = "경계와 평정",
    kind = "rival_debate",
    lines = {
      { speaker = "조운", text = "숨겨 둔 계책이 많아도 정면의 원칙은 무너지지 않소." },
      { speaker = "가후", text = "지킬 것을 아는 무장이야말로 가장 두렵구려." },
    },
  },
  [pair_key("조운", "장합")] = {
    title = "기동전의 맞수",
    kind = "spar",
    lines = {
      { speaker = "조운", text = "변화를 거듭하는 창끝이 실로 매섭구려." },
      { speaker = "장합", text = "자룡의 빈틈없는 방어도 만만치 않군요!" },
    },
  },
  [pair_key("조운", "전위")] = {
    title = "충의의 쌍벽",
    kind = "banquet",
    lines = {
      { speaker = "조운", text = "주공의 곁을 지키는 마음이 서로 꼭 닮았구려." },
      { speaker = "전위", text = "하하, 오늘 밤은 같이 성문 앞을 지켜 보세!" },
    },
  },
  [pair_key("조운", "허저")] = {
    title = "백마와 호후",
    kind = "spar",
    lines = {
      { speaker = "조운", text = "산처럼 묵직한 힘에 맞서는 것도 좋은 수련이군." },
      { speaker = "허저", text = "호후의 창을 버텨 내다니 대단하오!" },
    },
  },
  [pair_key("조운", "하후돈")] = {
    title = "강직한 무장들",
    kind = "spar",
    lines = {
      { speaker = "조운", text = "오랜 세월을 버텨 온 눈빛이 실로 맑구려." },
      { speaker = "하후돈", text = "자룡과 나눈 겨룸이라면 언제든 반갑소." },
    },
  },

  [pair_key("마초", "서황")] = {
    title = "기병과 규율",
    kind = "spar",
    lines = {
      { speaker = "마초", text = "철기의 돌격을 막아 낼 진형이 있느냐!" },
      { speaker = "서황", text = "규율은 어떤 폭풍에도 흔들리지 않습니다." },
    },
  },
  [pair_key("마초", "조인")] = {
    title = "서량과 번성",
    kind = "power_clash",
    lines = {
      { speaker = "마초", text = "네 성문도 내 창끝을 오래 버티진 못할 것이다." },
      { speaker = "조인", text = "번성의 깃발은 그리 쉽게 내려오지 않는다." },
    },
  },
  [pair_key("마초", "장합")] = {
    title = "바람 같은 창술",
    kind = "spar",
    lines = {
      { speaker = "마초", text = "빠른 기동이 누군지 오늘 겨루어 보자!" },
      { speaker = "장합", text = "지형을 타는 법을 일러 드리겠습니다." },
    },
  },
  [pair_key("마초", "하후돈")] = {
    title = "거친 기백의 충돌",
    kind = "spar",
    lines = {
      { speaker = "마초", text = "서량의 바람을 정면으로 받아 보아라!" },
      { speaker = "하후돈", text = "조조의 선봉이 쉽게 물러설 것 같으냐!" },
    },
  },
  [pair_key("마초", "전위")] = {
    title = "질주와 괴력",
    kind = "spar",
    lines = {
      { speaker = "마초", text = "말 위에서 내려와도 내 창은 빠르다!" },
      { speaker = "전위", text = "좋아, 어디 한번 힘껏 부딪혀 보자!" },
    },
  },
  [pair_key("마초", "곽가")] = {
    title = "기병과 속전",
    kind = "rival_debate",
    lines = {
      { speaker = "마초", text = "기동력은 빠르나 보급선까지 살피는 법을 잊지 마시오." },
      { speaker = "곽가", text = "한 번의 결단이 긴 세월을 아끼는 법이지요." },
    },
  },
  [pair_key("마초", "순욱")] = {
    title = "서량의 예우",
    kind = "banquet",
    lines = {
      { speaker = "마초", text = "변방에서 자랐으나 대의의 무게만큼은 잘 알고 있소." },
      { speaker = "순욱", text = "그 곧은 뜻이 난세를 밝힐 큰 힘입니다." },
    },
  },
  [pair_key("마초", "가후")] = {
    title = "서량의 두 거목",
    kind = "rival_debate",
    lines = {
      { speaker = "마초", text = "가문의 원한과 앞날의 안위를 함께 헤아려야 할 때요." },
      { speaker = "가후", text = "가장 차분한 수가 결국 가장 먼 길을 엽니다." },
    },
  },

  [pair_key("황충", "조인")] = {
    title = "노장과 철벽",
    kind = "power_clash",
    lines = {
      { speaker = "황충", text = "화살 한 발로 그대의 방패를 시험해 보겠소." },
      { speaker = "조인", text = "번성의 성벽은 쉽게 열리지 않습니다." },
    },
  },
  [pair_key("황충", "장합")] = {
    title = "백발의 눈빛",
    kind = "spar",
    lines = {
      { speaker = "황충", text = "움직임이 빨라도 활시위의 눈은 속일 수 없소." },
      { speaker = "장합", text = "노장군의 연륜이 실로 놀랍군요." },
    },
  },
  [pair_key("황충", "전위")] = {
    title = "호위와 궁장",
    kind = "spar",
    lines = {
      { speaker = "황충", text = "멀리서 쏘나 가까이서 맞서나 물러설 생각은 없소." },
      { speaker = "전위", text = "든든한 노장님과 겨루니 흥이 나는구려!" },
    },
  },
  [pair_key("황충", "허저")] = {
    title = "산과 시위",
    kind = "spar",
    lines = {
      { speaker = "황충", text = "그대의 큰 어깨도 내 과녁 안에 들어와 있소." },
      { speaker = "허저", text = "크하하, 노장님 활솜씨라면 인정하겠소!" },
    },
  },
  [pair_key("황충", "곽가")] = {
    title = "연륜과 통찰",
    kind = "banquet",
    lines = {
      { speaker = "황충", text = "백발이 되어도 승부의 흐름은 눈에 보이오." },
      { speaker = "곽가", text = "노장군의 담대한 기백을 높이 삽니다." },
    },
  },
  [pair_key("황충", "순욱")] = {
    title = "노장의 품격",
    kind = "banquet",
    lines = {
      { speaker = "황충", text = "나이가 들어도 지킬 의리와 도리는 변하지 않소." },
      { speaker = "순욱", text = "그런 충심이 곧 나라의 든든한 뿌리입니다." },
    },
  },
  [pair_key("황충", "가후")] = {
    title = "노회한 눈빛",
    kind = "rival_debate",
    lines = {
      { speaker = "황충", text = "소리 없이 움직이는 계책에도 대비가 되어 있소." },
      { speaker = "가후", text = "노장군의 경계심이 실로 날카롭구려." },
    },
  },
  [pair_key("위연", "서황")] = {
    title = "돌격과 진형",
    kind = "spar",
    lines = {
      { speaker = "위연", text = "내 기세를 막아 낼 수 있는지 어디 시험해 보자!" },
      { speaker = "서황", text = "흔들리지 않는 진형은 쉽게 무너지지 않습니다." },
    },
  },

  [pair_key("위연", "장합")] = {
    title = "공세와 기동",
    kind = "power_clash",
    lines = {
      { speaker = "위연", text = "빠르게 피해 다녀 봐야 승부는 정면에서 난다!" },
      { speaker = "장합", text = "지형을 타는 눈이 승부를 가르는 법이지요." },
    },
  },
  [pair_key("위연", "하후돈")] = {
    title = "두 맹장의 자존심",
    kind = "spar",
    lines = {
      { speaker = "위연", text = "조조군의 선봉이라니 한판 붙어 볼 만하구나!" },
      { speaker = "하후돈", text = "네 기개가 어디까지 버틸지 보겠다!" },
    },
  },
  [pair_key("위연", "전위")] = {
    title = "칼날과 쌍극",
    kind = "spar",
    lines = {
      { speaker = "위연", text = "주먹이든 쌍극이든 정면에서 받아 주마!" },
      { speaker = "전위", text = "호쾌한 사내로군! 힘껏 맞서 보자!" },
    },
  },
  [pair_key("위연", "허저")] = {
    title = "사나운 격돌",
    kind = "spar",
    lines = {
      { speaker = "위연", text = "네 큰 몸집을 정면에서 밀어붙여 보겠다!" },
      { speaker = "허저", text = "허저를 밀어낸 장수는 아직 없었다!" },
    },
  },
  [pair_key("위연", "곽가")] = {
    title = "기개와 통찰",
    kind = "rival_debate",
    lines = {
      { speaker = "위연", text = "기회는 잡았을 때 단숨에 치고 들어가야 합니다!" },
      { speaker = "곽가", text = "그 기세를 뒷받침할 퇴로도 잊지 마시오." },
    },
  },
  [pair_key("위연", "순욱")] = {
    title = "선봉과 명분",
    kind = "banquet",
    lines = {
      { speaker = "위연", text = "전장에서 피를 흘리는 자가 길을 여는 법이오." },
      { speaker = "순욱", text = "그 길이 백성에게 향할 때 진정한 공이 됩니다." },
    },
  },
  [pair_key("위연", "가후")] = {
    title = "칼날과 그림자",
    kind = "rival_debate",
    lines = {
      { speaker = "위연", text = "앞으로 나아가는 데 왜 자꾸 뒤를 돌아보라 하오?" },
      { speaker = "가후", text = "가장 먼저 쓰러지는 자는 뒤를 보지 않은 자이기 때문이지요." },
    },
  },
  [pair_key("강유", "장료")] = {
    title = "두 세대의 맹장",
    kind = "spar",
    lines = {
      { speaker = "강유", text = "합비의 전설 문원 장군과 겨루어 보고 싶었습니다!" },
      { speaker = "장료", text = "승상의 뜻을 잇는 젊은 장수의 기백이 대단하구려." },
    },
  },

  [pair_key("강유", "서황")] = {
    title = "계승과 규율",
    kind = "banquet",
    lines = {
      { speaker = "강유", text = "혼란 속에서도 흔들리지 않는 군율을 배우고 싶습니다." },
      { speaker = "서황", text = "지킬 것을 아는 장수라면 반드시 큰 이름을 남기오." },
    },
  },
  [pair_key("강유", "조인")] = {
    title = "불꽃과 방패",
    kind = "power_clash",
    lines = {
      { speaker = "강유", text = "아무리 견고한 성벽도 우리의 집념을 막을 순 없소." },
      { speaker = "조인", text = "지키는 자의 뚝심 또한 공격하는 자 못지않지." },
    },
  },
  [pair_key("강유", "하후돈")] = {
    title = "묵묵한 헌신",
    kind = "banquet",
    lines = {
      { speaker = "강유", text = "한평생 변치 않고 나라를 지킨 발걸음이 존경스럽소." },
      { speaker = "하후돈", text = "자네의 그 곧은 뜻도 오래도록 기억될 것이오." },
    },
  },
  [pair_key("강유", "장합")] = {
    title = "지모의 승계",
    kind = "rival_debate",
    lines = {
      { speaker = "강유", text = "선대의 병법을 이어 유연한 기동으로 맞서겠습니다." },
      { speaker = "장합", text = "날카로운 젊은이이로군. 다음 수가 기대되오." },
    },
  },
  [pair_key("강유", "전위")] = {
    title = "충의의 기억",
    kind = "banquet",
    lines = {
      { speaker = "강유", text = "주공을 지킨 충신의 이름은 세대를 넘어 전해집니다." },
      { speaker = "전위", text = "하하, 부끄럽구먼! 제 몫을 다했을 뿐이지." },
    },
  },
  [pair_key("강유", "허저")] = {
    title = "산 같은 충직",
    kind = "banquet",
    lines = {
      { speaker = "강유", text = "우직하고 흔들림 없는 충절이야말로 나라의 기둥입니다." },
      { speaker = "허저", text = "고맙소. 젊은 장수도 끝까지 뜻을 지키시오." },
    },
  },
  [pair_key("강유", "곽가")] = {
    title = "기책과 결단",
    kind = "rival_debate",
    lines = {
      { speaker = "강유", text = "어려운 전황을 단숨에 가르는 안목을 배우고 싶습니다." },
      { speaker = "곽가", text = "승부는 결국 과감한 한 수에서 갈리는 법이지요." },
    },
  },
  [pair_key("강유", "순욱")] = {
    title = "대의의 뿌리",
    kind = "banquet",
    lines = {
      { speaker = "강유", text = "나라가 기울어도 지킬 도리가 있음을 배웠습니다." },
      { speaker = "순욱", text = "그 믿음 하나면 역사는 결코 그대를 잊지 않습니다." },
    },
  },

  [pair_key("강유", "가후")] = {
    title = "인내와 침묵",
    kind = "rival_debate",
    lines = {
      { speaker = "강유", text = "험난한 시대에 끝까지 살아남아 뜻을 잇는 법이 무엇입니까." },
      { speaker = "가후", text = "때로는 한 걸음 물러나는 용기가 전진을 부르지요." },
    },
  },
  [pair_key("방통", "장료")] = {
    title = "지모와 돌파",
    kind = "banquet",
    lines = {
      { speaker = "방통", text = "과감한 돌격 뒤에 세밀한 계산이 숨어 있구려." },
      { speaker = "장료", text = "서로의 장점이 합쳐지면 어떤 전선도 뚫을 수 있소." },
    },
  },
  [pair_key("방통", "서황")] = {
    title = "기책과 법도",
    kind = "rival_debate",
    lines = {
      { speaker = "방통", text = "예상치 못한 수가 진형을 흔들기도 합니다." },
      { speaker = "서황", text = "그럼에도 끝까지 버티는 힘은 기본에서 나옵니다." },
    },
  },
  [pair_key("방통", "조인")] = {
    title = "번성의 견고함",
    kind = "rival_debate",
    lines = {
      { speaker = "방통", text = "단단한 방패일수록 안쪽의 보급을 먼저 보아야 합니다." },
      { speaker = "조인", text = "경계심을 늦추지 않는 것이 수장의 본분입니다." },
    },
  },
  [pair_key("방통", "하후돈")] = {
    title = "현실의 안목",
    kind = "banquet",
    lines = {
      { speaker = "방통", text = "전장과 둔전을 함께 살피시는 눈빛이 믿음직하구려." },
      { speaker = "하후돈", text = "결국 살아남아 버티는 군대가 이기는 법 아니겠소." },
    },
  },
  [pair_key("방통", "장합")] = {
    title = "변화의 예술",
    kind = "rival_debate",
    lines = {
      { speaker = "방통", text = "형세를 따라 흐르는 용병이 실로 유연합니다." },
      { speaker = "장합", text = "봉추 선생의 깊은 눈에도 그 흐름이 보이는구려." },
    },
  },
  [pair_key("방통", "가후")] = {
    title = "두 봉황과 그림자",
    kind = "rival_debate",
    lines = {
      { speaker = "방통", text = "가벼운 농담 속에 가장 무거운 계책이 숨어 있군요." },
      { speaker = "가후", text = "그쪽이야말로 소리 없이 판을 흔드는 대가 아닙니까." },
    },
  },
  [pair_key("법정", "장료")] = {
    title = "기습과 돌파",
    kind = "banquet",
    lines = {
      { speaker = "법정", text = "문원의 과감한 돌파는 내 기책과 짝을 이루는구려." },
      { speaker = "장료", text = "기회를 놓치지 않는 안목이 참으로 날카롭습니다." },
    },
  },

  [pair_key("법정", "서황")] = {
    title = "결단과 규율",
    kind = "rival_debate",
    lines = {
      { speaker = "법정", text = "때로는 과감한 승부수가 모든 법도를 앞섭니다." },
      { speaker = "서황", text = "그럼에도 무너지지 않는 진형이 마지막에 남습니다." },
    },
  },
  [pair_key("법정", "조인")] = {
    title = "공격과 수성",
    kind = "rival_debate",
    lines = {
      { speaker = "법정", text = "아무리 견고해도 틈은 반드시 열리는 법이오." },
      { speaker = "조인", text = "그 틈을 내주지 않으려고 밤낮으로 성을 지키지." },
    },
  },
  [pair_key("법정", "하후돈")] = {
    title = "직선과 곡선",
    kind = "banquet",
    lines = {
      { speaker = "법정", text = "곧은 충절로 나라를 지탱하는 힘이 부럽구려." },
      { speaker = "하후돈", text = "효직 선생의 예리한 판단력 또한 귀한 재목이오." },
    },
  },
  [pair_key("법정", "곽가")] = {
    title = "쌍벽의 예리함",
    kind = "rival_debate",
    lines = {
      { speaker = "법정", text = "적의 계산보다 한 수 먼저 치는 맛이 제일이오." },
      { speaker = "곽가", text = "그 한 수가 천하의 흐름을 단숨에 바꾸는 법이지요." },
    },
  },
  [pair_key("법정", "순욱")] = {
    title = "실리와 도리",
    kind = "rival_debate",
    lines = {
      { speaker = "법정", text = "난세에 살아남으려면 때론 날 선 수도 필요합니다." },
      { speaker = "순욱", text = "그래도 명분의 줄을 놓아서는 천하의 마음을 얻지 못합니다." },
    },
  },
  [pair_key("법정", "장합")] = {
    title = "예측 불허의 수",
    kind = "rival_debate",
    lines = {
      { speaker = "법정", text = "적의 의표를 찌르는 감각이 실로 닮았구려." },
      { speaker = "장합", text = "기동으로 흐름을 흔드는 맛은 서로 잘 아는 법이지요." },
    },
  },
  [pair_key("서서", "장료")] = {
    title = "지혜와 돌파",
    kind = "banquet",
    lines = {
      { speaker = "서서", text = "합비의 수호자는 칼끝만큼이나 마음도 곧으시군요." },
      { speaker = "장료", text = "원직 선생의 맑은 식견 또한 깊이 존중합니다." },
    },
  },
  [pair_key("서서", "서황")] = {
    title = "원칙의 공명",
    kind = "banquet",
    lines = {
      { speaker = "서서", text = "군율과 도리를 지키는 모습이 한결같구려." },
      { speaker = "서황", text = "바른 원칙이 결국 가장 오래 남는 법이지요." },
    },
  },
  [pair_key("서서", "조인")] = {
    title = "흔들림 없는 충절",
    kind = "banquet",
    lines = {
      { speaker = "서서", text = "어려운 성을 묵묵히 지키는 뚝심이 돋보입니다." },
      { speaker = "조인", text = "제 자리를 지킬 뿐, 칭찬받을 일은 아닙니다." },
    },
  },
  [pair_key("서서", "하후돈")] = {
    title = "묵묵한 길",
    kind = "banquet",
    lines = {
      { speaker = "서서", text = "전장과 백성을 함께 돌보는 마음이 귀하구려." },
      { speaker = "하후돈", text = "서로 다른 자리에서도 할 일은 매한가지 아니겠소." },
    },
  },
  [pair_key("서서", "장합")] = {
    title = "진법과 기동",
    kind = "rival_debate",
    lines = {
      { speaker = "서서", text = "빠르게 변하는 진형도 중심을 잃지 않는 법이 중요합니다." },
      { speaker = "장합", text = "선생의 깊은 눈으로 보니 기동도 한층 날카로워지는구려." },
    },
  },
  [pair_key("서서", "가후")] = {
    title = "침묵의 문답",
    kind = "rival_debate",
    lines = {
      { speaker = "서서", text = "말을 아낄수록 그 뒤의 뜻이 무거워지는 법이지요." },
      { speaker = "가후", text = "원직 선생이야말로 소란 속에서도 핵심을 보시는군요." },
    },
  },
  [pair_key("주유", "서황")] = {
    title = "기세와 절제",
    kind = "rival_debate",
    lines = {
      { speaker = "주유", text = "강동의 불길은 적의 빈틈을 놓치지 않소." },
      { speaker = "서황", text = "그럼에도 규율이 선 진영은 쉽게 흔들리지 않습니다." },
    },
  },
  [pair_key("주유", "조인")] = {
    title = "남군의 기억",
    kind = "power_clash",
    lines = {
      { speaker = "주유", text = "남군의 성벽을 둘러싼 밤이 아직도 생생하구려." },
      { speaker = "조인", text = "끝까지 문턱을 지킨 기억은 나 또한 잊지 않았소." },
    },
  },
  [pair_key("주유", "하후돈")] = {
    title = "강동과 중원",
    kind = "rival_debate",
    lines = {
      { speaker = "주유", text = "먼 길 달려오느라 북방의 병사들이 지쳤을 것이오." },
      { speaker = "하후돈", text = "강바람이 거세도 조조군의 기개는 꺾이지 않는다." },
    },
  },
  [pair_key("주유", "곽가")] = {
    title = "두 천재의 공명",
    kind = "banquet",
    lines = {
      { speaker = "주유", text = "한 시대를 가르는 안목을 지닌 벗을 만났구려." },
      { speaker = "곽가", text = "공근 도독이야말로 천하가 아끼는 기재이지요." },
    },
  },

  [pair_key("주유", "순욱")] = {
    title = "예와 기세",
    kind = "banquet",
    lines = {
      { speaker = "주유", text = "재주와 예를 함께 지닌 선비가 있으니 중원이 든든하오." },
      { speaker = "순욱", text = "강동의 맑은 기풍 또한 오래도록 빛날 것입니다." },
    },
  },
  [pair_key("주유", "가후")] = {
    title = "빛과 그림자",
    kind = "rival_debate",
    lines = {
      { speaker = "주유", text = "화려한 화공 뒤에도 보이지 않는 수가 숨어 있소." },
      { speaker = "가후", text = "조용한 수 하나가 거대한 불꽃을 끄기도 하지요." },
    },
  },
  [pair_key("육손", "장료")] = {
    title = "세대의 교차",
    kind = "banquet",
    lines = {
      { speaker = "육손", text = "합비의 전설 앞에 서니 감회가 새롭습니다." },
      { speaker = "장료", text = "젊은 도독의 침착한 눈빛이 장강의 미래로구려." },
    },
  },
  [pair_key("육손", "서황")] = {
    title = "인내와 규율",
    kind = "banquet",
    lines = {
      { speaker = "육손", text = "기다릴 줄 아는 자가 끝내 승기를 잡습니다." },
      { speaker = "서황", text = "규율과 인내가 만날 때 진정한 강군이 되지요." },
    },
  },
  [pair_key("육손", "조인")] = {
    title = "공방의 연륜",
    kind = "banquet",
    lines = {
      { speaker = "육손", text = "강한 성을 지켜 낸 노련함을 높이 평가합니다." },
      { speaker = "조인", text = "이릉의 불길을 다스린 침착함 또한 인상적이오." },
    },
  },
  [pair_key("육손", "하후돈")] = {
    title = "강동과 중원의 원로",
    kind = "banquet",
    lines = {
      { speaker = "육손", text = "오래도록 나라를 지킨 발자취에 경의를 표합니다." },
      { speaker = "하후돈", text = "젊은 도독이 있으니 오나라도 쉽게 흔들리지 않겠구려." },
    },
  },
  [pair_key("육손", "장합")] = {
    title = "유연한 두 지장",
    kind = "rival_debate",
    lines = {
      { speaker = "육손", text = "길고 지루한 대치에서도 틈은 반드시 보입니다." },
      { speaker = "장합", text = "변화를 멈추지 않는 진형으로 그 틈을 메우겠소." },
    },
  },
  [pair_key("육손", "곽가")] = {
    title = "결단과 인내",
    kind = "rival_debate",
    lines = {
      { speaker = "육손", text = "속전만이 답은 아닙니다. 지치는 쪽이 먼저 무너집니다." },
      { speaker = "곽가", text = "기회가 열렸을 때는 지체 없는 결단이 필요하지요." },
    },
  },
  [pair_key("육손", "순욱")] = {
    title = "정치와 균형",
    kind = "banquet",
    lines = {
      { speaker = "육손", text = "문무와 외교가 고르게 섰을 때 백성이 편안합니다." },
      { speaker = "순욱", text = "대국의 도량을 지닌 젊은 기둥을 뵙게 되어 반갑소." },
    },
  },
  [pair_key("육손", "가후")] = {
    title = "고요한 승부수",
    kind = "rival_debate",
    lines = {
      { speaker = "육손", text = "소리 없이 판을 흔드는 솜씨가 서로 닮았군요." },
      { speaker = "가후", text = "자칫 방심하면 불길이 아니라 안개에 갇힐 수도 있지요." },
    },
  },
  [pair_key("여몽", "장료")] = {
    title = "두 전선의 호적수",
    kind = "spar",
    lines = {
      { speaker = "여몽", text = "합비의 문원 장군과 장강에서 만나니 감회가 깊소." },
      { speaker = "장료", text = "자명의 식견과 용기가 날로 깊어진다는 소문을 들었소." },
    },
  },
  [pair_key("여몽", "서황")] = {
    title = "변신과 정석",
    kind = "banquet",
    lines = {
      { speaker = "여몽", text = "배움에는 늦은 때가 없다는 것을 몸소 깨달았습니다." },
      { speaker = "서황", text = "기본을 지키는 자에게 배움이 더해지면 가장 무섭지요." },
    },
  },
  [pair_key("여몽", "조인")] = {
    title = "형주와 번성",
    kind = "power_clash",
    lines = {
      { speaker = "여몽", text = "형주의 봉화대가 꺼진 밤을 잊지 않으셨겠지요." },
      { speaker = "조인", text = "끝까지 성벽을 지켜 낸 기억 역시 내 가슴에 남아 있소." },
    },
  },
  [pair_key("여몽", "하후돈")] = {
    title = "변화와 한결같음",
    kind = "banquet",
    lines = {
      { speaker = "여몽", text = "한결같은 충심이 곧 가장 든든한 방패구려." },
      { speaker = "하후돈", text = "그 방패를 뚫으려면 더 깊이 읽고 생각해야 하겠지요." },
    },
  },
  [pair_key("여몽", "곽가")] = {
    title = "은밀한 기동",
    kind = "rival_debate",
    lines = {
      { speaker = "여몽", text = "백의도강처럼 적은 늘 믿던 곳에서 무너집니다." },
      { speaker = "곽가", text = "그 빈틈을 보는 눈이야말로 지장의 참모습이지요." },
    },
  },
  [pair_key("여몽", "순욱")] = {
    title = "글 읽는 무장",
    kind = "banquet",
    lines = {
      { speaker = "여몽", text = "전장에서도 밤마다 등불을 밝히고 책을 폈습니다." },
      { speaker = "순욱", text = "그런 무장이 있는 나라는 결코 얕볼 수 없소." },
    },
  },

  [pair_key("여몽", "가후")] = {
    title = "은밀함의 맞수",
    kind = "rival_debate",
    lines = {
      { speaker = "여몽", text = "조용히 움직인다는 점에선 우리 둘이 닮았군요." },
      { speaker = "가후", text = "과묵한 자가 움직일 때 세상이 가장 크게 놀라지요." },
    },
  },
  [pair_key("노숙", "장료")] = {
    title = "동맹과 경계",
    kind = "rival_debate",
    lines = {
      { speaker = "노숙", text = "강동의 뜻은 평화이나, 선을 넘는다면 맞서야 하오." },
      { speaker = "장료", text = "장수의 본분은 명을 따라 국경을 지키는 것이오." },
    },
  },
  [pair_key("노숙", "서황")] = {
    title = "절도와 관용",
    kind = "banquet",
    lines = {
      { speaker = "노숙", text = "단정한 군율 속에 백성을 아끼는 마음이 보입니다." },
      { speaker = "서황", text = "자경 선생의 너그러운 안목에 경의를 표하오." },
    },
  },
  [pair_key("노숙", "조인")] = {
    title = "형주와 강동",
    kind = "rival_debate",
    lines = {
      { speaker = "노숙", text = "강 하나를 사이에 두고 서로 숨을 돌릴 때가 되었소." },
      { speaker = "조인", text = "평화도 준비된 방패 위에 세워지는 법이지." },
    },
  },
  [pair_key("노숙", "하후돈")] = {
    title = "큰 그림과 실천",
    kind = "banquet",
    lines = {
      { speaker = "노숙", text = "군량과 백성을 먼저 돌보는 그 마음이 귀합니다." },
      { speaker = "하후돈", text = "서로 뜻은 같으니 길이 조금 다를 뿐 아니겠소." },
    },
  },
  [pair_key("노숙", "장합")] = {
    title = "유연한 외교와 용병",
    kind = "banquet",
    lines = {
      { speaker = "노숙", text = "판세를 크게 보는 자가 끝내 무너지지 않지요." },
      { speaker = "장합", text = "자경 선생의 부드러운 힘이 실로 무섭군요." },
    },
  },
  [pair_key("노숙", "곽가")] = {
    title = "장기와 단기의 눈",
    kind = "rival_debate",
    lines = {
      { speaker = "노숙", text = "먼 세월을 내다보면 동맹의 가치가 선명히 보입니다." },
      { speaker = "곽가", text = "하지만 눈앞의 기회를 놓치면 먼 세월도 오지 않소." },
    },
  },
  [pair_key("노숙", "가후")] = {
    title = "조용한 대국",
    kind = "rival_debate",
    lines = {
      { speaker = "노숙", text = "피를 덜 흘리고 천하의 균형을 지키는 법을 논하고 싶소." },
      { speaker = "가후", text = "가장 오래 가는 평화는 힘의 균형에서 비롯되지요." },
    },
  },
  [pair_key("감녕", "서황")] = {
    title = "거침과 질서",
    kind = "spar",
    lines = {
      { speaker = "감녕", text = "틀에 박힌 진형을 내 기습으로 깨뜨려 보이마!" },
      { speaker = "서황", text = "네 사나운 파도를 이 방패로 정면에서 받아 주겠다." },
    },
  },
  [pair_key("감녕", "조인")] = {
    title = "밤과 성벽",
    kind = "power_clash",
    lines = {
      { speaker = "감녕", text = "깜깜한 밤에도 내 금방울 소리는 성 안까지 울린다!" },
      { speaker = "조인", text = "밤새 성문을 지키는 게 수장의 본분이지." },
    },
  },
  [pair_key("감녕", "하후돈")] = {
    title = "호걸들의 충돌",
    kind = "spar",
    lines = {
      { speaker = "감녕", text = "중원의 맹장이라니 한판 시원하게 붙어 보자!" },
      { speaker = "하후돈", text = "강동의 파도가 얼마나 거센지 직접 겪어 보겠다!" },
    },
  },
  [pair_key("감녕", "장합")] = {
    title = "기습과 기동",
    kind = "spar",
    lines = {
      { speaker = "감녕", text = "빠르기로 치면 이 감녕을 따라올 자가 없지!" },
      { speaker = "장합", text = "지형과 흐름이 결합되면 속도도 다른 빛을 띱니다." },
    },
  },
  [pair_key("감녕", "전위")] = {
    title = "야성과 괴력",
    kind = "spar",
    lines = {
      { speaker = "감녕", text = "밤의 호랑이와 낮의 호랑이가 드디어 만났구나!" },
      { speaker = "전위", text = "크하하! 쌍극이냐 칼이냐, 신나게 겨뤄 보자!" },
    },
  },
  [pair_key("감녕", "허저")] = {
    title = "강동의 패기와 호후",
    kind = "spar",
    lines = {
      { speaker = "감녕", text = "두꺼운 갑옷도 내 칼끝을 막을 순 없을걸!" },
      { speaker = "허저", text = "허저에게 덤빈 장수들은 다 후회했소!" },
    },
  },
  [pair_key("주태", "장료")] = {
    title = "두 방패의 예우",
    kind = "banquet",
    lines = {
      { speaker = "주태", text = "말보다 상처로 충성을 증명하는 길이 서로 닮았소." },
      { speaker = "장료", text = "주공을 지키는 사내끼리는 눈빛만 보아도 통하지요." },
    },
  },
  [pair_key("주태", "서황")] = {
    title = "침묵의 규율",
    kind = "banquet",
    lines = {
      { speaker = "주태", text = "흔들리지 않고 자리를 지키는 것이 제 전부입니다." },
      { speaker = "서황", text = "그런 침착한 충절이 바로 강군의 뿌리요." },
    },
  },

  [pair_key("주태", "조인")] = {
    title = "성벽과 친위",
    kind = "banquet",
    lines = {
      { speaker = "주태", text = "성문을 지키는 마음과 주군을 지키는 마음은 하나입니다." },
      { speaker = "조인", text = "오늘 밤은 조용히 잔을 나누고 싶구려." },
    },
  },
  [pair_key("주태", "하후돈")] = {
    title = "오랜 흉터의 기억",
    kind = "banquet",
    lines = {
      { speaker = "주태", text = "몸에 새긴 상처는 모두 지켜 낸 사람들의 이름이지요." },
      { speaker = "하후돈", text = "옳은 말씀이오. 그만큼 뜻도 단단해지는 법이지." },
    },
  },
  [pair_key("주태", "장합")] = {
    title = "굳건함과 유연함",
    kind = "spar",
    lines = {
      { speaker = "주태", text = "한 걸음도 물러서지 않는 방어도 전술의 한 길입니다." },
      { speaker = "장합", text = "움직이는 창과 움직이지 않는 방패의 좋은 겨룸이군요." },
    },
  },
  [pair_key("주태", "허저")] = {
    title = "묵묵한 두 호위",
    kind = "banquet",
    lines = {
      { speaker = "주태", text = "말을 아끼고 주군을 지키는 사내끼리는 통하는 게 있소." },
      { speaker = "허저", text = "크하하, 오늘 밤은 주공 대신 둘이서 한잔합시다!" },
    },
  },
  [pair_key("황개", "장료")] = {
    title = "두 전선의 호걸",
    kind = "spar",
    lines = {
      { speaker = "황개", text = "적벽의 불꽃을 본 노장이 아직도 건재하오!" },
      { speaker = "장료", text = "문원 또한 노장군의 투지를 깊이 존중합니다." },
    },
  },
  [pair_key("황개", "서황")] = {
    title = "노장과 규율",
    kind = "banquet",
    lines = {
      { speaker = "황개", text = "불같이 싸우고 물처럼 차분히 정비하는 법이오." },
      { speaker = "서황", text = "노장군의 연륜에서 큰 가르침을 얻습니다." },
    },
  },
  [pair_key("황개", "조인")] = {
    title = "수성과 화공",
    kind = "power_clash",
    lines = {
      { speaker = "황개", text = "아무리 높은 성벽도 불바람을 막진 못할 것이오." },
      { speaker = "조인", text = "물을 끌어들이고 모래를 쌓아 끝내 버티겠소." },
    },
  },
  [pair_key("황개", "전위")] = {
    title = "괴력의 두 사내",
    kind = "spar",
    lines = {
      { speaker = "황개", text = "등에 난 상처쯤은 웃으며 털어 내는 게 사내지!" },
      { speaker = "전위", text = "하하, 노장님과 힘겨루기라면 언제든 환영이오!" },
    },
  },
  [pair_key("황개", "허저")] = {
    title = "바위와 불꽃",
    kind = "spar",
    lines = {
      { speaker = "황개", text = "늙었다고 얕보았다간 수염까지 그을릴 것이오!" },
      { speaker = "허저", text = "호후 허저가 피할 리가 있소!" },
    },
  },
  [pair_key("정보", "장료")] = {
    title = "연륜과 기세",
    kind = "banquet",
    lines = {
      { speaker = "정보", text = "합비의 맹장은 젊은 날의 손견 공을 떠올리게 하오." },
      { speaker = "장료", text = "원로 장군님의 과분한 말씀에 몸 둘 바를 모르겠소." },
    },
  },
  [pair_key("정보", "조인")] = {
    title = "두 수호자",
    kind = "banquet",
    lines = {
      { speaker = "정보", text = "오래된 나라를 지키는 어깨의 무게는 서로 같지요." },
      { speaker = "조인", text = "오늘만큼은 칼을 내려놓고 이야기를 나누고 싶소." },
    },
  },
  [pair_key("정보", "하후돈")] = {
    title = "원로의 눈빛",
    kind = "banquet",
    lines = {
      { speaker = "정보", text = "한 세대를 건너온 장수끼리는 침묵도 대화가 됩니다." },
      { speaker = "하후돈", text = "강동의 기둥이신 노장님께 예를 표하오." },
    },
  },
  [pair_key("정보", "장합")] = {
    title = "노련함과 변화",
    kind = "rival_debate",
    lines = {
      { speaker = "정보", text = "기교도 좋으나 끝까지 남는 것은 기본의 무게요." },
      { speaker = "장합", text = "어르신의 충언을 마음에 새기며 진형을 다듬겠습니다." },
    },
  },
  [pair_key("태사자", "장료")] = {
    title = "명궁과 맹장",
    kind = "spar",
    lines = {
      { speaker = "태사자", text = "활시위와 창끝이 맞서는 날이 드디어 왔구려!" },
      { speaker = "장료", text = "좋은 승부가 되겠소. 결코 방심하지 않겠소!" },
    },
  },
  [pair_key("태사자", "서황")] = {
    title = "신중한 승부",
    kind = "spar",
    lines = {
      { speaker = "태사자", text = "예리한 시선으로 빈틈을 찾는 솜씨가 대단하오." },
      { speaker = "서황", text = "명궁의 화살 앞에서 흐트러진 진형은 설 곳이 없지요." },
    },
  },
  [pair_key("태사자", "조인")] = {
    title = "신뢰와 수비",
    kind = "banquet",
    lines = {
      { speaker = "태사자", text = "약속을 지키는 장수와 맞서는 일은 늘 뜻깊습니다." },
      { speaker = "조인", text = "나 또한 신의 있는 무장을 깊이 존중하오." },
    },
  },

  [pair_key("태사자", "하후돈")] = {
    title = "곧은 마음의 겨룸",
    kind = "spar",
    lines = {
      { speaker = "태사자", text = "정정당당한 승부라면 언제든 응하겠습니다!" },
      { speaker = "하후돈", text = "좋소! 오늘 밤은 칼끝으로 서로의 기개를 확인합시다." },
    },
  },
  [pair_key("태사자", "장합")] = {
    title = "화살과 기동",
    kind = "spar",
    lines = {
      { speaker = "태사자", text = "움직이는 표적일수록 집중력이 더욱 살아납니다." },
      { speaker = "장합", text = "화살비를 피하며 파고드는 맛도 대단하지요." },
    },
  },
  [pair_key("태사자", "전위")] = {
    title = "활과 쌍극",
    kind = "spar",
    lines = {
      { speaker = "태사자", text = "먼 거리와 가까운 거리 모두 물러설 생각은 없소." },
      { speaker = "전위", text = "하하, 시원한 무장이로군! 한판 제대로 겨뤄 보세!" },
    },
  },
  [pair_key("태사자", "곽가")] = {
    title = "신의와 속도",
    kind = "banquet",
    lines = {
      { speaker = "태사자", text = "주군을 지키는 한 발의 화살은 결코 망설이지 않습니다." },
      { speaker = "곽가", text = "그 한결같은 충심이 가장 값진 보물이지요." },
    },
  },
  [pair_key("태사자", "순욱")] = {
    title = "곧은 두 신하",
    kind = "banquet",
    lines = {
      { speaker = "태사자", text = "난세에도 변치 않는 약속이 있다는 걸 믿습니다." },
      { speaker = "순욱", text = "그런 신의가 바로 천하를 바로 세우는 뿌리요." },
    },
  },
  [pair_key("손권", "장료")] = {
    title = "합비의 기억",
    kind = "power_clash",
    lines = {
      { speaker = "손권", text = "그날의 밤바람이 아직도 잊히지 않소, 문원 장군." },
      { speaker = "장료", text = "적장이나 강동의 군주께 깊은 경의를 표합니다." },
    },
  },
  [pair_key("손권", "서황")] = {
    title = "절도와 균형",
    kind = "banquet",
    lines = {
      { speaker = "손권", text = "단정한 군율 속에 강군의 뿌리가 보이는구려." },
      { speaker = "서황", text = "동오의 안정 또한 천하가 잘 알고 있습니다." },
    },
  },
  [pair_key("손권", "조인")] = {
    title = "형주와 강동",
    kind = "rival_debate",
    lines = {
      { speaker = "손권", text = "긴 다툼 끝에도 백성의 평안을 먼저 생각해야 할 때요." },
      { speaker = "조인", text = "강동과 중원이 서로의 힘을 인정할 때 평화가 오지요." },
    },
  },
  [pair_key("손권", "하후돈")] = {
    title = "오랜 세월의 군주와 노장",
    kind = "banquet",
    lines = {
      { speaker = "손권", text = "오래도록 나라를 지킨 노장의 발자취가 든든하구려." },
      { speaker = "하후돈", text = "젊은 군주의 도량이 강동을 여기까지 이끌었구려." },
    },
  },
  [pair_key("손권", "장합")] = {
    title = "유연한 눈빛",
    kind = "rival_debate",
    lines = {
      { speaker = "손권", text = "강물처럼 흐르는 용병이 실로 인상적이오." },
      { speaker = "장합", text = "주공의 균형 감각 또한 천하에 드문 재주입니다." },
    },
  },
  [pair_key("손권", "곽가")] = {
    title = "단기와 장기의 안목",
    kind = "rival_debate",
    lines = {
      { speaker = "손권", text = "큰 나라는 한 번의 승리보다 긴 평온으로 증명되는 법이오." },
      { speaker = "곽가", text = "그 긴 평온을 열기 위해 단 한 번의 결단이 필요한 법이지요." },
    },
  },
  [pair_key("손권", "순욱")] = {
    title = "문무의 예",
    kind = "banquet",
    lines = {
      { speaker = "손권", text = "예법과 재정을 함께 세우는 문신이 가장 귀하오." },
      { speaker = "순욱", text = "주공께서 인재를 아끼시는 뜻이 강동을 크게 키웠습니다." },
    },
  },
  [pair_key("손권", "가후")] = {
    title = "조용한 경계",
    kind = "rival_debate",
    lines = {
      { speaker = "손권", text = "겉으로 드러나지 않는 수가 가장 무섭다는 걸 잘 아오." },
      { speaker = "가후", text = "주공의 신중함이라면 어떤 함정도 피해 가실 것이오." },
    },
  },
  [pair_key("초선", "사마의")] = {
    title = "달빛과 침묵",
    kind = "rival_debate",
    lines = {
      { speaker = "초선", text = "고요한 눈빛 뒤에 얼마나 긴 인내가 숨어 있는지 보입니다." },
      { speaker = "사마의", text = "눈치 빠른 이가 곁에 있다는 걸 잊지 말아야겠군." },
    },
  },
  [pair_key("초선", "제갈량")] = {
    title = "지혜와 마음",
    kind = "banquet",
    lines = {
      { speaker = "초선", text = "승상의 계책 속에도 백성을 아끼는 따뜻한 마음이 느껴집니다." },
      { speaker = "제갈량", text = "어지러운 세상에서도 사람의 마음을 놓지 않으려 할 뿐이오." },
    },
  },
  [pair_key("초선", "주유")] = {
    title = "거문고와 노래",
    kind = "banquet",
    lines = {
      { speaker = "초선", text = "공근 도독의 선율에 천하의 시름이 잠시 멎는 듯합니다." },
      { speaker = "주유", text = "고운 마음에 어울리는 맑은 가락을 들려드리고 싶었소." },
    },
  },

  [pair_key("여포", "사마의")] = {
    title = "힘과 시간",
    kind = "rival_debate",
    lines = {
      { speaker = "여포", text = "창 하나로 다 베어 버릴 것을 왜 그리 오래 재고 있느냐!" },
      { speaker = "사마의", text = "사나운 폭풍도 결국 시간이 지나면 잦아드는 법이지." },
    },
  },
  [pair_key("여포", "장료")] = {
    title = "옛 전우의 갈림길",
    kind = "power_clash",
    lines = {
      { speaker = "여포", text = "네가 날 떠나 조조에게 갔어도 그 창끝은 인정한다!" },
      { speaker = "장료", text = "무인의 길은 힘을 과시하는 것이 아니라 뜻을 지키는 것입니다." },
    },
  },
  [pair_key("여포", "서황")] = {
    title = "거침과 절도",
    kind = "spar",
    lines = {
      { speaker = "여포", text = "네놈 도끼가 방천화극을 버틸 수 있겠느냐!" },
      { speaker = "서황", text = "진형이 살아 있는 한 아무리 강한 장수도 뚫지 못한다." },
    },
  },
  [pair_key("여포", "조인")] = {
    title = "폭풍과 성벽",
    kind = "power_clash",
    lines = {
      { speaker = "여포", text = "성문 따위는 적토마 한 번 뛰면 넘어 버릴 수 있다!" },
      { speaker = "조인", text = "포위와 수비를 가벼이 여기는 자는 오래 버티지 못한다." },
    },
  },
  [pair_key("여포", "하후돈")] = {
    title = "천하무쌍과 선봉",
    kind = "spar",
    lines = {
      { speaker = "여포", text = "덤빌 배짱이 있는 놈이 드디어 나왔구나!" },
      { speaker = "하후돈", text = "주공을 위해서라면 그 누구와도 정면으로 맞서겠다!" },
    },
  },
  [pair_key("여포", "장합")] = {
    title = "괴력과 변화",
    kind = "spar",
    lines = {
      { speaker = "여포", text = "이리저리 피하지 말고 정면에서 붙어 보자!" },
      { speaker = "장합", text = "지형을 읽고 흐름을 타는 것도 엄연한 무예입니다." },
    },
  },
  [pair_key("여포", "전위")] = {
    title = "쌍극과 방천화극",
    kind = "spar",
    lines = {
      { speaker = "여포", text = "호쾌한 힘장사로군! 제대로 한판 겨뤄 보자!" },
      { speaker = "전위", text = "하하! 주공 앞을 지키는 한 발짝도 물러서지 않겠다!" },
    },
  },
  [pair_key("여포", "허저")] = {
    title = "호후와 비장",
    kind = "spar",
    lines = {
      { speaker = "여포", text = "갑옷이 무거워 보이는데 내 창을 막을 수 있겠느냐!" },
      { speaker = "허저", text = "허저에게 덤빈 놈들은 다 땅을 짚었다!" },
    },
  },
  [pair_key("여포", "손권")] = {
    title = "패기와 균형",
    kind = "rival_debate",
    lines = {
      { speaker = "여포", text = "강동의 젊은 애송이가 내 앞에서 기세를 세우는구나!" },
      { speaker = "손권", text = "힘만 믿고 신의를 잃은 장수는 결국 홀로 남는 법이오." },
    },
  },
  [pair_key("여포", "주유")] = {
    title = "바람과 번개",
    kind = "rival_debate",
    lines = {
      { speaker = "여포", text = "화려한 거문고보다 화극 소리가 천하를 울리는 법이지!" },
      { speaker = "주유", text = "거친 바람일수록 계책의 불길에 쉽게 휘말립니다." },
    },
  },
  [pair_key("여포", "감녕")] = {
    title = "야성과 무쌍",
    kind = "spar",
    lines = {
      { speaker = "여포", text = "겁 없는 눈빛이로군! 어디 한번 붙어 보자!" },
      { speaker = "감녕", text = "비장의 이름을 깨뜨려 볼 기회를 놓칠 순 없지!" },
    },
  },
  [pair_key("여포", "태사자")] = {
    title = "활과 화극",
    kind = "spar",
    lines = {
      { speaker = "여포", text = "멀리서 쏘지 말고 가까이서 겨루어 보자!" },
      { speaker = "태사자", text = "명궁은 거리도 타이밍도 스스로 정하는 법이오." },
    },
  },
  [pair_key("원소", "사마의")] = {
    title = "명문과 인내",
    kind = "rival_debate",
    lines = {
      { speaker = "원소", text = "사세삼공의 기틀이 하루아침에 무너질 줄 아느냐!" },
      { speaker = "사마의", text = "오랜 가문이라도 결단이 흐려지면 세월이 기다려 주지 않습니다." },
    },
  },
  [pair_key("원소", "장료")] = {
    title = "하북과 합비",
    kind = "rival_debate",
    lines = {
      { speaker = "원소", text = "북방의 대군 앞에서 합비의 명성을 지켜 낼 수 있겠느냐?" },
      { speaker = "장료", text = "병력의 수가 아니라 장수의 결심이 전장을 가릅니다." },
    },
  },
  [pair_key("원소", "주유")] = {
    title = "규모와 지모",
    kind = "rival_debate",
    lines = {
      { speaker = "원소", text = "하북의 대세는 강동의 작은 불꽃과 비교할 수 없소!" },
      { speaker = "주유", text = "관도의 교훈을 잊지 않으셨다면 함부로 얕보지 않으실 것입니다." },
    },
  },
  [pair_key("원소", "손권")] = {
    title = "북과 남의 대조",
    kind = "rival_debate",
    lines = {
      { speaker = "원소", text = "명문의 위엄이 아직도 중원을 울리고 있소." },
      { speaker = "손권", text = "지금 시대는 이름이 아니라 실력과 결속으로 증명하는 때입니다." },
    },
  },

  [pair_key("원소", "제갈량")] = {
    title = "대군과 책략",
    kind = "rival_debate",
    lines = {
      { speaker = "원소", text = "열 배의 병력이 있으면 계책 따위는 필요 없소." },
      { speaker = "제갈량", text = "지형과 마음을 읽지 못한 대군은 스스로 지치는 법입니다." },
    },
  },
  [pair_key("원소", "곽가")] = {
    title = "결단과 망설임",
    kind = "rival_debate",
    lines = {
      { speaker = "원소", text = "하북의 너른 땅과 곡식을 얕보지 마라!" },
      { speaker = "곽가", text = "승부는 크기가 아니라 망설이지 않는 한 수에서 갈립니다." },
    },
  },
  [pair_key("원소", "순욱")] = {
    title = "명문의 책임",
    kind = "rival_debate",
    lines = {
      { speaker = "원소", text = "사세삼공의 뜻을 이어 천하를 바로잡겠소." },
      { speaker = "순욱", text = "그 큰 뜻을 이루려면 먼저 작은 쓴소리도 들으셔야 합니다." },
    },
  },
  [pair_key("원소", "가후")] = {
    title = "조용한 통찰",
    kind = "rival_debate",
    lines = {
      { speaker = "원소", text = "숨어 있는 책사 따위가 내 대군을 막을 수 있겠느냐!" },
      { speaker = "가후", text = "소란스러운 진영일수록 작은 틈이 크게 벌어지는 법이지요." },
    },
  },
  [pair_key("원소", "서황")] = {
    title = "진영의 무게",
    kind = "rival_debate",
    lines = {
      { speaker = "원소", text = "대세 앞에서 작은 군율 따위가 무엇을 바꿀 수 있겠소." },
      { speaker = "서황", text = "질서가 무너진 대군은 스스로 흩어지는 법입니다." },
    },
  },
  [pair_key("원소", "조인")] = {
    title = "공세와 인내",
    kind = "rival_debate",
    lines = {
      { speaker = "원소", text = "내 십만 대군을 성문 하나로 막을 수 있겠느냐?" },
      { speaker = "조인", text = "버티고 지키는 자의 뚝심도 만만치 않다는 걸 보게 될 것이오." },
    },
  },
  [pair_key("원소", "하후돈")] = {
    title = "하북과 중원",
    kind = "power_clash",
    lines = {
      { speaker = "원소", text = "조조의 오른팔이라니 오늘 한번 시험해 보겠소." },
      { speaker = "하후돈", text = "하북의 깃발이 그리 높아 보여도 물러설 생각은 없소!" },
    },
  },
  [pair_key("원소", "장합")] = {
    title = "떠난 명장",
    kind = "power_clash",
    lines = {
      { speaker = "원소", text = "하북의 녹을 먹던 자가 어찌 등을 돌렸느냐!" },
      { speaker = "장합", text = "충언을 듣지 않는 진영에선 그 누구도 뜻을 펼칠 수 없었습니다." },
    },
  },
  [pair_key("원술", "조조")] = {
    title = "옛 벗의 오만",
    kind = "rival_debate",
    lines = {
      { speaker = "원술", text = "네가 천자를 안고 있다 해도 진짜 옥새는 내 손에 있소!" },
      { speaker = "조조", text = "명분 없는 욕심은 결국 스스로의 목을 조르는 법이지." },
    },
  },
  [pair_key("원술", "유비")] = {
    title = "명문과 인덕",
    kind = "rival_debate",
    lines = {
      { speaker = "원술", text = "돗자리 짜던 무리가 어찌 내 앞에서 큰소리를 치느냐!" },
      { speaker = "유비", text = "사람의 마음을 얻지 못한 금은은 한 줌의 모래일 뿐이오." },
    },
  },
  [pair_key("원술", "관우")] = {
    title = "위세와 의리",
    kind = "power_clash",
    lines = {
      { speaker = "원술", text = "금과 비단을 주면 천하무쌍도 고개를 숙이겠지!" },
      { speaker = "관우", text = "의리 없는 재물은 이 청룡언월도 앞에 티끌에 불과하오." },
    },
  },
  [pair_key("원술", "장비")] = {
    title = "허세와 호통",
    kind = "rival_debate",
    lines = {
      { speaker = "원술", text = "천박한 목소리로 내 옥좌 앞을 어지럽히지 마라!" },
      { speaker = "장비", text = "하하! 옥새 끌어안고 떠드는 꼴이 볼만하구나!" },
    },
  },
  [pair_key("유표", "장비")] = {
    title = "고요함과 우렁참",
    kind = "banquet",
    lines = {
      { speaker = "유표", text = "형주의 서재가 울릴 만큼 호방한 목소리로구려!" },
      { speaker = "장비", text = "하하, 어르신! 글 읽는 방에서도 술 한 잔은 괜찮지 않소?" },
    },
  },
  [pair_key("유표", "조운")] = {
    title = "형주의 품격",
    kind = "banquet",
    lines = {
      { speaker = "유표", text = "자룡처럼 단정하고 곧은 무장은 천하에도 드물구려." },
      { speaker = "조운", text = "형주의 평온한 민심을 보니 절로 마음이 놓입니다." },
    },
  },
  [pair_key("유표", "강유")] = {
    title = "다음 세대의 눈",
    kind = "banquet",
    lines = {
      { speaker = "유표", text = "젊은 선비와 무장의 뜻이 함께 빛나는구려." },
      { speaker = "강유", text = "형주의 맑은 기풍이 오래도록 기억될 것입니다." },
    },
  },
  [pair_key("유표", "육손")] = {
    title = "강을 지키는 지혜",
    kind = "banquet",
    lines = {
      { speaker = "유표", text = "큰 강을 사이에 두고도 백성을 먼저 생각해야지요." },
      { speaker = "육손", text = "유표 공의 평온한 안목에 깊이 공감합니다." },
    },
  },

  [pair_key("마등", "조조")] = {
    title = "서량과 중원",
    kind = "rival_debate",
    lines = {
      { speaker = "마등", text = "한실의 뜻이 살아 있는 한 서량의 말발굽은 멈추지 않소!" },
      { speaker = "조조", text = "기백은 귀하나 대세를 읽는 눈도 함께 키우시오." },
    },
  },
  [pair_key("마등", "유비")] = {
    title = "의리의 두 영웅",
    kind = "banquet",
    lines = {
      { speaker = "마등", text = "한실의 후예와 뜻을 함께하니 가슴이 뜨겁소!" },
      { speaker = "유비", text = "서량의 맹장께서 함께해 주시니 천군만마를 얻은 듯하오." },
    },
  },
  [pair_key("마등", "관우")] = {
    title = "서량과 의리의 칼",
    kind = "banquet",
    lines = {
      { speaker = "마등", text = "운장 공의 충의는 서량의 초원에도 널리 퍼져 있소." },
      { speaker = "관우", text = "한실을 받드는 마음은 동서 어디서나 하나지요." },
    },
  },
  [pair_key("마등", "장비")] = {
    title = "호쾌한 두 사내",
    kind = "spar",
    lines = {
      { speaker = "마등", text = "말발굽 소리만큼이나 시원한 목소리로구나!" },
      { speaker = "장비", text = "크하하! 서량 술 한 사발 같이 기울여 봅시다!" },
    },
  },
  [pair_key("마등", "조운")] = {
    title = "준마와 백마",
    kind = "banquet",
    lines = {
      { speaker = "마등", text = "자룡의 말솜씨와 창술은 서량에서도 으뜸이라 들었소." },
      { speaker = "조운", text = "과분한 말씀이십니다. 좋은 말과 뜻을 함께 나누겠습니다." },
    },
  },
  [pair_key("마등", "손권")] = {
    title = "먼 땅의 연대",
    kind = "banquet",
    lines = {
      { speaker = "마등", text = "동쪽과 서쪽이 뜻을 모으면 난세도 머지않아 끝날 것이오." },
      { speaker = "손권", text = "강동 또한 한실의 평온을 바라는 마음은 같소." },
    },
  },
  [pair_key("마등", "제갈량")] = {
    title = "서량 원정의 안목",
    kind = "rival_debate",
    lines = {
      { speaker = "마등", text = "서량의 기병이 중원을 흔들 날이 오지 않겠소?" },
      { speaker = "제갈량", text = "지형과 보급을 함께 준비할 때 비로소 큰 승부가 열립니다." },
    },
  },
  [pair_key("동탁", "유비")] = {
    title = "거친 권력과 인덕",
    kind = "power_clash",
    lines = {
      { speaker = "동탁", text = "돗자리 짜던 놈이 감히 내 조정 앞에서 고개를 드느냐!" },
      { speaker = "유비", text = "천하의 주인은 백성이지, 폭력이 아니오." },
    },
  },
  [pair_key("동탁", "관우")] = {
    title = "폭정과 언월도",
    kind = "power_clash",
    lines = {
      { speaker = "동탁", text = "내 앞에 무릎 꿇는다면 높은 벼슬을 주마!" },
      { speaker = "관우", text = "그 더러운 손으로 한실의 옥좌를 건드리지 마라!" },
    },
  },
  [pair_key("동탁", "장비")] = {
    title = "폭군과 호통",
    kind = "power_clash",
    lines = {
      { speaker = "동탁", text = "건방진 놈을 당장 끌어내라!" },
      { speaker = "장비", text = "네놈 목부터 베어 낙양 백성의 한을 풀어 주마!" },
    },
  },
  [pair_key("동탁", "제갈량")] = {
    title = "힘과 도리",
    kind = "rival_debate",
    lines = {
      { speaker = "동탁", text = "힘이 곧 법인데 무슨 도리를 떠드는 것이냐!" },
      { speaker = "제갈량", text = "두려움으로 세운 제국은 모래성처럼 무너지는 법입니다." },
    },
  },
  [pair_key("동탁", "손권")] = {
    title = "오만과 절제",
    kind = "power_clash",
    lines = {
      { speaker = "동탁", text = "강동의 작은 호랑이가 내 위세를 감히 알겠느냐!" },
      { speaker = "손권", text = "오만은 가장 먼저 제 발등을 찍는 법이오." },
    },
  },
  [pair_key("동탁", "주유")] = {
    title = "폭풍과 불꽃",
    kind = "rival_debate",
    lines = {
      { speaker = "동탁", text = "네놈의 작은 거문고 소리가 내 철기 함성을 덮을 수 있겠느냐!" },
      { speaker = "주유", text = "백성의 원성이 쌓인 불길은 누구도 끌 수 없습니다." },
    },
  },
  [pair_key("맹획", "제갈량")] = {
    title = "일곱 번의 깨달음",
    kind = "banquet",
    lines = {
      { speaker = "맹획", text = "승상의 큰 마음 앞에 남방의 모든 부족이 머리를 숙이오!" },
      { speaker = "제갈량", text = "힘으로 누르기보다 마음을 나누어야 평화가 오래갑니다." },
    },
  },
  [pair_key("맹획", "유비")] = {
    title = "남방과 촉의 화해",
    kind = "banquet",
    lines = {
      { speaker = "맹획", text = "인덕 있는 군주라면 남방의 사내들도 목숨을 바쳐 따르지!" },
      { speaker = "유비", text = "서로의 풍습을 존중하며 긴 평화를 지켜 갑시다." },
    },
  },
  [pair_key("맹획", "장비")] = {
    title = "야성과 호방함",
    kind = "spar",
    lines = {
      { speaker = "맹획", text = "사내다운 기백이로군! 힘겨루기 한판 해 보자꾸나!" },
      { speaker = "장비", text = "크하하! 남방 사내 배짱이 아주 시원하구나!" },
    },
  },

  [pair_key("맹획", "마초")] = {
    title = "남방과 서량",
    kind = "spar",
    lines = {
      { speaker = "맹획", text = "정글의 사나이와 사막의 사내가 드디어 만났구나!" },
      { speaker = "마초", text = "거친 땅에서 단련된 기개는 서로 알아보는 법이지!" },
    },
  },
  [pair_key("맹획", "황충")] = {
    title = "노장과 족장",
    kind = "banquet",
    lines = {
      { speaker = "맹획", text = "백발의 활솜씨에 남방 전사들도 감탄하오!" },
      { speaker = "황충", text = "그대의 굳센 의리 또한 실로 귀하구려." },
    },
  },
  [pair_key("맹획", "손권")] = {
    title = "남방과 강동",
    kind = "banquet",
    lines = {
      { speaker = "맹획", text = "먼 강 건너 동쪽에도 사내다운 군주가 있다고 들었소!" },
      { speaker = "손권", text = "신의를 지키는 호걸이라면 언제든 환영하겠소." },
    },
  },
  [pair_key("맹획", "주유")] = {
    title = "숲과 강물의 만남",
    kind = "rival_debate",
    lines = {
      { speaker = "맹획", text = "강동의 불길이라도 남방의 깊은 안개는 쉽게 못 태울걸!" },
      { speaker = "주유", text = "자연과 지형을 읽는 자라면 어디서든 길을 찾는 법이지요." },
    },
  },
  [pair_key("맹획", "조조")] = {
    title = "야성과 법도",
    kind = "rival_debate",
    lines = {
      { speaker = "맹획", text = "쇠사슬로 묶는다고 남방의 혼이 꺾일 줄 아느냐!" },
      { speaker = "조조", text = "규율 없이 버티는 부족은 결국 더 큰 파도에 삼켜질 뿐이지." },
    },
  },
  [pair_key("등애", "유비")] = {
    title = "둔전과 민생",
    kind = "banquet",
    lines = {
      { speaker = "등애", text = "전란 속에서도 백성의 밭과 수로를 살리는 길이 가장 오래갑니다." },
      { speaker = "유비", text = "군량과 백성을 함께 아끼는 그 안목이 실로 귀하구려." },
    },
  },
  [pair_key("등애", "관우")] = {
    title = "기습과 정면",
    kind = "rival_debate",
    lines = {
      { speaker = "등애", text = "아무리 굳센 장수라도 보급이 끊기면 흔들립니다." },
      { speaker = "관우", text = "대의와 기강이 선 군대는 작은 고난에 꺾이지 않소." },
    },
  },
  [pair_key("등애", "장비")] = {
    title = "산길과 호통",
    kind = "spar",
    lines = {
      { speaker = "등애", text = "험난한 산맥이라도 지도 하나면 열 길이 보입니다." },
      { speaker = "장비", text = "크하하! 길 찾는 재주도 좋지만 정면 힘겨루기도 해 보자고!" },
    },
  },
  [pair_key("등애", "조운")] = {
    title = "조용한 두 명장",
    kind = "banquet",
    lines = {
      { speaker = "등애", text = "말보다 준비로 주군을 돕는 길이 서로 닮았군요." },
      { speaker = "조운", text = "사재 장군의 집요한 대비는 실로 본받을 만합니다." },
    },
  },
  [pair_key("등애", "손권")] = {
    title = "수로와 수군",
    kind = "rival_debate",
    lines = {
      { speaker = "등애", text = "땅을 가르는 수로와 강을 지배하는 수군은 닮은 구석이 많습니다." },
      { speaker = "손권", text = "지형을 아군으로 삼는 안목은 어디서나 빛나는 법이오." },
    },
  },
  [pair_key("등애", "주유")] = {
    title = "준비된 승부",
    kind = "rival_debate",
    lines = {
      { speaker = "등애", text = "작은 틈 하나를 찾기 위해 계절을 건너며 지도를 봅니다." },
      { speaker = "주유", text = "그 치밀한 인내가 가장 무서운 무기라는 걸 잘 아오." },
    },
  },
  [pair_key("등애", "육손")] = {
    title = "인내의 두 거목",
    kind = "banquet",
    lines = {
      { speaker = "등애", text = "서두르지 않고 때를 기다리는 지혜에 경의를 표합니다." },
      { speaker = "육손", text = "먼 앞날을 보는 눈을 가진 이와 나누는 대화가 참 반갑구려." },
    },
  },
  [pair_key("종회", "유비")] = {
    title = "야심과 인덕",
    kind = "rival_debate",
    lines = {
      { speaker = "종회", text = "인덕만으로 천하의 거친 판을 끝까지 쥘 수 있겠습니까?" },
      { speaker = "유비", text = "사람의 마음을 잃은 야심은 결국 홀로 무너지는 법이오." },
    },
  },
  [pair_key("종회", "제갈량")] = {
    title = "다음 세대의 도발",
    kind = "rival_debate",
    lines = {
      { speaker = "종회", text = "승상의 명성이 높아도 판은 언제든 뒤집히는 법입니다." },
      { speaker = "제갈량", text = "젊은 재기는 귀하나, 그 재기를 담을 그릇도 함께 키우시오." },
    },
  },
  [pair_key("종회", "사마의")] = {
    title = "스승과 야심가",
    kind = "power_clash",
    lines = {
      { speaker = "종회", text = "태위의 길을 배우되, 내 판은 내 손으로 짜겠습니다." },
      { speaker = "사마의", text = "발톱을 드러내기 전에 먼저 그 무게를 견딜 힘을 길러라." },
    },
  },
  [pair_key("종회", "손권")] = {
    title = "균형과 모험",
    kind = "rival_debate",
    lines = {
      { speaker = "종회", text = "안정만 찾다가는 큰 기회를 남에게 빼앗길 것입니다." },
      { speaker = "손권", text = "큰 나라는 한 번의 도박이 아니라 백 년의 수성으로 지키는 법이오." },
    },
  },

  [pair_key("종회", "주유")] = {
    title = "두 재사의 자부심",
    kind = "rival_debate",
    lines = {
      { speaker = "종회", text = "어린 나이에도 대군을 이끄는 기개는 서로 통하는군요." },
      { speaker = "주유", text = "재주가 높을수록 겸허한 마음을 잃지 말아야 하는 법이지요." },
    },
  },
  [pair_key("종회", "육손")] = {
    title = "날카로움과 차분함",
    kind = "rival_debate",
    lines = {
      { speaker = "종회", text = "과감한 승부수가 없으면 천하의 흐름은 움직이지 않습니다." },
      { speaker = "육손", text = "그 승부수가 지나친 욕심으로 번지지 않도록 경계하십시오." },
    },
  },
  [pair_key("종회", "조조")] = {
    title = "야심과 패도",
    kind = "power_clash",
    lines = {
      { speaker = "종회", text = "난세를 다스리는 데는 한 치의 머뭇거림도 허용되지 않습니다." },
      { speaker = "조조", text = "그 기개는 좋으나 먼저 제 발밑의 균형부터 살피어라." },
    },
  },
  [pair_key("종회", "관우")] = {
    title = "오만과 의리",
    kind = "power_clash",
    lines = {
      { speaker = "종회", text = "과거의 명성만으로 오늘의 승부를 장담할 수는 없소." },
      { speaker = "관우", text = "의를 버린 재주는 결국 제 꾀에 무너지는 법이다." },
    },
  },
  [pair_key("종회", "장비")] = {
    title = "계책과 호통",
    kind = "rival_debate",
    lines = {
      { speaker = "종회", text = "복잡한 판을 읽지 못하는 힘은 쉽게 덫에 걸리지요." },
      { speaker = "장비", text = "크하하! 말만 많은 놈은 창 한 번이면 조용해진다!" },
    },
  },
  [pair_key("종회", "조운")] = {
    title = "야심과 평정",
    kind = "rival_debate",
    lines = {
      { speaker = "종회", text = "더 큰 자리를 노리는 것은 모든 영웅의 본능 아닙니까?" },
      { speaker = "조운", text = "맡은 자리를 지키는 것이야말로 가장 높은 경지라 믿습니다." },
    },
  },
  [pair_key("손책", "유비")] = {
    title = "소패왕과 인덕",
    kind = "banquet",
    lines = {
      { speaker = "손책", text = "형님의 인덕과 내 패기가 만나면 천하도 들썩일 것이오!" },
      { speaker = "유비", text = "젊은 패기가 강동을 밝히는 빛이 되기를 바라오." },
    },
  },
  [pair_key("손책", "관우")] = {
    title = "패기와 의리",
    kind = "spar",
    lines = {
      { speaker = "손책", text = "천하의 명장 운장 공과 한번 겨루어 보고 싶었소!" },
      { speaker = "관우", text = "강동의 패기가 과연 소문대로 호방하구려." },
    },
  },
  [pair_key("손책", "장비")] = {
    title = "불같은 두 호걸",
    kind = "spar",
    lines = {
      { speaker = "손책", text = "크하하! 네놈과 겨루면 피가 끓어오르겠구나!" },
      { speaker = "장비", text = "좋아! 누가 더 시원한 사내인지 붙어 보자!" },
    },
  },
  [pair_key("손책", "조운")] = {
    title = "젊은 두 창끝",
    kind = "spar",
    lines = {
      { speaker = "손책", text = "백마의 기동이 과연 번개처럼 빠르구려!" },
      { speaker = "조운", text = "소패왕의 기세 또한 한 치의 빈틈이 없습니다." },
    },
  },
  [pair_key("손책", "제갈량")] = {
    title = "속도와 대국",
    kind = "rival_debate",
    lines = {
      { speaker = "손책", text = "기회를 잡았을 때 단숨에 강을 건너는 게 내 방식이오." },
      { speaker = "제갈량", text = "큰 뜻일수록 긴 호흡으로 기반을 다져야 오래갑니다." },
    },
  },
  [pair_key("손책", "조조")] = {
    title = "두 패자의 눈빛",
    kind = "power_clash",
    lines = {
      { speaker = "손책", text = "강동의 젊은 사자를 얕보지 않는 게 좋을 것이오!" },
      { speaker = "조조", text = "패기는 인정하되, 그 불길이 제 손을 데지 않게 조심해라." },
    },
  },
  [pair_key("손책", "사마의")] = {
    title = "번개와 구름",
    kind = "rival_debate",
    lines = {
      { speaker = "손책", text = "망설이는 사이에 강동은 벌써 내 손에 들어왔다!" },
      { speaker = "사마의", text = "빠르게 치솟는 불꽃일수록 바람을 조심해야 하는 법이지." },
    },
  },
  [pair_key("손책", "장료")] = {
    title = "강동과 중원의 맹장",
    kind = "spar",
    lines = {
      { speaker = "손책", text = "문원 장군, 오늘 밤은 진검 대신 말로도 충분히 뜨겁구려!" },
      { speaker = "장료", text = "소패왕의 호방한 기상을 직접 뵈니 감회가 깊소." },
    },
  },
  [pair_key("손책", "서황")] = {
    title = "기세와 진형",
    kind = "spar",
    lines = {
      { speaker = "손책", text = "한 번에 쓸어버릴 수 있는데 왜 그리 차분히 서 있소?" },
      { speaker = "서황", text = "흔들리지 않는 진형이 결국 마지막 순간에 웃는 법이지요." },
    },
  },
  [pair_key("손책", "하후돈")] = {
    title = "정면 승부",
    kind = "spar",
    lines = {
      { speaker = "손책", text = "눈빛이 사나운 걸 보니 상대할 맛이 나겠구나!" },
      { speaker = "하후돈", text = "강동의 소패왕이라 해도 물러설 생각은 없다!" },
    },
  },

  [pair_key("왕평", "제갈량")] = {
    title = "가정의 쓴 약",
    kind = "banquet",
    lines = {
      { speaker = "왕평", text = "승상, 글은 서툴러도 산길과 물줄기만큼은 똑똑히 보았습니다." },
      { speaker = "제갈량", text = "정직한 한 장수가 백 명의 화려한 재사보다 귀하오." },
    },
  },
  [pair_key("요화", "관우")] = {
    title = "끝까지 남은 선봉",
    kind = "sworn_reunion",
    lines = {
      { speaker = "요화", text = "촉한의 처음부터 마지막까지 이 창을 놓지 않겠습니다." },
      { speaker = "관우", text = "그 변치 않는 충절이 훗날 백성의 입에 오르리다." },
    },
  },
  [pair_key("관흥", "장포")] = {
    title = "두 형제의 후계",
    kind = "sworn_reunion",
    lines = {
      { speaker = "관흥", text = "아버님들처럼 우리 둘도 생사를 함께하는 벗이 되자꾸나!" },
      { speaker = "장포", text = "좋아! 촉의 다음 시대는 우리가 선봉에서 연다!" },
    },
  },
  [pair_key("조창", "조조")] = {
    title = "황수아의 기백",
    kind = "banquet",
    lines = {
      { speaker = "조창", text = "노란 수염의 아들이 오랑캐를 물리치고 돌아왔습니다!" },
      { speaker = "조조", text = "문치보다 무예를 사랑하는 패기가 참으로 내 핏줄이구나!" },
    },
  },
  [pair_key("조식", "조조")] = {
    title = "시의 재능과 나라",
    kind = "rival_debate",
    lines = {
      { speaker = "조식", text = "글자 한 줄에 천하의 시름을 담아 보았습니다." },
      { speaker = "조조", text = "아름다운 문장은 귀하나 제국은 냉철한 결단으로 지키는 법이지." },
    },
  },
  [pair_key("우금", "조조")] = {
    title = "엄정한 군율의 무게",
    kind = "power_clash",
    lines = {
      { speaker = "우금", text = "아군이라 해도 군율을 어기면 용서할 수 없습니다." },
      { speaker = "조조", text = "그 엄격함이 바로 조조군의 기강을 세워 준 힘이지." },
    },
  },
  [pair_key("이엄", "제갈량")] = {
    title = "군량과 책임",
    kind = "rival_debate",
    lines = {
      { speaker = "이엄", text = "험한 촉도에서 보급을 맞추는 일이 말처럼 쉽지 않습니다." },
      { speaker = "제갈량", text = "그럼에도 약속한 기한만큼은 백성의 생명줄이니 지켜야 하오." },
    },
  },
  [pair_key("비의", "장완")] = {
    title = "안팎의 균형",
    kind = "banquet",
    lines = {
      { speaker = "비의", text = "내가 밖에서 사신을 맞는 동안, 자네가 안살림을 지켜 주오." },
      { speaker = "장완", text = "형님의 넓은 도량이 있어 촉의 백성이 숨을 돌립니다." },
    },
  },
  [pair_key("육항", "제갈각")] = {
    title = "신중함과 패기",
    kind = "rival_debate",
    lines = {
      { speaker = "육항", text = "강동의 힘을 너무 빨리 북쪽 원정에 쏟으면 위험합니다." },
      { speaker = "제갈각", text = "기회가 열린 지금이야말로 치고 올라갈 때요!" },
    },
  },
  [pair_key("정봉", "서성")] = {
    title = "강변의 두 노장",
    kind = "spar",
    lines = {
      { speaker = "정봉", text = "눈보라 속에서도 단도 하나로 적진을 갈랐던 밤이 기억나는군." },
      { speaker = "서성", text = "갈대와 거짓 성벽으로 중원의 대군을 돌려보낸 날도 잊지 못하오." },
    },
  },
  [pair_key("능통", "감녕")] = {
    title = "원한을 넘은 악수",
    kind = "sworn_reunion",
    lines = {
      { speaker = "능통", text = "아버님의 원한은 깊었으나 주공과 강동을 위해 칼을 거두겠소." },
      { speaker = "감녕", text = "사내다운 큰 결단에 이 감녕도 진심으로 고개를 숙이오." },
    },
  },
  [pair_key("곽회", "등애")] = {
    title = "서변의 두 방패",
    kind = "banquet",
    lines = {
      { speaker = "곽회", text = "오랜 세월 옹주와 양주를 함께 지켜 온 벗이 있어 든든하오." },
      { speaker = "등애", text = "곽회 장군의 견고한 수비가 있었기에 둔전도 자리를 잡았습니다." },
    },
  },
  [pair_key("악진", "장료")] = {
    title = "가장 먼저 오르는 성벽",
    kind = "spar",
    lines = {
      { speaker = "악진", text = "합비의 선봉은 언제나 내 몫이었지!" },
      { speaker = "장료", text = "크고 작음을 떠나 가장 먼저 오르는 용맹을 존중하오." },
    },
  },
  [pair_key("고순", "진궁")] = {
    title = "침묵의 함진영",
    kind = "banquet",
    lines = {
      { speaker = "고순", text = "주군께서 충언을 들으시지 않으니 마음이 무겁습니다." },
      { speaker = "진궁", text = "그래도 함진영 칠백은 마지막 날까지 흔들리지 않을 것이오." },
    },
  },
  [pair_key("안량", "문추")] = {
    title = "하북의 쌍벽",
    kind = "sworn_reunion",
    lines = {
      { speaker = "안량", text = "내가 앞장서 적장을 베면 자네가 뒤를 쓸어버리게!" },
      { speaker = "문추", text = "하북에 우리 둘을 막아 설 장수가 누가 있겠는가!" },
    },
  },
  [pair_key("마대", "강유")] = {
    title = "서량의 마지막 창",
    kind = "sworn_reunion",
    lines = {
      { speaker = "마대", text = "승상의 마지막 명을 받들어 끝까지 뒤를 받치겠소." },
      { speaker = "강유", text = "마대 장군이 곁에 있어 북벌의 행군이 든든합니다." },
    },
  },

  [pair_key("감택", "주유")] = {
    title = "거짓 항서의 필적",
    kind = "banquet",
    lines = {
      { speaker = "감택", text = "황개 장군의 항서를 조조가 믿게 만들 문장을 다듬었습니다." },
      { speaker = "주유", text = "그 붓끝이 적벽의 불길을 여는 첫 번째 열쇠가 될 것이오." },
    },
  },
  [pair_key("반장", "서성")] = {
    title = "강변의 두 방패",
    kind = "spar",
    lines = {
      { speaker = "반장", text = "밤안개 속에서도 적의 퇴로를 끊는 건 내 몫이지!" },
      { speaker = "서성", text = "앞뒤로 강을 막아 서면 어떤 대군도 빠져나가지 못하오." },
    },
  },
  [pair_key("동윤", "비의")] = {
    title = "성도의 두 기둥",
    kind = "banquet",
    lines = {
      { speaker = "동윤", text = "곧은 간언으로 궁중의 기강을 바로잡아 두었습니다." },
      { speaker = "비의", text = "자네의 엄정함이 있어 내가 밖에서 웃으며 사신을 맞을 수 있소." },
    },
  },
  [pair_key("한수", "마등")] = {
    title = "서량의 오랜 의리",
    kind = "sworn_reunion",
    lines = {
      { speaker = "한수", text = "거친 모래바람 속에서 함께 지켜 온 서량 땅 아니겠소!" },
      { speaker = "마등", text = "뜻이 흔들리지 않는 한 우리의 말발굽도 멈추지 않을 것이오." },
    },
  },
  [pair_key("왕윤", "초선")] = {
    title = "연환의 밤",
    kind = "banquet",
    lines = {
      { speaker = "왕윤", text = "한실의 마지막 등불을 지키기 위해 무거운 짐을 맡겼구나." },
      { speaker = "초선", text = "소녀가 할 수 있는 일이라면 달빛 아래서라도 기꺼이 감당하겠습니다." },
    },
  },
  [pair_key("가규", "만총")] = {
    title = "회남의 두 기둥",
    kind = "banquet",
    lines = {
      { speaker = "가규", text = "수로를 정비하고 보급선을 이어 두었으니 안심하시오." },
      { speaker = "만총", text = "동남 전선의 성벽과 군율이 함께 서니 중원이 든든하오." },
    },
  },
  [pair_key("사마사", "사마소")] = {
    title = "부자의 뒤를 잇다",
    kind = "power_clash",
    lines = {
      { speaker = "사마사", text = "형님이 큰 법도를 세우시면, 나는 밖의 균형을 잡겠습니다." },
      { speaker = "사마소", text = "조급히 움직이지 말고 아버님처럼 때를 기다리자꾸나." },
    },
  },
  [pair_key("공손찬", "공융")] = {
    title = "북방의 두 제후",
    kind = "rival_debate",
    lines = {
      { speaker = "공손찬", text = "변방을 지키는 힘은 결국 정예 기병의 기개에서 나오오." },
      { speaker = "공융", text = "백성의 마음을 모으는 덕치 또한 무력 못지않게 중합니다." },
    },
  },
  [pair_key("괴량", "괴월")] = {
    title = "형주의 두 형제",
    kind = "banquet",
    lines = {
      { speaker = "괴량", text = "형주의 안정을 위해 먼저 안팎의 호족을 어루만져야 하오." },
      { speaker = "괴월", text = "형님의 큰 그림을 따라 실무를 빈틈없이 챙기겠소." },
    },
  },
  [pair_key("유기", "유종")] = {
    title = "형주 형제의 갈림길",
    kind = "rival_debate",
    lines = {
      { speaker = "유기", text = "강을 지켜 아버님의 유업을 잇는 것이 옳은 길이오." },
      { speaker = "유종", text = "전란을 피하고 백성의 안위를 먼저 생각하고 싶습니다." },
    },
  },
  [pair_key("장굉", "제갈근")] = {
    title = "강동의 문치",
    kind = "banquet",
    lines = {
      { speaker = "장굉", text = "자장 공의 깊은 문장이 강동의 기틀을 세워 주셨소." },
      { speaker = "제갈근", text = "자유 공의 너그러운 인품이 있어 외교도 평온한 법이지요." },
    },
  },
  [pair_key("마량", "마속")] = {
    title = "백미와 젊은 아우",
    kind = "banquet",
    lines = {
      { speaker = "마량", text = "흰 눈썹이라는 칭찬보다 백성의 신뢰가 더 귀한 법이다." },
      { speaker = "마속", text = "형님의 가르침을 잊지 않고 병법의 기본부터 익히겠습니다." },
    },
  },
  [pair_key("미축", "간옹")] = {
    title = "탁현의 두 동지",
    kind = "banquet",
    lines = {
      { speaker = "미축", text = "가산을 다 털어 도왔던 그날의 초심을 아직도 기억하오." },
      { speaker = "간옹", text = "하하, 덕분에 지금도 주공 곁에서 편히 웃으며 지내지 않소!" },
    },
  },
  [pair_key("양수", "조식")] = {
    title = "영리함의 그림자",
    kind = "rival_debate",
    lines = {
      { speaker = "양수", text = "지나치게 날카로운 눈은 때로 스스로를 다치게 합니다." },
      { speaker = "조식", text = "그럼에도 마음이 흐르는 시 한 줄만큼은 숨기기 어렵구려." },
    },
  },
  [pair_key("왕랑", "한복")] = {
    title = "유학자와 태수",
    kind = "rival_debate",
    lines = {
      { speaker = "왕랑", text = "난세에 고을을 지키려면 명분과 실리를 함께 따져야 하오." },
      { speaker = "한복", text = "결단이 늦어질수록 큰 흐름은 남의 손으로 넘어가더군요." },
    },
  },
  [pair_key("채모", "황조")] = {
    title = "형주 수군의 경계",
    kind = "banquet",
    lines = {
      { speaker = "채모", text = "장강 수군의 훈련을 마쳤으니 어떤 침입도 막아 낼 것이오." },
      { speaker = "황조", text = "하구의 파도 위에서 강동 놈들이 얼씬거리지 못하게 하겠소." },
    },
  },

  [pair_key("사건", "장제")] = {
    title = "서량의 거친 우정",
    kind = "banquet",
    lines = {
      { speaker = "사건", text = "거친 세월에도 함께 살아남아 서량의 깃발을 지켜 왔구려." },
      { speaker = "장제", text = "그럴수록 다음 발걸음을 더 단단히 내디뎌야지." },
    },
  },
  [pair_key("곽사", "이각")] = {
    title = "장안의 동맹과 불화",
    kind = "power_clash",
    lines = {
      { speaker = "곽사", text = "이 장안의 주인은 힘센 자가 쥐는 법 아니냐!" },
      { speaker = "이각", text = "네놈 욕심만 앞세우다가는 둘 다 무너질 뿐이다!" },
    },
  },
  [pair_key("한당", "황개")] = {
    title = "강동의 원로 콤비",
    kind = "banquet",
    lines = {
      { speaker = "한당", text = "손견 공 때부터 함께 늙어 온 전우가 곁에 있으니 든든하오." },
      { speaker = "황개", text = "자네의 활과 내 채찍이 아직도 강동을 지키고 있지!" },
    },
  },
  [pair_key("사섭", "손권")] = {
    title = "교주의 오랜 평화",
    kind = "banquet",
    lines = {
      { speaker = "사섭", text = "남방 끝자락에서도 백성이 안심하고 장을 보도록 살피고 있습니다." },
      { speaker = "손권", text = "사섭 공의 노련한 치정 덕분에 남쪽 국경이 평온하구려." },
    },
  },
  [pair_key("도겸", "유비")] = {
    title = "서주의 간절한 부탁",
    kind = "sworn_reunion",
    lines = {
      { speaker = "도겸", text = "부디 이 늙은 몸 대신 서주의 백성을 어루만져 주시오." },
      { speaker = "유비", text = "어르신의 무거운 뜻을 받들어 서주를 지켜 보이겠습니다." },
    },
  },
  [pair_key("손건", "미축")] = {
    title = "촉의 두 사신",
    kind = "banquet",
    lines = {
      { speaker = "손건", text = "멀리 강동과 중원을 오가느라 신발 밑창이 닳아 없어졌소." },
      { speaker = "미축", text = "자네의 맑은 말솜씨가 우리 형님께 큰 힘이 되었소." },
    },
  },
  [pair_key("오의", "왕평")] = {
    title = "성도의 두 충신",
    kind = "banquet",
    lines = {
      { speaker = "오의", text = "익주의 귀족도 새 시대의 질서를 기꺼이 받아들여야지요." },
      { speaker = "왕평", text = "오의 장군의 넓은 도량 덕분에 전선도 한결 든든합니다." },
    },
  },
  [pair_key("장각", "노식")] = {
    title = "난세의 두 스승",
    kind = "rival_debate",
    lines = {
      { speaker = "장각", text = "백성이 굶주리는데 조정은 무엇을 하고 있었소!" },
      { speaker = "노식", text = "고통을 안다 하여 폭력으로 질서를 부수는 것이 답은 아니오." },
    },
  },
  [pair_key("종요", "화흠")] = {
    title = "중원의 두 문신",
    kind = "banquet",
    lines = {
      { speaker = "종요", text = "붓끝으로 나라의 법도와 예법을 반듯하게 세워야 합니다." },
      { speaker = "화흠", text = "종요 공의 깊은 학식과 필력이 조정의 기둥이오." },
    },
  },
  [pair_key("진군", "조비")] = {
    title = "구품관인법의 설계",
    kind = "banquet",
    lines = {
      { speaker = "진군", text = "인재를 공정하게 뽑는 제도가 있어야 제국이 백 년을 갑니다." },
      { speaker = "조비", text = "그대의 치밀한 법도가 위나라의 기틀을 단단히 다져 줄 것이오." },
    },
  },
  [pair_key("하후연", "장합")] = {
    title = "번개 같은 선봉들",
    kind = "spar",
    lines = {
      { speaker = "하후연", text = "삼 일에 오백 리를 달리는 속도를 누가 막을 수 있겠느냐!" },
      { speaker = "장합", text = "빠른 기동에 지형을 읽는 눈이 더해지면 무적이 됩니다." },
    },
  },
  [pair_key("정광", "임식중")] = {
    title = "전선의 두 벗",
    kind = "banquet",
    lines = {
      { speaker = "정광", text = "오랜 세월 묵묵히 성문을 지켜 온 보람이 있구려." },
      { speaker = "임식중", text = "서로의 등을 맡길 수 있는 동지가 있어 든든합니다." },
    },
  },
  [pair_key("호문림", "곽연")] = {
    title = "변경의 파수꾼들",
    kind = "banquet",
    lines = {
      { speaker = "호문림", text = "밤바람이 차가워도 봉화대 불빛만큼은 꺼뜨리지 않겠소." },
      { speaker = "곽연", text = "평온한 새벽을 여는 것이 우리의 가장 큰 자랑이지요." },
    },
  },
  [pair_key("순광", "태단철")] = {
    title = "수비와 기동",
    kind = "spar",
    lines = {
      { speaker = "순광", text = "아무리 거센 돌격도 잘 짜인 방어선 앞에서는 멈추는 법이오." },
      { speaker = "태단철", text = "그 방어선을 뚫을 만큼 빠르고 굳센 창을 벼려 오겠소." },
    },
  },
  [pair_key("호경", "정강")] = {
    title = "군량 호송의 맹세",
    kind = "banquet",
    lines = {
      { speaker = "호경", text = "산길이 험해도 전선으로 가는 곡식 수레는 늦지 않을 것이오." },
      { speaker = "정강", text = "보급을 지키는 이들이야말로 보이지 않는 승리의 주역이지." },
    },
  },
  [pair_key("한규겸", "채익")] = {
    title = "성곽의 새벽 순찰",
    kind = "banquet",
    lines = {
      { speaker = "한규겸", text = "오늘도 성벽 안팎을 꼼꼼히 둘러보니 탈이 없었습니다." },
      { speaker = "채익", text = "작은 틈 하나를 미리 막는 것이 천 명의 병사보다 귀하지." },
    },
  },

  [pair_key("유선", "제갈량")] = {
    title = "후주와 승상의 아침",
    kind = "banquet",
    lines = {
      { speaker = "유선", text = "승상께서 모든 정사를 챙겨 주시니 성도가 늘 평온합니다." },
      { speaker = "제갈량", text = "폐하께서 어진 마음을 잃지 않으시길 간절히 바랍니다." },
    },
  },
  [pair_key("황보숭", "노식")] = {
    title = "한실의 두 노장",
    kind = "banquet",
    lines = {
      { speaker = "황보숭", text = "황건의 불길이 거세어도 조정의 기강을 놓지 않아야 하오." },
      { speaker = "노식", text = "어려울수록 백성을 살피는 어진 군대가 이기는 법이지요." },
    },
  },
  [pair_key("화타", "관우")] = {
    title = "뼈를 긁는 담력",
    kind = "banquet",
    lines = {
      { speaker = "화타", text = "묶지 않고 바둑을 두시는 장군은 천하에 처음 뵈었습니다." },
      { speaker = "관우", text = "의원의 맑은 손길이 있었기에 이 팔로 다시 창을 쥐오." },
    },
  },
  [pair_key("채옹", "왕윤")] = {
    title = "역사와 붓의 눈물",
    kind = "rival_debate",
    lines = {
      { speaker = "채옹", text = "오래된 한실의 기록을 남기는 일도 나라를 지키는 길입니다." },
      { speaker = "왕윤", text = "조정의 위기가 깊어질수록 바른 글이 더 귀해지는 법이오." },
    },
  },
  [pair_key("장수", "가후")] = {
    title = "완성의 오랜 스승",
    kind = "banquet",
    lines = {
      { speaker = "장수", text = "문화 선생의 조언이 없었더라면 난세에서 살아남지 못했소." },
      { speaker = "가후", text = "한 걸음 물러서서 큰 판을 보는 법을 기억해 두시오." },
    },
  },
  [pair_key("장자", "정윤진")] = {
    title = "변방의 두 파수꾼",
    kind = "banquet",
    lines = {
      { speaker = "장자", text = "밤바람이 매섭지만 국경의 불빛은 오늘도 환합니다." },
      { speaker = "정윤진", text = "백성이 안심하고 잠드는 밤을 지키는 것이 우리의 몫이지요." },
    },
  },
  [pair_key("소덕철", "화장")] = {
    title = "묵묵한 전우애",
    kind = "banquet",
    lines = {
      { speaker = "소덕철", text = "험한 싸움이 지나고 나니 전우의 얼굴이 더 반갑구려." },
      { speaker = "화장", text = "다음 전장에서도 서로의 등을 굳건히 맡깁시다." },
    },
  },
  [pair_key("여식", "정승준")] = {
    title = "성곽의 새벽 순찰",
    kind = "banquet",
    lines = {
      { speaker = "여식", text = "성벽의 작은 균열 하나도 미리 살펴 두었습니다." },
      { speaker = "정승준", text = "평소의 성실함이 위기에서 빛을 발하는 법이지요." },
    },
  },
  [pair_key("비명도", "여국위")] = {
    title = "강변의 초소",
    kind = "banquet",
    lines = {
      { speaker = "비명도", text = "안개가 짙어도 물길의 움직임은 놓치지 않고 있습니다." },
      { speaker = "여국위", text = "우리의 눈이 깨어 있는 한 강물은 평온할 것입니다." },
    },
  },
  [pair_key("진도훈", "여준")] = {
    title = "군량 수송대의 맹세",
    kind = "banquet",
    lines = {
      { speaker = "진도훈", text = "가파른 고개를 넘느라 힘들었지만 곡식 한 톨도 잃지 않았소." },
      { speaker = "여준", text = "전선에서 기다리는 병사들이 큰 힘을 얻을 것이오." },
    },
  },
  [pair_key("손도학", "채완일")] = {
    title = "새벽의 학당",
    kind = "banquet",
    lines = {
      { speaker = "손도학", text = "전란 속에서도 책을 펴는 젊은이들이 있으니 희망이 있습니다." },
      { speaker = "채완일", text = "글과 법도가 살아 있는 고을은 쉽게 무너지지 않습니다." },
    },
  },
  [pair_key("한명신", "서단")] = {
    title = "진영의 호흡",
    kind = "spar",
    lines = {
      { speaker = "한명신", text = "발걸음과 방패의 간격을 맞추면 어떤 돌격도 막아 냅니다." },
      { speaker = "서단", text = "기본이 단단한 군대는 어디서나 두려울 게 없지요." },
    },
  },
  [pair_key("유달", "배언원")] = {
    title = "치안의 수호자",
    kind = "banquet",
    lines = {
      { speaker = "유달", text = "저자의 소란이 잦아들고 백성이 웃으며 오가고 있습니다." },
      { speaker = "배언원", text = "질서가 선 고을에는 인재와 재물이 스스로 모여드는 법이오." },
    },
  },
  [pair_key("방섭", "고요도")] = {
    title = "북방의 정찰",
    kind = "banquet",
    lines = {
      { speaker = "방섭", text = "산 너머의 작은 연기 하나까지 모두 기록해 두었습니다." },
      { speaker = "고요도", text = "먼저 보고 먼저 준비하는 자가 늘 유리한 고지를 쥐지요." },
    },
  },
  [pair_key("우명겸", "이태산")] = {
    title = "오랜 우정",
    kind = "banquet",
    lines = {
      { speaker = "우명겸", text = "세월이 흘러도 처음 나눈 약속은 바래지 않는구려." },
      { speaker = "이태산", text = "힘든 길이라도 함께 걸으면 한결 가벼워지는 법이오." },
    },
  },
  [pair_key("문우", "주위준")] = {
    title = "변경의 단결",
    kind = "banquet",
    lines = {
      { speaker = "문우", text = "서로 다른 고을 출신이어도 깃발 아래에선 한마음이지요." },
      { speaker = "주위준", text = "오늘도 성문을 굳건히 지키며 내일을 맞읍시다." },
    },
  },

  [pair_key("유비", "황보숭")] = {
    title = "한실의 두 기둥",
    kind = "banquet",
    lines = {
      { speaker = "유비", text = "황건의 불길을 막으신 노장군의 공로를 천하가 잊지 않을 것이오." },
      { speaker = "황보숭", text = "어려운 시국에도 백성을 아끼는 현덕 공의 뜻이 참으로 귀하구려." },
    },
  },
  [pair_key("조조", "황보숭")] = {
    title = "노장과 젊은 패왕",
    kind = "rival_debate",
    lines = {
      { speaker = "조조", text = "기강을 세우신 노장군의 안목을 존경하오." },
      { speaker = "황보숭", text = "난세를 다스리려거든 힘보다 먼저 법도와 신의를 세우시오." },
    },
  },
  [pair_key("조조", "노식")] = {
    title = "스승의 곧은 회초리",
    kind = "banquet",
    lines = {
      { speaker = "조조", text = "어려운 때에도 흔들리지 않는 선비의 기개를 뵙습니다." },
      { speaker = "노식", text = "나라를 쥐는 자일수록 백성의 고통을 가벼이 여기지 마시오." },
    },
  },
  [pair_key("손견", "황보숭")] = {
    title = "황건 토벌의 동지",
    kind = "sworn_reunion",
    lines = {
      { speaker = "손견", text = "노장군과 함께 전선을 지키며 큰 공을 세웠소!" },
      { speaker = "황보숭", text = "강동의 호랑이처럼 용맹한 무장이 있어 든든했구려." },
    },
  },
  [pair_key("손견", "노식")] = {
    title = "충절의 예우",
    kind = "banquet",
    lines = {
      { speaker = "손견", text = "조정의 간신들이 충신을 모함하니 통탄스럽습니다." },
      { speaker = "노식", text = "장군의 곧은 충정이 살아 있는 한 한실에도 희망이 있소." },
    },
  },
  [pair_key("손견", "유비")] = {
    title = "반동탁 선봉의 만남",
    kind = "banquet",
    lines = {
      { speaker = "손견", text = "낙양을 향해 함께 달릴 수 있어 참으로 기쁘오!" },
      { speaker = "유비", text = "손견 공의 호방한 기개가 제후들 가운데 가장 빛나구려." },
    },
  },
  [pair_key("손견", "조조")] = {
    title = "두 영웅의 출발점",
    kind = "rival_debate",
    lines = {
      { speaker = "손견", text = "난세의 역적을 치는 데 무슨 계산이 그리 많소!" },
      { speaker = "조조", text = "때와 보급을 살펴 움직여야 끝내 웃는 법이오." },
    },
  },
  [pair_key("손견", "원술")] = {
    title = "끊어진 군량선",
    kind = "power_clash",
    lines = {
      { speaker = "손견", text = "선봉에서 피 흘리는 군사에게 어째서 군량을 끊었소!" },
      { speaker = "원술", text = "주변의 시기와 소문이 있어 잠시 살폈을 뿐이오." },
    },
  },
  [pair_key("관우", "황보숭")] = {
    title = "한실 노장께 올리는 예",
    kind = "banquet",
    lines = {
      { speaker = "관우", text = "충신의 이름으로 한실을 지키신 발자취를 본받겠습니다." },
      { speaker = "황보숭", text = "운장 공의 곧은 의리가 훗날의 등불이 될 것이오." },
    },
  },
  [pair_key("조운", "유선")] = {
    title = "아두를 지킨 맹세",
    kind = "sworn_reunion",
    lines = {
      { speaker = "조운", text = "장판교에서 품에 안아 드렸던 그날의 마음을 평생 지키겠습니다." },
      { speaker = "유선", text = "자룡 장군의 은혜 덕분에 오늘의 성도가 평온합니다." },
    },
  },
  [pair_key("제갈량", "화타")] = {
    title = "생명을 살리는 지혜",
    kind = "banquet",
    lines = {
      { speaker = "제갈량", text = "군사를 움직이는 일보다 사람을 살리는 의술이 더 숭고합니다." },
      { speaker = "화타", text = "승상의 백성을 아끼는 마음 또한 최고의 약과 다름없습니다." },
    },
  },
  [pair_key("조조", "화타")] = {
    title = "의원과 군주의 경계",
    kind = "rival_debate",
    lines = {
      { speaker = "조조", text = "아픈 곳을 고치는 데 무슨 까다로운 절차가 그리 많으냐." },
      { speaker = "화타", text = "의술은 임금의 권세보다 환자의 생명을 먼저 따르는 법입니다." },
    },
  },
  [pair_key("사마의", "종요")] = {
    title = "관중의 선배와 후배",
    kind = "banquet",
    lines = {
      { speaker = "사마의", text = "공달의 법도와 필력이 관중을 굳건히 지켜 주셨소." },
      { speaker = "종요", text = "태위의 깊은 인내가 훗날 중원의 큰 기둥이 될 것이오." },
    },
  },
  [pair_key("사마의", "진군")] = {
    title = "제도와 권력의 조화",
    kind = "banquet",
    lines = {
      { speaker = "사마의", text = "구품관인법이 자리 잡아 조정의 질서가 한층 맑아졌습니다." },
      { speaker = "진군", text = "제도가 흔들리지 않도록 힘써 뒷받침해 주십시오." },
    },
  },
  [pair_key("사마의", "화흠")] = {
    title = "고요한 조정",
    kind = "banquet",
    lines = {
      { speaker = "사마의", text = "큰 변화 속에서도 백성이 놀라지 않게 하는 것이 가장 중요하오." },
      { speaker = "화흠", text = "어려운 시기마다 침착히 균형을 잡아 주셔서 든든하구려." },
    },
  },
  [pair_key("유비", "조식")] = {
    title = "맑은 문장에 담긴 뜻",
    kind = "banquet",
    lines = {
      { speaker = "유비", text = "형제 간의 아픔을 글로 승화한 그 마음이 참으로 깊구려." },
      { speaker = "조식", text = "현덕 공의 따뜻한 인덕이 백성의 눈물을 닦아 주길 바랍니다." },
    },
  },
  [pair_key("제갈량", "진군")] = {
    title = "법도와 인재의 문답",
    kind = "rival_debate",
    lines = {
      { speaker = "제갈량", text = "인재를 추천하는 제도가 공정할수록 나라도 맑아집니다." },
      { speaker = "진군", text = "승상의 엄정한 상벌과도 같은 맥락에 있는 뜻이지요." },
    },
  },
  [pair_key("손권", "화타")] = {
    title = "강동의 의술 교류",
    kind = "banquet",
    lines = {
      { speaker = "손권", text = "수군의 열병을 막을 처방을 강동에도 널리 전해 주시오." },
      { speaker = "화타", text = "물이 많은 땅이니 위생과 약재를 미리 챙기시면 큰 도움이 됩니다." },
    },
  },
  [pair_key("주유", "채옹")] = {
    title = "거문고와 오래된 악보",
    kind = "banquet",
    lines = {
      { speaker = "주유", text = "어르신의 기록 속에 담긴 옛 가락이 참으로 맑습니다." },
      { speaker = "채옹", text = "공근 도독의 귀는 작은 음의 흔들림까지 놓치지 않는구려." },
    },
  },
  [pair_key("노숙", "미축")] = {
    title = "두 나라의 든든한 곳간",
    kind = "banquet",
    lines = {
      { speaker = "노숙", text = "아낌없이 베풀며 대업을 돕는 마음이 실로 닮았소." },
      { speaker = "미축", text = "오촉의 백성이 함께 숨을 돌릴 수 있다면 더 바랄 게 없습니다." },
    },
  },

  [pair_key("하후연", "황충")] = {
    title = "정군산의 숙명",
    kind = "power_clash",
    lines = {
      { speaker = "하후연", text = "산 아래를 내리꽂는 내 기세에 백발이 감당할 수 있겠느냐!" },
      { speaker = "황충", text = "활시위는 나이가 아니라 눈빛으로 당기는 법이오!" },
    },
  },
  [pair_key("조홍", "하후돈")] = {
    title = "오랜 종친의 의리",
    kind = "banquet",
    lines = {
      { speaker = "조홍", text = "험한 세월을 주공 곁에서 함께 건너오니 감회가 깊소." },
      { speaker = "하후돈", text = "자네가 건넨 그날의 백마를 온 가문이 잊지 않고 있네." },
    },
  },
  [pair_key("관흥", "요화")] = {
    title = "후계와 노병",
    kind = "banquet",
    lines = {
      { speaker = "관흥", text = "형주의 이야기를 들려주시니 아버님의 숨결이 느껴지는 듯합니다." },
      { speaker = "요화", text = "그 변치 않는 충절을 이어 촉의 기치를 지켜 주십시오." },
    },
  },
  [pair_key("육항", "정봉")] = {
    title = "강동의 마지막 전선",
    kind = "banquet",
    lines = {
      { speaker = "육항", text = "노장군의 기백이 살아 있는 한 동오의 강물은 결코 얼지 않소." },
      { speaker = "정봉", text = "젊은 도독의 침착한 안목이야말로 강동의 희망이오." },
    },
  },
  [pair_key("서성", "여몽")] = {
    title = "강변의 두 지장",
    kind = "banquet",
    lines = {
      { speaker = "서성", text = "도독의 가르침대로 허와 실을 섞어 적선을 돌려보냈습니다." },
      { speaker = "여몽", text = "자네의 담대한 기지가 강동을 크게 지켜 주었구려." },
    },
  },
  [pair_key("우금", "장료")] = {
    title = "기율과 돌파",
    kind = "banquet",
    lines = {
      { speaker = "우금", text = "합비의 성문을 지키는 기세와 내 엄격한 군율이 서로를 받쳐 주오." },
      { speaker = "장료", text = "기본이 단단한 군대야말로 가장 무섭다는 것을 잘 아오." },
    },
  },
  [pair_key("우금", "서황")] = {
    title = "두 엄격한 지휘관",
    kind = "banquet",
    lines = {
      { speaker = "우금", text = "전장이 소란스러울수록 지휘관의 목소리는 낮고 단단해야 합니다." },
      { speaker = "서황", text = "규율이 선 진영은 어떤 폭풍에도 무너지지 않지요." },
    },
  },
  [pair_key("조창", "조비")] = {
    title = "무와 문의 형제",
    kind = "rival_debate",
    lines = {
      { speaker = "조창", text = "창을 들고 북방을 평정하는 것이 사내의 큰 공로입니다." },
      { speaker = "조비", text = "제국을 오래 지키는 것은 법도와 문치 또한 마찬가지이니라." },
    },
  },
  [pair_key("조예", "사마의")] = {
    title = "어린 황제와 태위",
    kind = "banquet",
    lines = {
      { speaker = "조예", text = "서쪽 전선의 안위를 믿고 맡길 사람은 오직 태위뿐이오." },
      { speaker = "사마의", text = "폐하께서 편안히 정사를 돌보실 수 있도록 굳건히 지키겠습니다." },
    },
  },
  [pair_key("조예", "진군")] = {
    title = "제도와 조정",
    kind = "banquet",
    lines = {
      { speaker = "조예", text = "인재 선발의 틀이 바로 서니 조정의 기강도 한결 맑아졌습니다." },
      { speaker = "진군", text = "법도가 흔들리지 않도록 꾸준히 보좌하겠습니다." },
    },
  },
  [pair_key("사마사", "가규")] = {
    title = "운하와 질서",
    kind = "banquet",
    lines = {
      { speaker = "사마사", text = "회남의 새 물길 덕분에 군량 수송이 한결 수월해졌습니다." },
      { speaker = "가규", text = "낙양의 법도와 변경의 보급이 함께 맞물려 돌아가는 것이지요." },
    },
  },
  [pair_key("사마소", "종회")] = {
    title = "젊은 두 야심가",
    kind = "rival_debate",
    lines = {
      { speaker = "사마소", text = "재주가 날카로운 만큼 큰 판을 읽는 인내도 함께 기르시오." },
      { speaker = "종회", text = "기회가 열린다면 한 치도 망설이지 않겠습니다." },
    },
  },
  [pair_key("사마소", "등애")] = {
    title = "서방 원정의 눈",
    kind = "banquet",
    lines = {
      { speaker = "사마소", text = "험한 산맥을 넘어 길을 낼 수 있는 장수는 그대뿐이오." },
      { speaker = "등애", text = "보급과 지도를 모두 준비해 둔다면 불가능한 길은 없습니다." },
    },
  },
  [pair_key("이엄", "왕평")] = {
    title = "보급과 산길",
    kind = "banquet",
    lines = {
      { speaker = "이엄", text = "산길의 역참을 정비해 두었으니 전선 군량은 걱정 마시오." },
      { speaker = "왕평", text = "이엄 장군의 보급 덕분에 병사들도 안심하고 진영을 지킵니다." },
    },
  },
  [pair_key("이엄", "장완")] = {
    title = "촉의 안살림",
    kind = "rival_debate",
    lines = {
      { speaker = "이엄", text = "전선으로 보내는 곡식 수레의 무게를 가벼이 보지 마시오." },
      { speaker = "장완", text = "그러니 백성의 부담도 함께 헤아리며 균형을 잡아야지요." },
    },
  },
  [pair_key("관흥", "조운")] = {
    title = "선대의 인연",
    kind = "banquet",
    lines = {
      { speaker = "관흥", text = "아버님과 함께 수많은 전장을 누비신 자룡 장군을 뵙습니다." },
      { speaker = "조운", text = "운장 공의 맑은 기개를 그대로 물려받은 젊은 장수로구려." },
    },
  },

  [pair_key("장포", "조운")] = {
    title = "호방한 후계자",
    kind = "spar",
    lines = {
      { speaker = "장포", text = "자룡 삼촌! 제 창술도 아버님 못지않은지 봐 주십시오!" },
      { speaker = "조운", text = "하하, 기백이 넘치는구나! 침착함만 더하면 무적이 되겠다." },
    },
  },
  [pair_key("육항", "서성")] = {
    title = "서릉과 갈대 성벽",
    kind = "banquet",
    lines = {
      { speaker = "육항", text = "강변을 지킨 선배님의 기지가 제 병법의 거울입니다." },
      { speaker = "서성", text = "젊은 도독의 침착한 수비야말로 강동의 든든한 방패요." },
    },
  },
  [pair_key("정봉", "감녕")] = {
    title = "강동의 두 호걸",
    kind = "spar",
    lines = {
      { speaker = "정봉", text = "눈밭의 단도와 밤바다의 금방울이 만났으니 기세가 넘치는군!" },
      { speaker = "감녕", text = "크하하! 강동 사내끼리 오늘 밤은 시원하게 웃어 봅시다!" },
    },
  },
  [pair_key("능통", "서성")] = {
    title = "강변의 선봉들",
    kind = "banquet",
    lines = {
      { speaker = "능통", text = "함께 강물을 지킨 전우가 곁에 있어 마음이 든든하오." },
      { speaker = "서성", text = "다음 전선에서도 서로의 뒤를 굳게 받쳐 줍시다." },
    },
  },
  [pair_key("채옹", "순욱")] = {
    title = "문치와 기록",
    kind = "banquet",
    lines = {
      { speaker = "채옹", text = "어지러운 조정에서도 글과 예법을 지키는 이가 있어 희망이 있습니다." },
      { speaker = "순욱", text = "어르신의 기록이 후대 사람들에게 바른 길을 보여 줄 것입니다." },
    },
  },
  [pair_key("왕평", "장완")] = {
    title = "성도와 한중의 호흡",
    kind = "banquet",
    lines = {
      { speaker = "왕평", text = "산길과 성벽을 굳건히 지키고 있으니 안살림은 맡겨 주십시오." },
      { speaker = "장완", text = "자네 같은 충직한 장수가 전선에 있어 백성이 웃으며 농사짓소." },
    },
  },
  [pair_key("왕평", "비의")] = {
    title = "담백한 신뢰",
    kind = "banquet",
    lines = {
      { speaker = "왕평", text = "화려한 말은 서툴러도 묵묵히 제자리를 지키는 데는 자신 있습니다." },
      { speaker = "비의", text = "그런 정직한 장수야말로 촉한이 가장 아끼는 보배이지요." },
    },
  },
  [pair_key("마대", "왕평")] = {
    title = "서방의 두 기둥",
    kind = "banquet",
    lines = {
      { speaker = "마대", text = "서량의 기동력과 무당비군의 수비가 만나면 든든하지요." },
      { speaker = "왕평", text = "서로의 등을 맡길 수 있는 동지가 곁에 있어 힘이 납니다." },
    },
  },
  [pair_key("요화", "장완")] = {
    title = "노병과 재상",
    kind = "banquet",
    lines = {
      { speaker = "요화", text = "세월이 흘러도 촉을 향한 창끝은 여전히 맑습니다." },
      { speaker = "장완", text = "장군의 오랜 충절이 모든 젊은 장수의 본보기요." },
    },
  },
  [pair_key("엄안", "왕평")] = {
    title = "산악의 두 수호자",
    kind = "banquet",
    lines = {
      { speaker = "엄안", text = "촉의 험한 산길은 노장과 성실한 후배가 지키면 끄떡없소!" },
      { speaker = "왕평", text = "어르신의 굳센 기개를 이어 받아 끝까지 지키겠습니다." },
    },
  },
  [pair_key("곽회", "조인")] = {
    title = "서변과 번성의 방패",
    kind = "banquet",
    lines = {
      { speaker = "곽회", text = "가장 힘든 관문을 묵묵히 지키는 마음이 서로 같구려." },
      { speaker = "조인", text = "자효 장군의 불굴의 수비를 평생 본받고 있습니다." },
    },
  },
  [pair_key("곽회", "장합")] = {
    title = "옹주의 두 날개",
    kind = "banquet",
    lines = {
      { speaker = "곽회", text = "산악의 봉화와 유연한 기동이 맞물릴 때 서변은 흔들리지 않소." },
      { speaker = "장합", text = "함께 지켜 온 전선이기에 오늘도 마음이 놓이는구려." },
    },
  },
  [pair_key("만총", "장료")] = {
    title = "합비의 두 성벽",
    kind = "sworn_reunion",
    lines = {
      { speaker = "만총", text = "문원 장군이 밖에서 호령하고 내가 안에서 법도를 세웠지!" },
      { speaker = "장료", text = "자네 같은 든든한 동지가 있었기에 합비가 살아남았소." },
    },
  },
  [pair_key("가규", "사마의")] = {
    title = "회남의 물길",
    kind = "banquet",
    lines = {
      { speaker = "가규", text = "운하의 수위를 높여 군량이 장강까지 막힘없이 흐릅니다." },
      { speaker = "사마의", text = "양도 공의 치밀한 토목이 중원의 큰 힘이 되고 있구려." },
    },
  },
  [pair_key("종요", "순욱")] = {
    title = "법도와 예의",
    kind = "banquet",
    lines = {
      { speaker = "종요", text = "관중의 호족과 백성을 다스릴 법도를 정돈해 두었습니다." },
      { speaker = "순욱", text = "공달의 곧은 품격이 조정의 중심을 잡아 주십니다." },
    },
  },
  [pair_key("진군", "종요")] = {
    title = "제도의 완성",
    kind = "banquet",
    lines = {
      { speaker = "진군", text = "사람을 뽑는 틀과 법전이 함께 서니 나라가 한결 맑아졌소." },
      { speaker = "종요", text = "백 년을 내다보는 안목이 바로 문신의 본분이지요." },
    },
  },

  [pair_key("화흠", "진군")] = {
    title = "고요한 승계",
    kind = "banquet",
    lines = {
      { speaker = "화흠", text = "권력이 바뀔 때 백성이 놀라지 않게 하는 것이 가장 중합니다." },
      { speaker = "진군", text = "어르신의 침착한 조율 덕분에 조정이 평온합니다." },
    },
  },
  [pair_key("악진", "서황")] = {
    title = "선봉과 진형",
    kind = "banquet",
    lines = {
      { speaker = "악진", text = "가장 먼저 성벽을 오르면 뒤에서 진형을 단단히 받쳐 주시구려." },
      { speaker = "서황", text = "규율과 용맹이 함께할 때 비로소 무적의 군대가 됩니다." },
    },
  },
  [pair_key("만총", "서황")] = {
    title = "성벽과 규율",
    kind = "banquet",
    lines = {
      { speaker = "만총", text = "두 사람의 묵직한 원칙이 동남 전선을 지켜 주고 있소." },
      { speaker = "서황", text = "오늘도 빈틈없는 방비로 중원의 밤을 지켰습니다." },
    },
  },
  [pair_key("가규", "장료")] = {
    title = "수로와 선봉",
    kind = "banquet",
    lines = {
      { speaker = "가규", text = "물길이 열리니 합비의 기병들도 한결 자유롭게 움직이는구려." },
      { speaker = "장료", text = "양도 공의 정성이 삼군의 큰 날개가 되었습니다." },
    },
  },
  [pair_key("종요", "가후")] = {
    title = "노련한 두 문신",
    kind = "rival_debate",
    lines = {
      { speaker = "종요", text = "조정의 기강은 붓과 법전으로 바로잡는 법이지요." },
      { speaker = "가후", text = "때로는 보이지 않는 침묵이 법전보다 더 큰 질서를 만듭니다." },
    },
  },
  [pair_key("진군", "순욱")] = {
    title = "제도와 도리",
    kind = "banquet",
    lines = {
      { speaker = "진군", text = "천거의 틀을 바로 세우니 각지의 선비들이 안심하고 모입니다." },
      { speaker = "순욱", text = "장문 공의 뜻이 위나라 백 년의 기틀이 될 것입니다." },
    },
  },
  [pair_key("하후연", "악진")] = {
    title = "두 날쌘 선봉",
    kind = "spar",
    lines = {
      { speaker = "하후연", text = "성벽을 먼저 오르는 자와 산맥을 먼저 넘는 자가 만났군!" },
      { speaker = "악진", text = "누가 더 빠르든 승리는 조조군의 것이 아니겠소!" },
    },
  },
  [pair_key("조홍", "서황")] = {
    title = "보급과 진형",
    kind = "banquet",
    lines = {
      { speaker = "조홍", text = "군량과 무구를 넉넉히 대어 둘 테니 마음껏 진군하시오." },
      { speaker = "서황", text = "자렴 장군의 든든한 지원에 삼군이 힘을 얻습니다." },
    },
  },
  [pair_key("조창", "장료")] = {
    title = "북방과 동남의 맹장",
    kind = "spar",
    lines = {
      { speaker = "조창", text = "초원에서 달린 기병의 기세를 합비의 명장에게 보이고 싶소!" },
      { speaker = "장료", text = "황수아의 호방한 패기가 과연 소문대로구려!" },
    },
  },
  [pair_key("조식", "진군")] = {
    title = "문장과 제도",
    kind = "banquet",
    lines = {
      { speaker = "조식", text = "사람의 마음을 울리는 시가 법도의 차가움을 따뜻하게 적셔 줍니다." },
      { speaker = "진군", text = "재주와 질서가 나란히 설 때 나라의 품격이 높아지지요." },
    },
  },
  [pair_key("조예", "만총")] = {
    title = "황제와 회남의 방패",
    kind = "banquet",
    lines = {
      { speaker = "조예", text = "동남의 신성을 굳게 지켜 준 공로를 깊이 치하하오." },
      { speaker = "만총", text = "폐하의 신임에 보답해 한 치의 빈틈도 허락하지 않겠습니다." },
    },
  },
  [pair_key("조예", "곽회")] = {
    title = "서변의 신뢰",
    kind = "banquet",
    lines = {
      { speaker = "조예", text = "산맥 너머에서 옹주를 지켜 주는 장군이 있어 든든하구려." },
      { speaker = "곽회", text = "서방의 봉화가 꺼지는 날은 결코 없을 것입니다." },
    },
  },
  [pair_key("사마사", "진군")] = {
    title = "질서의 승계",
    kind = "banquet",
    lines = {
      { speaker = "사마사", text = "선배께서 세우신 인재 제도를 흔들림 없이 이어 가겠습니다." },
      { speaker = "진군", text = "제도가 사람을 지키고 사람이 나라를 지키는 법이지요." },
    },
  },
  [pair_key("사마소", "곽회")] = {
    title = "서방의 두 눈",
    kind = "banquet",
    lines = {
      { speaker = "사마소", text = "오랜 세월 촉군을 막아 낸 경험이 이제 큰 결실을 볼 때입니다." },
      { speaker = "곽회", text = "어려운 전선일수록 끝까지 침착함을 잃지 않겠습니다." },
    },
  },
  [pair_key("엄안", "마대")] = {
    title = "노장과 후배",
    kind = "banquet",
    lines = {
      { speaker = "엄안", text = "촉 땅을 지키는 기개는 나이를 가리지 않는 법이오!" },
      { speaker = "마대", text = "어르신의 꼿꼿한 뜻을 이어 끝까지 북방을 살피겠습니다." },
    },
  },
  [pair_key("요화", "관평")] = {
    title = "형주의 두 충신",
    kind = "banquet",
    lines = {
      { speaker = "요화", text = "어려운 전선에서도 서로를 믿고 지켜 온 세월이 귀하구려." },
      { speaker = "관평", text = "선배님의 변치 않는 충절을 영원히 본받겠습니다." },
    },
  },

  [pair_key("전위", "허저")] = {
    title = "쌍벽의 호위",
    kind = "spar",
    lines = {
      { speaker = "전위", text = "쌍극과 대도가 한자리에서 맞부딪치니 마당의 돌이 울리는군!" },
      { speaker = "허저", text = "하하, 힘이 제대로 뻗는구려! 한 합 더 받아 보시오!" },
    },
  },
  [pair_key("우금", "악진")] = {
    title = "기강과 돌격",
    kind = "banquet",
    lines = {
      { speaker = "우금", text = "군율이 흔들리지 않아야 선봉의 용맹도 끝까지 빛나는 법이오." },
      { speaker = "악진", text = "장군의 엄격한 정돈이 있기에 우리 군대가 난전에서도 무너지지 않습니다." },
    },
  },
  [pair_key("하후돈", "우금")] = {
    title = "오랜 진영의 버팀목",
    kind = "banquet",
    lines = {
      { speaker = "하후돈", text = "오랜 세월 북쪽과 동쪽을 오가며 함께 진을 친 공이 크구려." },
      { speaker = "우금", text = "장군께서 중심을 잡아 주시니 병사들도 흔들리지 않고 따릅니다." },
    },
  },
  [pair_key("조인", "우금")] = {
    title = "전선의 규율",
    kind = "banquet",
    lines = {
      { speaker = "조인", text = "성을 지킬 때는 물 한 방울, 군령 하나도 가볍게 넘기지 않소." },
      { speaker = "우금", text = "그 굳은 법도가 바로 수많은 공격을 막아 낸 진짜 방패였습니다." },
    },
  },
  [pair_key("유비", "미축")] = {
    title = "넉넉한 밑천",
    kind = "banquet",
    lines = {
      { speaker = "유비", text = "가장 어렵던 시절에 가산을 모두 내어준 은혜를 평생 잊지 않겠소." },
      { speaker = "미축", text = "주공의 큰 뜻이 꽃필 날을 믿었기에 한 치도 아깝지 않았습니다." },
    },
  },
  [pair_key("손건", "간옹")] = {
    title = "두 사신의 농담",
    kind = "banquet",
    lines = {
      { speaker = "손건", text = "사신으로 나갈 때만큼은 그 넉살이 큰 힘이 되는구려." },
      { speaker = "간옹", text = "어려운 판일수록 얼굴을 풀고 웃는 사람이 판을 여는 법이지요." },
    },
  },
  [pair_key("방통", "법정")] = {
    title = "촉도의 두 기책",
    kind = "rival_debate",
    lines = {
      { speaker = "방통", text = "정면으로 열리지 않는 길은 옆구리의 험로로 파고드는 것이 상책이오." },
      { speaker = "법정", text = "맞소. 빠른 결단이 늦은 완벽함보다 천하를 얻는 법이지요." },
    },
  },
  [pair_key("법정", "제갈량")] = {
    title = "강유와 유연의 호흡",
    kind = "rival_debate",
    lines = {
      { speaker = "법정", text = "때로는 매서운 한 수가 백 권의 법전보다 적을 빨리 꺾습니다." },
      { speaker = "제갈량", text = "효직의 기발한 판단이 제 꼼꼼한 질서와 만나니 나라가 든든하오." },
    },
  },
  [pair_key("하후연", "우금")] = {
    title = "서북의 군율",
    kind = "banquet",
    lines = {
      { speaker = "하후연", text = "번개처럼 달릴 때도 보급과 규율이 따라와야 승리가 온전해지지." },
      { speaker = "우금", text = "장군의 속도에 맞춰 군량과 수레가 늦지 않도록 다잡겠습니다." },
    },
  },
  [pair_key("정욱", "우금")] = {
    title = "연주의 냉철한 수비",
    kind = "banquet",
    lines = {
      { speaker = "정욱", text = "위기 속에서 흔들리지 않는 군율이 있어야 거점을 끝까지 지킬 수 있소." },
      { speaker = "우금", text = "선생의 굳건한 안목 덕분에 병사들이 두려움을 잊고 성벽을 지켰습니다." },
    },
  },
  [pair_key("순유", "만총")] = {
    title = "고요한 책사와 법관",
    kind = "banquet",
    lines = {
      { speaker = "순유", text = "겉으로 드러나지 않는 정돈이 나라의 기둥을 가장 오래 지탱하지요." },
      { speaker = "만총", text = "공달의 차분한 지략과 제 원칙이 맞물릴 때 조정이 흔들리지 않습니다." },
    },
  },
  [pair_key("제갈근", "장소")] = {
    title = "동오 문신의 두 축",
    kind = "banquet",
    lines = {
      { speaker = "제갈근", text = "밖의 사신 노릇도 안의 살림이 든든해야 빛을 발하는 법입니다." },
      { speaker = "장소", text = "자유의 온화한 성품이 안팎의 거친 바람을 부드럽게 감싸 주시는구려." },
    },
  },
  [pair_key("제갈근", "노숙")] = {
    title = "장강의 온화한 등불",
    kind = "banquet",
    lines = {
      { speaker = "제갈근", text = "싸움을 막는 말이 때로는 수만 대군보다 더 많은 백성을 살립니다." },
      { speaker = "노숙", text = "자유와 함께라면 동오의 길은 언제나 넓은 물길처럼 열려 있을 것이오." },
    },
  },
  [pair_key("가후", "정욱")] = {
    title = "침묵과 냉철의 대화",
    kind = "rival_debate",
    lines = {
      { speaker = "가후", text = "적을 꺾는 일보다 더 어려운 건 스스로의 위험을 지우는 일이지요." },
      { speaker = "정욱", text = "그 냉정한 셈법 앞에서는 어떤 조급함도 고개를 숙이게 됩니다." },
    },
  },
  [pair_key("순유", "정욱")] = {
    title = "두 원로 모사의 차",
    kind = "banquet",
    lines = {
      { speaker = "순유", text = "연주의 거친 바람을 함께 버텨 낸 세월이 벌써 오래되었구려." },
      { speaker = "정욱", text = "말수 적은 공달의 한 수 덕분에 수많은 난관을 무사히 넘겼소." },
    },
  },
  [pair_key("제갈근", "감택")] = {
    title = "강동의 맑은 두 선비",
    kind = "banquet",
    lines = {
      { speaker = "제갈근", text = "나라가 소란할수록 맑은 말씨로 마음을 가라앉히는 사람이 귀하지요." },
      { speaker = "감택", text = "자유와 함께 조정의 중심을 지킬 수 있어 늘 든든합니다." },
    },
  },

  [pair_key("감택", "장소")] = {
    title = "강동의 붓과 장부",
    kind = "banquet",
    lines = {
      { speaker = "감택", text = "장부의 작은 오차까지 바로잡아 두어야 창고가 든든합니다." },
      { speaker = "장소", text = "자네 같은 꼼꼼한 선비가 강동의 살림을 지켜 주어 마음이 놓이오." },
    },
  },
  [pair_key("감택", "노숙")] = {
    title = "수군 보급의 호흡",
    kind = "banquet",
    lines = {
      { speaker = "감택", text = "전선이 길어질수록 곡식 배 한 척의 시간이 귀해지지요." },
      { speaker = "노숙", text = "자네가 묵묵히 채워 준 군량 덕분에 장강의 물결이 흔들리지 않소." },
    },
  },
  [pair_key("장소", "정봉")] = {
    title = "원로와 노장의 대화",
    kind = "banquet",
    lines = {
      { speaker = "장소", text = "강동을 지킨 두 세대의 의리가 오늘 밤 술잔에 함께 담겼구려." },
      { speaker = "정봉", text = "나라 안팎에서 각자의 자리를 끝까지 지켜 온 보람이 있습니다." },
    },
  },
  [pair_key("육항", "제갈근")] = {
    title = "두 세대의 외교와 수비",
    kind = "banquet",
    lines = {
      { speaker = "육항", text = "선배께서 다져 놓으신 신의 덕분에 서릉의 밤도 한결 고요합니다." },
      { speaker = "제갈근", text = "젊은 도독의 침착한 수비를 보니 강동의 내일이 밝구려." },
    },
  },
  [pair_key("육손", "감택")] = {
    title = "천거의 인연",
    kind = "banquet",
    lines = {
      { speaker = "육손", text = "예전에 저를 눈여겨보아 주신 그 안목이 아직도 마음에 남아 있습니다." },
      { speaker = "감택", text = "그때도 지금도 강동을 떠받칠 큰 나무라 믿어 의심치 않았소." },
    },
  },
  [pair_key("여몽", "감택")] = {
    title = "책과 창을 잇는 인연",
    kind = "banquet",
    lines = {
      { speaker = "여몽", text = "학문을 권해 준 덕분에 전장에서도 더 먼 그림이 보이기 시작했소." },
      { speaker = "감택", text = "칼끝 위에 지혜를 얹은 장군의 변화가 온 강동을 놀라게 했지요." },
    },
  },
  [pair_key("황개", "정봉")] = {
    title = "백발의 선봉과 호걸",
    kind = "spar",
    lines = {
      { speaker = "황개", text = "나이 들었다고 노를 놓을 줄 알았나? 힘줄이 아직 팽팽하다네!" },
      { speaker = "정봉", text = "선배님의 그 패기를 곁에서 배우며 저도 끝까지 창을 쥐겠습니다!" },
    },
  },
  [pair_key("한당", "서성")] = {
    title = "오랜 물길과 새 성벽",
    kind = "banquet",
    lines = {
      { speaker = "한당", text = "손견 공 시절부터 건너온 강물을 이제 자네 같은 후배가 지키는구려." },
      { speaker = "서성", text = "선배님의 묵직한 발자취를 따라 한 치의 빈틈도 보이지 않겠습니다." },
    },
  },
  [pair_key("정보", "감녕")] = {
    title = "신중함과 호방함",
    kind = "banquet",
    lines = {
      { speaker = "정보", text = "성질이 달라도 강동을 향한 마음만큼은 한 줄기 강물처럼 같구려." },
      { speaker = "감녕", text = "하하, 노장님께서 뒤를 지켜 주시니 마음껏 노를 저을 수 있습니다!" },
    },
  },
  [pair_key("정보", "능통")] = {
    title = "대대로 이어진 충성",
    kind = "banquet",
    lines = {
      { speaker = "정보", text = "젊은 시절부터 험한 싸움을 버텨 낸 눈빛이 참으로 맑구려." },
      { speaker = "능통", text = "선배님들께서 일구신 강동을 후배로서 끝까지 지켜 내겠습니다." },
    },
  },
  [pair_key("종회", "곽회")] = {
    title = "서변의 기세와 경험",
    kind = "rival_debate",
    lines = {
      { speaker = "종회", text = "때로는 과감한 돌파가 오랜 대치의 매듭을 단번에 끊어 냅니다." },
      { speaker = "곽회", text = "빠른 발걸음만큼이나 험한 산맥의 퇴로도 함께 살피는 법이지요." },
    },
  },
  [pair_key("사마의", "만총")] = {
    title = "회남과 낙양의 저울",
    kind = "banquet",
    lines = {
      { speaker = "사마의", text = "동남의 신성이 굳건해야 낙양의 밤도 평온히 흘러가는 법이지요." },
      { speaker = "만총", text = "공의 깊은 경륜에 맞춰 법도와 성벽을 한층 단단히 다지겠습니다." },
    },
  },
  [pair_key("사마사", "곽회")] = {
    title = "서방 전선의 당부",
    kind = "banquet",
    lines = {
      { speaker = "사마사", text = "가장 거친 관문을 오랫동안 지켜 준 노고에 깊이 감사드립니다." },
      { speaker = "곽회", text = "병사의 숨결과 봉화의 불빛을 놓치지 않고 끝까지 지키겠습니다." },
    },
  },
  [pair_key("사마소", "만총")] = {
    title = "회남의 오랜 기강",
    kind = "banquet",
    lines = {
      { speaker = "사마소", text = "동남의 성벽이 흔들리지 않은 것은 모두 백녕 공의 원칙 덕분입니다." },
      { speaker = "만총", text = "누가 자리를 맡든 군율과 백성의 안녕이 먼저 서야 합니다." },
    },
  },
  [pair_key("왕평", "요화")] = {
    title = "한중의 노병과 수장",
    kind = "banquet",
    lines = {
      { speaker = "왕평", text = "오래된 전우가 성문 곁에 있어 주니 밤바람도 두렵지 않습니다." },
      { speaker = "요화", text = "장군의 단단한 수비가 촉한의 숨통을 맑게 지켜 주고 있소." },
    },
  },
  [pair_key("마대", "장완")] = {
    title = "서량 기병과 재상",
    kind = "banquet",
    lines = {
      { speaker = "마대", text = "북쪽 길의 작은 움직임까지 놓치지 않고 곧장 보고하겠습니다." },
      { speaker = "장완", text = "묵묵히 제자리를 지키는 그 충심이 조정의 큰 기둥이 되고 있소." },
    },
  },

  [pair_key("강유", "요화")] = {
    title = "북벌 길의 스승과 벗",
    kind = "banquet",
    lines = {
      { speaker = "강유", text = "어르신께서 닦아 놓으신 산길 덕분에 오늘도 북쪽을 바라봅니다." },
      { speaker = "요화", text = "기운은 예전 같지 않아도 젊은 도독의 뜻과 함께 걸어 보겠소." },
    },
  },
  [pair_key("강유", "엄안")] = {
    title = "노장의 꼿꼿한 기개",
    kind = "banquet",
    lines = {
      { speaker = "강유", text = "촉 땅을 지키는 기개가 어르신의 두 눈에 여전히 살아 있습니다." },
      { speaker = "엄안", text = "내 머리는 희어졌어도 북쪽을 향한 젊은 결단은 기꺼이 응원하겠소!" },
    },
  },
  [pair_key("조운", "엄안")] = {
    title = "백발의 두 호걸",
    kind = "banquet",
    lines = {
      { speaker = "조운", text = "나이가 들어도 물러서지 않는 기개는 서로의 거울과 같구려." },
      { speaker = "엄안", text = "자룡의 곧은 창끝과 함께라면 천 리 산길도 가볍게 넘을 듯하오!" },
    },
  },
  [pair_key("황충", "왕평")] = {
    title = "노장과 성실한 수장",
    kind = "banquet",
    lines = {
      { speaker = "황충", text = "활시위가 울릴 때마다 뒤를 받치는 든든한 방패가 있어 좋구려." },
      { speaker = "왕평", text = "어르신의 날카로운 시야를 본받아 산성을 굳게 지키겠습니다." },
    },
  },
  [pair_key("위연", "왕평")] = {
    title = "기습과 수비의 균형",
    kind = "rival_debate",
    lines = {
      { speaker = "위연", text = "때로는 험한 자오곡으로 찔러야 적의 간담을 서늘하게 할 수 있소." },
      { speaker = "왕평", text = "날카로운 창도 든든한 방패 위에서만 끝까지 힘을 쓰는 법입니다." },
    },
  },
  [pair_key("비의", "요화")] = {
    title = "평온한 조정과 노장",
    kind = "banquet",
    lines = {
      { speaker = "비의", text = "긴 세월 한결같이 창을 들어 주신 덕분에 후배들이 큰 힘을 얻습니다." },
      { speaker = "요화", text = "재상께서 나라의 살림을 잘 보살펴 주시니 마음 놓고 전선을 지킵니다." },
    },
  },
  [pair_key("장완", "엄안")] = {
    title = "촉의 원로와 재상",
    kind = "banquet",
    lines = {
      { speaker = "장완", text = "오랜 세월 험지를 지켜 주신 덕분에 성도의 봄이 한결 따뜻합니다." },
      { speaker = "엄안", text = "재상의 고요한 정치가 백성의 시름을 덜어 주어 마음이 놓이오." },
    },
  },
  [pair_key("능통", "정봉")] = {
    title = "두 세대의 강동 맹장",
    kind = "banquet",
    lines = {
      { speaker = "능통", text = "전장을 누비면서도 눈빛이 흔들리지 않는 기백이 참으로 든든하오." },
      { speaker = "정봉", text = "선배님의 그 날렵한 호흡을 본받아 한 치도 물러서지 않겠습니다." },
    },
  },
  [pair_key("장소", "육손")] = {
    title = "원로와 도독의 신뢰",
    kind = "banquet",
    lines = {
      { speaker = "장소", text = "처음엔 젊은 나이를 걱정했으나 이제는 강동의 든든한 대들보구려." },
      { speaker = "육손", text = "어르신께서 조정의 기강을 바로잡아 주신 덕분입니다." },
    },
  },
  [pair_key("장소", "여몽")] = {
    title = "배움으로 거듭난 장수",
    kind = "banquet",
    lines = {
      { speaker = "장소", text = "문무를 겸비한 장수가 되었으니 주군께서도 크게 기뻐하시리다." },
      { speaker = "여몽", text = "선배님의 쓴소리도 결국 저를 단단하게 만들어 준 약이었습니다." },
    },
  },
  [pair_key("가후", "곽회")] = {
    title = "서량과 서변의 경계",
    kind = "banquet",
    lines = {
      { speaker = "가후", text = "험한 땅을 오랫동안 지켜 내는 일은 용맹보다 신중함이 먼저지요." },
      { speaker = "곽회", text = "노련하신 공의 조언이 서방 방어의 등불이 되고 있습니다." },
    },
  },
  [pair_key("종요", "만총")] = {
    title = "낙양과 회남의 법도",
    kind = "banquet",
    lines = {
      { speaker = "종요", text = "조정의 법전과 변경의 군율이 한결같을 때 나라가 오래갑니다." },
      { speaker = "만총", text = "어르신께서 세우신 기준 덕분에 동남 전선도 흔들림이 없습니다." },
    },
  },
  [pair_key("진군", "만총")] = {
    title = "인재와 법도의 수호자",
    kind = "banquet",
    lines = {
      { speaker = "진군", text = "바른 사람을 뽑아 바른 법을 지키게 하는 것이 우리의 본분이지요." },
      { speaker = "만총", text = "장문 공의 뜻에 어긋나지 않도록 신성의 질서를 끝까지 지키겠습니다." },
    },
  },
  [pair_key("진군", "곽회")] = {
    title = "중앙과 서변의 믿음",
    kind = "banquet",
    lines = {
      { speaker = "진군", text = "먼 서변의 노고까지 조정의 기록에 또렷이 남아 있습니다." },
      { speaker = "곽회", text = "알아주는 이가 있으니 눈바람 부는 고갯길도 가볍게 오릅니다." },
    },
  },
  [pair_key("화흠", "순욱")] = {
    title = "문치의 두 갈래 길",
    kind = "rival_debate",
    lines = {
      { speaker = "화흠", text = "때로는 거친 파도를 피해 배를 온전히 보존하는 길도 필요합니다." },
      { speaker = "순욱", text = "그렇더라도 선비의 양심이라는 돛대만은 꺾이지 않아야 하지요." },
    },
  },
  [pair_key("하후돈", "만총")] = {
    title = "연주와 회남의 버팀목",
    kind = "banquet",
    lines = {
      { speaker = "하후돈", text = "가장 거친 땅마다 자네 같은 원칙주의자가 있어 마음이 놓였소." },
      { speaker = "만총", text = "장군의 묵직한 신의가 있었기에 우리 모두가 흔들리지 않았습니다." },
    },
  },
  [pair_key("조인", "만총")] = {
    title = "번성과 신성의 두 방패",
    kind = "banquet",
    lines = {
      { speaker = "조인", text = "성을 지키는 고독함을 아는 장수끼리는 말이 길지 않아도 통하지요." },
      { speaker = "만총", text = "자효 장군께서 남기신 수비의 법도를 지금도 본받고 있습니다." },
    },
  },
  [pair_key("장료", "서황")] = {
    title = "두 명장의 무언의 신뢰",
    kind = "banquet",
    lines = {
      { speaker = "장료", text = "말수가 적어도 전장에서 눈을 마주치면 뜻이 곧바로 통하는구려." },
      { speaker = "서황", text = "문원 장군과 나란히 선 날에는 어떤 대군도 두렵지 않았습니다." },
    },
  },
  [pair_key("악진", "만총")] = {
    title = "돌격과 수비의 조화",
    kind = "banquet",
    lines = {
      { speaker = "악진", text = "앞으로 나가는 발걸음도 뒤가 단단해야 끝까지 멈추지 않소." },
      { speaker = "만총", text = "장군께서 먼저 길을 열어 주시면 제가 그 성벽을 굳게 지키겠습니다." },
    },
  },
  [pair_key("조예", "종요")] = {
    title = "어전 서예의 향기",
    kind = "banquet",
    lines = {
      { speaker = "조예", text = "태부의 붓끝에 담긴 품격이 조정 전체의 거울이 됩니다." },
      { speaker = "종요", text = "폐하의 총명함이 백성의 평온으로 이어지기를 늘 기원합니다." },
    },
  },

  [pair_key("조조", "하후연")] = {
    title = "삼일 만에 천 리를",
    kind = "banquet",
    lines = {
      { speaker = "조조", text = "묘재가 달리는 곳마다 깃발이 번개처럼 먼저 꽂히는구나." },
      { speaker = "하후연", text = "승상의 명만 떨어지면 산맥도 강물도 사흘 안에 넘어 버리겠습니다!" },
    },
  },
  [pair_key("조조", "방덕")] = {
    title = "백마 장수의 결의",
    kind = "banquet",
    lines = {
      { speaker = "조조", text = "늦게 합류했으나 네 곧은 기개만큼은 옛 공신 못지않구나." },
      { speaker = "방덕", text = "지난날의 연에 매이지 않고 오직 새 주군을 위해 칼을 들겠습니다." },
    },
  },
  [pair_key("조조", "만총")] = {
    title = "법도를 지키는 눈",
    kind = "banquet",
    lines = {
      { speaker = "조조", text = "가까운 이의 청탁마저 물리치는 그 서슬이 조정의 기둥이로구나." },
      { speaker = "만총", text = "작은 사정이 큰 법을 무너뜨리지 않게 끝까지 지키겠습니다." },
    },
  },
  [pair_key("조조", "진군")] = {
    title = "나라의 백 년 기틀",
    kind = "banquet",
    lines = {
      { speaker = "조조", text = "천하가 평온해진 뒤를 미리 그리는 사람이 곁에 있어 든든하구나." },
      { speaker = "진군", text = "인재를 바르게 세우는 틀이 곧 위나라의 오랜 반석이 될 것입니다." },
    },
  },
  [pair_key("조조", "종요")] = {
    title = "관중을 다스린 붓",
    kind = "banquet",
    lines = {
      { speaker = "조조", text = "내가 동쪽을 치는 동안 관중의 마음을 붙든 공이 태산 같구나." },
      { speaker = "종요", text = "백성이 안심하고 밭을 갈게 하려는 마음이 그저 통했을 뿐입니다." },
    },
  },
  [pair_key("관우", "제갈량")] = {
    title = "형주를 맡기는 맹세",
    kind = "banquet",
    lines = {
      { speaker = "관우", text = "동쪽과 북쪽을 함께 살피라는 승상의 당부를 깊이 새기겠소." },
      { speaker = "제갈량", text = "북쪽은 조조와 맞서고 동쪽은 손권과 화친함을 잊지 말아 주십시오." },
    },
  },
  [pair_key("장비", "제갈량")] = {
    title = "호방한 창과 차분한 부채",
    kind = "banquet",
    lines = {
      { speaker = "장비", text = "처음엔 글공부하는 선비인 줄 알았더니 기막힌 수를 내는구려!" },
      { speaker = "제갈량", text = "장군의 그 우직한 충심 덕분에 촉의 전선이 흔들리지 않소." },
    },
  },
  [pair_key("관우", "방통")] = {
    title = "형주의 두 자존심",
    kind = "rival_debate",
    lines = {
      { speaker = "관우", text = "대의를 굽히는 꾀는 내 칼과 어울리지 않는 법이오." },
      { speaker = "방통", text = "허나 백성의 피를 덜 흘리는 빠른 길도 장수라면 보셔야지요." },
    },
  },
  [pair_key("유비", "장완")] = {
    title = "촉의 미래를 본 안목",
    kind = "banquet",
    lines = {
      { speaker = "유비", text = "당장의 작은 실수보다 백 리를 내다보는 그대의 그릇이 크구나." },
      { speaker = "장완", text = "주공의 너른 신임을 잊지 않고 내정과 민생을 묵묵히 다지겠습니다." },
    },
  },
  [pair_key("유비", "비의")] = {
    title = "부드러운 빛의 인재",
    kind = "banquet",
    lines = {
      { speaker = "유비", text = "문위의 온화한 말씨가 조정의 거친 바람을 가라앉혀 주는구려." },
      { speaker = "비의", text = "어디를 가든 주공의 인덕을 온전히 전하는 데 힘쓰겠습니다." },
    },
  },
  [pair_key("유비", "엄안")] = {
    title = "노장을 얻은 기쁨",
    kind = "banquet",
    lines = {
      { speaker = "유비", text = "목을 베어도 무릎 꿇지 않는 장군을 얻었으니 천 군 만마보다 든든하오!" },
      { speaker = "엄안", text = "백성을 아끼는 주군을 만났으니 남은 힘은 촉을 지키는 데 쓰겠소." },
    },
  },
  [pair_key("손책", "태사자")] = {
    title = "신정령의 호걸들",
    kind = "spar",
    lines = {
      { speaker = "손책", text = "천 리에 둘도 없는 적수를 이제는 한 깃발 아래 두었구나!" },
      { speaker = "태사자", text = "주군의 호방한 도량에 반했으니 기꺼이 강동의 선봉이 되겠소!" },
    },
  },
  [pair_key("손책", "노숙")] = {
    title = "미래를 밝히는 벗",
    kind = "banquet",
    lines = {
      { speaker = "손책", text = "장강 너머를 내다보는 그대의 안목이 참으로 통쾌하구나." },
      { speaker = "노숙", text = "주군의 불꽃 같은 패기가 강동의 새 시대를 열 것입니다." },
    },
  },
  [pair_key("원소", "원술")] = {
    title = "사세삼공의 갈라진 길",
    kind = "rival_debate",
    lines = {
      { speaker = "원소", text = "가문의 명예를 가벼이 여기니 천하의 선비가 등을 돌리는 법이다!" },
      { speaker = "원술", text = "형의 우유부단한 회의보다는 내 손의 옥새가 더 분명한 답이지." },
    },
  },
  [pair_key("원소", "공손찬")] = {
    title = "하북의 두 말발굽",
    kind = "rival_debate",
    lines = {
      { speaker = "원소", text = "기주의 너른 평야를 두고 백마만으로 버틸 수 있겠느냐!" },
      { speaker = "공손찬", text = "변방을 지켜 온 내 기병의 말발굽을 가벼이 보지 마라!" },
    },
  },
  [pair_key("원소", "문추")] = {
    title = "하북의 거센 창끝",
    kind = "banquet",
    lines = {
      { speaker = "원소", text = "황하를 건널 때마다 네 창이 가장 먼저 적의 진형을 갈랐다." },
      { speaker = "문추", text = "주군의 기치가 향하는 곳이라면 어디든 곧장 돌파하겠습니다!" },
    },
  },

  [pair_key("조조", "화흠")] = {
    title = "격변기의 두 시선",
    kind = "rival_debate",
    lines = {
      { speaker = "조조", text = "큰 물결을 건널 때는 과감히 키를 꺾을 줄 아는 배짱도 필요하다." },
      { speaker = "화흠", text = "허나 배 위의 백성이 놀라지 않게 노를 젓는 손길은 고요해야 합니다." },
    },
  },
  [pair_key("조조", "가규")] = {
    title = "회남의 운하와 국력",
    kind = "banquet",
    lines = {
      { speaker = "조조", text = "물길을 열어 군량을 대는 공이 전장의 일승 못지않게 크구나." },
      { speaker = "가규", text = "승상께서 앞을 내다보시니 제 땀방울도 값진 쓰임을 찾았습니다." },
    },
  },
  [pair_key("조조", "사마사")] = {
    title = "젊은 재상의 눈빛",
    kind = "banquet",
    lines = {
      { speaker = "조조", text = "중달의 아들이라더니 말수가 적고 눈빛이 깊구나." },
      { speaker = "사마사", text = "승상의 가르침을 거울삼아 차분히 배워 나가겠습니다." },
    },
  },
  [pair_key("관우", "마초")] = {
    title = "서량의 기백과 형주의 위엄",
    kind = "spar",
    lines = {
      { speaker = "관우", text = "금마초의 이름이 헛되지 않다는 걸 두 눈으로 보았소!" },
      { speaker = "마초", text = "운장 공의 묵직한 청룡도 앞에 저 역시 마음을 다잡았소!" },
    },
  },
  [pair_key("관우", "미축")] = {
    title = "오랜 동지의 신의",
    kind = "banquet",
    lines = {
      { speaker = "관우", text = "형님께서 가장 어려우실 때 곁을 지켜 준 은혜를 잊지 않고 있소." },
      { speaker = "미축", text = "장군의 변치 않는 의리가 있기에 촉의 기틀이 흔들리지 않습니다." },
    },
  },
  [pair_key("관우", "손건")] = {
    title = "형주와 성도를 잇는 서신",
    kind = "banquet",
    lines = {
      { speaker = "관우", text = "멀리서 소식을 전하느라 고생이 많구려. 따뜻한 차 한 잔 드시오." },
      { speaker = "손건", text = "장군의 한마디에 모든 고단함이 눈 녹듯 사라집니다." },
    },
  },
  [pair_key("관우", "간옹")] = {
    title = "탁현 시절의 웃음",
    kind = "banquet",
    lines = {
      { speaker = "관우", text = "세월이 흘러도 자네의 여유로운 웃음은 그대로구려." },
      { speaker = "간옹", text = "운장 공의 붉은 수염이 한결 더 위엄 있어 보이십니다!" },
    },
  },
  [pair_key("유비", "왕평")] = {
    title = "성실한 장수를 향한 신임",
    kind = "banquet",
    lines = {
      { speaker = "유비", text = "말이 서툴러도 묵묵히 산길을 지키는 충심이 누구보다 귀하구나." },
      { speaker = "왕평", text = "주공의 믿음에 보답해 한중의 성문을 끝까지 지켜 내겠습니다." },
    },
  },
  [pair_key("유비", "마대")] = {
    title = "서방의 굳건한 창",
    kind = "banquet",
    lines = {
      { speaker = "유비", text = "서량의 매서운 바람을 뚫고 와 촉을 받쳐 주어 고맙구려." },
      { speaker = "마대", text = "주공의 명이라면 험한 북방 길도 마다하지 않겠습니다." },
    },
  },
  [pair_key("유비", "관평")] = {
    title = "대의를 잇는 젊은 기둥",
    kind = "banquet",
    lines = {
      { speaker = "유비", text = "아비의 뜻을 고스란히 품은 너를 보니 마음이 참으로 든든하다." },
      { speaker = "관평", text = "백부님의 가르침을 따라 끝까지 충의를 지키겠습니다." },
    },
  },
  [pair_key("손책", "여몽")] = {
    title = "강동의 젊은 싹",
    kind = "banquet",
    lines = {
      { speaker = "손책", text = "어린 나이에 이토록 눈빛이 또렷하니 앞날이 크게 기대되는구나!" },
      { speaker = "여몽", text = "주군의 기대에 부응해 문무를 두루 익히는 장수가 되겠습니다." },
    },
  },
  [pair_key("손책", "감녕")] = {
    title = "장강 호걸들의 첫 인사",
    kind = "spar",
    lines = {
      { speaker = "손책", text = "소문으로 듣던 금방울의 기세가 과연 강물처럼 거세구나!" },
      { speaker = "감녕", text = "호방한 주군을 만났으니 이제 마음껏 물길을 누벼 보겠습니다!" },
    },
  },
  [pair_key("손견", "주유")] = {
    title = "강동 영웅과 젊은 인재",
    kind = "banquet",
    lines = {
      { speaker = "손견", text = "백부의 곁에 자네 같은 영재가 있으니 강동의 내일이 밝구나." },
      { speaker = "주유", text = "어르신의 불굴의 기개를 본받아 장강을 지켜 내겠습니다." },
    },
  },
  [pair_key("손견", "노숙")] = {
    title = "먼 미래를 품은 호걸",
    kind = "banquet",
    lines = {
      { speaker = "손견", text = "칼날보다 멀리 내다보는 그대의 눈빛이 참으로 믿음직하구나." },
      { speaker = "노숙", text = "선봉의 패기와 큰 판을 읽는 지혜가 함께할 때 대업이 열립니다." },
    },
  },
  [pair_key("원소", "유표")] = {
    title = "두 종실의 오랜 인연",
    kind = "rival_debate",
    lines = {
      { speaker = "원소", text = "기주와 형주가 손을 잡으면 중원의 형세가 달라질 것이오." },
      { speaker = "유표", text = "싸움을 넓히기보다 강변 백성의 평온을 지키는 일이 먼저입니다." },
    },
  },
  [pair_key("원소", "여포")] = {
    title = "하북과 방천화극",
    kind = "rival_debate",
    lines = {
      { speaker = "원소", text = "천하의 용맹도 한곳에 마음을 두지 않으면 바람 앞의 등불이다." },
      { speaker = "여포", text = "말만 앞세우는 회의보다는 내 손의 창이 훨씬 솔직하지!" },
    },
  },

  [pair_key("원술", "유표")] = {
    title = "형주를 사이에 둔 신경전",
    kind = "rival_debate",
    lines = {
      { speaker = "원술", text = "남양의 곡식과 형주의 물길을 내어준다면 크게 후대하겠소." },
      { speaker = "유표", text = "욕심으로 세운 명분에는 강변의 백성도 따르지 않을 것이오." },
    },
  },
  [pair_key("원소", "진궁")] = {
    title = "지모와 망설임의 대화",
    kind = "rival_debate",
    lines = {
      { speaker = "원소", text = "과감히 찌를 때와 멈출 때를 가르는 안목이 그리 쉬운 일은 아니오." },
      { speaker = "진궁", text = "기회는 망설이는 동안 바람처럼 달아나는 법입니다." },
    },
  },
  [pair_key("원소", "고순")] = {
    title = "함진영의 침묵한 위엄",
    kind = "banquet",
    lines = {
      { speaker = "원소", text = "말수가 적으나 그대가 이끄는 진형은 반석처럼 단단하구나." },
      { speaker = "고순", text = "명령의 무게가 바를 때 병사의 발걸음도 흔들리지 않습니다." },
    },
  },
  [pair_key("여포", "마등")] = {
    title = "서방 두 기병장의 자부심",
    kind = "spar",
    lines = {
      { speaker = "여포", text = "천하에 내 적토마보다 빠른 말은 없다 들었소!" },
      { speaker = "마등", text = "서량의 거친 바람 속에서 자란 준마들도 만만치 않을 것이오!" },
    },
  },
  [pair_key("원소", "마등")] = {
    title = "하북과 서량의 먼 연대",
    kind = "banquet",
    lines = {
      { speaker = "원소", text = "동쪽과 서쪽에서 서로 소식을 전한다면 중원도 한결 안정되리라." },
      { speaker = "마등", text = "신의가 있는 벗이라면 천 리 산길도 기꺼이 달려가겠소." },
    },
  },
  [pair_key("원소", "한수")] = {
    title = "서방의 오래된 경륜",
    kind = "rival_debate",
    lines = {
      { speaker = "원소", text = "험한 땅을 오래 지켜 온 그대의 안목이 남다르구나." },
      { speaker = "한수", text = "난세에서는 큰소리보다 끝까지 살아남는 셈법이 귀하지요." },
    },
  },
  [pair_key("원술", "공손찬")] = {
    title = "북과 남의 맞수 연대",
    kind = "banquet",
    lines = {
      { speaker = "원술", text = "하북의 원소를 견제하는 일은 우리 둘 모두에게 이로운 판이오." },
      { speaker = "공손찬", text = "말보다 먼저 기병을 움직여 그대의 뜻이 진심인지 보겠소." },
    },
  },
  [pair_key("원술", "안량")] = {
    title = "하북 선봉을 향한 견제",
    kind = "rival_debate",
    lines = {
      { speaker = "원술", text = "형님의 그늘 아래서 칼을 휘두르는 것이 아깝지 않느냐?" },
      { speaker = "안량", text = "장수의 자리는 주군과의 신의 위에 서는 법이오." },
    },
  },
  [pair_key("관우", "위연")] = {
    title = "형주와 한중의 두 칼",
    kind = "rival_debate",
    lines = {
      { speaker = "관우", text = "용맹이 앞설수록 군율과 대의를 잊지 말아야 하는 법이오." },
      { speaker = "위연", text = "결과로 보여 드리는 것이 내 방식이니 지켜봐 주십시오." },
    },
  },
  [pair_key("관우", "왕평")] = {
    title = "성실한 수비장을 보는 눈",
    kind = "banquet",
    lines = {
      { speaker = "관우", text = "화려한 말보다 묵묵히 성문을 지키는 기개가 참으로 귀하구려." },
      { speaker = "왕평", text = "운장 공의 엄정한 풍모를 늘 마음속의 본보기로 삼고 있습니다." },
    },
  },
  [pair_key("관우", "마대")] = {
    title = "서방 전우의 인사",
    kind = "banquet",
    lines = {
      { speaker = "관우", text = "형주와 서량에서 각자 버텨 온 세월이 오늘 만나는구려." },
      { speaker = "마대", text = "운장 공의 명성이 병사들의 등뼈를 바로 세워 줍니다." },
    },
  },
  [pair_key("관우", "장완")] = {
    title = "재상을 향한 묵직한 신임",
    kind = "banquet",
    lines = {
      { speaker = "관우", text = "성도의 살림을 고요히 지탱해 주는 그대의 노고가 크구려." },
      { speaker = "장완", text = "장군께서 전선을 막아 주시니 백성이 웃으며 농사를 짓습니다." },
    },
  },
  [pair_key("관우", "비의")] = {
    title = "부드러운 사신을 맞으며",
    kind = "banquet",
    lines = {
      { speaker = "관우", text = "멀리서 찾아온 자네의 밝은 얼굴이 진영을 환하게 해 주는구려." },
      { speaker = "비의", text = "장군의 위엄 덕분에 사신 길도 한결 든든했습니다." },
    },
  },
  [pair_key("손견", "손권")] = {
    title = "아비의 기개와 아들의 안목",
    kind = "banquet",
    lines = {
      { speaker = "손견", text = "칼을 쥔 손보다 먼저 사람의 마음을 살필 줄 아는구나." },
      { speaker = "손권", text = "아버님께서 여신 강동의 물길을 끝까지 지켜 내겠습니다." },
    },
  },
  [pair_key("손견", "감녕")] = {
    title = "강동의 두 사나운 물결",
    kind = "spar",
    lines = {
      { speaker = "손견", text = "기세가 강물처럼 거센 걸 보니 강동의 큰 기둥이 되겠구나!" },
      { speaker = "감녕", text = "맹호의 명성 앞에 저도 온힘을 다해 겨루어 보겠습니다!" },
    },
  },
  [pair_key("손견", "태사자")] = {
    title = "두 명궁의 호방한 만남",
    kind = "spar",
    lines = {
      { speaker = "손견", text = "활시위가 울리는 소리에 헛됨이 없으니 참으로 통쾌하구나!" },
      { speaker = "태사자", text = "어르신의 담대한 기백이 온 진영에 힘이 됩니다!" },
    },
  },

  [pair_key("손견", "여몽")] = {
    title = "강동의 옛 맹호와 젊은 재목",
    kind = "banquet",
    lines = {
      { speaker = "손견", text = "눈빛에 맑은 뜻이 서려 있으니 훗날 큰 장수가 되겠구나." },
      { speaker = "여몽", text = "어르신의 담대한 기개를 잊지 않고 강동을 지키겠습니다." },
    },
  },
  [pair_key("손견", "육손")] = {
    title = "두 세대를 잇는 강동의 기둥",
    kind = "banquet",
    lines = {
      { speaker = "손견", text = "젊은 선비의 눈빛이 이토록 차분하고 깊을 줄이야!" },
      { speaker = "육손", text = "어르신께서 닦으신 강동의 터전을 끝까지 굳게 보전하겠습니다." },
    },
  },
  [pair_key("손견", "육항")] = {
    title = "장강에 이어진 불굴의 혈맥",
    kind = "banquet",
    lines = {
      { speaker = "손견", text = "긴 세월이 흘러도 강동을 지키는 정신은 한결같구려." },
      { speaker = "육항", text = "선대 영웅들의 이름에 부끄럽지 않은 도독이 되겠습니다." },
    },
  },
  [pair_key("손견", "능통")] = {
    title = "물길을 달리는 호방한 후배",
    kind = "spar",
    lines = {
      { speaker = "손견", text = "움직임이 거침없는 걸 보니 파도를 타는 장수답구나!" },
      { speaker = "능통", text = "맹호의 명성 앞에 온힘을 다해 한 합을 올려 보겠습니다!" },
    },
  },
  [pair_key("손견", "황개")] = {
    title = "백발의 노장과 옛 주군",
    kind = "banquet",
    lines = {
      { speaker = "손견", text = "가장 험한 싸움마다 네가 내 곁에서 방패를 들어 주었다." },
      { speaker = "황개", text = "주군께서 앞장서시면 이 노장도 끝까지 노를 젓겠습니다." },
    },
  },
  [pair_key("손견", "정보")] = {
    title = "장사 시절부터 함께한 벗",
    kind = "banquet",
    lines = {
      { speaker = "손견", text = "우리가 처음 깃발을 올리던 날의 바람이 아직도 생생하구나." },
      { speaker = "정보", text = "주군의 뜻이 강동 여섯 군에 뿌리내리도록 끝까지 돕겠습니다." },
    },
  },
  [pair_key("손견", "한당")] = {
    title = "오랜 세월의 묵묵한 충절",
    kind = "banquet",
    lines = {
      { speaker = "손견", text = "화려한 말보다 묵직한 발걸음으로 곁을 지켜 주어 고맙구려." },
      { speaker = "한당", text = "주군과 함께 건너온 강물이 제 평생의 자랑입니다." },
    },
  },
  [pair_key("손견", "주태")] = {
    title = "말없이 막아 선 강철의 등",
    kind = "banquet",
    lines = {
      { speaker = "손견", text = "아무 말 없이 칼을 쥐고 서 있는 모습에서 큰 믿음이 느껴지는구나." },
      { speaker = "주태", text = "주군의 등 뒤만은 어떤 적에게도 내어주지 않겠습니다." },
    },
  },
  [pair_key("조조", "조예")] = {
    title = "조씨 가문의 먼 내일",
    kind = "banquet",
    lines = {
      { speaker = "조조", text = "눈빛이 또렷하고 말에 절도가 있으니 뒷날이 참으로 기대된다." },
      { speaker = "조예", text = "할아버님께서 일구신 중원의 기강을 끝까지 지키겠습니다." },
    },
  },
  [pair_key("조조", "사마소")] = {
    title = "젊은 모사의 고요한 계산",
    kind = "banquet",
    lines = {
      { speaker = "조조", text = "형을 닮아 조급하지 않고 판 전체를 읽으려 하는구나." },
      { speaker = "사마소", text = "승상의 웅대한 안목을 본받아 차분히 배우겠습니다." },
    },
  },
  [pair_key("조비", "조예")] = {
    title = "황제의 자리에 전하는 당부",
    kind = "banquet",
    lines = {
      { speaker = "조비", text = "옥좌의 무게는 화려함이 아니라 백성의 숨결을 살피는 일이다." },
      { speaker = "조예", text = "아버님의 가르침을 따라 변방과 조정의 균형을 지키겠습니다." },
    },
  },
  [pair_key("조비", "조홍")] = {
    title = "원로 종친을 향한 예우",
    kind = "banquet",
    lines = {
      { speaker = "조비", text = "선친을 위해 말을 내어주신 그 은혜를 조정이 잊지 않고 있소." },
      { speaker = "조홍", text = "폐하께서 중원의 평온을 오래 지켜 주시기를 바랍니다." },
    },
  },
  [pair_key("조비", "조인")] = {
    title = "번성을 지켜 낸 대장군",
    kind = "banquet",
    lines = {
      { speaker = "조비", text = "어려운 전선마다 가장 먼저 달려가 주신 노고가 크구려." },
      { speaker = "조인", text = "폐하의 신임이 있으니 어떤 성문도 흔들림 없이 지키겠습니다." },
    },
  },
  [pair_key("조비", "하후돈")] = {
    title = "선대의 기둥에게 올리는 잔",
    kind = "banquet",
    lines = {
      { speaker = "조비", text = "가장 험했던 세월을 견뎌 주신 숙부의 충절을 깊이 공경하오." },
      { speaker = "하후돈", text = "이제는 젊은 세대가 그 든든한 터전을 더욱 넓혀 주길 바라오." },
    },
  },
  [pair_key("조비", "장료")] = {
    title = "합비의 전설을 기리며",
    kind = "banquet",
    lines = {
      { speaker = "조비", text = "문원 장군의 이름만 들어도 강동의 밤이 조용해진다고 들었소." },
      { speaker = "장료", text = "병사들이 한마음으로 믿어 준 덕분에 살아남았을 뿐입니다." },
    },
  },
  [pair_key("조비", "장합")] = {
    title = "노장의 유연한 지략",
    kind = "banquet",
    lines = {
      { speaker = "조비", text = "변방이 소란할수록 준예 장군 같은 노련한 손길이 귀하구려." },
      { speaker = "장합", text = "명만 내려 주시면 언제든 험한 산길을 열어 보이겠습니다." },
    },
  },

  [pair_key("조비", "서황")] = {
    title = "단정한 진영을 기리며",
    kind = "banquet",
    lines = {
      { speaker = "조비", text = "공명 장군의 진형은 한 치의 흐트러짐도 없어 백성의 귀감이 되오." },
      { speaker = "서황", text = "폐하의 신뢰를 받으니 오늘도 병사들과 군율을 굳건히 지키겠습니다." },
    },
  },
  [pair_key("조비", "악진")] = {
    title = "선봉의 용맹에 바치는 잔",
    kind = "banquet",
    lines = {
      { speaker = "조비", text = "성벽을 가장 먼저 오르던 그 기백이 아직도 중원의 전설이오." },
      { speaker = "악진", text = "선대 승상과 폐하의 믿음에 보답하고자 앞장섰을 뿐입니다." },
    },
  },
  [pair_key("조비", "우금")] = {
    title = "군율의 무게를 묻다",
    kind = "banquet",
    lines = {
      { speaker = "조비", text = "군령을 바로 세운 세월은 어떤 공적보다 가볍지 않은 법이오." },
      { speaker = "우금", text = "제 자리를 묵묵히 지켜 나라의 법도를 받드는 것이 본분입니다." },
    },
  },
  [pair_key("조비", "하후연")] = {
    title = "서방의 번개를 기리며",
    kind = "banquet",
    lines = {
      { speaker = "조비", text = "사흘 만에 산맥을 넘던 숙부의 속도를 후배들이 본받고 있소." },
      { speaker = "하후연", text = "명령이 떨어지면 언제든 먼저 말을 몰아 길을 열겠습니다." },
    },
  },
  [pair_key("조비", "방덕")] = {
    title = "흔들리지 않는 충절의 예",
    kind = "banquet",
    lines = {
      { speaker = "조비", text = "번성 앞에서 보여 준 기개는 위나라의 귀한 귀감이오." },
      { speaker = "방덕", text = "어려운 전선일수록 먼저 나서서 제 몫을 다하겠습니다." },
    },
  },
  [pair_key("조비", "만총")] = {
    title = "법도와 성벽의 수호자",
    kind = "banquet",
    lines = {
      { speaker = "조비", text = "동남의 신성을 지켜 준 백녕의 원칙이 나라를 든든히 하오." },
      { speaker = "만총", text = "권세보다 법도를 앞세우는 마음만은 끝까지 변치 않겠습니다." },
    },
  },
  [pair_key("조비", "곽회")] = {
    title = "옹주의 묵직한 버팀목",
    kind = "banquet",
    lines = {
      { speaker = "조비", text = "산 너머의 거친 바람을 막아 주는 장군 덕분에 마음이 놓이오." },
      { speaker = "곽회", text = "서방 봉화의 불빛이 꺼지는 일은 결코 없을 것입니다." },
    },
  },
  [pair_key("조비", "등애")] = {
    title = "둔전과 산악의 젊은 안목",
    kind = "banquet",
    lines = {
      { speaker = "조비", text = "작은 밭의 곡식까지 챙기는 성실함이 큰 승리의 밑천이오." },
      { speaker = "등애", text = "폐하의 뜻을 받들어 묵묵히 험지를 개척해 나가겠습니다." },
    },
  },
  [pair_key("조비", "가규")] = {
    title = "회남 수로의 큰 공로",
    kind = "banquet",
    lines = {
      { speaker = "조비", text = "물길을 열어 보급을 이은 그대의 땀방울을 조정이 잊지 않겠소." },
      { speaker = "가규", text = "백성과 삼군이 함께 숨 쉴 수 있는 길을 계속 넓히겠습니다." },
    },
  },
  [pair_key("유비", "손건")] = {
    title = "오랜 사신의 고요한 노고",
    kind = "banquet",
    lines = {
      { speaker = "유비", text = "먼 길마다 화친과 신의를 전해 준 공유 덕분에 숨통이 트였소." },
      { speaker = "손건", text = "주공의 인덕이 있는 곳이니 어디를 가든 문이 열렸습니다." },
    },
  },
  [pair_key("유비", "요화")] = {
    title = "한결같은 충신의 발걸음",
    kind = "banquet",
    lines = {
      { speaker = "유비", text = "어려울 때나 평온할 때나 변함없이 창을 들어 주어 고맙구려." },
      { speaker = "요화", text = "주공께서 여신 이 길을 늙는 날까지 묵묵히 걸어가겠습니다." },
    },
  },
  [pair_key("장비", "황충")] = {
    title = "두 노익장의 호방한 웃음",
    kind = "spar",
    lines = {
      { speaker = "장비", text = "한 승부 겨루어 보니 어르신의 활시위가 과연 매섭구려!" },
      { speaker = "황충", text = "익덕 장군의 호방한 기세 덕분에 내 어깨도 젊어진 듯하오!" },
    },
  },
  [pair_key("손견", "장소")] = {
    title = "원로의 곧은 충언",
    kind = "banquet",
    lines = {
      { speaker = "손견", text = "싸움을 좋아하는 나를 다잡아 줄 선비가 꼭 필요했소." },
      { speaker = "장소", text = "강동의 백성을 아끼시는 마음이 곧 큰 나라의 뿌리가 됩니다." },
    },
  },
  [pair_key("손견", "장굉")] = {
    title = "강동을 그리는 고요한 붓",
    kind = "banquet",
    lines = {
      { speaker = "손견", text = "장강 너머의 질서를 미리 그려 준 안목이 참으로 깊구려." },
      { speaker = "장굉", text = "용맹과 예법이 나란히 설 때 강동은 흔들리지 않습니다." },
    },
  },
  [pair_key("손견", "서성")] = {
    title = "강변 성벽의 젊은 수호자",
    kind = "banquet",
    lines = {
      { speaker = "손견", text = "물안개 속에 지혜를 숨긴 솜씨가 참으로 놀랍구나." },
      { speaker = "서성", text = "선대의 기개를 본받아 장강의 물길을 굳게 지키겠습니다." },
    },
  },
  [pair_key("손견", "정봉")] = {
    title = "눈보라를 가르는 강동 호걸",
    kind = "spar",
    lines = {
      { speaker = "손견", text = "담력이 크고 움직임이 가벼우니 훗날 큰 공을 세우겠구나!" },
      { speaker = "정봉", text = "맹호의 명성 앞에 저도 온힘을 다해 보겠습니다!" },
    },
  },

  [pair_key("조예", "하후돈")] = {
    title = "선대의 기둥을 기리며",
    kind = "banquet",
    lines = {
      { speaker = "조예", text = "가장 거친 세월을 버텨 주신 숙부의 뜻을 늘 기억하오." },
      { speaker = "하후돈", text = "폐하께서 백성을 넉넉히 살피신다면 더 바랄 것이 없습니다." },
    },
  },
  [pair_key("조예", "하후연")] = {
    title = "서방의 번개 같은 무훈",
    kind = "banquet",
    lines = {
      { speaker = "조예", text = "삼일 만에 고개를 넘던 그 기세가 위나라의 자랑이오." },
      { speaker = "하후연", text = "언제든 명만 내려 주시면 가장 먼저 길을 열겠습니다." },
    },
  },
  [pair_key("조예", "장료")] = {
    title = "합비의 수호신을 맞으며",
    kind = "banquet",
    lines = {
      { speaker = "조예", text = "동남의 바람이 거세도 장군의 이름 하나로 마음이 놓이오." },
      { speaker = "장료", text = "폐하의 신임에 보답해 한 치도 물러서지 않겠습니다." },
    },
  },
  [pair_key("조예", "장합")] = {
    title = "노장의 유연한 병법",
    kind = "banquet",
    lines = {
      { speaker = "조예", text = "서방의 거친 산맥을 지킬 사람은 준예 장군뿐이라 믿소." },
      { speaker = "장합", text = "형세에 맞추어 막고 찌르며 관문을 지켜 내겠습니다." },
    },
  },
  [pair_key("조예", "서황")] = {
    title = "고요한 군영의 표본",
    kind = "banquet",
    lines = {
      { speaker = "조예", text = "공명 장군의 단정한 진영을 보면 온 조정의 마음이 가라앉소." },
      { speaker = "서황", text = "규율과 절제로 오늘도 병사들을 바르게 이끌겠습니다." },
    },
  },
  [pair_key("조예", "악진")] = {
    title = "선봉의 불굴의 발걸음",
    kind = "banquet",
    lines = {
      { speaker = "조예", text = "험한 성벽마다 가장 먼저 발을 디딘 용맹을 깊이 기리오." },
      { speaker = "악진", text = "선대부터 지켜 온 중원의 이름을 끝까지 빛내겠습니다." },
    },
  },
  [pair_key("조예", "조인")] = {
    title = "번성을 지킨 대장군",
    kind = "banquet",
    lines = {
      { speaker = "조예", text = "위태로운 성벽을 홀로 버텨 낸 그 어깨에 깊이 감사하오." },
      { speaker = "조인", text = "폐하의 뜻을 받들어 변방의 성문을 굳건히 지키겠습니다." },
    },
  },
  [pair_key("조예", "조홍")] = {
    title = "원로 종친의 오랜 헌신",
    kind = "banquet",
    lines = {
      { speaker = "조예", text = "가문이 어려울 때마다 기둥이 되어 주신 노고가 크구려." },
      { speaker = "조홍", text = "젊은 폐하께서 중원의 평화를 오래 이어 주시기를 빕니다." },
    },
  },
  [pair_key("조예", "등애")] = {
    title = "둔전을 일군 젊은 선비",
    kind = "banquet",
    lines = {
      { speaker = "조예", text = "척박한 땅에서 곡식을 길어 올린 그 성실함이 귀하오." },
      { speaker = "등애", text = "폐하의 안목에 보답해 더 먼 길까지 묵묵히 걸어가겠습니다." },
    },
  },
  [pair_key("조예", "가규")] = {
    title = "회남 수로의 큰 공적",
    kind = "banquet",
    lines = {
      { speaker = "조예", text = "물길을 열어 보급을 이은 공로는 전장의 승리 못지않구려." },
      { speaker = "가규", text = "앞으로도 수문과 창고를 빈틈없이 돌보겠습니다." },
    },
  },
  [pair_key("손책", "서성")] = {
    title = "장강의 젊은 수비장",
    kind = "banquet",
    lines = {
      { speaker = "손책", text = "강변의 갈대와 안개까지 병법으로 쓸 줄 아는 재주구나!" },
      { speaker = "서성", text = "주군의 패기가 꺾이지 않도록 강변을 굳게 지키겠습니다." },
    },
  },
  [pair_key("손책", "정봉")] = {
    title = "강동의 매서운 단도",
    kind = "spar",
    lines = {
      { speaker = "손책", text = "몸놀림이 바람처럼 가벼우니 훗날 큰 호걸이 되겠구나!" },
      { speaker = "정봉", text = "소패왕의 호방한 기세를 곁에서 마음껏 배우겠습니다!" },
    },
  },
  [pair_key("손책", "장소")] = {
    title = "원로의 곧은 간언",
    kind = "banquet",
    lines = {
      { speaker = "손책", text = "내가 앞만 보고 달릴 때 옆에서 고삐를 잡아 주는 이가 필요했소." },
      { speaker = "장소", text = "강동의 평안을 위해 언제든 바른 말씀을 올리겠습니다." },
    },
  },
  [pair_key("손책", "장굉")] = {
    title = "예법과 전략의 동행",
    kind = "banquet",
    lines = {
      { speaker = "손책", text = "칼을 뽑을 때보다 거둘 때를 더 잘 아는 그대의 안목이 귀하오." },
      { speaker = "장굉", text = "강동 여섯 군의 질서를 차분히 세워 나가겠습니다." },
    },
  },
  [pair_key("손책", "제갈근")] = {
    title = "강동 외교의 맑은 얼굴",
    kind = "banquet",
    lines = {
      { speaker = "손책", text = "부드러운 미소 속에 굳은 신의가 서 있으니 참으로 든든하오." },
      { speaker = "제갈근", text = "주군의 뜻이 사방에 바르게 전해지도록 힘쓰겠습니다." },
    },
  },
  [pair_key("손책", "감택")] = {
    title = "장부를 지키는 꼼꼼한 손",
    kind = "banquet",
    lines = {
      { speaker = "손책", text = "창고의 곡식 한 톨까지 챙겨 주니 마음 놓고 출진할 수 있소!" },
      { speaker = "감택", text = "묵묵히 뒤를 받쳐 강동의 살림을 굳게 지키겠습니다." },
    },
  },
  [pair_key("조운", "마대")] = {
    title = "서방과 북방의 두 창",
    kind = "banquet",
    lines = {
      { speaker = "조운", text = "티 나지 않는 곳에서 늘 묵묵히 제자리를 지켜 주어 고맙구려." },
      { speaker = "마대", text = "자룡 장군의 흔들리지 않는 절개를 평생 본받고 있습니다." },
    },
  },
  [pair_key("조운", "요화")] = {
    title = "오래된 두 충신의 술잔",
    kind = "banquet",
    lines = {
      { speaker = "조운", text = "세월이 흘러도 촉을 향한 눈빛이 변치 않으니 참으로 든든하오." },
      { speaker = "요화", text = "선배님의 그 곧은 창끝이 젊은 병사들의 등불이 됩니다." },
    },
  },
  [pair_key("조운", "장완")] = {
    title = "문무가 나눈 조용한 신뢰",
    kind = "banquet",
    lines = {
      { speaker = "조운", text = "재상께서 후방을 맑게 지켜 주시니 전선에서도 안심이 됩니다." },
      { speaker = "장완", text = "장군께서 백성을 아껴 주시는 마음이 곧 나라의 기틀이지요." },
    },
  },
  [pair_key("조운", "비의")] = {
    title = "부드러운 미소와 곧은 창",
    kind = "banquet",
    lines = {
      { speaker = "조운", text = "먼 길을 오가며 조정의 화합을 지켜 주는 노고가 크구려." },
      { speaker = "비의", text = "자룡 장군의 맑은 명성 덕분에 외교 길도 한결 가볍습니다." },
    },
  },

  [pair_key("조운", "왕평")] = {
    title = "성실한 두 수호자",
    kind = "banquet",
    lines = {
      { speaker = "조운", text = "한중의 험한 성벽을 묵묵히 지키는 모습에서 큰 믿음이 느껴지오." },
      { speaker = "왕평", text = "자룡 장군의 군율을 거울삼아 밤낮으로 성문을 살피겠습니다." },
    },
  },
  [pair_key("조운", "강유")] = {
    title = "북벌의 뜻을 잇는 계승",
    kind = "banquet",
    lines = {
      { speaker = "조운", text = "젊은 도독의 눈빛 속에 선대의 맑은 뜻이 살아 있구나." },
      { speaker = "강유", text = "자룡 장군의 용기와 신중함을 함께 배우며 북쪽을 바라보겠습니다." },
    },
  },
  [pair_key("조운", "미축")] = {
    title = "오랜 세월의 묵묵한 의리",
    kind = "banquet",
    lines = {
      { speaker = "조운", text = "가장 힘들던 시절부터 가산을 털어 준 은혜가 큽니다." },
      { speaker = "미축", text = "장군께서 백성과 주공을 지켜 주신 덕에 오늘이 있습니다." },
    },
  },
  [pair_key("조운", "손건")] = {
    title = "사신과 호위장의 차 한 잔",
    kind = "banquet",
    lines = {
      { speaker = "조운", text = "먼 길마다 신의를 전해 준 공유의 노고를 깊이 아오." },
      { speaker = "손건", text = "자룡 장군께서 뒤를 지켜 주시니 사신 길도 든든했습니다." },
    },
  },
  [pair_key("조운", "간옹")] = {
    title = "탁현 시절의 맑은 웃음",
    kind = "banquet",
    lines = {
      { speaker = "조운", text = "전쟁터에서도 웃음을 잃지 않는 여유가 참으로 귀하구려." },
      { speaker = "간옹", text = "자룡 장군 앞에서는 저도 다리를 조금만 뻗어야지요!" },
    },
  },
  [pair_key("조운", "위연")] = {
    title = "단정함과 거침없음의 조화",
    kind = "rival_debate",
    lines = {
      { speaker = "조운", text = "날카로운 기습도 병사의 안전과 군율 위에 서야 빛나는 법이오." },
      { speaker = "위연", text = "자룡 장군의 곧은 충언을 깊이 새겨 두겠습니다." },
    },
  },
  [pair_key("조운", "법정")] = {
    title = "촉 땅의 신중함과 결단",
    kind = "rival_debate",
    lines = {
      { speaker = "조운", text = "서둘러 얻은 땅보다 백성이 기뻐하는 땅이 오래가는 법이지요." },
      { speaker = "법정", text = "때로는 매서운 결단이 백성의 피를 더 빨리 멈추기도 합니다." },
    },
  },
  [pair_key("조운", "방통")] = {
    title = "봉추와 상산의 짧은 대화",
    kind = "banquet",
    lines = {
      { speaker = "조운", text = "기발한 안목이 촉의 앞길을 활짝 열어 주었습니다." },
      { speaker = "방통", text = "자룡 장군의 굳은 절개야말로 촉한이 잃지 말아야 할 뿌리지요." },
    },
  },
  [pair_key("조운", "관평")] = {
    title = "두 세대의 맑은 충심",
    kind = "banquet",
    lines = {
      { speaker = "조운", text = "부친의 기개를 닮아 언제나 단정하고 굳세구나." },
      { speaker = "관평", text = "자룡 장군의 침착한 창법을 본받고 싶습니다." },
    },
  },
  [pair_key("조운", "주창")] = {
    title = "험한 산길의 든든한 동행",
    kind = "banquet",
    lines = {
      { speaker = "조운", text = "묵묵히 짐을 나누어 지는 충심이 참으로 미덥구려." },
      { speaker = "주창", text = "자룡 장군과 함께라면 천 리 산길도 가볍게 넘겠습니다!" },
    },
  },
  [pair_key("마초", "왕평")] = {
    title = "서량 기병과 한중 방패",
    kind = "banquet",
    lines = {
      { speaker = "마초", text = "성문을 묵묵히 지키는 장수가 있어 기병도 마음껏 달릴 수 있소." },
      { speaker = "왕평", text = "장군의 위엄이 국경 밖까지 울려 퍼져 큰 힘이 됩니다." },
    },
  },
  [pair_key("마초", "요화")] = {
    title = "노병과 서량 맹장의 인사",
    kind = "banquet",
    lines = {
      { speaker = "마초", text = "오랜 세월 한결같이 창을 들어 온 충절을 존경하오." },
      { speaker = "요화", text = "장군의 호쾌한 기백이 젊은 장수들의 사기를 띄워 줍니다." },
    },
  },
  [pair_key("마초", "강유")] = {
    title = "서량과 천수의 두 창",
    kind = "banquet",
    lines = {
      { speaker = "마초", text = "양주 출신의 젊은 도독을 보니 내 고향 바람이 생각나는구려." },
      { speaker = "강유", text = "선배님의 굳은 기개를 이어 받아 북방을 지켜 내겠습니다." },
    },
  },
  [pair_key("마초", "장완")] = {
    title = "재상과 맹장의 조용한 화답",
    kind = "banquet",
    lines = {
      { speaker = "마초", text = "후방의 곡식을 챙겨 주신 덕분에 기병도 굶지 않았소." },
      { speaker = "장완", text = "장군께서 서방을 굳게 지켜 주시니 백성이 안심합니다." },
    },
  },
  [pair_key("마초", "비의")] = {
    title = "부드러운 사신과 금마초",
    kind = "banquet",
    lines = {
      { speaker = "마초", text = "말씨가 부드러워도 속에 단단한 심지가 느껴지는구려." },
      { speaker = "비의", text = "장군의 호탕한 기세가 촉한의 기둥을 받쳐 주고 있습니다." },
    },
  },
  [pair_key("마초", "엄안")] = {
    title = "노장과 서량 맹장의 비무",
    kind = "spar",
    lines = {
      { speaker = "마초", text = "어르신의 활시위가 여전히 매섭구려!" },
      { speaker = "엄안", text = "서량 제일의 창끝을 마주하니 피가 끓어오르는군!" },
    },
  },

  [pair_key("황충", "마대")] = {
    title = "노익장과 성실한 정찰",
    kind = "banquet",
    lines = {
      { speaker = "황충", text = "자네처럼 발 빠른 눈이 있어 산길 활 쏘기가 훨씬 쉬워지오." },
      { speaker = "마대", text = "어르신의 정확한 화살이 아군의 길을 늘 먼저 열어 줍니다." },
    },
  },
  [pair_key("황충", "요화")] = {
    title = "백발의 두 수호자",
    kind = "banquet",
    lines = {
      { speaker = "황충", text = "세월이 흘러도 촉을 향한 기백은 여전히 맑구려." },
      { speaker = "요화", text = "어르신과 함께 전선을 지킬 수 있어 참으로 자랑스럽습니다." },
    },
  },
  [pair_key("황충", "장완")] = {
    title = "성도의 봄을 지킨 노장",
    kind = "banquet",
    lines = {
      { speaker = "황충", text = "곳간이 넉넉하니 늙은 장수도 힘이 절로 솟아나는구려." },
      { speaker = "장완", text = "어르신의 무훈이 모든 젊은 장수의 귀감이 됩니다." },
    },
  },
  [pair_key("황충", "비의")] = {
    title = "온화한 재상과 백발의 궁수",
    kind = "banquet",
    lines = {
      { speaker = "황충", text = "따뜻한 말 한마디가 긴 행군의 피로를 말끔히 씻어 주는구려." },
      { speaker = "비의", text = "어르신께서 오래도록 건강하시길 진심으로 바랍니다." },
    },
  },
  [pair_key("황충", "강유")] = {
    title = "노장과 젊은 도독의 화답",
    kind = "banquet",
    lines = {
      { speaker = "황충", text = "북쪽을 바라보는 눈빛에 흔들림이 없어 참으로 미덥소." },
      { speaker = "강유", text = "어르신의 불굴의 기개를 가슴에 품고 나아가겠습니다." },
    },
  },
  [pair_key("황충", "미축")] = {
    title = "오랜 공신과 백발의 활",
    kind = "banquet",
    lines = {
      { speaker = "황충", text = "넉넉한 보급 덕분에 병사들이 활을 더 힘껏 당기오." },
      { speaker = "미축", text = "어르신의 노고에 비해 제 수고는 작은 보탬일 뿐입니다." },
    },
  },
  [pair_key("황충", "손건")] = {
    title = "예법과 무예의 조화",
    kind = "banquet",
    lines = {
      { speaker = "황충", text = "먼 길 오가며 신의를 전해 주어 진영이 한결 편안하구려." },
      { speaker = "손건", text = "어르신의 굳건한 기세가 외교의 큰 든든함이 됩니다." },
    },
  },
  [pair_key("황충", "법정")] = {
    title = "정군산의 완벽한 호흡",
    kind = "banquet",
    lines = {
      { speaker = "황충", text = "깃발을 흔드는 그 찰나에 이미 승부가 결정되었지요!" },
      { speaker = "법정", text = "어르신의 매서운 기세가 제 계책을 천 배로 빛내 주었습니다." },
    },
  },
  [pair_key("위연", "마대")] = {
    title = "서방과 한중의 두 기동대",
    kind = "banquet",
    lines = {
      { speaker = "위연", text = "별동대로 움직일 때 자네 같은 성실한 장수가 꼭 필요하오." },
      { speaker = "마대", text = "명령의 뜻이 분명하면 어떤 산맥도 거뜬히 넘겠습니다." },
    },
  },
  [pair_key("위연", "요화")] = {
    title = "거친 창과 묵묵한 방패",
    kind = "banquet",
    lines = {
      { speaker = "위연", text = "앞장서서 돌파할 때 뒤를 지켜 주는 전우가 있어 든든하오." },
      { speaker = "요화", text = "아군의 등 뒤만큼은 끝까지 빈틈없이 지켜 내겠습니다." },
    },
  },
  [pair_key("위연", "장완")] = {
    title = "날카로운 창과 차분한 재상",
    kind = "rival_debate",
    lines = {
      { speaker = "위연", text = "기회가 왔을 때 망설이면 북벌의 문이 금세 닫히오." },
      { speaker = "장완", text = "허나 백성의 숨결이 버텨 주어야 대업도 끝까지 가는 법이지요." },
    },
  },
  [pair_key("위연", "비의")] = {
    title = "촉의 뜨거운 패기와 여유",
    kind = "rival_debate",
    lines = {
      { speaker = "위연", text = "신중함만 앞세우다가는 끝내 장안의 성문도 못 보리다!" },
      { speaker = "비의", text = "서두르지 않는 지혜가 결국 더 먼 길까지 데려다 줍니다." },
    },
  },
  [pair_key("위연", "강유")] = {
    title = "두 북벌 지휘관의 논쟁",
    kind = "rival_debate",
    lines = {
      { speaker = "위연", text = "자오곡의 좁은 길에 승리의 열쇠가 분명히 숨어 있소." },
      { speaker = "강유", text = "장군의 대담함은 존중하나 보급과 퇴로도 함께 보아야 합니다." },
    },
  },
  [pair_key("위연", "법정")] = {
    title = "두 결단가의 맑은 공명",
    kind = "banquet",
    lines = {
      { speaker = "위연", text = "망설이지 않고 급소를 찌르는 안목이 참으로 통쾌하오!" },
      { speaker = "법정", text = "장군 같은 날카로운 창이 있어 제 계책도 살아나는 법이지요." },
    },
  },
  [pair_key("법정", "장완")] = {
    title = "촉 땅을 다스린 두 재주",
    kind = "banquet",
    lines = {
      { speaker = "법정", text = "빠른 결단으로 판을 열고 차분한 손길로 채워 가는 게 상책이지요." },
      { speaker = "장완", text = "효직의 날카로운 눈과 제 성실함이 어우러져 나라가 평온합니다." },
    },
  },
  [pair_key("법정", "비의")] = {
    title = "강단과 온화의 대화",
    kind = "banquet",
    lines = {
      { speaker = "법정", text = "때로는 매서운 처사가 나라의 기강을 바로잡아 줍니다." },
      { speaker = "비의", text = "그래도 마지막엔 백성을 품는 아량이 남아 있어야 하지요." },
    },
  },

  [pair_key("법정", "강유")] = {
    title = "결단과 계승의 짧은 대화",
    kind = "banquet",
    lines = {
      { speaker = "법정", text = "때로는 매서운 결단이 긴 세월의 망설임보다 백성을 빨리 살리오." },
      { speaker = "강유", text = "효직 공의 날카로운 눈빛을 잊지 않고 북방을 살펴보겠습니다." },
    },
  },
  [pair_key("법정", "왕평")] = {
    title = "기책과 성벽의 만남",
    kind = "banquet",
    lines = {
      { speaker = "법정", text = "빠른 창으로 찌른 뒤엔 그대 같은 성실한 방패가 꼭 필요하지요." },
      { speaker = "왕평", text = "한중의 문은 언제나 흔들림 없이 지켜 내겠습니다." },
    },
  },
  [pair_key("법정", "마대")] = {
    title = "산악의 발과 빠른 꾀",
    kind = "banquet",
    lines = {
      { speaker = "법정", text = "발 빠른 정찰이 들어올 때 계책의 성공률이 배로 뛰는 법이지요." },
      { speaker = "마대", text = "어르신의 지시라면 험한 고갯길도 곧장 달려가겠습니다." },
    },
  },
  [pair_key("법정", "요화")] = {
    title = "노병과 결단가의 술잔",
    kind = "banquet",
    lines = {
      { speaker = "법정", text = "오래된 충심이 흔들리지 않을 때 새로운 승부수도 통하는 법이오." },
      { speaker = "요화", text = "촉을 향한 마음이라면 누구에게도 뒤지지 않겠소." },
    },
  },

  [pair_key("장익", "강유")] = {
    title = "북벌의 고삐와 창끝",
    kind = "rival_debate",
    lines = {
      { speaker = "장익", text = "국력이 지쳤으니 이제는 백성을 쉬게 하고 내실을 다져야 합니다." },
      { speaker = "강유", text = "백성의 시름을 알면서도 북쪽을 바라보지 않을 수 없는 것이 내 소명이오." },
    },
  },
  [pair_key("장익", "요화")] = {
    title = "후기 촉한의 두 노장",
    kind = "banquet",
    lines = {
      { speaker = "장익", text = "백발이 되어도 성문을 나서는 발걸음이 무겁지만은 않구려." },
      { speaker = "요화", text = "함께 버텨 온 세월이 촉한의 마지막 버팀목이라 믿소." },
    },
  },
  [pair_key("하후패", "강유")] = {
    title = "국경을 넘은 두 장수의 신뢰",
    kind = "banquet",
    lines = {
      { speaker = "하후패", text = "옛 정을 뒤로하고 이곳에 왔으나 뜻이 통하는 벗을 만났소." },
      { speaker = "강유", text = "장군의 깊은 경험이 북방 산길을 여는 큰 등불이 됩니다." },
    },
  },
  [pair_key("유언", "유장")] = {
    title = "촉 땅의 문을 연 부자",
    kind = "banquet",
    lines = {
      { speaker = "유언", text = "험한 산맥이 감싼 이 땅은 바깥의 불길로부터 백성을 지켜 주느니라." },
      { speaker = "유장", text = "아버님의 뜻을 이어 익주의 평온을 흐트러뜨리지 않겠습니다." },
    },
  },
  [pair_key("채모", "괴월")] = {
    title = "형주 수군과 지모의 회동",
    kind = "banquet",
    lines = {
      { speaker = "채모", text = "장강 위 배들의 배치만큼은 누구보다 자신 있소." },
      { speaker = "괴월", text = "수군의 힘과 외교의 안목이 합쳐져야 형주가 오래 버팁니다." },
    },
  },
  [pair_key("오의", "장완")] = {
    title = "외척과 재상의 담백한 대화",
    kind = "banquet",
    lines = {
      { speaker = "오의", text = "자리의 무게를 드러내기보다 조용히 제 몫을 다하려 합니다." },
      { speaker = "장완", text = "장군의 겸손한 처신 덕분에 성도 조정이 한결 평온하오." },
    },
  },
  [pair_key("유선", "장완")] = {
    title = "평온을 맡긴 군주의 믿음",
    kind = "banquet",
    lines = {
      { speaker = "유선", text = "공염이 나라의 살림을 살펴 주니 백성의 얼굴이 한결 밝구려." },
      { speaker = "장완", text = "폐하의 신뢰에 어긋나지 않게 곡식과 치안을 알뜰히 돌보겠습니다." },
    },
  },
  [pair_key("유기", "제갈량")] = {
    title = "강하의 짧은 피신과 문답",
    kind = "banquet",
    lines = {
      { speaker = "유기", text = "거친 바람을 피할 지혜를 구하고자 멀리 선생을 찾았습니다." },
      { speaker = "제갈량", text = "공자께서 낮은 곳에서 백성을 돌보신다면 기회는 반드시 열립니다." },
    },
  },
  [pair_key("장임", "유장")] = {
    title = "낙성을 지키는 곧은 충절",
    kind = "banquet",
    lines = {
      { speaker = "장임", text = "주군의 땅을 지키는 일에 어찌 가벼운 타협이 있겠습니까." },
      { speaker = "유장", text = "공의 같은 장수가 있어 익주의 산길이 흔들리지 않는구려." },
    },
  },
  [pair_key("왕랑", "화흠")] = {
    title = "두 원로 선비의 차 한 잔",
    kind = "banquet",
    lines = {
      { speaker = "왕랑", text = "세월이 흘러도 학문과 예법이 나라의 뼈대를 지탱합니다." },
      { speaker = "화흠", text = "백성이 안심하고 살아가는 세상이야말로 우리가 바란 길이지요." },
    },
  },
  [pair_key("주창", "관평")] = {
    title = "형주를 지킨 두 충직한 칼",
    kind = "banquet",
    lines = {
      { speaker = "주창", text = "공자님 뒤를 따라가다 보면 어떤 무거운 짐도 가볍게 느껴집니다!" },
      { speaker = "관평", text = "장군의 우직한 충심이 진영 전체의 기둥이 되어 줍니다." },
    },
  },
  [pair_key("노식", "공손찬")] = {
    title = "옛 스승과 제자의 재회",
    kind = "banquet",
    lines = {
      { speaker = "노식", text = "글과 칼을 함께 익혔으니 백성을 먼저 생각하는 마음을 잊지 말거라." },
      { speaker = "공손찬", text = "스승님의 가르침을 품고 북방 국경을 굳게 지키고 있습니다." },
    },
  },
  [pair_key("도겸", "미축")] = {
    title = "서주를 지킨 두 넉넉한 마음",
    kind = "banquet",
    lines = {
      { speaker = "도겸", text = "전란에 쫓긴 백성들이 숨을 돌릴 땅을 남겨 주고 싶소." },
      { speaker = "미축", text = "어르신의 어진 뜻을 따라 곡식 창고의 문을 활짝 열겠습니다." },
    },
  },
  [pair_key("공융", "태사자")] = {
    title = "북해를 구한 신의의 인연",
    kind = "banquet",
    lines = {
      { speaker = "공융", text = "포위망을 뚫고 달려와 준 그대의 효심과 의리를 평생 잊지 않겠소." },
      { speaker = "태사자", text = "어르신의 선비다운 품격을 지키고자 활을 당겼을 뿐입니다." },
    },
  },
  [pair_key("채옹", "화흠")] = {
    title = "서고에서 지킨 옛 기록",
    kind = "banquet",
    lines = {
      { speaker = "채옹", text = "불길 속에서도 한 권의 죽간이라도 더 남기려 애썼습니다." },
      { speaker = "화흠", text = "어르신께서 지켜 낸 글이 다음 세대의 등불이 될 것입니다." },
    },
  },
  [pair_key("한복", "원소")] = {
    title = "기주를 두고 나눈 무거운 담판",
    kind = "rival_debate",
    lines = {
      { speaker = "한복", text = "백성이 불길에 휩싸이지 않는다면 기주의 문을 열어 주겠소." },
      { speaker = "원소", text = "그 결단을 잊지 않고 백성의 평온을 반드시 지켜 내겠소." },
    },
  },
  [pair_key("유종", "채모")] = {
    title = "형주의 어린 주군과 수군장",
    kind = "banquet",
    lines = {
      { speaker = "유종", text = "장강 위 배들이 흔들리지 않아야 성 안의 마음도 놓입니다." },
      { speaker = "채모", text = "공자께서 걱정 마시도록 강변 방비를 굳건히 세워 두겠습니다." },
    },
  },
  [pair_key("유종", "괴월")] = {
    title = "형주의 앞날을 묻는 밤",
    kind = "banquet",
    lines = {
      { speaker = "유종", text = "험한 세월 속에 어느 길로 가야 형주가 온전히 남겠습니까?" },
      { speaker = "괴월", text = "큰 물결에 정면으로 맞서기보다 백성을 보존하는 길을 찾으십시오." },
    },
  },
  [pair_key("장제", "이각")] = {
    title = "서량 옛 동료의 짧은 회포",
    kind = "banquet",
    lines = {
      { speaker = "장제", text = "오랜 세월 거친 땅을 함께 달려온 의리가 아직도 남아 있소." },
      { speaker = "이각", text = "서로의 병력을 아끼는 길이 결국 오래 살아남는 길이지." },
    },
  },
  [pair_key("장익", "장완")] = {
    title = "성도를 걱정하는 두 충신",
    kind = "banquet",
    lines = {
      { speaker = "장익", text = "재상께서 살림을 아껴 주시니 백성들의 숨통이 한결 트였습니다." },
      { speaker = "장완", text = "장군의 곧은 직언 덕분에 조정의 균형이 바로 서는 법이지요." },
    },
  },

  [pair_key("축융", "제갈량")] = {
    title = "남만 여걸과 승상의 호방한 만남",
    kind = "rival_debate",
    lines = {
      { speaker = "축융", text = "말재주가 아무리 좋아도 우리 산골의 바람까지 굴복시킬 순 없소!" },
      { speaker = "제갈량", text = "그래서 억지로 꺾지 않고 서로의 터전을 존중하려 합니다." },
    },
  },
  [pair_key("하후패", "하후연")] = {
    title = "부자가 나눈 서방의 추억",
    kind = "banquet",
    lines = {
      { speaker = "하후패", text = "아버님께서 사흘 만에 넘던 그 고개가 아직도 눈앞에 선합니다." },
      { speaker = "하후연", text = "어느 하늘 아래에 서든 부끄럽지 않은 장수로 살아가거라." },
    },
  },
  [pair_key("동윤", "장완")] = {
    title = "나라의 기강을 지키는 대화",
    kind = "banquet",
    lines = {
      { speaker = "동윤", text = "궁정 안의 작은 틈을 먼저 메워야 백성이 안심합니다." },
      { speaker = "장완", text = "자네의 단호한 충언이 내게 늘 큰 힘이 되오." },
    },
  },
  [pair_key("관흥", "강유")] = {
    title = "차세대 촉한의 두 창",
    kind = "banquet",
    lines = {
      { speaker = "관흥", text = "선배님들의 이름이 무겁지만 기꺼이 그 짐을 함께 나누겠소." },
      { speaker = "강유", text = "젊은 장수들의 기백이 살아 있으니 북쪽도 머지않았소." },
    },
  },
  [pair_key("장포", "강유")] = {
    title = "호방한 창과 차분한 병법",
    kind = "banquet",
    lines = {
      { speaker = "장포", text = "복잡한 계산은 도독께 맡기고 앞줄은 제가 뚫어 버리겠습니다!" },
      { speaker = "강유", text = "그 씩씩한 기운이 온 진영에 큰 활력을 불어넣는구려." },
    },
  },
  [pair_key("장각", "황보숭")] = {
    title = "황건과 관군의 엇갈린 전장",
    kind = "rival_debate",
    lines = {
      { speaker = "장각", text = "백성이 굶주려 쓰러지는데 조정은 아직도 잔치를 벌이느냐!" },
      { speaker = "황보숭", text = "난동을 일으켜 피를 흘리게 하면 고통받는 건 결국 같은 백성이다." },
    },
  },
  [pair_key("양수", "곽가")] = {
    title = "두 영민한 재사의 수수께끼",
    kind = "banquet",
    lines = {
      { speaker = "양수", text = "때로는 한 글자의 빈칸이 천 마디 말보다 더 많은 뜻을 담지요." },
      { speaker = "곽가", text = "너무 빠르게 모든 것을 알아맞히면 바람이 먼저 시샘할지도 모릅니다." },
    },
  },
  [pair_key("유선", "비의")] = {
    title = "부드러운 군주와 너른 재상",
    kind = "banquet",
    lines = {
      { speaker = "유선", text = "문위가 정국을 고르게 다독여 주니 백성들도 한결 편안하구려." },
      { speaker = "비의", text = "폐하의 어진 성품이 촉한의 평온을 오래 지켜 줄 것입니다." },
    },
  },
  [pair_key("유선", "동윤")] = {
    title = "바른 간언을 듣는 궁정",
    kind = "banquet",
    lines = {
      { speaker = "유선", text = "휴소가 바른 말을 아끼지 않으니 나도 스스로를 돌아보게 되오." },
      { speaker = "동윤", text = "신하의 쓴 말이 달가울 때 나라의 기틀이 반듯해집니다." },
    },
  },
  [pair_key("유선", "강유")] = {
    title = "북방을 향한 변치 않는 믿음",
    kind = "banquet",
    lines = {
      { speaker = "유선", text = "멀리 원정을 떠날 때마다 병사의 안위를 먼저 살펴 주시오." },
      { speaker = "강유", text = "폐하의 뜻을 받들어 무리하지 않고 끝까지 지켜 내겠습니다." },
    },
  },
  [pair_key("사섭", "육손")] = {
    title = "남방과 건업이 나눈 신의",
    kind = "banquet",
    lines = {
      { speaker = "사섭", text = "먼 남쪽 땅의 곡식과 평화가 강동의 힘이 되기를 바랍니다." },
      { speaker = "육손", text = "어르신께서 지켜 주신 교주의 안정이 오나라의 큰 복입니다." },
    },
  },
  [pair_key("장익", "비의")] = {
    title = "백성을 생각하는 두 충신",
    kind = "banquet",
    lines = {
      { speaker = "장익", text = "전쟁의 짐을 덜어 주시는 재상의 정무가 참으로 반갑습니다." },
      { speaker = "비의", text = "장군의 곧은 직언 덕분에 조정의 균형이 무너지지 않소." },
    },
  },
  [pair_key("장익", "왕평")] = {
    title = "성실한 두 수비장의 호흡",
    kind = "banquet",
    lines = {
      { speaker = "장익", text = "티 나지 않게 성벽을 지키는 장수들이 있어 나라가 오래갑니다." },
      { speaker = "왕평", text = "서로의 등을 맡길 수 있는 동지가 곁에 있어 든든합니다." },
    },
  },
  [pair_key("하후패", "곽회")] = {
    title = "서방 산길의 옛 전우",
    kind = "rival_debate",
    lines = {
      { speaker = "하후패", text = "각자 서 있는 자리는 달라졌어도 서방의 바람은 그대로구려." },
      { speaker = "곽회", text = "언젠가 전장이 아닌 술자리에서 다시 마주할 날을 바라겠소." },
    },
  },
  [pair_key("축융", "조운")] = {
    title = "남만 여걸과 백은의 창",
    kind = "spar",
    lines = {
      { speaker = "축융", text = "단정한 눈빛 속에 만만치 않은 기백이 숨어 있군!" },
      { speaker = "조운", text = "남만 여장군의 호방한 솜씨가 과연 소문대로구려!" },
    },
  },
  [pair_key("한복", "장합")] = {
    title = "옛 기주 주군과 명장의 회포",
    kind = "banquet",
    lines = {
      { speaker = "한복", text = "어지러운 때였으나 자네 같은 인재를 기주에 둔 것이 자랑이었소." },
      { speaker = "장합", text = "그날의 인연과 가르침을 지금도 잊지 않고 있습니다." },
    },
  },
  [pair_key("장제", "가후")] = {
    title = "서량 옛 장수와 노련한 책사",
    kind = "banquet",
    lines = {
      { speaker = "장제", text = "거친 싸움 속에서도 선생의 한마디가 길을 열어 주었소." },
      { speaker = "가후", text = "가장 험한 순간일수록 냉정하게 퇴로를 먼저 보아야 합니다." },
    },
  },
  [pair_key("공융", "조조")] = {
    title = "선비의 기개와 패자의 도량",
    kind = "rival_debate",
    lines = {
      { speaker = "공융", text = "예법을 가벼이 여기는 힘은 결코 천하의 존경을 얻지 못하오." },
      { speaker = "조조", text = "난세를 멈추지 못하는 빈 예법은 백성을 구하지 못할 뿐이다." },
    },
  },
  [pair_key("괴량", "유표")] = {
    title = "형주의 학당과 민생",
    kind = "banquet",
    lines = {
      { speaker = "괴량", text = "난세가 깊을수록 백성이 배불리 먹고 글을 읽게 해야 합니다." },
      { speaker = "유표", text = "자유의 어진 안목이 형주의 평온을 오래 지켜 주고 있소." },
    },
  },
  [pair_key("장임", "법정")] = {
    title = "촉의 두 인재가 나눈 논쟁",
    kind = "rival_debate",
    lines = {
      { speaker = "장임", text = "오래 모신 주군을 등지는 계책은 결코 따를 수 없습니다." },
      { speaker = "법정", text = "그 곧은 충절은 귀하나 천하의 흐름도 함께 보셔야지요." },
    },
  },
  [pair_key("오의", "비의")] = {
    title = "겸손한 충신과 여유로운 재상",
    kind = "banquet",
    lines = {
      { speaker = "오의", text = "늘 한 걸음 뒤에서 나라의 중심을 받치는 일이 편합니다." },
      { speaker = "비의", text = "그런 단정한 품격이 조정의 품위를 지켜 주는 법이지요." },
    },
  },
  [pair_key("유기", "유표")] = {
    title = "부자가 나눈 형주의 걱정",
    kind = "banquet",
    lines = {
      { speaker = "유기", text = "아버님의 넓은 학당이 난세의 폭풍 속에서도 남아 있기를 빕니다." },
      { speaker = "유표", text = "부디 겸손함을 잃지 말고 백성과 병사를 아끼거라." },
    },
  },
  [pair_key("유언", "장임")] = {
    title = "익주를 지킬 충신의 맹세",
    kind = "banquet",
    lines = {
      { speaker = "유언", text = "험한 검각의 문을 지켜 줄 믿음직한 장수가 곁에 있어 든든하구나." },
      { speaker = "장임", text = "어르신의 믿음에 보답해 익주의 산길을 끝까지 지키겠습니다." },
    },
  },
  [pair_key("공융", "유비")] = {
    title = "북해에서 나눈 선비의 신의",
    kind = "banquet",
    lines = {
      { speaker = "공융", text = "포위를 뚫고 달려와 준 현덕 공의 의리를 잊지 않겠소." },
      { speaker = "유비", text = "어려운 때에 서로 손을 내미는 것이 사람의 도리이지요." },
    },
  },

  [pair_key("유언", "유표")] = {
    title = "난세에 고른 두 주목",
    kind = "banquet",
    lines = {
      { speaker = "유언", text = "형주와 익주가 산과 강으로 이어지니 평온을 지키기 좋구려." },
      { speaker = "유표", text = "서로의 강산을 지키는 뜻이 같다면 백성도 안심할 것입니다." },
    },
  },
  [pair_key("유언", "엄안")] = {
    title = "익주 산길을 맡긴 원로",
    kind = "banquet",
    lines = {
      { speaker = "유언", text = "촉의 험한 관문은 장군처럼 굳센 이에게 맡겨야 안심이 되네." },
      { speaker = "엄안", text = "이 늙은이의 기개가 다할 때까지 파군의 문을 지키겠습니다." },
    },
  },
  [pair_key("축융", "마초")] = {
    title = "서량의 창과 남만의 비도",
    kind = "spar",
    lines = {
      { speaker = "축융", text = "거친 바람을 타고 온 사내라더니 창끝이 매섭군!" },
      { speaker = "마초", text = "남만 여걸의 기세 역시 서량의 호걸 못지않소!" },
    },
  },
  [pair_key("축융", "황충")] = {
    title = "백발의 활과 남만의 비도",
    kind = "spar",
    lines = {
      { speaker = "축융", text = "어르신의 화살이 내 비도만큼이나 빠르고 정확하군!" },
      { speaker = "황충", text = "남만 여장군의 호방한 솜씨에 어깨가 절로 펴지오!" },
    },
  },
  [pair_key("유기", "관우")] = {
    title = "강하를 지켜 준 의리",
    kind = "banquet",
    lines = {
      { speaker = "유기", text = "거친 파도 속에서도 저를 버리지 않아 주셔서 고맙습니다." },
      { speaker = "관우", text = "공자의 어진 마음을 지키는 것이 아군의 도리이지요." },
    },
  },
  [pair_key("유기", "장비")] = {
    title = "형주의 따뜻한 위안",
    kind = "banquet",
    lines = {
      { speaker = "유기", text = "호방한 장군의 웃음이 불안하던 마음을 단숨에 풀어 줍니다." },
      { speaker = "장비", text = "걱정 마시오! 강하의 문은 우리가 단단히 막아 두겠소!" },
    },
  },
  [pair_key("황조", "감녕")] = {
    title = "강하의 묵은 앙금",
    kind = "rival_debate",
    lines = {
      { speaker = "황조", text = "옛날의 기세는 인정하나 강하의 물길은 호락호락하지 않소." },
      { speaker = "감녕", text = "그 묵직한 방패를 뚫을 날을 오래도록 기다렸소!" },
    },
  },
  [pair_key("양수", "순욱")] = {
    title = "예법과 재주를 둔 문답",
    kind = "banquet",
    lines = {
      { speaker = "양수", text = "세상을 너무 빨리 읽어 버리면 마음이 고독해지더군요." },
      { speaker = "순욱", text = "그래도 바른 길을 고요히 지키는 선비가 있어야 세상이 버팁니다." },
    },
  },
  [pair_key("장제", "곽사")] = {
    title = "서량 장수들의 거친 연대",
    kind = "banquet",
    lines = {
      { speaker = "장제", text = "싸움이 길어질수록 병사들의 배를 채우는 일이 먼저이지." },
      { speaker = "곽사", text = "맞소, 곳간과 말먹이가 비면 기병도 날개를 잃는 법이지." },
    },
  },
  [pair_key("한복", "전풍")] = {
    title = "기주에서 못다 나눈 직언",
    kind = "banquet",
    lines = {
      { speaker = "한복", text = "그대의 곧은 말을 일찍 새겼다면 마음이 한결 가벼웠을 것이오." },
      { speaker = "전풍", text = "지나간 일보다 백성이 온전히 남은 일을 더 귀하게 여기십시오." },
    },
  },
  [pair_key("도겸", "장비")] = {
    title = "서주를 지켜 준 호탕한 벗",
    kind = "banquet",
    lines = {
      { speaker = "도겸", text = "성격은 거침없으나 백성을 아끼는 속마음이 따뜻하구려." },
      { speaker = "장비", text = "어르신이 아끼는 서주 백성들은 우리가 끝까지 지켜 드리리다!" },
    },
  },
  [pair_key("반장", "능통")] = {
    title = "강동의 두 빠른 손",
    kind = "spar",
    lines = {
      { speaker = "반장", text = "밤안개 속 매복이라면 누구에게도 뒤지지 않소!" },
      { speaker = "능통", text = "물길 위 추격전으로 한 번 겨루어 보십시다!" },
    },
  },
  [pair_key("문추", "고순")] = {
    title = "하북과 함진영의 기백",
    kind = "spar",
    lines = {
      { speaker = "문추", text = "단단한 방패진이라도 내 창끝을 오래 버티긴 어렵소!" },
      { speaker = "고순", text = "그 거센 기세를 줄 세워 막아 내는 게 함진영이지요." },
    },
  },
  [pair_key("장각", "화타")] = {
    title = "백성의 아픔을 본 두 눈",
    kind = "banquet",
    lines = {
      { speaker = "장각", text = "굶주리고 병든 백성들이 곳곳에서 쓰러지고 있소." },
      { speaker = "화타", text = "세상을 바꾸기 전에 먼저 눈앞의 숨결 하나를 살려 내야지요." },
    },
  },
  [pair_key("왕랑", "종요")] = {
    title = "두 원로 서예가의 경세",
    kind = "banquet",
    lines = {
      { speaker = "왕랑", text = "바른 글씨와 바른 법도가 나라의 기틀을 오래 지탱합니다." },
      { speaker = "종요", text = "어르신의 정갈한 학문이 조정의 등불이 되어 주십니다." },
    },
  },
  [pair_key("이각", "여포")] = {
    title = "서량의 거친 두 호걸",
    kind = "rival_debate",
    lines = {
      { speaker = "이각", text = "힘이 센 놈이 먼저 밥그릇을 쥐는 게 난세의 법칙이지!" },
      { speaker = "여포", text = "말만 앞세우다 내 방천화극을 잊지는 않았겠지?" },
    },
  },
  [pair_key("하후패", "마대")] = {
    title = "서방 산길의 새 동료",
    kind = "banquet",
    lines = {
      { speaker = "하후패", text = "험한 길의 봉화와 수송로를 누구보다 잘 알고 있소." },
      { speaker = "마대", text = "장군과 호흡을 맞추면 어떤 산맥도 가볍게 넘겠습니다." },
    },
  },
  [pair_key("채모", "감녕")] = {
    title = "장강 위 엇갈린 두 배",
    kind = "rival_debate",
    lines = {
      { speaker = "채모", text = "진형을 갖추지 않은 기습선은 큰 강에서 오래 버티지 못하오." },
      { speaker = "감녕", text = "배짱 없이 묶어 둔 배들은 불꽃 하나에 재가 되는 법이지!" },
    },
  },
  [pair_key("한수", "마초")] = {
    title = "서량의 오래된 인연",
    kind = "rival_debate",
    lines = {
      { speaker = "한수", text = "젊은 혈기만으로 중원의 큰 판을 뒤집긴 어렵다." },
      { speaker = "마초", text = "망설이며 타협하는 길은 내 창끝과 어울리지 않소!" },
    },
  },
  [pair_key("사섭", "주유")] = {
    title = "남방과 장강의 맑은 우호",
    kind = "banquet",
    lines = {
      { speaker = "사섭", text = "평화로운 교역이 전쟁보다 훨씬 오래 남는 힘이 됩니다." },
      { speaker = "주유", text = "교주의 안정 덕분에 강동의 수군도 마음을 놓습니다." },
    },
  },

  [pair_key("조비", "사마사")] = {
    title = "젊은 후계자와의 조용한 문답",
    kind = "banquet",
    lines = {
      { speaker = "조비", text = "아비를 닮아 감정을 쉽게 드러내지 않는구나." },
      { speaker = "사마사", text = "폐하의 법도를 지키며 조용히 배워 나가겠습니다." },
    },
  },
  [pair_key("조비", "사마소")] = {
    title = "조정의 균형을 살피는 눈",
    kind = "banquet",
    lines = {
      { speaker = "조비", text = "서두르지 않는 성정이 큰일에 잘 어울린다." },
      { speaker = "사마소", text = "폐하의 뜻을 받들어 안팎의 조화를 살피겠습니다." },
    },
  },
  [pair_key("조비", "가후")] = {
    title = "오래된 원로 모사의 조언",
    kind = "banquet",
    lines = {
      { speaker = "조비", text = "태위의 침착한 한마디가 늘 조정의 중심을 잡아 주오." },
      { speaker = "가후", text = "고요히 판을 지켜보시면 길은 스스로 열릴 것입니다." },
    },
  },
  [pair_key("조비", "순유")] = {
    title = "말없는 지략가를 기리며",
    kind = "banquet",
    lines = {
      { speaker = "조비", text = "공달의 차분한 계책이 위나라의 많은 피를 덜어 주었소." },
      { speaker = "순유", text = "아군을 지키는 일이 제가 바라는 전부입니다." },
    },
  },
  [pair_key("조비", "정욱")] = {
    title = "노련한 담력의 가치를 묻다",
    kind = "banquet",
    lines = {
      { speaker = "조비", text = "위태로울 때 거점을 붙든 그 결단을 잊지 않고 있소." },
      { speaker = "정욱", text = "폐하께서도 늘 냉철한 저울을 잃지 마시기를 바랍니다." },
    },
  },
  [pair_key("조예", "사마사")] = {
    title = "황제와 젊은 대장군의 신임",
    kind = "banquet",
    lines = {
      { speaker = "조예", text = "기강이 무너지면 변방의 성벽도 함께 흔들리는 법이오." },
      { speaker = "사마사", text = "폐하의 엄명에 따라 한 치의 빈틈도 두지 않겠습니다." },
    },
  },
  [pair_key("조예", "사마소")] = {
    title = "먼 판을 함께 보는 대화",
    kind = "banquet",
    lines = {
      { speaker = "조예", text = "동쪽과 서쪽의 균형을 살피는 데 그대의 안목이 귀하오." },
      { speaker = "사마소", text = "국고와 민생을 함께 다지며 때를 기다리겠습니다." },
    },
  },
  [pair_key("조예", "종회")] = {
    title = "영민한 젊은 선비의 패기",
    kind = "banquet",
    lines = {
      { speaker = "조예", text = "말의 조리가 밝고 셈법이 날카롭구나." },
      { speaker = "종회", text = "폐하의 기대에 부응해 훗날 큰 공을 세우겠습니다." },
    },
  },
  [pair_key("조예", "화흠")] = {
    title = "원로 재상에게 올린 예우",
    kind = "banquet",
    lines = {
      { speaker = "조예", text = "선대부터 조정의 예법을 지켜 주신 노고에 감사하오." },
      { speaker = "화흠", text = "백성이 편안히 잠드는 나라를 오래 이끌어 주십시오." },
    },
  },
  [pair_key("조예", "왕랑")] = {
    title = "경세의 도리를 묻는 밤",
    kind = "banquet",
    lines = {
      { speaker = "조예", text = "글과 법도가 맑을수록 백성의 두려움이 줄어드는 법이지요." },
      { speaker = "왕랑", text = "폐하의 뜻이 바르시니 조정의 선비들도 안심합니다." },
    },
  },
  [pair_key("유비", "마량")] = {
    title = "백미 선비의 맑은 신뢰",
    kind = "banquet",
    lines = {
      { speaker = "유비", text = "계상께서 다녀온 자리마다 우호의 싹이 돋아나는구려." },
      { speaker = "마량", text = "주공의 인덕을 온전히 전하는 데 힘쓰겠습니다." },
    },
  },
  [pair_key("유비", "이엄")] = {
    title = "동부 전선을 맡기는 당부",
    kind = "banquet",
    lines = {
      { speaker = "유비", text = "강동의 물길과 백제성의 문을 자네에게 깊이 의지하오." },
      { speaker = "이엄", text = "주공의 신뢰에 어긋나지 않게 동쪽 성벽을 굳게 지키겠습니다." },
    },
  },
  [pair_key("유비", "장임")] = {
    title = "적수의 곧은 충절을 기리며",
    kind = "rival_debate",
    lines = {
      { speaker = "유비", text = "끝까지 절개를 꺾지 않는 기개가 참으로 귀한 장수로구나." },
      { speaker = "장임", text = "신하가 두 주군을 섬기는 일은 내 도리가 아닙니다." },
    },
  },
  [pair_key("손권", "반장")] = {
    title = "강변의 매복장을 치하하며",
    kind = "banquet",
    lines = {
      { speaker = "손권", text = "거친 강변의 밤을 지켜 낸 공로가 참으로 크구려." },
      { speaker = "반장", text = "주군의 명만 떨어지면 어디든 그물을 펼쳐 놓겠습니다!" },
    },
  },
  [pair_key("손권", "한당")] = {
    title = "오랜 세월의 묵묵한 노고",
    kind = "banquet",
    lines = {
      { speaker = "손권", text = "선대부터 강동을 지켜 준 의공의 충심을 잊지 않겠소." },
      { speaker = "한당", text = "남은 힘이 다할 때까지 강물의 길을 살피겠습니다." },
    },
  },
  [pair_key("손권", "감택")] = {
    title = "나라의 장부를 맡긴 믿음",
    kind = "banquet",
    lines = {
      { speaker = "손권", text = "창고의 숫자를 맑게 지켜 주니 안심하고 출진할 수 있소." },
      { speaker = "감택", text = "한 톨의 곡식도 허투루 새지 않도록 장부와 창고를 끝까지 지키겠습니다." },
    },
  },
  [pair_key("손권", "육항")] = {
    title = "오나라 마지막 등불을 향한 당부",
    kind = "banquet",
    lines = {
      { speaker = "손권", text = "선친의 침착한 안목을 그대에게서 다시 보는 듯하구나." },
      { speaker = "육항", text = "강동의 물길과 신의를 끝까지 지켜 내겠습니다." },
    },
  },
  [pair_key("주유", "서성")] = {
    title = "갈대 강변의 젊은 지략가",
    kind = "banquet",
    lines = {
      { speaker = "주유", text = "물안개 속에 방어선을 숨기는 솜씨가 참으로 영리하구나." },
      { speaker = "서성", text = "도독의 가르침을 본받아 강변을 흔들림 없이 지키겠습니다." },
    },
  },
  [pair_key("주유", "정봉")] = {
    title = "날렵한 호걸을 눈여겨보며",
    kind = "spar",
    lines = {
      { speaker = "주유", text = "담력이 크고 판단이 빠르니 훗날 강동의 선봉이 되겠구나!" },
      { speaker = "정봉", text = "도독의 기대에 부응해 언제든 앞장서겠습니다!" },
    },
  },
  [pair_key("주유", "장소")] = {
    title = "강동 문무의 깊은 조율",
    kind = "banquet",
    lines = {
      { speaker = "주유", text = "밖의 물결은 제가 막을 테니 안의 살림을 맡아 주십시오." },
      { speaker = "장소", text = "도독의 치밀한 판단 덕분에 조정도 한결 든든하구려." },
    },
  },

  [pair_key("주유", "제갈근")] = {
    title = "외교와 수군의 균형",
    kind = "banquet",
    lines = {
      { speaker = "주유", text = "자유의 온화한 말씨가 불필요한 충돌을 크게 덜어 줍니다." },
      { speaker = "제갈근", text = "도독의 뜻을 받들어 주변과의 신의를 단단히 다지겠습니다." },
    },
  },
  [pair_key("노숙", "서성")] = {
    title = "갈대 성벽과 동맹의 닻",
    kind = "banquet",
    lines = {
      { speaker = "노숙", text = "물이 거셀수록 강변을 지키는 장수의 침착함이 빛나는 법이지요." },
      { speaker = "서성", text = "대도독께서 큰 판을 열어 주시니 수비도 한결 편안합니다." },
    },
  },
  [pair_key("노숙", "정봉")] = {
    title = "장강 호걸과 넉넉한 재상",
    kind = "banquet",
    lines = {
      { speaker = "노숙", text = "담대한 결기도 평온한 보급 위에서 오래 이어지는 법이오." },
      { speaker = "정봉", text = "언제든 명만 내려 주시면 앞장서서 물길을 가르겠습니다." },
    },
  },
  [pair_key("노숙", "장소")] = {
    title = "원로와 대도독의 오랜 신뢰",
    kind = "banquet",
    lines = {
      { speaker = "노숙", text = "큰 바람을 막으려면 안의 살림과 밖의 균형이 함께 서야 합니다." },
      { speaker = "장소", text = "자경의 넓은 품이 동오의 여러 목소리를 하나로 묶어 주는구려." },
    },
  },
  [pair_key("노숙", "장굉")] = {
    title = "강동을 가꾼 두 선비",
    kind = "banquet",
    lines = {
      { speaker = "노숙", text = "앞으로 나아갈 때와 멈추어 기를 때를 가르는 안목이 귀합니다." },
      { speaker = "장굉", text = "자경의 맑은 시야 덕분에 강동 백성의 시름이 덜어지오." },
    },
  },
  [pair_key("여몽", "정봉")] = {
    title = "야간 기습의 두 동지",
    kind = "spar",
    lines = {
      { speaker = "여몽", text = "소리 없이 다가가 단숨에 끝내는 것이 우리 수군의 힘이지!" },
      { speaker = "정봉", text = "오늘 밤에도 강변의 바람을 타며 합을 맞추어 봅시다!" },
    },
  },
  [pair_key("여몽", "장굉")] = {
    title = "배움을 권해 준 원로의 눈",
    kind = "banquet",
    lines = {
      { speaker = "여몽", text = "칼끝 위에 글의 깊이를 얹으니 세상이 전혀 다르게 보입니다." },
      { speaker = "장굉", text = "장군의 변화가 강동의 모든 젊은 무장들에게 귀감이 되오." },
    },
  },
  [pair_key("여몽", "제갈근")] = {
    title = "강동의 창과 온화한 붓",
    kind = "banquet",
    lines = {
      { speaker = "여몽", text = "밖에서 길을 열어 주는 자유의 공이 전장의 일승 못지않소." },
      { speaker = "제갈근", text = "장군의 침착한 수비 덕분에 외교 교섭도 흔들리지 않습니다." },
    },
  },
  [pair_key("육손", "서성")] = {
    title = "이릉과 강변의 두 지략가",
    kind = "banquet",
    lines = {
      { speaker = "육손", text = "서두르지 않고 때를 기다릴 때 적은 스스로 틈을 내보입니다." },
      { speaker = "서성", text = "도독의 명석한 판단 아래 강변을 지켜 내는 것이 자랑스럽소." },
    },
  },
  [pair_key("육손", "정봉")] = {
    title = "불꽃과 단도의 완벽한 호흡",
    kind = "banquet",
    lines = {
      { speaker = "육손", text = "기회를 포착한 순간 파고드는 그 속도가 참으로 매섭구려." },
      { speaker = "정봉", text = "도독께서 판을 열어 주시니 창을 휘두르기 한결 쉽습니다!" },
    },
  },
  [pair_key("육손", "반장")] = {
    title = "숲과 강변의 매복 연계",
    kind = "banquet",
    lines = {
      { speaker = "육손", text = "밤사이 적의 퇴로를 묶어 둔 공로가 승부의 열쇠였소." },
      { speaker = "반장", text = "도독의 치밀한 배치 덕분에 한 놈도 놓치지 않았습니다!" },
    },
  },
  [pair_key("육손", "제갈근")] = {
    title = "강동과 촉한 사이의 징검다리",
    kind = "banquet",
    lines = {
      { speaker = "육손", text = "형제 같은 신의가 양국의 평화를 오래 지켜 줄 것입니다." },
      { speaker = "제갈근", text = "도독의 너른 도량 덕분에 어려운 서신도 수월히 오갑니다." },
    },
  },
  [pair_key("제갈량", "마량")] = {
    title = "백미 선비에게 맡긴 외교",
    kind = "banquet",
    lines = {
      { speaker = "제갈량", text = "형주의 민심과 동오의 신의를 잇는 일에 계상이 꼭 필요하오." },
      { speaker = "마량", text = "승상의 깊은 뜻을 흐트러짐 없이 전해 오겠습니다." },
    },
  },
  [pair_key("제갈량", "동윤")] = {
    title = "궁정 기강을 맡긴 신뢰",
    kind = "banquet",
    lines = {
      { speaker = "제갈량", text = "안살림이 맑아야 북쪽 전선에서도 마음 놓고 싸울 수 있습니다." },
      { speaker = "동윤", text = "승상께서 돌아오실 때까지 궁정의 법도를 굳게 지키겠습니다." },
    },
  },
  [pair_key("제갈량", "장익")] = {
    title = "백성의 숨결을 함께 살피며",
    kind = "banquet",
    lines = {
      { speaker = "제갈량", text = "원정의 무게를 잊지 않고 군량과 민생을 고루 살피겠소." },
      { speaker = "장익", text = "승상의 엄정한 균형감 덕분에 장병들이 흔들리지 않습니다." },
    },
  },
  [pair_key("제갈량", "관흥")] = {
    title = "선대의 기개를 잇는 젊은 창",
    kind = "banquet",
    lines = {
      { speaker = "제갈량", text = "부친의 의리를 품었으니 이제는 신중함까지 더해 보거라." },
      { speaker = "관흥", text = "승상의 가르침을 가슴에 새기고 북방을 향해 달리겠습니다." },
    },
  },
  [pair_key("제갈량", "장포")] = {
    title = "호방한 후배에게 건넨 말",
    kind = "banquet",
    lines = {
      { speaker = "제갈량", text = "앞장서는 용맹도 군령과 호흡이 맞을 때 가장 빛나는 법이오." },
      { speaker = "장포", text = "명령의 박자를 꼭 지키며 적진을 돌파하겠습니다!" },
    },
  },
  [pair_key("사마의", "사마사")] = {
    title = "깊은 밤에 나눈 가문의 인내",
    kind = "banquet",
    lines = {
      { speaker = "사마의", text = "성급히 칼을 뽑으면 적보다 먼저 스스로가 지치는 법이다." },
      { speaker = "사마사", text = "아버님의 가르침을 따라 조용히 중심을 지키겠습니다." },
    },
  },
  [pair_key("사마의", "등애")] = {
    title = "둔전 들판에서 발견한 재목",
    kind = "banquet",
    lines = {
      { speaker = "사마의", text = "보이지 않는 곳에서 곡식을 키우는 성실함이 참으로 귀하구나." },
      { speaker = "등애", text = "태위께서 알아주신 은혜에 보답해 더 큰 길을 열겠습니다." },
    },
  },
  [pair_key("사마의", "왕랑")] = {
    title = "원로에게 올린 정중한 예",
    kind = "banquet",
    lines = {
      { speaker = "사마의", text = "조정의 예법과 경륜이 있어 변방의 싸움도 흔들리지 않습니다." },
      { speaker = "왕랑", text = "중달 공의 인내와 안목이 위나라의 큰 버팀목이지요." },
    },
  },

  [pair_key("손권", "서성")] = {
    title = "가짜 성벽의 기지",
    lines = {
      { speaker = "서성", text = "강변에 짚으로 성벽과 허수아비를 둘러 위군의 눈을 묶어 두었습니다." },
      { speaker = "손권", text = "문향, 병력이 적어도 기세로 강을 막아 낸다면 그것이 곧 천하의 방패요." },
    },
  },
  [pair_key("손권", "정봉")] = {
    title = "설중 단병의 담력",
    lines = {
      { speaker = "정봉", text = "눈보라 속이라 적들이 방심할 것입니다. 짧은 칼만 들고 치고 나가겠습니다." },
      { speaker = "손권", text = "승연, 강동의 칼날이 추위에 더 빛난다는 걸 오늘 저들에게 보여 주시오." },
    },
  },
  [pair_key("손권", "능통")] = {
    title = "상처를 넘어선 맹세",
    lines = {
      { speaker = "능통", text = "주군께서 명하시면 사사로운 앙금쯤은 바람에 실어 보내겠습니다." },
      { speaker = "손권", text = "공적, 그대의 큰 마음을 내가 어찌 잊겠소. 강동의 깃발이 그대를 믿소." },
    },
  },
  [pair_key("손권", "장굉")] = {
    title = "강동을 세운 문장",
    lines = {
      { speaker = "장굉", text = "형세를 넓히려면 칼보다 먼저 백성과 선비의 마음을 얻는 글이 앞서야 합니다." },
      { speaker = "손권", text = "자강 선생의 말씀이 늘 앞길을 비춥니다. 이 나라의 기틀을 계속 맡아 주시오." },
    },
  },
  [pair_key("감녕", "주태")] = {
    title = "흉터와 방울의 신뢰",
    lines = {
      { speaker = "감녕", text = "유평, 그대 몸의 흉터를 보면 내 방울 소리가 괜히 시끄럽게 느껴질 때가 있소." },
      { speaker = "주태", text = "흥패, 서로 지키는 자리만 다를 뿐이오. 그대의 함성이 울려야 내가 뒤를 맡지." },
    },
  },
  [pair_key("감녕", "태사자")] = {
    title = "창끝과 활시위의 의기",
    lines = {
      { speaker = "태사자", text = "강가의 방울 소리가 들릴 때마다 저쪽 진영이 먼저 술렁이더군." },
      { speaker = "감녕", text = "자의의 화살이 바람을 가르는데 내가 뒤처질 수야 없지. 오늘도 겨뤄 봅시다." },
    },
  },
  [pair_key("감녕", "노숙")] = {
    title = "허물을 품은 발탁",
    lines = {
      { speaker = "노숙", text = "옛일은 강물에 흘려보냈소. 지금 필요한 것은 강동을 지킬 그대의 기개뿐이오." },
      { speaker = "감녕", text = "자경 대부께서 나를 사람으로 써 주시니, 이 목숨 아껴 둘 곳이 없소이다." },
    },
  },
  [pair_key("감녕", "육손")] = {
    title = "거친 선봉과 조용한 도독",
    lines = {
      { speaker = "감녕", text = "백언, 이번에도 정면으로 뚫어 버릴까? 말릴 생각은 마시오." },
      { speaker = "육손", text = "장군의 기세는 살리되 뒤가 끊기지 않게만 자리를 잡아 드리겠습니다." },
    },
  },
  [pair_key("주태", "정보")] = {
    title = "노장의 눈빛과 방패",
    lines = {
      { speaker = "정보", text = "유평, 그대는 말이 적지만 주군 곁에 서 있으면 산 하나가 놓인 듯하오." },
      { speaker = "주태", text = "덕모 공께서 앞을 비춰 주시니 소장은 그저 물러서지 않을 뿐입니다." },
    },
  },
  [pair_key("주태", "능통")] = {
    title = "주군을 지킨 두 방패",
    lines = {
      { speaker = "능통", text = "지난 싸움에서도 형님이 먼저 몸을 던지셨더군요. 빚을 크게 졌습니다." },
      { speaker = "주태", text = "빚이라니 과하오. 주군께서 무사히 돌아오셨으면 그것으로 족하오." },
    },
  },
  [pair_key("정보", "황개")] = {
    title = "개국 이래의 술잔",
    lines = {
      { speaker = "황개", text = "덕모, 우리가 첫 배를 띄우던 때를 생각하면 참 멀리도 왔구려." },
      { speaker = "정보", text = "공복, 강물의 빛깔은 변해도 우리가 지킨 깃발은 아직 붉구려." },
    },
  },
  [pair_key("정보", "주유")] = {
    title = "연륜과 기량의 화답",
    lines = {
      { speaker = "정보", text = "공근, 처음엔 그대 나이를 가볍게 본 적이 있었소. 부끄러운 일이었지." },
      { speaker = "주유", text = "덕모 공의 굳센 뼈대가 없었다면 저 역시 이 자리를 감당치 못했을 것입니다." },
    },
  },
  [pair_key("정보", "장소")] = {
    title = "문무 원로의 근심",
    lines = {
      { speaker = "장소", text = "젊은 장수들이 기세가 높아 때로는 말릴 틈조차 없구려." },
      { speaker = "정보", text = "자포 공, 우리가 무겁게 잡아 주어야 젊은 바람이 강을 넘어도 꺾이지 않소." },
    },
  },
  [pair_key("황개", "서성")] = {
    title = "노장과 젊은 수문장의 호흡",
    lines = {
      { speaker = "서성", text = "공복 장군께서 화선을 이끄시니 강변 방어선은 제가 단단히 맡아 두겠습니다." },
      { speaker = "황개", text = "문향, 늙은 몸이 먼저 불길을 열 테니 뒤따르는 깃발만 흐트러지지 않게 해 주오." },
    },
  },
  [pair_key("장료", "장합")] = {
    title = "바뀐 깃발 아래의 명장",
    lines = {
      { speaker = "장합", text = "문원, 함께 원씨 밑에 있을 땐 이렇게 한 진영에 설 줄 몰랐구려." },
      { speaker = "장료", text = "준예, 어느 깃발을 받드느냐보다 맡은 선을 지켜 내느냐가 무인의 도리 아니겠소." },
    },
  },
  [pair_key("장료", "하후돈")] = {
    title = "회남과 강북의 수문장",
    lines = {
      { speaker = "하후돈", text = "합비 성문을 닫고 버틴 얘기는 군중에 모르는 이가 없네." },
      { speaker = "장료", text = "원양 장군께서 뒤를 굳혀 주셨기에 망설임 없이 창을 뽑을 수 있었습니다." },
    },
  },
  [pair_key("장료", "전위")] = {
    title = "쌍철극과 청룡언월의 기운",
    lines = {
      { speaker = "전위", text = "문원 장군의 눈빛이 매섭군. 한 번 힘겨루기 해 보고 싶은 기세야!" },
      { speaker = "장료", text = "주군을 지키는 그대의 괴력이야말로 진중 최고의 위엄이오." },
    },
  },
  [pair_key("장료", "허저")] = {
    title = "호치와 선봉의 호흡",
    lines = {
      { speaker = "허저", text = "내가 먼저 밀고 들어가면 장군이 양옆을 쓸어 주면 되겠군." },
      { speaker = "장료", text = "중강, 너무 깊이만 들어가지 마시오. 뒤는 내가 단단히 막겠소." },
    },
  },
  [pair_key("하후돈", "하후연")] = {
    title = "일문 형제의 약속",
    lines = {
      { speaker = "하후연", text = "형님, 서쪽 산길은 내가 발이 빨라 먼저 훑어 두겠습니다." },
      { speaker = "하후돈", text = "묘재, 빠름도 좋지만 한 번 멈춰 서서 주위를 살피는 버릇을 잊지 마라." },
    },
  },
  [pair_key("하후연", "곽회")] = {
    title = "서북의 바람을 맡기며",
    lines = {
      { speaker = "곽회", text = "장군께서 닦아 두신 능선마다 초소와 봉화가 질서 있게 이어져 있습니다." },
      { speaker = "하후연", text = "백제, 험한 땅은 사람이 아니라 지형을 읽는 눈으로 지키는 것이네." },
    },
  },
  [pair_key("곽가", "순욱")] = {
    title = "허도의 책사와 전선의 귀재",
    lines = {
      { speaker = "순욱", text = "봉효, 이번 원정도 무리하지 마시오. 술잔도 조금 줄이고 말이오." },
      { speaker = "곽가", text = "문약, 허도의 곳간을 든든히 채워 주시니 내 몸이야 조금 축나도 괜찮소." },
    },
  },
  [pair_key("순욱", "순유")] = {
    title = "숙질의 조용한 계책",
    lines = {
      { speaker = "순유", text = "승상의 마음이 너무 급해지시는 듯합니다. 한 걸음 늦출 때가 왔소." },
      { speaker = "순욱", text = "공달, 내가 먼저 말하리다. 조정의 균형은 말이 아니라 타이름에 있소." },
    },
  },
  [pair_key("가후", "사마의")] = {
    title = "살아남는 지혜의 문답",
    lines = {
      { speaker = "사마의", text = "문화 공께서는 어찌 늘 한 발짝 물러선 자리에서 판을 다 보십니까?" },
      { speaker = "가후", text = "중달, 앞으로 나서는 자는 바람을 맞고, 곁에 서는 자는 바람의 방향을 읽는 법이오." },
    },
  },
  [pair_key("조운", "동윤")] = {
    title = "전선과 조정의 기강",
    lines = {
      { speaker = "동윤", text = "장군의 군영에는 헛된 사치도, 무질서한 소란도 없으니 마음까지 맑아집니다." },
      { speaker = "조운", text = "휴소 공께서 조정의 법도를 세워 주시기에 군사들도 믿고 행군할 수 있습니다." },
    },
  },
  [pair_key("감녕", "서성")] = {
    title = "붉은 비단 돛과 강변 방책",
    lines = {
      { speaker = "감녕", text = "문향, 밤물살 타고 적진에 불 지를 테니 자네는 강안의 깃발을 지켜 주시오." },
      { speaker = "서성", text = "흥패 장군께서 앞을 흔드시면 돌아오는 나루터만큼은 쇠벽처럼 막아 두겠습니다." },
    },
  },
  [pair_key("감녕", "반장")] = {
    title = "강가의 방울과 어둠의 올가미",
    lines = {
      { speaker = "반장", text = "방울 소리가 들리면 적의 눈길이 전부 장군 쪽으로 쏠립니다." },
      { speaker = "감녕", text = "좋아, 그 틈에 문규가 조용히 뒤통수를 덮치면 밤싸움은 끝이지!" },
    },
  },
  [pair_key("감녕", "한당")] = {
    title = "거친 선봉을 다독이는 노장",
    lines = {
      { speaker = "한당", text = "흥패, 바람이 바뀔 때 뱃머리를 너무 깊이 들이밀지 말게." },
      { speaker = "감녕", text = "의공 노장님 걱정 덕분에 이 몸도 요즘은 닻을 좀 내려놓고 싸웁니다." },
    },
  },
  [pair_key("감녕", "황개")] = {
    title = "노장의 화선과 방울의 함성",
    lines = {
      { speaker = "황개", text = "내 불배가 적진의 가운데를 찢어 놓으면 그대의 쾌선이 뛰어들면 되오." },
      { speaker = "감녕", text = "공복 공과 함께라면 강물 위에 두려울 돛대가 하나도 없소이다!" },
    },
  },
  [pair_key("주태", "서성")] = {
    title = "말 없는 두 방패의 경계",
    lines = {
      { speaker = "서성", text = "유평 장군께서 내영을 지키시니 전방 방어에만 마음을 쏟을 수 있습니다." },
      { speaker = "주태", text = "문향, 강바람이 매섭소. 겹겹이 세운 방책이 밤새 버티게 살피시오." },
    },
  },
  [pair_key("주태", "정봉")] = {
    title = "짧은 칼과 묵직한 호위",
    lines = {
      { speaker = "정봉", text = "눈길에서도 몸을 던지는 법을 장군께 배웠습니다." },
      { speaker = "주태", text = "칼끝보다 먼저 주군과 아군의 등을 보는 법을 잊지 마시오." },
    },
  },
  [pair_key("주태", "한당")] = {
    title = "강동 노장의 묵묵한 격려",
    lines = {
      { speaker = "한당", text = "몸에 새긴 흉터가 훈장이 된 사람이 바로 자네지." },
      { speaker = "주태", text = "의공 공께서 먼저 버텨 주셨기에 소장도 따라 설 수 있었습니다." },
    },
  },
  [pair_key("주태", "황개")] = {
    title = "늙은 호랑이와 말 없는 방패",
    lines = {
      { speaker = "황개", text = "싸움이 끝난 뒤에나 술잔을 드는 꼴이 나와 꼭 닮았구려." },
      { speaker = "주태", text = "할 일을 마치고 마시는 술이 가장 단 법입니다." },
    },
  },
  [pair_key("주태", "반장")] = {
    title = "강변의 두 파수꾼",
    lines = {
      { speaker = "반장", text = "어두운 갈대숲 쪽은 제가 이미 복병으로 채워 두었습니다." },
      { speaker = "주태", text = "좋소. 큰 소리 내지 말고 들어오는 그림자만 끊으시오." },
    },
  },
  [pair_key("주태", "여몽")] = {
    title = "학문하는 도독과 변함없는 무인",
    lines = {
      { speaker = "여몽", text = "유평, 이제는 내가 병법서에서 읽은 자리를 그대와 먼저 상의하고 싶소." },
      { speaker = "주태", text = "자명께서 그리 앞서가시니 소장은 그저 말없이 뒤를 받치겠습니다." },
    },
  },
  [pair_key("주태", "육손")] = {
    title = "젊은 대도독을 받치는 기둥",
    lines = {
      { speaker = "육손", text = "장군께서 진영의 중심을 잡아 주시니 젊은 병사들도 흔들리지 않습니다." },
      { speaker = "주태", text = "대도독의 지시가 곧 깃발이오. 그대로 따르겠습니다." },
    },
  },
  [pair_key("장료", "하후연")] = {
    title = "동서 전선의 두 질풍",
    lines = {
      { speaker = "하후연", text = "문원, 동쪽 합비의 바람과 서쪽 한중의 바람이 어째 닮았구려." },
      { speaker = "장료", text = "묘재 장군께서 서쪽을 빠르게 훑으시는 동안 저는 동쪽 성문을 단단히 닫아 두겠습니다." },
    },
  },
  [pair_key("장료", "조인")] = {
    title = "번성과 합비, 두 난공불락",
    lines = {
      { speaker = "조인", text = "문원, 포위된 성 안에서 버티는 기분은 결국 같은 것 아니겠소." },
      { speaker = "장료", text = "자효 장군의 뚝심이야말로 위군 모든 성주의 본보기입니다." },
    },
  },
  [pair_key("장료", "조홍")] = {
    title = "기병의 기세와 선봉의 규율",
    lines = {
      { speaker = "조홍", text = "그대가 앞장서면 병사들이 물러설 생각을 아예 접더군." },
      { speaker = "장료", text = "자렴 장군께서 재물과 보급을 아끼지 않고 밀어 주시는 덕분입니다." },
    },
  },
  [pair_key("장료", "곽가")] = {
    title = "전선의 칼날과 귀재의 눈",
    lines = {
      { speaker = "곽가", text = "문원은 한눈팔지 않고 적의 심장만 겨누니 참 보기 좋은 명장이오." },
      { speaker = "장료", text = "봉효 공께서 짚어 주신 허점을 따라 창을 뻗었을 뿐입니다." },
    },
  },
  [pair_key("장료", "순욱")] = {
    title = "허도의 문신과 회남의 방패",
    lines = {
      { speaker = "순욱", text = "동쪽이 편안해야 허도의 농사와 창고도 평온합니다." },
      { speaker = "장료", text = "문약 공의 노고를 알기에 합비의 성문은 한 걸음도 열지 않겠습니다." },
    },
  },
  [pair_key("서황", "장합")] = {
    title = "노련한 두 명장의 진법",
    lines = {
      { speaker = "서황", text = "준예, 군대의 질서는 함성이 아니라 북소리에 맞춘 발걸음에서 나옵니다." },
      { speaker = "장합", text = "공명 장군다운 말씀이오. 오늘 훈련도 한 치의 흐트러짐 없이 마쳤소." },
    },
  },
  [pair_key("서황", "조인")] = {
    title = "번성을 구한 창과 지킨 방패",
    lines = {
      { speaker = "조인", text = "장군이 정면으로 뚫고 들어오던 그날의 기세를 아직도 잊지 못하오." },
      { speaker = "서황", text = "안에서 끝까지 깃발을 지켜 주신 자효 장군께서 더 큰 공을 세우셨습니다." },
    },
  },
  [pair_key("곽가", "정욱")] = {
    title = "위기의 밤을 가른 두 책사",
    lines = {
      { speaker = "정욱", text = "봉효, 너무 날카로운 꾀는 때로 칼끝이 안으로 향할 때도 있소." },
      { speaker = "곽가", text = "중덕 공의 단단한 배짱이 뒤에 있으니 과감히 던져 볼 수 있는 것 아니겠소." },
    },
  },
  [pair_key("조운", "장익")] = {
    title = "절제와 충직이 만나는 행군",
    lines = {
      { speaker = "장익", text = "자룡 장군께서는 늘 군량을 아끼고 백성의 밭을 밟지 않으십니다." },
      { speaker = "조운", text = "백공, 나라의 기운은 적의 목이 아니라 백성의 평온함에서 자라는 법이오." },
    },
  },
  [pair_key("하후돈", "조인")] = {
    title = "조씨 일문의 두 버팀목",
    lines = {
      { speaker = "하후돈", text = "자효, 네가 지킨 성은 언제나 소문보다 더 단단히 버티더군." },
      { speaker = "조인", text = "원양 형님께서 군영의 기강을 바로 잡아 주시니 저도 흔들릴 수 없습니다." },
    },
  },
  [pair_key("하후돈", "악진")] = {
    title = "작은 거인과 애꾸눈 사령관",
    lines = {
      { speaker = "악진", text = "성벽이 아무리 높아도 가장 먼저 사다리에 오르는 발은 언제나 제 것입니다." },
      { speaker = "하후돈", text = "문겸, 용맹도 귀하지만 살아서 다음 성문도 열어 주게." },
    },
  },
  [pair_key("하후돈", "서황")] = {
    title = "절제와 충직의 무인들",
    lines = {
      { speaker = "서황", text = "원양 장군의 검소한 막사를 보고 병사들도 불평을 거두었습니다." },
      { speaker = "하후돈", text = "공명, 싸움도 나라도 결국 흐트러지지 않는 규율이 끝까지 지키는 법이오." },
    },
  },
  [pair_key("하후돈", "장합")] = {
    title = "진중의 엄격함과 유연한 지휘",
    lines = {
      { speaker = "장합", text = "장군께서 세워 두신 둔전과 보급로 덕분에 군사가 굶지 않고 행군합니다." },
      { speaker = "하후돈", text = "준예, 변화무쌍한 용병술이 있어 동서 전선이 한결 수월하오." },
    },
  },
  [pair_key("하후돈", "전위")] = {
    title = "고전 호위의 기개와 묵직한 신뢰",
    lines = {
      { speaker = "전위", text = "형님처럼 묵직한 눈빛을 보면 왠지 마음이 든든해집니다!" },
      { speaker = "하후돈", text = "악래, 주군 곁을 지키는 네 두 팔이 위군 최고의 방패다." },
    },
  },
  [pair_key("하후돈", "허저")] = {
    title = "호치와 대장군의 우직한 맹세",
    lines = {
      { speaker = "허저", text = "어지러운 말은 잘 모릅니다. 앞을 막으면 그냥 밀어붙이면 됩니다." },
      { speaker = "하후돈", text = "중강, 그 곧은 뚝심이 있기에 간사한 꾀가 진영에 발붙이지 못하오." },
    },
  },
  [pair_key("하후돈", "순욱")] = {
    title = "전선과 조정의 든든한 짝",
    lines = {
      { speaker = "순욱", text = "원양 장군께서 둔전과 치안을 맡아 주시니 허도의 걱정이 절반으로 줄었습니다." },
      { speaker = "하후돈", text = "문약, 그대가 후방을 밝혀 주는 한 앞선의 칼날은 녹슬지 않소." },
    },
  },
  [pair_key("하후연", "서황")] = {
    title = "신속과 절제의 교차 전술",
    lines = {
      { speaker = "서황", text = "묘재, 그대가 빠르게 적의 숨통을 조이면 내가 정면을 굳게 막겠습니다." },
      { speaker = "하후연", text = "공명, 서로의 보폭만 맞으면 어떤 관문도 반나절을 못 버틸 것이오." },
    },
  },
  [pair_key("하후연", "조홍")] = {
    title = "일문 기병 장수들의 경쟁",
    lines = {
      { speaker = "조홍", text = "이번에도 가장 먼저 언덕을 넘는 말은 내 말일 것 같군." },
      { speaker = "하후연", text = "자렴, 이기거든 술 한 독 내기라도 해 보세나!" },
    },
  },
  [pair_key("하후연", "조인")] = {
    title = "서쪽 산길과 남쪽 성벽",
    lines = {
      { speaker = "조인", text = "서쪽 고개가 조용해야 남쪽 성을 지키는 내 마음도 놓이오." },
      { speaker = "하후연", text = "자효, 눈 깜짝할 새 다녀와 길목마다 깃발을 꽂아 두겠습니다." },
    },
  },
  [pair_key("서황", "허저")] = {
    title = "호랑이 힘과 명장의 절도",
    lines = {
      { speaker = "허저", text = "공명 장군 진영은 줄이 너무 반듯해서 기지개 켜기도 조심스럽구려." },
      { speaker = "서황", text = "중강, 그 질서가 있기에 자네의 큰 힘도 제때에 온전히 쓰이는 법이오." },
    },
  },
  [pair_key("조인", "조홍")] = {
    title = "사촌 형제의 거친 농담과 맹세",
    lines = {
      { speaker = "조홍", text = "형님, 또 성문 걸어 잠그고 버틸 생각이라면 이번엔 내 말도 밖에 세워 두오." },
      { speaker = "조인", text = "자렴, 성 안이 좁다고 불평 말고 기병으로 적의 뒤통수나 시원하게 쳐 주게." },
    },
  },
  [pair_key("조인", "장합")] = {
    title = "지키는 명장과 흔드는 명장",
    lines = {
      { speaker = "장합", text = "자효 장군께서 중심을 버텨 주셔야 옆길로 돌 틈도 생깁니다." },
      { speaker = "조인", text = "준예, 서로 다른 재주가 한 깃발 아래 모였으니 당할 자가 없소." },
    },
  },
  [pair_key("조인", "악진")] = {
    title = "성벽을 오르는 선봉과 지키는 주군",
    lines = {
      { speaker = "악진", text = "번성 밖 목책도 제가 먼저 뛰어넘어 열어 두겠습니다." },
      { speaker = "조인", text = "문겸, 그 기세를 믿소. 다만 뒤의 깃발을 잊지 말고 따라오게." },
    },
  },
  [pair_key("조인", "가후")] = {
    title = "묵직한 수성과 깊은 속셈",
    lines = {
      { speaker = "가후", text = "장군께서는 적의 함성에도 눈썹 하나 까딱하지 않으시더군요." },
      { speaker = "조인", text = "문화 공께서 짚어 주신 큰 흐름을 믿기에 흔들리지 않을 뿐입니다." },
    },
  },
  [pair_key("조인", "순욱")] = {
    title = "전방 성주와 후방 재상",
    lines = {
      { speaker = "순욱", text = "자효 장군이 남방을 막아 주시는 동안 중원의 농사가 다시 살아났습니다." },
      { speaker = "조인", text = "문약 공의 정성이 성벽 돌 하나보다 더 든든합니다." },
    },
  },
  [pair_key("곽가", "순유")] = {
    title = "두 책사의 날카로운 호흡",
    lines = {
      { speaker = "순유", text = "봉효, 너무 과감한 수는 적도 놀라지만 아군도 숨을 멈추게 하오." },
      { speaker = "곽가", text = "공달 공의 조용한 마무리가 늘 빈틈을 채워 주시니 마음 놓고 던집니다." },
    },
  },
  [pair_key("곽가", "가후")] = {
    title = "귀재와 독사의 조용한 미소",
    lines = {
      { speaker = "가후", text = "봉효는 적의 기질을 읽는 눈이 무서울 만큼 정확하구려." },
      { speaker = "곽가", text = "문화 공에 비하면 저는 아직 젊은 호기심에 기댈 뿐입니다." },
    },
  },
  [pair_key("곽가", "진군")] = {
    title = "전선의 기지와 조정의 법도",
    lines = {
      { speaker = "진군", text = "전쟁이 끝난 뒤를 생각하면 법과 기준을 미리 다듬어 두어야 합니다." },
      { speaker = "곽가", text = "장문, 나는 오늘의 승부를 풀 터이니 내일의 질서는 그대가 맡아 주시오." },
    },
  },
  [pair_key("가후", "순유")] = {
    title = "말 없는 두 거장의 대화",
    lines = {
      { speaker = "순유", text = "문화 공께서는 오늘 회의에서도 끝까지 말씀을 아끼시더군요." },
      { speaker = "가후", text = "공달 공께서 이미 정답을 내놓으셨는데 헛된 말을 보탤 까닭이 있겠소." },
    },
  },
  [pair_key("조운", "마량")] = {
    title = "백미의 지혜와 맑은 충정",
    lines = {
      { speaker = "마량", text = "자룡 장군께서는 늘 군영의 질서를 먼저 세우셔서 문서 다루기가 수월합니다." },
      { speaker = "조운", text = "계상 공께서 형주의 민심을 어루만져 주시니 전선의 발걸음도 한결 가볍습니다." },
    },
  },
  [pair_key("조운", "마속")] = {
    title = "노장의 경계와 젊은 재기",
    lines = {
      { speaker = "마속", text = "산 위에 진을 치면 내려다보는 형세로 적을 압도할 수 있습니다." },
      { speaker = "조운", text = "유상, 책의 문장보다 병사가 마실 물길과 내려올 길부터 먼저 살피시오." },
    },
  },
  [pair_key("황충", "관평")] = {
    title = "백발의 활과 젊은 창끝",
    lines = {
      { speaker = "관평", text = "노장군께서 활로 위쪽을 누르시면 제가 기병을 이끌고 성문을 열겠습니다." },
      { speaker = "황충", text = "호부견자로구나! 그 패기면 정군산이 아니라 천하의 어떤 고개도 넘겠다." },
    },
  },
  [pair_key("황충", "마초")] = {
    title = "서량의 기세와 노장의 기백",
    lines = {
      { speaker = "마초", text = "한승 장군의 활시위 소리는 서북의 매서운 바람을 닮았습니다." },
      { speaker = "황충", text = "맹기, 말 위에서 창을 눕히는 솜씨는 천하가 다 알아주는 명품이지!" },
    },
  },
  [pair_key("황충", "제갈량")] = {
    title = "노장의 자존심을 깨운 한마디",
    lines = {
      { speaker = "제갈량", text = "장군께서는 이제 기운이 예전 같지 않으시니 이번 산길은 쉬시는 게 어떻소?" },
      { speaker = "황충", text = "승상, 늙은 말도 쇠사슬을 끊고 달릴 줄 압니다! 앞장서게 해 주시오!" },
    },
  },
  [pair_key("마초", "위연")] = {
    title = "서북의 두 사나운 창날",
    lines = {
      { speaker = "위연", text = "맹기 장군의 기병이 오른쪽을 쓸면 왼쪽은 내 창으로 뚫어 버리겠소." },
      { speaker = "마초", text = "문장, 겁 없는 눈빛이 마음에 드는군. 오늘 누가 먼저 깃발을 꺾는지 겨뤄 봅시다." },
    },
  },
  [pair_key("마초", "방덕")] = {
    title = "갈라진 깃발, 남아 있는 무인의 예",
    lines = {
      { speaker = "방덕", text = "옛 주군에 대한 정은 가슴에 두되, 전장에서는 각자의 깃발을 위해 싸웁니다." },
      { speaker = "마초", text = "영명, 그대의 곧은 절개를 알기에 오히려 창을 겨눌 때 마음이 무겁구려." },
    },
  },
  [pair_key("마초", "법정")] = {
    title = "촉한의 서쪽 바람을 연 두 사람",
    lines = {
      { speaker = "법정", text = "맹기 장군께서 성 밖에 모습을 드러내시니 적들이 싸우기도 전에 흔들립니다." },
      { speaker = "마초", text = "효직 공의 정교한 계산 덕분에 내 기병도 헛된 피를 덜 흘릴 수 있었습니다." },
    },
  },
  [pair_key("위연", "장익")] = {
    title = "날카로운 공세와 묵직한 제동",
    lines = {
      { speaker = "장익", text = "문장, 공을 세우는 것도 좋지만 뒤따르는 수레의 숨소리도 좀 들으시오." },
      { speaker = "위연", text = "백공, 잔소리는 길어도 네가 지킨 보루가 무너진 적은 한 번도 없었지." },
    },
  },
  [pair_key("위연", "동윤")] = {
    title = "거친 전선과 엄정한 조정",
    lines = {
      { speaker = "동윤", text = "장군의 무공은 나라의 기둥이나, 군영의 법도 역시 무공만큼 귀합니다." },
      { speaker = "위연", text = "휴소 공의 곧은 붓끝은 가끔 적의 창보다 더 따갑구려." },
    },
  },
  [pair_key("위연", "마속")] = {
    title = "야심과 재기가 부딪힌 군영",
    lines = {
      { speaker = "마속", text = "큰 판을 흔들려면 기존의 길에서 벗어난 대담한 발상이 필요합니다." },
      { speaker = "위연", text = "말은 그럴듯하군. 그러나 칼을 맞대는 건 결국 피 흘리는 병사들이란 걸 잊지 마시오." },
    },
  },
  [pair_key("위연", "관흥")] = {
    title = "선봉의 기개를 잇는 젊은 피",
    lines = {
      { speaker = "관흥", text = "위 장군께서 맨 앞을 가르실 때 제 기병이 바로 뒤를 이어 들어가겠습니다." },
      { speaker = "위연", text = "좋아! 아버님 못지않은 매서운 기세로군. 흔들리지 말고 따라오게!" },
    },
  },
  [pair_key("위연", "장포")] = {
    title = "거침없는 두 목소리의 호흡",
    lines = {
      { speaker = "장포", text = "적의 진문이 열리자마자 내가 한 번에 들이박겠습니다!" },
      { speaker = "위연", text = "하하, 기세는 최고구나! 다만 창끝이 꺾이기 전에 내 신호를 꼭 보거라." },
    },
  },
  [pair_key("강유", "왕평")] = {
    title = "험준한 북벌길의 상반된 두 눈",
    lines = {
      { speaker = "왕평", text = "백약, 저 산 너머로 들어가면 군량 수레가 이틀은 늦어집니다." },
      { speaker = "강유", text = "자균 장군 덕분에 무리수를 한 번 더 되짚어 봅니다. 경계를 단단히 세워 주십시오." },
    },
  },
  [pair_key("강유", "장완")] = {
    title = "전선의 꿈과 후방의 버팀목",
    lines = {
      { speaker = "장완", text = "백약, 젊은 뜻은 귀하나 나라의 곡식 창고가 먼저 숨을 고를 시간이 필요하오." },
      { speaker = "강유", text = "공염 공의 말씀이 옳습니다. 이번 계절엔 보급선과 훈련부터 다듬겠습니다." },
    },
  },
  [pair_key("강유", "비의")] = {
    title = "부딪힌 속도와 조율의 지혜",
    lines = {
      { speaker = "비의", text = "대병을 모두 내보내기보다 작은 정예로 북쪽의 긴장을 유지하는 편이 낫습니다." },
      { speaker = "강유", text = "문위 공의 안목이 늘 성도를 지켜 주십니다. 다만 기회는 놓치지 않겠습니다." },
    },
  },
  [pair_key("강유", "동윤")] = {
    title = "전장의 열기와 궁정의 저울",
    lines = {
      { speaker = "동윤", text = "백성들이 안심하고 밭을 갈 수 있어야 북벌의 깃발도 오래 휘날립니다." },
      { speaker = "강유", text = "휴소 공의 곧은 충언을 가슴에 새기고 돌아가겠습니다." },
    },
  },
  [pair_key("정보", "한당")] = {
    title = "강동 초창기 두 노장의 침묵",
    lines = {
      { speaker = "한당", text = "덕모, 우리 손에 묻은 강바람과 쇠비린내가 벌써 몇 십 년째인가." },
      { speaker = "정보", text = "의공, 남은 힘까지 보태어 이 강이 흔들리지 않도록 단단히 붙듭시다." },
    },
  },
  [pair_key("정보", "노숙")] = {
    title = "노장의 뼈대와 대부의 안목",
    lines = {
      { speaker = "노숙", text = "덕모 공께서 중심을 잡아 주시기에 동맹의 의논도 무게가 실립니다." },
      { speaker = "정보", text = "자경, 큰 그림을 보는 그대의 눈이 강동의 앞날을 넓혀 주고 있소." },
    },
  },
  [pair_key("정보", "여몽")] = {
    title = "거친 소년이 대도독으로 선 날",
    lines = {
      { speaker = "정보", text = "자명, 예전에 무모하게 뛰어다니던 그 아이가 이제는 군영의 기둥이 되었구려." },
      { speaker = "여몽", text = "노장군님의 따끔한 꾸짖음이 있었기에 지금의 제가 있습니다." },
    },
  },
  [pair_key("정보", "육손")] = {
    title = "강동 세대를 잇는 묵직한 인사",
    lines = {
      { speaker = "육손", text = "선배님들께서 닦아 두신 수군 덕분에 저도 두려움 없이 물길을 읽습니다." },
      { speaker = "정보", text = "백언, 물살이 거세질수록 차분한 눈으로 배의 방향을 잡아 주시오." },
    },
  },
  [pair_key("정보", "서성")] = {
    title = "노련한 수문장과 강안의 젊은 방패",
    lines = {
      { speaker = "서성", text = "강변 초소와 봉화대를 빈틈없이 이어 두었습니다." },
      { speaker = "정보", text = "문향, 작은 틈도 허락하지 않는 그 성정이야말로 강동의 복이오." },
    },
  },
  [pair_key("황개", "장소")] = {
    title = "무장의 화통함과 원로의 엄격함",
    lines = {
      { speaker = "장소", text = "공복, 때로는 말보다 행동이 앞서 주변을 깜짝 놀라게 하시는구려." },
      { speaker = "황개", text = "자포 공이 책상 앞에서 나라를 지켜 주시니 늙은 무인은 불속으로 뛰어들 뿐이오." },
    },
  },
  [pair_key("순욱", "정욱")] = {
    title = "후방의 등불과 전선의 단단한 방패",
    lines = {
      { speaker = "정욱", text = "문약, 너무 선비처럼 어루만지기만 하면 난세의 사나운 무리를 못 누릅니다." },
      { speaker = "순욱", text = "중덕, 그래서 그대의 단단한 결단과 나의 치안이 함께 있어야 하는 것 아니겠소." },
    },
  },
  [pair_key("정보", "정봉")] = {
    title = "백발의 눈빛과 젊은 칼날",
    lines = {
      { speaker = "정보", text = "승연, 강바람이 차가워졌으니 오늘 순찰은 배 한 척을 더 붙이게." },
      { speaker = "정봉", text = "노장군님 말씀대로 물살 어귀마다 횃불과 소선을 배치해 두겠습니다." },
    },
  },
  [pair_key("정보", "장굉")] = {
    title = "칼과 붓이 맞잡은 강동의 첫날",
    lines = {
      { speaker = "장굉", text = "덕모 공께서 앞을 지켜 주신 덕분에 나라의 문서와 예법이 제자리를 찾았습니다." },
      { speaker = "정보", text = "자강, 뼈대를 세우는 글이 있어야 우리 창끝도 방향을 잃지 않는 법이오." },
    },
  },
  [pair_key("황개", "장굉")] = {
    title = "호탕한 무인과 차분한 문장가",
    lines = {
      { speaker = "황개", text = "자강 공, 내 글씨는 삐뚤빼뚤해도 충성심만큼은 반듯하오!" },
      { speaker = "장굉", text = "공복 장군의 굵은 마음이 곧 강동에서 가장 아름다운 문장입니다." },
    },
  },
  [pair_key("황개", "노숙")] = {
    title = "적벽 전야의 침묵과 믿음",
    lines = {
      { speaker = "노숙", text = "공복 장군께서 불길을 열어 주신다면 천하의 흐름이 단숨에 바뀔 것입니다." },
      { speaker = "황개", text = "자경 대부, 늙은 배 한 척쯤 재로 변해도 이 강만 지켜 내면 남는 장사요." },
    },
  },
  [pair_key("황개", "여몽")] = {
    title = "선봉 노장과 성장한 후배",
    lines = {
      { speaker = "여몽", text = "공복 장군님, 요즘은 병법서를 펼칠 때마다 장군님과 뛰던 싸움이 떠오릅니다." },
      { speaker = "황개", text = "자명, 칼끝에 지혜가 얹히니 이제야 진정한 강동의 대들보로구나." },
    },
  },
  [pair_key("조홍", "장합")] = {
    title = "호쾌한 군비와 유연한 용병",
    lines = {
      { speaker = "조홍", text = "준예, 좋은 갑옷과 말은 내가 구해 올 테니 전선에서 맘껏 펼쳐 보시오." },
      { speaker = "장합", text = "자렴 장군의 넉넉한 지원 덕분에 기병들이 한 번도 기세를 잃지 않소." },
    },
  },
  [pair_key("조홍", "우금")] = {
    title = "넉넉한 인심과 칼 같은 기강",
    lines = {
      { speaker = "우금", text = "군량을 넉넉히 나누는 일만큼이나 제때 회수하는 규율도 중요합니다." },
      { speaker = "조홍", text = "하하, 문칙이 옆에 있으니 내 곳간이 헛되이 비어 날 걱정은 없겠군." },
    },
  },
  [pair_key("조홍", "악진")] = {
    title = "성벽을 향한 두 선봉의 경쟁",
    lines = {
      { speaker = "악진", text = "자렴 장군께서 기병으로 성문을 흔드시면 제가 사다리로 먼저 오르겠습니다." },
      { speaker = "조홍", text = "문겸, 이번엔 누가 먼저 성루에 깃발을 꽂는지 보자고!" },
    },
  },
  [pair_key("조홍", "허저")] = {
    title = "호탕한 두 장수의 어깨동무",
    lines = {
      { speaker = "허저", text = "자렴 장군이 고기와 술을 넉넉히 주니 훈련도 거뜬합니다." },
      { speaker = "조홍", text = "중강, 배부른 호랑이가 훨씬 더 무서운 법이지!" },
    },
  },
  [pair_key("조홍", "전위")] = {
    title = "괴력과 재력이 만나는 진영",
    lines = {
      { speaker = "전위", text = "새로 맞춘 철극 자루가 손에 착 감기는군. 고맙소, 장군!" },
      { speaker = "조홍", text = "악래의 손에 들린 무기는 쇠붙이 값의 열 배는 하는 법이오." },
    },
  },
  [pair_key("순욱", "가후")] = {
    title = "왕도의 등불과 냉철한 거울",
    lines = {
      { speaker = "순욱", text = "문화 공, 지나친 의심은 사람을 떠나게 만들고 지나친 방심은 화를 부릅니다." },
      { speaker = "가후", text = "문약 공의 맑은 기준이 있기에 저 같은 사람도 제때 물러설 줄 압니다." },
    },
  },
  [pair_key("순욱", "왕랑")] = {
    title = "허도의 조정에서 나눈 예법과 평정",
    lines = {
      { speaker = "왕랑", text = "문약 공께서 중심을 잡아 주시니 흩어진 선비들도 다시 모여듭니다." },
      { speaker = "순욱", text = "경흥 공의 원만한 화해가 조정의 모난 구석을 둥글게 다듬어 주십니다." },
    },
  },
  [pair_key("순욱", "만총")] = {
    title = "행정과 형법의 단단한 맞물림",
    lines = {
      { speaker = "만총", text = "백녕의 고을에서는 백성들이 법을 두려워하면서도 억울해하지 않습니다." },
      { speaker = "순욱", text = "문약 공께서 내려 주신 공평한 원칙을 그대로 지켰을 뿐입니다." },
    },
  },
  [pair_key("가후", "진군")] = {
    title = "조용한 통찰과 공정한 제도",
    lines = {
      { speaker = "진군", text = "나라가 오래 가려면 사람의 재주보다 제도의 반듯함을 믿어야 합니다." },
      { speaker = "가후", text = "장문 공의 말이 옳소. 나는 다만 제도가 미처 못 보는 그림자를 지킬 뿐이오." },
    },
  },
  [pair_key("가후", "만총")] = {
    title = "차가운 눈빛과 흔들림 없는 잣대",
    lines = {
      { speaker = "만총", text = "변란이 싹트기 전에 먼저 뿌리를 보는 안목은 문화 공을 따라갈 자가 없습니다." },
      { speaker = "가후", text = "백녕처럼 끝까지 버틸 줄 아는 성주가 있으니 계책도 비로소 힘을 얻소." },
    },
  },
  [pair_key("곽가", "만총")] = {
    title = "전선의 기발함과 성벽의 인내",
    lines = {
      { speaker = "곽가", text = "백녕이 성문을 닫고 버티기만 하면 저쪽 대군도 제풀에 지쳐 버리지." },
      { speaker = "만총", text = "봉효 공께서 퇴로와 보급을 짚어 주시니 성 안에서도 든든합니다." },
    },
  },
  [pair_key("곽가", "종요")] = {
    title = "귀재와 명필의 서북 구상",
    lines = {
      { speaker = "종요", text = "서쪽은 말로 어루만지고 동쪽은 번개처럼 치는 것이 가장 적은 피를 씁니다." },
      { speaker = "곽가", text = "원상 공과 한마음이니 관중과 중원이 한 폭의 지도처럼 또렷이 보입니다." },
    },
  },
  [pair_key("장료", "가후")] = {
    title = "명장의 결단과 모사의 침묵",
    lines = {
      { speaker = "가후", text = "합비에서 병사들을 이끄신 기세는 병법서의 구절 그대로였소." },
      { speaker = "장료", text = "문화 공께서 짚어 주신 적의 조급함이 그대로 맞아떨어졌을 뿐입니다." },
    },
  },
  [pair_key("하후돈", "곽가")] = {
    title = "엄격한 사령관과 자유로운 귀재",
    lines = {
      { speaker = "하후돈", text = "봉효, 술잔을 좀 줄이고 몸부터 챙겨야 다음 원정도 함께 가지 않겠나." },
      { speaker = "곽가", text = "원양 형님 걱정 덕분에 이 몸도 한참은 더 머리를 굴릴 수 있겠습니다." },
    },
  },
  [pair_key("장합", "악진")] = {
    title = "유연한 기동과 꺾이지 않는 돌파",
    lines = {
      { speaker = "악진", text = "준예 장군의 진형 변화 덕분에 정면의 화살이 절반으로 줄었습니다." },
      { speaker = "장합", text = "문겸처럼 주저 없이 뛰어드는 선봉이 있어야 변화도 빛을 발하지." },
    },
  },
  [pair_key("장합", "우금")] = {
    title = "변화와 원칙이 어우러진 진영",
    lines = {
      { speaker = "우금", text = "준예, 지나치게 빠른 기동은 후속 보병이 따라오기 버거울 때가 있소." },
      { speaker = "장합", text = "문칙의 엄한 대열이 뒤를 받쳐 주기에 앞의 기동도 믿고 펼칠 수 있소." },
    },
  },
  [pair_key("장합", "허저")] = {
    title = "날렵한 용병과 묵직한 괴력",
    lines = {
      { speaker = "허저", text = "장합 장군 명령은 복잡할 때도 있지만, 시키는 대로 뛰면 늘 이기더군!" },
      { speaker = "장합", text = "중강이 한 번 밀어 주면 내 열 가지 진법보다 훨씬 시원하게 뚫립니다." },
    },
  },
  [pair_key("악진", "허저")] = {
    title = "작은 몸집과 거대한 호치의 기백",
    lines = {
      { speaker = "악진", text = "중강, 성문을 부수는 일은 자네가 맡게. 성벽 위는 내가 먼저 오르겠네!" },
      { speaker = "허저", text = "하하, 좋다! 누가 더 먼저 성 안 광장에 도착하는지 보자고!" },
    },
  },
  [pair_key("왕랑", "진군")] = {
    title = "노신들의 대화, 예와 법의 균형",
    lines = {
      { speaker = "왕랑", text = "장문, 세월이 흐르며 제도가 굳어지면 민심도 함께 식기 마련이오." },
      { speaker = "진군", text = "경흥 공 말씀처럼 법의 엄정함에 예법의 온기를 잃지 않도록 살피겠습니다." },
    },
  },
  [pair_key("주유", "육손")] = {
    title = "강동의 첫 천재와 마지막 천재",
    lines = {
      { speaker = "주유", text = "백언, 물길의 굽이만 보지 말고 그 위에 부는 계절의 바람도 읽으시오." },
      { speaker = "육손", text = "대도독께서 닦아 두신 맑은 기운을 이어받아 강을 지켜 내겠습니다." },
    },
  },
  [pair_key("주유", "주태")] = {
    title = "화려한 선율과 말 없는 강철 방패",
    lines = {
      { speaker = "주유", text = "유평 장군, 조용히 서 계시는 것만으로도 진영의 허리가 단단해집니다." },
      { speaker = "주태", text = "도독께서 앞을 열어 주시니 소장은 그저 물러서지 않을 뿐입니다." },
    },
  },
  [pair_key("주유", "한당")] = {
    title = "젊은 대도독을 받친 노장의 노 젓기",
    lines = {
      { speaker = "한당", text = "공근, 적선이 뱃머리를 맞출 때 쇠사슬을 푸는 건 내게 맡기시오." },
      { speaker = "주유", text = "의공 노장님의 한 마디가 젊은 수군 백 명보다 더 든든합니다." },
    },
  },
  [pair_key("주유", "장굉")] = {
    title = "강동을 울린 문장과 수군의 기상",
    lines = {
      { speaker = "장굉", text = "공근의 맑은 지휘 덕분에 백성들도 난세를 잊고 장사를 이어 갑니다." },
      { speaker = "주유", text = "자강 선생께서 후방의 글을 지켜 주시기에 저는 강 위에서만 마음껏 싸웁니다." },
    },
  },
  [pair_key("노숙", "여몽")] = {
    title = "학문으로 거듭난 영웅의 등용문",
    lines = {
      { speaker = "노숙", text = "자명, 예전의 거친 무장이 아니라 이제는 나라를 짊어질 큰 그릇이 되었구려." },
      { speaker = "여몽", text = "자경 대부께서 등을 두드려 주시지 않았다면 지금의 저도 없었습니다." },
    },
  },
  [pair_key("노숙", "육손")] = {
    title = "큰 안목이 알아본 조용한 후계자",
    lines = {
      { speaker = "노숙", text = "백언, 강동의 앞날은 서두르는 칼이 아니라 기다릴 줄 아는 머리에 있소." },
      { speaker = "육손", text = "자경 대부의 깊은 뜻을 잊지 않고 묵묵히 때를 헤아리겠습니다." },
    },
  },
  [pair_key("노숙", "주태")] = {
    title = "동맹의 대부와 말 없는 충신",
    lines = {
      { speaker = "노숙", text = "유평 장군, 말은 적지만 그대가 쥔 의리는 누구보다 무겁소." },
      { speaker = "주태", text = "대부께서 나라의 큰길을 지켜 주시니 소장은 곁에서 창을 들 뿐입니다." },
    },
  },
  [pair_key("노숙", "한당")] = {
    title = "노련한 수군장과 너그러운 대부",
    lines = {
      { speaker = "한당", text = "자경 대부 덕분에 오랜 세월 싸운 노장들도 고개를 들고 다닙니다." },
      { speaker = "노숙", text = "의공 공의 땀으로 세운 강동인데 어찌 공을 잊을 수 있겠소." },
    },
  },
  [pair_key("여몽", "육손")] = {
    title = "형주를 취하던 날의 스승과 제자",
    lines = {
      { speaker = "여몽", text = "백언, 내가 병석에 눕거든 그대가 조용히 강동의 깃발을 이어받으시오." },
      { speaker = "육손", text = "자명 공의 치밀한 포석을 본받아 한 치의 빈틈도 남기지 않겠습니다." },
    },
  },
  [pair_key("여몽", "한당")] = {
    title = "노장의 경험과 대도독의 책략",
    lines = {
      { speaker = "한당", text = "자명, 이제는 자네의 병법 이야기가 내 오랜 경험보다 더 정확하구려." },
      { speaker = "여몽", text = "노장군님께서 거친 물살을 먼저 견뎌 주신 덕분입니다." },
    },
  },
  [pair_key("여몽", "반장")] = {
    title = "소리 없는 매복과 완벽한 마무리",
    lines = {
      { speaker = "반장", text = "도독, 강변 갈대숲의 모든 나루에 밧줄과 병사를 숨겨 두었습니다." },
      { speaker = "여몽", text = "문규, 오늘 밤은 큰 함성 없이 조용히 판을 닫아 버립시다." },
    },
  },
  [pair_key("육손", "한당")] = {
    title = "젊은 대도독을 믿어 준 노장의 의리",
    lines = {
      { speaker = "한당", text = "처음엔 젊은 그대가 미덥지 않았소만, 이제는 진심으로 고개를 숙이오." },
      { speaker = "육손", text = "의공 장군께서 중심을 잡아 주시기에 병사들도 흔들리지 않고 따릅니다." },
    },
  },
  [pair_key("손권", "황개")] = {
    title = "노장의 충정과 젊은 군주의 눈물",
    lines = {
      { speaker = "손권", text = "공복 공, 몸을 아끼지 않고 불길 속으로 드신 뜻을 어찌 잊겠소." },
      { speaker = "황개", text = "주군께서 이 강을 지켜 주시는 한 늙은 몸이 아까울 까닭이 없습니다." },
    },
  },
  [pair_key("손권", "제갈근")] = {
    title = "온화한 재상과 주군의 깊은 신뢰",
    lines = {
      { speaker = "손권", text = "자유 공이 전한 말은 거친 바람도 잔잔하게 가라앉히는 힘이 있소." },
      { speaker = "제갈근", text = "폐하께서 끝까지 믿어 주시기에 어떤 험한 사신길도 두렵지 않습니다." },
    },
  },
  [pair_key("손권", "제갈각")] = {
    title = "총명한 젊은이와 노군의 경계",
    lines = {
      { speaker = "손권", text = "원손, 재주가 날카로울수록 먼저 주위의 마음을 얻는 법을 배우거라." },
      { speaker = "제갈각", text = "폐하의 깊으신 뜻을 받들어 과욕을 삼가고 실력을 다지겠습니다." },
    },
  },
  [pair_key("장비", "위연")] = {
    title = "두 사나운 호랑이의 호쾌한 웃음",
    lines = {
      { speaker = "장비", text = "문장! 오늘도 적 진문을 단숨에 부수러 같이 뛰어 볼까!" },
      { speaker = "위연", text = "좋소, 익덕 장군! 누가 먼저 성 안 광장에 도착하는지 겨뤄 봅시다!" },
    },
  },
  [pair_key("장비", "방통")] = {
    title = "거친 장수와 파격적인 책사의 호흡",
    lines = {
      { speaker = "방통", text = "장군께서 크게 한 번 호통을 쳐 주시면 내 꾀가 두 배로 잘 먹힙니다." },
      { speaker = "장비", text = "하하! 사원 선생이 앞길을 트면 내 사모는 거칠 것이 없지!" },
    },
  },
  [pair_key("장비", "관평")] = {
    title = "조카에게 건넨 삼촌의 묵직한 격려",
    lines = {
      { speaker = "장비", text = "관평아, 네 아버님 곁에서 배우느라 고생이 많구나! 그래도 기죽지 마라!" },
      { speaker = "관평", text = "삼촌의 호쾌한 기개도 늘 본받고 있습니다. 결코 뒤처지지 않겠습니다." },
    },
  },
  [pair_key("유비", "관흥")] = {
    title = "선친의 의리를 잇는 젊은 장수",
    lines = {
      { speaker = "관흥", text = "폐하, 아버님의 이름이 부끄럽지 않도록 언제나 맨 앞에 서겠습니다." },
      { speaker = "유비", text = "내 사랑하는 조카야, 용맹도 귀하지만 부디 몸을 아껴 오래 곁을 지켜 다오." },
    },
  },
  [pair_key("유비", "장포")] = {
    title = "익덕의 호통을 닮은 젊은 창끝",
    lines = {
      { speaker = "장포", text = "폐하! 아버님께서 지켜 오신 길을 이 장포가 끝까지 열겠습니다!" },
      { speaker = "유비", text = "네 목소리를 들으니 아우가 다시 곁에 선 듯 가슴이 뜨거워지는구나." },
    },
  },
  [pair_key("장합", "전위")] = {
    title = "유연한 지형술과 철극의 문지기",
    lines = {
      { speaker = "장합", text = "악래, 진영의 정문만큼은 자네의 쌍철극이 서 있어 든든하오." },
      { speaker = "전위", text = "준예 장군이 짠 울타리 안쪽은 쥐 한 마리도 못 지나가지!" },
    },
  },
  [pair_key("악진", "전위")] = {
    title = "성벽 선봉과 주군 호위의 기개",
    lines = {
      { speaker = "악진", text = "성문을 부수러 갈 때 내 뒤에서 화살만 막아 주면 고맙겠네." },
      { speaker = "전위", text = "문겸이 앞장서는 싸움이면 내 두 팔이 부러져도 따라가지!" },
    },
  },
  [pair_key("우금", "허저")] = {
    title = "엄정한 군율과 우직한 힘의 조화",
    lines = {
      { speaker = "우금", text = "중강, 밤중엔 불빛도 소리도 줄여야 경계병의 눈이 밝아지오." },
      { speaker = "허저", text = "알겠소, 문칙! 오늘은 코도 좀 조용히 골아 보겠소." },
    },
  },
  [pair_key("우금", "전위")] = {
    title = "규율의 방패와 괴력의 창",
    lines = {
      { speaker = "우금", text = "악래의 용맹이 진영의 규칙 안에서 빛나니 당할 자가 없소." },
      { speaker = "전위", text = "형님이 시키는 자리에서 한 발짝도 안 물러서면 그만 아니겠소!" },
    },
  },
  [pair_key("서황", "전위")] = {
    title = "절도 있는 명장과 충직한 호위",
    lines = {
      { speaker = "서황", text = "악래, 그대의 꺾이지 않는 충성심이 곧 우리 군영의 기둥이오." },
      { speaker = "전위", text = "공명 장군처럼 말없이 군기를 잡는 분이 있어 진중이 고요합니다." },
    },
  },
  [pair_key("만총", "장합")] = {
    title = "성벽의 고집과 들판의 날렵함",
    lines = {
      { speaker = "만총", text = "준예 장군, 성 안의 곡식은 넉넉하니 바깥에서 마음껏 적을 흔들어 주시오." },
      { speaker = "장합", text = "백녕이 지켜 주는 성문은 언제 돌아와도 활짝 열려 있어 든든하오." },
    },
  },
  [pair_key("만총", "허저")] = {
    title = "엄한 성주와 든든한 호치",
    lines = {
      { speaker = "만총", text = "중강이 성루 앞에 서 있기만 해도 적의 기세가 반은 꺾이는구려." },
      { speaker = "허저", text = "성을 지키는 일이라면 복잡한 꾀 없이 그냥 버티면 되는 거 아니오!" },
    },
  },
  [pair_key("만총", "전위")] = {
    title = "밤의 파수꾼들이 나눈 짧은 약속",
    lines = {
      { speaker = "전위", text = "성문 빗장은 제가 직접 밀어 두었습니다. 끄떡없을 겁니다." },
      { speaker = "만총", text = "고맙소, 악래. 그대가 문 앞에 서 있으니 안심하고 장부를 볼 수 있겠군." },
    },
  },
  [pair_key("관우", "강유")] = {
    title = "세대를 넘어 흐르는 붉은 의기",
    lines = {
      { speaker = "강유", text = "장군의 이름과 절개가 서북 땅까지 울려 퍼졌음을 잘 압니다." },
      { speaker = "관우", text = "젊은 장수여, 공적보다 신의를 먼저 품는다면 하늘도 그대를 도울 것이다." },
    },
  },
  [pair_key("유비", "동윤")] = {
    title = "선주의 당부와 곧은 문관의 서약",
    lines = {
      { speaker = "유비", text = "휴소, 조정에서 바른말을 하는 이가 사라지면 나라의 눈이 멀게 된다." },
      { speaker = "동윤", text = "폐하의 뜻을 받들어 옳고 그름의 잣대를 끝까지 곧게 세우겠습니다." },
    },
  },
  [pair_key("유비", "장익")] = {
    title = "변방을 맡기는 군주와 묵직한 신하",
    lines = {
      { speaker = "유비", text = "백공, 험한 변방을 지키는 일은 그대처럼 단단한 사람에게 맡겨야 마음이 놓인다." },
      { speaker = "장익", text = "성벽과 백성의 삶을 함께 지켜 내어 폐하의 은혜에 보답하겠습니다." },
    },
  },
  [pair_key("조조", "왕랑")] = {
    title = "패자의 현실과 원로의 예법",
    lines = {
      { speaker = "조조", text = "경흥, 난세를 다스리는 데 글만으로는 안 될 때가 많소." },
      { speaker = "왕랑", text = "알고 있습니다. 그러나 글과 예법이 없다면 세운 나라도 오래 못 갑니다." },
    },
  },
  [pair_key("주유", "능통")] = {
    title = "대도독의 지략과 젊은 수군의 패기",
    lines = {
      { speaker = "주유", text = "공적, 복수의 마음을 거두고 강동의 깃발을 먼저 본 것은 큰 용기였소." },
      { speaker = "능통", text = "대도독의 북소리가 울리는 곳이라면 물불 가리지 않고 노를 젓겠습니다." },
    },
  },
  [pair_key("노숙", "능통")] = {
    title = "너그러운 중재와 맑은 화답",
    lines = {
      { speaker = "노숙", text = "공적, 서로의 앙금을 내려놓고 강을 함께 지키는 모습이 참 보기 좋소." },
      { speaker = "능통", text = "자경 대부께서 중재해 주신 덕분에 마음이 한결 가벼워졌습니다." },
    },
  },
  [pair_key("육손", "장굉")] = {
    title = "강동 세대의 문장이 만나는 순간",
    lines = {
      { speaker = "육손", text = "자강 선생께서 다져 놓으신 법도가 있기에 군영도 흔들리지 않습니다." },
      { speaker = "장굉", text = "백언처럼 신중하고 총명한 젊은이가 앞을 맡으니 마음이 놓이는구려." },
    },
  },
  [pair_key("육손", "능통")] = {
    title = "차분한 도독과 날쌘 선봉장",
    lines = {
      { speaker = "능통", text = "적진이 흐트러지면 제 배부터 밀어 넣어도 좋겠습니까?" },
      { speaker = "육손", text = "신호를 기다리시오. 물살이 바뀌는 그 순간을 놓치지 않게 열어 드리겠소." },
    },
  },
  [pair_key("마초", "관흥")] = {
    title = "서량의 기상과 청룡의 후예",
    lines = {
      { speaker = "마초", text = "젊은 창끝에서 바람 소리가 나는군. 아버님의 기개가 그대로 살아 있네." },
      { speaker = "관흥", text = "맹기 숙부께서 기병의 숨결을 가르쳐 주신다면 더 힘차게 달리겠습니다." },
    },
  },
  [pair_key("마초", "장포")] = {
    title = "호탕한 두 기병장의 질주 약속",
    lines = {
      { speaker = "장포", text = "서량 기병의 속도를 직접 눈으로 보니 가슴이 다 뜁니다!" },
      { speaker = "마초", text = "익덕의 아들답게 겁이 없구나! 내 말 옆에서 나란히 달려 보겠나?" },
    },
  },
  [pair_key("왕평", "동윤")] = {
    title = "전선의 우직함과 조정의 강직함",
    lines = {
      { speaker = "왕평", text = "휴소 공께서 궁정의 기강을 잡아 주시니 변방 장수도 안심합니다." },
      { speaker = "동윤", text = "자균 장군의 묵묵한 충성이 있기에 성도의 백성들이 편안히 잠듭니다." },
    },
  },
  [pair_key("법정", "마량")] = {
    title = "예리한 칼날과 온화한 백미의 조율",
    lines = {
      { speaker = "마량", text = "효직 공의 계책이 지나치게 매섭지 않도록 민심의 결을 살펴 드리겠습니다." },
      { speaker = "법정", text = "계상 공이 뒤의 마음을 묶어 주시니 앞선 계책도 마음껏 펼칠 수 있소." },
    },
  },
  [pair_key("법정", "관평")] = {
    title = "기발한 모사와 성실한 부장의 호흡",
    lines = {
      { speaker = "법정", text = "형주 쪽 지형과 수위를 짚어 준 덕분에 계산이 한결 정확해졌소." },
      { speaker = "관평", text = "효직 공의 눈과 저희 아버님의 창끝이 만나면 못 열 성문이 없습니다." },
    },
  },
  [pair_key("감녕", "장굉")] = {
    title = "거친 방울 소리와 온화한 선비의 미소",
    lines = {
      { speaker = "감녕", text = "자강 선생, 나 같은 거친 놈도 강동을 지키는 글에 한 줄쯤 보탤 수 있소?" },
      { speaker = "장굉", text = "흥패 장군이 강 위에서 막아 주는 한 평화가 곧 가장 큰 공적이지요." },
    },
  },
  [pair_key("감녕", "장소")] = {
    title = "무인의 직설과 원로의 묵직한 꾸짖음",
    lines = {
      { speaker = "장소", text = "흥패, 술잔을 비우는 기세만큼이나 군령을 지키는 기강도 지켜 주시오." },
      { speaker = "감녕", text = "자포 공의 잔소리는 따갑지만 늘 옳은 말이니 오늘은 고개 숙여 듣지요." },
    },
  },
  [pair_key("서성", "장소")] = {
    title = "연안의 젊은 방패와 건업의 원로",
    lines = {
      { speaker = "서성", text = "강안의 방책과 목책을 바람에 견디도록 튼튼히 고쳐 두었습니다." },
      { speaker = "장소", text = "문향처럼 요란하지 않고 묵묵히 할 일을 해내는 장수가 귀한 법이오." },
    },
  },
  [pair_key("서성", "장굉")] = {
    title = "강변의 지혜와 문장의 격려",
    lines = {
      { speaker = "장굉", text = "병력이 적은데도 가짜 성벽으로 적을 막았다니 참으로 기발한 공적이오." },
      { speaker = "서성", text = "자강 선생의 칭찬이 과하십니다. 백성들을 놀라게 하지 않으려 했을 뿐입니다." },
    },
  },
  [pair_key("정봉", "한당")] = {
    title = "노련한 수군장과 젊은 기습대장",
    lines = {
      { speaker = "정봉", text = "의공 노장군님, 오늘 물살이 빨라 작은 배를 쓰기에 안성맞춤입니다." },
      { speaker = "한당", text = "승연, 물결을 읽는 눈이 예전보다 훨씬 깊어졌구나. 잘 다녀오게." },
    },
  },
  [pair_key("정봉", "반장")] = {
    title = "눈보라 속 칼과 밤안개 속 올가미",
    lines = {
      { speaker = "반장", text = "승연이 정면에서 놀라게 하면 내가 골목 어귀에서 기다리고 있겠소." },
      { speaker = "정봉", text = "좋습니다! 둘이 호흡만 맞추면 적장은 숨을 돌릴 틈도 없을 겁니다." },
    },
  },
  [pair_key("한당", "장소")] = {
    title = "강동을 세운 노장과 원로의 차 한 잔",
    lines = {
      { speaker = "한당", text = "자포 공, 늙은 무인이 지킬 강물은 아직도 맑고 넓구려." },
      { speaker = "장소", text = "의공 장군의 수고 덕분에 강동의 백성들이 오늘도 평안히 배를 띄웁니다." },
    },
  },
  [pair_key("장수", "유표")] = {
    title = "완성 남쪽에서 맺은 의탁의 술잔",
    lines = {
      { speaker = "장수", text = "형주 목께서 남양의 문턱을 열어 주시니 병사들이 한숨을 돌렸습니다." },
      { speaker = "유표", text = "그대의 기병이 북쪽 관문을 막아 주면 형주 또한 든든할 것이오." },
    },
  },
  [pair_key("장수", "장제")] = {
    title = "숙부 뒤를 이은 서량 기병의 다짐",
    lines = {
      { speaker = "장제", text = "서량에서 건너온 병사들은 갈 곳이 없으면 금세 흩어지기 마련이다." },
      { speaker = "장수", text = "숙부님께서 남기신 깃발과 병사들을 끝까지 지켜 내겠습니다." },
    },
  },
  [pair_key("장수", "순욱")] = {
    title = "과거의 칼날을 접고 나눈 예우",
    lines = {
      { speaker = "순욱", text = "지난 원한을 내려놓고 돌아온 용기를 허도의 선비들도 높이 삽니다." },
      { speaker = "장수", text = "문약 공께서 먼저 손을 내밀어 주시니 마음이 한결 가볍습니다." },
    },
  },
  [pair_key("황조", "괴월")] = {
    title = "강하 나루를 지키는 두 형주의 기둥",
    lines = {
      { speaker = "황조", text = "동쪽에서 붉은 깃발이 보일 때마다 화살통부터 먼저 채워 두오." },
      { speaker = "괴월", text = "장군께서 강하의 목줄기를 틀어쥐어 주시니 양양도 안심합니다." },
    },
  },
  [pair_key("황조", "손견")] = {
    title = "장강 위에서 맞부딪힌 두 불길",
    lines = {
      { speaker = "손견", text = "황조, 그대가 강을 막아 세워도 강동의 호랑이는 발길을 멈추지 않는다!" },
      { speaker = "황조", text = "어디 한 번 건너와 보시오! 형주의 물살이 결코 만만치 않소!" },
    },
  },
  [pair_key("황조", "손권")] = {
    title = "오랜 원한이 마주 선 강하의 파도",
    lines = {
      { speaker = "손권", text = "강하의 물길은 우리 강동과 형주의 오랜 매듭이 걸린 자리다." },
      { speaker = "황조", text = "젊은 주군이 되어도 아버지의 기세를 그대로 닮았구려." },
    },
  },
  [pair_key("유종", "조조")] = {
    title = "전란을 피하려 내민 형주의 인장",
    lines = {
      { speaker = "유종", text = "형주 백성들이 다시 피를 흘리지 않게 해 주신다면 더 바랄 것이 없습니다." },
      { speaker = "조조", text = "어린 나이에 큰 결단을 내렸구나. 청주 자사 자리로 평안을 지켜 주겠다." },
    },
  },
  [pair_key("유종", "유비")] = {
    title = "엇갈린 선택, 조용히 보낸 작별",
    lines = {
      { speaker = "유비", text = "유종아, 네 처지를 모르는 바 아니니 마음을 너무 무겁게 두지 마라." },
      { speaker = "유종", text = "숙부님께서 백성들과 함께 남쪽으로 가시는 뒷모습이 잊히지 않습니다." },
    },
  },
  [pair_key("유종", "괴량")] = {
    title = "어린 후계자에게 건넨 원로의 당부",
    lines = {
      { speaker = "괴량", text = "큰 파도가 몰려올 때일수록 백성의 목숨을 먼저 헤아려야 합니다." },
      { speaker = "유종", text = "어르신들의 말씀을 믿고 이 어려운 결정에 고개를 숙입니다." },
    },
  },
  [pair_key("곽사", "동탁")] = {
    title = "서량 선봉장의 거친 충성과 호통",
    lines = {
      { speaker = "동탁", text = "장안의 성문을 지키는 일은 네 거친 배짱만 한 것이 없다." },
      { speaker = "곽사", text = "태사님 명령이라면 어떤 놈이 앞을 막아도 단숨에 쓸어 버리겠습니다!" },
    },
  },
  [pair_key("곽사", "왕윤")] = {
    title = "장안 궁정에서 부딪힌 칼과 붓",
    lines = {
      { speaker = "왕윤", text = "무력으로 얻은 권세는 하루아침에 무너지는 법이오." },
      { speaker = "곽사", text = "사도 공, 살아남는 놈이 결국 도성의 주인이 되는 거 아니겠소!" },
    },
  },
  [pair_key("곽사", "황보숭")] = {
    title = "관군의 기강과 서량군의 패기",
    lines = {
      { speaker = "황보숭", text = "군대가 백성의 곡식을 빼앗기 시작하면 이미 관군이 아니라 도적떼요." },
      { speaker = "곽사", text = "흥, 전장에서 배고픈 놈들 사정을 책상 위 장수가 어찌 알겠소!" },
    },
  },
  [pair_key("한수", "조조")] = {
    title = "위수 강변에서 나눈 차가운 미소",
    lines = {
      { speaker = "조조", text = "문약, 오랜 세월이 흘렀는데도 옛날처럼 눈빛이 형형하구려." },
      { speaker = "한수", text = "승상께서 보내신 편지를 보고 서량 진영이 다 술렁였습니다." },
    },
  },
  [pair_key("한수", "동탁")] = {
    title = "서량 옛 동료의 날 선 견제",
    lines = {
      { speaker = "동탁", text = "한수, 너도 결국 내 그늘 아래 들어와야 서쪽을 지킬 수 있다." },
      { speaker = "한수", text = "강량 땅의 바람은 내가 누구보다 잘 아오. 섣불리 간섭 마시오." },
    },
  },
  [pair_key("한수", "방덕")] = {
    title = "위수 전초에서 나눈 서량 무인의 대화",
    lines = {
      { speaker = "방덕", text = "서쪽 기병들의 말이 거친 산길에 지치기 전에 먼저 숨을 고르게 하시오." },
      { speaker = "한수", text = "영명, 젊은 장수들이 너처럼 침착하면 싸움이 훨씬 수월하지." },
    },
  },
  [pair_key("채옹", "동탁")] = {
    title = "거친 권력자의 저택에서 지킨 학자의 고독",
    lines = {
      { speaker = "동탁", text = "백계, 그대처럼 글 잘하는 선비가 곁에 있어야 조정의 체면이 서지." },
      { speaker = "채옹", text = "소인은 권세를 탐하는 것이 아니라 흩어진 한나라의 서책을 모을 뿐입니다." },
    },
  },
  [pair_key("채옹", "노식")] = {
    title = "어두운 도성에서 나눈 사서의 안타까움",
    lines = {
      { speaker = "노식", text = "백계, 궁정의 죽간이 불타기 전에 한 권이라도 더 베껴 두어야 하오." },
      { speaker = "채옹", text = "자간, 내 붓끝이 마르는 날까지 옛 기록만큼은 꼭 남겨 두겠소." },
    },
  },
  [pair_key("채옹", "공융")] = {
    title = "문장과 거문고로 나눈 난세의 탄식",
    lines = {
      { speaker = "공융", text = "어지러운 때일수록 선생의 거문고 소리가 마음을 맑게 씻어 줍니다." },
      { speaker = "채옹", text = "문거처럼 글을 알아주는 벗이 있어 외로운 밤도 견딜 만하구려." },
    },
  },
  [pair_key("진궁", "장료")] = {
    title = "하비 성루에서 나눈 두 충신의 비장한 눈빛",
    lines = {
      { speaker = "진궁", text = "문원, 자네의 곧은 눈빛은 언젠가 더 큰 깃발 아래 빛날 것이오." },
      { speaker = "장료", text = "공대 공, 같은 성에서 끝까지 버틴 인연을 평생 잊지 않겠습니다." },
    },
  },
  [pair_key("진궁", "하후돈")] = {
    title = "연주 들판에서 맞선 날카로운 경계",
    lines = {
      { speaker = "하후돈", text = "진궁, 한때 같은 진영에 있던 자가 어찌 칼끝을 돌렸느냐!" },
      { speaker = "진궁", text = "원양, 사람이 뜻과 다르다고 느끼면 떠나는 것도 도리요." },
    },
  },
  [pair_key("진궁", "순욱")] = {
    title = "뜻을 달리한 두 책사의 조용한 아쉬움",
    lines = {
      { speaker = "순욱", text = "공대, 허도로 돌아온다면 그대의 재주를 아낄 이가 여전히 많소." },
      { speaker = "진궁", text = "문약 공의 정중한 마음만은 고맙소. 그러나 나는 내 길을 끝까지 걷겠소." },
    },
  },
  [pair_key("전풍", "조조")] = {
    title = "관도 전야의 적수가 알아본 간언의 무게",
    lines = {
      { speaker = "조조", text = "원소 밑에 원호 같은 선비가 있었더라면 관도의 싸움이 훨씬 길어졌겠지." },
      { speaker = "전풍", text = "지략보다 더 중요한 건 주군이 바른말을 들을 귀가 있느냐는 것이오." },
    },
  },
  [pair_key("전풍", "곽가")] = {
    title = "기주와 허도, 두 천재의 보이지 않는 수싸움",
    lines = {
      { speaker = "곽가", text = "원호 공이 원소의 결단을 한 번만 늦추었어도 허도가 크게 흔들렸을 것입니다." },
      { speaker = "전풍", text = "봉효, 그대의 빠른 안목이 있었기에 허도가 먼저 움직일 수 있었던 거요." },
    },
  },
  [pair_key("장각", "동탁")] = {
    title = "누런 깃발과 검은 권력이 스친 난세의 문",
    lines = {
      { speaker = "장각", text = "굶주린 백성의 울음이 하늘에 닿았기에 누런 깃발이 들판에 솟았소!" },
      { speaker = "동탁", text = "요망한 소리로 백성을 흔드는 무리는 칼날로 잠재우는 게 가장 빠르다." },
    },
  },
  [pair_key("장각", "공융")] = {
    title = "유학자의 한숨과 거록의 불길",
    lines = {
      { speaker = "공융", text = "조정이 어지럽다고 하여 백성에게 칼을 들게 하면 더 큰 피가 흐를 뿐이오." },
      { speaker = "장각", text = "글로 배고픔을 달랠 수 있었다면 이 넓은 들판에 불이 붙었겠소!" },
    },
  },
  [pair_key("유장", "유비")] = {
    title = "파촉 성문 앞에서 나눈 무거운 환대와 고심",
    lines = {
      { speaker = "유장", text = "형님, 파촉의 산과 들을 지켜 주십사 모신 것이니 부디 백성을 돌봐 주십시오." },
      { speaker = "유비", text = "계옥, 네 깊은 근심과 호의를 결코 가볍게 여기지 않겠다." },
    },
  },
  [pair_key("유장", "엄안")] = {
    title = "촉땅의 평온을 바라는 태수와 곧은 노장",
    lines = {
      { speaker = "엄안", text = "사군, 외부의 군대를 들이면 안쪽 성문의 자물쇠도 결국 풀리고 맙니다." },
      { speaker = "유장", text = "장군의 충정을 모르지 않소. 다만 싸움을 키워 백성을 울리기 싫을 뿐이오." },
    },
  },
  [pair_key("유언", "노식")] = {
    title = "어두운 도성을 떠나며 나눈 노신들의 한탄",
    lines = {
      { speaker = "유언", text = "자간, 중원이 이리 들끓으니 서쪽 산줄기라도 고요히 지켜 내야겠소." },
      { speaker = "노식", text = "군림, 어디에 가든 백성들이 농사지을 터전만큼은 지켜 주시오." },
    },
  },
  [pair_key("유언", "황보숭")] = {
    title = "익주로 떠나는 태수와 관군의 기강",
    lines = {
      { speaker = "유언", text = "바깥 세상의 불길이 번지지 않게 관문과 창고부터 닫아 두겠소." },
      { speaker = "황보숭", text = "군림 공께서 서쪽을 안정시켜 주시면 동쪽의 짐도 한결 가벼워집니다." },
    },
  },
  [pair_key("유언", "유비")] = {
    title = "파촉을 바라보며 스친 옛 한실 종친의 뜻",
    lines = {
      { speaker = "유비", text = "어르신께서 험한 산길을 평안히 다스려 주신 덕분에 촉땅이 풍요롭습니다." },
      { speaker = "유언", text = "젊은 종친이여, 난세가 깊어질수록 백성이 기댈 산맥을 잃지 마시오." },
    },
  },
  [pair_key("제갈각", "제갈근")] = {
    title = "재기 넘치는 아들과 근심 어린 아버지의 당부",
    lines = {
      { speaker = "제갈근", text = "원손아, 그대의 총명이 너무 빛나면 주위의 시샘도 함께 자란다." },
      { speaker = "제갈각", text = "아버님, 알고 있습니다. 그러나 멈춰 앉아 기회를 놓칠 수는 없습니다." },
    },
  },
  [pair_key("제갈각", "육손")] = {
    title = "강동의 젊은 수장과 노련한 대도독의 조율",
    lines = {
      { speaker = "육손", text = "큰 승부를 던지기 전에 먼저 병사들의 숨결과 보급선을 헤아리시오." },
      { speaker = "제갈각", text = "대도독의 신중함을 본받되, 북쪽의 틈이 열릴 땐 먼저 치고 나가겠습니다." },
    },
  },
  [pair_key("제갈각", "사마사")] = {
    title = "동흥과 합비 너머로 마주한 두 집권자",
    lines = {
      { speaker = "제갈각", text = "중원에서도 강동의 붉은 깃발을 가볍게 보진 못할 것이오." },
      { speaker = "사마사", text = "원손 공의 기세를 모르지 않소. 다만 서두르는 걸음엔 빈틈이 생기기 마련이지." },
    },
  },
  [pair_key("조창", "조식")] = {
    title = "창을 쥔 형과 붓을 쥔 아우의 엇갈린 길",
    lines = {
      { speaker = "조창", text = "자건, 네 글이 아무리 아름다워도 북방의 추운 바람을 막아 주진 못한다." },
      { speaker = "조식", text = "형님, 그래도 그 바람 속에서 마음이 식지 않도록 붙드는 건 시와 예의입니다." },
    },
  },
  [pair_key("조창", "하후돈")] = {
    title = "노란 수염 기병장을 이끈 엄격한 원로",
    lines = {
      { speaker = "하후돈", text = "자문, 기병을 이끌 땐 적의 숫자보다 네 병사의 피로도부터 살피거라." },
      { speaker = "조창", text = "원양 숙부님 말씀대로 말과 병사를 아끼며 북방을 쓸어 내겠습니다." },
    },
  },
  [pair_key("조창", "서황")] = {
    title = "북방 원정에서 맞춘 기병과 정예 보병",
    lines = {
      { speaker = "서황", text = "장군께서 오랑캐 기병을 흔들어 주시면 제 방패진이 단단히 받아 내겠습니다." },
      { speaker = "조창", text = "공명 장군과 나란히 달리면 북쪽 들판에 두려울 것이 없습니다!" },
    },
  },
  [pair_key("주창", "유비")] = {
    title = "어설프지만 뜨거웠던 주창의 충성 서약",
    lines = {
      { speaker = "주창", text = "폐하! 이 주창은 글은 몰라도 의리만큼은 천하 누구에게도 안 집니다!" },
      { speaker = "유비", text = "관우 아우를 그림자처럼 지켜 준 그 충심을 내가 어찌 잊겠느냐." },
    },
  },
  [pair_key("주창", "장비")] = {
    title = "호탕한 두 호걸이 나눈 굵은 술잔",
    lines = {
      { speaker = "장비", text = "하하! 주창, 둘째 형님 뒤를 따른다는 건 보통 배포가 아니지!" },
      { speaker = "주창", text = "익덕 장군님처럼 호쾌하게 한 번 웃고 나면 전장의 긴장도 다 날아갑니다!" },
    },
  },
  [pair_key("주창", "관흥")] = {
    title = "선친의 대도를 기억하는 두 전사의 맹세",
    lines = {
      { speaker = "주창", text = "관흥 도련님, 저 대도 소리를 들을 때마다 아직도 형님이 살아 계신 듯합니다." },
      { speaker = "관흥", text = "어른께서 끝까지 지켜 주신 뜻, 이 관흥이 목숨으로 이어 가겠습니다." },
    },
  },
  [pair_key("하후패", "사마의")] = {
    title = "흔들리는 위나라 조정과 어긋난 신뢰",
    lines = {
      { speaker = "사마의", text = "중권, 나라의 큰 흐름은 개인의 원한으로 멈출 수 없는 법이오." },
      { speaker = "하후패", text = "아버님께서 지켜 온 땅에서 어찌 이리 차가운 바람이 부는지 모르겠소." },
    },
  },
  [pair_key("하후패", "유비")] = {
    title = "먼 길을 넘어온 장수의 옛 이름",
    lines = {
      { speaker = "하후패", text = "서쪽 산맥의 바람을 맞으며 비로소 새로운 길 위에 섰습니다." },
      { speaker = "유비", text = "의리를 안고 건너온 용사라면 어떤 출신이든 따뜻이 맞아 줄 것이다." },
    },
  },
  [pair_key("하후패", "등애")] = {
    title = "옛 전우에서 적수로 마주한 서북 산길",
    lines = {
      { speaker = "등애", text = "중권 장군, 그대가 넘은 산길의 험함을 누구보다 잘 알고 있습니다." },
      { speaker = "하후패", text = "사재, 같은 진영에서 배우던 둔전과 지형술을 이제 겨루게 되었구려." },
    },
  },
  [pair_key("한복", "공융")] = {
    title = "어지러운 하북의 태수와 유학자의 근심",
    lines = {
      { speaker = "한복", text = "기주 땅의 창고는 가득하나, 사방의 군웅들이 눈독을 들이니 잠이 오지 않소." },
      { speaker = "공융", text = "문절 공, 스스로 중심을 놓으면 어떤 넓은 땅도 남의 것이 되고 맙니다." },
    },
  },
  [pair_key("한복", "노식")] = {
    title = "하북의 관료와 옛 스승이 나눈 걱정",
    lines = {
      { speaker = "한복", text = "조정의 명도 흔들리고 제후들의 욕심도 커져만 갑니다." },
      { speaker = "노식", text = "그럴수록 기주 백성들의 곡식과 치안만큼은 끝까지 지켜 주시오." },
    },
  },
  [pair_key("도겸", "공융")] = {
    title = "서주의 위기를 함께 막으려던 두 선비 태수",
    lines = {
      { speaker = "도겸", text = "문거 공, 북쪽에서 밀려오는 바람이 서주의 성문 앞까지 닿았소." },
      { speaker = "공융", text = "공조 공의 어진 다스림을 지키기 위해 나 또한 사신을 띄워 도움을 청하겠소." },
    },
  },
  [pair_key("도겸", "조조")] = {
    title = "서주 성문 앞에서 부딪힌 노태수의 고뇌",
    lines = {
      { speaker = "조조", text = "도겸, 네 군영이 지킨 길에서 벌어진 일을 어찌 가볍게 넘기겠느냐!" },
      { speaker = "도겸", text = "내 뜻이 아니었음을 하늘이 압니다. 죄 없는 서주 백성만큼은 살려 주시오." },
    },
  },
  [pair_key("사섭", "노숙")] = {
    title = "먼 남쪽 교주를 잇는 온화한 외교",
    lines = {
      { speaker = "사섭", text = "중원의 전쟁 소식이 들릴수록 남쪽 백성들은 평온한 교역을 더욱 반깁니다." },
      { speaker = "노숙", text = "위언 공께서 교주의 항구를 열어 주신 덕분에 강동 또한 큰 힘을 얻습니다." },
    },
  },
  [pair_key("사섭", "여몽")] = {
    title = "남쪽 국경의 평화와 수군의 신의",
    lines = {
      { speaker = "여몽", text = "교주의 향료와 곡물이 제때 강동으로 올라오니 나라의 곳간이 든든합니다." },
      { speaker = "사섭", text = "강동의 배들이 예의를 지켜 오가는 한 남쪽 문은 늘 열려 있을 것입니다." },
    },
  },
  [pair_key("양수", "조조")] = {
    title = "너무 빨리 읽은 뜻이 부른 서늘한 긴장",
    lines = {
      { speaker = "조조", text = "덕조는 내가 입을 열기도 전에 벌써 속마음을 다 읽어 버리는구나." },
      { speaker = "양수", text = "소인은 그저 승상의 깊은 안목이 남긴 작은 흔적을 따랐을 뿐입니다." },
    },
  },
  [pair_key("양수", "가후")] = {
    title = "영리한 재주와 살아남는 침묵의 대비",
    lines = {
      { speaker = "가후", text = "덕조, 그대의 머리는 칼날보다 예리하나 때로는 칼집에 넣어 두어야 하오." },
      { speaker = "양수", text = "문화 공의 충고가 깊다는 건 알지만, 흐르는 물길을 어찌 모른 척하겠습니까." },
    },
  },
  [pair_key("오의", "제갈량")] = {
    title = "한중과 성도를 든든히 받친 숙부의 묵직함",
    lines = {
      { speaker = "제갈량", text = "자원 장군께서 한중의 뒷문을 지켜 주시니 북벌군이 안심하고 나아갑니다." },
      { speaker = "오의", text = "승상께서 큰 뜻을 펴시는 동안 병참과 치안만큼은 흐트러지지 않게 하겠습니다." },
    },
  },
  [pair_key("오의", "유비")] = {
    title = "파촉 원로를 예우한 선주의 신뢰",
    lines = {
      { speaker = "유비", text = "자원 장군께서 촉의 질서를 붙잡아 주시기에 백성들이 마음을 놓습니다." },
      { speaker = "오의", text = "폐하의 깊으신 신임에 보답하도록 변방과 도성을 묵묵히 살피겠습니다." },
    },
  },
  [pair_key("오의", "강유")] = {
    title = "노련한 중진과 젊은 북벌장의 약속",
    lines = {
      { speaker = "오의", text = "백약, 서두르는 공세보다 살아 돌아올 수 있는 보급로를 먼저 생각하시오." },
      { speaker = "강유", text = "자원 장군님의 묵직한 조언을 잊지 않고 다음 행군을 준비하겠습니다." },
    },
  },
  [pair_key("이엄", "비의")] = {
    title = "영안성과 성도 사이의 무거운 신뢰",
    lines = {
      { speaker = "이엄", text = "문위, 장강을 거슬러 오르는 곡식 배는 바람이 잦아든 새벽에 띄우겠습니다." },
      { speaker = "비의", text = "정방 공께서 뒤쪽 창고를 단단히 지켜 주시니 전선도 숨을 돌립니다." },
    },
  },
  [pair_key("이엄", "동윤")] = {
    title = "군량 수송과 궁정 법도의 곧은 만남",
    lines = {
      { speaker = "동윤", text = "정방 공의 수송 보고가 정확할수록 조정의 의논도 맑아집니다." },
      { speaker = "이엄", text = "휴소 공께서 원칙을 지켜 주시니 변방에서 일하는 보람이 있습니다." },
    },
  },
  [pair_key("이엄", "장익")] = {
    title = "전선 보루와 후방 물자의 맞물림",
    lines = {
      { speaker = "이엄", text = "백공, 이번 달 군량과 화살은 예정보다 사흘 일찍 도착할 것이오." },
      { speaker = "장익", text = "정방 공의 꼼꼼한 일 처리 덕분에 병사들이 지치지 않고 버팁니다." },
    },
  },
  [pair_key("장제", "동탁")] = {
    title = "서량 기병의 오랜 전우애와 거친 맹세",
    lines = {
      { speaker = "동탁", text = "서쪽에서 함께 말 타고 건너온 세월을 내가 어찌 잊겠느냐." },
      { speaker = "장제", text = "태사님께서 맡기신 성문과 기병대는 끝까지 지키겠습니다." },
    },
  },
  [pair_key("장제", "황보숭")] = {
    title = "서량 기병과 관군 노장의 마주침",
    lines = {
      { speaker = "황보숭", text = "장군, 서량의 거친 기병이라도 기강을 세우면 도성의 든든한 방패가 되오." },
      { speaker = "장제", text = "의진 장군님의 엄한 말씀이 귓가에 무겁게 남습니다." },
    },
  },
  [pair_key("장제", "조조")] = {
    title = "서쪽 바람을 타고 온 장수와의 문답",
    lines = {
      { speaker = "조조", text = "험한 땅을 건너 병사들을 온전히 거느려 온 솜씨가 예사롭지 않구려." },
      { speaker = "장제", text = "승상께서 서량 병사들의 배를 채워 주신다면 기꺼이 창을 들겠습니다." },
    },
  },
  [pair_key("화타", "유비")] = {
    title = "백성의 병을 고치는 명의와 인덕의 군주",
    lines = {
      { speaker = "유비", text = "원화 선생의 침과 약초 한 첩이 수천 병사의 목숨보다 귀합니다." },
      { speaker = "화타", text = "사람을 먼저 살리려는 주군의 마음이 약보다 먼저 환자를 일으켜 세우지요." },
    },
  },
  [pair_key("화타", "장비")] = {
    title = "호쾌한 장수의 엄살과 명의의 웃음",
    lines = {
      { speaker = "장비", text = "선생! 칼 맞은 것보다 이 쓴 약을 마시는 게 더 무섭구려!" },
      { speaker = "화타", text = "하하, 호랑이 같은 장수께서 탕약 한 사발에 고개를 저으시는군요." },
    },
  },
  [pair_key("화타", "조운")] = {
    title = "맑은 무인과 어진 의원의 조용한 인사",
    lines = {
      { speaker = "조운", text = "전장에 다녀올 때마다 선생 덕분에 다친 병사들이 다시 일어서고 있습니다." },
      { speaker = "화타", text = "장군께서 부상병을 먼저 챙겨 주시니 제 손길도 훨씬 가벼워집니다." },
    },
  },
  [pair_key("마속", "왕평")] = {
    title = "높은 언덕과 튼튼한 길목, 두 눈의 엇갈림",
    lines = {
      { speaker = "마속", text = "높은 산에서 내려다보는 기세가 얼마나 무서운지 자균 장군도 아실 겁니다." },
      { speaker = "왕평", text = "유상, 물길이 끊긴 산 위는 기세가 아니라 고립일 뿐이오." },
    },
  },
  [pair_key("마속", "장완")] = {
    title = "재기 넘치는 참모와 차분한 내정의 조언",
    lines = {
      { speaker = "장완", text = "유상, 지도 위 선 하나를 그을 때도 수레 바퀴가 지날 진흙길까지 생각하시오." },
      { speaker = "마속", text = "공염 공의 조언이 깊다는 건 알지만, 큰 승부는 때로 파격에서 열립니다." },
    },
  },
  [pair_key("마속", "관흥")] = {
    title = "젊은 재기와 선봉의 패기가 만난 막사",
    lines = {
      { speaker = "관흥", text = "유상 선생, 이번 골짜기의 매복 위치가 참 절묘합니다." },
      { speaker = "마속", text = "병사들이 지형만 제대로 이해하면 적은 수로도 대군을 묶을 수 있지요." },
    },
  },
  [pair_key("안량", "관우")] = {
    title = "백마 나루 위에서 스친 최강의 무인들",
    lines = {
      { speaker = "관우", text = "장군의 기세가 범상치 않구나. 허투루 검을 들 수는 없겠어." },
      { speaker = "안량", text = "붉은 얼굴의 장수여, 네 청룡도가 내 대도를 감당할지 겨루어 보자!" },
    },
  },
  [pair_key("안량", "장료")] = {
    title = "적진의 선봉으로 마주한 두 명장의 시선",
    lines = {
      { speaker = "장료", text = "하북의 선봉장이라면 이름값을 톡톡히 해내는군." },
      { speaker = "안량", text = "문원, 말 위에서 제대로 한 합 붙어 보고 싶었소!" },
    },
  },
  [pair_key("안량", "전풍")] = {
    title = "전선으로 떠나며 스친 직언의 울림",
    lines = {
      { speaker = "전풍", text = "안량 장군, 적의 조용한 숲을 지나칠 땐 반드시 척후부터 보내시오." },
      { speaker = "안량", text = "원호 공의 걱정은 고맙지만, 앞선 기세가 꺾이면 하북 군사가 흔들립니다." },
    },
  },
  [pair_key("왕윤", "여포")] = {
    title = "장안의 밤을 뒤흔든 사도와 맹장의 맹세",
    lines = {
      { speaker = "왕윤", text = "봉선 장군, 천하의 원성을 잠재울 칼날은 오직 그대 손에 달려 있소." },
      { speaker = "여포", text = "사도 공께서 그리 믿어 주시니 내 화극이 결코 망설이지 않겠소." },
    },
  },
  [pair_key("왕윤", "노식")] = {
    title = "기울어 가는 한실을 걱정하는 두 노신",
    lines = {
      { speaker = "노식", text = "자사, 힘으로 권력을 갈아치우는 일은 또 다른 난세를 부를 수 있소." },
      { speaker = "왕윤", text = "알고 있습니다. 그러나 이대로 무너지는 걸 보고만 있을 수는 없지 않습니까." },
    },
  },
  [pair_key("왕윤", "황보숭")] = {
    title = "도성 궁정에서 나눈 위태로운 침묵",
    lines = {
      { speaker = "왕윤", text = "의진 장군, 관군의 기강이 남아 있는 동안 기회를 잡아야 합니다." },
      { speaker = "황보숭", text = "사도 공, 섣불리 움직이다간 도성의 백성들이 가장 먼저 불길에 휩싸입니다." },
    },
  },
  [pair_key("유기", "조운")] = {
    title = "강하로 건너간 장남을 지킨 맑은 충정",
    lines = {
      { speaker = "유기", text = "자룡 장군께서 늘 곁을 지켜 주시니 불안한 밤에도 마음이 놓입니다." },
      { speaker = "조운", text = "형주의 적자께서 기운을 차리시도록 끝까지 성문과 물길을 지키겠습니다." },
    },
  },
  [pair_key("유기", "유비")] = {
    title = "어려운 시절에 손을 잡아 준 숙부와의 대화",
    lines = {
      { speaker = "유기", text = "숙부님께서 강하의 문턱을 지켜 주신 덕분에 형주의 명맥이 이어졌습니다." },
      { speaker = "유비", text = "유기야, 몸이 약해졌으니 무리하지 말고 평안히 회복부터 하거라." },
    },
  },
  [pair_key("축융", "장비")] = {
    title = "불꽃의 여걸과 천둥 호통의 한판",
    lines = {
      { speaker = "축융", text = "고함 소리 하나만큼은 남만 산짐승도 놀라 달아날 기세로군!" },
      { speaker = "장비", text = "하하! 여장군의 비도 솜씨도 실로 호쾌하구려! 한 판 겨뤄 봅시다!" },
    },
  },
  [pair_key("축융", "관우")] = {
    title = "불꽃의 여장군과 청룡의 무인",
    lines = {
      { speaker = "축융", text = "남자 장수들이 다 폼만 잡는 줄 알았더니 진짜 호걸도 있군." },
      { speaker = "관우", text = "부인의 담력과 기백이 천하의 어느 명장에도 뒤지지 않소." },
    },
  },
  [pair_key("고순", "여포")] = {
    title = "말없는 충신과 들뜨기 쉬운 주군",
    lines = {
      { speaker = "고순", text = "장군, 겉으로 웃으며 다가오는 자들보다 진중에서 땀 흘리는 병사를 믿으십시오." },
      { speaker = "여포", text = "알고 있다. 함진영의 칼날만은 언제나 내 곁에 단단히 서 있으니까." },
    },
  },
  [pair_key("고순", "장료")] = {
    title = "하비 성을 함께 지킨 두 곧은 무장",
    lines = {
      { speaker = "장료", text = "함진영의 병사들이 한 걸음도 물러서지 않는 모습은 실로 장관입니다." },
      { speaker = "고순", text = "문원의 기병이 옆을 지켜 주기에 정면 대열도 흐트러지지 않는 법이오." },
    },
  },
  [pair_key("고순", "조조")] = {
    title = "패자조차 아까워한 침묵의 명장",
    lines = {
      { speaker = "조조", text = "함진영의 기율을 본 뒤로는 내 군영에도 같은 잣대를 세우고 싶었소." },
      { speaker = "고순", text = "주군이 이미 정해져 있는 무인은 다른 깃발 아래 고개를 들지 않습니다." },
    },
  },
  [pair_key("괴량", "유비")] = {
    title = "형주의 맑은 원로가 알아본 인덕",
    lines = {
      { speaker = "괴량", text = "어지러운 때일수록 백성이 스스로 따라오는 깃발이 가장 무섭습니다." },
      { speaker = "유비", text = "자유 공의 조언이 형주를 다스리는 큰 등불이 되었습니다." },
    },
  },
  [pair_key("괴량", "제갈량")] = {
    title = "형주의 원로 선비와 젊은 와룡의 인사",
    lines = {
      { speaker = "괴량", text = "공명처럼 맑은 눈을 가진 젊은이가 있으니 형주의 인재도 마르지 않겠군." },
      { speaker = "제갈량", text = "선생께서 가꾸어 두신 평온한 형주 덕분에 글과 병법을 함께 익혔습니다." },
    },
  },
  [pair_key("괴량", "채모")] = {
    title = "문치의 균형과 수군의 무력이 만난 양양",
    lines = {
      { speaker = "괴량", text = "덕규 장군, 강변의 배가 튼튼하더라도 성 안 백성의 마음이 흔들리면 어렵소." },
      { speaker = "채모", text = "자유 공의 조용한 다스림 덕분에 수군 병사들도 안심하고 노를 젓습니다." },
    },
  },
  [pair_key("이각", "황보숭")] = {
    title = "장안 문턱에서 맞부딪힌 서량과 관군",
    lines = {
      { speaker = "황보숭", text = "도성의 법도를 무너뜨린 군대는 스스로도 오래 서 있지 못하오." },
      { speaker = "이각", text = "의진 장군, 지금 창을 쥐고 있는 쪽이 누구인지 성벽 위에서 보시오!" },
    },
  },
  [pair_key("이각", "가후")] = {
    title = "거친 권력자와 그림자 속 모사의 문답",
    lines = {
      { speaker = "이각", text = "문화 공, 조정 벼슬아치들이 다들 입을 다물고 있으니 속이 편하군." },
      { speaker = "가후", text = "입이 닫힌 자리일수록 칼끝이 더 조용히 다가온다는 걸 잊지 마십시오." },
    },
  },
  [pair_key("유선", "유비")] = {
    title = "어린 후계자에게 남긴 인덕의 당부",
    lines = {
      { speaker = "유비", text = "아두야, 천하를 얻는 재주보다 백성을 아끼는 마음을 먼저 품거라." },
      { speaker = "유선", text = "아버님께서 남기신 뜻대로 중신들의 말에 귀를 기울이겠습니다." },
    },
  },
  [pair_key("유선", "관우")] = {
    title = "선친의 아우를 그리워하는 어린 후계자",
    lines = {
      { speaker = "관우", text = "전하의 인자한 성품이 아버님의 발자취를 닮아 가는군요." },
      { speaker = "유선", text = "숙부님께서 형주를 지켜 주신 은혜를 언제나 가슴에 품겠습니다." },
    },
  },
  [pair_key("문추", "조운")] = {
    title = "연진의 안개 속에서 마주한 두 기병장",
    lines = {
      { speaker = "문추", text = "창끝이 바람을 가르는 솜씨가 하북의 기병 못지않구나!" },
      { speaker = "조운", text = "장군의 매서운 기세에도 대오를 잃지 않는 법을 익혀 두었습니다." },
    },
  },
  [pair_key("문추", "장료")] = {
    title = "하북과 위군의 선봉이 겨룬 눈빛",
    lines = {
      { speaker = "장료", text = "거침없이 몰아치는 기세가 황하의 거친 물결을 닮았군." },
      { speaker = "문추", text = "문원, 말 위에서 한 번 제대로 부딪쳐 볼 날이 곧 오겠지!" },
    },
  },
  [pair_key("괴월", "조조")] = {
    title = "양양의 문을 열며 나눈 냉철한 계산",
    lines = {
      { speaker = "조조", text = "이도의 결단 덕분에 형주 백성들의 피를 크게 아꼈소." },
      { speaker = "괴월", text = "승상께서 호족들의 체면과 민심을 지켜 주신다면 형주는 흔들리지 않습니다." },
    },
  },
  [pair_key("괴월", "순욱")] = {
    title = "허도와 양양을 잇는 두 책사의 대화",
    lines = {
      { speaker = "순욱", text = "지방의 질서를 부드럽게 다듬어 주시니 조정의 수고가 절반으로 줄었습니다." },
      { speaker = "괴월", text = "문약 공의 맑은 기준을 본받아 세정과 치안을 바로 세우겠습니다." },
    },
  },
  [pair_key("화흠", "유비")] = {
    title = "엇갈린 조정에서 마주한 두 선비의 품격",
    lines = {
      { speaker = "유비", text = "자어 공의 맑은 학문과 행정 솜씨는 천하가 다 알아주는 바요." },
      { speaker = "화흠", text = "어진 이름만으로 난세를 다스리긴 어려우나, 공의 진심만큼은 귀하게 여깁니다." },
    },
  },
  [pair_key("화흠", "손권")] = {
    title = "강동과 중원을 오가며 다듬은 예법",
    lines = {
      { speaker = "손권", text = "자어 공이 예장 태수로 계실 때 백성들이 평온히 생업에 종사했더군요." },
      { speaker = "화흠", text = "강동의 물길과 백성이 평온해야 천하도 숨을 돌릴 수 있습니다." },
    },
  },
  [pair_key("장임", "엄안")] = {
    title = "파촉의 산문을 함께 지킨 두 곧은 노장",
    lines = {
      { speaker = "장임", text = "백발의 노장군께서 파주의 관문을 막아 주시니 등 뒤가 든든합니다." },
      { speaker = "엄안", text = "자네처럼 끝까지 물러서지 않는 젊은 기둥이 있어 촉땅이 부끄럽지 않소." },
    },
  },
  [pair_key("장임", "조운")] = {
    title = "낙봉파의 숲에서 알아본 충신의 기개",
    lines = {
      { speaker = "조운", text = "끝까지 주군을 지키는 그 곧은 절개에 진심으로 고개를 숙입니다." },
      { speaker = "장임", text = "자룡 장군처럼 맑은 무인과 마주하게 되어 영광이오." },
    },
  },
  [pair_key("장수", "유비")] = {
    title = "서량의 기병과 인덕의 군주가 나눈 문답",
    lines = {
      { speaker = "유비", text = "남양 들판에서 그대의 기병이 보여 준 위엄을 잘 기억하오." },
      { speaker = "장수", text = "백성을 먼저 품어 주는 주군의 기풍은 전장에서도 쉽게 흔들리지 않습니다." },
    },
  },
  [pair_key("장수", "하후돈")] = {
    title = "옛 적수에서 전우로 바뀐 두 무장",
    lines = {
      { speaker = "하후돈", text = "과거의 일은 접어 두겠네. 이제는 같은 깃발 아래 등을 맡기세." },
      { speaker = "장수", text = "원양 장군의 크신 뜻을 잊지 않고 전선에서 몸을 아끼지 않겠습니다." },
    },
  },
  [pair_key("장각", "조조")] = {
    title = "황건 들판에서 스친 젊은 무관과 도사",
    lines = {
      { speaker = "장각", text = "썩어 문드러진 조정 아래 백성이 언제까지 고개 숙일 줄 알았소!" },
      { speaker = "조조", text = "불길로 무너뜨릴 순 있어도 새 질서는 오직 법도와 힘으로만 세운다." },
    },
  },
  [pair_key("장각", "유비")] = {
    title = "백성의 울음을 함께 들었던 두 시선",
    lines = {
      { speaker = "유비", text = "굶주린 백성의 고통을 아는 마음은 같으나, 피를 부르는 길은 옳지 않소." },
      { speaker = "장각", text = "기다려도 달라지지 않던 세상이기에 결국 들판에 깃발을 들었습니다." },
    },
  },
  [pair_key("유장", "법정")] = {
    title = "성도에서 엇갈린 평온과 변혁의 눈길",
    lines = {
      { speaker = "법정", text = "사군, 바깥 세상의 속도는 파촉의 조용한 계절을 기다려 주지 않습니다." },
      { speaker = "유장", text = "효직, 그래도 백성들이 먼저 피를 흘리는 길만은 피하고 싶구려." },
    },
  },
  [pair_key("유장", "조조")] = {
    title = "먼 산 너머에서 서로의 무게를 잰 두 주군",
    lines = {
      { speaker = "조조", text = "계옥이 산문을 닫아 두니 파촉은 조용해도 중원의 바람은 멈추지 않소." },
      { speaker = "유장", text = "싸움을 키우지 않고 백성을 살리는 길도 군주의 무거운 책임입니다." },
    },
  },
  [pair_key("양수", "유비")] = {
    title = "예리한 문장과 너그러운 군주의 조우",
    lines = {
      { speaker = "양수", text = "천하의 인재가 공 곁으로 모여드는 까닭을 문장보다 마음에서 찾았습니다." },
      { speaker = "유비", text = "덕조 공처럼 밝은 눈이 곁에 있으면 어지러운 길도 또렷이 보이겠구려." },
    },
  },
  [pair_key("양수", "사마의")] = {
    title = "번뜩이는 재주와 끝없는 인내의 대비",
    lines = {
      { speaker = "사마의", text = "덕조 공, 때로는 먼저 알아도 모른 척 고개를 숙여야 오래 갑니다." },
      { speaker = "양수", text = "중달 공의 깊은 침묵 앞에서는 제 기지도 한 수 접어야겠습니다." },
    },
  },
  [pair_key("사섭", "장소")] = {
    title = "먼 남방 항구의 예법과 건업 원로의 조율",
    lines = {
      { speaker = "사섭", text = "자포 공, 교주의 항구가 고요해야 강동의 교역선도 안심하고 돛을 올립니다." },
      { speaker = "장소", text = "위언 공께서 남쪽 문턱을 온화히 지켜 주시니 조정의 근심이 절반으로 줄었소." },
    },
  },
  [pair_key("사섭", "장굉")] = {
    title = "학문을 아끼는 두 선비의 남북 서찰",
    lines = {
      { speaker = "장굉", text = "전란의 연기 속에서도 교주 학당의 글 읽는 소리가 끊기지 않는다 들었습니다." },
      { speaker = "사섭", text = "중원의 귀한 서책을 지켜 다음 세대에 전하는 것이 제 조용한 보람이지요." },
    },
  },
  [pair_key("사섭", "감녕")] = {
    title = "남쪽 포구를 오가는 쾌선과 태수의 신뢰",
    lines = {
      { speaker = "감녕", text = "태수 공, 남쪽 물길은 파도가 잔잔하고 항구 질서도 말끔하더군요." },
      { speaker = "사섭", text = "강동의 수군이 예를 지켜 오가는 한 언제든 넉넉한 양식을 준비해 두겠소." },
    },
  },
  [pair_key("방덕", "서황")] = {
    title = "번성 전선을 함께 뚫은 두 강직한 명장",
    lines = {
      { speaker = "서황", text = "영명 장군처럼 끝까지 물러서지 않는 무인은 위군에도 흔치 않소." },
      { speaker = "방덕", text = "공명 장군께서 바깥 포위망을 찢어 주신 덕분에 숨통이 트였습니다." },
    },
  },
  [pair_key("방덕", "장료")] = {
    title = "적진 앞에서도 흐트러지지 않는 두 기병장",
    lines = {
      { speaker = "장료", text = "관짝을 싣고 출격했다는 말을 듣고 병사들이 모두 옷깃을 여몄소." },
      { speaker = "방덕", text = "무인이 맹세를 걸었으면 뒤돌아보지 않는 것이 도리 아니겠소." },
    },
  },
  [pair_key("방덕", "조운")] = {
    title = "적수로 스쳤으나 서로를 알아본 두 창술가",
    lines = {
      { speaker = "조운", text = "말 위에서 흐트러짐 없는 그 창끝에 깊은 절개가 담겨 있군요." },
      { speaker = "방덕", text = "자룡 장군의 맑은 무위를 마주하니 헛된 교만이 다 사라집니다." },
    },
  },
  [pair_key("도겸", "손건")] = {
    title = "서주의 마지막 뜻과 신실한 사신의 약속",
    lines = {
      { speaker = "도겸", text = "공우, 서주의 백성들이 길을 잃지 않도록 좋은 주군과 이어 주시오." },
      { speaker = "손건", text = "공조 공의 어진 뜻을 받들어 어지러운 난세에도 신의를 지키겠습니다." },
    },
  },
  [pair_key("도겸", "황보숭")] = {
    title = "관군의 노장과 인자한 태수의 짧은 재회",
    lines = {
      { speaker = "황보숭", text = "서주 땅이 이리 평온히 버티는 것은 모두 그대의 어진 다스림 덕분이오." },
      { speaker = "도겸", text = "장군께서 옛날부터 세워 두신 기강을 본받고 있을 뿐입니다." },
    },
  },
  [pair_key("한복", "유비")] = {
    title = "기주 문턱에서 나눈 두 선비의 안타까움",
    lines = {
      { speaker = "한복", text = "현덕 공처럼 백성을 먼저 품는 이가 북방의 주인이 되었더라면 좋았을 텐데." },
      { speaker = "유비", text = "문절 공, 이미 지난 일로 마음을 너무 상하지 마십시오." },
    },
  },
  [pair_key("한복", "황보숭")] = {
    title = "기울어 가는 조정의 근심을 나눈 대화",
    lines = {
      { speaker = "황보숭", text = "문절, 사방의 군웅들이 눈독을 들일수록 창고와 성문을 단단히 잠가야 하오." },
      { speaker = "한복", text = "장군님의 충언이 옳습니다만, 내 힘으로 막아 내기가 벅차구려." },
    },
  },
  [pair_key("채모", "유표")] = {
    title = "양양의 물길을 틀어쥔 형주의 호족과 주군",
    lines = {
      { speaker = "유표", text = "덕규, 강변의 배들이 고르게 정렬되니 양양 백성들이 마음을 놓습니다." },
      { speaker = "채모", text = "사군께서 형주의 평안을 지켜 주시는 동안 수군의 기강은 흔들리지 않습니다." },
    },
  },
  [pair_key("채모", "주유")] = {
    title = "장강을 사이에 두고 긴장한 두 수군 지휘관",
    lines = {
      { speaker = "주유", text = "형주 수군이 제법 날카롭게 다듬어졌더군. 얕볼 수 없는 진영이오." },
      { speaker = "채모", text = "강동의 화선도 예사롭지 않소. 강 위에서 빈틈을 보이지 맙시다." },
    },
  },
  [pair_key("채모", "서황")] = {
    title = "번성 수군과 북쪽 명장의 짧은 점검",
    lines = {
      { speaker = "서황", text = "수군의 보급선이 제때 이어져야 강북의 보병도 안심하고 전진합니다." },
      { speaker = "채모", text = "물길과 뱃사람의 호흡은 제가 빈틈없이 맞추어 두겠습니다." },
    },
  },
  [pair_key("조식", "순욱")] = {
    title = "업성과 허도를 잇는 문장의 품격과 예우",
    lines = {
      { speaker = "순욱", text = "자건 공자의 시 한 줄이 거친 전장의 먼지를 잠시나마 씻어 줍니다." },
      { speaker = "조식", text = "문약 공의 높은 뜻을 본받아 글을 통해서라도 백성의 아픔을 담고 싶소." },
    },
  },
  [pair_key("조식", "황보숭")] = {
    title = "노장의 묵직한 절제와 젊은 시인의 경외",
    lines = {
      { speaker = "황보숭", text = "공자, 화려한 글보다 백성의 밥그릇을 기억하는 문장이 오래 갑니다." },
      { speaker = "조식", text = "어르신의 깊은 가르침을 가슴에 새기고 붓을 들겠습니다." },
    },
  },
  [pair_key("공융", "노식")] = {
    title = "어지러운 조정에서도 마르지 않는 학문",
    lines = {
      { speaker = "공융", text = "자간 선생, 붓을 꺾어야 할 시절일수록 글의 뿌리를 지켜야 하지 않겠습니까." },
      { speaker = "노식", text = "문거의 곧은 기개가 아직 살아 있으니 천하에도 희망의 불씨는 남아 있소." },
    },
  },
  [pair_key("공융", "조운")] = {
    title = "북해를 구원하러 달려온 젊은 명장과의 만남",
    lines = {
      { speaker = "공융", text = "자룡 장군이 한걸음에 달려와 주신 덕분에 북해의 백성들이 살았습니다." },
      { speaker = "조운", text = "어진 선비를 지키는 일은 무인이 마땅히 감당해야 할 도리입니다." },
    },
  },
  [pair_key("공손찬", "유비")] = {
    title = "노식 문하에서 함께 자란 옛 동문의 엇갈림",
    lines = {
      { speaker = "공손찬", text = "현덕, 예전처럼 서로 어깨를 나란히 하고 북방을 달릴 날이 다시 올까." },
      { speaker = "유비", text = "백규 형님, 그대의 은혜를 잊은 적은 없소. 부디 무리한 싸움은 피하십시오." },
    },
  },
  [pair_key("공손찬", "조운")] = {
    title = "백마의종의 말발굽 아래 스친 아쉬운 이별",
    lines = {
      { speaker = "조운", text = "장군의 위엄 아래 북방을 지킨 날을 잊지 않겠습니다." },
      { speaker = "공손찬", text = "자룡, 네 곧은 성정이라면 어느 깃발 아래서든 이름을 빛낼 것이다." },
    },
  },
  [pair_key("공손찬", "미축")] = {
    title = "북방 요새와 서주 상단을 잇는 교역 약속",
    lines = {
      { speaker = "미축", text = "북쪽의 좋은 군마가 서주와 중원의 길을 여는 데 큰 힘이 됩니다." },
      { speaker = "공손찬", text = "자중 공처럼 신의 있는 상인이라면 언제든 역경의 문을 열어 두겠소." },
    },
  },
  [pair_key("간옹", "장비")] = {
    title = "거친 호통을 웃음으로 풀어 내던 옛 벗",
    lines = {
      { speaker = "간옹", text = "익덕, 그렇게 얼굴 붉히고 고함치면 맛있는 술도 다 식어 버리겠소." },
      { speaker = "장비", text = "하하! 헌화, 자네가 옆에서 눙치면 화가 났다가도 금세 웃음이 난다니까!" },
    },
  },
  [pair_key("간옹", "손권")] = {
    title = "여유 있는 화법으로 막힌 대화를 튼 사신",
    lines = {
      { speaker = "손권", text = "헌화 선생의 여유로운 농담 덕분에 회의장의 찬 바람이 다 걷혔소." },
      { speaker = "간옹", text = "서로 숨을 한 번 고르면 굳어 있던 성문도 조금은 가벼워지는 법이지요." },
    },
  },
  [pair_key("황조", "조조")] = {
    title = "강하의 노련한 수문장과 패자의 짧은 평가",
    lines = {
      { speaker = "조조", text = "오랜 세월 강동을 막아 세운 뚝심만큼은 가볍게 볼 수 없구려." },
      { speaker = "황조", text = "강하의 물살은 말보다 행동으로 지켜 온 자리입니다." },
    },
  },
  [pair_key("황조", "장료")] = {
    title = "장강과 회남을 지킨 두 방어장의 조용한 인사",
    lines = {
      { speaker = "장료", text = "수변에서 오래 버텨 낸 장군의 경계를 높이 삽니다." },
      { speaker = "황조", text = "문원 장군께서 지키신 합비도 천하가 다 알아주는 난공불락이지요." },
    },
  },
  [pair_key("하후패", "제갈량")] = {
    title = "서량 기병의 뜻을 잇는 한중의 기억",
    lines = {
      { speaker = "하후패", text = "승상께서 닦아 두신 산악 보루와 수송로가 아직도 또렷이 서 있습니다." },
      { speaker = "제갈량", text = "적국의 명장이라도 의리를 품고 오면 촉의 문은 언제든 열려 있소." },
    },
  },
  [pair_key("하후패", "장완")] = {
    title = "귀순 장수에게 건넨 성도의 따뜻한 예우",
    lines = {
      { speaker = "장완", text = "중권 장군께서 북쪽 진법을 알려 주시니 젊은 장수들의 눈이 번쩍 뜨였습니다." },
      { speaker = "하후패", text = "공염 공의 신뢰 덕분에 낯선 땅에서도 고향처럼 마음을 놓습니다." },
    },
  },
  [pair_key("하후패", "비의")] = {
    title = "부드러운 조율로 열어 준 북벌의 선봉",
    lines = {
      { speaker = "비의", text = "장군께서 선봉의 길목을 맡아 주시면 보급 수레도 안전히 따라붙습니다." },
      { speaker = "하후패", text = "문위 공의 차분한 안목 덕분에 무모한 싸움을 피할 수 있겠군요." },
    },
  },
  [pair_key("축융", "강유")] = {
    title = "남중의 기개와 북벌장의 담백한 만남",
    lines = {
      { speaker = "축융", text = "북쪽으로 떠난다더니 산길을 타는 발걸음이 남만 전사 못지않구려!" },
      { speaker = "강유", text = "부인께서 남쪽을 평안히 지켜 주시니 안심하고 고개를 넘습니다." },
    },
  },
  [pair_key("축융", "위연")] = {
    title = "호탕한 두 맹장의 거침없는 힘겨루기",
    lines = {
      { speaker = "위연", text = "남만의 비도 솜씨가 소문보다 훨씬 매섭더군!" },
      { speaker = "축융", text = "문장 장군의 창끝도 만만치 않소! 다음 사냥에선 누가 빠른지 겨뤄 봅시다!" },
    },
  },
  [pair_key("축융", "왕평")] = {
    title = "밀림의 전사와 산악 영채의 든든한 방패",
    lines = {
      { speaker = "왕평", text = "부인께서 남쪽 숲의 길목을 잘 알려 주신 덕분에 행군이 안전했습니다." },
      { speaker = "축융", text = "신의를 지키는 장수라면 우리 부족의 문은 언제나 활짝 열려 있소." },
    },
  },
  [pair_key("채옹", "조조")] = {
    title = "서고를 지키던 대학자와 패자의 짧은 문답",
    lines = {
      { speaker = "조조", text = "백계가 모아 둔 옛 글들은 천하가 안정되는 날 가장 큰 보물이 될 것이오." },
      { speaker = "채옹", text = "승상께서 붓을 버리지 않게 지켜 주신다면 평생의 뜻이 헛되지 않습니다." },
    },
  },
  [pair_key("채옹", "왕랑")] = {
    title = "문장과 예법으로 나눈 두 원로의 회고",
    lines = {
      { speaker = "왕랑", text = "백계 공의 붓끝이 살아 있으니 옛 경전의 뜻이 여전히 또렷합니다." },
      { speaker = "채옹", text = "경흥 공처럼 예법을 귀하게 여기는 벗이 있어 다행이오." },
    },
  },
  [pair_key("채옹", "황보숭")] = {
    title = "어지러운 시대의 기록과 관군의 기강",
    lines = {
      { speaker = "황보숭", text = "백계, 무너진 성은 다시 쌓아도 불타 버린 책은 돌아오지 않소." },
      { speaker = "채옹", text = "의진 장군께서 도성의 질서를 잡아 주시는 동안 한 권이라도 더 베껴 두겠소." },
    },
  },
  [pair_key("조창", "순욱")] = {
    title = "북방 기병장과 허도 재상의 맑은 교감",
    lines = {
      { speaker = "순욱", text = "자문 공자께서 북방의 소란을 잠재워 주시니 허도의 농사가 평온합니다." },
      { speaker = "조창", text = "문약 공의 정성이 있기에 병사들도 굶주리지 않고 말을 달릴 수 있습니다." },
    },
  },
  [pair_key("조창", "곽가")] = {
    title = "거침없는 기병과 번뜩이는 귀재의 눈",
    lines = {
      { speaker = "곽가", text = "자문의 기병은 추위가 매서울수록 더 날카롭게 빛나는구려." },
      { speaker = "조창", text = "봉효 공이 짚어 준 길로만 달리면 늘 적의 뒤통수가 열려 있더군!" },
    },
  },
  [pair_key("조창", "하후연")] = {
    title = "두 빠른 기병장이 나눈 속도전의 호흡",
    lines = {
      { speaker = "하후연", text = "자문아, 추격할 때는 깃발이 끊기지 않는 선까지만 치고 돌아오너라." },
      { speaker = "조창", text = "묘재 숙부님, 오늘 기동 훈련에서도 그 보폭을 꼭 지키겠습니다!" },
    },
  },
  [pair_key("유종", "손권")] = {
    title = "형주의 교차로에서 나눈 짧은 인사",
    lines = {
      { speaker = "손권", text = "형주가 큰 불길 없이 조용히 지나간 일은 백성들에게 다행한 일이오." },
      { speaker = "유종", text = "이제는 각자의 땅에서 전란의 상처가 아물기를 바랄 뿐입니다." },
    },
  },
  [pair_key("유종", "순욱")] = {
    title = "청주로 향하는 어린 후계자에게 건넨 위로",
    lines = {
      { speaker = "순욱", text = "어려운 선택을 내린 마음을 허도에서도 가볍게 여기지 않을 것입니다." },
      { speaker = "유종", text = "문약 공의 따뜻한 말씀 덕분에 무거운 발걸음이 조금 가벼워졌습니다." },
    },
  },
  [pair_key("유기", "조조")] = {
    title = "형주의 장남이 마주한 중원의 거대한 바람",
    lines = {
      { speaker = "조조", text = "강하를 지켜 내며 버틴 뜻은 가볍지 않구려." },
      { speaker = "유기", text = "형주의 백성이 다시 피를 흘리지 않기를 바랄 뿐입니다." },
    },
  },
  [pair_key("유기", "손권")] = {
    title = "적벽을 앞둔 강하와 강동의 조용한 연대",
    lines = {
      { speaker = "손권", text = "강하의 배들이 강동 수군과 호흡을 맞추니 천하의 균형이 살아나는구려." },
      { speaker = "유기", text = "북쪽의 큰 바람을 함께 막아 내려면 지금이 가장 귀한 때입니다." },
    },
  },
  [pair_key("오의", "조운")] = {
    title = "한중과 성도를 함께 지탱한 두 충직한 장수",
    lines = {
      { speaker = "조운", text = "자원 장군께서 한중의 군량을 지켜 주시니 행군이 한결 가볍습니다." },
      { speaker = "오의", text = "자룡 장군의 청렴한 기강이 있어 병사들도 안심하고 따릅니다." },
    },
  },
  [pair_key("오의", "법정")] = {
    title = "예리한 책사와 묵직한 원로의 짧은 점검",
    lines = {
      { speaker = "법정", text = "전선의 보급 날짜가 하루도 어긋나지 않는 것은 장군의 공입니다." },
      { speaker = "오의", text = "효직 공의 앞을 보는 눈 덕분에 쓸데없는 소모를 줄였습니다." },
    },
  },
  [pair_key("곽사", "조조")] = {
    title = "서량의 거친 기세와 패자의 냉철한 평가",
    lines = {
      { speaker = "조조", text = "성급한 배짱으로 도성을 붙잡는 일은 오래 가지 못하는 법이오." },
      { speaker = "곽사", text = "흥, 승상 역시 칼자루를 먼저 쥐는 법을 누구보다 잘 아시지 않소!" },
    },
  },
  [pair_key("곽사", "유비")] = {
    title = "거친 서량 장수와 인덕의 군주가 스친 순간",
    lines = {
      { speaker = "유비", text = "장안의 백성들이 더는 피를 흘리지 않도록 창을 거두어 주시오." },
      { speaker = "곽사", text = "흥, 부드러운 말로 난세를 버텨 낼 수 있을지 지켜보겠소." },
    },
  },
  [pair_key("한수", "순욱")] = {
    title = "서북의 노련한 실리와 허도의 맑은 명분",
    lines = {
      { speaker = "순욱", text = "문약 공이 서쪽의 평온을 지켜 주신다면 조정도 예를 다할 것입니다." },
      { speaker = "한수", text = "달콤한 말보다 곡식과 군마의 자유로운 교역을 지켜 주시오." },
    },
  },
  [pair_key("한수", "황보숭")] = {
    title = "옛 서량 변방에서 스친 두 노장의 기억",
    lines = {
      { speaker = "황보숭", text = "강량 땅의 거친 바람을 함께 버티던 시절이 어느새 멀리 갔구려." },
      { speaker = "한수", text = "의진 장군의 굳센 기강만큼은 세월이 흘러도 변함이 없군요." },
    },
  },
  [pair_key("진궁", "유비")] = {
    title = "엇갈린 전선에서 나눈 의리와 아쉬움",
    lines = {
      { speaker = "유비", text = "공대 공의 곧은 성정과 지략을 오래도록 귀하게 여겨 왔소." },
      { speaker = "진궁", text = "현덕 공처럼 백성을 먼저 품는 이가 이 시대의 등불이 되길 바랍니다." },
    },
  },
  [pair_key("진궁", "곽가")] = {
    title = "하비와 허도, 두 날카로운 지략가의 문답",
    lines = {
      { speaker = "곽가", text = "공대 공의 포석이 매서웠으나, 주군의 마음을 읽는 속도에서 갈렸을 뿐입니다." },
      { speaker = "진궁", text = "봉효, 세월이 허락했다면 한 번 더 제대로 판을 겨루어 보고 싶었소." },
    },
  },
  [pair_key("주창", "제갈량")] = {
    title = "대도 뒤에서 배우는 충신의 묵직한 보폭",
    lines = {
      { speaker = "주창", text = "승상님, 저는 글은 짧아도 명하신 자리는 죽어도 지키겠습니다!" },
      { speaker = "제갈량", text = "큰 성벽은 화려한 기와가 아니라 주창처럼 단단한 주춧돌로 버티는 법이오." },
    },
  },
  [pair_key("주창", "마초")] = {
    title = "서량의 기세와 청룡의 그림자가 나눈 웃음",
    lines = {
      { speaker = "마초", text = "관우 장군의 대도를 따르던 사나이라면 기백은 이미 검증된 셈이지." },
      { speaker = "주창", text = "하하, 맹기 장군님과 함께 달리면 적의 기세가 먼저 꺾일 겁니다!" },
    },
  },
  [pair_key("주창", "황충")] = {
    title = "노장의 활과 충직한 호위의 넉넉한 정",
    lines = {
      { speaker = "황충", text = "힘만 센 줄 알았더니 보급 수레까지 살피는 눈이 있구려." },
      { speaker = "주창", text = "노장군님께서 화살만 당겨 주시면 앞의 방패는 제가 막겠습니다!" },
    },
  },
  [pair_key("제갈각", "장소")] = {
    title = "젊은 재상과 건업 원로의 팽팽한 문답",
    lines = {
      { speaker = "장소", text = "원손, 재주가 높을수록 나라의 창고와 백성의 숨결부터 살피시오." },
      { speaker = "제갈각", text = "자포 공의 말씀을 새기되, 강동이 나아갈 기회를 놓치진 않겠습니다." },
    },
  },
  [pair_key("제갈각", "장굉")] = {
    title = "세대가 건너간 문장의 무게와 경륜",
    lines = {
      { speaker = "장굉", text = "강동의 뼈대는 한 번의 큰 싸움이 아니라 백 년의 법도에서 나옵니다." },
      { speaker = "제갈각", text = "선생께서 남기신 뜻 위에 젊은 기개를 더하여 나라를 빛내겠습니다." },
    },
  },
  [pair_key("제갈각", "정봉")] = {
    title = "눈보라 속 동흥의 호흡을 맞춘 두 장수",
    lines = {
      { speaker = "제갈각", text = "승연 장군의 담력이 있었기에 동흥의 둑을 지켜 낼 수 있었습니다." },
      { speaker = "정봉", text = "도독의 과감한 지휘가 군영의 기세를 단숨에 끌어올렸습니다." },
    },
  },
  [pair_key("정욱", "서황")] = {
    title = "단단한 배짱과 절도 있는 군율의 조화",
    lines = {
      { speaker = "정욱", text = "공명 장군의 진영은 늘 한 치의 빈틈도 없이 반듯하구려." },
      { speaker = "서황", text = "중덕 공께서 보급과 위기 판단을 짚어 주시니 앞만 볼 수 있습니다." },
    },
  },
  [pair_key("정욱", "장료")] = {
    title = "차가운 현실주의와 불굴의 합비 수문장",
    lines = {
      { speaker = "장료", text = "적의 대군이 코앞에 왔을 때 가장 큰 무기는 흔들리지 않는 마음입니다." },
      { speaker = "정욱", text = "문원의 담력은 어떤 책사의 계산보다도 단단한 방패요." },
    },
  },
  [pair_key("정욱", "조인")] = {
    title = "번성과 연주를 버텨 낸 두 단단한 방패",
    lines = {
      { speaker = "조인", text = "성이 흔들릴 때일수록 중덕 공의 단호한 결단이 힘이 되었소." },
      { speaker = "정욱", text = "자효 장군께서 문을 닫고 버티신 뚝심이 중원을 살린 겁니다." },
    },
  },
  [pair_key("이각", "조조")] = {
    title = "장안을 움켜쥔 서량과 중원의 패자",
    lines = {
      { speaker = "조조", text = "도성의 인장을 쥐었다고 천하가 고개를 숙이는 건 아니오." },
      { speaker = "이각", text = "말을 곱게 꾸민다고 칼날이 무뎌지는 건 아니지, 승상!" },
    },
  },
  [pair_key("이각", "왕윤")] = {
    title = "어두운 궁정에서 마주친 칼과 충심",
    lines = {
      { speaker = "왕윤", text = "천하의 원성을 사면서 지키는 자리는 하루아침에 무너질 뿐이오." },
      { speaker = "이각", text = "사도 공, 살아남는 쪽이 결국 내일의 질서를 쓰는 법이오." },
    },
  },
  [pair_key("이각", "순욱")] = {
    title = "장안의 혼란과 허도의 질서가 스친 시선",
    lines = {
      { speaker = "순욱", text = "백성이 떠난 도성은 빈 성벽일 뿐입니다." },
      { speaker = "이각", text = "선비의 잔소리로 병사들 배를 채울 수는 없는 노릇이지!" },
    },
  },
  [pair_key("유언", "조조")] = {
    title = "서쪽 산맥의 주인과 중원의 패자",
    lines = {
      { speaker = "유언", text = "중원이 소란할수록 익주의 문턱은 더욱 단단히 닫아 두겠소." },
      { speaker = "조조", text = "험한 산줄기도 천하의 물길이 바뀌면 언제든 열리기 마련이오." },
    },
  },
  [pair_key("유언", "공융")] = {
    title = "기울어 가는 한실을 걱정하는 두 노신",
    lines = {
      { speaker = "공융", text = "군림 공, 멀리 익주에 계셔도 학문과 예법의 뿌리를 지켜 주시오." },
      { speaker = "유언", text = "문거의 곧은 기개야말로 어두운 시대의 작은 등불이오." },
    },
  },
  [pair_key("유언", "법정")] = {
    title = "파촉의 안정을 지켜 낸 태수와 젊은 인재",
    lines = {
      { speaker = "법정", text = "험한 산길만 믿기보다 바깥의 흐름을 먼저 읽는 눈이 필요합니다." },
      { speaker = "유언", text = "젊은이의 안목이 날카롭구나. 다만 백성의 평온을 잊지 말거라." },
    },
  },
  [pair_key("마속", "비의")] = {
    title = "촉한의 두 젊은 책사가 나눈 균형",
    lines = {
      { speaker = "비의", text = "유상, 좋은 계책도 병사들이 걸어갈 숨결에 맞추어야 빛이 납니다." },
      { speaker = "마속", text = "문위 공의 여유로운 시선 덕분에 한 걸음 물러서서 판을 보게 됩니다." },
    },
  },
  [pair_key("마속", "동윤")] = {
    title = "재기 넘치는 참모와 곧은 간언의 대비",
    lines = {
      { speaker = "동윤", text = "유상, 화려한 승부수보다 틀리지 않는 기본이 먼저입니다." },
      { speaker = "마속", text = "휴소 공의 차가운 조언을 가슴에 두고 길을 다시 살피겠습니다." },
    },
  },
  [pair_key("마속", "강유")] = {
    title = "산길의 병법을 논한 두 촉한의 지장",
    lines = {
      { speaker = "강유", text = "지형은 거짓말을 하지 않으나, 사람의 욕심은 지형을 잘못 읽게 만들지." },
      { speaker = "마속", text = "백약 장군과의 문답으로 지도를 다시 펼칠 이유가 생겼습니다." },
    },
  },
  [pair_key("고순", "하후돈")] = {
    title = "적진의 명장이 알아본 함진영의 기강",
    lines = {
      { speaker = "하후돈", text = "자네 진영처럼 소리 없이 단단한 군대는 상대하기가 참 버거웠네." },
      { speaker = "고순", text = "병사들이 한 호흡으로 서 있을 뿐, 꾸민 것은 하나도 없습니다." },
    },
  },
  [pair_key("고순", "서황")] = {
    title = "절도와 침묵으로 통하는 두 무인의 대화",
    lines = {
      { speaker = "서황", text = "승리를 눈앞에 두고도 대열을 지키는 장수는 천하에 귀하오." },
      { speaker = "고순", text = "공명 장군께서 이끄시는 진영의 규율 역시 깊이 존중합니다." },
    },
  },
  [pair_key("고순", "관우")] = {
    title = "두 충직한 무장이 나눈 짧은 예의",
    lines = {
      { speaker = "관우", text = "말을 아끼고 충성을 지키는 그 기개는 실로 귀한 무인의 품격이다." },
      { speaker = "고순", text = "장군의 곧은 의리 앞에서 부끄럽지 않은 칼날로 서겠습니다." },
    },
  },
  [pair_key("초선", "동탁")] = {
    title = "장안의 등불 아래 숨긴 서늘한 미소",
    lines = {
      { speaker = "동탁", text = "어지러운 정국을 다스리다 보면 그대 곁에서야 잠시 숨을 돌리는구나." },
      { speaker = "초선", text = "태사님께서 고요히 웃으실 때가 가장 평온한 밤입니다." },
    },
  },
  [pair_key("초선", "관우")] = {
    title = "달빛 아래 스친 의리와 고요한 경의",
    lines = {
      { speaker = "관우", text = "사직을 위해 마음을 숨긴 그 담력은 어떤 장수에도 뒤지지 않소." },
      { speaker = "초선", text = "장군께서 지켜 주시는 맑은 의리가 난세의 작은 등불입니다." },
    },
  },
  [pair_key("초선", "조운")] = {
    title = "고요한 밤길에 건넨 무인의 정중한 인사",
    lines = {
      { speaker = "조운", text = "어지러운 밤이 끝나면 낭자의 노고도 맑게 기억될 것입니다." },
      { speaker = "초선", text = "자룡 장군의 곧은 눈빛을 보니 마음이 한결 가벼워집니다." },
    },
  },
  [pair_key("장포", "관우")] = {
    title = "선친의 아우 앞에서 다진 젊은 맹세",
    lines = {
      { speaker = "장포", text = "숙부님! 아버님의 호통에 못지않게 앞장을 뚫어 내겠습니다!" },
      { speaker = "관우", text = "기개는 훌륭하구나. 다만 창을 뻗기 전에 주위 대오부터 살피거라." },
    },
  },
  [pair_key("장포", "황충")] = {
    title = "노장의 활과 젊은 사모의 유쾌한 호흡",
    lines = {
      { speaker = "황충", text = "하하! 익덕의 아들답게 목소리부터 들판을 흔드는구나!" },
      { speaker = "장포", text = "노장군님께서 화살로 길을 열어 주시면 제가 단숨에 밀어붙이겠습니다!" },
    },
  },
  [pair_key("장임", "관우")] = {
    title = "굽히지 않는 두 충신이 나눈 무거운 경의",
    lines = {
      { speaker = "관우", text = "끝까지 맡은 성문을 지킨 절개는 적과 아군을 가리지 않고 빛나는 법이다." },
      { speaker = "장임", text = "장군처럼 맑은 의리를 품은 무인과 마주하게 되어 영광이오." },
    },
  },
  [pair_key("장임", "마초")] = {
    title = "서량의 기세와 파촉의 방패가 겨룬 눈빛",
    lines = {
      { speaker = "마초", text = "좁은 숲길에서도 한 치 흐트러지지 않는 방패진이 인상적이었소." },
      { speaker = "장임", text = "맹기 장군의 거센 기병을 막아 내려면 그만큼 단단히 서야 했소." },
    },
  },
  [pair_key("관평", "제갈량")] = {
    title = "형주의 밤, 부장과 승상의 묵직한 조율",
    lines = {
      { speaker = "관평", text = "승상님, 아버님께 올릴 서찰과 형주 물길 지도를 정리해 왔습니다." },
      { speaker = "제갈량", text = "관평의 세심한 보좌 덕분에 동쪽 전선의 걱정이 절반으로 줄었소." },
    },
  },
  [pair_key("관평", "관흥")] = {
    title = "선친의 대도 아래 선 두 형제의 약속",
    lines = {
      { speaker = "관평", text = "아우야, 앞길을 열 때일수록 돌아갈 대열과 보급선을 먼저 살피거라." },
      { speaker = "관흥", text = "형님께서 보여 주신 차분한 용맹을 결코 잊지 않겠습니다." },
    },
  },
  [pair_key("괴량", "조조")] = {
    title = "형주의 원로가 건넨 평안의 당부",
    lines = {
      { speaker = "조조", text = "자유 공이 양양의 민심을 묶어 둔 덕분에 중남부가 크게 흔들리지 않았소." },
      { speaker = "괴량", text = "백성들이 안심하고 밭으로 돌아가면 어떤 성벽보다 강한 힘이 됩니다." },
    },
  },
  [pair_key("괴량", "순욱")] = {
    title = "형주와 허도, 두 문치가의 맑은 공명",
    lines = {
      { speaker = "순욱", text = "전란의 시대에 백성의 숨결을 지켜 낸 자유 공의 지혜를 높이 삽니다." },
      { speaker = "괴량", text = "문약 공의 왕도가 있기에 지방의 선비들도 뜻을 놓지 않습니다." },
    },
  },
  [pair_key("마량", "관우")] = {
    title = "형주 성루에서 바둑을 나누던 두 지기",
    lines = {
      { speaker = "관우", text = "계상 선생과 마주 앉으면 전쟁터의 먼지가 잠시 맑게 가라앉소." },
      { speaker = "마량", text = "장군의 곧은 의리와 절개가 형주 백성들의 가장 큰 방패입니다." },
    },
  },
  [pair_key("마량", "유표")] = {
    title = "양양 서고에서 알아본 백미의 재주",
    lines = {
      { speaker = "유표", text = "형주의 젊은 선비들 중에서도 계상의 밝은 눈은 단연 돋보이는구려." },
      { speaker = "마량", text = "사군께서 학문을 아끼신 덕분에 저희 형제도 뜻을 닦을 수 있었습니다." },
    },
  },
  [pair_key("문추", "조조")] = {
    title = "연진의 안개 속에서 마주친 거친 호걸",
    lines = {
      { speaker = "조조", text = "하북의 기병이 이리 거칠게 밀려오리라곤 짐작 못 했군." },
      { speaker = "문추", text = "승상, 말 위에서 창을 눕힐 땐 망설임 따윈 없는 법이오!" },
    },
  },
  [pair_key("문추", "관우")] = {
    title = "연진 강변에서 스친 최강의 두 창날",
    lines = {
      { speaker = "문추", text = "붉은 얼굴의 장수여, 안량의 몫까지 오늘 내가 받아 내겠다!" },
      { speaker = "관우", text = "그대의 기백을 알겠으나 내 청룡도는 쉽게 길을 비키지 않는다." },
    },
  },
  [pair_key("안량", "조조")] = {
    title = "백마 성문 앞에서 솟아오른 선봉의 기세",
    lines = {
      { speaker = "안량", text = "성 안의 장수들이여, 누가 먼저 나와 내 대도를 받아 볼 텐가!" },
      { speaker = "조조", text = "하북 선봉의 기세가 소문대로 대단하구나. 가볍게 볼 상대가 아니군." },
    },
  },
  [pair_key("안량", "유비")] = {
    title = "엇갈린 진영 사이로 스친 무인의 경의",
    lines = {
      { speaker = "유비", text = "안량 장군의 호쾌한 기백을 보니 하북의 이름이 헛되지 않구려." },
      { speaker = "안량", text = "현덕 공의 곧은 눈빛 역시 군중에서 들은 그대로입니다." },
    },
  },
  [pair_key("양수", "왕랑")] = {
    title = "명쾌한 필치와 원로의 예법이 나눈 담론",
    lines = {
      { speaker = "왕랑", text = "덕조 공의 글은 짧고 또렷하여 긴 문서가 금세 맑아집니다." },
      { speaker = "양수", text = "경흥 공께서 예법의 중심을 잡아 주시니 붓끝이 흔들리지 않습니다." },
    },
  },
  [pair_key("양수", "진군")] = {
    title = "재기 넘치는 참모와 반듯한 제도의 대화",
    lines = {
      { speaker = "진군", text = "덕조, 날카로운 재주도 공정한 틀 안에 담겨야 오래 빛나는 법이오." },
      { speaker = "양수", text = "장문 공의 묵직한 기준 덕분에 조정의 글이 한결 바르게 섭니다." },
    },
  },
  [pair_key("유선", "조조")] = {
    title = "훗날의 바람 너머로 스친 두 시대의 대비",
    lines = {
      { speaker = "유선", text = "큰 싸움을 키워 백성을 울리는 일만큼은 피하고 싶습니다." },
      { speaker = "조조", text = "난세는 부드러운 마음만으로 견디기엔 너무 거친 바람이 부는 곳이오." },
    },
  },
  [pair_key("유선", "장비")] = {
    title = "호탕한 숙부 앞에서 웃음 지은 어린 군주",
    lines = {
      { speaker = "장비", text = "전하! 걱정 마십시오! 앞을 막는 놈은 이 숙부가 다 쓸어 버리겠습니다!" },
      { speaker = "유선", text = "숙부님의 듬직한 목소리를 들으니 마음이 한결 편안해집니다." },
    },
  },
  [pair_key("유장", "제갈량")] = {
    title = "파촉의 평온과 천하의 큰 그림이 만난 자리",
    lines = {
      { speaker = "제갈량", text = "계옥 공께서 지켜 오신 곡식과 산문 덕분에 한실의 숨결이 이어졌습니다." },
      { speaker = "유장", text = "부디 전란에 지친 백성들에게 다시 평온한 계절을 돌려주십시오." },
    },
  },
  [pair_key("유장", "마초")] = {
    title = "성도 문턱을 건너온 서량 기병장의 예의",
    lines = {
      { speaker = "유장", text = "맹기 장군께서 오시니 바깥의 거친 바람도 멈춘 듯합니다." },
      { speaker = "마초", text = "파촉의 백성들이 편안히 살도록 변방의 경계를 단단히 세우겠습니다." },
    },
  },
  [pair_key("이엄", "조조")] = {
    title = "동쪽 강변을 지키는 중진과 패자의 평가",
    lines = {
      { speaker = "조조", text = "영안의 물길을 틀어쥔 수비 솜씨가 실로 꼼꼼하구려." },
      { speaker = "이엄", text = "맡은 자리의 곡식과 성문을 지키는 것이 무인의 첫째 책임입니다." },
    },
  },
  [pair_key("이엄", "법정")] = {
    title = "촉의 보급과 지략을 함께 짠 두 실무가",
    lines = {
      { speaker = "법정", text = "정방 공의 수송 날짜가 하루도 어긋나지 않아 작전이 수월합니다." },
      { speaker = "이엄", text = "효직 공께서 앞을 정확히 짚어 주시니 헛된 소모를 줄였습니다." },
    },
  },
  [pair_key("장각", "관우")] = {
    title = "어지러운 들판에서 스친 분노와 의리",
    lines = {
      { speaker = "장각", text = "굶주림에 우는 백성을 위해 깃발을 든 죄가 그리 크단 말이오!" },
      { speaker = "관우", text = "백성을 아끼는 뜻은 알지만, 난세를 불길로 키운 책임은 피할 수 없소." },
    },
  },
  [pair_key("장각", "장비")] = {
    title = "거친 호통과 누런 깃발의 정면 충돌",
    lines = {
      { speaker = "장비", text = "요망한 깃발을 당장 내려라! 백성들을 더는 어지럽히지 마라!" },
      { speaker = "장각", text = "세상이 먼저 백성을 버렸기에 들판이 불타오른 것뿐이오!" },
    },
  },
  [pair_key("감택", "황개")] = {
    title = "적벽 전야, 거짓 항복서를 품은 두 충신",
    lines = {
      { speaker = "감택", text = "장군님의 충정을 담은 이 서찰이 저쪽의 의심을 단숨에 거두게 할 겁니다." },
      { speaker = "황개", text = "덕윤의 맑은 담력이 없었으면 이 늙은 몸의 불꽃도 닿지 못했겠지." },
    },
  },
  [pair_key("감택", "정보")] = {
    title = "적벽의 밤을 준비한 원로와 담대한 선비",
    lines = {
      { speaker = "정보", text = "조조의 진영을 홀로 다녀오면서도 눈썹 하나 떨지 않았다니 대단하구려." },
      { speaker = "감택", text = "강동을 지키려는 뜻이 분명하니 두려울 까닭이 없었습니다." },
    },
  },
  [pair_key("화타", "순욱")] = {
    title = "다친 몸과 지친 시대를 함께 보듬는 대화",
    lines = {
      { speaker = "순욱", text = "원화 선생의 침과 약초가 전선에서 수많은 장병을 다시 일으켜 세웁니다." },
      { speaker = "화타", text = "문약 공처럼 백성을 먼저 살피는 마음이 곧 가장 좋은 처방이지요." },
    },
  },
  [pair_key("화타", "하후돈")] = {
    title = "상처 입은 명장과 묵묵한 명의의 조용한 인사",
    lines = {
      { speaker = "하후돈", text = "전장의 흉터는 무인의 훈장이라 여기지만, 병사들은 꼭 살려 주시오." },
      { speaker = "화타", text = "원양 장군의 깊은 배려를 알기에 막사 뒤편 약탕기가 식지 않습니다." },
    },
  },
  [pair_key("전풍", "순욱")] = {
    title = "기주와 허도, 서로의 품격을 알아본 두 모사",
    lines = {
      { speaker = "순욱", text = "원호 공의 곧은 직언을 들을 줄 알았다면 하북이 훨씬 단단했을 것입니다." },
      { speaker = "전풍", text = "문약 공의 왕도가 끝까지 흔들리지 않기를 멀리서나마 바랄 뿐이오." },
    },
  },
  [pair_key("전풍", "문추")] = {
    title = "거친 선봉장을 향한 원호의 마지막 당부",
    lines = {
      { speaker = "전풍", text = "문추 장군, 들판에 놓인 짐수레에 눈이 팔리면 대열이 무너집니다." },
      { speaker = "문추", text = "원호 공의 걱정이 깊구려. 그래도 앞길은 내 창으로 먼저 열어 보겠소." },
    },
  },
  [pair_key("장제", "원소")] = {
    title = "중원의 명문과 서량 노장의 스친 평가",
    lines = {
      { speaker = "원소", text = "험한 서북에서 이끌고 온 기병들의 기세가 예사롭지 않구려." },
      { speaker = "장제", text = "병사들의 배를 채우고 깃발을 지켜 주는 곳이면 어디든 서겠습니다." },
    },
  },
  [pair_key("장수", "곽가")] = {
    title = "귀재와 완성의 옛 호걸이 나눈 짧은 문답",
    lines = {
      { speaker = "곽가", text = "장수 장군께서 서쪽을 맡아 주시니 동쪽 판이 한결 가벼워졌소." },
      { speaker = "장수", text = "봉효 공의 안목 덕분에 헛된 싸움을 크게 줄일 수 있었습니다." },
    },
  },
  [pair_key("괴월", "가후")] = {
    title = "조용히 판을 읽는 두 책사의 서늘한 미소",
    lines = {
      { speaker = "가후", text = "이도 공께서 형주의 열쇠를 지켜 낸 솜씨는 참으로 침착하셨소." },
      { speaker = "괴월", text = "문화 공에 비하면 저는 그저 백성의 안전을 먼저 챙겼을 뿐입니다." },
    },
  },
  [pair_key("가규", "곽가")] = {
    title = "실무의 물길과 귀재의 안목이 만난 밤",
    lines = {
      { speaker = "곽가", text = "양도 공이 뚫어 둔 수로 덕분에 원정 수레의 속도가 두 배가 되었소." },
      { speaker = "가규", text = "봉효 공께서 먼 길을 미리 짚어 주시니 물길도 쉽게 열렸습니다." },
    },
  },
  [pair_key("가규", "조인")] = {
    title = "번성과 회남을 버텨 낸 성실한 두 장수",
    lines = {
      { speaker = "조인", text = "양도 공이 뚫어 준 물길 덕분에 수군 보급이 한결 빨라졌소." },
      { speaker = "가규", text = "자효 장군께서 남쪽 성문을 막아 주신 덕분에 공사에 집중할 수 있었습니다." },
    },
  },
  [pair_key("가규", "하후돈")] = {
    title = "둔전과 수로로 북쪽의 곳간을 채운 두 기둥",
    lines = {
      { speaker = "하후돈", text = "허도의 둔전에 회남의 물길이 더해지니 흉년도 두렵지 않군." },
      { speaker = "가규", text = "원양 장군께서 본보기를 세워 주신 덕분에 공사도 수월했습니다." },
    },
  },
  [pair_key("화흠", "조비")] = {
    title = "새 조정의 예법과 질서를 세운 두 사람",
    lines = {
      { speaker = "조비", text = "자어 공, 어지러운 시대의 끝에 선비의 예법이 비로소 제자리를 찾았습니다." },
      { speaker = "화흠", text = "백성들이 안심하고 생업으로 돌아오면 새 시대의 기틀도 굳어집니다." },
    },
  },
  [pair_key("왕윤", "조조")] = {
    title = "기울어진 장안과 떠오르는 중원의 짧은 교차",
    lines = {
      { speaker = "왕윤", text = "사직을 걱정하는 마음이 남아 있다면 도성의 등불을 잊지 마시오." },
      { speaker = "조조", text = "사도 공의 절개는 기리되, 난세를 끝낼 힘은 이제 내 손에 있소." },
    },
  },
  [pair_key("마등", "순욱")] = {
    title = "서량 기병의 충정과 허도 재상의 예우",
    lines = {
      { speaker = "순욱", text = "수성 장군께서 서쪽을 평온히 지켜 주시니 조정도 깊이 신뢰합니다." },
      { speaker = "마등", text = "문약 공의 정중한 예우에 보답하도록 변방의 깃발을 곧게 세우겠습니다." },
    },
  },
  [pair_key("도겸", "노식")] = {
    title = "스승과 태수가 나눈 서주의 평안과 예법",
    lines = {
      { speaker = "노식", text = "공조의 너그러운 다스림 덕분에 서주 백성들이 굶주림을 면하고 있소." },
      { speaker = "도겸", text = "어르신의 가르침을 본받아 끝까지 어진 정치를 지켜 보겠습니다." },
    },
  },
  [pair_key("한복", "조조")] = {
    title = "기주의 창고를 스쳐 지나간 두 시선의 대비",
    lines = {
      { speaker = "한복", text = "넓은 땅을 지켜 내려면 곡식보다 먼저 흔들리지 않는 배포가 필요하더군요." },
      { speaker = "조조", text = "그 사실을 일찍 알았더라면 하북의 판도 달라졌을 것이오." },
    },
  },
  [pair_key("조식", "공융")] = {
    title = "문장을 아끼는 두 선비의 따뜻한 교감",
    lines = {
      { speaker = "공융", text = "자건 공자의 글에는 시대를 건너뛰는 맑은 울림이 담겨 있습니다." },
      { speaker = "조식", text = "문거 공 같은 어른이 제 시를 알아주시니 외로운 밤이 가벼워집니다." },
    },
  },
  [pair_key("육항", "사마의")] = {
    title = "서릉과 낙양, 세대를 건너 알아본 지략",
    lines = {
      { speaker = "사마의", text = "강동에도 아버지를 닮아 차분하고 깊은 눈을 가진 젊은이가 자랐군." },
      { speaker = "육항", text = "강을 지키는 장수는 파도보다 먼저 물밑의 흐름을 읽는 법입니다." },
    },
  },
  [pair_key("오의", "관우")] = {
    title = "형주와 한중을 받친 두 묵직한 기둥",
    lines = {
      { speaker = "관우", text = "자원 장군께서 한중의 군량을 지켜 주시니 동쪽에서도 마음이 놓이오." },
      { speaker = "오의", text = "장군의 곧은 의리와 기백을 본받아 변방을 흐트러짐 없이 지키겠습니다." },
    },
  },
  [pair_key("순유", "진군")] = {
    title = "조용한 전략가와 공정한 제도의 만남",
    lines = {
      { speaker = "진군", text = "공달 공의 계책이 늘 소리 없이 통하는 까닭을 알 것 같습니다." },
      { speaker = "순유", text = "장문 공께서 반듯한 틀을 지켜 주시니 계책도 흔들리지 않지요." },
    },
  },
  [pair_key("손건", "제갈량")] = {
    title = "먼 길을 오간 사신과 승상의 따뜻한 차 한 잔",
    lines = {
      { speaker = "제갈량", text = "공우 공이 지켜 준 신의 덕분에 동맹의 문이 언제든 활짝 열려 있소." },
      { speaker = "손건", text = "승상의 맑은 뜻이 곧 천하의 신뢰를 잇는 가장 튼튼한 다리입니다." },
    },
  },
  [pair_key("서서", "제갈량")] = {
    title = "와룡과 단복이 남긴 천하의 조용한 미소",
    lines = {
      { speaker = "서서", text = "그대에게 모든 뜻을 맡기고 떠나는 발걸음은 가벼웠지만 마음은 무거웠소." },
      { speaker = "제갈량", text = "원직 공이 먼저 길을 열어 주셨기에 저도 주저 없이 초막을 나섰습니다." },
    },
  },
  [pair_key("반장", "노숙")] = {
    title = "강변의 밤안개와 대부의 너그러운 신뢰",
    lines = {
      { speaker = "노숙", text = "문규 장군이 맡은 나루는 언제 지나가도 고요하고 빈틈이 없더군요." },
      { speaker = "반장", text = "자경 대부께서 보급과 믿음을 보내 주시니 매복도 한결 날카로워집니다." },
    },
  },
  [pair_key("맹획", "강유")] = {
    title = "남중의 기개와 북벌장의 담백한 약속",
    lines = {
      { speaker = "맹획", text = "젊은 장수가 북쪽으로 간다니 우리 부족의 말과 약재도 보태 주겠소!" },
      { speaker = "강유", text = "대왕께서 남쪽을 평온히 지켜 주시니 안심하고 산을 넘습니다." },
    },
  },
  [pair_key("황조", "사마의")] = {
    title = "강하의 버팀목과 먼 훗날의 냉철한 시선",
    lines = {
      { speaker = "사마의", text = "오랜 세월 같은 물길을 지켜 낸 뚝심은 쉽게 흉내 낼 수 없소." },
      { speaker = "황조", text = "강을 지키는 일은 화려한 말보다 무거운 쇠사슬로 완성되는 법이지요." },
    },
  },
  [pair_key("축융", "유비")] = {
    title = "남만의 여걸과 인덕의 군주가 나눈 신의",
    lines = {
      { speaker = "유비", text = "부인과 남쪽 부족의 자존심을 존중하는 것이 촉의 오랜 약속입니다." },
      { speaker = "축융", text = "말과 행동이 같은 군주라면 우리 부족도 기꺼이 등을 맡기겠소." },
    },
  },
  [pair_key("채모", "손권")] = {
    title = "장강 수군을 사이에 둔 두 지휘관의 경계",
    lines = {
      { speaker = "손권", text = "형주 수군의 대열이 예전보다 훨씬 묵직해졌더군." },
      { speaker = "채모", text = "강동의 빠른 배들도 결코 만만치 않소. 물길 위에서 다시 봅시다." },
    },
  },
  [pair_key("종요", "제갈량")] = {
    title = "서북의 명필과 촉의 승상이 알아본 필치",
    lines = {
      { speaker = "종요", text = "공명의 글에는 군사의 수보다 백성의 숨결이 먼저 담겨 있구려." },
      { speaker = "제갈량", text = "원상 공의 곧은 서체와 관중의 안정 역시 천하가 다 알아주는 바입니다." },
    },
  },
  [pair_key("조창", "가후")] = {
    title = "북방 기병장과 침묵하는 모사의 조율",
    lines = {
      { speaker = "가후", text = "자문 공자의 속도에 약간의 기다림만 보태면 북방은 이미 평정된 셈이오." },
      { speaker = "조창", text = "문화 공의 짧은 한마디가 늘 내 앞길을 환히 밝혀 줍니다." },
    },
  },
  [pair_key("장제", "순욱")] = {
    title = "서량 노장의 현실과 허도의 맑은 예법",
    lines = {
      { speaker = "순욱", text = "먼 길에서 병사들을 온전히 거느려 온 성의가 귀합니다." },
      { speaker = "장제", text = "병사들이 안심하고 쉴 터전이 있다면 어디든 기꺼이 지키겠습니다." },
    },
  },
  [pair_key("장수", "진군")] = {
    title = "서량 기병과 조정 법도가 나눈 정돈된 인사",
    lines = {
      { speaker = "진군", text = "장군께서 맡은 고을은 치안이 고르고 군영도 깔끔히 정돈되어 있더군." },
      { speaker = "장수", text = "장문 공이 세워 둔 반듯한 기준 덕분에 저도 한결 편합니다." },
    },
  },
  [pair_key("유종", "제갈량")] = {
    title = "형주의 갈림길에서 보낸 조용한 배웅",
    lines = {
      { speaker = "제갈량", text = "백성들의 피를 줄이려 고개 숙인 마음을 역사가 가볍게 여기지 않을 것이오." },
      { speaker = "유종", text = "선생께서 형주의 남은 뜻을 이끌어 주시니 마음이 한결 가벼워집니다." },
    },
  },
  [pair_key("유기", "노숙")] = {
    title = "적벽을 앞둔 강하와 강동의 조용한 악수",
    lines = {
      { speaker = "노숙", text = "유기 공께서 강하의 물길을 열어 주신 덕분에 동맹의 첫걸음이 굳어졌습니다." },
      { speaker = "유기", text = "북쪽의 큰 파도를 함께 막아 낼 수 있다면 그것만으로 족합니다." },
    },
  },
  [pair_key("사섭", "유비")] = {
    title = "남방 항구의 평온을 지켜 낸 두 어진 군주",
    lines = {
      { speaker = "유비", text = "먼 남쪽에서 학문과 교역을 지켜 주시는 위언 공께 깊이 경의를 표하오." },
      { speaker = "사섭", text = "현덕 공의 인덕이 남쪽 바다 건너까지 따뜻이 전해지고 있습니다." },
    },
  },
  [pair_key("방덕", "순욱")] = {
    title = "곧은 무인의 절개와 허도 재상의 예우",
    lines = {
      { speaker = "순욱", text = "영명 장군의 흐트러지지 않는 충심이 조정의 든든한 본보기가 됩니다." },
      { speaker = "방덕", text = "문약 공께서 후방을 밝혀 주시니 전선에서도 뒤를 돌아보지 않습니다." },
    },
  },
  [pair_key("괴월", "제갈량")] = {
    title = "형주의 원로 책사와 젊은 와룡의 조용한 인사",
    lines = {
      { speaker = "괴월", text = "공명 공이 펼칠 천하의 그림은 이미 형주의 강물보다 넓구려." },
      { speaker = "제갈량", text = "이도 공께서 양양의 질서를 정돈해 주신 덕분에 많은 것을 배웠습니다." },
    },
  },
  [pair_key("곽사", "순욱")] = {
    title = "거친 서량의 창과 허도의 반듯한 붓이 스친 시선",
    lines = {
      { speaker = "순욱", text = "칼날로 세운 권세도 결국 백성의 신의가 떠나면 바람에 흩어집니다." },
      { speaker = "곽사", text = "선비의 잔소리가 길지만, 오늘은 도성의 질서가 무겁다는 걸 인정하오." },
    },
  },
  [pair_key("간옹", "제갈량")] = {
    title = "오랜 고향 벗의 농담과 승상의 드문 미소",
    lines = {
      { speaker = "간옹", text = "공명, 등불을 좀 끄고 쉬시오. 그래야 천하도 숨을 돌리지 않겠소." },
      { speaker = "제갈량", text = "헌화 공이 진영에 오시면 무거운 회의장에도 바람이 통하는군요." },
    },
  },
  [pair_key("화흠", "곽가")] = {
    title = "차분한 문신과 자유로운 귀재의 대비",
    lines = {
      { speaker = "곽가", text = "자어 공이 반듯한 문서를 다듬어 주시니 저도 마음껏 수를 던집니다." },
      { speaker = "화흠", text = "봉효 공의 날카로운 안목이 있기에 어지러운 판이 빨리 가라앉지요." },
    },
  },
  [pair_key("한수", "곽가")] = {
    title = "서량의 거친 바람을 읽는 두 날카로운 눈",
    lines = {
      { speaker = "곽가", text = "문약 공의 마음이 서북 산맥의 눈보다 더 차갑게 식어 있더군." },
      { speaker = "한수", text = "봉효 공의 짧은 말 한마디가 수천 척후보다 훨씬 정확하구려." },
    },
  },
  [pair_key("한복", "순욱")] = {
    title = "기주의 창고를 회고하며 나눈 두 선비의 문답",
    lines = {
      { speaker = "순욱", text = "문절 공이 백성의 수확을 지키려 했던 뜻은 허도에서도 알고 있습니다." },
      { speaker = "한복", text = "문약 공 같은 곧은 기둥이 있었다면 기주도 오래 버텼겠지요." },
    },
  },
  [pair_key("하후패", "조운")] = {
    title = "먼 길을 넘어온 장수와 맑은 명장의 예우",
    lines = {
      { speaker = "조운", text = "북쪽의 산길을 넘어온 결단이 결코 가볍지 않음을 잘 압니다." },
      { speaker = "하후패", text = "자룡 장군의 청렴한 무위 앞에서 부끄럽지 않은 칼날로 서겠습니다." },
    },
  },
  [pair_key("진궁", "가후")] = {
    title = "뜻을 굽히지 않는 참모와 살아남는 모사의 대비",
    lines = {
      { speaker = "가후", text = "공대 공처럼 꺾이지 않는 절개는 난세에 가장 귀하면서도 위태로운 법이오." },
      { speaker = "진궁", text = "문화 공의 고요한 처세 역시 천하에 둘도 없는 지혜이지요." },
    },
  },
  [pair_key("이각", "유비")] = {
    title = "장안의 거친 칼날과 인덕의 깃발이 스친 순간",
    lines = {
      { speaker = "유비", text = "도성 백성의 울음이 멈추지 않는데 어찌 칼만 높이 드십니까." },
      { speaker = "이각", text = "부드러운 말로 병사들의 배를 채울 수 있었다면 내게 칼도 필요 없었지." },
    },
  },
  [pair_key("유장", "순욱")] = {
    title = "파촉의 평온과 허도의 왕도가 나눈 조용한 공감",
    lines = {
      { speaker = "순욱", text = "계옥 공께서 싸움을 키우지 않으신 덕분에 백성의 집이 온전히 남았습니다." },
      { speaker = "유장", text = "문약 공의 따뜻한 이해가 오랜 근심을 덜어 주는구려." },
    },
  },
  [pair_key("유언", "순욱")] = {
    title = "서쪽 산문으로 떠난 종친과 허도 재상의 서찰",
    lines = {
      { speaker = "유언", text = "문약, 중원의 불길이 가라앉는 날까지 한실의 예법만은 지켜 주시오." },
      { speaker = "순욱", text = "군림 공께서 익주의 평온을 다져 주시니 저도 마음을 놓습니다." },
    },
  },
  [pair_key("유선", "손권")] = {
    title = "촉과 오의 오랜 동맹을 이어 간 조용한 인사",
    lines = {
      { speaker = "손권", text = "선친들께서 맺으신 동맹의 약속이 아직도 강물처럼 이어지고 있구려." },
      { speaker = "유선", text = "강동과 촉의 백성이 평온히 농사짓기를 진심으로 바랍니다." },
    },
  },
  [pair_key("고순", "유비")] = {
    title = "묵묵한 함진영과 인덕의 칼날이 스친 순간",
    lines = {
      { speaker = "유비", text = "장군의 부대는 수적 열세에서도 기강이 흐트러지지 않는군요." },
      { speaker = "고순", text = "장수는 말로 이름을 얻지 않습니다. 맡은 대열을 지킬 뿐이오." },
    },
  },
  [pair_key("공손찬", "장비")] = {
    title = "북방 백마의 기세와 연인 장익덕의 호탕한 재회",
    lines = {
      { speaker = "공손찬", text = "익덕, 예전 유주에서 함께 술을 나누던 기개가 여전하구나!" },
      { speaker = "장비", text = "하하! 형님과 나란히 달리던 그 바람이 아직도 귀에 맴돕니다!" },
    },
  },
  [pair_key("도겸", "손견")] = {
    title = "서주의 넉넉한 곡창과 강동 호랑이의 예우",
    lines = {
      { speaker = "도겸", text = "문대 장군, 황건을 물리친 용맹 덕분에 백성이 숨을 돌립니다." },
      { speaker = "손견", text = "공조 공께서 서주의 곳간을 지키고 계시니 군영도 한결 든든하오." },
    },
  },
  [pair_key("마등", "마초")] = {
    title = "서량의 매서운 바람 아래 부자가 다진 결의",
    lines = {
      { speaker = "마등", text = "맹기야, 서량의 창은 거칠지만 의리까지 가벼워서는 안 된다." },
      { speaker = "마초", text = "아버님의 가르침을 잊지 않고 가문의 깃발을 높이 세우겠습니다." },
    },
  },
  [pair_key("맹획", "마속")] = {
    title = "남중의 깊은 밀림과 젊은 책사의 긴 설전",
    lines = {
      { speaker = "마속", text = "성을 치는 것은 하책이요, 마음을 얻는 것이 상책입니다." },
      { speaker = "맹획", text = "말솜씨가 번듯하구나. 하지만 우리 산중 백성도 신의는 안다!" },
    },
  },
  [pair_key("사마소", "강유")] = {
    title = "낙양의 계산된 눈과 검각을 지키는 불굴의 시선",
    lines = {
      { speaker = "사마소", text = "백약, 기울어 가는 대세를 붙들려 애쓰는 뜻이 참으로 굳세오." },
      { speaker = "강유", text = "승산이 얇다 해도 물러설 수 없는 길이 있는 법이오." },
    },
  },
  [pair_key("오의", "위연")] = {
    title = "묵직한 노장과 거친 선봉이 나눈 짧은 경계",
    lines = {
      { speaker = "오의", text = "문장, 앞장서는 용맹은 귀하나 후방 보급선도 함께 보아야 하오." },
      { speaker = "위연", text = "알고 있소. 그래도 망설이다 기회를 놓치는 꼴은 못 보겠구려." },
    },
  },
  [pair_key("왕랑", "손책")] = {
    title = "회계의 옛 원로와 강동 소패왕의 마주 선 시선",
    lines = {
      { speaker = "왕랑", text = "젊은 기세로 강물을 건널 수는 있어도 민심은 예로써 얻는 법이오." },
      { speaker = "손책", text = "경서의 가르침은 존중하오만, 어지러운 난세는 결단을 기다리네." },
    },
  },
  [pair_key("왕윤", "동탁")] = {
    title = "조정의 낡은 법도와 권신의 거친 웃음 사이",
    lines = {
      { speaker = "동탁", text = "사도 공, 이제 조정의 일은 내 뜻대로 움직이니 걱정 말게." },
      { speaker = "왕윤", text = "예법의 그늘이 짙어지는 날일수록 천명의 무게도 커지는 법이지요." },
    },
  },
  [pair_key("육항", "양호")] = {
    title = "국경 너머 두 명장이 나눈 맑은 신의와 약주",
    lines = {
      { speaker = "양호", text = "유절 공, 어제 보낸 약재가 진영의 병사들에게 도움이 되었소?" },
      { speaker = "육항", text = "숙자 공의 곧은 풍모 덕분에 국경에도 따뜻한 바람이 부는구려." },
    },
  },
  [pair_key("곽사", "가후")] = {
    title = "서량의 거친 칼과 어둠을 읽는 조용한 혀",
    lines = {
      { speaker = "곽사", text = "문화, 도성을 쥐려면 결국 군사 수와 창끝이 답이 아니더냐." },
      { speaker = "가후", text = "창끝을 세우되 언제 거둘지 아는 이가 끝까지 살아남는 법이지요." },
    },
  },
  [pair_key("관평", "강유")] = {
    title = "형주의 충직한 젊은 장수와 북벌의 후계자가 나눈 인사",
    lines = {
      { speaker = "강유", text = "관 장군의 침착한 기풍을 뵈니 승상께서 아끼신 까닭을 알겠소." },
      { speaker = "관평", text = "백약 공께서 한실의 깃발을 이어 주시니 저도 마음이 든든합니다." },
    },
  },
  [pair_key("마량", "방통")] = {
    title = "백미의 맑은 붓과 봉추의 날카로운 안목",
    lines = {
      { speaker = "마량", text = "사원 공의 수에는 거침이 없지만 백성의 숨결도 함께 챙기시지요." },
      { speaker = "방통", text = "계상 공의 고른 필치가 곁에 있으니 나도 안심하고 수를 던지겠소." },
    },
  },
  [pair_key("반장", "황개")] = {
    title = "강동의 거친 노장과 매서운 추격장의 호탕한 건배",
    lines = {
      { speaker = "황개", text = "문규, 강바람이 거세도 노 젓는 손은 흔들리지 않아야 한다!" },
      { speaker = "반장", text = "공복 장군께서 앞장서신다면 뒤를 놓치는 일은 없을 겁니다!" },
    },
  },
  [pair_key("서서", "방통")] = {
    title = "난세를 건너온 두 지혜로운 벗의 조용한 문답",
    lines = {
      { speaker = "서서", text = "사원, 공을 서두르다가는 뜻밖의 복병을 만나기 쉬우니 조심하시오." },
      { speaker = "방통", text = "원직의 고요한 걱정이 늘 내 들뜬 마음을 붙잡아 주는구려." },
    },
  },
  [pair_key("손건", "장비")] = {
    title = "온화한 사신과 천둥 같은 맹장의 유쾌한 한때",
    lines = {
      { speaker = "장비", text = "공우, 사신 길에 오르느라 고생했으니 이 술 한 사발 쭉 들이켜시오!" },
      { speaker = "손건", text = "익덕 장군 덕분에 먼 길 피로가 단숨에 날아가는 것 같습니다." },
    },
  },
  [pair_key("순유", "장료")] = {
    title = "말수 적은 지략가와 합비 명장의 묵직한 호흡",
    lines = {
      { speaker = "순유", text = "문원 장군께서 선봉에 서시면 내 기책도 별다른 수고가 들지 않소." },
      { speaker = "장료", text = "공달 공이 열어 주신 틈으로 달리기만 하면 승부는 이미 기울어 있지요." },
    },
  },
  [pair_key("양수", "하후돈")] = {
    title = "날카로운 재사와 외눈 노장의 엇갈린 기풍",
    lines = {
      { speaker = "하후돈", text = "덕조, 총명함은 귀하나 주공의 뜻을 너무 앞서 읽지는 말게." },
      { speaker = "양수", text = "원양 장군의 투박하지만 곧은 충고를 마음에 새겨 두겠습니다." },
    },
  },
  [pair_key("이엄", "위연")] = {
    title = "거친 두 무인이 병참선을 두고 나눈 짧은 언쟁",
    lines = {
      { speaker = "위연", text = "정방, 보급 수레가 늦으면 전선의 칼날도 무뎌지는 법이오." },
      { speaker = "이엄", text = "문장, 내 맡은 후방 수송은 그대 생각만큼 가볍지 않으니 두고 보시오." },
    },
  },
  [pair_key("장각", "손견")] = {
    title = "누런 하늘의 외침과 강동 호랑이의 서슬 퍼런 대치",
    lines = {
      { speaker = "손견", text = "백성의 굶주림을 빌미로 천하에 불길을 지르는 뜻이 과연 옳소?" },
      { speaker = "장각", text = "오래된 하늘이 이미 썩어 내려앉았거늘, 새바람이 불지 않을 수 있겠소." },
    },
  },
  [pair_key("오의", "황충")] = {
    title = "촉의 두 노장이 나눈 묵직한 술잔과 칼날의 예우",
    lines = {
      { speaker = "오의", text = "한승 장군의 활시위가 울리면 젊은 장수들까지 다시 일어섭니다." },
      { speaker = "황충", text = "자경 공께서 후방을 굳건히 지켜 주시니 마음 놓고 시위를 당기지요." },
    },
  },
  [pair_key("왕윤", "곽가")] = {
    title = "쇠락한 도성의 원로와 천하를 내다보는 귀재",
    lines = {
      { speaker = "왕윤", text = "봉효 같은 총명한 재사가 난세를 바로잡는 기둥이 되어 주길 바라오." },
      { speaker = "곽가", text = "사도 공의 깊은 충정은 알지만 때가 익을 때까지 숨을 고르셔야 합니다." },
    },
  },
  [pair_key("원술", "장료")] = {
    title = "수춘의 화려한 깃발과 곧은 무인의 냉랭한 시선",
    lines = {
      { speaker = "원술", text = "문원, 천명을 받은 이 곁에 서면 부귀영화는 절로 따라오는 법이다!" },
      { speaker = "장료", text = "무인은 비단 옷자락이 아니라 주군의 명분과 기강을 보고 따릅니다." },
    },
  },
  [pair_key("장수", "장료")] = {
    title = "완성의 창과 합비의 칼이 마주한 무예의 공명",
    lines = {
      { speaker = "장료", text = "북지창왕의 창끝은 군영 안에서도 단연 돋보이는 기세로군요." },
      { speaker = "장수", text = "문원 장군과 나란히 선봉에 설 수 있다면 어떤 적도 두렵지 않소." },
    },
  },
  [pair_key("장익", "마대")] = {
    title = "북벌의 거친 산길에서 두 촉장이 나눈 의리",
    lines = {
      { speaker = "마대", text = "백공, 백성도 지쳤지만 전선의 깃발은 여전히 우리 어깨에 걸려 있소." },
      { speaker = "장익", text = "알고 있소. 그러니 무리하지 않고 단단히 한 걸음씩 나아갑시다." },
    },
  },
  [pair_key("장임", "제갈량")] = {
    title = "익주의 충직한 명장과 와룡의 비장한 문답",
    lines = {
      { speaker = "제갈량", text = "장군의 굳은 절개가 아니었다면 서천의 길도 훨씬 멀었을 것이오." },
      { speaker = "장임", text = "충신은 두 주인을 섬기지 않는 법이니 내 도리를 지켰을 뿐입니다." },
    },
  },
  [pair_key("장제", "장료")] = {
    title = "서량의 거친 옛 장수와 정예 무인의 짧은 인사",
    lines = {
      { speaker = "장제", text = "문원, 난세엔 칼날만큼이나 발 빠른 결단이 목숨을 구하는 법이오." },
      { speaker = "장료", text = "그래도 장수에게 마지막까지 남는 건 지킬 줄 아는 기율이지요." },
    },
  },
  [pair_key("정욱", "허저")] = {
    title = "서늘한 원로 책사와 우직한 호위장의 든든한 호흡",
    lines = {
      { speaker = "정욱", text = "중강, 주공 곁을 지키는 자네의 두 어깨가 만 군사보다 든든하네." },
      { speaker = "허저", text = "하하! 정 선생이 머리를 쓰면 난 그저 주공 앞만 단단히 막으면 되지!" },
    },
  },
  [pair_key("제갈각", "주유")] = {
    title = "동오의 젊은 재사와 대도독의 매서운 시선 교차",
    lines = {
      { speaker = "주유", text = "원손의 재주는 번뜩이지만 승리가 길어질수록 독기를 경계해야 하네." },
      { speaker = "제갈각", text = "대도독께서 닦아 놓으신 강동의 명예를 한층 더 드높이겠습니다." },
    },
  },
  [pair_key("조식", "사마의")] = {
    title = "칠보시의 슬픈 붓과 차가운 권력의 그림자",
    lines = {
      { speaker = "조식", text = "중달 공, 한 나라의 기틀을 지탱하는 건 권세보다 맑은 문장이라네." },
      { speaker = "사마의", text = "공자의 고운 시구는 아름답지만 어지러운 정국은 냉정한 셈을 요구하지요." },
    },
  },
  [pair_key("주창", "마대")] = {
    title = "묵묵한 두 촉장이 진영 어귀에서 나눈 의리",
    lines = {
      { speaker = "마대", text = "주 장군, 무거운 대도를 메고도 걸음이 한결같이 빠르시구려." },
      { speaker = "주창", text = "하하! 주군과 형님을 위해서라면 천리 길도 가벼운 법이지!" },
    },
  },
  [pair_key("화타", "황충")] = {
    title = "백발 노장의 활시위와 신의의 차분한 맥진",
    lines = {
      { speaker = "화타", text = "한승 장군, 어깨 힘은 여전하시지만 밤이슬은 조심하셔야 합니다." },
      { speaker = "황충", text = "원화 선생의 침 한 방이면 젊은 장수들보다 오래 달리겠구려!" },
    },
  },
  [pair_key("간옹", "황충")] = {
    title = "능청스러운 농담과 노장의 호탕한 웃음소리",
    lines = {
      { speaker = "간옹", text = "한승 장군, 활시위를 그리 당기시면 적들이 놀라 미리 도망치겠습니다." },
      { speaker = "황충", text = "허허! 헌화 공이 진영을 웃게 하니 화살도 더 멀리 날아가는군!" },
    },
  },
  [pair_key("괴량", "관우")] = {
    title = "형주 원로의 예법과 관운장의 무거운 침묵",
    lines = {
      { speaker = "괴량", text = "형주를 오래 지키려면 무위와 함께 호족들의 신의도 보듬으셔야 하오." },
      { speaker = "관우", text = "자유 공의 조용한 충고를 가볍게 넘기지 않을 것이오." },
    },
  },
  [pair_key("괴월", "유비")] = {
    title = "양양의 옛 참모와 인덕의 군주가 나눈 인사",
    lines = {
      { speaker = "유비", text = "이도 공께서 형주의 질서를 세워 주신 덕분에 백성이 평온했소." },
      { speaker = "괴월", text = "사군께서 민심을 먼저 보시니 이 땅도 오래도록 든든하겠군요." },
    },
  },
  [pair_key("노식", "관우")] = {
    title = "스승의 곧은 풍모와 청룡언월도의 깊은 예우",
    lines = {
      { speaker = "관우", text = "노 선생의 곧은 절개가 유비 형님께서 늘 말씀하시던 그대로군요." },
      { speaker = "노식", text = "현덕이 자네 같은 의로운 동지를 얻었으니 한실의 불씨도 꺼지지 않겠네." },
    },
  },
  [pair_key("문추", "허저")] = {
    title = "두 괴력 무인이 마주 서자 흔들린 땅의 울림",
    lines = {
      { speaker = "문추", text = "듣던 대로 덩치가 산만하구나! 한 합 겨루어 보고 싶군!" },
      { speaker = "허저", text = "좋다! 누구 힘이 더 센지 이 주먹으로 똑똑히 보여 주지!" },
    },
  },
  [pair_key("방덕", "허저")] = {
    title = "말없는 두 호걸이 성문 앞에서 나눈 든든한 눈빛",
    lines = {
      { speaker = "허저", text = "영명, 말수는 적어도 싸움터에서 믿을 놈은 자네뿐이군." },
      { speaker = "방덕", text = "중강이 주공의 앞을 지키니 나도 안심하고 창을 휘두르겠소." },
    },
  },
  [pair_key("왕랑", "주유")] = {
    title = "강동의 원로 학사와 대도독의 정중한 시선",
    lines = {
      { speaker = "왕랑", text = "공근, 승리의 함성 뒤에도 백성의 안식처는 남아 있어야 하오." },
      { speaker = "주유", text = "경흥 공의 가르침을 새겨 강동의 물길과 평온을 함께 지키겠습니다." },
    },
  },
  [pair_key("원술", "가후")] = {
    title = "화려한 욕망의 궁정과 냉철한 계산의 시선",
    lines = {
      { speaker = "원술", text = "문화, 천명을 받은 이의 깃발 아래 천하가 머지않아 무릎 꿇을 것이다!" },
      { speaker = "가후", text = "높은 자리일수록 아래에서 흔들리는 균열을 먼저 보셔야 합니다." },
    },
  },
  [pair_key("왕윤", "허저")] = {
    title = "궁성 원로의 깊은 시름과 호위장의 우직한 맹세",
    lines = {
      { speaker = "왕윤", text = "나라의 기둥이 흔들릴 때일수록 문 앞을 지키는 무인이 귀하다네." },
      { speaker = "허저", text = "복잡한 건 모르지만 어른께서 지키시는 이 성문만은 내가 막아 주지." },
    },
  },
  [pair_key("이각", "장료")] = {
    title = "장안의 거친 칼날과 절제된 무예의 서늘한 대치",
    lines = {
      { speaker = "이각", text = "문원, 힘으로 쥔 권세가 세상에서 제일 빠른 법이 아니더냐." },
      { speaker = "장료", text = "기율이 무너진 칼날은 결국 자신의 진영부터 베고 마는 법이오." },
    },
  },
  [pair_key("전풍", "허저")] = {
    title = "곧은 간언의 붓끝과 묵묵한 철방패의 만남",
    lines = {
      { speaker = "전풍", text = "충성은 듣기 좋은 말로 꾸미는 것이 아니라 위험을 막는 데 있다네." },
      { speaker = "허저", text = "그 말은 참 마음에 드는군! 나도 주공 앞을 막는 게 내 충성이지!" },
    },
  },
  [pair_key("채모", "관우")] = {
    title = "장강 수채의 주인과 형주 명장의 묵직한 긴장",
    lines = {
      { speaker = "채모", text = "형주의 물결은 육지의 기병처럼 쉽게 길들여지지 않는 법이오." },
      { speaker = "관우", text = "물길을 아는 것도 중요하나 강안을 지키는 명분이 먼저일 것이오." },
    },
  },
  [pair_key("축융", "마대")] = {
    title = "남중의 불꽃 전사와 촉장 마대의 유쾌한 비무",
    lines = {
      { speaker = "축융", text = "촉 땅 장수들은 말재주만 좋은 줄 알았는데 제법 날렵하구나!" },
      { speaker = "마대", text = "대왕 부인의 비도는 소문보다 훨씬 매섭군요. 긴장을 늦출 수 없겠소." },
    },
  },
  [pair_key("안량", "허저")] = {
    title = "하북의 대도와 위나라 괴력이 스친 천둥 같은 순간",
    lines = {
      { speaker = "안량", text = "중강이라 했느냐? 네 팔힘이 정말 내 대도를 막아 낼 수 있겠냐!" },
      { speaker = "허저", text = "말이 길다! 덤벼 보면 누가 더 센지 바로 알게 될 거다!" },
    },
  },
  [pair_key("유언", "황충")] = {
    title = "파촉의 원로 태수와 백발 명궁이 나눈 예우",
    lines = {
      { speaker = "유언", text = "한승 장군의 활솜씨가 서쪽 관문을 지켜 준다면 더 바랄 게 없소." },
      { speaker = "황충", text = "태수 공께서 민심을 안정시켜 주시니 시위를 당기는 손도 가볍구려." },
    },
  },
  [pair_key("유종", "조운")] = {
    title = "형주의 어린 군주와 상산 명장이 나눈 조용한 당부",
    lines = {
      { speaker = "조운", text = "어려운 선택의 길에서도 백성들의 얼굴을 먼저 떠올려 주십시오." },
      { speaker = "유종", text = "자룡 장군의 맑은 말씀을 잊지 않고 평온을 지켜 내겠습니다." },
    },
  },
  [pair_key("장포", "마대")] = {
    title = "젊은 선봉의 열기와 침착한 노장의 든든한 호흡",
    lines = {
      { speaker = "장포", text = "마 장군, 내일 아침 출격에서는 제가 먼저 적진을 가르겠습니다!" },
      { speaker = "마대", text = "그 기세가 반갑구려. 뒤쪽의 빈틈은 내가 말없이 메워 주겠소." },
    },
  },
  [pair_key("조창", "허저")] = {
    title = "황수아의 호탕한 웃음과 근위 대장의 괴력 대결",
    lines = {
      { speaker = "조창", text = "중강, 오늘 훈련장에서는 힘겨루기로 누가 이기나 한 판 붙어 보자!" },
      { speaker = "허저", text = "하하! 공자의 팔힘이 제법 늘었으니 오늘은 봐주지 않겠소!" },
    },
  },
  [pair_key("고순", "허저")] = {
    title = "침묵의 함진영과 호치의 묵직한 성문 교대",
    lines = {
      { speaker = "허저", text = "말수는 적어도 네 부대만큼 믿음직한 대열은 드물더군." },
      { speaker = "고순", text = "서로 맡은 성문을 끝까지 지키는 것으로 족하오." },
    },
  },
  [pair_key("공손찬", "황충")] = {
    title = "북방 백마의 기상과 백발 명궁의 맑은 시선",
    lines = {
      { speaker = "공손찬", text = "활시위를 당기는 기세가 젊은 기병들보다 훨씬 매섭구려!" },
      { speaker = "황충", text = "백마가 달리는 들판 위에서 명궁의 화살도 빛을 발하는 법이지요." },
    },
  },
  [pair_key("관흥", "마대")] = {
    title = "젊은 촉장의 창끝과 노련한 부장의 든든한 호흡",
    lines = {
      { speaker = "관흥", text = "마 장군, 앞줄의 빈틈이 보이면 곧바로 파고들겠습니다." },
      { speaker = "마대", text = "좋소! 그 패기 뒤의 퇴로는 내가 묵묵히 지켜 두겠소." },
    },
  },
  [pair_key("도겸", "황충")] = {
    title = "서주 원로의 따뜻한 환대와 명장의 깊은 예의",
    lines = {
      { speaker = "도겸", text = "장군 같은 충직한 무인이 있어 고을 백성들도 마음을 놓습니다." },
      { speaker = "황충", text = "공조 공께서 곡창을 지켜 주시니 활을 당길 힘도 넘치는구려." },
    },
  },
  [pair_key("동윤", "마대")] = {
    title = "성도의 곧은 내정과 전선에서 돌아온 노장의 문답",
    lines = {
      { speaker = "동윤", text = "마 장군, 전선의 군량과 병력 보충에 빠진 곳은 없으셨습니까." },
      { speaker = "마대", text = "휴소 공이 후방을 반듯히 지켜 주셔서 걱정이 없었습니다." },
    },
  },
  [pair_key("마등", "황충")] = {
    title = "서량의 호쾌한 기개와 형주의 백발 명궁",
    lines = {
      { speaker = "마등", text = "한승 장군, 말 위에서 쏘는 그 활솜씨를 한 번 보고 싶었소!" },
      { speaker = "황충", text = "수성 장군의 서량 기병과 함께 달린다면 멋진 싸움이 되겠구려." },
    },
  },
  [pair_key("마속", "황충")] = {
    title = "병서를 펼친 젊은 참모와 실전 노장의 짧은 조언",
    lines = {
      { speaker = "마속", text = "고지를 먼저 차지하면 대군의 움직임도 손바닥 위에 놓입니다." },
      { speaker = "황충", text = "그 말은 맞소만, 물길과 보급로를 함께 살피는 게 먼저라네." },
    },
  },
  [pair_key("사마소", "허저")] = {
    title = "낙양 전각의 깊은 눈빛과 변치 않는 근위장의 의리",
    lines = {
      { speaker = "사마소", text = "중강 장군, 오래된 기둥이 있어야 새 집도 흔들리지 않는 법이오." },
      { speaker = "허저", text = "난 복잡한 일은 모르오. 맡은 문 앞만 묵묵히 지킬 뿐이지." },
    },
  },
  [pair_key("안량", "황충")] = {
    title = "하북의 날카로운 대도와 형주의 매서운 명궁",
    lines = {
      { speaker = "안량", text = "백발 노장이 감히 내 대도 앞에서 활을 겨누려 드느냐!" },
      { speaker = "황충", text = "허허! 시위 소리를 들으면 젊은 장수도 고개를 숙이게 될 거다!" },
    },
  },
  [pair_key("오의", "마대")] = {
    title = "북벌의 거친 산길을 지키는 두 촉장의 신의",
    lines = {
      { speaker = "오의", text = "자기의 맡은 길목만 단단히 막아도 전선 전체가 안정을 찾소." },
      { speaker = "마대", text = "자경 공의 차분한 지휘 덕분에 우리 부대도 흔들림이 없습니다." },
    },
  },
  [pair_key("왕윤", "황충")] = {
    title = "사직의 원로와 백발 명궁이 나눈 맑은 인사",
    lines = {
      { speaker = "왕윤", text = "장군의 꺾이지 않는 기개를 보니 한실의 숨결이 아직 살아 있소." },
      { speaker = "황충", text = "사도 공께서 지켜 주신 명분 덕분에 활시위가 더 단단해지옵니다." },
    },
  },
  [pair_key("유선", "마대")] = {
    title = "성도 전각에서 전선 장수에게 전한 따뜻한 치하",
    lines = {
      { speaker = "유선", text = "마 장군이 변방을 굳게 지켜 주셔서 성도의 밤도 편안합니다." },
      { speaker = "마대", text = "폐하의 뜻을 받들어 끝까지 촉한의 산문을 지키겠습니다." },
    },
  },
  [pair_key("유언", "마대")] = {
    title = "서쪽 관문을 살피던 태수와 젊은 기병의 예우",
    lines = {
      { speaker = "유언", text = "서북에서 내려오는 바람이 거세니 관문 경계를 각별히 살펴 주시오." },
      { speaker = "마대", text = "태수 공의 당부를 잊지 않고 길목마다 초병을 세워 두겠습니다." },
    },
  },
  [pair_key("유장", "마대")] = {
    title = "파촉의 평온한 들판을 바라보며 나눈 짧은 대화",
    lines = {
      { speaker = "유장", text = "백성들이 안심하고 곡식을 거두는 해가 가장 귀한 해라네." },
      { speaker = "마대", text = "그 평온이 깨지지 않도록 전선의 방패가 되어 드리겠습니다." },
    },
  },
  [pair_key("육항", "황개")] = {
    title = "강동의 두 세대가 장강 위에서 나눈 수군의 신념",
    lines = {
      { speaker = "황개", text = "강물 위에서 두려움을 모르는 자가 결국 마지막 승자다!" },
      { speaker = "육항", text = "노장군께서 열어 두신 붉은 강물의 기개를 잊지 않겠습니다." },
    },
  },
  [pair_key("이각", "허저")] = {
    title = "서량의 거친 힘과 호치의 묵직한 어깨가 스친 순간",
    lines = {
      { speaker = "이각", text = "소문으로 듣던 대로 덩치가 산만하구나. 힘으로 한번 부딪쳐 볼까!" },
      { speaker = "허저", text = "주공을 건드리려는 놈이면 누구든 이 주먹으로 날려 버리겠다!" },
    },
  },
  [pair_key("이엄", "마대")] = {
    title = "영안성 길목에서 보급과 경계를 점검한 두 장수",
    lines = {
      { speaker = "이엄", text = "마 장군, 서쪽 산길로 들어오는 수송로의 안전은 이상 없으시오?" },
      { speaker = "마대", text = "정방 공께서 일정을 반듯히 챙겨 주신 덕분에 문제없었습니다." },
    },
  },
  [pair_key("장수", "허저")] = {
    title = "완성의 명창과 근위 대장의 우직한 비무 약속",
    lines = {
      { speaker = "장수", text = "중강, 전장에서 마주치기보다 훈련장에서 창을 섞는 게 낫구려." },
      { speaker = "허저", text = "하하! 좋아, 언제든 덤벼 봐. 기운차게 받아 줄 테니!" },
    },
  },
  [pair_key("전풍", "황충")] = {
    title = "기주의 곧은 책사와 백발 명장이 나눈 짧은 공감",
    lines = {
      { speaker = "전풍", text = "장군처럼 곧은 무인이 곁에 있어야 간언하는 붓도 힘을 얻지요." },
      { speaker = "황충", text = "옳은 말을 삼키지 않는 선생이야말로 진정한 충신이오." },
    },
  },
  [pair_key("진궁", "허저")] = {
    title = "꺾이지 않는 참모의 눈빛과 묵묵한 무인의 경계",
    lines = {
      { speaker = "진궁", text = "중강, 칼은 주인을 가리되 충심은 결코 흔들리지 않는 법이네." },
      { speaker = "허저", text = "알아듣기 어려운 말은 제쳐 두고, 난 내 주공만 끝까지 지킬 뿐이오." },
    },
  },
  [pair_key("장제", "황충")] = {
    title = "서량의 거친 발굽과 백발 명궁의 팽팽한 시위",
    lines = {
      { speaker = "장제", text = "기동력이 살아 있는 기병 앞에서는 어떤 궁수도 오래 못 버티지." },
      { speaker = "황충", text = "시위가 먼저 울리면 그 기병이 닿기도 전에 승부가 갈리는 법이라네." },
    },
  },
  [pair_key("장포", "장료")] = {
    title = "촉의 젊은 선봉과 위나라 명장이 마주한 예우",
    lines = {
      { speaker = "장포", text = "합비의 명성이 높다 하나, 오늘 이 창끝을 피하긴 쉽지 않을 것이오!" },
      { speaker = "장료", text = "장익덕 장군의 기백이 아들에게 그대로 이어졌구나. 기대하겠소." },
    },
  },
  [pair_key("주창", "허저")] = {
    title = "천하에 이름난 두 괴력 무인의 유쾌한 팔씨름",
    lines = {
      { speaker = "주창", text = "어이 중강! 주군들 잠깐 쉬실 때 힘겨루기 한 판 해 보지 않겠소?" },
      { speaker = "허저", text = "하하! 좋아! 지는 놈이 오늘 밤 술값을 내는 거다!" },
    },
  },
  [pair_key("채옹", "황충")] = {
    title = "묵직한 서책과 맑은 활시위가 나눈 세월의 공명",
    lines = {
      { speaker = "채옹", text = "글과 무예가 함께 빛나야 나라의 기품이 오래 이어지는 법이오." },
      { speaker = "황충", text = "선생께서 지켜 내신 글줄 덕분에 우리 무인들도 도리를 잊지 않지요." },
    },
  },
  [pair_key("초선", "황충")] = {
    title = "전란의 노을 아래 두 사람이 나눈 정중한 안부",
    lines = {
      { speaker = "초선", text = "노장군께서 성루를 지켜 주시니 오늘 밤 성안의 달빛도 고요합니다." },
      { speaker = "황충", text = "험한 세월에도 맑은 품격을 지키시니 부디 몸 건강하시구려." },
    },
  },
  [pair_key("하후패", "황충")] = {
    title = "서북에서 넘어온 장수와 촉의 노장이 나눈 기개",
    lines = {
      { speaker = "하후패", text = "한승 장군의 백발과 활솜씨는 북쪽 진영에서도 전설처럼 전해집니다." },
      { speaker = "황충", text = "허허, 자네처럼 곧은 젊은 장수가 오니 내 마음도 한결 든든하군!" },
    },
  },
  [pair_key("한당", "능통")] = {
    title = "강동의 원로 수군과 날렵한 젊은 장수의 호흡",
    lines = {
      { speaker = "한당", text = "공적, 파도가 거칠수록 노 젓는 박자와 대열 간격을 놓치지 말게." },
      { speaker = "능통", text = "의공 장군의 노련한 눈길 덕분에 오늘도 배가 거뜬히 나아갑니다!" },
    },
  },
  [pair_key("한복", "황충")] = {
    title = "기주의 옛 창고를 떠올리며 나눈 노장의 위로",
    lines = {
      { speaker = "한복", text = "한승 장군 같은 든든한 무인이 곁에 있었다면 기주도 오래 버텼겠지요." },
      { speaker = "황충", text = "지난 일에 얽매이기보다 지금 지켜야 할 성문부터 함께 살핍시다." },
    },
  },
  [pair_key("한수", "허저")] = {
    title = "서량의 의심 많은 눈과 호치의 거침없는 외침",
    lines = {
      { speaker = "한수", text = "중강, 전장의 싸움보다 말 한마디로 판을 흔드는 게 더 무섭지 않소." },
      { speaker = "허저", text = "잔머리는 머리만 아프니, 난 그저 주공 앞을 막는 칼이 될 뿐이오!" },
    },
  },
  [pair_key("황조", "황개")] = {
    title = "장강 위에서 마주 선 두 노장의 거침없는 설전",
    lines = {
      { speaker = "황조", text = "공복, 아무리 강동 수군이 날뛰어도 강하의 물길은 내 땅이다!" },
      { speaker = "황개", text = "허풍은 그만두게! 곧 불꽃과 물결이 누가 주인인지 알려 줄 걸세!" },
    },
  },
  [pair_key("간옹", "마대")] = {
    title = "진영의 웃음소리와 묵직한 보초의 반가운 인사",
    lines = {
      { speaker = "간옹", text = "마 장군, 그리 어깨에 힘만 주면 활시위가 먼저 지치지 않겠소." },
      { speaker = "마대", text = "헌화 공이 들르시면 어두운 초소에도 햇볕이 드는 것 같습니다." },
    },
  },
  [pair_key("감택", "능통")] = {
    title = "차분한 별자리와 거친 물결이 나눈 강동의 호흡",
    lines = {
      { speaker = "감택", text = "공적, 파도가 잔잔할 때일수록 돛과 노의 이음새를 살펴 두어야 하오." },
      { speaker = "능통", text = "덕윤 공의 꼼꼼한 당부 덕분에 출항 길에 흔들림이 없습니다." },
    },
  },
  [pair_key("공융", "황충")] = {
    title = "북해의 맑은 학풍과 백발 명궁의 정중한 예우",
    lines = {
      { speaker = "공융", text = "선비의 붓끝이 지키지 못한 도리를 장군의 활시위가 지켜 주는구려." },
      { speaker = "황충", text = "문거 공의 곧은 풍모 앞에서 무인으로서 옷깃을 여미게 됩니다." },
    },
  },
  [pair_key("곽사", "허저")] = {
    title = "두 괴력 사내가 성문 앞에서 주고받은 거친 눈빛",
    lines = {
      { speaker = "곽사", text = "중강, 네 팔힘으로 정말 내 칼을 막아 낼 수 있겠느냐!" },
      { speaker = "허저", text = "주공을 건드리면 누구든 내 주먹 맛부터 보게 될 거다!" },
    },
  },
  [pair_key("마량", "마대")] = {
    title = "백미의 고른 붓과 촉장 마대의 조용한 대화",
    lines = {
      { speaker = "마량", text = "마 장군, 험한 산길을 오갈 때 병사들의 발부터 살펴 주십시오." },
      { speaker = "마대", text = "계상 공의 세심한 걱정 덕분에 우리 부대가 오래 버티는 법이지요." },
    },
  },
  [pair_key("맹획", "허저")] = {
    title = "남중의 대왕과 호치 대장의 호쾌한 힘겨루기",
    lines = {
      { speaker = "맹획", text = "하하! 중원에 너처럼 산만하게 힘센 사내가 있을 줄이야!" },
      { speaker = "허저", text = "네놈 뱃심도 꽤 대단하구나! 술 한 사발씩 마시고 씨름이나 하자!" },
    },
  },
  [pair_key("문추", "황충")] = {
    title = "하북의 젊은 창과 형주의 노장이 겨눈 팽팽한 기세",
    lines = {
      { speaker = "문추", text = "백발을 휘날리며 내 앞에 서다니, 배짱 하나는 인정해 주마!" },
      { speaker = "황충", text = "허허! 시위가 울린 뒤에도 큰소리칠 수 있는지 두고 보자꾸나!" },
    },
  },
  [pair_key("사마소", "장료")] = {
    title = "낙양의 계산된 눈빛과 합비 명장의 묵직한 답례",
    lines = {
      { speaker = "사마소", text = "문원 장군의 기강과 담력은 위나라 전군의 귀감이라네." },
      { speaker = "장료", text = "저는 그저 맡은 성문과 주군의 명령을 지킬 따름이지요." },
    },
  },
  [pair_key("사섭", "황개")] = {
    title = "남방 바닷길의 태수와 적벽 노장이 나눈 건배",
    lines = {
      { speaker = "사섭", text = "공복 장군의 붉은 기개가 남쪽 바다에까지 널리 퍼져 있소." },
      { speaker = "황개", text = "위언 공께서 교주의 물길을 지켜 주셔서 우리 배도 든든하구려!" },
    },
  },
  [pair_key("서서", "황충")] = {
    title = "고요한 지략과 맑은 활시위가 맞춘 진영의 숨결",
    lines = {
      { speaker = "서서", text = "한승 장군, 바람이 바뀌는 시각에 맞추어 시위를 당겨 주십시오." },
      { speaker = "황충", text = "원직의 눈이 먼저 길을 열어 주니 내 화살도 헛되지 않겠구려." },
    },
  },
  [pair_key("안량", "장수")] = {
    title = "하북의 대도와 완성의 명창이 스친 기세",
    lines = {
      { speaker = "안량", text = "북지창왕이라 불린다니, 내 앞에서 얼마나 버티는지 보자꾸나!" },
      { speaker = "장수", text = "기세만 앞서면 틈이 생기는 법이니 창끝부터 조심하시구려." },
    },
  },
  [pair_key("양수", "마대")] = {
    title = "총명한 문사의 질문과 촉장의 담백한 답",
    lines = {
      { speaker = "양수", text = "마 장군, 험한 산길에서도 늘 같은 걸음을 유지하는 비결이 있소?" },
      { speaker = "마대", text = "앞만 보기보다 뒤따르는 병사의 발걸음을 살피면 되는 법이지요." },
    },
  },
  [pair_key("오의", "허저")] = {
    title = "묵직한 노장과 근위 대장이 성루에서 나눈 예의",
    lines = {
      { speaker = "오의", text = "중강 장군의 두 어깨가 버티니 본진의 문도 끄떡없겠군요." },
      { speaker = "허저", text = "하하! 자경 공처럼 차분한 장수가 뒤를 봐 주면 더 든든하지!" },
    },
  },
  [pair_key("왕랑", "황개")] = {
    title = "회계의 원로 학사와 강동 노장의 엇갈린 기풍",
    lines = {
      { speaker = "왕랑", text = "공복, 강물 위의 불길은 멋지지만 백성의 집까지 태워선 아니 되오." },
      { speaker = "황개", text = "걱정 말게. 내 불꽃은 적의 배만 태우고 강동 백성은 지켜 낼 걸세!" },
    },
  },
  [pair_key("원술", "황충")] = {
    title = "수춘의 화려한 깃발 앞에서 선 노장의 곧은 눈빛",
    lines = {
      { speaker = "원술", text = "백발 노장이 내 휘하에 서면 황금과 비단을 아끼지 않겠노라!" },
      { speaker = "황충", text = "내 활은 금붙이가 아니라 백성을 지키는 명분을 따라 당기는 것이오." },
    },
  },
  [pair_key("유기", "황충")] = {
    title = "강하를 지키는 젊은 공자와 백발 명장의 신의",
    lines = {
      { speaker = "유기", text = "한승 장군께서 성벽에 오르시면 수비병들도 절로 힘을 냅니다." },
      { speaker = "황충", text = "공자께서 민심을 어루만져 주시니 활시위도 더욱 맑게 울리지요." },
    },
  },
  [pair_key("유종", "황충")] = {
    title = "형주의 어린 군주에게 전한 노장의 따뜻한 위로",
    lines = {
      { speaker = "유종", text = "전란의 소리가 커질수록 성안의 공기도 무거워지는 듯합니다." },
      { speaker = "황충", text = "공자께서 침착하시면 백성들도 흔들리지 않고 오늘을 버틸 겁니다." },
    },
  },
  [pair_key("장각", "허저")] = {
    title = "누런 하늘의 외침과 호치의 서늘한 경계",
    lines = {
      { speaker = "장각", text = "세상의 근심이 모인 곳에서 새 바람이 이는 걸 어찌 막겠느냐." },
      { speaker = "허저", text = "어지러운 말로 백성 현혹할 생각 말고 당장 물러나거라!" },
    },
  },
  [pair_key("장굉", "황충")] = {
    title = "강동의 문장과 형주의 활시위가 나눈 공경",
    lines = {
      { speaker = "장굉", text = "장군의 맑은 충정이 있기에 무인의 이름도 오래 빛나는 법이지요." },
      { speaker = "황충", text = "자강 공께서 세우신 법도 덕분에 난세에도 질서가 살아 있소." },
    },
  },
  [pair_key("장익", "허저")] = {
    title = "신중한 촉장과 우직한 호위장이 나눈 짧은 문답",
    lines = {
      { speaker = "장익", text = "승부보다 백성과 장병을 온전히 데려오는 게 더 어려운 법이오." },
      { speaker = "허저", text = "그 말은 참 맞군. 나도 주공이 다치지 않게 지키는 게 제일이지!" },
    },
  },
  [pair_key("장임", "허저")] = {
    title = "굳은 절개의 명장과 호치의 정중한 경의",
    lines = {
      { speaker = "장임", text = "두 주인을 섬기지 않는 게 무인이 지켜야 할 마지막 기둥이오." },
      { speaker = "허저", text = "그래! 나도 주공 말고 다른 사람은 섬길 생각이 추호도 없다!" },
    },
  },
  [pair_key("정욱", "황충")] = {
    title = "서늘한 원로 책사와 백발 명궁의 묵직한 호흡",
    lines = {
      { speaker = "정욱", text = "세월을 이긴 활시위가 전선에서 천 군사 못지않은 위엄을 보이는구먼." },
      { speaker = "황충", text = "선생의 차분한 셈법 덕분에 내 화살도 갈 길을 잃지 않지요." },
    },
  },
  [pair_key("제갈각", "황개")] = {
    title = "강동의 젊은 도독과 적벽 노장의 불꽃 같은 문답",
    lines = {
      { speaker = "황개", text = "재주가 밝을수록 노장의 투박한 경계도 귀담아들어야 한다네!" },
      { speaker = "제갈각", text = "선배님의 뜻을 새겨 강동의 깃발을 한층 높이 들어 올리겠습니다." },
    },
  },
  [pair_key("종요", "황충")] = {
    title = "정갈한 붓끝과 맑은 활시위가 나눈 노장의 예우",
    lines = {
      { speaker = "종요", text = "고운 획 하나와 곧은 화살 하나가 결국 같은 법도를 향한다네." },
      { speaker = "황충", text = "원상 공의 깊은 학식 앞에서 무인도 마음을 바로잡게 됩니다." },
    },
  },
  [pair_key("하후연", "마대")] = {
    title = "번개 같은 기병과 침착한 매복이 스친 산길",
    lines = {
      { speaker = "하후연", text = "빠른 발걸음만이 전장의 주인을 가르는 법이다!" },
      { speaker = "마대", text = "속도가 앞설 때일수록 샛길과 퇴로부터 살피시는 게 좋을 것이오." },
    },
  },
  [pair_key("화타", "마대")] = {
    title = "거친 행군 뒤 장병의 맥을 짚은 신의의 손길",
    lines = {
      { speaker = "화타", text = "마 장군, 젊은 병사들보다 장군 자신의 어깨부터 쉬어 가셔야 하오." },
      { speaker = "마대", text = "원화 선생의 따뜻한 배려 덕분에 진영 전체가 기운을 차립니다." },
    },
  },
  [pair_key("화흠", "황충")] = {
    title = "조용한 법도의 문신과 백발 명장의 단정한 인사",
    lines = {
      { speaker = "화흠", text = "장군의 맑은 명성 덕분에 전선 뒤의 백성들도 안심하고 삽니다." },
      { speaker = "황충", text = "자어 공께서 고을의 질서를 지켜 주신 덕분이지요." },
    },
  },
  [pair_key("가규", "황충")] = {
    title = "수로의 양곡과 성루의 활시위가 맞춘 호흡",
    lines = {
      { speaker = "가규", text = "화살과 군량을 제때 올려 두었으니 마음 놓고 전선을 지켜 주시오." },
      { speaker = "황충", text = "양도 공의 실무 덕분에 이 늙은이도 힘이 넘치는구려!" },
    },
  },
  [pair_key("공손찬", "마대")] = {
    title = "북방 백마의 기세와 서량 기병의 담백한 조우",
    lines = {
      { speaker = "공손찬", text = "서량 사내들의 말 다루는 솜씨가 듣던 대로 날렵하구려!" },
      { speaker = "마대", text = "북방 들판을 가리던 백마의 기상 역시 소문대로 웅장합니다." },
    },
  },
  [pair_key("관평", "마대")] = {
    title = "묵직한 형주의 장수와 침착한 촉장의 전선 교대",
    lines = {
      { speaker = "관평", text = "마 장군께서 길목을 지켜 주시니 형주의 밤도 한결 고요합니다." },
      { speaker = "마대", text = "장군의 반듯한 기강 덕분에 교대하는 병사들도 흐트러짐이 없소." },
    },
  },
  [pair_key("노식", "마대")] = {
    title = "한실의 맑은 스승과 서량 출신 촉장의 예우",
    lines = {
      { speaker = "마대", text = "노 선생의 곧은 가르침 덕분에 우리 장병들도 명분을 잊지 않습니다." },
      { speaker = "노식", text = "자네처럼 묵묵히 제 자리를 지키는 무인이 나라의 기둥이라네." },
    },
  },
  [pair_key("도겸", "허저")] = {
    title = "서주 원로의 따뜻한 환대와 호치의 든든한 답례",
    lines = {
      { speaker = "도겸", text = "험한 길을 지켜 온 장군의 노고에 따뜻한 술과 곡식을 내어 드리지요." },
      { speaker = "허저", text = "하하! 어른께서 이리 챙겨 주시니 성문도 두 배로 단단히 막아 드리리다!" },
    },
  },
  [pair_key("마등", "허저")] = {
    title = "서량의 호쾌한 기개와 근위 대장의 힘찬 악수",
    lines = {
      { speaker = "마등", text = "중강 장군, 묵직한 그 두 어깨가 천하의 제후들도 부럽게 하는구려!" },
      { speaker = "허저", text = "서량 사내들의 뱃심도 만만치 않지! 오늘 밤 기분 좋게 한 잔 하세!" },
    },
  },
  [pair_key("문추", "마대")] = {
    title = "하북의 거친 선봉과 촉장의 침착한 시선 교차",
    lines = {
      { speaker = "문추", text = "뒤를 살피기만 해서야 언제 적진을 뚫겠느냐!" },
      { speaker = "마대", text = "앞줄의 열기가 뜨거울수록 뒤쪽의 쐐기가 승부를 완성하는 법이지요." },
    },
  },
  [pair_key("미축", "마대")] = {
    title = "보급 수레를 맞이한 전선 장수와 재상의 인사",
    lines = {
      { speaker = "미축", text = "마 장군, 서쪽 산길로 올라가는 군량 수레가 무사히 닿았습니까." },
      { speaker = "마대", text = "자중 공께서 꼼꼼히 챙겨 주신 덕분에 병사들이 기운을 차렸습니다." },
    },
  },
  [pair_key("반장", "마대")] = {
    title = "강동의 추격장과 촉의 부장이 나눈 담백한 평",
    lines = {
      { speaker = "반장", text = "강물 위에서 적의 꼬리를 물 때는 한순간의 망설임도 금물이오." },
      { speaker = "마대", text = "산악에서도 마찬가지입니다. 다만 돌아갈 길은 늘 비워 두어야 하지요." },
    },
  },
  [pair_key("방덕", "황충")] = {
    title = "결연한 백마의 창과 백발 명궁의 팽팽한 기세",
    lines = {
      { speaker = "방덕", text = "한승 장군의 화살은 소문대로 산을 가르는 기세로군요." },
      { speaker = "황충", text = "영명 장군의 굽히지 않는 창끝 역시 천하에 둘도 없는 기백이라네!" },
    },
  },
  [pair_key("사섭", "마대")] = {
    title = "남방 바닷길의 원로와 전선 장수가 나눈 덕담",
    lines = {
      { speaker = "사섭", text = "먼 변방까지 지켜 주는 장수 덕분에 교주의 상단도 평온하오." },
      { speaker = "마대", text = "위언 공께서 남쪽 물길을 밝혀 주시니 아군도 한결 든든합니다." },
    },
  },
  [pair_key("순유", "마대")] = {
    title = "말수 적은 책사와 침착한 촉장의 짧은 호흡",
    lines = {
      { speaker = "순유", text = "큰 소리로 공을 다투지 않는 장수야말로 기책을 맡길 만하지요." },
      { speaker = "마대", text = "공달 공의 조용한 안목이 전선의 빈틈을 미리 채워 주는구려." },
    },
  },
  [pair_key("악진", "황충")] = {
    title = "선봉의 불굴과 백발의 명궁이 마주한 존경",
    lines = {
      { speaker = "악진", text = "나이를 잊고 가장 먼저 성루에 오르는 그 기개, 참으로 존경스럽소!" },
      { speaker = "황충", text = "문겸 장군 역시 키는 작아도 담력은 산맥보다 크구려!" },
    },
  },
  [pair_key("장제", "마대")] = {
    title = "서량의 거친 발걸음과 침착한 촉장의 전선 문답",
    lines = {
      { speaker = "장제", text = "마 장군, 험한 산길에선 말발굽 소리부터 줄여야 하는 법이지." },
      { speaker = "마대", text = "그 경험은 우리 기병들도 늘 새겨 두고 있는 말이지요." },
    },
  },
  [pair_key("전풍", "마대")] = {
    title = "곧은 간언의 책사와 말수 적은 무인의 공감",
    lines = {
      { speaker = "전풍", text = "전선에서 묵묵히 책임을 다하는 장수가 있어야 붓도 부끄럽지 않소." },
      { speaker = "마대", text = "선생처럼 옳은 말을 삼키지 않는 충신이 계시니 진영이 삽니다." },
    },
  },
  [pair_key("조식", "마대")] = {
    title = "맑은 시인의 물음과 변방 장수의 담백한 답",
    lines = {
      { speaker = "조식", text = "마 장군, 긴 밤을 지키는 초소에서는 어떤 생각을 품으시오?" },
      { speaker = "마대", text = "그저 내일 아침 백성들이 무사히 일어나길 바랄 뿐입니다." },
    },
  },
  [pair_key("조창", "황충")] = {
    title = "황수아의 호탕한 기세와 백발 명궁의 맑은 웃음",
    lines = {
      { speaker = "조창", text = "한승 장군! 북방의 매서운 활솜씨와 한번 겨루어 보고 싶구려!" },
      { speaker = "황충", text = "허허! 공자의 기개가 산을 넘는 듯하니 훈련장이 뜨겁겠구나!" },
    },
  },
  [pair_key("조홍", "황충")] = {
    title = "주군을 지켜 낸 노장과 명궁이 나눈 든든한 예우",
    lines = {
      { speaker = "조홍", text = "말을 내어 주던 그날처럼, 장군도 끝까지 아군을 지켜 주시는군." },
      { speaker = "황충", text = "자렴 장군의 의리야말로 천하 무인들이 우러를 귀감이지요." },
    },
  },
  [pair_key("채모", "황충")] = {
    title = "형주 수채의 주인과 백발 명궁이 맞춘 강변 경계",
    lines = {
      { speaker = "채모", text = "강 안개가 짙을 때는 물결 소리보다 화살의 방향이 먼저이지요." },
      { speaker = "황충", text = "덕규 공이 배를 잡아 주시면 성루 위에서 내 화살이 길을 열겠소." },
    },
  },
  [pair_key("채옹", "마대")] = {
    title = "귀한 죽간을 지키는 원로와 묵직한 호위의 밤",
    lines = {
      { speaker = "채옹", text = "전란 속에서 이 서책들을 지켜 준 장군께 깊이 감사하오." },
      { speaker = "마대", text = "선생의 글이 살아 있어야 다음 세대도 길을 잃지 않는 법이지요." },
    },
  },
  [pair_key("축융", "허저")] = {
    title = "남중의 불꽃 전사와 호치 대장의 호쾌한 비무",
    lines = {
      { speaker = "축융", text = "하하! 내 비도를 보고도 눈 하나 깜짝 안 하는 덩치가 있었구나!" },
      { speaker = "허저", text = "네놈 손놀림도 꽤 매섭다! 이따가 고기 한 점 뜯으며 얘기하자!" },
    },
  },
  [pair_key("황보숭", "황충")] = {
    title = "한실의 두 노장이 나눈 변치 않는 기강과 명예",
    lines = {
      { speaker = "황보숭", text = "세월이 흘러도 군율과 충심이 살아 있는 자가 진짜 명장이라네." },
      { speaker = "황충", text = "의진 장군의 곧은 발자취를 따를 수 있어 무인으로서 영광이오." },
    },
  },
  [pair_key("고순", "마대")] = {
    title = "말없는 두 정예 장수가 성문 앞에서 나눈 호흡",
    lines = {
      { speaker = "고순", text = "야간 교대 때는 횃불 하나도 어긋나선 아니 되는 법이오." },
      { speaker = "마대", text = "알고 있소. 장군과 나란히 성루를 지키는 밤이 제일 든든하군." },
    },
  },
  [pair_key("공손찬", "허저")] = {
    title = "북방 백마의 기세와 호치 대장의 호쾌한 조우",
    lines = {
      { speaker = "공손찬", text = "들판 끝까지 울리는 그 호령 소리, 참으로 시원하구나!" },
      { speaker = "허저", text = "하하! 백마 기병과 나란히 달리면 적들도 기가 꺾이겠군!" },
    },
  },
  [pair_key("곽사", "황충")] = {
    title = "거친 서량의 칼날과 백발 명궁의 팽팽한 시선",
    lines = {
      { speaker = "곽사", text = "노장군, 활시위를 그리 당기다가는 팔이 먼저 시큰거리겠소." },
      { speaker = "황충", text = "허허! 걱정 말고 네 창끝이나 단단히 쥐고 있거라!" },
    },
  },
  [pair_key("관평", "허저")] = {
    title = "형주의 묵직한 창과 위나라 근위의 든든한 만남",
    lines = {
      { speaker = "관평", text = "주군을 지키는 마음은 어느 진영이든 똑같이 무거운 법이지요." },
      { speaker = "허저", text = "맞는 말이다! 자네처럼 우직한 장수는 언제 봐도 반갑군." },
    },
  },
  [pair_key("관흥", "허저")] = {
    title = "젊은 선봉의 열기와 괴력 호위장의 유쾌한 비무",
    lines = {
      { speaker = "관흥", text = "중강 장군, 오늘 훈련장에서 한 합 겨루어 가르침을 받고 싶소!" },
      { speaker = "허저", text = "좋아! 패기가 살아 있으니 제대로 받아 쳐 주마!" },
    },
  },
  [pair_key("괴량", "마대")] = {
    title = "형주의 깊은 안목과 서량 출신 촉장의 차분한 대화",
    lines = {
      { speaker = "괴량", text = "이 땅의 호족과 백성을 하나로 묶는 것이 오래가는 승리의 길이지요." },
      { speaker = "마대", text = "자유 공의 조언을 새겨 전선 뒤의 민심도 함께 돌보겠습니다." },
    },
  },
  [pair_key("괴월", "마대")] = {
    title = "양양의 옛 참모와 전선 장수가 나눈 짧은 문답",
    lines = {
      { speaker = "괴월", text = "힘보다 먼저 물산과 민심의 흐름을 살펴야 후방이 삽니다." },
      { speaker = "마대", text = "이도 공의 꼼꼼한 안목 덕분에 진영의 양곡도 넉넉하구려." },
    },
  },
  [pair_key("동윤", "허저")] = {
    title = "성도의 곧은 문신과 우직한 호위장이 나눈 경의",
    lines = {
      { speaker = "동윤", text = "규율을 묵묵히 지키는 무인이 있어야 조정의 법도도 삽니다." },
      { speaker = "허저", text = "하하! 복잡한 말은 어렵지만 주공 말씀 지키는 건 자신 있지!" },
    },
  },
  [pair_key("마속", "허저")] = {
    title = "병서를 쥔 젊은 책사와 실전 호위장의 대비",
    lines = {
      { speaker = "마속", text = "고지를 먼저 차지하는 자가 전장의 판세를 쥐는 법이지요." },
      { speaker = "허저", text = "산 위든 들판이든 주공 앞을 지키는 내 발걸음이 제일 빠르다!" },
    },
  },
  [pair_key("반장", "허저")] = {
    title = "거친 두 맹장이 성문 앞에서 주고받은 투지",
    lines = {
      { speaker = "반장", text = "힘쓰는 솜씨가 대단하다니, 언제든 한 판 겨루어 보고 싶군!" },
      { speaker = "허저", text = "하하! 덤벼 봐, 누구 어깨가 더 단단한지 바로 가려 보지!" },
    },
  },
  [pair_key("사마소", "황충")] = {
    title = "낙양의 계산된 시선과 백발 명궁의 맑은 답례",
    lines = {
      { speaker = "사마소", text = "세월을 이긴 활솜씨야말로 전장에서 가장 귀한 귀감이라네." },
      { speaker = "황충", text = "무인은 세월보다 변치 않는 충절로 활을 당기는 법이지요." },
    },
  },
  [pair_key("이엄", "허저")] = {
    title = "백제성의 수송 창고와 근위 대장의 든든한 점검",
    lines = {
      { speaker = "이엄", text = "전선의 칼날을 세우려면 창고 문 앞을 지키는 무인도 굳세야 하지요." },
      { speaker = "허저", text = "하하! 내가 문 앞에 버티고 서면 쥐새끼 한 마리도 못 들어온다!" },
    },
  },
  [pair_key("장각", "마대")] = {
    title = "노란 깃발의 외침과 차분한 기병의 마주 선 시선",
    lines = {
      { speaker = "장각", text = "백성의 배고픔이 깊어질수록 바람은 거세게 불기 마련이니라." },
      { speaker = "마대", text = "그래도 불길이 백성의 집까지 태워서는 아니 되는 법이오." },
    },
  },
  [pair_key("장포", "허저")] = {
    title = "촉의 젊은 맹장과 호치 대장의 호탕한 힘겨루기",
    lines = {
      { speaker = "장포", text = "중강 장군! 오늘 훈련장에서 누가 더 센지 제대로 붙어 보자!" },
      { speaker = "허저", text = "하하! 장익덕의 아들답게 배짱이 아주 두둑하구나! 덤벼라!" },
    },
  },
  [pair_key("진궁", "마대")] = {
    title = "꺾이지 않는 참모와 묵묵한 촉장이 나눈 조용한 예의",
    lines = {
      { speaker = "진궁", text = "자네처럼 공을 내세우지 않고 맡은 길을 걷는 장수가 귀하네." },
      { speaker = "마대", text = "공대 공의 곧은 뜻이야말로 우리 무인들이 본받을 등불이지요." },
    },
  },
  [pair_key("초선", "마대")] = {
    title = "고요한 성루 아래 두 사람이 나눈 짧은 안부",
    lines = {
      { speaker = "초선", text = "밤바람이 차가운데 성문을 지켜 주셔서 마음이 놓입니다." },
      { speaker = "마대", text = "어지러운 때일수록 안쪽의 평온을 지키는 게 먼저이지요." },
    },
  },
  [pair_key("하후패", "허저")] = {
    title = "서북 전선의 두 장수가 옛 기억을 되새긴 밤",
    lines = {
      { speaker = "하후패", text = "중강 장군, 오래전 본진 훈련장에서 함께 땀 흘리던 날이 기억나오." },
      { speaker = "허저", text = "하하! 어디에 서 있든 사내의 의리와 맷집은 변하지 않는 법이지!" },
    },
  },
  [pair_key("한당", "마대")] = {
    title = "강동의 노련한 수군과 서량 출신 기병의 공감",
    lines = {
      { speaker = "한당", text = "물 위의 노와 땅 위의 말굽이 결국 같은 박자를 맞추는 법이지." },
      { speaker = "마대", text = "의공 장군의 오랜 연륜 덕분에 많은 것을 배우고 갑니다." },
    },
  },
  [pair_key("한복", "마대")] = {
    title = "기주의 옛 창고를 떠올리며 나눈 후방의 당부",
    lines = {
      { speaker = "한복", text = "전선의 창끝만큼이나 곳간을 지키는 평온이 소중한 법이오." },
      { speaker = "마대", text = "문절 공의 걱정대로 보급로의 경계를 한층 더 챙기겠습니다." },
    },
  },
  [pair_key("한수", "마대")] = {
    title = "서량의 거친 바람 속에서 마주 선 두 기병",
    lines = {
      { speaker = "한수", text = "서량의 산길은 변덕이 심하니 한시도 긴장을 풀지 말게." },
      { speaker = "마대", text = "잘 알고 있소. 야간 척후를 늘려 빈틈을 막아 두겠습니다." },
    },
  },
  [pair_key("황조", "마대")] = {
    title = "강하 수채의 노장과 촉의 부장이 나눈 담백한 평",
    lines = {
      { speaker = "황조", text = "강바람을 견뎌 본 장수만이 수채의 진정한 무게를 아는 법이다." },
      { speaker = "마대", text = "산악이든 강변이든 맡은 성문을 지키는 뜻은 같지 않겠소." },
    },
  },
  [pair_key("손건", "황개")] = {
    title = "사신의 정중한 예의와 적벽 노장의 호탕한 인사",
    lines = {
      { speaker = "손건", text = "노장군께서 지켜 주신 강물 위를 무사히 건너왔습니다." },
      { speaker = "황개", text = "하하! 공우 공 같은 신의의 사신이라면 언제든 반갑게 맞이하지!" },
    },
  },
  [pair_key("원술", "마대")] = {
    title = "수춘의 화려한 깃발과 담백한 무인의 냉정한 시선",
    lines = {
      { speaker = "원술", text = "내 휘하에 서면 비단 갑옷과 천 리 준마를 아끼지 않겠노라!" },
      { speaker = "마대", text = "무인은 화려한 상보다 백성이 안심하는 전선을 따르는 법이지요." },
    },
  },
  [pair_key("유선", "황충")] = {
    title = "성도의 어린 황제에게 올린 백발 명궁의 안부",
    lines = {
      { speaker = "유선", text = "한승 장군께서 여전히 강건하시다니 조정도 마음이 든든합니다." },
      { speaker = "황충", text = "폐하의 온화한 뜻이 있기에 이 늙은이도 활시위를 놓지 못합니다." },
    },
  },
  [pair_key("유언", "황개")] = {
    title = "익주의 원로 태수와 강동 노장이 나눈 세월의 공감",
    lines = {
      { speaker = "유언", text = "중원의 바람이 거셀수록 오랜 연륜을 지닌 장수가 귀하지요." },
      { speaker = "황개", text = "백발이 되어도 맡은 땅을 지키는 기개만큼은 꺾이지 않는 법이라네." },
    },
  },
  [pair_key("유장", "황충")] = {
    title = "파촉의 평온한 들판과 노장의 든든한 답례",
    lines = {
      { speaker = "유장", text = "장군께서 서쪽 관문을 지켜 주시니 백성들도 마음 놓고 농사짓습니다." },
      { speaker = "황충", text = "계옥 공께서 민심을 어루만져 주시니 활을 당길 힘도 넘치오." },
    },
  },
  [pair_key("유종", "마대")] = {
    title = "형주의 어린 군주와 촉장이 나눈 조용한 위로",
    lines = {
      { speaker = "유종", text = "먼 길 오가는 장병들이 지치지 않기를 늘 마음으로 빕니다." },
      { speaker = "마대", text = "공자께서 침착히 안을 지켜 주시니 바깥의 방패도 흔들림이 없소." },
    },
  },
  [pair_key("이각", "황충")] = {
    title = "서량의 거친 칼날과 백발 명궁의 팽팽한 기세",
    lines = {
      { speaker = "이각", text = "늙은 장수가 아직도 성벽에 올라와 활시위를 당기는가!" },
      { speaker = "황충", text = "시위 소리가 울리면 네놈도 곧 고개를 숙이게 될 것이다!" },
    },
  },
  [pair_key("가규", "마대")] = {
    title = "운하의 보급 수레와 서북 길목의 묵직한 교대",
    lines = {
      { speaker = "가규", text = "수로를 타고 온 양곡을 미리 채워 두었으니 마음 놓고 지키시오." },
      { speaker = "마대", text = "양도 공의 발빠른 실무 덕분에 전선이 한결 든든하구려." },
    },
  },
  [pair_key("감택", "황충")] = {
    title = "강동의 맑은 셈법과 백발 명장의 정중한 예우",
    lines = {
      { speaker = "감택", text = "화살과 양곡의 수량을 맞추어 전선으로 바로 올려 보내겠습니다." },
      { speaker = "황충", text = "덕윤 공께서 뒤를 정교히 살피시니 마음 놓고 시위를 당기지요." },
    },
  },
  [pair_key("고순", "황충")] = {
    title = "침묵의 함진영과 백발 명궁이 나눈 무인의 존경",
    lines = {
      { speaker = "고순", text = "군율을 끝까지 지켜 내는 노장군의 풍모는 진영의 귀감이오." },
      { speaker = "황충", text = "고 장군의 흔들리지 않는 대열 역시 천하에 둘도 없구려!" },
    },
  },
  -- P141: +10 curated encounter pairs (1,408 -> 1,418)
  [pair_key("장굉", "마대")] = {
    title = "강동 문사와 서량 기병이 나눈 따뜻한 다담",
    lines = {
      { speaker = "장굉", text = "서량에서 먼 길 오시느라 수고가 많으셨소. 따끈한 차 한 잔 드시지요." },
      { speaker = "마대", text = "강동의 문사가 손수 내어 주는 차이니 피로가 단번에 가시는구려." },
    },
  },
  [pair_key("장익", "서황")] = {
    title = "엄정한 군율의 두 장수가 견준 연무장의 호흡",
    lines = {
      { speaker = "장익", text = "군율이 엄하기로 소문난 장군과 진법을 견주어 보고 싶었소." },
      { speaker = "서황", text = "좋소! 말보다 창끝과 대열의 호흡으로 서로의 실력을 확인합시다." },
    },
  },
  [pair_key("장임", "황개")] = {
    title = "익주 협곡의 수문장과 강동 노장의 묵직한 대치",
    lines = {
      { speaker = "장임", text = "익주의 좁은 길은 한 치의 빈틈도 허용하지 않는 법이오." },
      { speaker = "황개", text = "강동 노장의 기세를 얕보지 마시오! 정면으로 부딪쳐 봅시다." },
    },
  },
  [pair_key("제갈각", "황충")] = {
    title = "젊은 기책가와 백발 명궁이 주고받은 날 선 문답",
    lines = {
      { speaker = "제갈각", text = "기습은 빠를수록 좋으니 늙은 활이 따라오기 버거울 수도 있겠소." },
      { speaker = "황충", text = "허허, 재주가 날카로울수록 백발의 한 발을 가벼이 여기지 말게나." },
    },
  },
  [pair_key("종요", "황개")] = {
    title = "법도의 붓과 노장의 방패가 마주한 주연의 약조",
    lines = {
      { speaker = "종요", text = "붓으로 세운 법도와 노장의 방패가 만나야 나라가 흔들리지 않지요." },
      { speaker = "황개", text = "옳은 말씀이오. 오늘은 문서와 창을 내려놓고 술잔을 나눕시다." },
    },
  },
  [pair_key("주창", "장합")] = {
    title = "호쾌한 도끼와 기민한 진퇴가 맞붙은 비무의 장",
    lines = {
      { speaker = "주창", text = "장 장군의 기민한 진퇴가 얼마나 빠른지 내 도끼로 시험해 보겠소!" },
      { speaker = "장합", text = "호쾌한 기백이구려! 함부로 덤비면 빈틈을 찌를 것이오." },
    },
  },
  [pair_key("채옹", "서황")] = {
    title = "문장의 등불과 군율의 성벽이 어우러진 밤의 대화",
    lines = {
      { speaker = "채옹", text = "난세에도 거문고와 글줄이 살아 있어야 백성이 길을 잃지 않습니다." },
      { speaker = "서황", text = "군율이 성벽이라면 선생의 문장은 그 안의 마음을 지키는 등불이오." },
    },
  },
  [pair_key("하후연", "황개")] = {
    title = "질풍의 선봉장과 강동 노장이 겨룬 정면의 기세",
    lines = {
      { speaker = "하후연", text = "번개처럼 몰아쳐 승부를 내는 것이 내 방식이오!" },
      { speaker = "황개", text = "거친 바람일수록 노장의 묵직한 방패에 부딪쳐 꺾이는 법이지!" },
    },
  },
  [pair_key("화타", "장합")] = {
    title = "노장의 무릎을 살핀 신의의 날카로운 진맥",
    lines = {
      { speaker = "화타", text = "오래 전장을 누빈 장수일수록 어깨와 무릎의 피로를 먼저 살펴야 합니다." },
      { speaker = "장합", text = "신의의 진맥이 칼날보다 날카로우니 오늘은 순순히 따르겠소." },
    },
  },
  [pair_key("화흠", "황개")] = {
    title = "조정의 예법과 전장의 바람을 두고 벌인 격론",
    lines = {
      { speaker = "화흠", text = "조정의 예법과 명분이 서야 장수의 칼끝도 백성에게 인정받습니다." },
      { speaker = "황개", text = "전장의 바람은 문서 위의 먹줄처럼 반듯하게 불어 주지 않는 법이오." },
    },
  },
  -- P143: +10 curated encounter pairs (1,418 -> 1,428)
  [pair_key("순유", "황충")] = {
    title = "침착한 모사의 병법과 백발 명궁의 묵직한 신의",
    lines = {
      { speaker = "순유", text = "적의 기세가 가장 높은 순간을 피해 시위를 당기면 승부는 단번에 기웁니다." },
      { speaker = "황충", text = "공달 선생의 차분한 눈매가 있으니 내 화살도 헛되이 날아가지 않겠소." },
    },
  },
  [pair_key("안량", "서황")] = {
    title = "하북의 맹장과 엄정한 군율의 장수가 마주한 연무장",
    lines = {
      { speaker = "안량", text = "전장을 가르는 것은 결국 첫 합에 실린 힘과 기세의 크기요!" },
      { speaker = "서황", text = "거센 힘일수록 정돈된 진영과 냉정한 호흡이 먼저 받아내는 법이오." },
    },
  },
  [pair_key("양수", "황개")] = {
    title = "재치 있는 문사와 백전노장이 주고받은 날 선 농담",
    lines = {
      { speaker = "양수", text = "장군의 낡은 방패에도 세월의 흔적이 글자처럼 새겨져 있군요." },
      { speaker = "황개", text = "허허, 먹물보다 땀과 쇠 냄새가 배어야 전장을 견디는 법이지!" },
    },
  },
  [pair_key("오의", "장합")] = {
    title = "차분한 진법과 기민한 선회가 맞닿은 방비의 논쟁",
    lines = {
      { speaker = "오의", text = "지형을 등지고 단단히 버티면 어떤 기병도 쉽게 뚫지 못할 것이오." },
      { speaker = "장합", text = "그 단단한 대열의 끝자락이 흔들리는 찰나를 찾는 것이 내 몫이지요." },
    },
  },
  [pair_key("왕랑", "마대")] = {
    title = "고전의 논객과 서량 기병이 나눈 동서의 견문",
    lines = {
      { speaker = "왕랑", text = "변경의 거친 풍토를 겪은 장수에게는 남다른 강인함이 배어 있구려." },
      { speaker = "마대", text = "칼바람 속에서 익힌 눈치가 도성의 글줄만큼 쓸모 있을 때도 있습니다." },
    },
  },
  [pair_key("왕윤", "황개")] = {
    title = "충절의 대신과 강동 노장이 나눈 나라 걱정의 술잔",
    lines = {
      { speaker = "왕윤", text = "조정의 기강이 흔들릴 때마다 전선에서 버티는 장수들이 떠오릅니다." },
      { speaker = "황개", text = "백성과 군대가 기댈 등불만 꺼지지 않는다면 이 몸은 언제든 앞장서겠소." },
    },
  },
  [pair_key("요화", "서황")] = {
    title = "오랜 세월 전장을 지킨 두 노장의 담담한 회포",
    lines = {
      { speaker = "요화", text = "젊은 날의 호기보다 끝까지 대열을 지키는 인내가 더 어렵더군요." },
      { speaker = "서황", text = "옳소. 세월을 견딘 장수만이 군율의 무게를 온전히 아는 법이지요." },
    },
  },
  [pair_key("유기", "마대")] = {
    title = "온화한 형주의 공자와 서량 장수가 나눈 의리의 차",
    lines = {
      { speaker = "유기", text = "먼 길 오신 장수들께 따뜻한 국밥 한 그릇이라도 먼저 대접하고 싶소." },
      { speaker = "마대", text = "공자님의 세심한 배려에 병사들의 걸음이 한결 가벼워지겠습니다." },
    },
  },
  [pair_key("육항", "황충")] = {
    title = "젊은 명장과 백발 명궁이 교감한 지략과 담력",
    lines = {
      { speaker = "육항", text = "강변의 안개가 걷히는 시각에 맞추어 궁병의 위치를 옮겨 두었습니다." },
      { speaker = "황충", text = "후세의 재목이 이토록 치밀하니 노장이 마음 놓고 활시위를 당기겠소!" },
    },
  },
  [pair_key("장료", "마대")] = {
    title = "북방의 철기와 서량의 질풍이 견준 기병의 기백",
    lines = {
      { speaker = "장료", text = "기병의 돌격은 멈춤 없는 기세와 정확한 호흡에서 비롯되는 법이오!" },
      { speaker = "마대", text = "좋소! 말발굽 소리가 땅을 울릴 만큼 힘차게 한 번 달려 봅시다!" },
    },
  },
  -- P145: +10 curated encounter pairs (1,428 -> 1,438)
  [pair_key("황보숭", "황개")] = {
    title = "한실의 노장과 강동의 노장이 나눈 오랜 전우애",
    lines = {
      { speaker = "황보숭", text = "황건의 난부터 지금까지 성문을 지켜 온 세월이 벌써 이리 흘렀구려." },
      { speaker = "황개", text = "백발이 늘었어도 이 방패와 기백만큼은 예전과 다름없소이다!" },
    },
  },
  [pair_key("공융", "서황")] = {
    title = "예법의 학자와 군율의 장수가 나눈 치세의 문답",
    lines = {
      { speaker = "공융", text = "백성을 안아 주는 어진 정치가 있어야 장수의 칼날도 빛을 발하지요." },
      { speaker = "서황", text = "그 어진 마음을 흔들림 없이 지키는 것이 엄정한 군율의 몫이오." },
    },
  },
  [pair_key("도겸", "마대")] = {
    title = "서주의 온화한 태수와 서량 기병이 나눈 평화의 소망",
    lines = {
      { speaker = "도겸", text = "우리 고을 백성들이 밤마다 편히 잠들 수만 있다면 더 바랄 게 없소." },
      { speaker = "마대", text = "그 평온한 잠자리를 지키기 위해 저희가 말발굽을 멈추지 않는 것입니다." },
    },
  },
  [pair_key("동탁", "황충")] = {
    title = "서량의 위세와 백발 명궁의 꺾이지 않는 기백",
    lines = {
      { speaker = "동탁", text = "늙은 장수가 아직도 무거운 활을 쥘 힘이 남아 있는가?" },
      { speaker = "황충", text = "허허, 과녁 앞에 서 보시면 백발이 무뎌졌는지 아실 것이오." },
    },
  },
  [pair_key("마등", "서황")] = {
    title = "서량의 호걸과 대장군이 견준 병사의 단련",
    lines = {
      { speaker = "마등", text = "험한 사막과 고개를 달린 기병은 어떤 난관에도 물러서지 않소!" },
      { speaker = "서황", text = "그 거침없는 기세에 규율을 더하면 천하에 맞설 자가 없을 것이오." },
    },
  },
  [pair_key("마량", "황충")] = {
    title = "백미의 지혜와 백발의 화살이 이룬 든든한 호흡",
    lines = {
      { speaker = "마량", text = "전장의 바람 방향과 시야를 미리 적어 두었으니 참고해 주십시오." },
      { speaker = "황충", text = "계상 선생의 꼼꼼한 배려 덕분에 활시위가 한결 가볍구려!" },
    },
  },
  [pair_key("문추", "장합")] = {
    title = "하북의 용장과 기민한 명장이 다툰 선봉의 전략",
    lines = {
      { speaker = "문추", text = "적의 정면이 흔들릴 때 단번에 밀고 들어가는 것이 최고요!" },
      { speaker = "장합", text = "옆구리가 비어 있는지 살피지 않으면 승리가 화근이 될 수도 있소." },
    },
  },
  [pair_key("미축", "서황")] = {
    title = "군량을 챙기는 상단과 전선을 지키는 군율의 만남",
    lines = {
      { speaker = "미축", text = "전선에 보낼 곡식과 수레 바퀴 기름까지 꼼꼼히 챙겨 두었습니다." },
      { speaker = "서황", text = "자중 공의 든든한 보급 덕분에 병사들이 배부르게 성을 지킵니다." },
    },
  },
  [pair_key("서서", "조운")] = {
    title = "맑은 지략가와 상산 조자룡이 재확인한 신의",
    lines = {
      { speaker = "서서", text = "장군의 창끝에는 언제나 백성을 향한 올곧은 신의가 서려 있군요." },
      { speaker = "조운", text = "원직 선생께서 짜 주신 길을 따라 흔들림 없이 나아갈 뿐이오." },
    },
  },
  [pair_key("유엽", "황개")] = {
    title = "기묘한 공성 병기와 백전노장의 경험이 만난 대화",
    lines = {
      { speaker = "유엽", text = "새로 손본 투석기의 사거리를 노장군께서 직접 보아 주시겠습니까?" },
      { speaker = "황개", text = "좋소! 나무와 돌이 뿜는 위력이 전장에 큰 힘이 되겠구려." },
    },
  },
  -- P147: +10 curated encounter pairs (1,438 -> 1,448)
  [pair_key("전풍", "서황")] = {
    title = "직언의 모사와 군율의 장수가 나눈 원칙의 공감",
    lines = {
      { speaker = "전풍", text = "귀에 거슬리는 바른말이라도 제때 들어야 큰 화를 피하는 법입니다." },
      { speaker = "서황", text = "옳소. 군율을 지키는 장수 역시 눈앞의 달콤한 말에 흔들리지 않지요." },
    },
  },
  [pair_key("정욱", "장합")] = {
    title = "단호한 전략가와 기민한 명장이 맞춘 매복의 시점",
    lines = {
      { speaker = "정욱", text = "적이 강하다고 물러서면 안 되오. 허점을 찾으면 단호히 쳐야 합니다." },
      { speaker = "장합", text = "기회가 열리는 순간 제 기병으로 적의 옆구리를 가르겠습니다." },
    },
  },
  [pair_key("제갈근", "황충")] = {
    title = "온화한 사신과 백발 명궁이 주고받은 정중한 신의",
    lines = {
      { speaker = "제갈근", text = "노장군께서 전선을 지켜 주시니 사신 길의 발걸음이 한결 든든합니다." },
      { speaker = "황충", text = "선생의 맑은 언변이 피를 줄여 주니 이 늙은이도 기쁜 마음으로 돕겠소." },
    },
  },
  [pair_key("조식", "서황")] = {
    title = "시인의 붓끝과 장군의 창끝이 마주한 평화의 염원",
    lines = {
      { speaker = "조식", text = "전장의 먼지가 가시고 백성들이 노래하는 날을 시로 남기고 싶소." },
      { speaker = "서황", text = "그날이 오기까지 성벽 위의 파수꾼이 되어 굳건히 버티겠습니다." },
    },
  },
  [pair_key("조창", "마대")] = {
    title = "황수아의 패기와 서량 기병이 겨룬 마상 비무",
    lines = {
      { speaker = "조창", text = "기병이라면 거친 들판을 바람처럼 가로지르는 기백이 있어야 하오!" },
      { speaker = "마대", text = "좋소! 서량에서 길들인 준마와 한 번 속도를 겨뤄 봅시다!" },
    },
  },
  [pair_key("조홍", "조운")] = {
    title = "호위 장수들이 나눈 주군을 지키는 한결같은 충심",
    lines = {
      { speaker = "조홍", text = "위급한 순간에 제 몸보다 주군의 말안장을 먼저 챙기는 것이 우리의 몫이지요." },
      { speaker = "조운", text = "그 변함없는 충의만큼은 천하 어디에 내놓아도 부끄럽지 않소." },
    },
  },
  [pair_key("채모", "장합")] = {
    title = "형주의 수군과 북방의 기병이 논한 수륙 협공",
    lines = {
      { speaker = "채모", text = "물길을 장악하면 적의 보급선을 끊고 기동력을 묶을 수 있습니다." },
      { speaker = "장합", text = "강변의 적진을 육지에서 흔들면 수군과 훌륭한 합이 맞겠군요." },
    },
  },
  [pair_key("축융", "서황")] = {
    title = "남만의 여걸과 정예 장수가 견준 담력과 규율",
    lines = {
      { speaker = "축융", text = "거친 숲과 산을 누비는 전사들은 두려움 따위 알지 못한다!" },
      { speaker = "서황", text = "훌륭한 기백이구려. 대열을 지키며 맞서면 더욱 무서운 전력이 되겠소." },
    },
  },
  [pair_key("한복", "조운")] = {
    title = "기주 태수와 상산 장수가 나눈 백성 안위의 뜻",
    lines = {
      { speaker = "한복", text = "큰 싸움을 피하고 백성의 삶을 지키는 것이 가장 어려운 일입니다." },
      { speaker = "조운", text = "불필요한 피를 흘리지 않는 길을 찾는 것이 참된 장수의 도리이지요." },
    },
  },
  [pair_key("만총", "황개")] = {
    title = "철벽의 수성장들과 노장이 나눈 성채 방비의 비결",
    lines = {
      { speaker = "만총", text = "높은 성벽보다 병사들의 꺾이지 않는 마음이 더 단단한 방패입니다." },
      { speaker = "황개", text = "하하, 백발이 되도록 전선을 지켜 본 이 노장과 뜻이 꼭 맞는구려!" },
    },
  },
  -- P149: +10 curated encounter pairs (1,448 -> 1,458)
  [pair_key("사마사", "황개")] = {
    title = "침착한 권신과 강동 노장이 주고받은 냉엄한 문답",
    lines = {
      { speaker = "사마사", text = "흔들리지 않는 결단이야말로 난세를 다스리는 가장 큰 덕목이지요." },
      { speaker = "황개", text = "그 결단이 백성과 병사를 지키는 쪽으로 향하길 바랄 뿐이오." },
    },
  },
  [pair_key("사마소", "마대")] = {
    title = "치밀한 모략가와 서량 기병이 마주한 기싸움",
    lines = {
      { speaker = "사마소", text = "앞선 이의 행보만 좇아서는 새로운 판을 열기 어렵지 않겠소." },
      { speaker = "마대", text = "말 위에서 길만 바로 보아도 헛발을 디디지 않는 법이지요." },
    },
  },
  [pair_key("사섭", "서황")] = {
    title = "교주의 현명한 태수와 군율의 장수가 나눈 변경 치안",
    lines = {
      { speaker = "사섭", text = "먼 남쪽 고을에서도 예법과 교역을 키우니 백성이 평안하더군요." },
      { speaker = "서황", text = "그 평온이 오래가도록 변경의 질서를 단단히 지켜 드리겠습니다." },
    },
  },
  [pair_key("악진", "조운")] = {
    title = "선봉의 작은 거인과 상산 장수가 겨룬 묵직한 신의",
    lines = {
      { speaker = "악진", text = "성벽을 가장 먼저 오르는 일이라면 누구에게도 양보하고 싶지 않소!" },
      { speaker = "조운", text = "용맹함과 성실함이 함께하는 장수와 겨루는 것은 큰 영광이지요." },
    },
  },
  [pair_key("엄안", "장합")] = {
    title = "파군의 백발 노장과 기민한 명장이 나눈 무인의 자존심",
    lines = {
      { speaker = "엄안", text = "목이 베일지언정 내 성문을 제 발로 열어 줄 생각은 추호도 없소!" },
      { speaker = "장합", text = "그 꺾이지 않는 기백이야말로 전장에서 가장 값진 보물이구려." },
    },
  },
  [pair_key("우금", "황충")] = {
    title = "엄정한 진영의 장수와 백발 명궁이 맞춘 방어의 호흡",
    lines = {
      { speaker = "우금", text = "궁병의 사격 시각과 방패의 전진 신호를 한 치도 어기지 맙시다." },
      { speaker = "황충", text = "군율이 반듯하니 내 화살도 더욱 정확하게 적진을 꿰뚫겠소!" },
    },
  },
  [pair_key("장각", "서황")] = {
    title = "어지러운 세상의 외침과 엄정한 군율이 마주한 갈림길",
    lines = {
      { speaker = "장각", text = "백성이 배고프고 지쳤기에 새로운 하늘을 부르짖는 것 아니겠소." },
      { speaker = "서황", text = "혼란이 깊어질수록 더 큰 상처가 남으니 질서부터 바로 세워야 하오." },
    },
  },
  [pair_key("장수", "마대")] = {
    title = "북지 창왕과 서량 기병이 나눈 야습과 경계의 지혜",
    lines = {
      { speaker = "장수", text = "어둠 속에서는 발소리 하나만 새어 나가도 승부가 뒤집히는 법이지요." },
      { speaker = "마대", text = "말발굽에 헝겊을 감고 움직이는 법은 서량에서도 익히 배웠습니다." },
    },
  },
  [pair_key("장제", "장합")] = {
    title = "오랜 서량 노장과 기민한 명장이 논한 퇴로와 선회",
    lines = {
      { speaker = "장제", text = "전선에서 무리하게 버티는 것보다 때를 보아 물러나는 것도 병법이지." },
      { speaker = "장합", text = "퇴로가 살아 있어야 다음 번 공세의 날이 더욱 날카로워지는 법이오." },
    },
  },
  [pair_key("가후", "황개")] = {
    title = "고요한 책략가와 백전노장이 주고받은 생존의 지혜",
    lines = {
      { speaker = "가후", text = "이길 싸움만 골라야 병사도 나라도 오래가는 법입니다." },
      { speaker = "황개", text = "그 신중함 뒤에 용기가 함께할 때 비로소 천하가 움직이는 것이오." },
    },
  },
  -- P151: +10 curated encounter pairs (1,458 -> 1,468)
  [pair_key("간옹", "황개")] = {
    title = "유쾌한 사신과 강동 노장이 나눈 웃음의 술잔",
    lines = {
      { speaker = "간옹", text = "진영이 너무 무거우면 백발 노장님 어깨까지 더 뻐근해지시지요." },
      { speaker = "황개", text = "허허, 선생의 너스레 덕분에 오래된 갑옷이 한결 가벼워지는구려!" },
    },
  },
  [pair_key("곽사", "서황")] = {
    title = "거친 서량의 무장과 엄정한 군율이 마주한 훈련장",
    lines = {
      { speaker = "곽사", text = "기세만 살아 있으면 어떤 적진도 단숨에 휩쓸어 버릴 수 있소!" },
      { speaker = "서황", text = "규율 없는 기세는 쉽게 흩어지는 법이니 먼저 대열부터 맞추시오." },
    },
  },
  [pair_key("괴량", "황충")] = {
    title = "형주의 지혜와 백발 명궁이 맞춘 수성 전략",
    lines = {
      { speaker = "괴량", text = "강변의 갈대숲이 우거진 곳으로 적을 유인하면 피해가 적습니다." },
      { speaker = "황충", text = "자유 선생이 판을 깔아 주면 이 늙은이 화살이 마침표를 찍겠소!" },
    },
  },
  [pair_key("괴월", "서황")] = {
    title = "치밀한 모략과 흔들리지 않는 군율의 합작",
    lines = {
      { speaker = "괴월", text = "내부를 단단히 묶어 두어야 바깥의 적도 틈을 노리지 못합니다." },
      { speaker = "서황", text = "안과 밖을 함께 다지니 성문이 반석처럼 든든해지는구려." },
    },
  },
  [pair_key("노식", "황개")] = {
    title = "한실의 명사와 강동의 노장이 회상한 전장의 의리",
    lines = {
      { speaker = "노식", text = "세월이 흘러도 학문과 무예의 근본은 결국 백성을 지키는 데 있습니다." },
      { speaker = "황개", text = "스승님의 그 올곧은 가르침 덕분에 노장의 창끝도 맑게 유지되오." },
    },
  },
  [pair_key("마속", "마대")] = {
    title = "병법의 이론과 서량의 실전이 부딪친 산악 문답",
    lines = {
      { speaker = "마속", text = "높은 곳에 진을 치면 내려다보는 이점이 분명할 것입니다." },
      { speaker = "마대", text = "물길을 먼저 살피지 않으면 높은 언덕도 곧 덫이 될 수 있소." },
    },
  },
  [pair_key("맹획", "서황")] = {
    title = "남만의 호기와 정예 군율이 겨룬 묵직한 힘겨루기",
    lines = {
      { speaker = "맹획", text = "정면으로 맞붙어 이긴다면 군율이고 뭐고 기꺼이 인정해 주마!" },
      { speaker = "서황", text = "좋소! 말보다 창끝과 대열로 서로의 무게를 확인해 봅시다." },
    },
  },
  [pair_key("반장", "장합")] = {
    title = "강동의 추격장과 기민한 명장이 겨룬 기동의 수",
    lines = {
      { speaker = "반장", text = "한 번 물면 놓치지 않는 것이 내 추격 방식이지요!" },
      { speaker = "장합", text = "빠른 발걸음만큼이나 퇴로를 살피는 눈도 함께 키워야 하오." },
    },
  },
  [pair_key("방덕", "황개")] = {
    title = "백마장군과 강동 노장이 나눈 물러설 줄 모르는 결기",
    lines = {
      { speaker = "방덕", text = "한 번 칼을 뽑았다면 어떤 적이 앞을 막아도 끝까지 나아갈 뿐이오." },
      { speaker = "황개", text = "젊은 장수의 눈빛에서 옛 시절의 불꽃이 보이는구려!" },
    },
  },
  [pair_key("서황", "마대")] = {
    title = "보병의 군율과 기병의 질풍이 어우러진 합동 연무",
    lines = {
      { speaker = "서황", text = "앞선 기병이 길을 열면 뒤따르는 보병이 빈틈없이 진을 굳히겠소." },
      { speaker = "마대", text = "장군의 든든한 대열이 뒤에 있으니 마음 놓고 달려 보겠습니다!" },
    },
  },
  -- P153: +10 curated encounter pairs (1,468 -> 1,478)
  [pair_key("장포", "서황")] = {
    title = "젊은 맹장의 패기와 대장군의 엄정한 군율",
    lines = {
      { speaker = "장포", text = "아버님 못지않게 맨 앞에서 창을 휘두를 자신이 있소!" },
      { speaker = "서황", text = "용맹함은 귀하나, 대열을 지키며 싸워야 오래 버틸 수 있는 법이오." },
    },
  },
  [pair_key("진궁", "황충")] = {
    title = "곧은 지략가와 백발 명궁이 나눈 무인의 신의",
    lines = {
      { speaker = "진궁", text = "뜻이 바른 장수 곁에 서 있으면 어떤 난관도 두렵지 않지요." },
      { speaker = "황충", text = "공대 선생의 치밀한 계책 덕분에 내 화살이 헛되이 날아가지 않소." },
    },
  },
  [pair_key("초선", "황개")] = {
    title = "고요한 용기와 강동 노장이 나눈 나라 걱정의 대화",
    lines = {
      { speaker = "초선", text = "칼을 들지 않아도 마음을 다해 나라를 지키는 길이 있는 법입니다." },
      { speaker = "황개", text = "소저의 그 굳센 뜻에 비하면 이 노장의 방패도 부끄럽지 않소." },
    },
  },
  [pair_key("하후패", "장합")] = {
    title = "패기 있는 젊은 장수와 노련한 명장이 나눈 기동 전술",
    lines = {
      { speaker = "하후패", text = "선배님의 유연한 진퇴가 전장의 판도를 바꾸는 비결이군요." },
      { speaker = "장합", text = "지형을 읽고 때를 기다릴 줄 알면 자네도 곧 명장이 될 것이오." },
    },
  },
  [pair_key("한당", "황충")] = {
    title = "강동의 노장과 익주의 명궁이 겨룬 백발의 솜씨",
    lines = {
      { speaker = "한당", text = "물 위에서도 활시위를 당기는 손만큼은 아직 녹슬지 않았소!" },
      { speaker = "황충", text = "하하, 백발이 된 두 노장이 과녁 앞에서 한 번 멋지게 겨뤄 봅시다!" },
    },
  },
  [pair_key("한수", "황개")] = {
    title = "서량의 노장과 강동의 노장이 나눈 오랜 풍상의 회포",
    lines = {
      { speaker = "한수", text = "세월이 흘러도 변경을 지키는 장수의 무게는 변함이 없구려." },
      { speaker = "황개", text = "끝까지 병사들 앞을 지킨다면 후세에도 부끄러움이 없을 것이오." },
    },
  },
  [pair_key("화타", "감녕")] = {
    title = "호방한 강동 맹장을 붙잡아 진맥하는 신의의 엄명",
    lines = {
      { speaker = "화타", text = "아무리 날쌘 장수라도 옛 상처를 방치하면 전장에서 발목을 잡힙니다." },
      { speaker = "감녕", text = "허허, 신의 앞에서는 이 감흥패도 얌전히 팔을 내밀 수밖에 없군!" },
    },
  },
  [pair_key("화흠", "마대")] = {
    title = "조정의 예법과 변경의 실무가 맞닿은 담담한 대화",
    lines = {
      { speaker = "화흠", text = "법도와 청렴이 바로 서야 백성이 군대를 믿고 따르는 법입니다." },
      { speaker = "마대", text = "저희 역시 행군할 때 백성의 곡식 한 톨 건드리지 않으려 애씁니다." },
    },
  },
  [pair_key("황조", "장합")] = {
    title = "강하의 수성과 북방의 기병이 논한 방어선의 약점",
    lines = {
      { speaker = "황조", text = "넓은 강물을 등지고 있으면 적의 상륙을 쉽게 막아 낼 수 있소." },
      { speaker = "장합", text = "상륙 지점이 아니라 뒤쪽 보급로가 열려 있는지를 먼저 살피시오." },
    },
  },
  [pair_key("장임", "마대")] = {
    title = "익주의 좁은 산길을 사이에 둔 두 무장의 경계",
    lines = {
      { speaker = "장임", text = "이 협곡의 바위 하나까지 익히 알고 있으니 방심하지 마시오." },
      { speaker = "마대", text = "서량의 험로도 만만치 않았소. 한 걸음씩 조심히 맞붙어 봅시다!" },
    },
  },
  -- P155: +10 curated encounter pairs (1,478 -> 1,488)
  [pair_key("손건", "마대")] = {
    title = "예의 바른 사신과 서량 기병이 나눈 동서 소식",
    lines = {
      { speaker = "손건", text = "먼 길마다 안부를 전해 주시는 장수들 덕분에 사신 길이 외롭지 않군요." },
      { speaker = "마대", text = "서신 하나가 천 군의 병사보다 큰 일을 해낼 때가 있지요." },
    },
  },
  [pair_key("원술", "황개")] = {
    title = "화려한 위세와 노장의 직언이 부딪친 군영의 만남",
    lines = {
      { speaker = "원술", text = "명문가의 기품과 넉넉한 재력이 있어야 천하가 고개를 숙이는 법이오." },
      { speaker = "황개", text = "재물보다 백성의 신뢰와 병사의 땀이 먼저임을 잊지 마시오." },
    },
  },
  [pair_key("유기", "서황")] = {
    title = "온화한 형주의 공자와 군율의 장수가 나눈 평온의 뜻",
    lines = {
      { speaker = "유기", text = "강변의 백성들이 무사히 가을걷이를 마칠 수만 있으면 다행이오." },
      { speaker = "서황", text = "그 수확이 안전하게 창고에 들어가도록 경계를 늦추지 않겠습니다." },
    },
  },
  [pair_key("유선", "장합")] = {
    title = "후주와 노련한 명장이 나눈 백성 안위의 문답",
    lines = {
      { speaker = "유선", text = "백성들이 고단하지 않도록 싸움을 줄일 길은 없는지 늘 생각하오." },
      { speaker = "장합", text = "전쟁을 멈추는 힘은 결국 단단한 방비와 현명한 인내에서 비롯됩니다." },
    },
  },
  [pair_key("유언", "조운")] = {
    title = "익주 목과 상산 장수가 나눈 서촉 치안의 소망",
    lines = {
      { speaker = "유언", text = "높은 산맥 너머 백성들도 평화로운 세월을 누릴 자격이 있지요." },
      { speaker = "조운", text = "창을 든 본분이 곧 백성의 편안한 밤을 지키는 일입니다." },
    },
  },
  [pair_key("유장", "황개")] = {
    title = "유순한 익주 목과 강동 노장이 나눈 성문 방비의 대화",
    lines = {
      { speaker = "유장", text = "성안에서 피를 흘리는 일만큼은 어떻게든 막고 싶을 뿐이오." },
      { speaker = "황개", text = "평화를 지키고 싶다면 먼저 방패를 높이 들어 보일 줄 알아야 하오." },
    },
  },
  [pair_key("유종", "서황")] = {
    title = "어린 형주 목에게 전하는 대장군의 묵직한 조언",
    lines = {
      { speaker = "유종", text = "어수선한 세상 속에서 어느 쪽 손을 잡아야 할지 늘 두렵습니다." },
      { speaker = "서황", text = "두려움보다 먼저 맡은 백성과 군율의 무게를 헤아리시면 길이 보입니다." },
    },
  },
  [pair_key("이각", "마대")] = {
    title = "거친 서량 장수들이 마주한 달라진 시대의 바람",
    lines = {
      { speaker = "이각", text = "예전처럼 힘으로 밀어붙이면 세상이 다 따를 줄 알았는데 말이지." },
      { speaker = "마대", text = "이제는 백성의 마음과 군율을 함께 얻지 못하면 버티기 어렵습니다." },
    },
  },
  [pair_key("이엄", "황충")] = {
    title = "익주의 수성과 백발 명궁이 맞춘 방어선의 호흡",
    lines = {
      { speaker = "이엄", text = "성벽과 보급로를 함께 정비해 두었으니 마음 놓고 활을 당기시오." },
      { speaker = "황충", text = "정방 공의 빈틈없는 준비 덕분에 내 화살이 더욱 날카롭구려!" },
    },
  },
  [pair_key("장굉", "조운")] = {
    title = "강동의 문사와 상산 장수가 나눈 문무의 존중",
    lines = {
      { speaker = "장굉", text = "장군의 맑은 인품이 전장의 거친 바람을 잠재우는 것 같습니다." },
      { speaker = "조운", text = "자강 선생의 반듯한 문장과 법도가 있기에 군대도 길을 잃지 않소." },
    },
  },
  -- P157: +10 curated encounter pairs (1,488 -> 1,498)
  [pair_key("감택", "마대")] = {
    title = "강동의 맑은 셈법과 서량의 기동이 나눈 보급의 길",
    lines = {
      { speaker = "감택", text = "군량 수레의 도착 시각을 미리 맞추어 두면 행군이 한결 수월해집니다." },
      { speaker = "마대", text = "덕윤 공의 정확한 계산 덕분에 변경에서도 굶는 병사가 없겠구려." },
    },
  },
  [pair_key("공손찬", "서황")] = {
    title = "백마의 기세와 엄정한 군율이 마주한 연무장의 대조",
    lines = {
      { speaker = "공손찬", text = "백마의종이 한 번 달리면 어떤 변방의 적도 흩어지기 마련이오!" },
      { speaker = "서황", text = "화려한 기세 뒤에 단단한 방진이 받쳐 주어야 끝까지 이기는 법이지요." },
    },
  },
  [pair_key("관평", "황개")] = {
    title = "듬직한 청년 장수와 강동 노장이 나눈 신의의 인사",
    lines = {
      { speaker = "관평", text = "노장군께서 지키신 전선의 이야기를 늘 귀 기울여 듣고 있습니다." },
      { speaker = "황개", text = "차분하고 굳센 젊은이구려! 뒷날을 안심하고 맡길 만하겠소." },
    },
  },
  [pair_key("관흥", "황충")] = {
    title = "촉한의 새 세대와 백발 명궁이 주고받은 무인의 격려",
    lines = {
      { speaker = "관흥", text = "선배님의 활솜씨는 세월이 흘러도 조금도 무뎌지지 않으셨군요." },
      { speaker = "황충", text = "허허, 자네 창끝의 기백도 내 젊은 날 못지않게 매섭구려!" },
    },
  },
  [pair_key("능통", "마대")] = {
    title = "강동의 쾌걸과 서량의 기병이 겨룬 재빠른 호흡",
    lines = {
      { speaker = "능통", text = "물 위든 들판이든 빠른 쪽이 승기를 먼저 잡는 법이지요!" },
      { speaker = "마대", text = "좋소! 그 호쾌한 발걸음과 한 번 나란히 달려 봅시다!" },
    },
  },
  [pair_key("동윤", "서황")] = {
    title = "곧은 직언의 문관과 원칙의 장수가 나눈 나라의 기강",
    lines = {
      { speaker = "동윤", text = "조정의 법도가 흔들리면 전선에서 피 흘리는 장수들이 먼저 지칩니다." },
      { speaker = "서황", text = "휴소 공처럼 맑은 기강을 지켜 주는 분이 계시기에 군율이 바로 섭니다." },
    },
  },
  [pair_key("미축", "장합")] = {
    title = "든든한 보급과 기민한 선회가 맞춘 행군의 박자",
    lines = {
      { speaker = "미축", text = "선회하실 길목마다 예비 양곡과 마초를 미리 쌓아 두었습니다." },
      { speaker = "장합", text = "덕분에 기병의 발걸음이 한층 가볍고 멀리 뻗어 나갈 수 있겠소." },
    },
  },
  [pair_key("하후연", "조운")] = {
    title = "질풍의 선봉과 상산 장수가 겨룬 맑은 기병의 승부",
    lines = {
      { speaker = "하후연", text = "천리를 사흘 만에 달리는 기세를 따라올 수 있겠소, 조 장군?" },
      { speaker = "조운", text = "속도만큼이나 흔들림 없는 호흡이 승부를 가를 것이오!" },
    },
  },
  [pair_key("한복", "황개")] = {
    title = "기주의 태수와 강동 노장이 나눈 백성 걱정의 대화",
    lines = {
      { speaker = "한복", text = "전쟁을 겪을 때마다 백성들의 주름이 깊어지는 것이 안타깝습니다." },
      { speaker = "황개", text = "그 주름을 펴 주려면 하루빨리 난세를 매듭지을 힘이 필요하지요." },
    },
  },
  [pair_key("장익", "장합")] = {
    title = "엄정한 진법의 장수와 기민한 명장이 벌인 방비 문답",
    lines = {
      { speaker = "장익", text = "한 걸음도 흐트러지지 않는 방진이 적의 기세를 꺾는 정석입니다." },
      { speaker = "장합", text = "변화를 두려워하지 않으면 그 정석이 더욱 날카로운 칼이 되는 법이지요." },
    },
  },
  -- P159: +10 curated encounter pairs (1,498 -> 1,508, 1,500+!)
  [pair_key("왕윤", "서황")] = {
    title = "충절의 대신과 군율의 장수가 나눈 나라의 기둥",
    lines = {
      { speaker = "왕윤", text = "조정의 법도와 군영의 규율이 맞물려야 백성이 비로소 숨을 쉽니다." },
      { speaker = "서황", text = "대신께서 중심을 잡아 주시니 전선의 병사들도 흔들리지 않지요." },
    },
  },
  [pair_key("요화", "장합")] = {
    title = "오랜 수성의 노장과 기민한 명장이 주고받은 지혜",
    lines = {
      { speaker = "요화", text = "오래 버티는 장수는 화려한 한 수보다 빈틈 없는 기본기를 믿는 법이지요." },
      { speaker = "장합", text = "그 단단한 기본기가 있기에 기발한 변화도 비로소 힘을 얻는 것이오." },
    },
  },
  [pair_key("육항", "마대")] = {
    title = "젊은 도독과 서량 기병이 나눈 동서 전선의 시야",
    lines = {
      { speaker = "육항", text = "물길을 타고 흐르는 바람과 들판의 바람은 닮은 구석이 많더군요." },
      { speaker = "마대", text = "기회를 엿보아 단숨에 움직여야 한다는 점은 어디나 같지요." },
    },
  },
  [pair_key("장각", "황개")] = {
    title = "황건의 외침과 노장의 방패가 마주한 난세의 교차로",
    lines = {
      { speaker = "장각", text = "백성이 배고픔에서 벗어나길 바란 마음까지 거짓은 아니었소." },
      { speaker = "황개", text = "뜻이 크더라도 혼란을 키우면 가장 먼저 다치는 이가 백성인 법이오." },
    },
  },
  [pair_key("장제", "조운")] = {
    title = "서량의 노장과 상산 장수가 나눈 백성 보호의 신의",
    lines = {
      { speaker = "장제", text = "오래 전장을 떠돌다 보니 성안의 온기가 얼마나 귀한지 알겠구려." },
      { speaker = "조운", text = "그 온기를 지키기 위해 창끝을 바르게 겨누고 있을 뿐입니다." },
    },
  },
  [pair_key("제갈각", "서황")] = {
    title = "예리한 재주와 묵직한 군율이 나눈 전술의 문답",
    lines = {
      { speaker = "제갈각", text = "적의 허점을 빠르게 찌르면 오랜 대치를 단번에 끝낼 수 있습니다." },
      { speaker = "서황", text = "재빠른 계책일수록 뒤쪽의 대열과 퇴로를 먼저 확인해 두어야 하오." },
    },
  },
  [pair_key("종요", "마대")] = {
    title = "반듯한 문관과 거침없는 기병이 나눈 보급과 행정",
    lines = {
      { speaker = "종요", text = "서량에서 먼 길 오신 병사들께 따뜻한 숙소와 마초를 준비해 두었소." },
      { speaker = "마대", text = "원상 공의 세심한 안배 덕분에 전선의 사기가 절로 오르는구려." },
    },
  },
  [pair_key("주창", "감녕")] = {
    title = "호탕한 두 호걸이 연무장에서 벌인 유쾌한 기세 겨루기",
    lines = {
      { speaker = "주창", text = "방울 소리가 들리면 사방의 적들이 벌써 겁을 먹는다던데 사실이오?" },
      { speaker = "감녕", text = "하하, 오늘은 장군의 우렁찬 목소리와 내 방울 소리를 겨뤄 봅시다!" },
    },
  },
  [pair_key("채옹", "장합")] = {
    title = "거문고의 맑은 가락과 명장의 풍류가 만난 밤",
    lines = {
      { speaker = "채옹", text = "전장의 칼날 소리가 멎은 밤에는 거문고 한 곡이 마음을 씻어 줍니다." },
      { speaker = "장합", text = "예로부터 진법을 아는 장수는 음악의 흐름에도 귀를 기울이는 법이지요." },
    },
  },
  [pair_key("황보숭", "마대")] = {
    title = "한실의 노장과 서량 기병이 나눈 변경 수비의 약조",
    lines = {
      { speaker = "황보숭", text = "변경의 바람은 언제나 거세니 정찰대의 눈을 늦추어서는 안 되오." },
      { speaker = "마대", text = "노장군의 가르침을 새겨 밤낮없이 길목을 살피고 돌아오겠습니다." },
    },
  },
  -- P161: +10 curated encounter pairs (1,508 -> 1,518)
  [pair_key("마량", "서황")] = {
    title = "백미의 사려 깊은 조율과 엄정한 군율의 만남",
    lines = {
      { speaker = "마량", text = "전선의 장수들이 편히 싸우도록 양곡과 서신 길을 정비해 두었습니다." },
      { speaker = "서황", text = "계상 선생의 꼼꼼한 배려 덕분에 진영의 사기가 절로 오르는구려." },
    },
  },
  [pair_key("문추", "감녕")] = {
    title = "하북의 용장과 강동의 쾌걸이 벌인 호탕한 기세 겨루기",
    lines = {
      { speaker = "문추", text = "정면으로 밀고 들어가 적진을 두 동강 내는 맛이 최고 아니겠소!" },
      { speaker = "감녕", text = "하하, 방울 소리와 함께 뛰어들어 누가 먼저 깃발을 꺾나 내기합시다!" },
    },
  },
  [pair_key("반장", "황충")] = {
    title = "추격의 명수와 백발 명궁이 맞춘 전선의 호흡",
    lines = {
      { speaker = "반장", text = "활로 적의 선봉을 흔들어 주시면 제 병사들이 단숨에 추격하겠습니다." },
      { speaker = "황충", text = "좋소! 퇴로를 막아 줄 젊은 장수가 있으니 내 화살이 한결 힘차구려!" },
    },
  },
  [pair_key("서서", "마대")] = {
    title = "맑은 지략가와 서량 기병이 나눈 정찰의 묘미",
    lines = {
      { speaker = "서서", text = "적의 허점은 요란한 전장이 아니라 조용한 샛길에서 먼저 보입니다." },
      { speaker = "마대", text = "원직 선생께서 짚어 주신 길목을 밤사이 샅샅이 훑고 돌아오겠습니다." },
    },
  },
  [pair_key("순유", "장합")] = {
    title = "침묵의 모사와 기민한 명장이 짠 완벽한 선회",
    lines = {
      { speaker = "순유", text = "적의 주력이 앞으로 쏠리는 찰나를 기다렸다 옆구리를 치십시오." },
      { speaker = "장합", text = "공달 선생의 차분한 눈 덕분에 승부가 손바닥 보듯 선명하구려." },
    },
  },
  [pair_key("안량", "황개")] = {
    title = "맹렬한 돌격과 강동 노장의 묵직한 방패",
    lines = {
      { speaker = "안량", text = "거친 바람처럼 몰아치는 창끝을 버텨 낼 방패가 있겠소?" },
      { speaker = "황개", text = "허허, 수십 년 전장을 견딘 노장의 팔힘을 얕보지 말게나!" },
    },
  },
  [pair_key("양수", "서황")] = {
    title = "예리한 문사의 통찰과 원칙의 장수가 나눈 문답",
    lines = {
      { speaker = "양수", text = "장군의 깃발 하나에도 흔들리지 않는 뜻이 서려 있군요." },
      { speaker = "서황", text = "재주가 번쩍일수록 기본을 지키는 마음이 더 귀한 법이지요." },
    },
  },
  [pair_key("오의", "감녕")] = {
    title = "차분한 진법의 장수와 호쾌한 수군장이 나눈 의기",
    lines = {
      { speaker = "오의", text = "앞선 선봉이 거침없이 흔들어 주면 본대는 흔들림 없이 뒤를 받치겠소." },
      { speaker = "감녕", text = "든든한 뒷배가 있으니 오늘 밤 강바람이 한결 시원하구려!" },
    },
  },
  [pair_key("왕랑", "장합")] = {
    title = "유창한 논객과 유연한 명장이 나눈 변화의 이치",
    lines = {
      { speaker = "왕랑", text = "말이 물 흐르듯 이어지듯, 장군의 용병 역시 막힘이 없구려." },
      { speaker = "장합", text = "상황에 맞추어 뜻을 굽히지 않고 길을 찾는 법일 뿐이지요." },
    },
  },
  [pair_key("진궁", "황개")] = {
    title = "곧은 지략가와 백전노장이 나눈 절개와 신의",
    lines = {
      { speaker = "진궁", text = "이익보다 신의를 먼저 택하는 장수는 세월이 흘러도 빛납니다." },
      { speaker = "황개", text = "공대 선생의 그 맑은 뜻을 지키기 위해서라도 끝까지 버텨 봅시다." },
    },
  },
  -- P163: +10 curated encounter pairs (1,518 -> 1,528)
  [pair_key("가규", "서황")] = {
    title = "치밀한 수로 보급과 엄정한 군율이 이룬 철벽의 전선",
    lines = {
      { speaker = "가규", text = "강을 따라 곡식과 화살을 미리 채워 두니 전선이 흔들리지 않습니다." },
      { speaker = "서황", text = "양도 공의 실무 덕분에 병사들이 마음 놓고 성벽을 지킵니다." },
    },
  },
  [pair_key("고순", "장합")] = {
    title = "침묵의 함진영과 기민한 선회가 나눈 정예의 조건",
    lines = {
      { speaker = "고순", text = "말수가 적은 군대일수록 북소리 한 번에 일제히 움직이는 법이오." },
      { speaker = "장합", text = "그 단단한 대열을 곁에서 지켜보니 천하의 명진임이 분명하구려." },
    },
  },
  [pair_key("공융", "황개")] = {
    title = "학덕 높은 명사와 백전노장이 나눈 난세의 등불",
    lines = {
      { speaker = "공융", text = "거친 세상에서도 배움과 예법을 지켜야 백성이 희망을 잃지 않지요." },
      { speaker = "황개", text = "선생께서 글로 길을 밝히시면 이 노장은 방패로 바람을 막겠소." },
    },
  },
  [pair_key("도겸", "서황")] = {
    title = "온화한 서주 목과 엄정한 장군이 나눈 평온의 약속",
    lines = {
      { speaker = "도겸", text = "들판에 곡식이 자라는 동안은 전란의 불길이 번지지 않았으면 좋겠소." },
      { speaker = "서황", text = "군율이 선 성문 앞에서는 함부로 발을 들이기 어려울 것입니다." },
    },
  },
  [pair_key("동탁", "마대")] = {
    title = "서량의 옛 위세와 젊은 기병이 나눈 변경의 바람",
    lines = {
      { speaker = "동탁", text = "변방의 거친 바람을 견딘 사내들은 쉽게 무너지지 않지!" },
      { speaker = "마대", text = "그 강인한 체력에 민심을 얻는 지혜까지 더해야 오래갑니다." },
    },
  },
  [pair_key("마등", "장합")] = {
    title = "서량의 호걸과 기민한 명장이 겨룬 기병의 전술",
    lines = {
      { speaker = "마등", text = "준마의 숨을 몰아 적진의 빈틈으로 달려드는 기분이 최고이지요!" },
      { speaker = "장합", text = "달리는 도중에도 옆길과 퇴로를 읽는 눈이 있어야 진정한 승리가 옵니다." },
    },
  },
  [pair_key("채모", "조운")] = {
    title = "형주의 물길과 상산 장수의 창끝이 마주한 나루터",
    lines = {
      { speaker = "채모", text = "물살이 거센 날에는 육지의 용맹함만으로는 건너기 어렵지요." },
      { speaker = "조운", text = "수군의 노 젓는 호흡까지 배워 두니 전장이 한층 넓어지오." },
    },
  },
  [pair_key("축융", "감녕")] = {
    title = "남만의 여걸과 강동 쾌걸이 겨룬 호방한 기세",
    lines = {
      { speaker = "축융", text = "네 방울 소리가 크다고 내 비도의 기세까지 눌리지는 않을 걸!" },
      { speaker = "감녕", text = "하하, 호쾌한 장수구려! 오늘은 둘이서 진영을 신나게 깨워 봅시다!" },
    },
  },
  [pair_key("화흠", "장합")] = {
    title = "청렴한 문관과 유연한 명장이 나눈 질서의 미학",
    lines = {
      { speaker = "화흠", text = "관청의 기록이 맑아야 백성이 마음을 열고 군대를 신뢰합니다." },
      { speaker = "장합", text = "나라의 기강이 반듯하니 전선에서 싸우는 장수의 어깨도 가볍구려." },
    },
  },
  [pair_key("손건", "서황")] = {
    title = "예의 바른 사신과 원칙의 장수가 나눈 신의의 대화",
    lines = {
      { speaker = "손건", text = "서로의 약조를 끝까지 지키는 데서 진영의 위엄이 세워집니다." },
      { speaker = "서황", text = "말과 행동이 한결같은 군대는 어떤 적 앞에서도 흔들리지 않지요." },
    },
  },
  -- P165: +10 curated encounter pairs (1,528 -> 1,538)
  [pair_key("장수", "서황")] = {
    title = "북지 창왕의 날카로움과 대장군의 굳건한 대열",
    lines = {
      { speaker = "장수", text = "정면의 창끝이 아무리 매서워도 대열이 반듯하면 뚫기 어렵더군요." },
      { speaker = "서황", text = "그 날카로운 안목이 있기에 우리 진영의 방비가 더욱 단단해지오." },
    },
  },
  [pair_key("전풍", "장합")] = {
    title = "직언의 모사와 기민한 명장이 나눈 시세의 통찰",
    lines = {
      { speaker = "전풍", text = "때를 놓친 용병은 아무리 훌륭해도 공을 세우기 어렵습니다." },
      { speaker = "장합", text = "선생의 맑은 판단을 따랐더라면 숱한 실수를 피할 수 있었겠지요." },
    },
  },
  [pair_key("정욱", "마대")] = {
    title = "단호한 전략가와 서량 기병이 맞춘 급습의 시점",
    lines = {
      { speaker = "정욱", text = "적이 방심한 순간은 길지 않으니 망설임 없이 파고들어야 하오." },
      { speaker = "마대", text = "신호 북만 울려 주시면 번개처럼 달려 적의 뒤를 끊어 놓겠습니다." },
    },
  },
  [pair_key("제갈근", "황개")] = {
    title = "온화한 사신과 강동 노장이 나눈 오랜 우의",
    lines = {
      { speaker = "제갈근", text = "험한 세월 동안 강동을 지켜 주신 노장군의 공을 모두가 압니다." },
      { speaker = "황개", text = "자유 공의 성실한 신의가 있기에 강동의 이름이 더욱 빛나는 법이지요." },
    },
  },
  [pair_key("조식", "황충")] = {
    title = "젊은 시인의 감성과 백발 명궁의 호쾌한 기백",
    lines = {
      { speaker = "조식", text = "백발을 휘날리며 활을 당기시는 모습에서 한 편의 영웅시가 보입니다." },
      { speaker = "황충", text = "허허, 문사가 이리 추켜세우니 내 어깨가 한층 가벼워지는구려!" },
    },
  },
  [pair_key("조창", "장합")] = {
    title = "황수아의 패기와 명장의 선회가 어우러진 기병론",
    lines = {
      { speaker = "조창", text = "적의 정면이 흔들리면 단숨에 짓밟아 버려야 피해가 적지요!" },
      { speaker = "장합", text = "옆구리를 먼저 열어 두고 돌격하면 병사들의 힘이 절반만 들고도 이깁니다." },
    },
  },
  [pair_key("조홍", "감녕")] = {
    title = "충직한 호위장과 강동 맹장이 나눈 담력과 의리",
    lines = {
      { speaker = "조홍", text = "위험할수록 물러서지 않는 사내야말로 전장에서 믿을 만한 벗이지." },
      { speaker = "감녕", text = "좋소! 오늘은 술잔을 들고 서로의 담력을 기꺼이 인정해 봅시다!" },
    },
  },
  [pair_key("종회", "마대")] = {
    title = "예리한 젊은 장수와 서량의 노련한 기병이 나눈 문답",
    lines = {
      { speaker = "종회", text = "험한 산맥이라도 계책만 잘 세우면 하루 만에 넘을 수 있지요." },
      { speaker = "마대", text = "바람과 눈이 몰아치는 고갯길은 발로 직접 밟아 보아야 아는 법이오." },
    },
  },
  [pair_key("진군", "황충")] = {
    title = "법도의 대신과 백발 명궁이 나눈 공과 사의 원칙",
    lines = {
      { speaker = "진군", text = "공적을 공정히 가려 주어야 전선의 노장들이 힘을 잃지 않습니다." },
      { speaker = "황충", text = "장문 공께서 이리 바른 법도를 세워 주시니 마음 놓고 활을 쏩니다." },
    },
  },
  [pair_key("화타", "황개")] = {
    title = "오랜 전장의 상처를 돌보는 신의와 노장의 웃음",
    lines = {
      { speaker = "화타", text = "아무리 굳건한 방패라도 세월 앞에서는 뜸과 약이 필요한 법이지요." },
      { speaker = "황개", text = "허허, 신의 덕분에 올해도 젊은 장수들 못지않게 창을 휘두르겠구려!" },
    },
  },
  -- P167: +10 curated encounter pairs (1,538 -> 1,548)
  [pair_key("방덕", "마대")] = {
    title = "서량에서 함께 바람을 맞던 두 장수의 묵직한 재회",
    lines = {
      { speaker = "방덕", text = "오래전 변경의 들판을 함께 달리던 시절이 새삼 떠오르는구려." },
      { speaker = "마대", text = "세월이 흘러도 서량 사내의 기백과 신의는 변함이 없구려." },
    },
  },
  [pair_key("사마사", "서황")] = {
    title = "냉철한 권신과 엄정한 군율이 나눈 질서의 원칙",
    lines = {
      { speaker = "사마사", text = "군영과 조정은 모두 분명한 기준 위에서 움직여야 흔들리지 않습니다." },
      { speaker = "서황", text = "원칙을 어기지 않는 장수들이 있기에 백성이 군대를 믿는 법이지요." },
    },
  },
  [pair_key("사마소", "황개")] = {
    title = "치밀한 모략과 백전노장의 직언이 마주한 주연",
    lines = {
      { speaker = "사마소", text = "판세를 길게 보는 눈이 있어야 당장의 손해를 견딜 수 있지요." },
      { speaker = "황개", text = "그 긴 안목 속에 백성의 숨결을 담는 일도 잊지 마시오." },
    },
  },
  [pair_key("사섭", "황충")] = {
    title = "남쪽 변경의 어진 태수와 백발 명궁이 나눈 존경",
    lines = {
      { speaker = "사섭", text = "나이를 잊고 성문을 지키시는 노장군의 기상이 참으로 귀합니다." },
      { speaker = "황충", text = "태수님의 어진 정치가 있기에 백성들이 평안히 살아가는구려." },
    },
  },
  [pair_key("악진", "감녕")] = {
    title = "선봉의 두 쾌걸이 연무장에서 벌인 호탕한 승부",
    lines = {
      { speaker = "악진", text = "누가 먼저 적의 깃발을 꺾고 돌아오는지 겨루어 보고 싶었소!" },
      { speaker = "감녕", text = "하하, 방울 소리와 함께 뛰어들면 병사들의 사기가 하늘을 찌르겠군!" },
    },
  },
  [pair_key("엄안", "황개")] = {
    title = "파군과 강동의 두 백발 노장이 나눈 꺾이지 않는 절개",
    lines = {
      { speaker = "엄안", text = "백발이 되어도 성문을 등지는 일은 내 사전에 없는 법이오!" },
      { speaker = "황개", text = "하하, 속이 다 후련하구려! 노장 둘이 모이니 천 군이 부럽지 않소." },
    },
  },
  [pair_key("우금", "조운")] = {
    title = "엄정한 군율과 맑은 신의가 마주한 조용한 존중",
    lines = {
      { speaker = "우금", text = "장군의 대열은 치열한 전장 속에서도 한 치의 흐트러짐이 없구려." },
      { speaker = "조운", text = "원칙을 끝까지 지키는 군율이야말로 장수의 가장 큰 무기이지요." },
    },
  },
  [pair_key("유종", "장합")] = {
    title = "형주의 어린 목에게 건네는 명장의 침착한 조언",
    lines = {
      { speaker = "유종", text = "혼란스러운 소식 속에서 어떤 길부터 살펴야 할지 망설여집니다." },
      { speaker = "장합", text = "먼저 성벽과 창고의 실정을 정확히 파악하시면 판단이 맑아집니다." },
    },
  },
  [pair_key("이각", "서황")] = {
    title = "거친 서량의 무장과 원칙의 대장군이 마주한 훈련장",
    lines = {
      { speaker = "이각", text = "군율을 너무 죄면 병사들이 답답해하지 않겠소?" },
      { speaker = "서황", text = "규율이 분명해야 위급한 밤에 병사들이 살아 돌아오는 법이오." },
    },
  },
  [pair_key("노식", "장합")] = {
    title = "스승의 올곧은 가르침과 명장의 유연한 용병이 만난 밤",
    lines = {
      { speaker = "노식", text = "병법은 글자 안에 갇힌 것이 아니라 백성의 삶 속에서 살아 움직입니다." },
      { speaker = "장합", text = "선생의 말씀을 마음에 새겨 흔들림 없는 지휘를 펼치겠습니다." },
    },
  },
  -- P169: +10 curated encounter pairs (1,548 -> 1,558)
  [pair_key("간옹", "서황")] = {
    title = "유쾌한 농담과 엄정한 군율이 어우러진 진영의 쉼터",
    lines = {
      { speaker = "간옹", text = "장군님 표정이 너무 굳으셔서 성벽 돌보다 단단해 보입니다." },
      { speaker = "서황", text = "허허, 선생의 한마디 덕분에 오늘은 어깨에 힘을 조금 빼겠소." },
    },
  },
  [pair_key("곽사", "장합")] = {
    title = "거친 서량의 무장과 기민한 명장이 나눈 기병의 호흡",
    lines = {
      { speaker = "곽사", text = "적의 정면이 열릴 때까지 참고 기다리는 일은 영 체질에 안 맞소!" },
      { speaker = "장합", text = "한 번 참은 뒤 내리치는 일격이 열 번 서두른 돌격보다 매서운 법이지요." },
    },
  },
  [pair_key("괴량", "황개")] = {
    title = "형주의 지혜와 강동 노장이 나눈 물길 방비의 대화",
    lines = {
      { speaker = "괴량", text = "강변의 민심을 얻어 두면 적선의 움직임이 먼저 귀에 들어옵니다." },
      { speaker = "황개", text = "백성의 눈과 귀가 가장 정확한 정찰대라는 말씀, 옳소이다!" },
    },
  },
  [pair_key("괴월", "황충")] = {
    title = "치밀한 모략과 백발 명궁이 맞춘 성문 방어의 시점",
    lines = {
      { speaker = "괴월", text = "성벽 위에서 적의 지휘관이 모습을 드러내는 순간을 놓치지 마십시오." },
      { speaker = "황충", text = "그 찰나가 오면 이 노장의 화살은 바람보다 빠르게 날아갈 것이오!" },
    },
  },
  [pair_key("마속", "서황")] = {
    title = "병법의 이론과 엄정한 실전이 교차한 연무장의 교훈",
    lines = {
      { speaker = "마속", text = "장군의 방진은 병법서에서 읽은 어느 진형보다 단정하군요." },
      { speaker = "서황", text = "책 위의 글자는 거름일 뿐, 병사의 발걸음으로 다시 써야 진짜가 됩니다." },
    },
  },
  [pair_key("맹획", "마대")] = {
    title = "남만의 호걸과 서량의 기병이 겨룬 거친 들판의 담력",
    lines = {
      { speaker = "맹획", text = "말을 타고 산길을 누비는 솜씨라면 남만 전사들도 지지 않지!" },
      { speaker = "마대", text = "좋소! 서량과 남만의 자존심을 걸고 시원하게 한 번 달려 봅시다!" },
    },
  },
  [pair_key("한복", "서황")] = {
    title = "기주의 태수와 원칙의 대장군이 나눈 창고와 경계",
    lines = {
      { speaker = "한복", text = "성안의 곡식 창고가 넉넉해야 백성들이 밤에 잠을 이루는 법이지요." },
      { speaker = "서황", text = "창고를 지키는 성문이 튼튼하면 백성의 웃음도 오래갈 것입니다." },
    },
  },
  [pair_key("한수", "황충")] = {
    title = "변경의 노장과 익주의 백발 명궁이 나눈 세월의 공감",
    lines = {
      { speaker = "한수", text = "오랜 풍상을 겪은 두 노장이 아직도 전선을 지키는구려." },
      { speaker = "황충", text = "허허, 활시위를 당길 힘이 남아 있는 한 물러설 생각은 없소!" },
    },
  },
  [pair_key("황조", "조운")] = {
    title = "강하의 수성과 상산 장수가 나눈 물길의 경계",
    lines = {
      { speaker = "황조", text = "넓은 강을 건너는 적은 반드시 물살 앞에서 속도가 느려집니다." },
      { speaker = "조운", text = "그 짧은 틈에 방비의 그물을 펼치면 어떤 기습도 막아 낼 수 있겠소." },
    },
  },
  [pair_key("장포", "황개")] = {
    title = "젊은 맹장의 열정과 강동 노장의 든든한 격려",
    lines = {
      { speaker = "장포", text = "노장군께서 지키신 전장의 기백을 꼭 닮고 싶습니다!" },
      { speaker = "황개", text = "기세는 이미 충분하니 차분히 숨을 고르는 법만 익히면 훌륭한 명장이 되리라!" },
    },
  },
  -- P171: +10 curated encounter pairs (1,558 -> 1,568)
  [pair_key("유장", "서황")] = {
    title = "유순한 익주 목과 엄정한 군율이 나눈 성문 수비의 뜻",
    lines = {
      { speaker = "유장", text = "성안 백성들이 놀라지 않게 조용히 방비를 다져 주면 고맙겠소." },
      { speaker = "서황", text = "규율이 선 군대는 소란을 피우지 않고도 든든히 성문을 지키는 법이지요." },
    },
  },
  [pair_key("이엄", "황개")] = {
    title = "익주의 수성과 강동 노장이 나눈 보급과 방패의 약조",
    lines = {
      { speaker = "이엄", text = "전선으로 향하는 화살과 군량 수레는 언제든 차질이 없을 것이오." },
      { speaker = "황개", text = "정방 공이 뒤를 든든히 받쳐 주니 이 노장의 방패도 한층 힘차구려!" },
    },
  },
  [pair_key("장익", "황충")] = {
    title = "엄정한 진법의 장수와 백발 명궁이 맞춘 성벽의 호흡",
    lines = {
      { speaker = "장익", text = "앞줄의 방패진이 흔들리지 않게 버텨 낼 테니 마음 놓고 쏘시오." },
      { speaker = "황충", text = "백발 노장이 가장 좋아하는 대열이구려! 명중으로 보답하겠소!" },
    },
  },
  [pair_key("장임", "장합")] = {
    title = "익주 협곡의 수문장과 기민한 명장이 벌인 지형 문답",
    lines = {
      { speaker = "장임", text = "이 좁은 산길에서는 단 한 치의 방심도 치명적인 화를 부르오." },
      { speaker = "장합", text = "그만큼 지형을 읽은 자가 전장의 주인이 된다는 뜻이겠군요." },
    },
  },
  [pair_key("장제", "감녕")] = {
    title = "서량의 노장과 강동의 쾌걸이 나눈 전장의 담력",
    lines = {
      { speaker = "장제", text = "젊은 장수의 방울 소리에서 옛 시절의 거친 기백이 느껴지는구려." },
      { speaker = "감녕", text = "하하, 노장군의 묵직한 눈빛 역시 아직도 시퍼렇게 살아 계십니다!" },
    },
  },
  [pair_key("초선", "서황")] = {
    title = "고요한 용기와 엄정한 규율이 나눈 평온의 기원",
    lines = {
      { speaker = "초선", text = "성벽 위에서 밤을 지새우는 병사들께 따뜻한 차를 보내고 싶습니다." },
      { speaker = "서황", text = "소저의 세심한 온기가 어떤 격려보다 큰 힘이 될 것입니다." },
    },
  },
  [pair_key("태사자", "마대")] = {
    title = "동래의 신궁과 서량의 기병이 겨룬 마상 궁술의 호흡",
    lines = {
      { speaker = "태사자", text = "달리는 말 위에서 흔들림 없이 활시위를 당기는 것이 묘미지요!" },
      { speaker = "마대", text = "좋소! 서량에서 길들인 말과 한 번 멋지게 나란히 달려 봅시다!" },
    },
  },
  [pair_key("하후패", "황개")] = {
    title = "젊은 선봉장과 강동 노장이 나눈 무인의 예우",
    lines = {
      { speaker = "하후패", text = "오랜 세월 전선을 지키신 노장군께 한 수 배우고 싶었습니다." },
      { speaker = "황개", text = "패기와 신의가 함께하니 머지않아 큰 장수로 성장하겠구려!" },
    },
  },
  [pair_key("한당", "장합")] = {
    title = "강동의 노장과 북방의 명장이 논한 수륙의 균형",
    lines = {
      { speaker = "한당", text = "물 위에서 오래 버티는 군대는 쉽게 흔들리지 않는 법이오." },
      { speaker = "장합", text = "그 단단한 수군이 육상 기병과 호흡을 맞추면 더없이 완벽하지요." },
    },
  },
  [pair_key("왕윤", "조운")] = {
    title = "충절의 대신과 상산 장수가 나눈 나라의 기둥",
    lines = {
      { speaker = "왕윤", text = "난세가 깊어질수록 바른 뜻을 지키는 장수의 이름이 빛나는 법입니다." },
      { speaker = "조운", text = "대신께서 세우신 신의에 부끄럽지 않도록 끝까지 성문을 지키겠소." },
    },
  },
  -- P173: +10 curated encounter pairs (1,568 -> 1,578)
  [pair_key("능통", "황충")] = {
    title = "강동의 쾌걸과 백발 명궁이 주고받은 시원한 격려",
    lines = {
      { speaker = "능통", text = "배 위에서 적의 깃발을 단숨에 꺾어 보이시는 솜씨가 대단합니다!" },
      { speaker = "황충", text = "허허, 자네의 날쌘 창끝이 앞을 열어 준 덕분이지!" },
    },
  },
  [pair_key("동윤", "장합")] = {
    title = "곧은 직언의 문관과 유연한 명장이 나눈 법도의 무게",
    lines = {
      { speaker = "동윤", text = "전쟁을 이기는 힘만큼이나 나라의 기강을 바로 세우는 일이 중요합니다." },
      { speaker = "장합", text = "휴소 공의 반듯한 직언이 있기에 장수들도 갈 길을 잃지 않지요." },
    },
  },
  [pair_key("미축", "황개")] = {
    title = "든든한 보급과 백전노장의 방패가 이룬 신뢰의 술잔",
    lines = {
      { speaker = "미축", text = "노장군께서 지키시는 성채에는 언제든 양곡을 먼저 보내겠습니다." },
      { speaker = "황개", text = "자중 공의 따뜻한 배려 덕분에 병사들이 배부르게 웃으며 싸우구려!" },
    },
  },
  [pair_key("양수", "조운")] = {
    title = "예리한 재치와 올곧은 창술이 마주한 담담한 대화",
    lines = {
      { speaker = "양수", text = "장군의 행보에는 군더더기 없는 명쾌함이 담겨 있군요." },
      { speaker = "조운", text = "마음이 곧으면 길도 복잡해 보이지 않는 법이라 믿소." },
    },
  },
  [pair_key("왕랑", "서황")] = {
    title = "고전의 논객과 원칙의 대장군이 나눈 문무의 조화",
    lines = {
      { speaker = "왕랑", text = "예법으로 마음을 얻으면 칼날을 쓰지 않고도 평안을 지킬 수 있지요." },
      { speaker = "서황", text = "그 평온을 함부로 깨뜨리려는 이들을 막는 것이 내 군율의 몫이오." },
    },
  },
  [pair_key("원술", "장합")] = {
    title = "화려한 위세와 실리적 용병이 교차한 전선의 문답",
    lines = {
      { speaker = "원술", text = "명문의 위엄과 넉넉한 재력만 있으면 천하는 절로 따르기 마련이오!" },
      { speaker = "장합", text = "깃발의 화려함보다 병사의 대열과 보급의 탄탄함이 승패를 가릅니다." },
    },
  },
  [pair_key("유기", "황개")] = {
    title = "온화한 형주의 공자와 강동 노장이 나눈 강변의 소망",
    lines = {
      { speaker = "유기", text = "이 넓은 강변이 피가 아니라 곡식과 웃음으로 가득했으면 좋겠소." },
      { speaker = "황개", text = "그날이 하루빨리 오도록 이 노장의 방패를 놓지 않겠소이다." },
    },
  },
  [pair_key("유선", "서황")] = {
    title = "후주에게 건네는 대장군의 변함없는 성문 수호의 약속",
    lines = {
      { speaker = "유선", text = "백성들이 고단하지 않도록 성안의 질서를 잘 살펴 주시오." },
      { speaker = "서황", text = "엄정한 규율과 따뜻한 배려로 백성의 평온을 굳건히 지키겠습니다." },
    },
  },
  [pair_key("유언", "장합")] = {
    title = "서촉의 높은 관문을 두고 나눈 수비와 선회의 대화",
    lines = {
      { speaker = "유언", text = "산맥이 높아도 바깥의 바람이 스며들 틈을 막아야 하지요." },
      { speaker = "장합", text = "관문 안팎의 연락 봉화를 정비하면 어떤 기습에도 먼저 대응할 수 있습니다." },
    },
  },
  [pair_key("황보숭", "조운")] = {
    title = "한실의 노장과 상산 장수가 나눈 세대를 이은 충의",
    lines = {
      { speaker = "황보숭", text = "젊은 장수의 맑은 기백을 보니 지난 세월의 고생이 보람차구려." },
      { speaker = "조운", text = "노장군께서 지켜 내신 의리를 끝까지 이어 가겠습니다!" },
    },
  },
  -- P175: +10 curated encounter pairs (1,578 -> 1,588)
  [pair_key("감택", "서황")] = {
    title = "강동의 정확한 셈법과 대장군의 반듯한 군율",
    lines = {
      { speaker = "감택", text = "군량과 화살의 수송 일정을 날짜별로 맞추어 두었습니다." },
      { speaker = "서황", text = "덕윤 공의 정교한 장부가 성벽의 방패만큼이나 든든하구려." },
    },
  },
  [pair_key("공손찬", "황개")] = {
    title = "북방의 백마 장수와 강동 노장이 나눈 변경의 바람",
    lines = {
      { speaker = "공손찬", text = "변경의 거친 적들도 빠른 기병 앞에서는 쉽게 흩어지는 법이지요." },
      { speaker = "황개", text = "그 기세 뒤에 묵직한 방어선을 세워 두면 어떤 반격도 막아 낼 수 있소." },
    },
  },
  [pair_key("곽회", "황충")] = {
    title = "신중한 서량 방비와 백발 명궁이 나눈 수성의 비결",
    lines = {
      { speaker = "곽회", text = "적의 기세가 가장 높은 때는 성문 위에서 침착히 받아내야 합니다." },
      { speaker = "황충", text = "그때 이 노장이 적장의 깃발을 먼저 꺾어 놓겠소!" },
    },
  },
  [pair_key("관평", "장합")] = {
    title = "차분한 청년 장수와 노련한 명장이 나눈 진퇴의 묘미",
    lines = {
      { speaker = "관평", text = "선배님의 대열 전환은 물이 흐르듯 막힘이 없군요." },
      { speaker = "장합", text = "상황에 얽매이지 않고 길을 찾으면 자네도 더 큰 장수가 될 것이오." },
    },
  },
  [pair_key("관흥", "황개")] = {
    title = "젊은 촉한 장수와 강동 노장이 나눈 불타는 기백",
    lines = {
      { speaker = "관흥", text = "노장군님의 호쾌한 기상을 전장에서 직접 보고 싶었습니다!" },
      { speaker = "황개", text = "허허, 자네 창끝의 열기도 내 젊은 시절 못지않게 매섭구려!" },
    },
  },
  [pair_key("진군", "마대")] = {
    title = "공정한 법도와 서량 기병이 나눈 포상과 신의",
    lines = {
      { speaker = "진군", text = "변방에서 애쓴 병사들의 공적도 한 줄 빠짐없이 기록해 두겠습니다." },
      { speaker = "마대", text = "장문 공의 공정한 손길 덕분에 병사들의 사기가 절로 오르겠습니다." },
    },
  },
  [pair_key("채옹", "조운")] = {
    title = "맑은 거문고 가락과 상산 장수가 나눈 평화의 소망",
    lines = {
      { speaker = "채옹", text = "장군의 반듯한 걸음걸이에는 거친 전장을 맑히는 품격이 있군요." },
      { speaker = "조운", text = "선생의 글과 가락이 살아 있기에 저희도 지킬 것이 분명하오." },
    },
  },
  [pair_key("하후연", "감녕")] = {
    title = "질풍의 기병과 강동의 쾌걸이 벌인 호탕한 속도 겨루기",
    lines = {
      { speaker = "하후연", text = "번개처럼 달리는 속도로는 누구에게도 지고 싶지 않소!" },
      { speaker = "감녕", text = "하하, 물결을 가르는 강동 수군의 속도도 한 번 지켜보시오!" },
    },
  },
  [pair_key("화흠", "서황")] = {
    title = "청렴한 조정의 대신과 엄정한 군율이 마주한 기강의 밤",
    lines = {
      { speaker = "화흠", text = "재물을 탐하지 않고 원칙을 지켜야 백성이 군대를 믿습니다." },
      { speaker = "서황", text = "안팎의 기강이 반듯하니 어떤 흔들림에도 성문은 끄떡없지요." },
    },
  },
  [pair_key("장굉", "장합")] = {
    title = "강동의 문사와 북방의 명장이 나눈 지혜의 교류",
    lines = {
      { speaker = "장굉", text = "정돈된 제도와 유연한 용병이 만나면 나라가 크게 일어납니다." },
      { speaker = "장합", text = "자강 선생의 깊은 말씀을 전선에서도 잊지 않고 새기겠습니다." },
    },
  },
  -- P177: +10 curated encounter pairs (1,588 -> 1,598)
  [pair_key("오의", "서황")] = {
    title = "두 명장이 연무장에서 확인한 흔들림 없는 방진의 호흡",
    lines = {
      { speaker = "오의", text = "앞줄의 방패가 반듯해야 어떤 적의 돌격도 두렵지 않지요." },
      { speaker = "서황", text = "규율로 묶인 대열은 수천의 힘보다 더 단단한 법이오." },
    },
  },
  [pair_key("요화", "황개")] = {
    title = "백발을 마주한 두 노장이 나눈 오랜 전장의 회포",
    lines = {
      { speaker = "요화", text = "젊은 날의 불꽃보다 끝까지 버티는 지구력이 더 값지더군요." },
      { speaker = "황개", text = "하하, 백발 노장끼리 통하는 정이 오늘 성문을 한층 따뜻하게 하는구려!" },
    },
  },
  [pair_key("유종", "주유")] = {
    title = "형주의 어린 목과 강동의 도독이 나눈 물길의 판세",
    lines = {
      { speaker = "유종", text = "넓은 강을 두고 맞설 때 가장 먼저 살펴야 할 것이 무엇입니까?" },
      { speaker = "주유", text = "바람의 방향과 병사들의 마음, 그 둘이 맞물릴 때 승부가 갈리지요." },
    },
  },
  [pair_key("육항", "장합")] = {
    title = "젊은 지략가와 노련한 명장이 나눈 변화무쌍한 진법",
    lines = {
      { speaker = "육항", text = "적의 시선을 한곳에 묶어 두면 빈틈은 자연스레 열립니다." },
      { speaker = "장합", text = "젊은 도독의 눈이 밝으니 뒷날 천하를 뒤흔들 명장이 되겠구려." },
    },
  },
  [pair_key("이각", "조운")] = {
    title = "거친 힘과 맑은 절제가 맞부딪친 연무장의 교훈",
    lines = {
      { speaker = "이각", text = "정면으로 밀고 들어가면 웬만한 대열은 다 흩어지지 않겠소!" },
      { speaker = "조운", text = "거친 힘만으로는 흔들리지 않는 창끝을 꺾을 수 없는 법이지요." },
    },
  },
  [pair_key("장각", "황충")] = {
    title = "거친 시대의 외침과 백발 노장의 차분한 대답",
    lines = {
      { speaker = "장각", text = "지친 백성이 울부짖는 소리를 들으며 가만히 있을 수 없었소." },
      { speaker = "황충", text = "그 아픔은 알지만 질서를 지키며 달래는 길도 잊어선 안 되는 법이지." },
    },
  },
  [pair_key("제갈각", "마대")] = {
    title = "재기 발랄한 기책과 서량 척후의 침착한 조율",
    lines = {
      { speaker = "제갈각", text = "샛길로 기병을 돌려 치면 적은 미처 북조차 울리지 못할 겁니다!" },
      { speaker = "마대", text = "그 샛길의 진흙과 물길부터 살피고 오면 실패할 일이 없지요." },
    },
  },
  [pair_key("종요", "서황")] = {
    title = "법도의 문관과 원칙의 장군이 나눈 나라의 기강",
    lines = {
      { speaker = "종요", text = "장부가 맑고 공정해야 전선으로 향하는 수레도 흔들리지 않습니다." },
      { speaker = "서황", text = "원상 공의 단정한 행정 덕분에 병사들이 안심하고 성을 지킵니다." },
    },
  },
  [pair_key("주창", "황개")] = {
    title = "호탕한 두 사내가 연무장을 울리며 나눈 기백",
    lines = {
      { speaker = "주창", text = "노장군님과 함께 달리면 백 리 행군도 산책처럼 가볍겠습니다!" },
      { speaker = "황개", text = "하하, 우렁찬 목소리 덕분에 이 노장도 젊어진 기분이구려!" },
    },
  },
  [pair_key("고순", "조운")] = {
    title = "말없는 함진영과 맑은 상산 장수의 무언의 존중",
    lines = {
      { speaker = "고순", text = "화려한 말 없이도 대열로 뜻을 전하는 장수를 오래간만에 만났소." },
      { speaker = "조운", text = "고 장군의 흔들리지 않는 규율이야말로 진영의 귀감이지요." },
    },
  },
  -- P179: +10 curated encounter pairs (1,598 -> 1,608, 1,600+!)
  [pair_key("도겸", "황개")] = {
    title = "서주의 어진 태수와 강동 노장이 나눈 평온의 술잔",
    lines = {
      { speaker = "도겸", text = "올해는 비가 고르게 내려 서주 들판에 곡식이 잘 익었습니다." },
      { speaker = "황개", text = "그 귀한 추수를 지킬 수 있도록 성벽 위 눈을 크게 뜨고 있겠소!" },
    },
  },
  [pair_key("동탁", "서황")] = {
    title = "서량의 패권과 엄정한 규율이 마주 선 연무장의 대화",
    lines = {
      { speaker = "동탁", text = "거친 세상을 누르려면 두려움을 심어 주는 기세가 먼저 아닌가!" },
      { speaker = "서황", text = "두려움은 곧 등을 돌리게 하지만, 군율은 끝까지 병사를 붙잡아 두지요." },
    },
  },
  [pair_key("마등", "감녕")] = {
    title = "서량 호걸과 강동 쾌걸이 겨룬 호방한 담력",
    lines = {
      { speaker = "마등", text = "먼 변경의 바람을 맞은 사내라면 강물도 거침없이 건널 수 있소!" },
      { speaker = "감녕", text = "하하, 방울 소리와 말발굽 소리를 나란히 울리며 달려 봅시다!" },
    },
  },
  [pair_key("마량", "장합")] = {
    title = "사려 깊은 백미와 유연한 명장이 맞춘 전선의 균형",
    lines = {
      { speaker = "마량", text = "각 거점의 보급 일정을 미리 조율해 두었으니 이동이 수월할 것입니다." },
      { speaker = "장합", text = "계상 공의 꼼꼼한 손길 덕분에 기병의 행보가 한결 자유롭구려." },
    },
  },
  [pair_key("문추", "황개")] = {
    title = "하북의 용맹한 창끝과 백전노장의 묵직한 방패",
    lines = {
      { speaker = "문추", text = "강동의 늙은 방패가 내 첫 일격을 얼마나 버텨 낼지 궁금하구려!" },
      { speaker = "황개", text = "허허, 말보다 직접 부딪쳐 보아라! 노장의 팔힘은 여전하단다." },
    },
  },
  [pair_key("반장", "조운")] = {
    title = "끈질긴 추격장과 맑은 상산 장수가 나눈 기동의 원칙",
    lines = {
      { speaker = "반장", text = "적이 흐트러진 틈은 놓치지 않고 끝까지 파고들어야 하지요." },
      { speaker = "조운", text = "추격할 때일수록 매복과 퇴로를 먼저 살피는 신중함이 필요하오." },
    },
  },
  [pair_key("서서", "주유")] = {
    title = "두 맑은 지략가가 강변 정자에서 주고받은 판세의 수",
    lines = {
      { speaker = "서서", text = "강바람이 바뀌는 시각을 읽는 눈이 천하를 움직이는군요." },
      { speaker = "주유", text = "원직 선생께서도 적의 미세한 균열을 먼저 짚어 내시는구려." },
    },
  },
  [pair_key("순유", "서황")] = {
    title = "침착한 모사와 엄정한 대장군이 이룬 빈틈없는 대비",
    lines = {
      { speaker = "순유", text = "요란한 기만술에 흔들리지 않는 군대가 결국 최후에 웃습니다." },
      { speaker = "서황", text = "공달 선생의 차분한 지침 덕분에 병사들도 한층 침착합니다." },
    },
  },
  [pair_key("안량", "마대")] = {
    title = "하북의 맹장과 서량 기병이 겨룬 선봉의 기세",
    lines = {
      { speaker = "안량", text = "전장의 바람을 먼저 가르는 것이 선봉 장수의 자부심이지!" },
      { speaker = "마대", text = "서량의 말발굽 역시 누구보다 빠르게 적진으로 파고들 것이오!" },
    },
  },
  [pair_key("가규", "장합")] = {
    title = "수로의 실무가와 기동 명장이 완성한 보급과 선회",
    lines = {
      { speaker = "가규", text = "강변의 운하를 터 두니 멀리 나간 기병에게도 양곡이 금방 닿습니다." },
      { speaker = "장합", text = "양도 공이 닦은 길 덕분에 장거리 선회가 한결 수월해졌구려!" },
    },
  },
  -- P181: +10 curated encounter pairs (1,608 -> 1,618)
  [pair_key("공융", "장합")] = {
    title = "학덕 높은 명사와 풍류 있는 명장이 나눈 예법과 병법",
    lines = {
      { speaker = "공융", text = "칼을 든 장수라도 고전의 뜻을 알면 함부로 피를 흘리지 않지요." },
      { speaker = "장합", text = "선생의 맑은 말씀을 들으니 전선의 마음이 한층 가라앉습니다." },
    },
  },
  [pair_key("조홍", "주유")] = {
    title = "충직한 호위장과 강동의 도독이 나눈 진영의 기백",
    lines = {
      { speaker = "조홍", text = "주군을 지키는 마음만큼은 강동과 북방이 다르지 않을 것이오." },
      { speaker = "주유", text = "그 올곧은 신의야말로 난세를 건너는 가장 굳건한 등불이지요." },
    },
  },
  [pair_key("종회", "황개")] = {
    title = "예리한 젊은 장수와 강동 노장이 주고받은 패기의 문답",
    lines = {
      { speaker = "종회", text = "기발한 한 수면 오랜 대치도 단번에 끝낼 수 있지 않겠습니까?" },
      { speaker = "황개", text = "기책이 아무리 빛나도 병사의 발걸음을 살피는 연륜이 받쳐 주어야 하오." },
    },
  },
  [pair_key("채모", "방덕")] = {
    title = "형주의 수군장과 서량의 백마장군이 논한 강변 방어",
    lines = {
      { speaker = "채모", text = "물길을 등지고 서면 기병의 돌격도 힘을 쓰기 어렵습니다." },
      { speaker = "방덕", text = "강변의 방비를 단단히 배워 두니 다음 전선이 한결 든든하구려." },
    },
  },
  [pair_key("축융", "장합")] = {
    title = "남만의 거침없는 비도와 유연한 선회가 맞선 연무장",
    lines = {
      { speaker = "축융", text = "눈 깜짝할 사이에 날아가는 내 비도를 피해 볼 수 있겠느냐!" },
      { speaker = "장합", text = "거센 바람도 결을 읽어 내면 가볍게 비켜 갈 수 있는 법이지요." },
    },
  },
  [pair_key("한당", "조운")] = {
    title = "강동의 성실한 노장과 상산 장수가 나눈 변함없는 신의",
    lines = {
      { speaker = "한당", text = "세월이 흘러도 제 자리를 비우지 않는 장수는 언제나 믿음직하구려." },
      { speaker = "조운", text = "노장군의 묵묵한 헌신이야말로 젊은 장수들이 닮아야 할 모습이지요." },
    },
  },
  [pair_key("한복", "주유")] = {
    title = "기주의 태수와 강동의 도독이 나눈 물자와 평안의 뜻",
    lines = {
      { speaker = "한복", text = "싸움을 줄이고 고을의 곡식을 지키는 길이 가장 복된 길입니다." },
      { speaker = "주유", text = "그 평온을 지켜 내기 위해서라도 강변의 방비는 늦추지 말아야 하오." },
    },
  },
  [pair_key("화타", "서황")] = {
    title = "엄정한 군율의 대장군을 진맥하는 신의의 차분한 손길",
    lines = {
      { speaker = "화타", text = "밤샘 순찰이 잦으시니 장군의 어깨 근육부터 먼저 푸셔야 합니다." },
      { speaker = "서황", text = "신의의 눈에는 갑옷 속 피로까지 다 보이니 순순히 쉬어야겠구려." },
    },
  },
  [pair_key("황조", "황충")] = {
    title = "강하의 수성과 익주의 백발 명궁이 맞춘 성벽의 호흡",
    lines = {
      { speaker = "황조", text = "안개 낀 강물 너머 적선이 다가오면 활로 신호를 보내 주시오." },
      { speaker = "황충", text = "허허, 적선의 돛대를 먼저 꺾어 놓아 가까이 오지도 못하게 하겠소!" },
    },
  },
  [pair_key("장임", "황충")] = {
    title = "익주의 두 명장이 협곡 성문에서 나눈 깊은 무인의 정",
    lines = {
      { speaker = "장임", text = "산길의 바람이 차가우니 노장군께서도 몸을 잘 챙기십시오." },
      { speaker = "황충", text = "장 장군과 함께 성문을 지키니 천 군이 몰려와도 든든하구려!" },
    },
  },
  -- P183: +10 curated encounter pairs (1,618 -> 1,628)
  [pair_key("유선", "황개")] = {
    title = "후주에게 건네는 백전노장의 소박하고 묵직한 충고",
    lines = {
      { speaker = "유선", text = "오랜 세월 강산을 지켜 오신 노장군의 말씀이라면 깊이 새기겠습니다." },
      { speaker = "황개", text = "화려한 말보다 백성의 배고픔을 먼저 살피는 군주가 가장 강한 법이지요." },
    },
  },
  [pair_key("유언", "서황")] = {
    title = "서촉의 높은 관문을 두고 나눈 엄정한 수비의 원칙",
    lines = {
      { speaker = "유언", text = "산세가 험하니 적은 병력으로도 능히 대군을 막아 낼 수 있지요." },
      { speaker = "서황", text = "지형을 믿고 경계를 늦추면 작은 틈이 큰 화근이 되는 법입니다." },
    },
  },
  [pair_key("장수", "장합")] = {
    title = "날카로운 창끝과 기민한 선회가 어우러진 야전의 문답",
    lines = {
      { speaker = "장수", text = "기습의 묘미는 적이 방향을 바꿀 틈을 주지 않는 데 있지요." },
      { speaker = "장합", text = "그 순간 측면으로 우회하면 적진의 중심이 스스로 무너지는 법이오." },
    },
  },
  [pair_key("장제", "주유")] = {
    title = "서량의 노장과 강동 도독이 나눈 보급과 바람의 대화",
    lines = {
      { speaker = "장제", text = "먼 행군일수록 수레와 군량을 아껴 두어야 끝까지 버티지요." },
      { speaker = "주유", text = "탄탄한 내실 위에서 바람을 타면 어떤 대군도 흔들 수 있습니다." },
    },
  },
  [pair_key("전풍", "황개")] = {
    title = "직언의 모사와 백전노장이 나눈 꺾이지 않는 충절",
    lines = {
      { speaker = "전풍", text = "듣기 싫은 간언을 멈추는 순간 나라는 길을 잃기 마련입니다." },
      { speaker = "황개", text = "바른 말을 아끼지 않는 신하가 남아 있어야 장수의 칼끝도 맑지요." },
    },
  },
  [pair_key("정욱", "조운")] = {
    title = "단호한 전략가와 맑은 상산 장수가 나눈 결단의 무게",
    lines = {
      { speaker = "정욱", text = "전장에서는 때로 차가운 결단이 수많은 병사를 구해 냅니다." },
      { speaker = "조운", text = "그 결단 속에서도 백성을 향한 연민만큼은 잃지 않아야지요." },
    },
  },
  [pair_key("제갈근", "장합")] = {
    title = "성실한 사신과 유연한 명장이 나눈 신의와 변화의 조화",
    lines = {
      { speaker = "제갈근", text = "말의 진심이 닿아야 닫혀 있던 성문도 스스로 열리는 법입니다." },
      { speaker = "장합", text = "그 온화한 신의가 전선의 피를 줄이는 가장 귀한 힘이구려." },
    },
  },
  [pair_key("조식", "조운")] = {
    title = "젊은 시인의 붓끝과 상산 장수의 올곧은 창끝",
    lines = {
      { speaker = "조식", text = "난세 속에서도 흔들리지 않는 장군의 기개를 글로 남기고 싶소." },
      { speaker = "조운", text = "제 이름보다 백성들이 평안히 웃는 날이 기억되기를 바랄 뿐이오." },
    },
  },
  [pair_key("조창", "황개")] = {
    title = "황수아의 패기와 강동 노장의 묵직한 한마디",
    lines = {
      { speaker = "조창", text = "거침없이 밀고 나가는 기병의 힘이 최고 아니겠습니까!" },
      { speaker = "황개", text = "뜨거운 피는 좋으나 때로 한 걸음 멈추어 보는 지혜도 잊지 말게나." },
    },
  },
  [pair_key("조홍", "방덕")] = {
    title = "호위장의 충심과 백마장군의 결기가 마주한 성벽",
    lines = {
      { speaker = "조홍", text = "끝까지 맡은 전선을 버리지 않는 장수는 어디서나 귀한 법이오." },
      { speaker = "방덕", text = "두 걸음 물러설 생각은 애초에 없으니 마음 놓고 뒤를 맡기시오." },
    },
  },
  -- P185: +10 curated encounter pairs (1,628 -> 1,638)
  [pair_key("마속", "황개")] = {
    title = "젊은 병법가와 백전노장이 산길 초소에서 나눈 문답",
    lines = {
      { speaker = "마속", text = "진법서에는 높은 곳이 유리하다 적혀 있으니 먼저 올라가야 합니다." },
      { speaker = "황개", text = "물과 길이 끊긴 봉우리는 군대의 무덤이 되기 십상이란 걸 명심하게." },
    },
  },
  [pair_key("맹획", "장합")] = {
    title = "남만의 거친 돌격과 기민한 선회가 맞닿은 산악 연무",
    lines = {
      { speaker = "맹획", text = "빙빙 돌지 말고 정면으로 와서 힘껏 부딪쳐 보란 말이다!" },
      { speaker = "장합", text = "거센 힘을 흘려보내는 것도 병법의 재미니 너무 노여워 마시오." },
    },
  },
  [pair_key("사마사", "마대")] = {
    title = "냉철한 통치자와 서량 기병이 나눈 변경 정찰의 보고",
    lines = {
      { speaker = "사마사", text = "적의 움직임에서 가장 먼저 변한 징후가 무엇이었소?" },
      { speaker = "마대", text = "보급 마차가 줄고 밤사이 봉화 횟수가 배로 늘어난 것이 보였습니다." },
    },
  },
  [pair_key("사마소", "서황")] = {
    title = "치밀한 모략과 반듯한 규율이 마주 앉은 군영의 밤",
    lines = {
      { speaker = "사마소", text = "장군의 묵직한 규율이 있기에 복잡한 계책도 흔들리지 않습니다." },
      { speaker = "서황", text = "원칙을 어기지 않는 지휘가 오래가는 승리를 만드는 법이지요." },
    },
  },
  [pair_key("사섭", "조운")] = {
    title = "남쪽 변경의 어진 태수와 상산 장수가 나눈 평화의 뜻",
    lines = {
      { speaker = "사섭", text = "백성이 전쟁을 잊고 살 수 있다면 그보다 귀한 공이 없겠지요." },
      { speaker = "조운", text = "태수님의 어진 마음을 지키는 것이 저희 창끝의 본분입니다." },
    },
  },
  [pair_key("손건", "주유")] = {
    title = "정중한 사신과 강동의 도독이 나눈 동맹과 신의",
    lines = {
      { speaker = "손건", text = "작은 오해도 제때 풀어야 큰 뜻이 흔들리지 않는 법입니다." },
      { speaker = "주유", text = "공우 공의 차분한 중재가 강과 들판을 하나로 잇는구려." },
    },
  },
  [pair_key("악진", "황개")] = {
    title = "선봉의 성실한 용장과 백전노장이 나눈 땀방울의 회포",
    lines = {
      { speaker = "악진", text = "먼저 성벽에 오를 때마다 노장군께서 지켜 주신 전선이 떠오릅니다." },
      { speaker = "황개", text = "묵묵히 앞장서는 젊은 장수야말로 진영의 가장 큰 보배이지!" },
    },
  },
  [pair_key("엄안", "서황")] = {
    title = "파군의 백발 노장과 대장군이 나눈 성문 수호의 기개",
    lines = {
      { speaker = "엄안", text = "목을 내어놓을지언정 내 성문을 먼저 열어 줄 수는 없소!" },
      { speaker = "서황", text = "그 굳건한 절개가 있기에 진영의 기강이 살아 있는 것입니다." },
    },
  },
  [pair_key("우금", "감녕")] = {
    title = "엄정한 규율과 호방한 방울 소리가 마주한 연무장",
    lines = {
      { speaker = "우금", text = "출진 전에는 반드시 대열과 장비를 규율대로 점검해야 합니다." },
      { speaker = "감녕", text = "허허, 점검은 따르되 싸움이 시작되면 내 방식대로 휘몰아치겠소!" },
    },
  },
  [pair_key("진군", "장합")] = {
    title = "공정한 법도와 유연한 명장이 나눈 인재 등용의 지혜",
    lines = {
      { speaker = "진군", text = "사람마다 잘하는 자리가 다르니 공정히 살피는 눈이 중요하지요." },
      { speaker = "장합", text = "장문 공의 반듯한 제도 덕분에 인재들이 제 기량을 맘껏 펼치는구려." },
    },
  },
  -- P187: +10 curated encounter pairs (1,638 -> 1,648)
  [pair_key("간옹", "장합")] = {
    title = "여유로운 농담과 명장의 풍류가 어우러진 진영의 오후",
    lines = {
      { speaker = "간옹", text = "전장의 바람이 너무 거칠 때는 농담 한마디가 우산 노릇을 하지요." },
      { speaker = "장합", text = "하하, 선생과 이야기를 나누면 다음 작전도 유연하게 풀리는구려." },
    },
  },
  [pair_key("곽사", "황개")] = {
    title = "거친 서량의 패기와 강동 노장이 맞선 연무장의 훈계",
    lines = {
      { speaker = "곽사", text = "앞뒤 가리지 않고 들이받는 게 싸움에서 이기는 지름길 아니겠소!" },
      { speaker = "황개", text = "병사들의 등 뒤를 잊은 돌격은 곧 화근이 되는 법이니 숨을 고르게!" },
    },
  },
  [pair_key("괴량", "조운")] = {
    title = "형주의 맑은 지혜와 상산 장수가 나눈 민심의 무게",
    lines = {
      { speaker = "괴량", text = "전선보다 성안 백성들의 마음을 먼저 다독이는 것이 오래가는 길이지요." },
      { speaker = "조운", text = "자유 공의 말씀대로 창끝을 들기 전에 민심부터 살피겠소." },
    },
  },
  [pair_key("괴월", "장합")] = {
    title = "치밀한 모략과 유연한 선회가 완성한 방비의 그림",
    lines = {
      { speaker = "괴월", text = "내부의 질서가 흔들리면 바깥의 적도 금방 눈치를 채는 법입니다." },
      { speaker = "장합", text = "안쪽이 굳건하니 바깥의 기동전도 마음 놓고 펼칠 수 있겠구려." },
    },
  },
  [pair_key("노식", "서황")] = {
    title = "올곧은 스승과 엄정한 대장군이 나눈 군율의 근본",
    lines = {
      { speaker = "노식", text = "엄한 군율의 끝에는 언제나 백성을 아끼는 마음이 놓여 있어야 합니다." },
      { speaker = "서황", text = "스승님의 말씀을 가슴 깊이 새겨 흐트러짐 없이 진영을 이끌겠습니다." },
    },
  },
  [pair_key("태사자", "황충")] = {
    title = "동래의 신궁과 익주의 백발 명궁이 겨룬 백발백중",
    lines = {
      { speaker = "태사자", text = "노장군님의 흔들림 없는 시위를 가까이서 보고 싶었습니다!" },
      { speaker = "황충", text = "자네의 힘찬 활시위야말로 다음 세대를 이끌 명궁의 솜씨구려!" },
    },
  },
  [pair_key("하후패", "감녕")] = {
    title = "패기 있는 두 선봉장이 벌인 호탕한 기백의 문답",
    lines = {
      { speaker = "하후패", text = "거친 물살을 가르고 뛰어들 때 두려움은 들지 않으십니까?" },
      { speaker = "감녕", text = "하하, 방울 소리만 울리면 두려움보다 승부욕이 먼저 끓어오른다오!" },
    },
  },
  [pair_key("한수", "조운")] = {
    title = "서량의 노장과 상산 장수가 나눈 변경의 신의",
    lines = {
      { speaker = "한수", text = "거친 변경을 지나온 장수일수록 약조의 무게를 아는 법이지요." },
      { speaker = "조운", text = "한 번 맺은 신의는 어떤 바람에도 굽히지 않을 것이오." },
    },
  },
  [pair_key("화흠", "주유")] = {
    title = "청렴한 조정의 대신과 강동의 도독이 나눈 나라의 품격",
    lines = {
      { speaker = "화흠", text = "예법과 청렴이 살아 있어야 백성들이 나라를 믿고 따르는 법입니다." },
      { speaker = "주유", text = "자어 공의 단정한 풍모가 강동의 기강을 더욱 맑게 빛내는구려." },
    },
  },
  [pair_key("원술", "서황")] = {
    title = "명문의 위엄과 엄정한 군율이 마주한 진영의 대화",
    lines = {
      { speaker = "원술", text = "크고 화려한 군기를 세워야 주변의 제후들이 고개를 숙이는 법이오!" },
      { speaker = "서황", text = "화려한 깃발보다 규율을 지키는 정예 병사 한 명이 더 든든합니다." },
    },
  },
  -- P189: +10 curated encounter pairs (1,648 -> 1,658)
  [pair_key("유장", "장합")] = {
    title = "익주의 평온한 들판과 명장의 유연한 방비론",
    lines = {
      { speaker = "유장", text = "성안에서 피를 흘리지 않고 지낼 방법만 있다면 무엇이든 듣고 싶소." },
      { speaker = "장합", text = "먼저 요충지의 길을 다듬어 두면 적이 쉽게 넘보지 못하는 법이지요." },
    },
  },
  [pair_key("이각", "감녕")] = {
    title = "거친 서량의 무장과 강동의 쾌걸이 나눈 호쾌한 담력",
    lines = {
      { speaker = "이각", text = "큰 소리 한 번에 적진이 움츠러드는 맛이 일품 아니겠소!" },
      { speaker = "감녕", text = "하하, 방울 소리와 함께 뛰어들어 누가 먼저 깃발을 뽑나 겨뤄 봅시다!" },
    },
  },
  [pair_key("이엄", "조운")] = {
    title = "치밀한 수성과 맑은 신의가 맞닿은 최전선의 약조",
    lines = {
      { speaker = "이엄", text = "전선으로 향하는 보급 수레와 화살은 한 치도 늦추지 않겠습니다." },
      { speaker = "조운", text = "정방 공이 뒤를 굳건히 지켜 주니 앞선 창끝이 한층 가볍구려." },
    },
  },
  [pair_key("장각", "장합")] = {
    title = "들판의 함성과 명장의 차분한 시선이 교차한 길목",
    lines = {
      { speaker = "장각", text = "굶주린 백성을 외면한 질서라면 언젠가 흔들리기 마련이지요." },
      { speaker = "장합", text = "그렇기에 무너뜨리는 힘보다 다시 세우는 지혜가 더 귀한 법이오." },
    },
  },
  [pair_key("장굉", "서황")] = {
    title = "반듯한 문사의 제도론과 엄정한 대장군의 규율",
    lines = {
      { speaker = "장굉", text = "고을의 문서가 투명해야 백성들이 마음 놓고 땀을 흘리는 법입니다." },
      { speaker = "서황", text = "전장의 군율 또한 그 투명한 신뢰 위에서 힘을 얻는 것이지요." },
    },
  },
  [pair_key("장익", "황개")] = {
    title = "성실한 진법의 장수와 강동 노장이 나눈 방패의 호흡",
    lines = {
      { speaker = "장익", text = "앞줄의 방패가 제자리를 지키는 것만으로 큰 싸움을 막아 냅니다." },
      { speaker = "황개", text = "허허, 기본을 아는 장수야말로 백만 대군 부럽지 않은 자산이지!" },
    },
  },
  [pair_key("장포", "주유")] = {
    title = "젊은 맹장의 패기와 강동 도독이 나눈 바람의 전술",
    lines = {
      { speaker = "장포", text = "거침없이 적진으로 뛰어드는 기세를 언제든 보여 드리겠소!" },
      { speaker = "주유", text = "그 뜨거운 용기를 바람과 지형에 실으면 천하가 흔들릴 것이오." },
    },
  },
  [pair_key("진궁", "서황")] = {
    title = "곧은 지략가와 원칙의 대장군이 나눈 절개의 문답",
    lines = {
      { speaker = "진궁", text = "이익보다 신의를 앞세우는 장수 곁에서는 마음이 놓입니다." },
      { speaker = "서황", text = "공대 선생처럼 바른 뜻을 지켜 주시는 분이 있기에 군율이 바로 섭니다." },
    },
  },
  [pair_key("초선", "감녕")] = {
    title = "맑은 용기와 호방한 강동 맹장이 나눈 뜻밖의 교감",
    lines = {
      { speaker = "초선", text = "거친 방울 소리 뒤에 백성을 아끼는 따뜻한 마음이 느껴집니다." },
      { speaker = "감녕", text = "허허, 소저 앞에서는 이 감흥패도 말을 조금 곱게 써야겠구려!" },
    },
  },
  [pair_key("유언", "주유")] = {
    title = "서촉의 높은 산맥과 강동의 넓은 물길이 만난 대화",
    lines = {
      { speaker = "유언", text = "산이 깊으면 바깥의 전란을 잠시라도 늦출 수 있지 않겠소." },
      { speaker = "주유", text = "강과 산이 서로를 지켜 줄 때 천하의 균형도 오래 유지되는 법이지요." },
    },
  },
  -- P191: +10 curated encounter pairs (1,658 -> 1,668)
  [pair_key("관흥", "서황")] = {
    title = "촉한의 젊은 창끝과 대장군의 반듯한 방진이 만난 연무장",
    lines = {
      { speaker = "관흥", text = "패기만으로는 뚫을 수 없는 굳건한 대열을 직접 보았습니다." },
      { speaker = "서황", text = "그 용맹에 군율까지 더해지면 천하가 우러르는 명장이 될 것이오." },
    },
  },
  [pair_key("능통", "황개")] = {
    title = "강동의 젊은 쾌걸과 백전노장이 나눈 수군의 자부심",
    lines = {
      { speaker = "능통", text = "노장군님께서 닦아 놓으신 물길 덕분에 저희가 거침없이 달립니다!" },
      { speaker = "황개", text = "하하, 다음 세대가 이리 듬직하니 강동의 앞날이 환하구려!" },
    },
  },
  [pair_key("동윤", "황충")] = {
    title = "곧은 직언의 문관과 백발 명궁이 나눈 기강의 존중",
    lines = {
      { speaker = "동윤", text = "조정의 법도를 세울 때마다 노장군의 한결같은 충절이 떠오릅니다." },
      { speaker = "황충", text = "휴소 공이 바른 길을 지켜 주시니 이 노장도 기꺼이 시위를 당기오." },
    },
  },
  [pair_key("동탁", "장합")] = {
    title = "서량의 위세와 기민한 명장이 주고받은 용병의 차이",
    lines = {
      { speaker = "동탁", text = "거대한 기세로 찍어 누르는 것이 가장 빠른 승리 아닌가?" },
      { speaker = "장합", text = "기세에 유연한 변화를 보태면 적은 반격할 틈조차 잃게 됩니다." },
    },
  },
  [pair_key("미축", "주유")] = {
    title = "든든한 보급과 강동 도독이 맞춘 동맹의 물자 흐름",
    lines = {
      { speaker = "미축", text = "강변 나루로 보낼 양곡과 비단을 차질 없이 준비해 두었습니다." },
      { speaker = "주유", text = "자중 공의 정확한 약속 덕분에 수군의 사기가 한층 높아졌구려." },
    },
  },
  [pair_key("안량", "조운")] = {
    title = "하북의 맹장과 상산 장수가 겨룬 맑은 기병의 자존심",
    lines = {
      { speaker = "안량", text = "바람처럼 달려 정면으로 부딪쳐 보는 것이 무인의 예의 아니겠소!" },
      { speaker = "조운", text = "좋소! 흔들림 없는 창끝으로 장군의 힘찬 기세를 받아내겠소!" },
    },
  },
  [pair_key("양수", "감녕")] = {
    title = "예리한 재치와 호방한 방울 소리가 어우러진 주연",
    lines = {
      { speaker = "양수", text = "장군의 방울 소리는 요란해도 그 속엔 치밀한 기습의 박자가 있군요." },
      { speaker = "감녕", text = "허허, 먹물 든 선비가 내 싸움의 결까지 꿰뚫어 보았구려!" },
    },
  },
  [pair_key("왕랑", "조운")] = {
    title = "유창한 논객과 올곧은 장수가 나눈 치세의 문답",
    lines = {
      { speaker = "왕랑", text = "백성이 전쟁을 잊고 살아가게 하려면 어떤 덕목이 먼저겠소?" },
      { speaker = "조운", text = "약조를 지키는 신의와 불필요한 피를 아끼는 마음이 먼저입니다." },
    },
  },
  [pair_key("유기", "장합")] = {
    title = "온화한 형주의 공자와 명장이 나눈 강변의 방비",
    lines = {
      { speaker = "유기", text = "백성들의 나루터가 전란에 휩쓸리지 않도록 돕고 싶습니다." },
      { speaker = "장합", text = "강변의 주요 초소와 연락선을 정비하면 큰 화를 피할 수 있습니다." },
    },
  },
  [pair_key("장제", "방덕")] = {
    title = "서량의 노장과 백마장군이 나눈 변경 사내들의 의리",
    lines = {
      { speaker = "장제", text = "변경의 거친 모래바람 속에서도 함께 버텨 온 세월이 깊구려." },
      { speaker = "방덕", text = "선배님의 신중한 지혜를 기억하며 끝까지 전선을 지키겠습니다." },
    },
  },
  -- P193: +10 curated encounter pairs (1,668 -> 1,678)
  [pair_key("감택", "장합")] = {
    title = "강동의 맑은 셈법과 명장의 기동이 맞춘 수송의 박자",
    lines = {
      { speaker = "감택", text = "우회하실 길목의 곡식과 마초 수량을 날짜별로 맞추어 두었습니다." },
      { speaker = "장합", text = "덕윤 공의 정확한 계산 덕분에 기병의 행보가 한층 가볍구려." },
    },
  },
  [pair_key("공손찬", "감녕")] = {
    title = "북방의 백마 장수와 강동의 쾌걸이 나눈 질주의 기백",
    lines = {
      { speaker = "공손찬", text = "백마가 들판을 가르는 기세라면 어떤 전선도 뚫을 수 있지요!" },
      { speaker = "감녕", text = "하하, 물살을 가르는 방울 소리와 나란히 달려 봅시다!" },
    },
  },
  [pair_key("곽회", "서황")] = {
    title = "신중한 서량 수비와 엄정한 대장군이 이룬 철벽의 성",
    lines = {
      { speaker = "곽회", text = "적이 서두를 때일수록 성벽 위에서 차분히 받아내야 합니다." },
      { speaker = "서황", text = "안팎의 규율이 단단하니 어떤 대군도 쉽게 발을 들이지 못하오." },
    },
  },
  [pair_key("관평", "주유")] = {
    title = "성실한 청년 장수와 강동의 도독이 나눈 신의의 인사",
    lines = {
      { speaker = "관평", text = "도독님의 치밀한 배치를 보며 전장의 흐름을 깊이 배웁니다." },
      { speaker = "주유", text = "차분하고 굳건한 젊은 장수니 머지않아 큰 기둥이 되겠구려." },
    },
  },
  [pair_key("채옹", "황개")] = {
    title = "거문고의 맑은 울림과 백전노장의 따뜻한 미소",
    lines = {
      { speaker = "채옹", text = "오랜 전장의 먼지 속에서도 선생의 마음은 여전히 맑으시군요." },
      { speaker = "황개", text = "허허, 밤바람 속에 울리는 선생의 가락 덕분에 피로가 싹 가시는구려!" },
    },
  },
  [pair_key("축융", "황개")] = {
    title = "남만의 불꽃 같은 기세와 강동 노장의 묵직한 방패",
    lines = {
      { speaker = "축융", text = "백발 노장의 방패가 내 비도를 막아 낼 수 있는지 두고 보마!" },
      { speaker = "황개", text = "허허, 패기가 넘치는구려! 힘껏 던져 보아라, 기꺼이 받아 주지!" },
    },
  },
  [pair_key("하후연", "주유")] = {
    title = "번개 같은 돌파와 강동의 바람이 교차한 병법 문답",
    lines = {
      { speaker = "하후연", text = "속도가 살아 있으면 적은 채 대열을 갖추지도 못하지요!" },
      { speaker = "주유", text = "그 속도에 바람과 지형까지 실으면 천하가 쉽게 무너지는 법이오." },
    },
  },
  [pair_key("한복", "감녕")] = {
    title = "온화한 기주 태수와 호방한 강동 맹장의 뜻밖의 차담",
    lines = {
      { speaker = "한복", text = "거친 싸움 속에서도 백성의 밥상을 지켜 주니 고마울 따름입니다." },
      { speaker = "감녕", text = "하하, 우리가 방울을 울리는 까닭도 결국 고을을 지키기 위함이지요!" },
    },
  },
  [pair_key("황보숭", "장합")] = {
    title = "한실의 노장과 유연한 명장이 나눈 정예의 기본기",
    lines = {
      { speaker = "황보숭", text = "수많은 전란을 지나와 보니 결국 기본을 지킨 군대가 남더군요." },
      { speaker = "장합", text = "노장군의 반듯한 가르침 위에 변화를 더해 흔들림 없이 나아가겠습니다." },
    },
  },
  [pair_key("가후", "서황")] = {
    title = "고요한 책략가와 엄정한 군율이 이룬 빈틈없는 대비",
    lines = {
      { speaker = "가후", text = "이길 싸움만 골라야 병사와 고을이 함께 오래가는 법입니다." },
      { speaker = "서황", text = "신중한 계책 뒤에 단단한 군율이 서니 어떤 적도 두렵지 않소." },
    },
  },
  -- P195: +10 curated encounter pairs (1,678 -> 1,688)
  [pair_key("오의", "황개")] = {
    title = "익주의 듬직한 진법과 강동 노장의 방패가 만난 성문",
    lines = {
      { speaker = "오의", text = "노장군님과 함께 앞줄을 맡으니 대열이 바위처럼 든든합니다." },
      { speaker = "황개", text = "허허, 기본이 반듯한 장수 덕분에 내 팔힘도 한층 가볍구려!" },
    },
  },
  [pair_key("왕윤", "장합")] = {
    title = "충절의 대신과 유연한 명장이 나눈 지혜와 명분",
    lines = {
      { speaker = "왕윤", text = "어두운 시절일수록 바른 명분을 지키는 이들이 남아 있어야 합니다." },
      { speaker = "장합", text = "그 굳건한 뜻이 전장의 장수들에게도 맑은 길잡이가 되지요." },
    },
  },
  [pair_key("요화", "마대")] = {
    title = "오랜 수성의 노장과 서량 척후가 맞춘 새벽 경계",
    lines = {
      { speaker = "요화", text = "안개 낀 새벽일수록 말발굽 소리 하나에 귀를 기울여야 합니다." },
      { speaker = "마대", text = "서량에서 익힌 정찰 눈썰미로 길목마다 먼저 살펴 두겠습니다." },
    },
  },
  [pair_key("유종", "감녕")] = {
    title = "어린 형주 목과 호방한 강동 맹장이 나눈 용기의 대화",
    lines = {
      { speaker = "유종", text = "적의 함성이 가까워지면 마음이 쉽게 흔들려 부끄럽습니다." },
      { speaker = "감녕", text = "하하, 방울 소리 울리며 앞장설 테니 안심하고 뒤를 지켜보시오!" },
    },
  },
  [pair_key("육항", "조운")] = {
    title = "젊은 도독과 상산 장수가 나눈 세대를 이은 명장의 품격",
    lines = {
      { speaker = "육항", text = "선배님의 흔들리지 않는 기상을 가까이서 뵈니 큰 영광입니다." },
      { speaker = "조운", text = "젊은 도독의 맑은 통찰이야말로 다음 시대를 밝힐 빛이구려." },
    },
  },
  [pair_key("제갈각", "감녕")] = {
    title = "예리한 기책가와 거침없는 방울 소리가 짠 기습",
    lines = {
      { speaker = "제갈각", text = "적의 눈을 동쪽으로 돌린 사이에 서쪽 포구로 뛰어들면 어떻겠소?" },
      { speaker = "감녕", text = "좋소! 그 기발한 판 위에 내 칼날로 시원하게 마침표를 찍어 주지!" },
    },
  },
  [pair_key("조창", "조운")] = {
    title = "황수아의 패기와 상산 장수의 맑은 창술이 맞선 연무장",
    lines = {
      { speaker = "조창", text = "천하에 이름난 조자룡과 한 번 힘껏 겨루어 보고 싶었소!" },
      { speaker = "조운", text = "장군의 호쾌한 기백을 예의로 받아내겠소. 힘껏 덤비시오!" },
    },
  },
  [pair_key("종요", "장합")] = {
    title = "반듯한 문관의 행정과 유연한 명장의 용병이 만난 밤",
    lines = {
      { speaker = "종요", text = "군량 수레와 문서가 반듯해야 전선도 흔들리지 않는 법이지요." },
      { speaker = "장합", text = "원상 공이 닦은 기반 덕분에 기동 부대가 한결 멀리 뻗어 갑니다." },
    },
  },
  [pair_key("주창", "서황")] = {
    title = "호탕한 도끼와 엄정한 군율이 어우러진 대열 훈련",
    lines = {
      { speaker = "주창", text = "북소리에 맞추어 발을 구르니 병사들 기백이 절로 솟구칩니다!" },
      { speaker = "서황", text = "힘찬 기운에 정돈된 규율까지 더하니 나무랄 데 없는 정예구려." },
    },
  },
  [pair_key("이각", "황개")] = {
    title = "서량의 거친 위세와 백전노장의 묵직한 훈계",
    lines = {
      { speaker = "이각", text = "힘으로 밀어붙이면 결국 다들 고개를 숙이는 법 아니오!" },
      { speaker = "황개", text = "힘만 앞세운 깃발은 오래가지 못하니 병사의 마음부터 챙기게나." },
    },
  },
  [pair_key("도겸", "강유")] = {
    title = "서주의 어진 가르침과 북벌 청년의 다짐",
    lines = {
      { speaker = "도겸", text = "백성이 평안히 밭을 갈아야 군량 창고도 마르지 않는 법이라오." },
      { speaker = "강유", text = "전장의 창날 끝에서도 그 맑은 뜻을 잊지 않고 나아가겠습니다." },
    },
  },
  [pair_key("마등", "관평")] = {
    title = "서량 맹장의 기개와 젊은 장수의 예법",
    lines = {
      { speaker = "마등", text = "말 위에서 흐트러지지 않는 등허리가 곧 장수의 품격이지!" },
      { speaker = "관평", text = "어르신께 배운 기마의 자세로 아버지 뒤를 든든히 받치겠소." },
    },
  },
  [pair_key("마량", "황개")] = {
    title = "백미의 정갈한 계책과 노장의 굳센 충의",
    lines = {
      { speaker = "마량", text = "화공 한 번에도 바람의 결을 사흘은 미리 살펴야 합니다." },
      { speaker = "황개", text = "그리 치밀한 눈을 지녔으니 이 늙은 몸이 불길 속인들 못 들어가겠나." },
    },
  },
  [pair_key("문추", "서황")] = {
    title = "하북 맹장의 기세와 절제된 방패의 대결",
    lines = {
      { speaker = "문추", text = "막기만 하는 방패 뒤에 숨어 승부를 피하려 들지 마시오!" },
      { speaker = "서황", text = "빈틈을 지킨 뒤에 내뻗는 창이 더 매서운 법을 곧 알게 되리다." },
    },
  },
  [pair_key("반장", "관흥")] = {
    title = "강동 선봉장의 호탕함과 젊은 맹장의 추격",
    lines = {
      { speaker = "반장", text = "길목을 먼저 쥔 자가 물살과 말발굽을 모두 부리는 법이오!" },
      { speaker = "관흥", text = "그 길목 너머까지 단숨에 쫓아가 정면에서 승부를 가릴 것이오." },
    },
  },
  [pair_key("서서", "강유")] = {
    title = "영천 책사의 눈빛과 후학의 깊은 물음",
    lines = {
      { speaker = "서서", text = "진법의 글귀보다 군사들이 겪는 추위와 허기를 먼저 헤아리시오." },
      { speaker = "강유", text = "선배님의 그 한마디가 백 권의 병서보다 무겁게 와 닿습니다." },
    },
  },
  [pair_key("서성", "관평")] = {
    title = "강변 목책의 수성과 침착한 야간 경계",
    lines = {
      { speaker = "서성", text = "안개 낀 밤일수록 허수아비 깃발 하나가 천 군사를 막아낸다오." },
      { speaker = "관평", text = "지형을 읽어 적의 걸음을 늦추는 솜씨가 참으로 노련하구려." },
    },
  },
  [pair_key("순유", "관흥")] = {
    title = "조용한 기책과 뜨거운 돌격 의지의 만남",
    lines = {
      { speaker = "순유", text = "서둘러 칼을 뽑기 전에 적이 물러설 좁은 길목부터 닫으십시오." },
      { speaker = "관흥", text = "치밀한 포위가 갖춰진다면 선봉에서 가장 먼저 뚫고 들어가겠소." },
    },
  },
  [pair_key("악진", "강유")] = {
    title = "선등의 노장과 총명한 청년의 공성 문답",
    lines = {
      { speaker = "악진", text = "사다리 맨 첫 칸을 밟는 발걸음에는 망설임이 없어야 하네." },
      { speaker = "강유", text = "그 담력을 본받아 바위산 성채도 끝내 넘어 보이겠습니다." },
    },
  },
  [pair_key("엄안", "능통")] = {
    title = "파촉 노장의 기개와 강동 청년의 경의",
    lines = {
      { speaker = "엄안", text = "고개를 숙이지 않는 노인의 기백도 젊은 피 못지않은 법이라네!" },
      { speaker = "능통", text = "백발을 날리며 성문을 지키시는 기세가 참으로 늠름하십니다." },
    },
  },
  [pair_key("가규", "강유")] = {
    title = "운하를 튼 행정가와 북벌 청년의 행군 문답",
    lines = {
      { speaker = "가규", text = "물길을 먼저 터 두어야 보급선도 발이 묶이지 않고 뻗어 나갑니다." },
      { speaker = "강유", text = "험준한 산길 너머에서도 그 치밀한 준비를 본받겠습니다." },
    },
  },
  [pair_key("고순", "관평")] = {
    title = "함진영의 침묵 규율과 단정한 청년 장수",
    lines = {
      { speaker = "고순", text = "장수가 말을 줄이고 앞줄에 설 때 진영의 발소리가 하나로 모이지." },
      { speaker = "관평", text = "흔들림 없는 발걸음이야말로 전장에서 가장 큰 무기가 되겠소." },
    },
  },
  [pair_key("공융", "관흥")] = {
    title = "북해 선비의 예법과 젊은 장수의 기개",
    lines = {
      { speaker = "공융", text = "칼을 휘두르는 손에도 예절의 무게가 실려야 존경을 얻는 법이오." },
      { speaker = "관흥", text = "어르신의 가르침을 새겨 전장에서도 도리를 잃지 않겠습니다." },
    },
  },
  [pair_key("조식", "강유")] = {
    title = "등불 아래 시인의 감회와 젊은 장수의 포부",
    lines = {
      { speaker = "조식", text = "어지러운 세월 속에서도 맑은 뜻만은 붓끝으로 남기고 싶구려." },
      { speaker = "강유", text = "제가 지켜 내려는 것도 그 평온한 글월이 숨 쉴 땅입니다." },
    },
  },
  [pair_key("종회", "능통")] = {
    title = "오만한 재사의 눈빛과 강동 장수의 직언",
    lines = {
      { speaker = "종회", text = "머리로 앞서 내다보지 못하는 무장은 결국 뒤처지게 마련이지." },
      { speaker = "능통", text = "현장에서 피 땀 흘려 부딪힌 감각도 책상 위 계산 못지않소!" },
    },
  },
  [pair_key("채모", "관평")] = {
    title = "형주 수군의 물길과 젊은 장수의 탐색",
    lines = {
      { speaker = "채모", text = "장강의 여울목은 해가 질 무렵 물살의 결이 달라지는 법이지." },
      { speaker = "관평", text = "그 숨은 물길까지 꿰뚫고 계시니 방비의 빈틈을 찾기 어렵겠구려." },
    },
  },
  [pair_key("한당", "관흥")] = {
    title = "강동 노장의 활시위와 패기 넘친 도전",
    lines = {
      { speaker = "한당", text = "활을 당길 때는 숨을 고르고 적의 어깨가 열리는 찰나를 기다리게." },
      { speaker = "관흥", text = "오랜 세월 갈고닦은 그 한 수, 제대로 배워 가겠습니다!" },
    },
  },
  [pair_key("한수", "강유")] = {
    title = "서량 협객의 눈빛과 젊은 장수의 통찰",
    lines = {
      { speaker = "한수", text = "거친 변방의 맹세는 종이보다 사람의 눈빛으로 가리는 법이라네." },
      { speaker = "강유", text = "어르신의 그 경험이 서쪽 변경의 풍향을 읽는 귀한 길잡이군요." },
    },
  },
  [pair_key("화타", "관평")] = {
    title = "군막의 침통과 젊은 장수의 병사 사랑",
    lines = {
      { speaker = "화타", text = "창상을 꿰매는 일보다 장병들이 찬 이슬을 피하게 하는 일이 먼저오." },
      { speaker = "관평", text = "의원님의 당부대로 야영지의 모닥불과 모포부터 다시 챙기겠습니다." },
    },
  },
  [pair_key("황조", "관흥")] = {
    title = "강하 성주의 호통과 젊은 맹장의 맞대응",
    lines = {
      { speaker = "황조", text = "내 수문 앞을 지나는 배라면 누구든 허락부터 구해야 할 것이오!" },
      { speaker = "관흥", text = "허락이 아니라 정당한 승부로 강하의 물길을 열어 보이겠소!" },
    },
  },
  [pair_key("손건", "강유")] = {
    title = "온화한 사신의 예법과 젊은 장수의 다짐",
    lines = {
      { speaker = "손건", text = "먼 길 오가는 사신의 혀끝에도 한 나라의 체통이 깃들어 있습니다." },
      { speaker = "강유", text = "칼날만큼이나 그 정중한 신의가 오랜 동맹을 지켜 주겠군요." },
    },
  },
  [pair_key("왕랑", "관평")] = {
    title = "노학자의 엄한 질문과 단정한 장수의 응답",
    lines = {
      { speaker = "왕랑", text = "젊은 장수가 천하의 대의를 그리 쉽게 입에 올려서야 되겠소?" },
      { speaker = "관평", text = "말이 아니라 흔들리지 않는 발걸음으로 제 뜻을 보여 드리겠습니다." },
    },
  },
  [pair_key("우금", "관흥")] = {
    title = "철저한 군율의 노장과 뜨거운 추격자의 대조",
    lines = {
      { speaker = "우금", text = "법도를 어겨 얻은 공적은 다음 전투의 화근이 되기 마련이라네." },
      { speaker = "관흥", text = "군율을 지키면서도 가장 빠른 창날로 승부를 가려 보이겠습니다!" },
    },
  },
  [pair_key("원술", "강유")] = {
    title = "화려한 권위욕과 담백한 충절의 마주침",
    lines = {
      { speaker = "원술", text = "가문과 격식을 갖춘 자만이 천하의 옥새를 품을 자격이 있는 법이지." },
      { speaker = "강유", text = "빈 수레처럼 요란한 권세보다 백성의 평온이 먼저일 뿐이오." },
    },
  },
  [pair_key("유선", "능통")] = {
    title = "온순한 젊은 군주와 강동 장수의 한가로운 문답",
    lines = {
      { speaker = "유선", text = "강동의 병사들은 먼 물길을 오가면서도 늘 기백이 넘치는구려." },
      { speaker = "능통", text = "신뢰를 주는 군주 아래서는 어느 병사나 웃으며 노를 젓는 법이지요." },
    },
  },
  [pair_key("장각", "관평")] = {
    title = "누런 깃발의 열기와 단정한 창술의 대면",
    lines = {
      { speaker = "장각", text = "하늘의 빛이 바뀔 때 굶주린 무리의 외침이 번개처럼 퍼진다네." },
      { speaker = "관평", text = "허황된 주술이 아니라 바른 질서로 이 땅의 눈물을 닦아야 하오." },
    },
  },
  [pair_key("장수", "관흥")] = {
    title = "완성 기습의 노련함과 젊은 맹장의 경계",
    lines = {
      { speaker = "장수", text = "밤길 야영지의 느슨한 틈이야말로 내가 가장 잘 파고드는 곳이지." },
      { speaker = "관흥", text = "오늘 밤 우리 진영의 횃불 아래서는 빈틈을 찾기 어려울 것이오." },
    },
  },
  [pair_key("전풍", "강유")] = {
    title = "강직한 간언의 책사와 후학의 깊은 경청",
    lines = {
      { speaker = "전풍", text = "듣기 좋은 아첨을 멀리하고 쓴소리를 새기는 자만이 끝까지 갑니다." },
      { speaker = "강유", text = "선배님의 서릿발 같은 조언을 잊지 않고 매사를 다시 살피겠습니다." },
    },
  },
  [pair_key("정욱", "관평")] = {
    title = "매서운 결단의 모사와 침착한 수비장의 문답",
    lines = {
      { speaker = "정욱", text = "흔들리는 성벽 안에서는 작은 망설임 하나가 성문을 열어 버린다오." },
      { speaker = "관평", text = "냉철한 판단과 굳건한 방패를 함께 갖추어 적을 물리치겠소." },
    },
  },
  [pair_key("제갈근", "관흥")] = {
    title = "온화한 형주의 가풍과 강동 사신의 설득",
    lines = {
      { speaker = "제갈근", text = "서로 칼끝을 맞대기 전에 한 번 더 서신을 나누는 편이 현명합니다." },
      { speaker = "관흥", text = "그대의 차분한 성품을 존중하니 오늘만큼은 이야기에 귀 기울이겠소." },
    },
  },
  [pair_key("괴량", "강유")] = {
    title = "형주 모사의 순리와 북벌 청년의 포부",
    lines = {
      { speaker = "괴량", text = "무리하게 몰아붙이기보다 사람의 마음이 기우는 방향을 보아야 합니다." },
      { speaker = "강유", text = "멀리 내다보는 그 침착함이 전선에서도 귀한 나침반이 되겠군요." },
    },
  },
  [pair_key("괴월", "관평")] = {
    title = "차분한 설득의 재주와 단정한 수성장의 응대",
    lines = {
      { speaker = "괴월", text = "한 마디의 치밀한 말로 성문을 열 수 있다면 굳이 피를 흘릴 필요는 없소." },
      { speaker = "관평", text = "그렇다 해도 성벽 위의 방비를 늦추지 않는 것이 장수의 도리지요." },
    },
  },
  [pair_key("노식", "관흥")] = {
    title = "노스승의 엄격한 기강과 젊은 장수의 예우",
    lines = {
      { speaker = "노식", text = "용맹이 넘칠수록 진영을 다스리는 도리와 학문을 함께 닦아야 하네." },
      { speaker = "관흥", text = "어르신께서 닦아 놓으신 바른 길을 오늘도 정성껏 따르겠습니다." },
    },
  },
  [pair_key("동탁", "강유")] = {
    title = "거친 패도의 위세와 맑은 충절의 충돌",
    lines = {
      { speaker = "동탁", text = "칼자루를 쥔 자의 말이 곧 법인 세상을 어찌 작은 글귀로 재려 하느냐!" },
      { speaker = "강유", text = "억지로 꺾은 고개는 곧바로 등을 돌리게 마련임을 잊지 마시오." },
    },
  },
  [pair_key("마속", "능통")] = {
    title = "병서를 외는 참모와 강동 맹장의 솔직한 충고",
    lines = {
      { speaker = "마속", text = "고지의 시야만 확보하면 적의 움직임을 손금 보듯 읽을 수 있소!" },
      { speaker = "능통", text = "물길과 샘터부터 챙기지 않으면 높은 산은 곧 가시덤불이 된다네." },
    },
  },
  [pair_key("맹획", "관평")] = {
    title = "남만 대왕의 호탕한 기개와 단정한 무예의 대면",
    lines = {
      { speaker = "맹획", text = "험한 정글을 버티는 힘은 책상머리 계책 따위로 꺾이지 않는다오!" },
      { speaker = "관평", text = "그대의 거침없는 용맹을 존중하니 정정당당한 승부를 겨루어 봅시다." },
    },
  },
  [pair_key("방통", "관흥")] = {
    title = "봉추의 기발한 농담과 젊은 맹장의 웃음",
    lines = {
      { speaker = "방통", text = "허허, 자네 창끝이 너무 곧아서 적이 미리 피할까 걱정이로군." },
      { speaker = "관흥", text = "선생님의 기발한 꾀를 얹어 주시면 피할 틈도 없지 않겠습니까!" },
    },
  },
  [pair_key("사마사", "강유")] = {
    title = "차가운 절제력과 끝없는 북벌 의지의 마주침",
    lines = {
      { speaker = "사마사", text = "감정을 앞세운 진격은 늘 흔들리는 방어선부터 무너뜨리는 법이지." },
      { speaker = "강유", text = "차가운 계산이 아무리 정교해도 굽히지 않는 뜻까지 막지는 못하오." },
    },
  },
  [pair_key("사마소", "능통")] = {
    title = "여유로운 미소 뒤의 계산과 직선적인 경계",
    lines = {
      { speaker = "사마소", text = "서둘러 칼을 뽑을 필요 있겠소? 때가 오면 판세는 절로 기울지." },
      { speaker = "능통", text = "빙 둘러 말하는 솜씨는 좋소만 내 창은 그런 여유를 기다리지 않네." },
    },
  },
  [pair_key("사섭", "관평")] = {
    title = "남방 현인의 온화함과 젊은 장수의 존경",
    lines = {
      { speaker = "사섭", text = "먼 남쪽 땅에서도 고을이 평안하면 장터의 노래가 끊이지 않는다오." },
      { speaker = "관평", text = "어르신처럼 백성을 아끼는 다스림이 진정한 승리임을 다시 배웁니다." },
    },
  },
  [pair_key("간옹", "강유")] = {
    title = "소탈한 농담과 젊은 장수의 굳은 결의",
    lines = {
      { speaker = "간옹", text = "어깨에 힘을 좀 빼게나, 창대도 너무 꽉 쥐면 먼저 부러지는 법이지." },
      { speaker = "강유", text = "그 여유 속에 담긴 따뜻한 뜻을 배워 진영을 돌보겠습니다." },
    },
  },
  [pair_key("곽사", "관평")] = {
    title = "거친 서량의 고함과 침착한 방패의 대면",
    lines = {
      { speaker = "곽사", text = "이 넓은 벌판에서 예의만 차리다가는 밥그릇도 뺏기는 법 아니냐!" },
      { speaker = "관평", text = "흐트러진 함성은 단정한 창끝 앞에서 금세 흩어지기 마련이지요." },
    },
  },
  [pair_key("전위", "관흥")] = {
    title = "무쇠 같은 호위장과 패기 넘친 청년의 겨룸",
    lines = {
      { speaker = "전위", text = "주군 등 뒤로 한 발짝이라도 넘보려면 내 쌍극부터 꺾어 보아라!" },
      { speaker = "관흥", text = "그 묵직한 힘에 정면으로 맞서 젊은 기개를 시험해 보이겠소!" },
    },
  },
  [pair_key("진궁", "강유")] = {
    title = "곧은 강직의 책사와 북벌 후학의 깊은 문답",
    lines = {
      { speaker = "진궁", text = "한 번 품은 의리가 꺾이면 백 번 이겨도 남는 것이 없는 법입니다." },
      { speaker = "강유", text = "선배님의 흔들림 없는 지조를 제 가슴속 등불로 삼겠습니다." },
    },
  },
  [pair_key("초선", "관평")] = {
    title = "달빛 아래 결단과 젊은 장수의 정중한 예우",
    lines = {
      { speaker = "초선", text = "칼을 든 장수만이 아니라 보이지 않는 결단도 난세를 바꾸는 법이지요." },
      { speaker = "관평", text = "그 깊은 용기를 잊지 않고 백성이 웃는 날을 앞당기겠습니다." },
    },
  },
  [pair_key("축융", "능통")] = {
    title = "남만 여장부의 불꽃과 강동 장수의 맞불",
    lines = {
      { speaker = "축융", text = "내 비도가 날아오는 방향을 보거든 피할 생각은 접어 두게나!" },
      { speaker = "능통", text = "호쾌한 기백이구려! 내 장창과 한바탕 겨루어 봅시다!" },
    },
  },
  [pair_key("태사자", "관흥")] = {
    title = "신출귀몰한 명궁과 젊은 맹장의 존경",
    lines = {
      { speaker = "태사자", text = "사나이의 이름은 흔들림 없는 신의와 정직한 승부에서 빛나는 법이지." },
      { speaker = "관흥", text = "장군님처럼 당당한 기개로 천하에 이름을 남겨 보이겠소." },
    },
  },
  [pair_key("하후패", "관평")] = {
    title = "거친 변경의 장수와 단정한 무예의 동행",
    lines = {
      { speaker = "하후패", text = "서북쪽 산길을 넘을 때는 찬바람보다 말발굽 상태를 먼저 살펴야 하오." },
      { speaker = "관평", text = "경험에서 우러난 조언 덕분에 행군 준비가 한결 든든해졌습니다." },
    },
  },
  [pair_key("한복", "강유")] = {
    title = "망설이는 기주 태수와 결연한 청년의 조언",
    lines = {
      { speaker = "한복", text = "사방에서 들려오는 함성에 어느 길로 나서야 할지 마음이 무겁구려." },
      { speaker = "강유", text = "큰 흔들림 속일수록 눈앞의 성문과 백성부터 굳건히 지키십시오." },
    },
  },
  [pair_key("화흠", "관평")] = {
    title = "정갈한 문관의 법도와 단정한 장수의 답례",
    lines = {
      { speaker = "화흠", text = "전장의 공적도 결국 조정의 맑은 기록이 뒷받침해야 오래갑니다." },
      { speaker = "관평", text = "문과 무가 서로의 자리를 지킬 때 나라의 기틀이 단단해지겠지요." },
    },
  },
  [pair_key("양수", "강유")] = {
    title = "재치 있는 문사의 눈빛과 담백한 무장의 경계",
    lines = {
      { speaker = "양수", text = "조정의 속내를 읽는 데는 긴 글보다 작은 낌새 하나면 충분합니다." },
      { speaker = "강유", text = "지나친 총명이 스스로의 발목을 잡지 않도록 조심하시구려." },
    },
  },
  [pair_key("엄안", "관평")] = {
    title = "백발 노장의 기백과 단정한 청년의 예법",
    lines = {
      { speaker = "엄안", text = "굽힐 줄 모르는 허리와 맑은 눈빛이 있다면 나이는 숫자일 뿐이지!" },
      { speaker = "관평", text = "어르신처럼 의연하게 성문을 지키는 법을 오늘도 배웁니다." },
    },
  },
  [pair_key("유기", "관흥")] = {
    title = "온화한 형주 후계자와 패기 넘친 청년의 다짐",
    lines = {
      { speaker = "유기", text = "거친 물살 속에서도 백성들이 기댈 수 있는 언덕을 지키고 싶소." },
      { speaker = "관흥", text = "그 선한 뜻을 지키는 방패와 창이 되어 함께 나아가겠습니다." },
    },
  },
  [pair_key("유장", "강유")] = {
    title = "온순한 촉주의 탄식과 결연한 청년의 진언",
    lines = {
      { speaker = "유장", text = "험준한 산세가 지켜 주는 평화를 굳이 깨뜨리고 싶지는 않구려." },
      { speaker = "강유", text = "높은 산도 대비 없이 두면 비바람에 무너지기 마련이옵니다." },
    },
  },
  [pair_key("유종", "관평")] = {
    title = "조심스러운 선택과 묵직한 신의의 문답",
    lines = {
      { speaker = "유종", text = "큰 군세 앞에서 망설이지 않을 사람이 어디 그리 많겠습니까." },
      { speaker = "관평", text = "두려움이 커도 지켜야 할 약속의 무게는 가벼워지지 않는 법이지요." },
    },
  },
  [pair_key("이엄", "관흥")] = {
    title = "치밀한 보급 장수와 뜨거운 선봉장의 만남",
    lines = {
      { speaker = "이엄", text = "수레 한 대가 늦으면 앞선 기병 백 명이 말라 버리는 법이오." },
      { speaker = "관흥", text = "장군께서 뒤를 든든히 받쳐 주시니 선봉의 창도 더욱 거침없구려!" },
    },
  },
  [pair_key("장굉", "강유")] = {
    title = "강동 노학자의 필력과 후학의 깊은 존경",
    lines = {
      { speaker = "장굉", text = "칼로 세운 질서를 오래 붙잡아 두는 것은 결국 바른 법도와 글이지요." },
      { speaker = "강유", text = "어르신의 정갈한 뜻이 이 난세의 긴 밤을 비추어 주시는군요." },
    },
  },
  [pair_key("장익", "능통")] = {
    title = "엄정한 행군 질서와 호탕한 돌격대의 대화",
    lines = {
      { speaker = "장익", text = "물러설 때 대열이 흐트러지지 않는 부대라야 진짜 정예라 부르지요." },
      { speaker = "능통", text = "내 선봉대도 앞뒤가 맞아떨어질 때 가장 매섭게 치고 들어간다네." },
    },
  },
  [pair_key("장임", "관평")] = {
    title = "서촉 명장의 묵직한 활시위와 젊은 장수의 겨룸",
    lines = {
      { speaker = "장임", text = "좁은 계곡에서는 앞뒤를 먼저 살피는 자만이 살아남는 법이라오." },
      { speaker = "관평", text = "치밀하고 곧은 충절의 무장을 만나 귀한 가르침을 얻어 갑니다." },
    },
  },
  [pair_key("장포", "마속")] = {
    title = "불같은 창술과 냉철한 진법의 티격태격",
    lines = {
      { speaker = "장포", text = "눈앞의 적을 두고 종이 위 도면만 들여다보면 때를 놓치는 법이오!" },
      { speaker = "마속", text = "고함만 치고 뛰어들다 포위에 갇히면 그 기세도 쓸모없어집니다." },
    },
  },
  [pair_key("감택", "강유")] = {
    title = "치밀한 필담과 젊은 장수의 겸손한 경청",
    lines = {
      { speaker = "감택", text = "적의 의심을 흔드는 데는 칼보다 맑은 서신 한 통이 더 깊게 박힙니다." },
      { speaker = "강유", text = "거침없는 용기 뒤에도 그런 세밀한 준비가 숨어 있어야 하겠군요." },
    },
  },
  [pair_key("공손찬", "관평")] = {
    title = "백마의종의 질주와 단정한 방패의 문답",
    lines = {
      { speaker = "공손찬", text = "벌판을 흰 말로 뒤덮을 때 적의 간담이 먼저 서늘해지는 법이지!" },
      { speaker = "관평", text = "빠른 기병도 보병의 굳은 방어선과 맞물릴 때 더욱 빛나는 법이오." },
    },
  },
  [pair_key("곽회", "관흥")] = {
    title = "서북 방어선의 노련함과 패기 넘친 돌파",
    lines = {
      { speaker = "곽회", text = "험준한 산성을 지키는 자는 계절이 바뀔 때마다 보급로를 먼저 살피오." },
      { speaker = "관흥", text = "그 견고한 그물망도 정면의 창끝으로 기어코 뚫어 보이겠습니다!" },
    },
  },
  [pair_key("동윤", "능통")] = {
    title = "강직한 간언의 문관과 호쾌한 무장의 웃음",
    lines = {
      { speaker = "동윤", text = "조정의 법도가 무너지면 전장에서 피 흘리는 이들이 먼저 지치는 법입니다." },
      { speaker = "능통", text = "그렇게 뒤를 든든히 잡아 주니 나도 마음 놓고 앞줄에 설 수 있네." },
    },
  },
  [pair_key("미축", "강유")] = {
    title = "넉넉한 상재의 뒷받침과 젊은 장수의 다짐",
    lines = {
      { speaker = "미축", text = "먼 길 떠나는 장수의 등 뒤에는 늘 마르지 않는 곡식 수레가 있어야지요." },
      { speaker = "강유", text = "선배님의 헌신을 잊지 않고 반드시 승전보로 보답하겠습니다." },
    },
  },
  [pair_key("악진", "관평")] = {
    title = "선등의 노장과 침착한 청년의 성벽 문답",
    lines = {
      { speaker = "악진", text = "사다리 끝에서 망설이는 순간 화살비가 등 뒤로 쏟아지는 법이라네." },
      { speaker = "관평", text = "과연 선봉에 서시던 노장다운 담력이십니다. 깊이 새겨 두겠습니다." },
    },
  },
  [pair_key("안량", "관흥")] = {
    title = "하북 맹장의 위세와 젊은 선봉의 정면 맞대결",
    lines = {
      { speaker = "안량", text = "전장에 나선 이상 물러설 길부터 찾는 겁쟁이는 상대하지 않는다!" },
      { speaker = "관흥", text = "내 창 역시 물러서는 법을 모르니 한 치도 피하지 않고 맞서겠소!" },
    },
  },
  [pair_key("한수", "능통")] = {
    title = "변방 협객의 눈치와 강동 장수의 솔직함",
    lines = {
      { speaker = "한수", text = "서량의 바람 속에서는 어제의 벗도 내일이면 말을 돌리는 법이라네." },
      { speaker = "능통", text = "그렇다면 더더욱 오늘의 칼끝만큼은 거짓 없이 정직해야 하지 않겠소!" },
    },
  },
  [pair_key("황보숭", "강유")] = {
    title = "백전노장의 묵직한 규율과 후학의 깊은 존경",
    lines = {
      { speaker = "황보숭", text = "난세를 건너는 군대는 소란스러운 함성보다 조용한 질서를 믿어야 하네." },
      { speaker = "강유", text = "어르신께서 닦으신 그 든든한 본보기를 제 행군에도 담아 가겠습니다." },
    },
  },
  [pair_key("황조", "관평")] = {
    title = "강하 수문의 호기로운 기세와 침착한 응대",
    lines = {
      { speaker = "황조", text = "장강의 물살은 거칠고 내 성문은 바위처럼 쉽게 열리지 않는다네!" },
      { speaker = "관평", text = "지키는 기세가 매섭지만, 빈틈없는 수군으로 물길을 열어 보이겠소." },
    },
  },
  [pair_key("장제", "강유")] = {
    title = "서량 잔당의 눈치와 젊은 장수의 바른 기강",
    lines = {
      { speaker = "장제", text = "거친 벌판에서 살아남으려면 때로는 몸을 숙일 줄도 알아야 하오." },
      { speaker = "강유", text = "그러나 지켜야 할 뜻까지 꺾어 가며 얻은 안위는 오래가지 않소." },
    },
  },
  [pair_key("정욱", "관흥")] = {
    title = "매서운 지략의 노모사와 젊은 선봉장의 대면",
    lines = {
      { speaker = "정욱", text = "기백만 앞세워 성문 밖으로 뛰쳐나가면 함정에 발목이 잡힌다네." },
      { speaker = "관흥", text = "그 치밀한 덫까지 미리 살핀 뒤에 창끝을 내뻗어 보이겠소!" },
    },
  },
  [pair_key("제갈각", "강유")] = {
    title = "두 재능 있는 청년의 팽팽한 기세와 전략 문답",
    lines = {
      { speaker = "제갈각", text = "기발한 승부수를 던지지 않으면 전선은 언제나 제자리걸음이지요." },
      { speaker = "강유", text = "큰 도박일수록 돌아오는 길목과 군량부터 단단히 묶어 두어야 하오." },
    },
  },
  [pair_key("제갈근", "관평")] = {
    title = "온화한 형주의 예절과 침착한 청년의 답례",
    lines = {
      { speaker = "제갈근", text = "서로 믿음을 쌓아 둔다면 굳이 칼을 섞지 않고도 난국을 넘을 수 있습니다." },
      { speaker = "관평", text = "장군께서 지켜 주신 신의 덕분에 양쪽 진영이 한결 평온하구려." },
    },
  },
  [pair_key("조창", "강유")] = {
    title = "황수아 기병의 패기와 북벌 청년의 맞불",
    lines = {
      { speaker = "조창", text = "말 위에서 활과 창을 자유자재로 부리는 자만이 벌판의 주인이지!" },
      { speaker = "강유", text = "그 거침없는 기세에 맞서 정연한 창진으로 정면 승부를 가리겠소!" },
    },
  },
  [pair_key("종요", "관평")] = {
    title = "서예가의 정갈한 행정과 단정한 무예의 조화",
    lines = {
      { speaker = "종요", text = "붓끝이 흔들리지 않아야 관아의 명부도 맑게 유지되는 법입니다." },
      { speaker = "관평", text = "칼끝과 붓끝이 함께 반듯할 때 비로소 나라가 오래가겠지요." },
    },
  },
  [pair_key("주창", "능통")] = {
    title = "우렁찬 보병장의 호탕함과 강동 맹장의 웃음",
    lines = {
      { speaker = "주창", text = "무거운 짐도 크게 웃으며 지면 걸음이 훨씬 가벼워지는 법이오!" },
      { speaker = "능통", text = "하하, 시원한 성미구려! 내일 행군길도 자네 뒤에서 힘 좀 얻겠네." },
    },
  },
  [pair_key("진군", "강유")] = {
    title = "제도의 틀을 세우는 문관과 전선의 젊은 장수",
    lines = {
      { speaker = "진군", text = "사람의 성품과 재주를 고루 기록해 두어야 큰일을 맡길 때 실수가 없습니다." },
      { speaker = "강유", text = "조정의 맑은 제도가 뒷받침되니 전장에서도 인재를 얻기 쉽겠군요." },
    },
  },
  [pair_key("채옹", "관평")] = {
    title = "노학자의 거문고 가락과 젊은 장수의 조용한 경청",
    lines = {
      { speaker = "채옹", text = "소리가 어지러우면 마음도 함께 흔들리니 늘 맑은 가락을 잃지 말게." },
      { speaker = "관평", text = "출정 전날 밤에 듣는 이 선율 덕분에 가슴속이 한결 고요해집니다." },
    },
  },
  [pair_key("하후연", "관흥")] = {
    title = "신속한 기병 장수와 젊은 선봉의 속도 경쟁",
    lines = {
      { speaker = "하후연", text = "전장의 승부는 사흘을 달려 하루 만에 끝내는 기습에 달려 있다네!" },
      { speaker = "관흥", text = "그 번개 같은 발걸음에 뒤지지 않도록 말머리를 바짝 붙이겠소!" },
    },
  },
  [pair_key("사섭", "강유")] = {
    title = "남방의 오랜 평화와 북벌 청년의 다짐",
    lines = {
      { speaker = "사섭", text = "멀리 남쪽 교지에서도 백성들이 바라는 것은 결국 평온한 한 해라네." },
      { speaker = "강유", text = "저 역시 그 고요한 들판을 되찾고자 끝없이 길을 나서는 것입니다." },
    },
  },
  [pair_key("서서", "관평")] = {
    title = "맑은 책사의 조언과 단정한 청년의 경청",
    lines = {
      { speaker = "서서", text = "전진하는 날보다 물러설 자리를 미리 다듬는 날이 더 값진 법이지요." },
      { speaker = "관평", text = "그 차분한 시선 덕분에 오늘도 빈틈을 하나 더 메웠습니다." },
    },
  },
  [pair_key("서성", "강유")] = {
    title = "강변 목책의 수성술과 북벌 장수의 응시",
    lines = {
      { speaker = "서성", text = "물안개 속에 세운 가짜 성벽 하나도 적의 발걸음을 하룻밤은 묶어 두지요." },
      { speaker = "강유", text = "지형의 숨결까지 전술로 빚어내는 솜씨가 참으로 깊으시군요." },
    },
  },
  [pair_key("순유", "능통")] = {
    title = "말수 적은 기책과 직선적인 돌격의 호흡",
    lines = {
      { speaker = "순유", text = "앞에서 크게 흔들지 않아도 조용히 퇴로를 닫으면 승부가 갈립니다." },
      { speaker = "능통", text = "그 틈이 열리는 찰나라면 내 창이 누구보다 먼저 닿아 보이겠네." },
    },
  },
  [pair_key("오의", "관평")] = {
    title = "노련한 본대 지휘관과 젊은 장수의 문답",
    lines = {
      { speaker = "오의", text = "화려한 선봉 뒤에 묵묵히 대열을 지켜 주는 본대가 있어야 오래갑니다." },
      { speaker = "관평", text = "어르신처럼 흔들리지 않는 중심이 곧 승리하는 군대의 기둥이지요." },
    },
  },
  [pair_key("왕윤", "관흥")] = {
    title = "노대신의 간절한 충정과 젊은 맹장의 맹세",
    lines = {
      { speaker = "왕윤", text = "어지러운 조정 안에서도 의기를 지키는 이들이 남아 있으니 희망이 있소." },
      { speaker = "관흥", text = "어르신의 그 묵직한 충정을 이어받아 흔들림 없이 앞장서겠습니다." },
    },
  },
  [pair_key("요화", "능통")] = {
    title = "노련한 선봉 정찰장과 호탕한 강동 장수",
    lines = {
      { speaker = "요화", text = "오랜 세월 전장을 누빈 눈에는 작은 흙먼지 하나도 예사로 보이지 않네." },
      { speaker = "능통", text = "그 지치지 않는 기백이야말로 젊은 장수들이 가장 본받아야 할 덕목이지!" },
    },
  },
  [pair_key("유표", "관평")] = {
    title = "형주 학문의 온기와 젊은 무장의 정중한 답례",
    lines = {
      { speaker = "유표", text = "강변의 고요한 서고에 앉아 있을 때도 바깥 바람 소리는 늘 들린다네." },
      { speaker = "관평", text = "그 평온한 학풍이 오래 남을 수 있도록 성벽을 더욱 굳건히 지키겠소." },
    },
  },
  [pair_key("육항", "강유")] = {
    title = "두 명장의 담담한 예우와 국경선의 긴장",
    lines = {
      { speaker = "육항", text = "서로 칼을 맞댄 사이라도 지켜야 할 도리만큼은 흐트러뜨리지 않는 법이지요." },
      { speaker = "강유", text = "그 맑은 품격과 치밀한 수비야말로 가장 경계해야 할 적수입니다." },
    },
  },
  [pair_key("이각", "관평")] = {
    title = "거친 서량의 고함과 반듯한 방패의 맞대응",
    lines = {
      { speaker = "이각", text = "힘으로 밀어붙이는 발걸음 앞에서 얌전한 규율이 무슨 소용이냐!" },
      { speaker = "관평", text = "흩어진 고함보다 단정한 방패진이 끝까지 버티는 법을 보여 주겠소." },
    },
  },
  [pair_key("가규", "관평")] = {
    title = "운하 보급의 지혜와 단정한 호위장의 답례",
    lines = {
      { speaker = "가규", text = "마른 들판에도 물길 하나만 트면 대군의 발걸음이 거침없이 나아갑니다." },
      { speaker = "관평", text = "후방에서 길을 열어 주시니 전선에서도 흔들림 없이 싸울 수 있구려." },
    },
  },
  [pair_key("고순", "강유")] = {
    title = "함진영의 침묵 규율과 북벌 청년의 깊은 경의",
    lines = {
      { speaker = "고순", text = "소리쳐 달려가는 병사보다 발맞추어 걷는 병사가 끝까지 남는 법이네." },
      { speaker = "강유", text = "그 서릿발 같은 절제가 제 행군에도 큰 본보기가 되겠습니다." },
    },
  },
  [pair_key("공융", "관평")] = {
    title = "북해 학당의 예법과 젊은 장수의 반듯한 몸가짐",
    lines = {
      { speaker = "공융", text = "어지러운 세상일수록 장수가 지키는 예의가 백성의 희망이 됩니다." },
      { speaker = "관평", text = "칼끝을 닦기 전에 마음의 도리부터 바로 세우겠습니다." },
    },
  },
  [pair_key("도겸", "능통")] = {
    title = "서주의 어진 가르침과 강동 청년의 호탕한 약속",
    lines = {
      { speaker = "도겸", text = "한 해의 곡식을 거둘 때까지 고을이 평안하기만을 바랄 뿐이라오." },
      { speaker = "능통", text = "어르신의 그 맑은 뜻이 꺾이지 않도록 강변 물길을 굳게 지키겠소!" },
    },
  },
  [pair_key("마등", "관흥")] = {
    title = "서량 맹장의 기개와 젊은 선봉의 힘찬 호응",
    lines = {
      { speaker = "마등", text = "바람을 마주 보고 달리는 말이야말로 진짜 명마라 부를 수 있지!" },
      { speaker = "관흥", text = "어르신과 함께 벌판을 가르며 제 창술을 한층 더 벼려 보겠습니다!" },
    },
  },
  [pair_key("마량", "강유")] = {
    title = "백미의 정갈한 전략과 후학의 깊은 신뢰",
    lines = {
      { speaker = "마량", text = "싸우기 전에 동맹의 마음부터 고르게 다듬어 두는 것이 상책입니다." },
      { speaker = "강유", text = "정중한 조율과 치밀한 안목 덕분에 전선이 한결 밝아지는군요." },
    },
  },
  [pair_key("문추", "관평")] = {
    title = "하북 맹장의 장창과 단정한 방패의 맞대결",
    lines = {
      { speaker = "문추", text = "지키는 방패 뒤에 숨지 말고 정면에서 힘을 겨루어 보지 않겠나!" },
      { speaker = "관평", text = "빈틈을 막은 뒤에 되돌아가는 창끝이 얼마나 무거운지 알게 될 것이오." },
    },
  },
  [pair_key("반장", "마속")] = {
    title = "길목 매복의 현장감과 병서 참모의 설전",
    lines = {
      { speaker = "반장", text = "산길은 직접 발로 걸어 본 자가 도면만 본 자보다 한 발 빠른 법이오." },
      { speaker = "마속", text = "그 현장 감각 위에 큰 판세의 눈을 더하면 더욱 완벽하지 않겠습니까?" },
    },
  },
  [pair_key("사마소", "관평")] = {
    title = "여유로운 미소 뒤의 계산과 단정한 경계",
    lines = {
      { speaker = "사마소", text = "굳이 서둘러 창을 세울 것 있소? 판세는 제 갈 길을 가는 법이지." },
      { speaker = "관평", text = "부드러운 말씨 뒤에 숨은 날카로움까지 늘 경계하며 서 있겠소." },
    },
  },
  [pair_key("화흠", "능통")] = {
    title = "단정한 기록의 문관과 솔직한 무장의 교감",
    lines = {
      { speaker = "화흠", text = "조정의 법도가 맑아야 전장에서 흘린 땀방울도 빛을 잃지 않습니다." },
      { speaker = "능통", text = "뒤에서 바르게 적어 주시니 나도 오늘 한 번 더 힘껏 뛰어 보겠네!" },
    },
  },
  [pair_key("장임", "강유")] = {
    title = "서촉 수성장의 충절과 북벌 청년의 경의",
    lines = {
      { speaker = "장임", text = "험준한 낙봉파는 서둘러 넘으려 드는 자의 발목을 먼저 잡는 법이지." },
      { speaker = "강유", text = "선배님의 그 치밀한 매복과 곧은 충의를 깊이 배워 가겠습니다." },
    },
  },
  [pair_key("장포", "관평")] = {
    title = "두 젊은 장수의 힘찬 호흡과 의형제의 정",
    lines = {
      { speaker = "장포", text = "형의 단단한 방패 뒤에서 내 장창이 불꽃처럼 터져 나갈 것이오!" },
      { speaker = "관평", text = "믿음직하구나, 아우야. 오늘도 서로의 등을 지켜 주며 나아가자꾸나." },
    },
  },
  [pair_key("전풍", "관흥")] = {
    title = "서릿발 간언의 모사와 뜨거운 선봉의 경청",
    lines = {
      { speaker = "전풍", text = "앞줄의 열정이 뜨거울수록 뒤에서는 차가운 눈으로 군량을 헤아려야 합니다." },
      { speaker = "관흥", text = "선배님의 쓴소리 덕분에 오늘 출정 준비가 한결 단단해졌습니다." },
    },
  },
  [pair_key("조식", "능통")] = {
    title = "강가 시인의 선율과 강동 맹장의 감동",
    lines = {
      { speaker = "조식", text = "거친 물살을 건너는 장수들의 노랫소리를 시구에 담아 보았소." },
      { speaker = "능통", text = "전장의 고단함도 그 맑은 글귀 한 줄에 단숨에 씻겨 내려가는구려!" },
    },
  },
  [pair_key("조홍", "강유")] = {
    title = "충직한 호위장의 기백과 젊은 장수의 문답",
    lines = {
      { speaker = "조홍", text = "내 갑옷이 찢어져도 주군의 길목만은 반드시 열어 두는 게 내 도리요!" },
      { speaker = "강유", text = "그 흔들리지 않는 충성심이 곧 전장에서 가장 큰 힘이지요." },
    },
  },
  [pair_key("종회", "관평")] = {
    title = "날카로운 재사의 수읽기와 침착한 수성장의 응대",
    lines = {
      { speaker = "종회", text = "좁은 산악 회랑에서는 속도와 기습이 모든 방비를 앞지르는 법이지." },
      { speaker = "관평", text = "그렇다 해도 단단히 닫힌 방패진을 뚫는 일은 그리 쉽지 않을 것이오." },
    },
  },
  [pair_key("채모", "강유")] = {
    title = "형주 수군의 물길과 육지 장수의 새로운 시각",
    lines = {
      { speaker = "채모", text = "강 위의 전선은 바람과 물살이 하루에 세 번씩 얼굴을 바꾼다오." },
      { speaker = "강유", text = "땅 위 행군만 익히던 제게 물길의 이치가 새롭고 깊게 다가옵니다." },
    },
  },
  [pair_key("한당", "마속")] = {
    title = "강동 노장의 활시위와 젊은 참모의 겸손한 배움",
    lines = {
      { speaker = "한당", text = "먼 과녁을 맞히는 눈은 종이보다 강바람을 오래 맞은 살결에서 나온다네." },
      { speaker = "마속", text = "어르신의 현장 경험에 제 지형 도면을 얹어 더욱 정교히 다듬겠습니다." },
    },
  },
  [pair_key("한복", "관평")] = {
    title = "신중한 기주 태수와 단정한 장수의 위로",
    lines = {
      { speaker = "한복", text = "큰 군세가 몰려오니 백성들의 얼굴에 드리운 그늘을 어찌할지 모르겠소." },
      { speaker = "관평", text = "흔들리지 않는 성문 경비와 구휼로 먼저 고을의 마음을 붙들어 두시지요." },
    },
  },
  [pair_key("화타", "강유")] = {
    title = "군막의 의원과 젊은 장수가 나눈 병사의 생명",
    lines = {
      { speaker = "화타", text = "이기는 장수는 적을 베지만, 큰 장수는 아군의 숨결부터 먼저 아낀다오." },
      { speaker = "강유", text = "의원님의 그 깊은 뜻을 출정할 때마다 가슴에 새기겠습니다." },
    },
  },
  [pair_key("사마사", "관평")] = {
    title = "차가운 절제력과 단정한 방패의 마주침",
    lines = {
      { speaker = "사마사", text = "격한 분노는 잠시 힘을 키우지만 곧바로 전열의 틈을 열어 버립니다." },
      { speaker = "관평", text = "고요히 다잡은 방패 위에서야 비로소 오래 버티는 힘이 나오는 법이지요." },
    },
  },
  [pair_key("손건", "관흥")] = {
    title = "정중한 사신의 발걸음과 젊은 선봉장의 환대",
    lines = {
      { speaker = "손건", text = "두 세력의 믿음을 잇는 길은 험한 산길보다 더 조심히 걸어야 합니다." },
      { speaker = "관흥", text = "먼 길 오신 수고를 잊지 않고 굳건한 의리로 뒷받침하겠습니다!" },
    },
  },
  [pair_key("왕랑", "강유")] = {
    title = "노학자의 엄한 법도와 북벌 청년의 담대한 대답",
    lines = {
      { speaker = "왕랑", text = "젊은이가 세월의 무게도 모른 채 창을 들려 해서는 안 되는 법이오." },
      { speaker = "강유", text = "세월의 무게를 알기에 오늘 한 걸음이라도 더 바로 서려 하는 것이오." },
    },
  },
  [pair_key("우금", "능통")] = {
    title = "철저한 군율의 노장과 호쾌한 강동 맹장의 대화",
    lines = {
      { speaker = "우금", text = "아무리 빠른 배도 닻을 내릴 시각을 모르면 암초에 부딪히는 법이네." },
      { speaker = "능통", text = "그 단단한 규율이 있어 전열이 안 무너지는 줄 이제야 알겠구려." },
    },
  },
  [pair_key("원술", "관평")] = {
    title = "화려한 권위욕과 담백한 충절의 대비",
    lines = {
      { speaker = "원술", text = "높은 깃발과 귀한 예물이 모여야 천하의 주인이라 불리지 않겠나." },
      { speaker = "관평", text = "비단 장막보다 고을 백성의 평온한 밥상이 훨씬 무거운 법이오." },
    },
  },
  [pair_key("유선", "마속")] = {
    title = "온순한 군주와 병서를 외는 젊은 참모의 문답",
    lines = {
      { speaker = "유선", text = "바쁜 전선 소식 속에서도 참모의 차분한 설명을 들으니 마음이 놓이오." },
      { speaker = "마속", text = "도면의 글귀뿐 아니라 현장의 물길까지 꼼꼼히 살펴 올리겠습니다." },
    },
  },
  [pair_key("유언", "강유")] = {
    title = "촉의 험한 산세와 젊은 장수의 원대한 포부",
    lines = {
      { speaker = "유언", text = "험한 검각 산길이 있으니 바깥 바람도 쉽게 넘지 못하는 땅이라네." },
      { speaker = "강유", text = "지키는 산세에 머물지 않고 때가 오면 넓은 들판으로도 나아가야지요." },
    },
  },
  [pair_key("장각", "능통")] = {
    title = "들불 같은 외침과 강동 장수의 단호한 응대",
    lines = {
      { speaker = "장각", text = "굶주린 사람들의 한숨이 모이면 성벽보다 높은 파도가 된다네." },
      { speaker = "능통", text = "그렇다고 밭을 태우고 다리를 끊어서는 아무도 구하지 못하는 법이지!" },
    },
  },
  [pair_key("장소", "강유")] = {
    title = "노재상의 신중함과 북벌 청년의 결기",
    lines = {
      { speaker = "장소", text = "한 번 움직인 대군은 수만 백성의 살림을 짊어지고 걷는 법입니다." },
      { speaker = "강유", text = "그 무거운 책임을 잊지 않도록 출정 전 내실을 더욱 다지겠습니다." },
    },
  },
  [pair_key("장수", "관평")] = {
    title = "기습의 명수와 침착한 야간 경계의 신경전",
    lines = {
      { speaker = "장수", text = "고요한 새벽녘이야말로 방패를 내려놓기 가장 쉬운 시각이지." },
      { speaker = "관평", text = "그래서 우리 진영의 교대 북소리는 새벽에도 한 번도 쉬지 않소." },
    },
  },
  [pair_key("간옹", "관평")] = {
    title = "소탈한 농담과 진지한 젊은 장수의 미소",
    lines = {
      { speaker = "간옹", text = "하루 종일 갑옷 끈만 붙들고 있으면 사람 숨이 막히는 법이라네." },
      { speaker = "관평", text = "선배님의 그 여유 덕분에 우리 진영이 늘 한결 따뜻하군요." },
    },
  },
  [pair_key("곽사", "강유")] = {
    title = "거친 서량의 욕심과 맑은 청년의 호통",
    lines = {
      { speaker = "곽사", text = "약한 자가 울고 있을 때 강자가 창고를 여는 게 난세의 이치 아니냐!" },
      { speaker = "강유", text = "백성의 곡식을 빼앗는 칼날은 끝내 제 발등을 찍고 말 것이오." },
    },
  },
  [pair_key("괴량", "관흥")] = {
    title = "순리의 책사와 뜨거운 선봉장의 만남",
    lines = {
      { speaker = "괴량", text = "큰 공을 세우는 장수일수록 이긴 뒤의 민심을 먼저 돌보아야 합니다." },
      { speaker = "관흥", text = "전장의 열기가 식기 전에 그 맑은 뜻을 늘 되새기겠습니다." },
    },
  },
  [pair_key("괴월", "능통")] = {
    title = "치밀한 모략과 직선적인 강동 장수의 대화",
    lines = {
      { speaker = "괴월", text = "성벽을 치기 전에 성안 장수들의 갈등부터 살펴보는 편이 빠릅니다." },
      { speaker = "능통", text = "내 창이 닿기 전에 마음부터 흔들어 놓겠다니 꽤나 매서운 수구려." },
    },
  },
  [pair_key("노식", "강유")] = {
    title = "옛 스승의 정갈한 학풍과 후학의 깊은 존경",
    lines = {
      { speaker = "노식", text = "장수가 읽는 책은 뽐내기 위함이 아니라 백성을 살리기 위함이라네." },
      { speaker = "강유", text = "어르신께서 닦으신 바른 길을 잊지 않고 북쪽 들판까지 걸어가겠습니다." },
    },
  },
  [pair_key("동탁", "관평")] = {
    title = "무거운 패도의 위압과 흔들림 없는 충의",
    lines = {
      { speaker = "동탁", text = "네놈이 아무리 올곧은 척해도 결국 강한 군세 앞에서는 무릎 꿇을 뿐이다!" },
      { speaker = "관평", text = "옳지 않은 힘에는 죽어도 고개를 숙이지 않는 것이 무장의 도리요." },
    },
  },
  [pair_key("맹획", "관흥")] = {
    title = "남만 대왕의 호탕한 기백과 젊은 맹장의 맞대결",
    lines = {
      { speaker = "맹획", text = "산과 늪을 넘으며 자란 내 발걸음을 따라올 수 있겠느냐!" },
      { speaker = "관흥", text = "어디 한 번 정정당당하게 겨루어 보자꾸나! 물러설 뜻은 없소!" },
    },
  },
  [pair_key("방덕", "강유")] = {
    title = "백마 장군의 결연함과 북벌 청년의 경의",
    lines = {
      { speaker = "방덕", text = "전장에 나설 때는 돌아올 길보다 지켜 낼 약속부터 바라보는 법이지." },
      { speaker = "강유", text = "그 무쇠 같은 기개가 맞은편에 서 있어도 절로 고개가 숙여집니다." },
    },
  },
  [pair_key("방통", "관평")] = {
    title = "봉추의 느긋한 농담과 침착한 청년의 답례",
    lines = {
      { speaker = "방통", text = "허허, 자네처럼 빈틈없는 장수가 있으면 나 같은 게으름뱅이가 편하지." },
      { speaker = "관평", text = "선생님의 한 수가 천 군사의 힘을 내니 늘 든든할 뿐입니다." },
    },
  },
  [pair_key("황조", "능통")] = {
    title = "장강 수문의 오랜 악연과 불꽃 튀는 대치",
    lines = {
      { speaker = "황조", text = "또다시 내 수문 앞을 기웃거리다니 간이 꽤나 커졌구나!" },
      { speaker = "능통", text = "오늘이야말로 강하의 물길을 단숨에 열어젖히고 말겠소!" },
    },
  },
  [pair_key("장익", "관평")] = {
    title = "단정한 후방 엄호와 침착한 방패의 조화",
    lines = {
      { speaker = "장익", text = "군대의 진짜 실력은 불리한 날에도 대열을 지키는 힘에서 드러납니다." },
      { speaker = "관평", text = "장군께서 뒤를 든든히 받쳐 주시니 앞줄도 흔들림이 없겠구려." },
    },
  },
  [pair_key("전위", "능통")] = {
    title = "무쇠 같은 쌍극과 날렵한 장창의 호쾌한 대련",
    lines = {
      { speaker = "전위", text = "날렵하게 피할 생각 말고 내 쌍극의 무게를 정면으로 받아 보아라!" },
      { speaker = "능통", text = "묵직한 힘이구려! 강동의 빠른 창술로 틈새를 노려 보이겠소!" },
    },
  },
  [pair_key("진궁", "관평")] = {
    title = "곧은 지조의 책사와 단정한 청년의 성루 대화",
    lines = {
      { speaker = "진궁", text = "한 번 세운 명분을 지키는 일이야말로 백 번의 승리보다 무겁습니다." },
      { speaker = "관평", text = "그 올곧은 뜻을 본받아 오늘도 성문을 반듯하게 지키겠습니다." },
    },
  },
  [pair_key("채옹", "강유")] = {
    title = "서고의 고요한 기록과 북벌 청년의 다짐",
    lines = {
      { speaker = "채옹", text = "어지러운 소문이 넘쳐도 바른 글귀 한 줄은 천 년을 살아남는 법이지." },
      { speaker = "강유", text = "어르신의 맑은 기록에 부끄럽지 않은 발자취를 남기겠습니다." },
    },
  },
  [pair_key("초선", "관흥")] = {
    title = "달빛 아래 결연한 충정과 젊은 맹장의 약속",
    lines = {
      { speaker = "초선", text = "전장의 함성 속에서도 백성이 흘리는 작은 눈물을 잊지 마십시오." },
      { speaker = "관흥", text = "그 귀한 당부를 가슴에 새겨 끝까지 바른 길로 나아가겠습니다." },
    },
  },
  [pair_key("축융", "마속")] = {
    title = "남만 여장부의 직감과 젊은 참모의 도면 논쟁",
    lines = {
      { speaker = "축융", text = "숲길의 냄새도 맡아 보지 않은 채 종이 위 선만 그어 무슨 소용이냐!" },
      { speaker = "마속", text = "그 생생한 현장 감각을 지형도에 담아 두면 완벽해지지 않겠습니까?" },
    },
  },
  [pair_key("태사자", "강유")] = {
    title = "명궁의 신의와 젊은 장수의 깊은 경의",
    lines = {
      { speaker = "태사자", text = "약속한 시각에 정확히 닿는 화살 한 발이 천 군사를 멈추게 하지." },
      { speaker = "강유", text = "장군님의 흔들림 없는 신의를 본받아 전선을 지켜 내겠습니다." },
    },
  },
  [pair_key("하후연", "관평")] = {
    title = "번개 같은 기병과 흔들림 없는 방패의 문답",
    lines = {
      { speaker = "하후연", text = "성벽을 고치기 전에 벌판을 가로지르는 기습부터 대비해야 할 것이오." },
      { speaker = "관평", text = "아무리 빠른 발걸음이라도 준비된 겹방패 앞에서는 멈추기 마련이지요." },
    },
  },
  [pair_key("하후패", "관흥")] = {
    title = "험준한 서북 산길의 두 젊은 맹장 겨룸",
    lines = {
      { speaker = "하후패", text = "바위투성이 고갯길에서 흔들리지 않는 말발굽을 겨루어 보지 않겠소!" },
      { speaker = "관흥", text = "좋소! 그 거침없는 패기에 한 치도 밀리지 않고 맞서겠소!" },
    },
  },
  [pair_key("한수", "관평")] = {
    title = "서량 협객의 경계심과 반듯한 신의의 만남",
    lines = {
      { speaker = "한수", text = "변경의 차가운 바람 속에서는 믿었던 맹세도 금세 바랜다네." },
      { speaker = "관평", text = "그렇더라도 한 번 건넨 신의만큼은 끝까지 지키는 법이지요." },
    },
  },
  [pair_key("안량", "강유")] = {
    title = "하북 맹장의 정면 기세와 북벌 청년의 침착함",
    lines = {
      { speaker = "안량", text = "넓은 들판에서는 요란한 꾀보다 곧게 뻗은 장창이 먼저라네!" },
      { speaker = "강유", text = "그 거센 창바람도 흐름을 읽고 비껴 치면 길이 열리는 법이지요." },
    },
  },
  [pair_key("양수", "관평")] = {
    title = "눈치 빠른 문사의 농담과 진중한 장수의 응수",
    lines = {
      { speaker = "양수", text = "군막의 깃발 각도 하나만 보아도 내일의 행군 길이 훤히 보입니다." },
      { speaker = "관평", text = "총명은 귀하지만, 때로는 묵묵히 자리를 지키는 편이 더 무겁지요." },
    },
  },
  [pair_key("엄안", "관흥")] = {
    title = "파촉 노장의 기개와 젊은 선봉의 힘찬 예우",
    lines = {
      { speaker = "엄안", text = "머리 희다고 얕보지 마라! 내 활시위는 여전히 산을 가른다네!" },
      { speaker = "관흥", text = "어르신처럼 흔들림 없는 기백으로 저도 성문을 지켜 내겠습니다!" },
    },
  },
  [pair_key("유기", "강유")] = {
    title = "온화한 형주 후계자와 젊은 장수의 조용한 맹세",
    lines = {
      { speaker = "유기", text = "힘든 시절일수록 약한 백성의 목소리부터 먼저 들어야 하지요." },
      { speaker = "강유", text = "그 맑은 뜻을 지키고자 저도 창끝을 더욱 단정히 벼리겠습니다." },
    },
  },
  [pair_key("유장", "관평")] = {
    title = "평온을 바라는 촉주와 묵직한 수성장의 다짐",
    lines = {
      { speaker = "유장", text = "비옥한 익주 땅에 헛된 피가 흐르는 일만큼은 피하고 싶구려." },
      { speaker = "관평", text = "굳건한 경비로 바깥 바람을 막으면 고을의 평안도 오래가겠지요." },
    },
  },
  [pair_key("유종", "강유")] = {
    title = "망설이는 젊은 군주와 단호한 청년의 진언",
    lines = {
      { speaker = "유종", text = "사방이 적이라 어느 길로 가야 백성이 온전할지 두렵기만 합니다." },
      { speaker = "강유", text = "두려움 속에서도 흔들리지 않고 지켜야 할 첫 번째 길은 신의입니다." },
    },
  },
  [pair_key("육항", "관평")] = {
    title = "두 침착한 명장의 정중한 예우와 방어 문답",
    lines = {
      { speaker = "육항", text = "성벽을 단단히 다져 둔 상대와는 서둘러 칼을 섞지 않는 법이지요." },
      { speaker = "관평", text = "그 맑은 품격과 노련한 경계 덕분에 서로의 실력을 깊이 압니다." },
    },
  },
  [pair_key("이각", "능통")] = {
    title = "거친 서량의 고함과 강동 맹장의 날카로운 일침",
    lines = {
      { speaker = "이각", text = "주먹이 크고 목소리가 커야 천하가 고개를 숙이는 법 아니냐!" },
      { speaker = "능통", text = "그런 허세는 강바람 한 번이면 흩어지는 물거품일 뿐이라오!" },
    },
  },
  [pair_key("이엄", "강유")] = {
    title = "후방 보급의 명수와 북벌 선봉의 든든한 합작",
    lines = {
      { speaker = "이엄", text = "산길 너머까지 수레가 닿아야 장수의 포부도 날개를 다는 법이지요." },
      { speaker = "강유", text = "후방의 그 땀방울을 잊지 않고 반드시 승전보로 보답하겠습니다." },
    },
  },
  [pair_key("장굉", "관평")] = {
    title = "노학자의 반듯한 법도와 단정한 무장의 경청",
    lines = {
      { speaker = "장굉", text = "칼로 세운 질서는 법도와 글이 뒷받침해야 비로소 뿌리를 내립니다." },
      { speaker = "관평", text = "어르신께서 닦으신 기틀 위에서 오늘도 묵묵히 성문을 지키겠소." },
    },
  },
  [pair_key("감택", "관평")] = {
    title = "차분한 계책과 단정한 수성장의 서신 점검",
    lines = {
      { speaker = "감택", text = "성밖의 소문보다 조용히 오가는 밀서 한 통이 판세를 먼저 알려 줍니다." },
      { speaker = "관평", text = "귀한 정보를 전해 주시니 오늘 밤 성문 경계가 한결 든든하군요." },
    },
  },
  [pair_key("공손찬", "강유")] = {
    title = "북방 백마의 기세와 북벌 청년의 통찰",
    lines = {
      { speaker = "공손찬", text = "거친 들판에서 가장 먼저 치고 나가는 기병이야말로 승리하지!" },
      { speaker = "강유", text = "빠른 질주 뒤에 단단한 보급선이 따를 때 비로소 끝까지 갑니다." },
    },
  },
  [pair_key("곽회", "관평")] = {
    title = "서북 방어선의 노장과 침착한 청년의 수성 문답",
    lines = {
      { speaker = "곽회", text = "산성 보루는 돌벽보다 교대하는 병사의 눈빛이 더 중요하오." },
      { speaker = "관평", text = "오랜 세월 쌓아 올리신 그 수성 규율을 깊이 새겨 두겠습니다." },
    },
  },
  [pair_key("동윤", "관흥")] = {
    title = "강직한 조정 문관과 젊은 선봉의 굳은 다짐",
    lines = {
      { speaker = "동윤", text = "바른 법도가 서 있어야 전장에서 돌아온 장병들도 고개를 듭니다." },
      { speaker = "관흥", text = "조정을 지켜 주시는 그 용기를 믿고 오늘도 앞줄에 서겠소!" },
    },
  },
  [pair_key("미축", "관평")] = {
    title = "묵묵한 후방 살림과 단정한 무장의 감사",
    lines = {
      { speaker = "미축", text = "전장의 창날이 무뎌지지 않도록 짐수레를 미리 채워 두었습니다." },
      { speaker = "관평", text = "어르신의 정성이 있어 장병 모두가 배부르고 든든하게 싸웁니다." },
    },
  },
  [pair_key("사마소", "마속")] = {
    title = "여유로운 계산과 젊은 참모의 날카로운 시선",
    lines = {
      { speaker = "사마소", text = "높은 언덕에서 바라보는 시야가 늘 안전을 보장해 주지는 않지요." },
      { speaker = "마속", text = "물길과 퇴로까지 함께 챙기는 눈으로 그 경고를 되새겨 보겠소." },
    },
  },
  [pair_key("악진", "능통")] = {
    title = "선등의 노장과 날렵한 강동 장수의 대련",
    lines = {
      { speaker = "악진", text = "성벽을 오를 때는 뒤를 돌아보는 순간 발걸음이 멈추는 법이네." },
      { speaker = "능통", text = "시원한 담력이구려! 강동 수군의 민첩함도 함께 겨루어 보십시다!" },
    },
  },
  [pair_key("화타", "관흥")] = {
    title = "군막의 의원과 젊은 맹장의 따뜻한 약속",
    lines = {
      { speaker = "화타", text = "용맹한 장수일수록 상처 난 병사 곁에서 한 번 더 발걸음을 멈추지요." },
      { speaker = "관흥", text = "의원님의 당부대로 오늘 밤도 야영지 화덕부터 꼼꼼히 살피겠습니다." },
    },
  },
  [pair_key("화흠", "강유")] = {
    title = "정갈한 문관의 법도와 젊은 장수의 포부",
    lines = {
      { speaker = "화흠", text = "전장의 큰 공적도 맑은 문서가 있어야 후세에 바르게 남습니다." },
      { speaker = "강유", text = "어르신의 단정한 기록에 부끄럽지 않은 하루를 쌓아 가겠습니다." },
    },
  },
  [pair_key("황보숭", "관평")] = {
    title = "백전노장의 침묵 규율과 단정한 젊은 장수",
    lines = {
      { speaker = "황보숭", text = "위기가 깊을수록 깃발은 고요히 세우고 방패는 겹쳐 드는 법이라네." },
      { speaker = "관평", text = "그 무거운 본보기를 따라 한 치의 흐트러짐 없이 지키겠습니다." },
    },
  },
  [pair_key("장제", "관평")] = {
    title = "거친 변경의 신중함과 단정한 방패의 문답",
    lines = {
      { speaker = "장제", text = "먼 서쪽 길에서는 섣불리 발을 뻗는 이가 먼저 덫에 걸린다네." },
      { speaker = "관평", text = "그 조심스러움을 본받아 앞뒤를 두루 살피며 행군하겠습니다." },
    },
  },
  [pair_key("정욱", "강유")] = {
    title = "냉철한 노모사의 결단과 북벌 청년의 포부",
    lines = {
      { speaker = "정욱", text = "기세가 꺾이는 날에도 성문을 닫고 버티는 힘이 진짜 병법이라오." },
      { speaker = "강유", text = "어르신의 서릿발 같은 침착함을 가슴속에 깊이 새겨 두겠습니다." },
    },
  },
  [pair_key("제갈각", "관평")] = {
    title = "과감한 젊은 재사와 침착한 수성장의 조언",
    lines = {
      { speaker = "제갈각", text = "남들이 망설이는 틈을 먼저 파고들어야 전황이 크게 열리는 법이지요." },
      { speaker = "관평", text = "빠른 공세일수록 돌아올 나루터와 방어선부터 챙겨 두시구려." },
    },
  },
  [pair_key("제갈근", "강유")] = {
    title = "온화한 형주의 가풍과 북벌 청년의 예우",
    lines = {
      { speaker = "제갈근", text = "서로 마음을 놓을 수 있는 신의가 있다면 난국도 절반은 풀린 셈이지요." },
      { speaker = "강유", text = "장군님의 그 맑은 인품 덕분에 양쪽 군영에 따뜻한 바람이 붑니다." },
    },
  },
  [pair_key("조창", "관평")] = {
    title = "황수아 기병의 패기와 흔들림 없는 방패의 겨룸",
    lines = {
      { speaker = "조창", text = "말을 타고 바람을 가르는 내 돌격을 어찌 막아 내려 하는가!" },
      { speaker = "관평", text = "달리는 기세도 겹방패와 단정한 창진 앞에서는 숨을 고르기 마련이오." },
    },
  },
  [pair_key("종요", "강유")] = {
    title = "단정한 서예가의 행정과 전선 청년의 신뢰",
    lines = {
      { speaker = "종요", text = "장부 한 줄이 맑아야 전선으로 향하는 수레도 흔들리지 않습니다." },
      { speaker = "강유", text = "어르신의 정갈한 뒷받침이 있어 늘 안심하고 길을 나섭니다." },
    },
  },
  [pair_key("주창", "강유")] = {
    title = "우렁찬 보병장의 기백과 젊은 장수의 미소",
    lines = {
      { speaker = "주창", text = "힘든 산길일수록 크게 소리치며 오르면 숨이 한결 덜 찬다네!" },
      { speaker = "강유", text = "그 밝은 기운 덕분에 우리 행군대 전체의 어깨가 펴지는군요." },
    },
  },
  [pair_key("주태", "관평")] = {
    title = "말수 적은 강동 호위장과 단정한 청년의 공감",
    lines = {
      { speaker = "주태", text = "말을 많이 하는 것보다 상처 하나로 증명하는 편이 내 방식이지." },
      { speaker = "관평", text = "묵묵히 등 뒤를 지켜 온 그 충성심에 깊은 경의를 표합니다." },
    },
  },
  [pair_key("진군", "관평")] = {
    title = "인재 제도의 기틀과 반듯한 무장의 조화",
    lines = {
      { speaker = "진군", text = "고을마다 숨은 인재를 공정히 세워 두어야 나라가 오래가는 법입니다." },
      { speaker = "관평", text = "맑은 제도와 단정한 군율이 함께 설 때 천하도 고개를 끄덕이겠지요." },
    },
  },
  [pair_key("한복", "관흥")] = {
    title = "기주 태수의 염려와 젊은 맹장의 든든한 위안",
    lines = {
      { speaker = "한복", text = "사방에서 들려오는 북소리 때문에 백성들 잠자리가 편치 않구려." },
      { speaker = "관흥", text = "제가 성문 앞을 굳건히 지키고 있을 터이니 부디 마음을 놓으십시오." },
    },
  },
  [pair_key("서서", "관흥")] = {
    title = "맑은 책사의 안목과 젊은 선봉의 경청",
    lines = {
      { speaker = "서서", text = "진격의 나팔 소리보다 병사들의 지친 숨소리부터 살피는 법이지요." },
      { speaker = "관흥", text = "선배님의 그 세심한 가르침을 품고 오늘도 앞줄에 서겠습니다." },
    },
  },
  [pair_key("서성", "관흥")] = {
    title = "강변 목책의 노련함과 젊은 맹장의 돌파 의지",
    lines = {
      { speaker = "서성", text = "물살이 빠른 나루터는 힘보다 기다림이 적을 묶는 법이라오." },
      { speaker = "관흥", text = "치밀한 방비 위에 선봉의 속도를 얹어 단숨에 승부를 가르겠소!" },
    },
  },
  [pair_key("순유", "강유")] = {
    title = "조용한 기책과 북벌 청년의 깊은 대화",
    lines = {
      { speaker = "순유", text = "적이 예상하지 못한 작은 틈 하나가 대군 전체를 움직이는 법입니다." },
      { speaker = "강유", text = "낮고 조용한 계책일수록 전선에서 더욱 매섭게 빛나는군요." },
    },
  },
  [pair_key("여포", "강유")] = {
    title = "비장한 천하무쌍의 기세와 담대한 청년의 응수",
    lines = {
      { speaker = "여포", text = "내 방천화극 앞에서 꾀 따위를 논하는 것은 헛된 수고일 뿐이다!" },
      { speaker = "강유", text = "혼자만의 힘은 결국 고립되니, 전선은 규율과 신의로 지키는 것이오." },
    },
  },
  [pair_key("오의", "관흥")] = {
    title = "본대의 묵직한 버팀목과 선봉장의 신뢰",
    lines = {
      { speaker = "오의", text = "멀리 나아가는 선봉이 안심하도록 등 뒤의 본대를 단단히 지키겠소." },
      { speaker = "관흥", text = "어르신께서 뒤를 맡아 주시니 제 창끝도 한결 가볍습니다!" },
    },
  },
  [pair_key("왕윤", "강유")] = {
    title = "노대신의 간절한 염원과 후학의 맑은 다짐",
    lines = {
      { speaker = "왕윤", text = "한실의 맑은 기운을 기억하는 젊은이가 있어 아직 희망이 남았소." },
      { speaker = "강유", text = "어르신의 그 충정을 이어받아 흔들림 없이 앞길을 열겠습니다." },
    },
  },
  [pair_key("요화", "마속")] = {
    title = "오랜 척후 노장의 감각과 참모의 지형도 점검",
    lines = {
      { speaker = "요화", text = "안개 낀 고개에서는 발밑의 흙 냄새로도 적의 거리를 잰다네." },
      { speaker = "마속", text = "어르신의 생생한 감각을 도면의 표시와 엮어 빈틈을 없애겠습니다." },
    },
  },
  [pair_key("유표", "관흥")] = {
    title = "형주 서고의 온기와 젊은 무장의 예법",
    lines = {
      { speaker = "유표", text = "학문이 숨 쉬는 고을은 전쟁의 소용돌이 속에서도 품격을 잃지 않지." },
      { speaker = "관흥", text = "그 평온한 고을을 지키고자 오늘도 성벽 위에서 경계를 서겠소." },
    },
  },
  [pair_key("장소", "관평")] = {
    title = "신중한 노재상의 살림과 단정한 무장의 응답",
    lines = {
      { speaker = "장소", text = "무턱대고 출병하기보다 창고의 곡식과 국고를 먼저 살피는 법입니다." },
      { speaker = "관평", text = "어르신의 그 든든한 내정이 있기에 전선도 오래 버텨 냅니다." },
    },
  },
  [pair_key("장수", "강유")] = {
    title = "변방 기습의 노련함과 젊은 장수의 경계",
    lines = {
      { speaker = "장수", text = "승리에 취해 야영지의 횃불을 줄이는 순간이 나의 사냥 때지." },
      { speaker = "강유", text = "그러기에 우리 진영은 밤마다 초소를 바꾸며 빈틈을 허락하지 않소." },
    },
  },
  [pair_key("가규", "관흥")] = {
    title = "수로 보급의 지혜와 젊은 선봉의 힘찬 약속",
    lines = {
      { speaker = "가규", text = "물길을 튼 수운 한 척이 수레 서른 대의 짐을 거뜬히 나릅니다." },
      { speaker = "관흥", text = "든든한 뒷받침을 믿고 선봉에서 힘껏 길을 열어 보이겠습니다!" },
    },
  },
  [pair_key("고순", "능통")] = {
    title = "함진영의 침묵 규율과 강동 맹장의 날렵한 호응",
    lines = {
      { speaker = "고순", text = "소리 없는 방패진이 한 번 움직이면 들판의 바람도 멈추는 법이네." },
      { speaker = "능통", text = "그 무거운 규율 위에서 내 빠른 창이 한층 더 매섭게 빛나겠소." },
    },
  },
  [pair_key("공융", "강유")] = {
    title = "북해 선비의 예법과 북벌 청년의 다짐",
    lines = {
      { speaker = "공융", text = "난세에 무너진 예의와 학문을 일으켜 세우는 일도 큰 공적이오." },
      { speaker = "강유", text = "어르신의 맑은 가르침이 전장의 거친 바람 속에서도 제 등불입니다." },
    },
  },
  [pair_key("도겸", "관평")] = {
    title = "서주의 어진 치세와 단정한 무장의 응답",
    lines = {
      { speaker = "도겸", text = "곡식 창고가 차고 장터가 고요하면 이 늙은 몸도 더 바랄 게 없소." },
      { speaker = "관평", text = "그 평온한 고을을 지키려 오늘도 성벽 위에서 경계를 늦추지 않겠습니다." },
    },
  },
  [pair_key("마등", "강유")] = {
    title = "서량 철기의 기상과 젊은 장수의 조화",
    lines = {
      { speaker = "마등", text = "사막 바람을 가르고 달린 기병이 아니면 거친 서쪽 땅을 못 지키지!" },
      { speaker = "강유", text = "그 힘찬 기세에 정연한 진법을 더해 천 리 북벌을 완수해 보겠습니다." },
    },
  },
  [pair_key("마량", "관평")] = {
    title = "백미의 맑은 외교와 침착한 청년의 신의",
    lines = {
      { speaker = "마량", text = "믿음을 담은 서신 한 통이 수만 대군의 발목을 가볍게 해 줍니다." },
      { speaker = "관평", text = "선배님의 정중한 조율 덕분에 양쪽 진영이 한결 편안해졌습니다." },
    },
  },
  [pair_key("문추", "관흥")] = {
    title = "하북 맹장의 기세와 젊은 선봉의 정면 대결",
    lines = {
      { speaker = "문추", text = "내 장창 앞에서 한 발짝도 피하지 않겠다는 담력이 제법이구나!" },
      { speaker = "관흥", text = "어느 강적 앞에서도 등을 보이지 않는 것이 내 창술의 도리요!" },
    },
  },
  [pair_key("반장", "강유")] = {
    title = "협곡 매복의 노련함과 젊은 장수의 수읽기",
    lines = {
      { speaker = "반장", text = "수풀 우거진 협곡 어귀를 먼저 잡으면 천하의 명장도 당황하지." },
      { speaker = "강유", text = "지형을 읽는 그 날카로운 눈을 제 행군에도 꼭 담아 두겠습니다." },
    },
  },
  [pair_key("방통", "능통")] = {
    title = "봉추의 여유로운 꾀와 강동 장수의 호탕한 웃음",
    lines = {
      { speaker = "방통", text = "자네처럼 발 빠른 장수가 앞줄에 서 주니 내 꾀도 한결 쓸모가 있군." },
      { speaker = "능통", text = "선생님의 기발한 판세라면 어디든 단숨에 뚫고 나가 보이겠소!" },
    },
  },
  [pair_key("사섭", "관흥")] = {
    title = "남방 현인의 온화함과 젊은 맹장의 예우",
    lines = {
      { speaker = "사섭", text = "먼 바다 건너 찾아온 상인도 안심하는 고을이 진정 부강한 땅이라네." },
      { speaker = "관흥", text = "그 넉넉한 평온을 지킬 수 있도록 든든한 방패가 되어 드리겠습니다." },
    },
  },
  [pair_key("전풍", "관평")] = {
    title = "강직한 책사의 직언과 단정한 청년의 경청",
    lines = {
      { speaker = "전풍", text = "군량 창고가 넉넉한 뒤에야 비로소 칼끝도 거침없이 뻗어 나갑니다." },
      { speaker = "관평", text = "선배님의 그 차가운 조언을 잊지 않고 내실을 먼저 챙기겠습니다." },
    },
  },
  [pair_key("정봉", "강유")] = {
    title = "강동 노장의 침착한 용맹과 북벌 청년의 포부",
    lines = {
      { speaker = "정봉", text = "차가운 눈바람 속에서도 기습의 칼날은 식지 않는 법이라네." },
      { speaker = "강유", text = "그 노련한 기습 감각을 보니 전선의 공기가 한층 묵직해집니다." },
    },
  },
  [pair_key("조식", "관평")] = {
    title = "맑은 시인의 등불과 단정한 무장의 조용한 대화",
    lines = {
      { speaker = "조식", text = "병사들이 고향을 그리워하는 마음을 몇 줄의 노래에 담아 보았소." },
      { speaker = "관평", text = "그 따뜻한 시구 덕분에 긴 야간 보초도 한결 가벼워지겠군요." },
    },
  },
  [pair_key("조홍", "관흥")] = {
    title = "충직한 호위장의 기백과 젊은 선봉장의 호응",
    lines = {
      { speaker = "조홍", text = "위기가 깊을수록 주군을 등 뒤에 세우는 어깨는 단단해지는 법이지!" },
      { speaker = "관흥", text = "그 흔들리지 않는 충의에 정면으로 맞서 당당히 겨루어 보겠소!" },
    },
  },
  [pair_key("종회", "관흥")] = {
    title = "날카로운 재사의 속도와 뜨거운 선봉의 맞불",
    lines = {
      { speaker = "종회", text = "적이 멈칫하는 틈을 파고드는 속도가 곧 승부를 가르는 칼날이지요." },
      { speaker = "관흥", text = "내 창 역시 번개처럼 뻗어 나가니 어느 쪽이 빠른지 겨루어 봅시다!" },
    },
  },
  [pair_key("채모", "능통")] = {
    title = "형주 수군의 물길과 강동 맹장의 날카로운 신경전",
    lines = {
      { speaker = "채모", text = "장강의 여울목은 해 질 녘 물결의 방향이 순식간에 바뀐다네." },
      { speaker = "능통", text = "강물 위에서 자란 나에게 물길 이야기는 언제 들어도 반갑구려!" },
    },
  },
  [pair_key("하후패", "능통")] = {
    title = "서북 산길의 패기와 강동 물길의 기동 대련",
    lines = {
      { speaker = "하후패", text = "가파른 바위 능선을 타는 기병의 호흡은 물살과도 닮아 있지요." },
      { speaker = "능통", text = "호쾌한 기백이구려! 산과 강을 넘어 한바탕 겨루어 보세!" },
    },
  },
  [pair_key("한당", "강유")] = {
    title = "강동 노장의 활시위와 북벌 청년의 깊은 경청",
    lines = {
      { speaker = "한당", text = "활을 당기기 전에 바람이 갈대 끝을 흔드는 박자부터 읽어 보게." },
      { speaker = "강유", text = "오랜 세월 다져 오신 그 섬세한 눈썰미를 깊이 배워 가겠습니다." },
    },
  },
  [pair_key("한수", "관흥")] = {
    title = "서량 협객의 눈치와 젊은 맹장의 곧은 직언",
    lines = {
      { speaker = "한수", text = "변경에서는 깃발의 색깔보다 말발굽 먼지부터 살펴야 하는 법이네." },
      { speaker = "관흥", text = "나는 복잡한 꾀보다 정직한 창끝으로 앞길을 열어 보이겠소." },
    },
  },
  [pair_key("황조", "강유")] = {
    title = "강하 수문장의 호통과 젊은 장수의 침착한 대응",
    lines = {
      { speaker = "황조", text = "험준한 여울목 앞에서 섣불리 나서는 자는 물길에 휩쓸릴 뿐이지!" },
      { speaker = "강유", text = "아무리 굳은 수문이라도 물때와 바람을 읽으면 열리기 마련이오." },
    },
  },
  [pair_key("왕평", "관평")] = {
    title = "신중한 무당군 수장과 단정한 방패의 문답",
    lines = {
      { speaker = "왕평", text = "산길에서는 물길을 먼저 쥐는 쪽이 밤새 흔들리지 않는 법이지요." },
      { speaker = "관평", text = "그 묵직한 신중함이 있기에 전군 모두가 발맞추어 버틸 수 있소." },
    },
  },
  [pair_key("우금", "강유")] = {
    title = "서릿발 군율의 노장과 북벌 청년의 경청",
    lines = {
      { speaker = "우금", text = "승전보에 취해 대열을 흩뜨리면 머지않아 더 큰 화가 닥친다네." },
      { speaker = "강유", text = "그 엄정한 법도를 본받아 오늘 행군도 흐트러짐 없이 마치겠습니다." },
    },
  },
  [pair_key("원술", "관흥")] = {
    title = "화려한 권위욕과 젊은 맹장의 곧은 직언",
    lines = {
      { speaker = "원술", text = "옥새와 명문 가문이 받쳐 주지 않는 깃발은 오래가지 못하는 법이다." },
      { speaker = "관흥", text = "진정한 깃발은 백성의 눈물을 닦아 주는 신의 위에 서는 법이오." },
    },
  },
  [pair_key("유선", "관평")] = {
    title = "온화한 군주와 충직한 젊은 장수의 안부",
    lines = {
      { speaker = "유선", text = "전선 소식이 잦을수록 장수들이 밤잠을 설치지는 않을지 걱정이오." },
      { speaker = "관평", text = "조정에서 마음을 써 주시니 성벽 위 보초도 한결 따뜻합니다." },
    },
  },
  [pair_key("유언", "관평")] = {
    title = "험한 익주 관문의 노장과 단정한 수성장의 약속",
    lines = {
      { speaker = "유언", text = "바깥 바람이 거칠어도 촉의 관문을 굳게 닫아 두면 평안은 지켜진다네." },
      { speaker = "관평", text = "어르신의 뜻대로 성곽 경비와 창고 점검을 빈틈없이 이어 가겠소." },
    },
  },
  [pair_key("이각", "강유")] = {
    title = "서량의 거친 위압과 맑은 청년의 침착한 반박",
    lines = {
      { speaker = "이각", text = "눈앞의 적을 짓밟는 데 무슨 길고 긴 도리가 필요하다는 거냐!" },
      { speaker = "강유", text = "도리를 잃은 칼날은 잠시 빛날 뿐 곧바로 제 주인을 베게 되오." },
    },
  },
  [pair_key("장각", "강유")] = {
    title = "누런 들불의 외침과 북벌 청년의 깊은 고민",
    lines = {
      { speaker = "장각", text = "굶주린 사람들의 한숨이 뭉치면 어떤 성벽도 금이 가는 법이라네." },
      { speaker = "강유", text = "그래서 칼보다 먼저 창고의 곡식과 수로를 지켜 내려 하는 것입니다." },
    },
  },
  [pair_key("장굉", "관흥")] = {
    title = "노학자의 반듯한 필력과 젊은 맹장의 정중한 예법",
    lines = {
      { speaker = "장굉", text = "젊은 장수가 글을 가까이하면 거친 전장에서도 길이 선명히 보입니다." },
      { speaker = "관흥", text = "어르신의 맑은 조언을 새겨 문과 무를 함께 닦아 나가겠습니다." },
    },
  },
  [pair_key("장임", "능통")] = {
    title = "서촉 명장의 매복 감각과 강동 장수의 호응",
    lines = {
      { speaker = "장임", text = "산길은 아는 자의 편이니 섣불리 발을 내디디면 덫에 걸리는 법이지." },
      { speaker = "능통", text = "치밀한 눈썰미구려! 강변 수군의 민첩함과 견주어도 손색이 없겠소." },
    },
  },
  [pair_key("장포", "능통")] = {
    title = "호탕한 두 선봉장의 창술 대련과 웃음",
    lines = {
      { speaker = "장포", text = "앞줄에서 바람을 가르는 기개라면 나도 누구에게 지지 않소!" },
      { speaker = "능통", text = "시원한 성미구려! 해가 지기 전에 연무장에서 한 합 겨루어 보세!" },
    },
  },
  [pair_key("곽사", "관흥")] = {
    title = "거친 서량의 고함과 젊은 맹장의 맞받아침",
    lines = {
      { speaker = "곽사", text = "겁먹고 성문 뒤에 숨는 놈들이야말로 약해 빠진 겁쟁이들 아니냐!" },
      { speaker = "관흥", text = "성문 밖 벌판에서 내 창끝을 받아 보고 나서 큰소리를 치시오!" },
    },
  },
  [pair_key("괴량", "관평")] = {
    title = "순리의 책사와 단정한 수성장의 차분한 대화",
    lines = {
      { speaker = "괴량", text = "이긴 뒤의 다스림이 맑아야 그 땅의 백성도 오래도록 따르는 법입니다." },
      { speaker = "관평", text = "선배님의 그 고요한 안목을 본받아 고을의 평안을 지키겠소." },
    },
  },
  [pair_key("괴월", "강유")] = {
    title = "형주 모사의 설득력과 북벌 청년의 통찰",
    lines = {
      { speaker = "괴월", text = "칼을 뽑기 전에 상대의 균열을 먼저 읽어 내는 편이 피를 아끼지요." },
      { speaker = "강유", text = "치밀한 모략과 흔들림 없는 신의가 함께할 때 승산이 커지는군요." },
    },
  },
  [pair_key("노식", "관평")] = {
    title = "노스승의 정갈한 가르침과 젊은 무장의 다짐",
    lines = {
      { speaker = "노식", text = "무장은 칼의 무게만큼이나 법도의 무게도 짊어질 줄 알아야 하네." },
      { speaker = "관평", text = "어르신께서 일러 주신 도리를 가슴에 품고 성문을 지키겠습니다." },
    },
  },
  [pair_key("동탁", "관흥")] = {
    title = "폭압의 위세와 굴복하지 않는 청년의 호통",
    lines = {
      { speaker = "동탁", text = "천하를 쥐려면 어중간한 예의 따위는 버리고 힘으로 눌러야 한다!" },
      { speaker = "관흥", text = "백성을 울리는 힘은 아무리 커도 결국 정의 앞에 무릎 꿇을 뿐이오!" },
    },
  },
  [pair_key("맹획", "능통")] = {
    title = "남만 대왕의 호탕한 기세와 강동 장수의 맞불",
    lines = {
      { speaker = "맹획", text = "강물 위에서 자란 솜씨로 이 험한 남쪽 산길을 넘을 수 있겠느냐!" },
      { speaker = "능통", text = "산이 아무리 가팔라도 내 창끝과 발걸음은 멈추지 않는다오!" },
    },
  },
  [pair_key("방덕", "관평")] = {
    title = "무쇠 같은 두 충절 무장의 조용한 경의",
    lines = {
      { speaker = "방덕", text = "한 번 맹세한 자리는 죽음 앞에서도 흔들려서는 안 되는 법이지." },
      { speaker = "관평", text = "장군의 굳센 충의가 맞은편에 서 있어도 참으로 묵직하게 다가오오." },
    },
  },
  [pair_key("사마사", "관흥")] = {
    title = "차가운 절제력과 뜨거운 선봉 기세의 마주침",
    lines = {
      { speaker = "사마사", text = "뜨거운 기백만으로 달려들면 차가운 그물망에 걸리기 마련입니다." },
      { speaker = "관흥", text = "그 치밀한 그물망도 정면의 창바람으로 기어코 찢어 보이겠소!" },
    },
  },
  [pair_key("손건", "관평")] = {
    title = "정중한 사신의 예우와 침착한 수성장의 환대",
    lines = {
      { speaker = "손건", text = "먼 길 오가는 서신 한 통이 수천 장병의 피로를 덜어 줍니다." },
      { speaker = "관평", text = "선배님의 그 꾸준한 신의 덕분에 양쪽 진영이 한결 든든하군요." },
    },
  },
  [pair_key("왕랑", "관흥")] = {
    title = "노학자의 엄격한 물음과 젊은 맹장의 곧은 대답",
    lines = {
      { speaker = "왕랑", text = "젊은 장수가 세상의 형세를 그리 가볍게 여겨서야 되겠는가!" },
      { speaker = "관흥", text = "형세를 따지기 전에 지켜야 할 도리부터 세우는 것이 무장의 길이오." },
    },
  },
  [pair_key("간옹", "관흥")] = {
    title = "소탈한 농담과 젊은 선봉의 시원한 웃음",
    lines = {
      { speaker = "간옹", text = "갑옷을 너무 꽉 조여 매면 정작 웃을 기운까지 빠지는 법이라네." },
      { speaker = "관흥", text = "선배님의 그 여유 덕분에 오늘 밤 보초도 한결 가벼워지겠습니다!" },
    },
  },
  [pair_key("진궁", "관흥")] = {
    title = "곧은 지조의 책사와 패기 넘친 청년의 다짐",
    lines = {
      { speaker = "진궁", text = "전장의 바람이 거칠어도 처음 세운 뜻만은 꺾어서는 안 됩니다." },
      { speaker = "관흥", text = "선배님의 흔들림 없는 충절을 본받아 끝까지 바른 길을 걷겠소." },
    },
  },
  [pair_key("채옹", "관흥")] = {
    title = "노학자의 거문고 선율과 젊은 무장의 경청",
    lines = {
      { speaker = "채옹", text = "고요한 선율 속에서도 다음 박자를 준비하는 호흡이 담겨 있지요." },
      { speaker = "관흥", text = "출정 전날 밤 그 맑은 소리를 들으니 마음이 한층 단단해집니다." },
    },
  },
  [pair_key("초선", "강유")] = {
    title = "고요한 지혜와 북벌 청년의 조용한 약속",
    lines = {
      { speaker = "초선", text = "수많은 별이 떠 있는 밤일수록 지친 백성들의 숨결을 떠올려 주십시오." },
      { speaker = "강유", text = "전선의 끝자락에서도 그 따뜻한 당부를 잊지 않고 나아가겠습니다." },
    },
  },
  [pair_key("축융", "관평")] = {
    title = "불꽃 같은 비도와 침착한 방패의 호쾌한 겨룸",
    lines = {
      { speaker = "축융", text = "내 비도가 날아가는 길목을 단정한 방패로 막을 수 있겠느냐!" },
      { speaker = "관평", text = "날카로운 기세지만, 흔들림 없는 대오로 정면에서 받아 내겠소." },
    },
  },
  [pair_key("태사자", "관평")] = {
    title = "명궁의 신의와 단정한 젊은 장수의 예우",
    lines = {
      { speaker = "태사자", text = "곧게 뻗은 화살처럼 거짓 없는 약속이 진영의 힘을 지켜 주지." },
      { speaker = "관평", text = "장군님께서 보여 주신 신의를 따라 성문을 반듯하게 지키겠습니다." },
    },
  },
  [pair_key("하후연", "강유")] = {
    title = "번개 같은 기병과 젊은 전략가의 속도 문답",
    lines = {
      { speaker = "하후연", text = "기병의 진격은 적이 진영을 채 열기도 전에 끝내는 법이라네!" },
      { speaker = "강유", text = "그 매서운 속도에 산길 방비까지 더해 반드시 맞서 보이겠소." },
    },
  },
  [pair_key("한복", "능통")] = {
    title = "신중한 기주 태수와 호탕한 강동 장수의 위안",
    lines = {
      { speaker = "한복", text = "사방에서 들려오는 함성에 창고 문을 지키기가 여간 무겁지 않소." },
      { speaker = "능통", text = "창고 안은 어르신이 챙기시고 바깥 길목은 제 창에 맡겨 두시지요!" },
    },
  },
  [pair_key("화흠", "관흥")] = {
    title = "반듯한 문관의 기록과 패기 넘친 청년의 다짐",
    lines = {
      { speaker = "화흠", text = "조정의 법도가 맑아야 젊은 장수의 땀방울도 오래도록 기억됩니다." },
      { speaker = "관흥", text = "그 정갈한 기록에 부끄럽지 않도록 오늘도 앞줄에서 힘껏 뛰겠소." },
    },
  },
  [pair_key("황보숭", "관흥")] = {
    title = "백전노장의 묵직한 규율과 젊은 선봉의 힘찬 호응",
    lines = {
      { speaker = "황보숭", text = "흔들리는 밤일수록 앞줄의 눈빛이 낮고 단단해야 하는 법이라네." },
      { speaker = "관흥", text = "어르신께서 닦으신 본보기를 이어받아 성벽을 굳건히 지키겠소!" },
    },
  },
  [pair_key("유장", "관흥")] = {
    title = "익주의 넉넉한 평온과 젊은 무장의 든든한 맹세",
    lines = {
      { speaker = "유장", text = "높은 산 안쪽의 백성들이 전쟁 걱정 없이 가을을 맞았으면 좋겠소." },
      { speaker = "관흥", text = "그 평온한 가을을 지키려 오늘도 앞줄에 서서 창끝을 벼리겠소!" },
    },
  },
  [pair_key("유종", "관흥")] = {
    title = "조심스러운 질문과 씩씩한 선봉의 격려",
    lines = {
      { speaker = "유종", text = "큰 군세가 몰려올 때 두려움을 떨치는 비결이 어디에 있을까요." },
      { speaker = "관흥", text = "망설이기보다 지켜야 할 사람들을 먼저 떠올리면 힘이 솟는 법이오." },
    },
  },
  [pair_key("육항", "관흥")] = {
    title = "국경선 명장의 예우와 패기 넘친 청년의 응답",
    lines = {
      { speaker = "육항", text = "서로 다른 깃발을 들어도 무장의 품격만큼은 잃지 않는 법이지요." },
      { speaker = "관흥", text = "그 차분한 위엄과 치밀한 방비를 존중하니 당당히 겨루어 봅시다!" },
    },
  },
  [pair_key("이엄", "관평")] = {
    title = "치밀한 수송 장수와 단정한 청년의 호흡",
    lines = {
      { speaker = "이엄", text = "거점마다 마른 장작과 곡식을 채워 두어야 긴 겨울도 버티지요." },
      { speaker = "관평", text = "장군께서 뒤를 굳게 받쳐 주시니 성문 위 보초도 한결 따뜻합니다." },
    },
  },
  [pair_key("장소", "관흥")] = {
    title = "노재상의 신중한 충고와 젊은 맹장의 경청",
    lines = {
      { speaker = "장소", text = "용맹한 젊은이일수록 국고와 창고의 무게를 함께 헤아려야 합니다." },
      { speaker = "관흥", text = "어르신의 조언을 새겨 출정 전 내실 점검부터 단단히 마치겠습니다." },
    },
  },
  [pair_key("장수", "능통")] = {
    title = "밤길 기습의 두 명수가 나눈 날카로운 신경전",
    lines = {
      { speaker = "장수", text = "고요한 새벽녘 느슨한 초소 하나면 진영 전체를 흔들 수 있지." },
      { speaker = "능통", text = "강변에서 단련된 내 눈에는 그런 발소리도 훤히 들리는 법이라오!" },
    },
  },
  [pair_key("장익", "관흥")] = {
    title = "후방 엄호의 규율과 선봉 돌파의 신뢰",
    lines = {
      { speaker = "장익", text = "앞줄이 힘껏 치고 나갈 수 있도록 뒤쪽 대열을 반듯하게 지키겠소." },
      { speaker = "관흥", text = "장군께서 등 뒤를 맡아 주시니 망설임 없이 앞을 가르겠습니다!" },
    },
  },
  [pair_key("전위", "관평")] = {
    title = "무쇠 같은 쌍극과 침착한 방패의 듬직한 합작",
    lines = {
      { speaker = "전위", text = "본막 앞에서는 잔꾀보다 끝까지 버티는 어깨가 제일 쓸모 있지!" },
      { speaker = "관평", text = "장군의 묵직한 충의가 진영 전체를 산악처럼 받쳐 주는군요." },
    },
  },
  [pair_key("정보", "강유")] = {
    title = "강동 노장의 연륜과 북벌 청년의 깊은 존경",
    lines = {
      { speaker = "정보", text = "오랜 세월 버텨 온 깃발에는 화려함보다 묵묵한 인내가 배어 있다네." },
      { speaker = "강유", text = "어르신께서 닦으신 그 든든한 발자취를 제 길의 본보기로 삼겠습니다." },
    },
  },
  [pair_key("진군", "관흥")] = {
    title = "맑은 인재 제도의 기틀과 젊은 장수의 다짐",
    lines = {
      { speaker = "진군", text = "고을마다 숨은 인재를 공정히 세우는 일이 백 년의 초석이 되지요." },
      { speaker = "관흥", text = "조정의 반듯한 기강이 서 있으니 전장의 장병들도 힘을 얻습니다." },
    },
  },
  [pair_key("비의", "관흥")] = {
    title = "너그러운 조정의 웃음과 젊은 선봉의 굳은 서약",
    lines = {
      { speaker = "비의", text = "바쁜 정무 속에서도 마음을 가볍게 두어야 먼 길을 지치지 않고 갑니다." },
      { speaker = "관흥", text = "공께서 조정의 화기를 지켜 주시니 저도 전장에서 흔들리지 않겠습니다." },
    },
  },
  [pair_key("장완", "관흥")] = {
    title = "묵직한 후방의 보급과 출정 앞둔 청년의 감사",
    lines = {
      { speaker = "장완", text = "화려한 공적보다 군량이 끊기지 않도록 챙기는 일이 제 소임입니다." },
      { speaker = "관흥", text = "선생의 차분한 안배 덕분에 장병들이 든든한 마음으로 창을 듭니다." },
    },
  },
  [pair_key("만총", "관흥")] = {
    title = "굳건한 성벽의 설계와 정면 돌파를 꿈꾸는 눈빛",
    lines = {
      { speaker = "만총", text = "적의 기세가 거셀수록 돌을 낮게 쌓고 해자를 깊게 파야 오래 버팁니다." },
      { speaker = "관흥", text = "공격의 칼날만큼이나 단단한 수비의 이치를 깊이 새겨 두겠습니다." },
    },
  },
  [pair_key("정봉", "관흥")] = {
    title = "눈보라 속 기습의 기백과 젊은 장수의 경탄",
    lines = {
      { speaker = "정봉", text = "강바람이 매서운 밤일수록 적의 빈틈이 가장 먼저 드러나는 법이오." },
      { speaker = "관흥", text = "노련한 장군께서 짚어 주신 타이밍을 제 전술에 꼭 담아 가겠습니다." },
    },
  },
  [pair_key("곽회", "강유")] = {
    title = "서북 고갯길의 지형과 두 지략가의 팽팽한 마주침",
    lines = {
      { speaker = "곽회", text = "산길이 험한 곳에서는 병력 수보다 물길 하나를 쥔 쪽이 먼저 웃소." },
      { speaker = "강유", text = "장군의 꼼꼼한 눈썰미가 참으로 무섭습니다만 물러설 수는 없습니다." },
    },
  },
  [pair_key("사마사", "능통")] = {
    title = "절제된 냉철함과 강동 맹장의 뜨거운 직언",
    lines = {
      { speaker = "사마사", text = "감정에 휘둘리는 장수는 한 번의 승리를 얻어도 큰 판을 놓치게 됩니다." },
      { speaker = "능통", text = "이치도 귀하나 때로는 뜨거운 피가 장병의 발걸음을 먼저 움직이는 법이오." },
    },
  },
  [pair_key("괴월", "관흥")] = {
    title = "형주 명사의 조언과 젊은 장수의 경청",
    lines = {
      { speaker = "괴월", text = "칼을 뽑기 전에 백성의 마음이 어느 쪽으로 기우는지 먼저 살피시오." },
      { speaker = "관흥", text = "어르신의 차분한 말씀 속에 큰 싸움을 이기는 길이 담겨 있습니다." },
    },
  },
  [pair_key("동윤", "관평")] = {
    title = "바른 법도의 울타리와 충직한 장수의 화답",
    lines = {
      { speaker = "동윤", text = "안팎의 기강이 맑아야만 전장의 노고가 빛을 바래지 않는 법입니다." },
      { speaker = "관평", text = "그 바른 뜻에 어긋나지 않도록 진영의 규율을 굳게 지키겠습니다." },
    },
  },
  [pair_key("방덕", "관흥")] = {
    title = "굽히지 않는 서량 기병의 투혼과 젊은 장수의 결의",
    lines = {
      { speaker = "방덕", text = "말 위에 오른 이상 뒤를 돌아볼 여유 따위는 품지 않는 것이 내 도리요." },
      { speaker = "관흥", text = "그 묵직한 투혼을 마주하니 제 창끝도 한층 더 단단해지는 듯합니다." },
    },
  },
  [pair_key("엄안", "여몽")] = {
    title = "파촉 노장의 자존심과 강동 지장의 정중한 예우",
    lines = {
      { speaker = "엄안", text = "고개 숙여 목숨을 구걸하는 늙은이였다면 애초에 이 성문을 닫지 않았소." },
      { speaker = "여몽", text = "장군의 꺾이지 않는 절개에 강동의 후학으로서 깊은 경의를 표합니다." },
    },
  },
  [pair_key("괴량", "능통")] = {
    title = "형주 모사의 차분한 시선과 강동 선봉의 물음",
    lines = {
      { speaker = "괴량", text = "강물이 잔잔해 보일수록 물밑의 소용돌이를 먼저 읽어야 배가 뒤집히지 않소." },
      { speaker = "능통", text = "앞만 보고 달리던 제 걸음에 좋은 고삐가 되어 주는 말씀이구려." },
    },
  },
  [pair_key("마량", "관흥")] = {
    title = "흰 눈썹 문신의 서신과 젊은 장수의 화답",
    lines = {
      { speaker = "마량", text = "먼 동맹을 붙드는 것은 칼날이 아니라 약속을 지키는 정성스러운 편지 한 장입니다." },
      { speaker = "관흥", text = "공의 고운 뜻이 전해지도록 저 또한 전장에서 예의를 잃지 않겠습니다." },
    },
  },
  [pair_key("미축", "관흥")] = {
    title = "두터운 가문의 헌신과 젊은 장수의 경의",
    lines = {
      { speaker = "미축", text = "어려운 시절부터 함께 나눈 쌀 한 톨이 오늘의 큰 뜻을 일군 뿌리이지요." },
      { speaker = "관흥", text = "선배들께서 지켜 오신 그 따뜻한 의리를 제 대에서도 이어 가겠습니다." },
    },
  },
  [pair_key("왕윤", "관평")] = {
    title = "조정을 근심하는 노신과 굳건한 충의의 장수",
    lines = {
      { speaker = "왕윤", text = "흔들리는 사직을 바로 세우려면 밤잠을 줄여가며 버티는 충신이 필요합니다." },
      { speaker = "관평", text = "장졸의 땀방울이 헛되지 않도록 저도 끝까지 바른 길을 걷겠습니다." },
    },
  },
  [pair_key("왕평", "관흥")] = {
    title = "산성 보루의 침착함과 선봉 창기의 패기",
    lines = {
      { speaker = "왕평", text = "글을 많이 알지는 못하나 군사가 밟고 설 땅의 높낮이는 누구보다 먼저 봅니다." },
      { speaker = "관흥", text = "장군의 듬직한 진법 곁에 설 수 있으니 오늘 싸움은 마음이 든든하구려." },
    },
  },
  [pair_key("유표", "능통")] = {
    title = "형주 태수의 관용과 강동 젊은 장수의 기개",
    lines = {
      { speaker = "유표", text = "칼을 거두고 학문을 가까이하는 곳마다 백성들의 웃음소리가 오래 머무는 법이오." },
      { speaker = "능통", text = "그 평화를 지키기 위해서라도 강 위의 노를 더욱 힘차게 저어야겠구려." },
    },
  },
  [pair_key("전풍", "능통")] = {
    title = "굽히지 않는 직언과 불같은 충정의 맞장구",
    lines = {
      { speaker = "전풍", text = "주군의 귀에 거슬린다 하여 옳은 말을 삼킨다면 신하 된 도리가 아니오." },
      { speaker = "능통", text = "시원한 성미가 꼭 제 마음 같소! 언젠가 술잔이라도 기울여 봅시다." },
    },
  },
  [pair_key("제갈근", "능통")] = {
    title = "온화한 중재의 말씨와 맹장의 수긍",
    lines = {
      { speaker = "제갈근", text = "같은 깃발 아래 선 형제들이라면 날 선 말보다 둥근 손짓이 먼저 오가야 하지요." },
      { speaker = "능통", text = "공께서 그렇게 나서 주시니 저도 고집을 조금 접어 두겠습니다." },
    },
  },
  [pair_key("조비", "관흥")] = {
    title = "절제된 문장의 위엄과 젊은 장수의 맑은 기백",
    lines = {
      { speaker = "조비", text = "전장의 승패는 잠시이나 역사의 붓끝은 천 년을 가니 말과 행동을 삼가야 하오." },
      { speaker = "관흥", text = "제 이름 석 자가 부끄럽지 않도록 오늘도 떳떳하게 창을 들겠습니다." },
    },
  },
  [pair_key("비의", "관평")] = {
    title = "부드러운 조정의 품격과 단단한 군영의 기둥",
    lines = {
      { speaker = "비의", text = "전선에서 묵묵히 중심을 잡아 주는 장수가 있으니 조정도 한결 숨통이 트입니다." },
      { speaker = "관평", text = "공의 너그러운 조율이 있는 한 우리 진영의 마음은 하나로 모일 것입니다." },
    },
  },
  [pair_key("장완", "관평")] = {
    title = "조용한 내정의 기틀과 든든한 진영의 신뢰",
    lines = {
      { speaker = "장완", text = "군량과 의복이 제때 닿도록 챙기는 일만큼은 결코 늦추지 않겠습니다." },
      { speaker = "관평", text = "공께서 뒤를 받쳐 주시니 병사들이 한결 가벼운 마음으로 경계에 섭니다." },
    },
  },
  [pair_key("만총", "관평")] = {
    title = "성루 위의 신중한 점검과 흔들림 없는 수비 의지",
    lines = {
      { speaker = "만총", text = "성문의 빗장 하나도 헐거우면 밤새 쏟아지는 기습을 막아 내기 어렵습니다." },
      { speaker = "관평", text = "장군의 꼼꼼한 안목에 따라 오늘 밤 교대 순찰부터 다시 조여 두겠습니다." },
    },
  },
  [pair_key("정봉", "관평")] = {
    title = "날랜 기습의 기백과 묵직한 방패의 조화",
    lines = {
      { speaker = "정봉", text = "적이 방심한 틈을 파고드는 데는 주저 없는 발걸음이 가장 큰 무기요." },
      { speaker = "관평", text = "앞에서 틈을 열어 주신다면 제가 뒤에서 빈틈없이 진형을 지켜 내겠소." },
    },
  },
  [pair_key("곽회", "능통")] = {
    title = "서북 산악의 지략과 강동 맹장의 거침없는 패기",
    lines = {
      { speaker = "곽회", text = "험한 골짜기에서는 빠른 말발굽도 미리 쳐 둔 목책을 넘기 쉽지 않소." },
      { speaker = "능통", text = "그 목책이 어디까지 버티는지 직접 부딪혀 보고 싶은 마음이 솟구치는구려." },
    },
  },
  [pair_key("사마사", "조운")] = {
    title = "서늘한 셈법과 맑은 충의의 장수가 나눈 짧은 문답",
    lines = {
      { speaker = "사마사", text = "난세를 건너는 데는 뜨거운 의기만큼이나 차가운 판단이 필요합니다." },
      { speaker = "조운", text = "판단은 날카로울수록 좋으나 그 칼끝이 향할 곳은 언제나 백성이어야 하오." },
    },
  },
  [pair_key("종요", "관흥")] = {
    title = "고아한 서예의 경지와 젊은 무인의 단정한 배움",
    lines = {
      { speaker = "종요", text = "붓을 잡는 손에 흔들림이 없어야 마음속의 큰 뜻도 반듯하게 서는 법이지요." },
      { speaker = "관흥", text = "어르신의 정갈한 글씨를 보니 창을 쥘 때도 호흡을 더욱 가다듬게 됩니다." },
    },
  },
  [pair_key("가규", "능통")] = {
    title = "운하를 연 치수의 눈썰미와 강 위를 누비는 기세",
    lines = {
      { speaker = "가규", text = "물길을 새로 트면 군량이 열 배는 빠르게 닿아 싸움의 판도가 달라지오." },
      { speaker = "능통", text = "뱃길 사정만큼은 저도 잘 아니 장군의 솜씨가 참으로 든든하게 느껴집니다." },
    },
  },
  [pair_key("공융", "능통")] = {
    title = "호방한 문인의 풍류와 강동 청년의 솔직한 웃음",
    lines = {
      { speaker = "공융", text = "세상이 시끄러울수록 좋은 술과 맑은 벗을 곁에 두는 풍류가 귀한 법이오." },
      { speaker = "능통", text = "호쾌한 말씀을 들으니 전선의 무거운 시름이 잠시나마 씻겨 내려가는군요." },
    },
  },
  [pair_key("노식", "능통")] = {
    title = "노장 학자의 품격과 젊은 장수의 공손한 인사",
    lines = {
      { speaker = "노식", text = "군사를 거느리는 자가 먼저 예의를 지키면 적조차 함부로 얕보지 못하오." },
      { speaker = "능통", text = "스승의 가르침을 듣는 듯합니다. 오늘도 마음을 바로 세워 나서겠습니다." },
    },
  },
  [pair_key("도겸", "관흥")] = {
    title = "서주 백성을 아끼던 온화함과 젊은 장수의 수호 맹세",
    lines = {
      { speaker = "도겸", text = "거친 싸움 속에서도 백성이 쉴 작은 마당 하나쯤은 남겨 두어야 하지 않겠소." },
      { speaker = "관흥", text = "어르신의 따뜻한 바람이 헛되지 않도록 제 창끝으로 평온을 지켜 내겠습니다." },
    },
  },
  [pair_key("비의", "능통")] = {
    title = "너그러운 조정의 조율과 강동 맹장의 환한 화답",
    lines = {
      { speaker = "비의", text = "전장의 불꽃이 아무리 거세도 돌아와 쉴 곳은 따뜻해야 장수가 오래갑니다." },
      { speaker = "능통", text = "그렇게 챙겨 주시니 강 바람 맞으며 싸운 고단함이 단번에 날아가는군요." },
    },
  },
  [pair_key("장완", "능통")] = {
    title = "차분한 후방 살림과 불같은 선봉의 든든한 교감",
    lines = {
      { speaker = "장완", text = "전선에 필요한 물자라면 말하지 않으셔도 제가 먼저 채워 두겠습니다." },
      { speaker = "능통", text = "이런 분이 뒤에 버티고 계시니 저희가 앞만 보고 달릴 수 있는 겁니다." },
    },
  },
  [pair_key("만총", "강유")] = {
    title = "굳건한 수성 설계와 북벌 지략가의 날카로운 공방",
    lines = {
      { speaker = "만총", text = "성벽을 높이 쌓아 두면 어떤 기습도 제 풀에 지쳐 물러서기 마련이오." },
      { speaker = "강유", text = "그 단단한 성벽 너머의 틈을 찾아내는 것이 바로 제 몫입니다." },
    },
  },
  [pair_key("방덕", "능통")] = {
    title = "서량 기병의 묵직한 창과 강동 수군의 민첩한 도법",
    lines = {
      { speaker = "방덕", text = "물 위에서 날렵한 그대와 평야에서 정면으로 한 번 겨뤄 보고 싶소." },
      { speaker = "능통", text = "저 역시 장군의 호쾌한 기세를 가까이서 마주하니 피가 뜨거워지는구려." },
    },
  },
  [pair_key("서성", "마대")] = {
    title = "가짜 성벽의 기지와 서량 기병의 정직한 기동",
    lines = {
      { speaker = "서성", text = "돌이 없어도 갈대와 깃발로 적의 걸음을 멈추게 할 수 있는 법이지요." },
      { speaker = "마대", text = "장군의 번뜩이는 재치와 제 기병의 속도가 맞물리면 참으로 무서울 겁니다." },
    },
  },
  [pair_key("우금", "관평")] = {
    title = "엄격한 군율의 사도와 묵묵한 진영 수호자의 대화",
    lines = {
      { speaker = "우금", text = "법령이 한 번 무너지면 수천의 병력도 한 줌의 모래처럼 흩어지고 마오." },
      { speaker = "관평", text = "규율을 뼈대로 삼되 장병의 마음까지 함께 살피려 늘 애쓰고 있습니다." },
    },
  },
  [pair_key("정봉", "마대")] = {
    title = "눈길 기습의 노장과 서량 별동대의 기민한 교류",
    lines = {
      { speaker = "정봉", text = "가벼운 발걸음으로 적의 측면을 치는 맛은 겪어 본 장수만 알지." },
      { speaker = "마대", text = "어르신의 날랜 안목을 듣다 보니 제 말발굽도 벌써 근질거립니다." },
    },
  },
  [pair_key("조홍", "관평")] = {
    title = "거친 선봉의 투혼과 단단한 방패의 짧은 마주침",
    lines = {
      { speaker = "조홍", text = "위기가 닥쳤을 때 먼저 몸을 던지는 자가 진짜 장수의 이름값을 하오." },
      { speaker = "관평", text = "그 뜨거운 충성만큼은 어느 진영이든 가볍게 볼 수 없는 것이지요." },
    },
  },
  [pair_key("채모", "관흥")] = {
    title = "형주 수군의 물길 지식과 젊은 장수의 탐구심",
    lines = {
      { speaker = "채모", text = "강폭이 좁아지는 목에서는 큰 배보다 작은 쾌선이 먼저 판을 흔듭니다." },
      { speaker = "관흥", text = "물 위의 이치를 소상히 일러 주시니 전장의 시야가 한층 넓어졌습니다." },
    },
  },
  [pair_key("감택", "관흥")] = {
    title = "서생을 넘은 담대한 지략과 젊은 선봉의 존경",
    lines = {
      { speaker = "감택", text = "글을 읽던 손으로도 결단이 서는 날에는 천하의 물줄기를 바꿀 수 있지요." },
      { speaker = "관흥", text = "조용한 모습 속에 숨은 그 큰 담력에 진심으로 고개를 숙입니다." },
    },
  },
  [pair_key("괴월", "조운")] = {
    title = "형주 명사의 신중한 안목과 상산 명장의 담백한 신의",
    lines = {
      { speaker = "괴월", text = "장군의 깃발이 지나가는 곳마다 백성들의 집 문이 닫히지 않는 까닭을 알겠소." },
      { speaker = "조운", text = "창끝을 겨누어야 할 곳과 지켜 주어야 할 곳을 잊지 않으려 할 뿐이오." },
    },
  },
  [pair_key("동윤", "여몽")] = {
    title = "궁중의 바른 법도와 학문을 품은 장수의 교감",
    lines = {
      { speaker = "동윤", text = "무인이라 해도 스스로를 닦기를 멈추지 않으면 지혜의 깊이가 달라집니다." },
      { speaker = "여몽", text = "공의 올곧은 성품을 가까이서 보니 제 공부도 아직 갈 길이 멀군요." },
    },
  },
  [pair_key("주창", "여몽")] = {
    title = "우직한 의리의 대장부와 치밀한 지장의 유쾌한 대조",
    lines = {
      { speaker = "주창", text = "복잡한 셈은 잘 모르지만 주군의 명을 끝까지 지키는 일이라면 누구보다 빠르오!" },
      { speaker = "여몽", text = "그 꾸밈없는 충성심만큼은 어떤 계책으로도 흉내 낼 수 없는 귀한 힘이오." },
    },
  },
  [pair_key("사섭", "능통")] = {
    title = "남방의 평온을 지킨 노태수와 강동 청년의 만남",
    lines = {
      { speaker = "사섭", text = "먼 변방까지 바람을 잠재우려면 칼보다 따뜻한 인사를 먼저 건네야 하지요." },
      { speaker = "능통", text = "오랜 세월 평화를 일궈 오신 어르신의 연륜이 참으로 깊게 느껴집니다." },
    },
  },
  [pair_key("손건", "능통")] = {
    title = "사절의 온화한 말솜씨와 선봉의 든든한 호위",
    lines = {
      { speaker = "손건", text = "먼 길을 오갈 때 장군처럼 듬직한 장수가 곁에 있으면 마음이 놓이지요." },
      { speaker = "능통", text = "공께서 귀한 약속을 맺고 오실 수 있도록 제가 앞길을 말끔히 지키겠습니다." },
    },
  },
  [pair_key("악진", "관흥")] = {
    title = "가장 먼저 성벽을 오르던 노장과 젊은 선봉의 승부욕",
    lines = {
      { speaker = "악진", text = "몸집이 작다고 망설이면 어느새 다른 이의 깃발이 성루에 먼저 꽂히는 법이오." },
      { speaker = "관흥", text = "장군의 거침없는 투지를 본받아 저도 결코 첫걸음을 늦추지 않겠습니다." },
    },
  },
  [pair_key("안량", "관평")] = {
    title = "하북 맹장의 드센 기세와 차분한 방패의 팽팽한 긴장",
    lines = {
      { speaker = "안량", text = "내 칼바람을 정면으로 받아 낼 수 있는 젊은 장수가 여기 또 있구나." },
      { speaker = "관평", text = "기세가 거세도 흐트러지지 않는 대열로 끝까지 맞서 보겠습니다." },
    },
  },
  [pair_key("양수", "관흥")] = {
    title = "재기 넘치는 문사의 눈치와 묵직한 무인의 소신",
    lines = {
      { speaker = "양수", text = "남들보다 한 발 먼저 뜻을 읽는 일은 편리하나 때로는 화를 부르기도 하지요." },
      { speaker = "관흥", text = "앞뒤를 재는 재주보다 눈앞의 도리를 지키는 쪽이 제게는 더 어울립니다." },
    },
  },
  [pair_key("왕랑", "능통")] = {
    title = "노학자의 긴 변설과 젊은 장수의 직설적인 대꾸",
    lines = {
      { speaker = "왕랑", text = "때로는 긴 논변 하나가 수만 명의 군사를 물러서게 만들기도 하는 법이오." },
      { speaker = "능통", text = "말이 길어질수록 칼을 쥔 손만 근질거리니 요점만 짧게 들려주시지요." },
    },
  },
  [pair_key("마량", "능통")] = {
    title = "곱게 다듬은 화친의 뜻과 강동 장수의 솔직한 신뢰",
    lines = {
      { speaker = "마량", text = "서로 돕기로 맺은 언약을 지키면 거친 강물도 든든한 울타리가 됩니다." },
      { speaker = "능통", text = "공처럼 진심을 말하는 분이 계시니 우리 동맹의 뿌리가 참으로 튼튼하군요." },
    },
  },
  [pair_key("공손찬", "문추")] = {
    title = "북방 초원에서 마주한 백마와 하북 기창의 기세",
    lines = {
      { speaker = "공손찬", text = "유주의 바람을 가르던 백마의 속도를 하북의 창이 따라잡을 수 있겠소!" },
      { speaker = "문추", text = "빠른 말발굽도 거센 정면 돌파 앞에서는 오래 버티지 못할 것이오!" },
    },
  },
  [pair_key("방통", "유기")] = {
    title = "형주 물길 위에서 나눈 젊은 태수의 걱정과 책사의 조언",
    lines = {
      { speaker = "유기", text = "사방이 험한 시국에 강하의 백성들을 어떻게 지켜야 할지 마음이 무겁소." },
      { speaker = "방통", text = "무리하게 맞서기보다 물줄기의 흐름을 따라 버틸 터전을 먼저 다지십시오." },
    },
  },
  [pair_key("사마소", "정욱")] = {
    title = "조정의 긴 셈법과 노모사가 건네는 차가운 경계",
    lines = {
      { speaker = "사마소", text = "때가 오기를 기다리며 주변의 호흡을 맞추는 일이 가장 어려운 법이지요." },
      { speaker = "정욱", text = "인내는 미덕이나 틈을 보이는 순간 사방에서 칼날이 날아든다는 것을 잊지 마시오." },
    },
  },
  [pair_key("고순", "장임")] = {
    title = "과묵한 함진영 장수와 촉의 명장이 나눈 규율의 문답",
    lines = {
      { speaker = "고순", text = "군령이 엄정하고 훈련이 곧으면 작은 부대로도 거센 공세를 꺾을 수 있습니다." },
      { speaker = "장임", text = "험준한 지형과 단정한 대오가 맞물리면 천 군의 기세도 쉽게 무너지지 않소." },
    },
  },
  [pair_key("마등", "엄안")] = {
    title = "서량의 모래바람과 파촉 산성의 노장들이 나눈 교감",
    lines = {
      { speaker = "마등", text = "세월이 흘러도 말 위에서 바라보는 지평선은 언제나 가슴을 뛰게 하구려." },
      { speaker = "엄안", text = "머리털이 세었다고 꺾일 기백이면 애초에 이 험한 성문도 지키지 않았소." },
    },
  },
  [pair_key("맹획", "반장")] = {
    title = "밀림의 거친 기개와 강동 수장수의 맞부딪힌 자존심",
    lines = {
      { speaker = "맹획", text = "험한 골짜기와 비탈길에서 우리 남중 전사들의 발걸음을 당해 낼 자는 없소!" },
      { speaker = "반장", text = "거친 지형이라도 대오를 단단히 세워 밀고 들어가면 길은 열리기 마련이오." },
    },
  },
  [pair_key("서서", "순유")] = {
    title = "조용한 두 책략가가 촛불 아래에서 짚어 본 승부의 결",
    lines = {
      { speaker = "서서", text = "겉으로 드러난 병력 숫자보다 적의 보급선이 꺾이는 지점이 더 중요합니다." },
      { speaker = "순유", text = "그대와 같은 안목을 가진 이가 곁에 있으니 복잡한 판세도 한결 맑아지는군요." },
    },
  },
  [pair_key("오의", "요화")] = {
    title = "북방 요충지를 지키는 원로 장수와 백전노장의 든든한 호흡",
    lines = {
      { speaker = "오의", text = "산악 관문은 한 번 놓치면 되찾기 어려우니 교대 시각을 어긋남 없이 지킵시다." },
      { speaker = "요화", text = "밤바람이 차더라도 초소의 등불과 경계 신호만큼은 제가 끝까지 챙기겠습니다." },
    },
  },
  [pair_key("공손찬", "여포")] = {
    title = "드넓은 북쪽 들판을 달리는 두 맹장의 자존심",
    lines = {
      { speaker = "공손찬", text = "이 넓은 평야에서 백마의 진형을 뚫고 들어올 기마가 있다면 나서 보시오!" },
      { speaker = "여포", text = "적토의 말발굽 소리가 울리면 그 어떤 진형도 순식간에 갈라질 뿐이오!" },
    },
  },
  [pair_key("방통", "정욱")] = {
    title = "기발한 연환의 발상과 단호한 수비의 정면 대화",
    lines = {
      { speaker = "방통", text = "누구나 안전하다고 믿는 배치 속에 가장 큰 허점이 숨어 있는 법이지요." },
      { speaker = "정욱", text = "날카로운 착안이나 그 빈틈을 노리기 전에 먼저 자기 뒤를 살펴야 할 것이오." },
    },
  },
  [pair_key("장제", "장포")] = {
    title = "서량의 거친 기마 장수와 젊은 촉한의 선봉이 마주친 기백",
    lines = {
      { speaker = "장제", text = "먼지 바람을 뚫고 살아남아 온 기병의 눈빛은 쉽게 꺾이지 않는 법이지." },
      { speaker = "장포", text = "옛 전장의 경험이 크시다 해도 지금의 돌파 기세만큼은 양보할 수 없소!" },
    },
  },
  [pair_key("제갈각", "조창")] = {
    title = "재기 발랄한 책략의 혀와 거침없는 무장의 직설",
    lines = {
      { speaker = "제갈각", text = "전장의 승부는 칼을 휘두르기 전에 이미 머릿속 계산으로 절반이 갈리지요." },
      { speaker = "조창", text = "좋은 말이나 눈앞의 적진이 열렸을 때 먼저 치고 들어가는 건 결국 내 창이오!" },
    },
  },
  [pair_key("주태", "한수")] = {
    title = "상처로 새겨진 충절과 서쪽 관문을 지켜 온 경계심",
    lines = {
      { speaker = "주태", text = "주군을 지키는 데 말이 길 필요는 없소. 앞을 막으면 베어 넘길 뿐이오." },
      { speaker = "한수", text = "묵묵히 등을 지키는 저런 충신이 곁에 있으면 어떤 진영도 쉽게 무너지지 않겠군." },
    },
  },
  [pair_key("화타", "황조")] = {
    title = "강안 수장의 성급한 기질과 명의의 차분한 처방",
    lines = {
      { speaker = "화타", text = "몸이 상해도 성급히 다그치면 흉터보다 더 깊은 병이 남기 마련이오." },
      { speaker = "황조", text = "성격이 급하다고 핀잔을 주시지만 장병들을 살리는 솜씨만큼은 고맙게 여기겠소." },
    },
  },
  [pair_key("장제", "제갈각")] = {
    title = "거친 야전의 노장과 날카로운 젊은 모사의 계산된 문답",
    lines = {
      { speaker = "장제", text = "종이 위에서는 쉽게 움직이는 군사도 험한 들판에선 땀과 피로 버티는 법이오." },
      { speaker = "제갈각", text = "그 노고를 가볍게 여기지 않기에 더 적은 희생으로 이기는 길을 찾으려는 것이지요." },
    },
  },
  [pair_key("장포", "조창")] = {
    title = "사자후를 닮은 젊은 호장과 황수아의 불꽃 튀는 대결 의식",
    lines = {
      { speaker = "장포", text = "수염이 누런 맹장이라고 들었는데 오늘 기세로 한 번 맞붙어 보고 싶었소!" },
      { speaker = "조창", text = "패기 넘치는 그 목소리, 마음에 드오! 선봉에서 누가 더 빠른지 겨뤄 봅시다!" },
    },
  },
  [pair_key("한수", "황조")] = {
    title = "변방과 강안을 오래 지켜 온 두 노장의 냉정한 현실 감각",
    lines = {
      { speaker = "한수", text = "중앙의 영웅들이 떠들썩해도 변방의 바람은 결국 제 힘으로 막아 내야 하지." },
      { speaker = "황조", text = "말이 통하구려. 남의 약속만 믿다가는 제 강변부터 내주기 십상이니까." },
    },
  },
  [pair_key("장제", "한수")] = {
    title = "서쪽 모래바람 속에서 맺은 묵직한 신의와 경계",
    lines = {
      { speaker = "장제", text = "험한 서량 길을 함께 달려 온 사이라 서로의 속내는 굳이 숨길 필요 없겠지." },
      { speaker = "한수", text = "그래도 천하가 어지러울수록 말보다 행동으로 신의를 보여야 오래가는 법이오." },
    },
  },
  [pair_key("장포", "화타")] = {
    title = "돌격을 멈추지 않는 젊은 장수와 부상을 염려하는 명의",
    lines = {
      { speaker = "장포", text = "작은 생채기 하나 때문에 선봉에서 물러서면 부하들이 무어라 하겠습니까!" },
      { speaker = "화타", text = "몸을 돌보지 않는 용기는 다음 싸움을 잃게 만드는 법이니 잠자코 붕대부터 감으시오." },
    },
  },
  [pair_key("제갈각", "황조")] = {
    title = "오나라 젊은 재사의 자신감과 형주 수장의 거친 반문",
    lines = {
      { speaker = "제갈각", text = "강물의 흐름을 읽을 줄 알면 적은 병력으로도 넓은 강안을 틀어쥘 수 있답니다." },
      { speaker = "황조", text = "말재주로 물살이 잦아드는지 어디 거센 여울목 앞에서 한 번 보여 주시오!" },
    },
  },
  [pair_key("곽사", "장각")] = {
    title = "황건의 외침과 서량 기병의 거친 야심이 스친 들판",
    lines = {
      { speaker = "곽사", text = "부적 몇 장으로 성벽을 무너뜨릴 수 있다면 병장기는 무엇 하러 들겠소!" },
      { speaker = "장각", text = "사람들의 굶주림과 원성이 모이면 창칼보다 더 무서운 물결이 일어나는 법이오." },
    },
  },
  [pair_key("동탁", "유언")] = {
    title = "서쪽에서 올라온 권신과 촉의 노회한 종실이 나눈 눈치 싸움",
    lines = {
      { speaker = "동탁", text = "낙양의 질서가 무너진 마당에 힘없는 예법 따위는 아무 소용도 없노라." },
      { speaker = "유언", text = "변방은 변방 나름의 안정을 지킬 뿐이니 중앙의 불길은 사양하겠소이다." },
    },
  },
  [pair_key("원술", "유선")] = {
    title = "화려한 허세를 앞세운 명문과 온화한 황제의 담담한 대비",
    lines = {
      { speaker = "원술", text = "사세삼공의 권위와 풍부한 재력이야말로 천하의 질서를 세우는 잣대지." },
      { speaker = "유선", text = "화려한 이름보다 백성이 편안히 잠드는 하루가 더 소중하지 않겠소." },
    },
  },
  [pair_key("육항", "장굉")] = {
    title = "강동의 기둥을 이을 명장과 원로 문사가 나눈 안정의 도",
    lines = {
      { speaker = "육항", text = "국경의 승리는 화려한 공적보다 흔들리지 않는 신뢰와 규율에서 비롯됩니다." },
      { speaker = "장굉", text = "젊은 장수가 이토록 깊은 식견을 지녔으니 강동의 내일이 참으로 든든하구려." },
    },
  },
  [pair_key("장임", "전위")] = {
    title = "파촉의 험한 관문과 악래의 철벽이 맞부딪힌 묵직한 기세",
    lines = {
      { speaker = "장임", text = "아무리 억센 장수라도 험한 협곡과 촘촘한 활시위는 쉽게 넘지 못할 것이오." },
      { speaker = "전위", text = "돌이 비처럼 쏟아져도 주군 앞길이라면 몸으로라도 밀고 나가겠소!" },
    },
  },
  [pair_key("조식", "종회")] = {
    title = "시심 깊은 문인과 야심 찬 재사가 나눈 글과 정세의 대화",
    lines = {
      { speaker = "조식", text = "붓끝에 진심이 실릴 때 비로소 세월이 흘러도 바래지 않는 문장이 남지요." },
      { speaker = "종회", text = "아름다운 시구도 좋지만 지금 세상을 움직이는 힘은 날카로운 판세 읽기랍니다." },
    },
  },
  [pair_key("진군", "하후패")] = {
    title = "인사 법도의 설계자와 전선 장수가 나눈 공적과 질서의 이야기",
    lines = {
      { speaker = "진군", text = "공적의 크고 작음을 분명히 가려 기록해야 장병들의 마음이 흩어지지 않습니다." },
      { speaker = "하후패", text = "공정한 잣대가 살아 있다면 험한 전선으로 달려가는 발걸음도 한결 가볍지요." },
    },
  },
  [pair_key("한당", "유언")] = {
    title = "강동 노장의 우직한 충성과 촉중 원로의 신중한 경륜",
    lines = {
      { speaker = "한당", text = "수많은 싸움을 치러 보니 결국 끝까지 버티는 건 화려한 계책이 아닌 성실함이더군요." },
      { speaker = "유언", text = "산천이 바뀌어도 흔들리지 않는 그 우직한 마음을 귀하게 여기겠소." },
    },
  },
  [pair_key("원술", "육항")] = {
    title = "눈앞의 허명을 좇는 권세가와 먼 앞날을 보는 명장의 문답",
    lines = {
      { speaker = "원술", text = "이 넓은 회남의 곡식과 재물을 쥐고 있으니 천하가 곧 내 앞에 숙이리라." },
      { speaker = "육항", text = "곳간이 가득해도 백성과 장수의 신뢰를 잃으면 하루아침에 무너지는 법입니다." },
    },
  },
  [pair_key("이각", "전위")] = {
    title = "거친 서량의 무뢰한과 흔들림 없는 철벽 호위의 마주침",
    lines = {
      { speaker = "이각", text = "천하가 다 힘으로 움직이는 판에 겁먹을 장수가 어디 있겠느냐!" },
      { speaker = "전위", text = "규율 없이 날뛰는 힘은 내 쌍철극 앞에서 오래 버티지 못할 것이오!" },
    },
  },
  [pair_key("한복", "화흠")] = {
    title = "조용한 기주의 문관과 엄정한 법도의 학자가 나눈 안정의 길",
    lines = {
      { speaker = "한복", text = "난세가 거세질수록 백성들이 믿고 기댈 수 있는 온화한 관아가 필요하지요." },
      { speaker = "화흠", text = "온화함 속에 분명한 법도가 서 있을 때 비로소 고을의 질서가 오래갑니다." },
    },
  },
  [pair_key("감녕", "노식")] = {
    title = "거친 강변의 협객과 한나라 노학자의 엇갈린 기풍",
    lines = {
      { speaker = "감녕", text = "방울 소리 울리며 치고 들어가면 적의 깃발쯤은 순식간에 빼앗을 수 있소!" },
      { speaker = "노식", text = "용맹함은 귀하나 절제와 대의가 뒷받침되어야 비로소 큰 장수가 되는 법이오." },
    },
  },
  [pair_key("마대", "만총")] = {
    title = "서량의 날랜 기병과 합비를 지켜 온 치밀한 수성가의 대화",
    lines = {
      { speaker = "마대", text = "기동력이 뛰어난 부대는 어디든 먼저 달려가 적의 옆구리를 찌를 수 있지요." },
      { speaker = "만총", text = "성벽을 높이 쌓고 물길을 다져 두면 빠른 말발굽도 제 힘을 못 쓰는 법이오." },
    },
  },
  [pair_key("사마사", "손견")] = {
    title = "냉철한 야망의 계승자와 강동 호랑이의 불같은 결단",
    lines = {
      { speaker = "사마사", text = "큰 대업을 이루려면 눈앞의 감정보다 다음 세 수를 먼저 내려다보아야지요." },
      { speaker = "손견", text = "때로는 주저 없이 칼을 뽑는 결단이 모든 셈법을 앞지르는 법이라오!" },
    },
  },
  [pair_key("유표", "장소")] = {
    title = "형주의 온건한 종실과 강동의 노련한 재상이 나눈 수성의 도",
    lines = {
      { speaker = "유표", text = "무모한 출병으로 백성의 밭을 황폐하게 만드는 일은 피하고 싶구려." },
      { speaker = "장소", text = "안과 밖을 고르게 살피어 나라의 기틀을 지키는 것이 가장 큰 용기지요." },
    },
  },
  [pair_key("진궁", "채옹")] = {
    title = "곧은 지조의 모사와 대유학자가 등불 아래에서 나눈 시대의 탄식",
    lines = {
      { speaker = "진궁", text = "예법과 도리를 잃은 세상이라 해도 끝까지 지켜야 할 선은 있는 법입니다." },
      { speaker = "채옹", text = "그대의 단단한 뜻이 꺾이지 않는다면 이 어두운 시절에도 빛은 남겠지요." },
    },
  },
  [pair_key("초선", "축융")] = {
    title = "고요한 미소의 지혜와 남중 여걸의 당당한 기백이 만난 자리",
    lines = {
      { speaker = "초선", text = "소리 없는 말 한마디로 거센 폭풍을 잠재우는 길도 분명히 있답니다." },
      { speaker = "축융", text = "부드러운 지혜든 당당한 비도든 제 자리를 지키는 힘은 다 같은 법이지!" },
    },
  },
  [pair_key("태사자", "하후연")] = {
    title = "동래의 신궁과 속공의 명장이 마주한 시위와 말발굽의 승부",
    lines = {
      { speaker = "태사자", text = "먼 거리에서도 바람을 가르는 화살 한 발이 전장의 흐름을 바꾸는 법이지요." },
      { speaker = "하후연", text = "활을 당기기 전에 이미 내 기병대가 코앞에 닿아 있을 것이오!" },
    },
  },
  [pair_key("화흠", "노식")] = {
    title = "청렴한 두 원로가 조용한 서재에서 짚어 본 조정의 기강",
    lines = {
      { speaker = "화흠", text = "어려운 시절일수록 벼슬아치의 청렴한 몸가짐이 백성의 버팀목이 됩니다." },
      { speaker = "노식", text = "사사로운 이익을 덜어 낼 때 비로소 나라의 법도가 다시 살아나는 법이지요." },
    },
  },
  [pair_key("감녕", "마대")] = {
    title = "강안의 기습 장수와 서량의 빠른 기마가 나눈 호쾌한 웃음",
    lines = {
      { speaker = "감녕", text = "물길을 타든 흙먼지를 일으키든 적의 뒤통수를 치는 쾌감은 똑같구려!" },
      { speaker = "마대", text = "호흡이 척척 맞는구먼! 다음 기습 때는 누가 더 빠른지 겨뤄 봅시다!" },
    },
  },
  [pair_key("왕랑", "요화")] = {
    title = "원로 문신의 정연한 논리와 백전노장의 묵직한 성실함",
    lines = {
      { speaker = "왕랑", text = "명분과 설득이 앞서야 싸움 뒤에 남는 상처도 그만큼 줄어드는 법이오." },
      { speaker = "요화", text = "말이 통하지 않는 전선에서는 결국 묵묵히 성문을 지키는 힘이 답이지요." },
    },
  },
  [pair_key("유기", "유장")] = {
    title = "강하와 익주를 맡았던 온화한 두 종실의 조용한 탄식",
    lines = {
      { speaker = "유기", text = "칼을 휘두르기보다 백성이 굶주리지 않게 돌보는 일이 훨씬 어렵더군요." },
      { speaker = "유장", text = "내 땅의 사람들이 평온히 지낸다면 그보다 더 바랄 것이 무엇이겠소." },
    },
  },
  [pair_key("유종", "이엄")] = {
    title = "젊은 형주 계승자와 치밀한 촉중 실무가가 나눈 수성의 대화",
    lines = {
      { speaker = "유종", text = "큰 세력들 사이에서 올바른 선택을 내리기가 이렇게 무거운 줄 몰랐습니다." },
      { speaker = "이엄", text = "당황하지 않고 곳간과 군령을 단정히 챙기는 것부터가 지키는 힘의 시작입니다." },
    },
  },
  [pair_key("장수", "장익")] = {
    title = "완성의 매서운 기마 장수와 원칙을 지키는 촉의 명장이 만난 자리",
    lines = {
      { speaker = "장수", text = "어수선한 전선일수록 빈틈을 찔러 기선을 잡는 과감함이 필요한 법이지." },
      { speaker = "장익", text = "그러나 끝까지 버틸 규율과 보급이 없다면 한 번의 기세는 오래가지 못하오." },
    },
  },
  [pair_key("정보", "황보숭")] = {
    title = "강동의 노련한 호장과 한나라 명장이 나눈 노병의 교감",
    lines = {
      { speaker = "정보", text = "수많은 전장을 지나오니 결국 흔들리지 않는 군율이 가장 큰 무기더군요." },
      { speaker = "황보숭", text = "장군의 듬직한 기상을 보니 오랜 세월 쌓아 온 공적이 눈앞에 선하구려." },
    },
  },
  [pair_key("왕랑", "유장")] = {
    title = "온건한 학자와 익주의 온순한 주인이 나눈 평화의 소망",
    lines = {
      { speaker = "왕랑", text = "싸움을 오래 끄는 것보다 백성의 삶을 보전하는 결단이 귀한 법이지요." },
      { speaker = "유장", text = "그 말에 깊이 공감하오. 괜한 고집으로 고을을 피폐하게 하고 싶지는 않구려." },
    },
  },
  [pair_key("요화", "유종")] = {
    title = "오랜 세월 전선을 지킨 노장과 형주 젊은 공자의 담담한 만남",
    lines = {
      { speaker = "요화", text = "어려운 시국이라도 맡은 자리를 묵묵히 지키다 보면 길은 열리기 마련입니다." },
      { speaker = "유종", text = " 흔들림 없는 장군의 태도에서 조용하지만 큰 용기를 얻고 갑니다." },
    },
  },
  [pair_key("유기", "이엄")] = {
    title = "부드러운 성품의 태수와 엄격한 행정가가 나눈 군수 정비론",
    lines = {
      { speaker = "유기", text = "강하의 백성들이 지치지 않도록 세금을 가볍게 조율해 두고 싶습니다." },
      { speaker = "이엄", text = "그럴수록 창고 장부와 수송 기일을 꼼꼼히 따져야 군량이 마르지 않습니다." },
    },
  },
  [pair_key("장수", "정보")] = {
    title = "날카로운 기습의 감각과 노련한 방비의 경험이 마주친 순간",
    lines = {
      { speaker = "장수", text = "경계가 느슨해지는 새벽녘이야말로 기습이 가장 빛나는 순간이지요." },
      { speaker = "정보", text = "바로 그 시각을 누구보다 잘 알기에 늘 초소의 등불을 두 배로 챙긴다오." },
    },
  },
  [pair_key("장익", "황보숭")] = {
    title = "곧은 원칙을 지키는 두 명장이 나눈 청렴한 장수의 도리",
    lines = {
      { speaker = "장익", text = "백성을 괴롭히는 싸움은 결국 아군의 신뢰까지 갉아먹는 법입니다." },
      { speaker = "황보숭", text = "젊은 장수가 그토록 맑은 뜻을 품었으니 군영의 기강이 바로 설 것이오." },
    },
  },
  [pair_key("간옹", "감택")] = {
    title = "여유로운 화술과 치밀한 학식이 조화롭게 만난 자리",
    lines = {
      { speaker = "간옹", text = "날 선 의논도 가벼운 웃음 한 번이면 부드럽게 풀리는 법이지요." },
      { speaker = "감택", text = "재치 있는 화법이 장부의 정확함과 맞물리면 조정의 일이 한결 수월합니다." },
    },
  },
  [pair_key("사마소", "여포")] = {
    title = "느긋하게 판을 읽는 모략가와 무쌍의 맹장이 나눈 대비",
    lines = {
      { speaker = "사마소", text = "거센 힘일수록 방향을 잡아 주는 고삐가 튼튼해야 오래 빛나는 법이지요." },
      { speaker = "여포", text = "나를 말 위에 올려 두면 그 어떤 셈법도 내 창끝보다 빠를 수는 없소!" },
    },
  },
  [pair_key("오의", "곽사")] = {
    title = "촉의 듬직한 관문 수장과 서량의 거친 야심이 마주친 순간",
    lines = {
      { speaker = "오의", text = "험한 고개를 지키는 것은 화려한 허세가 아닌 날마다 이어지는 경계라오." },
      { speaker = "곽사", text = "그렇게 성문만 닫고 버티다가는 들판의 주도권을 영영 잃게 될 것이오." },
    },
  },
  [pair_key("엄안", "원술")] = {
    title = "백발 노장의 곧은 절개와 명문 권세가의 거만한 문답",
    lines = {
      { speaker = "엄안", text = "재물과 명성으로 성벽을 쌓아도 백성의 마음이 떠나면 하루아침에 무너지오." },
      { speaker = "원술", text = "촌로의 고집으로 천하의 큰 흐름을 재단하려 들지 말라." },
    },
  },
  [pair_key("제갈근", "주창")] = {
    title = "온화한 강동의 외교가와 우직한 충신의 맑은 교감",
    lines = {
      { speaker = "제갈근", text = "먼 길을 오가며 뜻을 전하는 일은 말재주보다 진심에서 비롯되는 법입니다." },
      { speaker = "주창", text = "공처럼 성실하신 분이 계시니 동맹의 약속도 믿고 따를 수 있겠습니다!" },
    },
  },
  [pair_key("유선", "유언")] = {
    title = "촉을 품었던 두 종실이 고요한 정원에서 나눈 평온의 도",
    lines = {
      { speaker = "유선", text = "고을이 넓고 풍요로워도 백성이 편안히 잠들어야 진짜 태평이겠지요." },
      { speaker = "유언", text = "무리하게 다투지 않고 터전을 지키는 지혜 역시 결코 가볍지 않답니다." },
    },
  },
  [pair_key("육항", "이각")] = {
    title = "규율로 세운 강동의 명장과 난폭한 서량 기병의 선명한 대비",
    lines = {
      { speaker = "육항", text = "병사들에게 두려움만 심는 지휘는 결국 가장 먼저 등 돌리게 만드는 법입니다." },
      { speaker = "이각", text = "얌전한 말로 난세를 헤쳐 나갈 수 있다면 누가 굳이 피를 묻히겠느냐." },
    },
  },
  [pair_key("장각", "장굉")] = {
    title = "들판의 뜨거운 외침과 조정의 단정한 예법이 엇갈린 자리",
    lines = {
      { speaker = "장각", text = "백성이 굶주려 쓰러질 때 예법의 문서 몇 장이 무슨 위안이 되겠습니까." },
      { speaker = "장굉", text = "그렇다고 질서를 송두리째 무너뜨리면 더 큰 고통이 번져 나갈 뿐이오." },
    },
  },
  [pair_key("간옹", "오의")] = {
    title = "밝은 미소의 사신과 묵직한 관문 장수가 나눈 신뢰의 한담",
    lines = {
      { speaker = "간옹", text = "무거운 갑옷을 잠시 내려놓으시지요. 오늘 저녁은 가볍게 웃어 봅시다." },
      { speaker = "오의", text = "그대의 너그러운 웃음 덕분에 긴장하던 군영 분위기가 한결 부드러워졌구려." },
    },
  },
  [pair_key("감택", "사마소")] = {
    title = "치밀한 학자와 차분한 권력가가 주고받은 문서와 시국의 대화",
    lines = {
      { speaker = "감택", text = "장부의 한 줄을 바로잡으면 수천 명의 수고가 제자리를 찾는 법이지요." },
      { speaker = "사마소", text = "꼼꼼한 기록과 밝은 안목을 갖춘 이가 곁에 있으니 앞길이 든든합니다." },
    },
  },
  [pair_key("악진", "안량")] = {
    title = "성벽을 오르는 선등과 하북 기창이 맞부딪힌 불굴의 투지",
    lines = {
      { speaker = "악진", text = "키가 작고 보잘것없어 보여도 성벽 위의 첫 깃발은 늘 내 손에 있었소!" },
      { speaker = "안량", text = "그 매서운 배짱, 하북의 선봉장으로서 기꺼이 마주해 주겠소!" },
    },
  },
  [pair_key("양수", "왕윤")] = {
    title = "날카로운 재기의 문사와 깊은 근심의 사도가 나눈 조정 대화",
    lines = {
      { speaker = "양수", text = "어른의 한숨 속에 담긴 속뜻을 제가 조금은 짐작할 듯하옵니다." },
      { speaker = "왕윤", text = "총명함이 넘치는 만큼 말의 무게를 삼갈 줄 알아야 오래 살아남는 법이지." },
    },
  },
  [pair_key("조식", "종요")] = {
    title = "맑은 시구와 단정한 필체가 서재의 등불 아래 만난 순간",
    lines = {
      { speaker = "조식", text = "대인의 글씨를 보고 있자니 어지럽던 마음이 고요한 강물처럼 가라앉습니다." },
      { speaker = "종요", text = "공자의 시 속에 담긴 따뜻한 울림 역시 세월이 지나도 바래지 않으리다." },
    },
  },
  [pair_key("진군", "채모")] = {
    title = "법도의 설계자와 형주 수장이 나눈 인사와 수군 운영론",
    lines = {
      { speaker = "진군", text = "수군의 공적 역시 육군과 같은 잣대로 기록해야 불만이 남지 않습니다." },
      { speaker = "채모", text = "공정한 평가가 뒷받침된다면 강변 장수들의 사기도 한층 드높아지겠구려." },
    },
  },
  [pair_key("하후패", "한당")] = {
    title = "북방 산악을 누빈 용장과 강동의 노장이 나눈 담백한 우의",
    lines = {
      { speaker = "하후패", text = "험한 길을 오래 달려 보니 결국 끝까지 남는 건 성실한 기본기더군요." },
      { speaker = "한당", text = "젊은 장수가 그 이치를 일찍 알았으니 어떤 전선에서도 빛날 것이오." },
    },
  },
  [pair_key("악진", "양수")] = {
    title = "묵직한 선등의 땀방울과 민첩한 문서가의 눈치가 교차한 자리",
    lines = {
      { speaker = "악진", text = "전장의 문서는 짧고 분명할수록 병사들이 망설이지 않고 움직입니다." },
      { speaker = "양수", text = "불필요한 미사여구를 덜어 내고 군령의 핵심만 맑게 적어 두겠습니다." },
    },
  },
  [pair_key("안량", "왕윤")] = {
    title = "거침없는 북방 맹장과 노회한 조정 원로의 조용한 문답",
    lines = {
      { speaker = "안량", text = "조정의 예법도 중요하지만 혼란을 끝내는 건 결국 힘찬 창끝 아니겠소!" },
      { speaker = "왕윤", text = "강한 힘에 명분과 절제가 더해져야 비로소 천하가 고개를 숙이는 법이오." },
    },
  },
  [pair_key("종요", "채모")] = {
    title = "단정한 중신의 필치와 강변 수군장의 실리 감각이 만난 자리",
    lines = {
      { speaker = "종요", text = "수로의 세금과 군량 장부가 바르게 서야 강안의 방비도 오래갑니다." },
      { speaker = "채모", text = "덕분에 형주의 선단과 창고가 한결 질서 있게 돌아가고 있습니다." },
    },
  },
  [pair_key("악진", "종요")] = {
    title = "선봉의 용맹과 원로의 침착함이 서로를 존중하며 나눈 담소",
    lines = {
      { speaker = "악진", text = "성벽 아래로 화살이 쏟아져도 뒤의 행정이 든든하면 두렵지 않습니다." },
      { speaker = "종요", text = "장군의 변함없는 담력 덕분에 조정의 근심도 크게 덜었소이다." },
    },
  },
  [pair_key("안량", "채모")] = {
    title = "하북의 정예 기병과 형주 수군의 자존심이 스친 강변의 대화",
    lines = {
      { speaker = "안량", text = "넓은 들판으로 올라와 보시오. 기병의 기세가 무엇인지 보여 드리리다." },
      { speaker = "채모", text = "반대로 물길 위로 내려오시면 수군의 철벽이 어떤지 똑똑히 아실 것이오." },
    },
  },
  [pair_key("고순", "공손찬")] = {
    title = "말수 적은 함진영과 백마 의종이 마주한 규율과 기동의 대화",
    lines = {
      { speaker = "고순", text = "아무리 빠른 기병이라도 단정한 방패진 앞에서는 속도를 줄일 수밖에 없습니다." },
      { speaker = "공손찬", text = "그 견고한 대열을 뚫어 내려면 결국 더 과감한 측면 돌파가 필요하겠군." },
    },
  },
  [pair_key("도겸", "마등")] = {
    title = "서주의 너그러운 원로와 서량의 늠름한 장수가 나눈 안민의 뜻",
    lines = {
      { speaker = "도겸", text = "먼 변방을 지켜 온 수고를 생각하면 늘 고마운 마음이 먼저 듭니다." },
      { speaker = "마등", text = "고을을 따뜻하게 품어 주시는 태수 덕분에 백성들이 안심하고 지냅니다." },
    },
  },
  [pair_key("맹획", "문추")] = {
    title = "남중의 거친 호기와 하북의 맹렬한 창기병이 부딪힌 자리",
    lines = {
      { speaker = "맹획", text = "산골의 바위와 숲을 누비는 우리 전사들의 저력을 얕보지 마시오!" },
      { speaker = "문추", text = "지형이 험하든 평탄하든 내 장창 앞에서는 정면 승부뿐이지!" },
    },
  },
  [pair_key("미축", "반장")] = {
    title = "알뜰한 군수 책임자와 엄격한 수군 장수가 나눈 보급 대화",
    lines = {
      { speaker = "미축", text = "선단마다 필요한 물자를 미리 맞추어 두니 전선의 근심이 덜어졌습니다." },
      { speaker = "반장", text = "후방에서 제때 실어 주시는 덕분에 장병들의 경계도 흐트러지지 않소." },
    },
  },
  [pair_key("방통", "사섭")] = {
    title = "번뜩이는 책사의 착안과 남방 포구를 지켜 온 온건한 지혜",
    lines = {
      { speaker = "방통", text = "멀리 떨어진 항구일수록 교역의 흐름을 읽는 눈이 군사를 이깁니다." },
      { speaker = "사섭", text = "변방을 평온히 지켜 온 세월 덕분에 그 흐름을 자연스레 익혀 두었지요." },
    },
  },
  [pair_key("서서", "서성")] = {
    title = "차분한 책략가와 강동 장성의 지휘관이 짚어 본 방어선",
    lines = {
      { speaker = "서서", text = "겉으로 드러난 성벽보다 적의 보급 시간이 늘어지는 구간을 노리십시오." },
      { speaker = "서성", text = "말씀을 듣고 보니 강변 목책의 배치도 한결 효율적으로 고칠 수 있겠군요." },
    },
  },
  [pair_key("손건", "순유")] = {
    title = "성실한 사절의 예법과 깊이 있는 모사의 침착함이 만난 자리",
    lines = {
      { speaker = "손건", text = "작은 약속이라도 꾸준히 지켜야 큰 동맹의 뿌리가 흔들리지 않습니다." },
      { speaker = "순유", text = "그대의 단정한 신의야말로 복잡한 외교전에서 가장 귀한 자산이지요." },
    },
  },
  [pair_key("고순", "도겸")] = {
    title = "엄정한 정예 지휘관과 포용력 깊은 태수의 맑은 신뢰",
    lines = {
      { speaker = "고순", text = "부대의 규율을 바로 세워 두었으니 고을 안팎의 소란은 줄어들 것입니다." },
      { speaker = "도겸", text = "장군의 묵묵한 절제 덕분에 서주의 백성들이 한결 편안히 잠들겠구려." },
    },
  },
  [pair_key("공손찬", "마등")] = {
    title = "북쪽 초원과 서쪽 황야를 달리던 두 기마 맹장의 교감",
    lines = {
      { speaker = "공손찬", text = "찬 바람을 가르며 달리는 기병의 호쾌함은 어디서나 통하는 법이지요." },
      { speaker = "마등", text = "다음에 기회가 닿는다면 북방과 서량의 기마가 나란히 달려 봅시다!" },
    },
  },
  [pair_key("맹획", "미축")] = {
    title = "남중의 호방한 수령과 셈 밝은 상인이 주고받은 교역 담소",
    lines = {
      { speaker = "맹획", text = "우리 땅의 귀한 약재와 가죽이 필요하다면 당당히 거래를 트고 싶소!" },
      { speaker = "미축", text = "서로 이익이 고르게 돌아간다면 오랜 평화와 번영을 함께 누릴 수 있지요." },
    },
  },
  [pair_key("가규", "괴량")] = {
    title = "운하를 연 치밀한 목민관과 형주의 침착한 책사가 나눈 보급론",
    lines = {
      { speaker = "가규", text = "물길을 틔우고 제방을 손질해 두면 전선의 수송 속도부터 달라집니다." },
      { speaker = "괴량", text = "백성의 생활과 군수의 필요가 함께 맞아떨어지는 훌륭한 안목이군요." },
    },
  },
  [pair_key("왕평", "우금")] = {
    title = "산악 진영을 지켜 낸 두 엄격한 명장이 나눈 규율의 호흡",
    lines = {
      { speaker = "왕평", text = "군령이 흔들리지 않고 경계가 바르면 적은 틈을 찾지 못합니다." },
      { speaker = "우금", text = "화려한 공명심보다 기본을 지켜 내는 장수라야 끝까지 믿을 수 있지." },
    },
  },
  [pair_key("전풍", "조홍")] = {
    title = "곧은 직언의 모사와 주군을 끝까지 지킨 충장이 마주한 자리",
    lines = {
      { speaker = "전풍", text = "쓴소리라도 제때 귀를 기울여야 큰 화를 미리 피할 수 있습니다." },
      { speaker = "조홍", text = "진심으로 아껴 주는 말이 있다면 앞장서서 지키는 일도 한결 든든하오." },
    },
  },
  [pair_key("동탁", "왕평")] = {
    title = "난세의 거친 위압과 묵직한 산악 수비장의 흔들리지 않는 눈빛",
    lines = {
      { speaker = "동탁", text = "내 대군 앞에서 험한 산골 하나 믿고 버텨 보겠다는 것이냐!" },
      { speaker = "왕평", text = "길목을 지키고 군율을 세워 둔 한, 수적인 우세만으로 넘지는 못할 것이오." },
    },
  },
  [pair_key("감녕", "공융")] = {
    title = "강변의 호쾌한 협객과 북해의 온유한 명사가 나눈 색다른 대담",
    lines = {
      { speaker = "감녕", text = "책만 들여다보신다기에 답답할 줄 알았는데 의외로 통이 크시군요!" },
      { speaker = "공융", text = "호탕한 용기 속에 의리를 간직한 사나이라면 언제든 환영하는 법이지요." },
    },
  },
  [pair_key("괴월", "노식")] = {
    title = "형주의 냉철한 모략가와 한나라 원로 학자가 짚어 본 시국",
    lines = {
      { speaker = "괴월", text = "어지러운 때일수록 안정을 먼저 챙기는 쪽이 끝내 오래 남는 법입니다." },
      { speaker = "노식", text = "안정 속에 바른 명분이 살아 있다면 백성들의 마음도 저절로 모이겠지요." },
    },
  },
  [pair_key("동윤", "만총")] = {
    title = "곧은 간언의 문신과 철벽 수성가가 주고받은 법도와 방비의 대화",
    lines = {
      { speaker = "동윤", text = "안에서 공정한 법도가 바로 서야 바깥의 장병들도 믿고 따릅니다." },
      { speaker = "만총", text = "안팎의 기강이 함께 단단하면 어떤 적도 쉽게 성문을 넘지 못하지요." },
    },
  },
  [pair_key("종회", "주태")] = {
    title = "날카로운 젊은 재사와 상처로 말없는 호위가 나눈 대조적인 교감",
    lines = {
      { speaker = "종회", text = "빠른 셈법으로 판을 짜 두면 힘들이지 않고도 승기를 잡을 수 있습니다." },
      { speaker = "주태", text = "그 계획이 흔들릴 때 끝까지 몸으로 막아 서는 것이 제 몫이지요." },
    },
  },
  [pair_key("한복", "화타")] = {
    title = "부드러운 기주의 목민관과 백성을 돌보는 명의의 따뜻한 대화",
    lines = {
      { speaker = "한복", text = "고을에 전염병이 돌까 늘 노심초사했는데 선생께서 오시니 안심이 됩니다." },
      { speaker = "화타", text = "백성의 배고픔을 먼저 덜어 주시면 병의 기운도 한결 빠르게 잦아들지요." },
    },
  },
  [pair_key("감녕", "만총")] = {
    title = "밤물길을 누비는 기습 장수와 합비의 철벽이 맞선 긴장된 문답",
    lines = {
      { speaker = "감녕", text = "성벽을 아무리 높이 쌓아도 어둠을 타는 내 발걸음까진 막지 못할 거요!" },
      { speaker = "만총", text = "이미 물길과 목책의 빈틈을 모두 메워 두었으니 어디 한 번 뚫어 보시오." },
    },
  },
  [pair_key("장임", "초선")] = {
    title = "촉의 험한 관문과 고요한 지혜가 서로를 헤아린 짧은 만남",
    lines = {
      { speaker = "장임", text = "칼과 활만으로 지킬 수 없는 것이 있다면 그것은 사람들의 흔들리는 마음이지요." },
      { speaker = "초선", text = "그 마음을 먼저 다독일 줄 아시는 장군이야말로 참으로 단단한 수장이십니다." },
    },
  },
  [pair_key("전위", "축융")] = {
    title = "악래의 철벽과 남중 여걸의 날랜 비도가 마주한 호쾌한 기세",
    lines = {
      { speaker = "전위", text = "날아오는 비도쯤이야 이 두 팔과 방패로 얼마든지 받아 낼 수 있소!" },
      { speaker = "축융", text = "오호, 꽤나 단단한 장수로군! 내 실력을 똑똑히 보여 주지!" },
    },
  },
  [pair_key("진궁", "태사자")] = {
    title = "곧은 지조의 모사와 동래의 신궁이 나눈 신의와 의리의 대화",
    lines = {
      { speaker = "진궁", text = "약속을 지키기 위해 먼 길을 달려오는 장수는 요즘 찾아보기 어렵지요." },
      { speaker = "태사자", text = "한 번 맺은 은혜와 뜻을 저버린다면 활을 들 자격조차 없는 법이옵니다." },
    },
  },
  [pair_key("채옹", "하후연")] = {
    title = "조용한 대유학자와 질풍 같은 맹장이 나눈 글과 말의 대비",
    lines = {
      { speaker = "채옹", text = "급히 달리는 싸움일수록 뒤에 남겨 둘 기록과 예법이 더 소중해집니다." },
      { speaker = "하후연", text = "선생께서 글로 지켜 주신다면 나는 앞장서서 천 리 길을 열어 놓겠소!" },
    },
  },
  [pair_key("정욱", "곽회")] = {
    title = "냉철한 노모사와 서쪽 전선의 굳건한 방어장이 나눈 수성론",
    lines = {
      { speaker = "정욱", text = "산악의 관문은 한 번의 승패보다 긴 보급과 인내로 지켜 내는 법이오." },
      { speaker = "곽회", text = "가르침대로 성안의 식량과 우물, 야간 경계를 빈틈없이 다져 두겠습니다." },
    },
  },
  [pair_key("장임", "축융")] = {
    title = "협곡의 매복 장수와 밀림의 여전사가 주고받은 험지 전술론",
    lines = {
      { speaker = "장임", text = "가파른 바위 사이에서 기다리는 침묵이 가장 매서운 무기가 되는 법이지." },
      { speaker = "축융", text = "우리 남중 전사들도 숲의 바람 소리만 듣고 적의 위치를 먼저 알아채지!" },
    },
  },
  [pair_key("전위", "초선")] = {
    title = "거친 철벽 호위의 우직한 보호심과 따뜻한 감사의 말",
    lines = {
      { speaker = "전위", text = "어수선한 전장 곁이라 늘 걱정되지만 제 방패 뒤에 계시면 안전하오." },
      { speaker = "초선", text = "말없이 앞을 막아 서 주시는 그 든든한 마음이 가장 큰 위로가 됩니다." },
    },
  },
  [pair_key("진궁", "하후연")] = {
    title = "치밀한 모사의 계산과 속공 명장의 기동이 맞물린 작전 담소",
    lines = {
      { speaker = "진궁", text = "보급로가 꺾이는 순간을 정확히 노린다면 기습의 힘은 배가 됩니다." },
      { speaker = "하후연", text = "그 시점만 짚어 주시오. 나머지는 내 기병대의 속도로 끝내 버리리다!" },
    },
  },
  [pair_key("채옹", "태사자")] = {
    title = "묵직한 학덕의 원로와 예의 바른 신궁이 나눈 맑은 우정",
    lines = {
      { speaker = "채옹", text = "화살촉을 겨누는 손길에도 어질고 바른 뜻이 담기니 보기 좋구려." },
      { speaker = "태사자", text = "선생의 가르침을 새기며 끝까지 부끄럽지 않은 장수로 남겠습니다." },
    },
  },
  [pair_key("정욱", "마량")] = {
    title = "단호한 냉철함과 부드러운 화친의 언어가 엇갈린 외교 문답",
    lines = {
      { speaker = "정욱", text = "상대의 웃는 낯 뒤에 숨은 계산까지 읽어야 진정한 외교라 할 수 있소." },
      { speaker = "마량", text = "경계심도 중요하나 먼저 진심을 보일 때 굳게 닫힌 문도 열리는 법이지요." },
    },
  },
  [pair_key("사섭", "서서")] = {
    title = "남방의 오랜 안정과 조용한 책략가의 안목이 만난 포구",
    lines = {
      { speaker = "사섭", text = "싸움을 멀리하고 백성을 편안히 두니 먼 상선들도 스스로 찾아오더군요." },
      { speaker = "서서", text = "군사를 아끼면서 국력을 키우는 지혜가 결국 가장 단단한 방패이지요." },
    },
  },
  [pair_key("서성", "손건")] = {
    title = "강변 성루의 수장과 성실한 외교관이 나눈 신뢰의 한담",
    lines = {
      { speaker = "서성", text = "바깥의 동맹이 튼튼하니 강안 방어선도 한결 여유롭게 정비할 수 있소." },
      { speaker = "손건", text = "장군께서 물길을 굳건히 지켜 주시니 사행길의 발걸음도 가볍습니다." },
    },
  },
  [pair_key("순유", "여포")] = {
    title = "말없는 병법가의 치밀함과 천하무쌍의 직진이 대비된 순간",
    lines = {
      { speaker = "순유", text = "힘을 아껴 필요한 지점에 한 번만 쏟아부어도 전황은 크게 기웁니다." },
      { speaker = "여포", text = "좋은 말이지만 내 앞에 적이 보이면 망설이지 않고 뚫고 나갈 뿐이오!" },
    },
  },
  [pair_key("유표", "이각")] = {
    title = "형주의 온건한 종실과 거친 서량 기병의 선명한 대비",
    lines = {
      { speaker = "유표", text = "백성이 피 흘리지 않고 살아가는 질서야말로 종실이 지킬 도리입니다." },
      { speaker = "이각", text = "부드러운 말씀으로는 이 거친 난세의 굶주린 창끝을 막지 못할 것이오." },
    },
  },
  [pair_key("장소", "한복")] = {
    title = "법도를 세우는 재상과 온화한 기주 목민관이 나눈 치세론",
    lines = {
      { speaker = "장소", text = "인자한 뜻에 분명한 원칙이 더해져야 고을이 오래 평온히 유지됩니다." },
      { speaker = "한복", text = "원로의 깊은 조언을 새기며 아전과 백성을 고르게 살피겠습니다." },
    },
  },
  [pair_key("화타", "화흠")] = {
    title = "사람을 살리는 명의와 법도를 세우는 청렴한 학자의 만남",
    lines = {
      { speaker = "화타", text = "몸을 돌보는 약초나 고을을 바로잡는 법도나 결국 근본을 살리는 일이지요." },
      { speaker = "화흠", text = "맑은 마음으로 백성의 고통을 덜어 주는 점은 서로 다르지 않구려." },
    },
  },
  [pair_key("엄안", "제갈근")] = {
    title = "백발 노장의 곧은 절개와 강동 사신의 온화한 예의가 만난 자리",
    lines = {
      { speaker = "엄안", text = "겉만 번지르르한 사신은 싫어하지만 진심으로 말하는 이는 환영하오." },
      { speaker = "제갈근", text = "노장의 맑은 절개를 존중하며 정중하게 뜻을 나누고 싶습니다." },
    },
  },
  [pair_key("주창", "순유")] = {
    title = "우직한 보병 장수와 사려 깊은 책략가가 나눈 든든한 호흡",
    lines = {
      { speaker = "주창", text = "복잡한 계책은 공께 맡기고 저는 지시하신 길목을 끝까지 지키겠습니다!" },
      { speaker = "순유", text = "한결같은 믿음으로 앞장서 주니 어려운 작전도 마음이 놓이는군요." },
    },
  },
  [pair_key("엄안", "이각")] = {
    title = "파촉의 늠름한 수장과 서량의 난폭한 기세가 맞선 관문 앞",
    lines = {
      { speaker = "엄안", text = "고향의 산천을 지키려는 늙은 장수의 기백은 겁먹을 줄 모르오!" },
      { speaker = "이각", text = "백발이 성성해도 눈빛만큼은 만만치 않게 매서운 영감이로군!" },
    },
  },
  [pair_key("제갈근", "화타")] = {
    title = "부드러운 외교의 언어와 따뜻한 의술이 맑게 어우러진 대화",
    lines = {
      { speaker = "제갈근", text = "전란으로 지친 장병들에게 선생의 약처방이 큰 희망이 되고 있습니다." },
      { speaker = "화타", text = "마음을 다스려 다툼을 줄이는 공의 노력 역시 큰 약과 다르지 않지요." },
    },
  },
  [pair_key("곽사", "마량")] = {
    title = "거친 서량 기병의 눈초리와 맑은 백미의 설득이 스친 자리",
    lines = {
      { speaker = "곽사", text = "말로만 화친을 외치다가는 결국 주먹 센 쪽에 빼앗기기 십상이지." },
      { speaker = "마량", text = "약속을 지키는 신뢰가 쌓일 때 비로소 칼보다 큰 힘이 생기는 법입니다." },
    },
  },
  [pair_key("문추", "방덕")] = {
    title = "하북의 장창과 백마의 결사가 마주한 두 맹장의 묵직한 기세",
    lines = {
      { speaker = "문추", text = "어떤 전열이라도 내 창끝으로 정면에서 갈라 버릴 자신이 있소!" },
      { speaker = "방덕", text = "물러섬 없이 맞부딪히는 그 호쾌함, 참으로 반가운 적수로군!" },
    },
  },
  [pair_key("반장", "사마소")] = {
    title = "강안의 매서운 추격장과 느긋한 권력가가 나눈 시국의 문답",
    lines = {
      { speaker = "반장", text = "적이 도망칠 길목을 먼저 잠그는 것이 싸움을 끝내는 가장 빠른 길이지." },
      { speaker = "사마소", text = "철저한 대비와 기다릴 줄 아는 인내가 맞물릴 때 승부는 기울어지겠지요." },
    },
  },
  [pair_key("오의", "유기")] = {
    title = "관문을 지키는 원로 장수와 온화한 강하 태수가 나눈 신뢰",
    lines = {
      { speaker = "오의", text = "험한 전선이라도 뒤의 백성들이 평안하면 장병들도 흔들리지 않소." },
      { speaker = "유기", text = "장군께서 든든히 울타리를 지켜 주시니 고을의 살림도 한결 가볍습니다." },
    },
  },
  [pair_key("유선", "장각")] = {
    title = "고요한 평온을 바라는 군주와 백성의 아픔을 외친 이의 대비",
    lines = {
      { speaker = "유선", text = "백성이 배불리 먹고 편히 잠들 수 있는 날이 오래 이어지면 좋겠구려." },
      { speaker = "장각", text = "바로 그 간절한 소망이 이 어지러운 세상을 흔드는 불씨가 된 것이지요." },
    },
  },
  [pair_key("방통", "장수")] = {
    title = "봉추의 번뜩이는 기습안과 완성의 매서운 창기병이 만난 자리",
    lines = {
      { speaker = "방통", text = "누구나 안전하다고 믿는 밤길이야말로 가장 좋은 기습의 무대가 됩니다." },
      { speaker = "장수", text = "그 빈틈만 정확히 짚어 주시오. 나머지는 내 기병이 단숨에 끝내겠소!" },
    },
  },
  [pair_key("황조", "정보")] = {
    title = "형주 강안의 거친 수장과 강동 노장이 나눈 물길의 자존심",
    lines = {
      { speaker = "황조", text = "이 거센 여울목을 넘보려거든 배의 밑바닥부터 단단히 고쳐 오시오!" },
      { speaker = "정보", text = "오랜 세월 강바람을 맞으며 싸운 수군에게 험한 물결쯤은 익숙하다오." },
    },
  },
  [pair_key("한당", "조식")] = {
    title = "묵직한 노장의 충성과 맑은 문인의 시심이 어우러진 저녁",
    lines = {
      { speaker = "한당", text = "거친 싸움터에서 돌아와 고운 글을 들으니 마음이 한결 부드러워지는군." },
      { speaker = "조식", text = "묵묵히 고을을 지켜 주신 노장의 노고를 시구로 오래 기억하고 싶습니다." },
    },
  },
  [pair_key("간옹", "장제")] = {
    title = "유쾌한 화술의 사신과 거친 서량 기병이 웃으며 나눈 담소",
    lines = {
      { speaker = "간옹", text = "인상을 펴고 잔을 들어 보시오. 험한 싸움도 웃으며 넘길 때가 있어야지요." },
      { speaker = "장제", text = "하하, 사신 양반의 너그러운 말솜씨엔 아무리 무뚝뚝해도 웃음이 나는군!" },
    },
  },
  [pair_key("감택", "장포")] = {
    title = "치밀한 학자의 문서 정리와 젊은 맹장의 거침없는 패기",
    lines = {
      { speaker = "감택", text = "군량과 화살의 수량을 미리 맞추어 두어야 돌격도 오래 이어지는 법이지요." },
      { speaker = "장포", text = "공께서 든든히 받쳐 주시니 선봉에서도 걱정 없이 창을 휘두르겠습니다!" },
    },
  },
  [pair_key("이엄", "장굉")] = {
    title = "정확한 군량 배정과 단정한 행정 법도가 마주한 실무 대화",
    lines = {
      { speaker = "이엄", text = "수레 한 대의 도착 시각까지 맞추어 두어야 전선이 흔들리지 않습니다." },
      { speaker = "장굉", text = "법도와 기록이 맑을 때 백성과 장병 모두가 안심하고 따르는 법이지요." },
    },
  },
  [pair_key("제갈각", "진군")] = {
    title = "날카로운 젊은 재사와 공정한 인사 법도의 설계자가 나눈 문답",
    lines = {
      { speaker = "제갈각", text = "묵은 관행을 과감히 고쳐야 시대의 변화에 발맞출 수 있지요." },
      { speaker = "진군", text = "개혁도 분명한 기준과 공정을 잃지 않을 때 비로소 뿌리를 내리는 법입니다." },
    },
  },
  [pair_key("조창", "한수")] = {
    title = "북방을 누빈 황수아와 서쪽 관문의 노장이 나눈 기마 담론",
    lines = {
      { speaker = "조창", text = "추운 들판에서 달린 기병은 웬만한 추위와 험로에도 지치지 않소!" },
      { speaker = "한수", text = "서쪽 고갯길 역시 강인한 말과 정확한 정찰이 지켜 내는 곳이지." },
    },
  },
  [pair_key("주태", "하후패")] = {
    title = "묵묵한 친위 호위장과 산악의 기동 장수가 나눈 신뢰의 호흡",
    lines = {
      { speaker = "주태", text = "어려운 밤일수록 소리를 줄이고 제 자리를 단단히 지켜야 합니다." },
      { speaker = "하후패", text = "말수 적은 장군의 믿음직한 태도에서 큰 힘을 얻고 갑니다." },
    },
  },
  [pair_key("이엄", "제갈각")] = {
    title = "꼼꼼한 보급 책임자와 재치 빠른 계책가가 나눈 수송 효율론",
    lines = {
      { speaker = "이엄", text = "빠른 진격 계획이라도 식량 마차가 뒤처지면 절반의 힘도 못 씁니다." },
      { speaker = "제갈각", text = "그 수송 일정까지 작전에 녹여 두면 빈틈없는 승부가 만들어지겠군요." },
    },
  },
  [pair_key("장굉", "조창")] = {
    title = "강동의 원로 문사와 거침없는 젊은 기병장이 나눈 균형의 도",
    lines = {
      { speaker = "장굉", text = "용맹한 돌격 뒤에 고을을 다독이는 법도가 따라야 승리가 오래갑니다." },
      { speaker = "조창", text = "원로의 맑은 가르침을 새겨 전선 안팎을 고르게 살펴보겠소." },
    },
  },
  [pair_key("유언", "이엄")] = {
    title = "촉중을 다스린 원로와 치밀한 수송 관리가 나눈 관문 대비론",
    lines = {
      { speaker = "유언", text = "산길이 험한 만큼 고갯마루의 창고를 미리 채워 두어야 안심이 됩니다." },
      { speaker = "이엄", text = "각 현의 수확량과 수송로를 다시 점검해 빈틈없이 채워 두겠습니다." },
    },
  },
  [pair_key("제갈각", "주태")] = {
    title = "재기 넘치는 전략가와 상처로 말없는 호위가 나눈 전선 호흡",
    lines = {
      { speaker = "제갈각", text = "적이 강변의 속셈을 읽지 못하게 흔들어 두면 기회가 열릴 것입니다." },
      { speaker = "주태", text = "계책이 완성되는 동안 성문과 주군 앞은 제가 끝까지 지키겠습니다." },
    },
  },
  [pair_key("조창", "진군")] = {
    title = "정면 돌파의 용장과 공정한 평가의 문신이 나눈 공적과 규율",
    lines = {
      { speaker = "조창", text = "목숨 걸고 앞장선 병사들에게는 그에 걸맞은 상이 돌아가야 하오!" },
      { speaker = "진군", text = "바로 그래서 공적의 기록을 누구보다 투명하고 맑게 남겨 두는 것입니다." },
    },
  },
  [pair_key("하후패", "한수")] = {
    title = "서쪽 산악을 지켜 온 두 장수가 짚어 본 능선 경계의 요체",
    lines = {
      { speaker = "하후패", text = "안개가 짙은 아침일수록 봉화와 척후의 교대를 더 촘촘히 해야지요." },
      { speaker = "한수", text = "오랜 세월 변방을 지켜 보니 그 작은 습관이 결국 생사를 가르더군." },
    },
  },
  [pair_key("감택", "고순")] = {
    title = "정확한 기록의 학자와 말없는 정예 지휘관이 나눈 기본의 힘",
    lines = {
      { speaker = "감택", text = "작은 숫자 하나를 놓치지 않는 꼼꼼함이 나라의 살림을 지켜 냅니다." },
      { speaker = "고순", text = "전장에서도 작은 동작 하나를 지키는 훈련이 부대의 명맥을 잇습니다." },
    },
  },
  [pair_key("공융", "괴량")] = {
    title = "북해의 너그러운 학풍과 형주의 치밀한 안정론이 만난 서재",
    lines = {
      { speaker = "공융", text = "선비를 아끼고 예법을 지키는 고을은 어지러운 시대에도 빛을 잃지 않지요." },
      { speaker = "괴량", text = "그 아름다운 기풍을 오래 지키려면 튼튼한 살림과 경계도 함께 필요합니다." },
    },
  },
  [pair_key("도겸", "동윤")] = {
    title = "서주의 포용력 깊은 태수와 곧은 원칙의 문신이 나눈 치세론",
    lines = {
      { speaker = "도겸", text = "고달픈 백성들을 먼저 보듬는 일이 관아의 첫 번째 도리이지요." },
      { speaker = "동윤", text = "따뜻한 뜻에 흔들리지 않는 원칙이 더해질 때 민심이 더욱 깊어집니다." },
    },
  },
  [pair_key("만총", "맹획")] = {
    title = "합비의 견고한 성벽과 남중의 거친 호기가 맞부딪힌 자리",
    lines = {
      { speaker = "만총", text = "험한 기세로 몰아쳐도 잘 다듬어진 성문과 해자는 쉽게 무너지지 않소." },
      { speaker = "맹획", text = "그렇다면 바위와 밀림을 타는 우리 전사들의 담력도 함께 겪어 보시오!" },
    },
  },
  [pair_key("안량", "양수")] = {
    title = "하북 제일의 기세와 재빠른 문사의 눈치가 대비된 군막 앞",
    lines = {
      { speaker = "안량", text = "말 위에서 창을 겨누는 판국에 복잡한 글귀가 무슨 소용이겠소!" },
      { speaker = "양수", text = "그래도 짧은 군령 한 줄이 적의 허점을 정확히 짚어 줄 때가 있답니다." },
    },
  },
  [pair_key("왕윤", "요화")] = {
    title = "곧은 절개의 사도와 끝까지 버티는 노장이 나눈 충성의 다짐",
    lines = {
      { speaker = "왕윤", text = "기강이 무너져도 충심을 지키는 한 사람이 남아 있으면 희망은 꺼지지 않소." },
      { speaker = "요화", text = "화려한 공적 없이도 맡겨진 성문을 끝까지 지키며 그 뜻을 따르겠습니다." },
    },
  },
  [pair_key("유종", "장익")] = {
    title = "조심스러운 형주 공자와 엄격한 촉의 명장이 나눈 규율 문답",
    lines = {
      { speaker = "유종", text = "어수선한 소문이 돌수록 어떤 기준을 따라야 할지 고민이 깊어집니다." },
      { speaker = "장익", text = "공정한 법도와 단정한 경계를 먼저 세우면 흔들리던 마음도 곧 가라앉습니다." },
    },
  },
  [pair_key("종회", "한복")] = {
    title = "야심 찬 젊은 재사와 온건한 기주의 목민관이 나눈 대비",
    lines = {
      { speaker = "종회", text = "기회가 왔을 때 과감히 움켜쥐지 않으면 판세는 금세 남의 손으로 갑니다." },
      { speaker = "한복", text = "그러나 서두르다 백성의 터전을 상하게 해서는 오래 남을 수 없겠지요." },
    },
  },
  [pair_key("화흠", "황보숭")] = {
    title = "청렴한 두 원로가 조용한 뜰에서 짚어 본 조정의 기강",
    lines = {
      { speaker = "화흠", text = "사사로운 이익을 멀리하는 마음이 법도의 가장 단단한 뿌리입니다." },
      { speaker = "황보숭", text = "그 바른 뜻이 이어질 때 백성과 장병 모두가 안심하고 따르는 법이지요." },
    },
  },
  [pair_key("감택", "공융")] = {
    title = "성실한 학문과 너그러운 인재 사랑이 맑게 어우러진 자리",
    lines = {
      { speaker = "감택", text = "학당의 서책과 장부를 고르게 정비해 젊은 선비들이 배우게 해 두었습니다." },
      { speaker = "공융", text = "어려운 시절에도 배움의 불씨를 지키는 그 정성이 참으로 귀하구려." },
    },
  },
  [pair_key("왕랑", "우금")] = {
    title = "차분한 설득의 문신과 엄격한 군율의 명장이 나눈 질서의 도",
    lines = {
      { speaker = "왕랑", text = "군령이 바르고 말이 온화하면 항복한 백성도 안심하고 따르는 법이지요." },
      { speaker = "우금", text = "규율을 지키는 태도야말로 전선 안팎을 함께 지키는 가장 든든한 무기입니다." },
    },
  },
  [pair_key("원술", "유장")] = {
    title = "화려한 야망의 권세가와 온순한 익주 목민관의 선명한 대비",
    lines = {
      { speaker = "원술", text = "부유한 땅을 쥐고도 어찌 천하의 큰 흐름을 넘보지 않는 것인가." },
      { speaker = "유장", text = "큰 이름보다 내 고을 사람들이 평안히 농사짓는 하루가 더 귀하오." },
    },
  },
  [pair_key("장제", "전풍")] = {
    title = "거친 서량의 기마 장수와 곧은 직언의 모사가 나눈 대비책",
    lines = {
      { speaker = "장제", text = "험한 들판에서 살아남으려면 눈앞의 허점을 놓치지 않는 감각이 중요하오." },
      { speaker = "전풍", text = "그러나 먼 보급로와 퇴로까지 살펴 둔 뒤 움직여야 진정한 승부가 됩니다." },
    },
  },
  [pair_key("장포", "조홍")] = {
    title = "젊은 호장의 패기와 백전노장의 든든한 충심이 맞부딪힌 자리",
    lines = {
      { speaker = "장포", text = "가장 위험한 앞줄이라도 물러서지 않고 달려갈 각오가 되어 있습니다!" },
      { speaker = "조홍", text = "그 곧은 패기, 참으로 반갑군! 뒤를 받치는 방패는 내게 맡기게나!" },
    },
  },
  [pair_key("육항", "주창")] = {
    title = "절제의 명장과 우직한 충신이 강안에서 나눈 신뢰의 교감",
    lines = {
      { speaker = "육항", text = "화려한 재주보다 맡은 자리를 끝까지 지키는 성실함이 가장 무거운 법입니다." },
      { speaker = "주창", text = "장군의 맑은 말씀을 들으니 맡겨진 보초도 한층 든든하게 서게 됩니다!" },
    },
  },
  [pair_key("우금", "원술")] = {
    title = "철저한 규율의 장수와 화려한 허세의 권세가가 엇갈린 문답",
    lines = {
      { speaker = "우금", text = "재물이 아무리 넘쳐도 군율이 무너지면 부대는 바람 앞에 흩어집니다." },
      { speaker = "원술", text = "무인이 너무 깐깐하게 굴면 큰 기세를 펼칠 틈이 줄어드는 법이오." },
    },
  },
  [pair_key("장제", "조홍")] = {
    title = "서량의 거친 기동력과 중원의 끈질긴 호위가 나눈 전장 감각",
    lines = {
      { speaker = "장제", text = "빠르게 몰아치고 재빨리 빠지는 기동전이 결국 소모를 줄이는 길이오." },
      { speaker = "조홍", text = "어떤 위기가 와도 버틸 체력과 결속이 있다면 더욱 빛이 나겠구려." },
    },
  },
  [pair_key("장포", "전풍")] = {
    title = "뜨거운 선봉의 함성과 차가운 경계의 직언이 어우러진 군막",
    lines = {
      { speaker = "장포", text = "적진이 눈앞인데 어찌 가만히 앉아만 있겠습니까! 당장 나가야지요!" },
      { speaker = "전풍", text = "그 용기를 아끼기 위해서라도 먼저 보급과 지형의 함정을 살펴야 하오." },
    },
  },
  [pair_key("왕랑", "장제")] = {
    title = "노학자의 온건한 화술과 서량 기병의 직설적인 화답",
    lines = {
      { speaker = "왕랑", text = "험한 싸움일수록 협상으로 아낄 수 있는 피와 재물을 먼저 헤아려야지요." },
      { speaker = "장제", text = "실속 있는 거래라면 나 역시 굳이 칼부터 뽑을 까닭은 없소." },
    },
  },
  [pair_key("유장", "조홍")] = {
    title = "익주의 온화한 주인과 흔들림 없는 충장이 나눈 수성의 도리",
    lines = {
      { speaker = "유장", text = "고을의 백성들이 전쟁의 공포 없이 살아갈 수만 있다면 그것으로 족하오." },
      { speaker = "조홍", text = "그 평온을 지켜 내기 위해서라도 성문 앞의 경계는 한 치도 늦추지 않겠습니다." },
    },
  },
  [pair_key("가규", "간옹")] = {
    title = "치밀한 수리 행정가와 여유로운 사신이 나눈 고을 살림 담소",
    lines = {
      { speaker = "가규", text = "제방을 고치고 물길을 열어 두니 읍내 장터의 웃음소리도 커졌습니다." },
      { speaker = "간옹", text = "그 덕에 백성들을 다독이는 제 발걸음도 한결 가벼워졌군요." },
    },
  },
  [pair_key("공손찬", "곽회")] = {
    title = "북방 평야의 기동 장수와 서쪽 산악의 수비장이 나눈 전선론",
    lines = {
      { speaker = "공손찬", text = "트인 들판에서는 한 발 먼저 움직이는 쪽이 승기를 거머쥐는 법이오." },
      { speaker = "곽회", text = "그러나 험한 고개에서는 단단히 버티며 적의 발을 묶는 힘이 더 큽니다." },
    },
  },
  [pair_key("노식", "동탁")] = {
    title = "한나라 노학자의 곧은 절개와 서량 권신의 거친 위압이 맞선 자리",
    lines = {
      { speaker = "노식", text = "예법과 법도를 짓밟은 위세는 결코 백성의 마음을 얻지 못할 것이오." },
      { speaker = "동탁", text = "고리타분한 훈계로 내 앞길을 막으려 들지 말라, 노학자여." },
    },
  },
  [pair_key("마등", "문추")] = {
    title = "서량의 거친 기마와 하북의 날랜 장창이 마주한 호쾌한 기세",
    lines = {
      { speaker = "마등", text = "모래바람 속에서도 꺾이지 않는 말발굽의 힘을 보여 주겠소!" },
      { speaker = "문추", text = "좋소! 내 장창과 정면으로 부딪혀 누가 더 센지 겨뤄 봅시다!" },
    },
  },
  [pair_key("방덕", "사마사")] = {
    title = "물러섬 없는 결사의 장수와 차분한 판세 설계자의 대화",
    lines = {
      { speaker = "방덕", text = "가장 위험한 앞줄이라도 맡겨 주신다면 기꺼이 돌파해 보이겠습니다!" },
      { speaker = "사마사", text = "그 불굴의 결심을 가장 알맞은 시점에 쓰기 위해 판을 다듬어 두지요." },
    },
  },
  [pair_key("손견", "악진")] = {
    title = "강동 호랑이의 과감함과 선등의 뚝심이 맑게 공명한 자리",
    lines = {
      { speaker = "손견", text = "누구보다 먼저 적의 성벽에 뛰어드는 그 배짱이 참으로 믿음직스럽군!" },
      { speaker = "악진", text = "호쾌한 기세를 앞세워 아군을 이끄시는 장군의 뒤를 따르겠습니다!" },
    },
  },
  [pair_key("여포", "요화")] = {
    title = "천하무쌍의 직진 기세와 묵직하게 버티는 노장의 담백한 대조",
    lines = {
      { speaker = "여포", text = "적진이 눈앞에 펼쳐졌는데 무엇 때문에 길게 망설이고 있는 것이오!" },
      { speaker = "요화", text = "크게 내닫는 장수 뒤를 묵묵히 지키는 이가 있어야 승부가 완성됩니다." },
    },
  },
  [pair_key("가규", "곽회")] = {
    title = "보급로를 뚫는 행정가와 요충지를 지키는 수비장의 든든한 호흡",
    lines = {
      { speaker = "가규", text = "수송로의 진흙을 걷어 내어 전선 창고까지 짐수레가 쉬지 않고 닿게 했습니다." },
      { speaker = "곽회", text = "그 정확한 보급 덕분에 서쪽 능선 수비대도 한결 여유롭게 버틸 수 있습니다." },
    },
  },
  [pair_key("간옹", "노식")] = {
    title = "유쾌한 기지의 사신과 엄숙한 대유학자가 나눈 따뜻한 웃음",
    lines = {
      { speaker = "간옹", text = "어려운 경전도 백성들이 쉽게 웃으며 들을 수 있게 풀어 주시면 좋겠습니다." },
      { speaker = "노식", text = "허허, 도리를 널리 전하는 길은 그대처럼 부드러운 화술도 필요한 법이지." },
    },
  },
  [pair_key("공손찬", "동탁")] = {
    title = "북방 백마의 날램과 서량 철갑의 묵직함이 스친 변방의 대화",
    lines = {
      { speaker = "공손찬", text = "유주의 바람을 가르는 기병대는 무거운 갑옷쯤은 가볍게 따돌릴 것이오." },
      { speaker = "동탁", text = "하지만 내 정예병의 방패에 부딪히는 순간 기세는 꺾이고 말리라." },
    },
  },
  [pair_key("장소", "장완")] = {
    title = "강동과 촉한의 두 기둥 재상이 나눈 안정과 내정의 이치",
    lines = {
      { speaker = "장소", text = "나랏일이 흔들릴수록 재상의 차분한 판단이 백성의 버팀목이 됩니다." },
      { speaker = "장완", text = "조급히 공을 탐하지 않고 기본을 다지는 뜻은 어디서나 통하는 법이지요." },
    },
  },
  [pair_key("정욱", "제갈근")] = {
    title = "냉철한 현실 감각과 온화한 외교의 신의가 맞선 문답",
    lines = {
      { speaker = "정욱", text = "동맹의 약속도 결국 양쪽의 이익이 맞물려야 오래 유지되는 법이오." },
      { speaker = "제갈근", text = "이익 위에 진심이 더해질 때 비로소 흔들리지 않는 울타리가 됩니다." },
    },
  },
  [pair_key("서서", "채옹")] = {
    title = "조용한 책략가와 대유학자가 서고에서 나눈 맑은 담소",
    lines = {
      { speaker = "서서", text = "역사의 기록을 읽다 보면 지금의 복잡한 싸움도 길이 보이는 듯합니다." },
      { speaker = "채옹", text = "옳고 그름을 잊지 않는 눈을 가진 이라면 어떤 난세도 건너갈 수 있지요." },
    },
  },
  [pair_key("서성", "태사자")] = {
    title = "강변 목책의 명장과 백발백중의 신궁이 맞춘 수비의 호흡",
    lines = {
      { speaker = "서성", text = "적선이 물목에 들어서기 전에 화살비로 기세부터 꺾어 두면 든든하오." },
      { speaker = "태사자", text = "바람의 방향만 알려 주시오. 첫 시위는 제 화살이 먼저 열겠습니다!" },
    },
  },
  [pair_key("손책", "안량")] = {
    title = "강동의 소패왕과 하북 제일의 창이 마주한 뜨거운 기백",
    lines = {
      { speaker = "손책", text = "천하에 이름을 울리는 맹장이라면 내 창끝과 한 번 겨뤄 보아야지!" },
      { speaker = "안량", text = "그 거침없는 패기, 하북의 선봉장으로서 기꺼이 받아 주겠소!" },
    },
  },
  [pair_key("양수", "유표")] = {
    title = "날카로운 재기의 문사와 온건한 형주 주인이 나눈 글과 처세",
    lines = {
      { speaker = "양수", text = "형주의 문풍이 뛰어나다 들었는데 과연 서고의 기품이 남다르군요." },
      { speaker = "유표", text = "빛나는 재주도 좋으나 겸손한 절제가 뒷받침될 때 오래 빛나는 법이라네." },
    },
  },
  [pair_key("이각", "장수")] = {
    title = "서량의 거친 기세와 완성의 날랜 기습 감각이 스친 밤길",
    lines = {
      { speaker = "이각", text = "밤이 깊었다고 웅크려 있으면 좋은 전리품을 다 놓치고 말지!" },
      { speaker = "장수", text = "움직일 때와 숨을 때를 구분할 줄 알아야 기습이 성공하는 법이오." },
    },
  },
  [pair_key("정보", "조식")] = {
    title = "삼대를 지킨 강동 노장과 맑은 시문의 공자가 나눈 저녁 담화",
    lines = {
      { speaker = "정보", text = "거센 강바람 속에 평생을 보냈는데 공자의 시는 참으로 따뜻한 위로를 주네." },
      { speaker = "조식", text = "묵묵히 나라를 지켜 주신 노장의 노고야말로 가장 값진 이야기입니다." },
    },
  },
  [pair_key("한당", "화타")] = {
    title = "오랜 세월 전선을 지킨 노장과 따뜻한 명의의 정겨운 만남",
    lines = {
      { speaker = "한당", text = "비만 오면 옛 상처가 쑤시는데 그래도 성루를 비울 수는 없는 노릇이지." },
      { speaker = "화타", text = "잠시만이라도 몸을 데우고 쉬셔야 내일도 장병들을 지켜 낼 수 있소." },
    },
  },
  [pair_key("황조", "사섭")] = {
    title = "거친 강안 수장과 남방의 온화한 태수가 나눈 물길 교역론",
    lines = {
      { speaker = "황조", text = "내 수문 앞을 지나가는 배는 하나같이 꼼꼼히 살피고 있다오." },
      { speaker = "사섭", text = "안전한 물길과 공정한 교역이 이어질 때 두 고을이 함께 풍요로워지지요." },
    },
  },
  [pair_key("화흠", "곽사")] = {
    title = "청렴한 원로 학자의 법도와 거친 서량 기병의 직설이 맞선 자리",
    lines = {
      { speaker = "화흠", text = "군령이 흐트러지고 백성을 괴롭히는 싸움은 결국 오래가지 못하오." },
      { speaker = "곽사", text = "세상이 다 힘으로 굴러가는 마당에 법도만 외치면 무얼 얻겠소." },
    },
  },
  [pair_key("황보숭", "마량")] = {
    title = "한나라 명장의 흔들림 없는 기강과 맑은 백미의 예의가 만난 자리",
    lines = {
      { speaker = "황보숭", text = "어려운 때일수록 신의를 지키는 선비의 태도가 큰 힘이 되는 법이오." },
      { speaker = "마량", text = "노장의 맑은 기풍을 본받으며 끝까지 바른 길을 걸어가겠습니다." },
    },
  },
  [pair_key("엄안", "오의")] = {
    title = "파촉 산성을 지켜 온 두 원로 장수가 나눈 관문 수비의 호흡",
    lines = {
      { speaker = "엄안", text = "이 험한 고개는 젊은 패기만으로 지키기 어려운 법이지." },
      { speaker = "오의", text = "맞소이다. 세월로 다져진 경계와 끈기가 결국 성문을 지키는 기둥이지요." },
    },
  },
  [pair_key("유기", "유선")] = {
    title = "온화한 성품을 닮은 두 종실이 고요한 정원에서 나눈 평온의 도",
    lines = {
      { speaker = "유기", text = "무리한 다툼을 피하고 백성들의 하루를 지켜 주는 것이 가장 귀합니다." },
      { speaker = "유선", text = "화려한 이름보다 모두가 편안히 잠드는 밤이 오래 이어지면 좋겠구려." },
    },
  },
  [pair_key("이엄", "장각")] = {
    title = "치밀한 군수 관리와 들판의 구휼 외침이 스친 곡창 앞",
    lines = {
      { speaker = "이엄", text = "곡식을 나누어 주려 해도 정확한 장부와 수송 계획이 먼저 서야 합니다." },
      { speaker = "장각", text = "굶주린 이들에게 제때 닿기만 한다면 그 어떤 절차도 기꺼이 따르겠소." },
    },
  },
  [pair_key("장굉", "장익")] = {
    title = "단정한 예법의 원로 문사와 원칙을 지키는 촉의 명장이 나눈 신뢰",
    lines = {
      { speaker = "장굉", text = "군영과 관아가 함께 공정한 잣대를 지킬 때 백성의 마음이 열립니다." },
      { speaker = "장익", text = "앞으로도 사사로운 편법 없이 맡겨진 법도와 경계를 지켜 내겠습니다." },
    },
  },
  [pair_key("전위", "제갈각")] = {
    title = "말수 적은 철벽 호위와 재기 발랄한 젊은 재사의 유쾌한 대비",
    lines = {
      { speaker = "전위", text = "어려운 계책은 모르겠지만 주군 앞길을 막는 놈은 내가 다 치워 버리겠소!" },
      { speaker = "제갈각", text = "그렇게 든든한 방패가 버텨 주니 계산에만 온전히 마음을 쓸 수 있겠군요." },
    },
  },
  [pair_key("화흠", "장각")] = {
    title = "질서를 지키려는 원로의 신중함과 변화를 외친 이의 애틋한 대담",
    lines = {
      { speaker = "화흠", text = "백성의 고통을 모르는 바는 아니나 질서가 무너지면 더 큰 눈물이 흐르오." },
      { speaker = "장각", text = "그래서 더 늦기 전에 누군가는 아픈 마을을 먼저 일으켜야 했던 것이오." },
    },
  },
  [pair_key("황보숭", "유선")] = {
    title = "백전노장의 맑은 충언과 온화한 군주의 차분한 경청",
    lines = {
      { speaker = "황보숭", text = "성벽을 높이 쌓는 일만큼이나 안의 상벌을 공정히 하는 일이 중요합니다." },
      { speaker = "유선", text = "어르신의 묵직한 가르침을 깊이 새기며 조정을 차분히 돌보겠소." },
    },
  },
  [pair_key("감녕", "엄안")] = {
    title = "거친 강변의 협객과 백발의 파촉 노장이 서로를 인정한 호쾌한 순간",
    lines = {
      { speaker = "감녕", text = "나이가 드셨어도 눈빛만큼은 젊은 장수 못지않게 매서우시군요!" },
      { speaker = "엄안", text = "호탕한 기개 속에 의리를 품은 사내라니, 이 늙은이도 마음이 든다네!" },
    },
  },
  [pair_key("미축", "유종")] = {
    title = "알뜰한 상단 책임자와 조심스러운 형주 공자가 나눈 살림의 도",
    lines = {
      { speaker = "미축", text = "창고가 넉넉할 때 미리 아껴 두어야 급한 고비를 무사히 넘길 수 있지요." },
      { speaker = "유종", text = "차분하게 곳간을 살피는 말씀을 들으니 마음이 한결 놓이는군요." },
    },
  },
  [pair_key("장임", "종요")] = {
    title = "촉의 험한 관문 수장과 단정한 필치의 원로가 나눈 기강의 무게",
    lines = {
      { speaker = "장임", text = "군령이 바르고 명확하면 병사들은 험한 산길에서도 흐트러지지 않습니다." },
      { speaker = "종요", text = "후방의 기록 역시 그처럼 단정할 때 전선과 한마음으로 이어지는 법이지요." },
    },
  },
  [pair_key("종회", "화타")] = {
    title = "날카로운 젊은 재사와 백성을 살피는 명의가 나눈 뜻밖의 대화",
    lines = {
      { speaker = "종회", text = "사람의 마음을 읽는 일도 병세를 살피는 일과 꽤 닮아 있군요." },
      { speaker = "화타", text = "지나친 욕심을 덜어 내야 몸도 나라도 오래 건강하게 버티는 법이랍니다." },
    },
  },
  [pair_key("손건", "유언")] = {
    title = "성실한 사절의 예의와 촉중 원로의 신중한 환대가 어우러진 자리",
    lines = {
      { speaker = "손건", text = "먼 고개를 넘어오느라 고단했지만 고을의 평온한 모습에 피로가 풀립니다." },
      { speaker = "유언", text = "예의를 잃지 않고 찾아온 손님이라면 언제든 정중히 맞아들이겠소." },
    },
  },
  [pair_key("유언", "이각")] = {
    title = "서쪽의 안정을 바라는 종실과 거친 서량 기병의 선명한 대비",
    lines = {
      { speaker = "유언", text = "촉의 험한 고개는 백성들의 평온을 지키기 위한 울타리일 뿐이오." },
      { speaker = "이각", text = "언제까지 그 울타리 안에서 안심하고 지낼 수 있을지 지켜볼 일이지." },
    },
  },
  [pair_key("정욱", "진궁")] = {
    title = "냉철한 현실주의와 곧은 지조의 두 책사가 부딪힌 묵직한 문답",
    lines = {
      { speaker = "정욱", text = "살아남아 다음을 도모하는 쪽이 결국 천하의 질서를 세우는 법이오." },
      { speaker = "진궁", text = "그러나 지켜야 할 도리를 버린 승리라면 오래 기억될 자격이 없습니다." },
    },
  },
  [pair_key("채모", "초선")] = {
    title = "형주 수장의 실리적인 안목과 슬기로운 지혜가 교차한 선창가",
    lines = {
      { speaker = "채모", text = "강변의 안개처럼 사람의 마음도 시시각각 변하기 마련이지요." },
      { speaker = "초선", text = "그럴수록 작은 배려와 진심을 잃지 않아야 흔들림이 줄어든답니다." },
    },
  },
  [pair_key("축융", "하후연")] = {
    title = "밀림의 빠른 비도와 중원의 번개 같은 기병이 마주한 속도의 승부",
    lines = {
      { speaker = "축융", text = "나무 사이를 가르는 내 발걸음을 그 무거운 말발굽이 따라올 수 있을까!" },
      { speaker = "하후연", text = "하하, 탁 트인 들판으로 나와 보면 누가 더 빠른지 금세 알 수 있지!" },
    },
  },
  [pair_key("한당", "한복")] = {
    title = "오랜 세월 강변을 지킨 노장과 온화한 기주 목민관의 담백한 우정",
    lines = {
      { speaker = "한당", text = "화려한 공적보다 맡겨진 고을을 끝까지 지키는 일이 제일 어렵더군요." },
      { speaker = "한복", text = "장군의 묵직한 성실함이 있었기에 주변 장병들도 안심하고 따랐겠지요." },
    },
  },
  [pair_key("방통", "사마소")] = {
    title = "기발한 연환의 착안과 느긋한 판세 읽기가 마주한 깊은 눈치 싸움",
    lines = {
      { speaker = "방통", text = "단단해 보이는 진형도 엮이는 지점을 비틀면 한순간에 흔들립니다." },
      { speaker = "사마소", text = "날카로운 착안이나 그 빈틈을 미리 메워 두는 것이 저의 몫이지요." },
    },
  },
  [pair_key("황조", "감택")] = {
    title = "형주 수장의 거친 목소리와 치밀한 학자의 차분한 대조",
    lines = {
      { speaker = "황조", text = "선창 장부가 복잡하면 밤에 배를 띄울 때 괜한 시간만 낭비하오!" },
      { speaker = "감택", text = "그래서 출항 전에 수량과 봉인을 맑게 정리해 두는 것이지요." },
    },
  },
  [pair_key("고순", "공융")] = {
    title = "과묵한 함진영 지휘관과 북해의 너그러운 명사가 나눈 신뢰",
    lines = {
      { speaker = "고순", text = "말수가 적어도 병사들의 규율이 바르면 고을은 편안한 법입니다." },
      { speaker = "공융", text = "백성을 두렵게 하지 않는 군대야말로 참으로 귀한 기풍이지요." },
    },
  },
  [pair_key("괴량", "도겸")] = {
    title = "형주의 침착한 책략가와 서주의 온화한 원로가 나눈 안정책",
    lines = {
      { speaker = "괴량", text = "바깥의 싸움을 줄이려면 안의 살림과 경계부터 고르게 챙겨야 합니다." },
      { speaker = "도겸", text = "서로 돕고 포용하는 뜻이 모일 때 고을이 오래 버티는 법이지요." },
    },
  },
  [pair_key("맹획", "손견")] = {
    title = "남중의 당당한 수령과 강동 호랑이가 맞부딪힌 불같은 기백",
    lines = {
      { speaker = "맹획", text = "깊은 산골의 전사들이 얼마나 맹렬한지 직접 겨루어 보고 싶소!" },
      { speaker = "손견", text = "거침없는 패기를 지닌 사나이로군! 언제든 정면으로 받아 주겠소!" },
    },
  },
  [pair_key("왕평", "정봉")] = {
    title = "산악과 강안을 지켜 낸 두 단단한 명장이 나눈 수비의 정석",
    lines = {
      { speaker = "왕평", text = "지형의 이점을 놓치지 않고 대열을 세우면 공세는 쉽게 꺾입니다." },
      { speaker = "정봉", text = "묵묵히 버티다 결정적인 틈을 찌르는 호흡이야말로 명장의 몫이지요." },
    },
  },
  [pair_key("괴월", "동윤")] = {
    title = "냉철한 현실 감각의 책사와 곧은 원칙의 문신이 나눈 치세론",
    lines = {
      { speaker = "괴월", text = "급히 판을 흔들지 말고 지금 가진 터전을 굳히는 편이 현명합니다." },
      { speaker = "동윤", text = "그 터전 위에 공정한 법도를 세워야 백성도 오래 믿고 따르지요." },
    },
  },
  [pair_key("법정", "사섭")] = {
    title = "예리한 승부사의 착안과 남방의 온건한 교역 지혜가 만난 자리",
    lines = {
      { speaker = "법정", text = "기회가 열릴 때 과감히 찌르려면 뒤의 재정이 넉넉해야 합니다." },
      { speaker = "사섭", text = "평온한 포구와 활발한 교역이 그 든든한 받침이 되어 줄 것입니다." },
    },
  },
  [pair_key("비의", "순유")] = {
    title = "온화한 촉의 재상과 말없는 위나라 모사가 나눈 침착한 시선",
    lines = {
      { speaker = "비의", text = "크게 서두르지 않고 균형을 맞출 때 나라의 피로도 줄어드는 법이지요." },
      { speaker = "순유", text = "지나친 욕심을 덜어 낸 판단이 결국 가장 오래 남는 계책이 됩니다." },
    },
  },
  [pair_key("황조", "법정")] = {
    title = "강안의 고집 센 수장과 날카로운 촉의 책사가 주고받은 문답",
    lines = {
      { speaker = "황조", text = "내 물길을 건너려거든 먼저 화살비를 버틸 배부터 준비해 오시오!" },
      { speaker = "법정", text = "정면으로 건너기보다 적이 방심한 지점을 찾는 편이 훨씬 빠르지요." },
    },
  },
  [pair_key("여포", "비의")] = {
    title = "천하무쌍의 직진 기세와 너그러운 조정 조율자의 선명한 대비",
    lines = {
      { speaker = "여포", text = "복잡한 조율보다 내 방천화극 한 번이면 싸움은 금방 끝나지!" },
      { speaker = "비의", text = "싸움 뒤의 평온까지 지켜 내는 일에는 너그러운 조율이 꼭 필요하답니다." },
    },
  },
  [pair_key("왕윤", "조식")] = {
    title = "원로의 무거운 우국충정과 맑은 시문의 울림이 만난 밤",
    lines = {
      { speaker = "왕윤", text = "나라의 기둥이 흔들릴 때 맑은 글 한 편이 사람들의 마음을 붙들어 주오." },
      { speaker = "조식", text = "어른의 굳은 뜻을 기리는 마음으로 오늘 밤도 조용히 붓을 들겠습니다." },
    },
  },
  [pair_key("진군", "채옹")] = {
    title = "공정한 법도의 설계자와 경전의 수호자가 나눈 기록의 가치",
    lines = {
      { speaker = "진군", text = "인사와 상벌의 기준을 바르게 적어 두면 훗날의 다툼도 크게 줄어듭니다." },
      { speaker = "채옹", text = "맑은 법령과 바른 역사 기록이 함께 남아야 시대의 품격이 이어지지요." },
    },
  },
  [pair_key("태사자", "하후패")] = {
    title = "동래의 신궁과 서쪽 산악의 기동 장수가 나눈 명장의 호흡",
    lines = {
      { speaker = "태사자", text = "산마루에서 내려다보는 화살 한 발이 적의 선봉을 멈춰 세우는 법이지요." },
      { speaker = "하후패", text = "그 빈틈을 놓치지 않고 측면으로 치고 나가면 완벽한 승부가 되겠군요!" },
    },
  },
  [pair_key("한수", "감택")] = {
    title = "변방 수장의 경계 감각과 치밀한 학자의 장부 정리가 만난 자리",
    lines = {
      { speaker = "한수", text = "서쪽 초소에 보낸 군량이 비어 있으면 병사들이 먼저 흔들리는 법이지." },
      { speaker = "감택", text = "그래서 출고 수량과 수송 일정을 두 번씩 맞추어 올려 두었습니다." },
    },
  },
  [pair_key("주창", "왕윤")] = {
    title = "우직한 충신의 다짐과 조정 원로의 깊은 위로가 오간 성문 앞",
    lines = {
      { speaker = "주창", text = "험한 시절일수록 주군 곁을 떠나지 않는 것이 제 도리입니다!" },
      { speaker = "왕윤", text = "그 맑고 곧은 충심 하나가 어지러운 조정의 등불이 되어 주는구려." },
    },
  },
  [pair_key("육항", "한수")] = {
    title = "규율로 세운 강동의 명장과 변방을 지켜 온 노장의 수비 문답",
    lines = {
      { speaker = "육항", text = "국경의 안정을 지키려면 작은 도발에도 차분히 대응할 줄 알아야 합니다." },
      { speaker = "한수", text = "오랜 세월 서쪽을 지켜 보니 그 침착한 태도가 결국 가장 오래 남더군." },
    },
  },
  [pair_key("제갈근", "조식")] = {
    title = "온화한 외교가와 따뜻한 시인이 나눈 예법과 문장의 교감",
    lines = {
      { speaker = "제갈근", text = "공자의 글을 읽고 있으니 날카롭던 마음도 잔잔한 물결처럼 풀립니다." },
      { speaker = "조식", text = "진심으로 상대를 대하시는 공의 말씀이야말로 가장 아름다운 문장입니다." },
    },
  },
  [pair_key("채옹", "하후패")] = {
    title = "서고를 지킨 원로와 산악을 누빈 용장이 나눈 묵직한 신뢰",
    lines = {
      { speaker = "채옹", text = "거친 바람을 맞으며 고개를 지켜 주는 장수 덕분에 글도 살아남소." },
      { speaker = "하후패", text = "선생께서 지켜 주신 예법이 살아 있기에 우리 싸움에도 명분이 남습니다." },
    },
  },
  [pair_key("왕윤", "진군")] = {
    title = "조정의 두 원칙주의자가 마주 앉아 짚어 본 인재 등용의 도",
    lines = {
      { speaker = "왕윤", text = "어지러운 때일수록 벼슬자리가 사사로운 정에 휘둘려서는 안 됩니다." },
      { speaker = "진군", text = "공정한 평가표와 맑은 천거 기준을 세워 그 뜻을 흔들림 없이 잇겠습니다." },
    },
  },
  [pair_key("조식", "태사자")] = {
    title = "맑은 문인의 품격과 예의 바른 신궁이 서로를 존중한 저녁",
    lines = {
      { speaker = "조식", text = "어머니와 뜻을 끝까지 지켜 낸 장군의 이야기가 오래 기억에 남습니다." },
      { speaker = "태사자", text = "과찬이십니다. 부끄럽지 않은 무인으로 남기 위해 오늘도 활을 닦습니다." },
    },
  },
  [pair_key("마등", "반장")] = {
    title = "서량의 거친 기동과 강안의 매서운 봉쇄가 마주한 전선 문답",
    lines = {
      { speaker = "마등", text = "길목을 막는 수비도 빠르지만 서량의 말발굽은 늘 샛길을 찾지요." },
      { speaker = "반장", text = "그 샛길마다 미리 목책과 매복을 두는 것이 바로 내 수법이라오." },
    },
  },
  [pair_key("문추", "방통")] = {
    title = "하북 제일의 기창과 기발한 연환의 책사가 어우러진 군막",
    lines = {
      { speaker = "문추", text = "적을 정면으로 뚫어 버리는 데 복잡한 연환이 다 무엇이 필요하오!" },
      { speaker = "방통", text = "힘을 절반만 쓰고도 두 배의 전과를 얻는다면 나쁠 까닭이 없지요." },
    },
  },
  [pair_key("양수", "엄안")] = {
    title = "민첩한 문사의 눈치와 묵직한 백발 노장의 담백한 일침",
    lines = {
      { speaker = "양수", text = "노장께서 성문을 열지 않으실 속뜻을 제가 단숨에 읽었답니다." },
      { speaker = "엄안", text = "재주로 남의 마음을 캐기보다 지켜야 할 의리를 먼저 배우게나." },
    },
  },
  [pair_key("장소", "장수")] = {
    title = "법도를 세우는 원로와 밤길을 타는 기습 장수의 선명한 대조",
    lines = {
      { speaker = "장소", text = "예법과 규율 없이 휘두른 기습은 결국 고을의 신뢰를 갉아먹습니다." },
      { speaker = "장수", text = "피해를 줄여 빨리 끝내는 기습이라면 백성에게도 이로운 법이지요." },
    },
  },
  [pair_key("전위", "정보")] = {
    title = "묵직한 철벽 호위와 삼대를 지킨 노장이 나눈 충성의 무게",
    lines = {
      { speaker = "전위", text = "긴 말은 못 해도 주군 앞의 화살을 몸으로 막는 일은 자신 있소!" },
      { speaker = "정보", text = "그 우직하고 한결같은 충심이 진영을 지탱하는 가장 큰 기둥이네." },
    },
  },
  [pair_key("주태", "초선")] = {
    title = "말수 적은 상처투성이 호위와 슬기로운 지혜가 건넨 감사",
    lines = {
      { speaker = "주태", text = "위험한 밤길에는 제 그림자 뒤에서 벗어나지 않으셔도 됩니다." },
      { speaker = "초선", text = "늘 묵묵히 지켜 주시는 그 마음 덕분에 두려움이 사라지는 것 같아요." },
    },
  },
  [pair_key("화타", "마등")] = {
    title = "서량의 찬 바람을 맞은 노장과 따뜻한 명의의 정겨운 진료",
    lines = {
      { speaker = "화타", text = "말 위에서 평생을 달리신 무릎이니 찬 기운을 꼭 피하셔야 합니다." },
      { speaker = "마등", text = "허허, 선생의 침 한 번 맞았으니 아직도 열 마장은 거뜬하겠소!" },
    },
  },
  [pair_key("사마사", "오의")] = {
    title = "치밀한 전략의 계승자와 한중을 지킨 원로가 나눈 관문론",
    lines = {
      { speaker = "사마사", text = "지켜야 할 길목이 분명하면 병력을 무리하게 흩뜨릴 까닭이 없지요." },
      { speaker = "오의", text = "산악 초소의 교대와 보급을 차분히 유지하는 것이 가장 단단한 수비입니다." },
    },
  },
  [pair_key("서서", "왕랑")] = {
    title = "조용한 책략가와 온건한 노학자가 주고받은 설득과 파진의 대화",
    lines = {
      { speaker = "서서", text = "싸우지 않고 문을 열 수 있다면 그보다 값진 승리가 또 있겠습니까." },
      { speaker = "왕랑", text = "지략과 말솜씨가 같은 뜻을 품을 때 피 흘림 없는 평화가 오지요." },
    },
  },
  [pair_key("서성", "요화")] = {
    title = "강안의 위장 성벽을 세운 장수와 성실한 백전노장의 교감",
    lines = {
      { speaker = "서성", text = "거짓 깃발로 적을 묶어 두는 동안 실제 방비를 두텁게 다졌습니다." },
      { speaker = "요화", text = "그 빈틈없는 준비 덕분에 야간 순찰의 부담도 크게 덜었습니다." },
    },
  },
  [pair_key("마속", "악진")] = {
    title = "기발한 고지대 착안과 선등의 묵직한 경험이 교차한 성루",
    lines = {
      { speaker = "마속", text = "높은 능선을 먼저 차지하면 적의 동선을 한눈에 내려다볼 수 있지요." },
      { speaker = "악진", text = "다만 내려오는 길과 식수 확보를 먼저 확인해 두어야 오래 버팁니다." },
    },
  },
  [pair_key("여포", "유장")] = {
    title = "천하무쌍의 거친 위세와 온순한 익주 목민관의 선명한 대비",
    lines = {
      { speaker = "여포", text = "험한 산세만 믿고 앉아 있다고 세상의 싸움이 피해 가지는 않소!" },
      { speaker = "유장", text = "그래도 먼저 칼을 뽑기보다 고을의 평온을 지키는 길을 찾고 싶구려." },
    },
  },
  [pair_key("유표", "장익")] = {
    title = "형주의 온건한 종실과 엄정한 원칙을 지키는 촉의 명장이 만난 자리",
    lines = {
      { speaker = "유표", text = "학당과 곳간을 아껴 두었으니 백성들이 쉽게 흔들리지는 않을 것이오." },
      { speaker = "장익", text = "그 평온을 오래 지키려면 군영의 공정한 상벌도 함께 살아야 합니다." },
    },
  },
  [pair_key("장완", "축융")] = {
    title = "너그러운 재상의 조율과 당당한 남중 여걸의 호쾌한 담소",
    lines = {
      { speaker = "장완", text = "서로 다른 풍습을 존중할 때 변방의 화합도 자연스레 깊어집니다." },
      { speaker = "축융", text = "말이 통하고 약속을 지키는 상대라면 언제든 손을 잡을 수 있지!" },
    },
  },
  [pair_key("하후연", "한복")] = {
    title = "질풍 같은 속공 명장과 온화한 기주 목민관의 색다른 만남",
    lines = {
      { speaker = "하후연", text = "사흘 길을 하루에 달려왔으니 잠시 말에 물만 먹이고 곧 출발하겠소!" },
      { speaker = "한복", text = "아무리 급하셔도 병사들이 잠시 숨을 돌릴 식사는 준비해 두겠습니다." },
    },
  },
  [pair_key("마속", "유표")] = {
    title = "병법 담론을 즐기는 젊은 책사와 형주 문풍의 주인이 나눈 대화",
    lines = {
      { speaker = "마속", text = "옛 전장의 지도를 펼쳐 보니 오늘의 판세와 닮은 구석이 많더군요." },
      { speaker = "유표", text = "책을 통해 얻은 지혜를 현실의 신중함으로 다듬어 보시게나." },
    },
  },
  [pair_key("악진", "여포")] = {
    title = "선등의 굳건한 뚝심과 무쌍의 직진이 맞부딪힌 뜨거운 기세",
    lines = {
      { speaker = "악진", text = "체구가 작아도 성벽 위 첫 깃발만큼은 내어 준 적이 없습니다!" },
      { speaker = "여포", text = "허, 당찬 배짱이로군! 그 기세라면 내 옆에 세워도 아깝지 않겠소!" },
    },
  },
  [pair_key("축융", "한당")] = {
    title = "남중 여걸의 날랜 비도와 강동 노장의 침착한 방패가 만난 자리",
    lines = {
      { speaker = "축융", text = "아무리 단단한 방패라도 빠른 비도는 틈새를 찾아 날아가는 법이지!" },
      { speaker = "한당", text = "오랜 세월 강바람을 버틴 노장의 눈썰미 역시 쉽게 속지 않는다네." },
    },
  },
  [pair_key("마속", "하후연")] = {
    title = "날랜 정찰의 계산과 번개 같은 강행군이 맞물린 산악 작전론",
    lines = {
      { speaker = "마속", text = "고갯길의 교대 시각만 맞추어 들어가면 적의 허점을 찌를 수 있습니다." },
      { speaker = "하후연", text = "말을 쉬지 않고 몰아 그 시각보다 먼저 닿아 보이겠소!" },
    },
  },
  [pair_key("유장", "한당")] = {
    title = "익주의 온화한 주인과 묵직한 강동 노장이 나눈 평온과 성실의 도",
    lines = {
      { speaker = "유장", text = "오랜 세월 한자리를 지켜 온 노장의 수고에 깊이 감사드립니다." },
      { speaker = "한당", text = "고을이 평안하고 백성이 웃는 모습을 보는 것이 제 가장 큰 보람입니다." },
    },
  },
  [pair_key("간옹", "공손찬")] = {
    title = "유쾌한 화술의 사신과 북방 백마의 기세가 어우러진 유주의 바람",
    lines = {
      { speaker = "간옹", text = "말 위에서만 달리시지 말고 잠시 내려와 웃음도 나누어 보십시오." },
      { speaker = "공손찬", text = "허허, 오랜만에 시름을 덜어 주는 넉넉한 벗을 만난 기분이군!" },
    },
  },
  [pair_key("마량", "문추")] = {
    title = "온화한 백미의 설득과 하북 제일 기창의 직설적인 대꾸",
    lines = {
      { speaker = "마량", text = "서로 믿는 마음이 굳어질 때 거친 창끝도 쉴 수 있는 날이 옵니다." },
      { speaker = "문추", text = "말은 옳소. 허나 평화는 결국 흔들리지 않는 무력이 먼저 지켜 내는 법이지." },
    },
  },
  [pair_key("반장", "방덕")] = {
    title = "매복으로 퇴로를 잠그는 장수와 정면 돌파의 결사가 만난 자리",
    lines = {
      { speaker = "반장", text = "내가 길목을 잠가 둘 터이니 앞줄에서 마음껏 밀어붙여 보시오!" },
      { speaker = "방덕", text = "든든한 뒷받침이 있는 한 물러설 이유 따윈 조금도 없겠습니다!" },
    },
  },
  [pair_key("동탁", "사섭")] = {
    title = "서량의 거친 위압과 남방 포구의 온화한 안정이 대비된 문답",
    lines = {
      { speaker = "동탁", text = "먼 남쪽 땅에서 내 위세에 맞설 배짱이라도 품고 있는 것이냐!" },
      { speaker = "사섭", text = "그저 포구의 백성들이 평온히 장사하며 살아가기를 바랄 뿐입니다." },
    },
  },
  [pair_key("미축", "손책")] = {
    title = "알뜰한 상단 책임자와 강동 소패왕의 시원시원한 교역 담판",
    lines = {
      { speaker = "미축", text = "선단과 창고를 넉넉히 준비해 두었으니 출격 준비엔 부족함이 없을 것입니다." },
      { speaker = "손책", text = "덕분에 군량 걱정 없이 앞장서서 강동의 물결을 열 수 있겠구려!" },
    },
  },
  [pair_key("순유", "왕평")] = {
    title = "침착한 계책가와 묵직한 산악 수비장이 맞춘 완벽한 방어 호흡",
    lines = {
      { speaker = "순유", text = "적이 조급히 오르도록 빈틈을 좁혀 두면 큰 수고 없이도 막아 냅니다." },
      { speaker = "왕평", text = "산악 초소의 교대와 봉화 신호를 말씀대로 맞추어 대기하겠습니다." },
    },
  },
  [pair_key("요화", "우금")] = {
    title = "오랜 세월 성문을 지킨 두 원칙주의자의 묵묵한 규율 교감",
    lines = {
      { speaker = "요화", text = "비가 오든 눈이 내리든 성루 교대 시각은 어기는 법이 없습니다." },
      { speaker = "우금", text = "그 변함없는 기본기가 살아 있는 군대라야 끝까지 살아남는 법이지." },
    },
  },
  [pair_key("원술", "간옹")] = {
    title = "화려한 권위를 앞세운 명문과 여유로운 웃음의 사신이 만난 자리",
    lines = {
      { speaker = "원술", text = "내 보물과 곡창을 보고도 감탄할 줄 모르는 사신이라니 별나군." },
      { speaker = "간옹", text = "화려한 그릇보다 백성들의 넉넉한 미소가 더 보기 좋은 법이지요." },
    },
  },
  [pair_key("공손찬", "마량")] = {
    title = "북방 평야의 기동 장수와 형주의 신의로운 문사가 나눈 우정",
    lines = {
      { speaker = "공손찬", text = "험한 북방까지 사신을 보내 신의를 지켜 주니 참으로 고맙구려." },
      { speaker = "마량", text = "약속을 소중히 여기는 마음은 어느 강산에서도 같은 값어치를 지닙니다." },
    },
  },
  [pair_key("문추", "반장")] = {
    title = "거침없는 기병 선봉과 촘촘한 강안 수비의 불꽃 튀는 대화",
    lines = {
      { speaker = "문추", text = "물살이 거세도 내 기병이 건너기 시작하면 순식간에 밀고 들어가오!" },
      { speaker = "반장", text = "그 발길이 닿는 둑마다 미리 창과 화살을 세워 두고 기다리겠소." },
    },
  },
  [pair_key("유기", "장임")] = {
    title = "온화한 형주의 공자와 익주 협곡 수장이 나눈 방비의 문답",
    lines = {
      { speaker = "유기", text = "형주 물길의 평온을 오래 지키려면 먼 고개의 정세도 놓쳐서는 안 됩니다." },
      { speaker = "장임", text = "험준한 산길을 헛되이 열지 않는 법만 알아도 외적의 기세는 저절로 꺾이오." },
    },
  },
  [pair_key("유선", "종요")] = {
    title = "태평한 황궁 정원과 원로의 단정한 서예첩 앞에 흐른 정적",
    lines = {
      { speaker = "유선", text = "어르신께서 쓰신 붓글씨를 보고 있으면 어지러운 마음도 차분히 가라앉는 듯하오." },
      { speaker = "종요", text = "한 획마다 기울어짐을 경계하듯 국정의 작은 일에도 잣대를 바르게 두셔야 합니다." },
    },
  },
  [pair_key("유종", "진궁")] = {
    title = "주저하는 젊은 주군에게 직설을 꽂은 강직한 참모의 일갈",
    lines = {
      { speaker = "유종", text = "큰 세력에 몸을 의탁하면 적어도 성안의 백성들은 전화를 피할 수 있지 않겠소." },
      { speaker = "진궁", text = "손을 비벼 빌어 얻은 안일은 남의 처분에 목숨을 맡기는 일과 다를 바 없습니다." },
    },
  },
  [pair_key("이각", "장각")] = {
    title = "거친 서량의 무뢰배와 황천을 외치던 도사의 스산한 조우",
    lines = {
      { speaker = "이각", text = "부적 따위로 관군을 놀래던 재주로도 결국 칼밥 먹는 판을 버티진 못하더군." },
      { speaker = "장각", text = "백성의 굶주림을 읽지 못하는 칼날이야말로 하늘이 가장 먼저 부러뜨릴 쇠붙이다." },
    },
  },
  [pair_key("장포", "정봉")] = {
    title = "기세가 들끓는 장수의 사모와 노련한 강동 무장의 짧은 격론",
    lines = {
      { speaker = "장포", text = "아버지께서 남기신 기백대로 선봉을 뚫으면 적진은 순식간에 갈라질 것이오!" },
      { speaker = "정봉", text = "기개는 귀하나 바람의 방향이 바뀔 때 거둘 줄 아는 눈이 있어야 살아남소." },
    },
  },
  [pair_key("전풍", "정욱")] = {
    title = "굽힐 줄 모르는 간언가와 냉혹한 모사가 주고받은 서늘한 평가",
    lines = {
      { speaker = "전풍", text = "바른 소리가 주군의 귀를 거슬러도 끝내 입을 다물 수는 없는 법이오." },
      { speaker = "정욱", text = "올곧은 뜻이 먼저인지 살아남아 승부를 보는 계산이 먼저인지 역사가 가리겠지요." },
    },
  },
  [pair_key("조창", "채모")] = {
    title = "황수아의 호탕한 기마 호령과 형주 수군 통솔자의 날 선 자존심",
    lines = {
      { speaker = "조창", text = "탁 트인 평원이라면 내 말발굽 소리에 어떤 수병도 버티지 못할 것이오." },
      { speaker = "채모", text = "장강의 안개가 내려앉은 밤에는 말 한 필보다 노 젓는 배 한 척이 훨씬 무섭소." },
    },
  },
  [pair_key("종회", "진궁")] = {
    title = "오만한 젊은 책략가와 비운의 명참모가 겨룬 서릿발 같은 논지",
    lines = {
      { speaker = "종회", text = "때를 읽는 재주만으로 충분하거늘 지나친 고집은 결국 제 발목을 묶고 마오." },
      { speaker = "진궁", text = "재주만 믿고 스스로를 높이는 자가 가장 먼저 헛디디는 법을 곧 깨닫게 되리다." },
    },
  },
  [pair_key("유기", "화타")] = {
    title = "병색이 짙은 강하의 태수에게 건네진 명의의 조용한 처방",
    lines = {
      { speaker = "유기", text = "밤바람이 차가워질수록 가슴이 답답해져 서류를 펼치기도 버겁습니다." },
      { speaker = "화타", text = "탕약보다 먼저 근심의 짐을 덜어 두셔야 맥박이 제 자리를 되찾을 수 있습니다." },
    },
  },
  [pair_key("전풍", "종회")] = {
    title = "노철의 직언과 청년 모사의 야심이 정면으로 부딪친 막사 안",
    lines = {
      { speaker = "전풍", text = "기발한 수로 한 번 이길 수는 있어도 법도를 어기면 천하의 인심을 잃소." },
      { speaker = "종회", text = "낡은 격식에만 매달리는 동안 승부는 이미 발 빠른 자의 손으로 넘어가 버립니다." },
    },
  },
  [pair_key("가규", "고순")] = {
    title = "묵묵한 치정의 수령과 함진영의 과묵한 대장이 나눈 신뢰",
    lines = {
      { speaker = "가규", text = "공적 기록에 남지 않아도 맡은 고을의 물길과 창고를 지키는 것이 내 소임이오." },
      { speaker = "고순", text = "말수가 적은 이일수록 전열의 빈틈을 끝까지 메워 주는 법이지요." },
    },
  },
  [pair_key("공융", "곽사")] = {
    title = "북해의 청아한 문사와 거친 서량의 무장이 맞선 팽팽한 공기",
    lines = {
      { speaker = "공융", text = "예의가 무너진 땅에서는 아무리 날카로운 칼도 결국 백성의 눈물만 부르오." },
      { speaker = "곽사", text = "배고픈 병사들에게 붓자루를 쥐여 준다고 성벽을 지켜 주진 않더군." },
    },
  },
  [pair_key("괴량", "노식")] = {
    title = "형주의 온화한 책사와 한실 원로 학자가 주고받은 치국의 문답",
    lines = {
      { speaker = "괴량", text = "난세를 건너는 힘은 위엄뿐 아니라 백성이 믿고 따를 만한 관대함에서 나옵니다." },
      { speaker = "노식", text = "학문이 헛되지 않으려면 저잣거리의 굶주린 소리부터 귀담아들어야 하지." },
    },
  },
  [pair_key("괴월", "도겸")] = {
    title = "치밀한 형주의 참모와 너그러운 서주 목이 나눈 안민의 대화",
    lines = {
      { speaker = "괴월", text = "어지러운 이웃을 품으려면 먼저 성안의 곡창과 관문을 단단히 걸어 잠그셔야 합니다." },
      { speaker = "도겸", text = "닫는 것보다 피란 온 백성들에게 한 그릇 죽이라도 먼저 내어 주는 마음이 급하오." },
    },
  },
  [pair_key("동윤", "등애")] = {
    title = "궁정의 정직한 감찰관과 변방 둔전 개척자가 겨룬 실무의 눈",
    lines = {
      { speaker = "동윤", text = "원정이 아무리 화려해도 조정의 씀씀이가 기울면 군량은 곧 바닥을 드러냅니다." },
      { speaker = "등애", text = "그래서 나는 싸우기 전에 밭이랑과 운하부터 파서 길 위의 곡식을 먼저 길렀소." },
    },
  },
  [pair_key("맹획", "비의")] = {
    title = "남중의 호탕한 수령과 화통한 촉한 재상이 웃음 끝에 맺은 약속",
    lines = {
      { speaker = "맹획", text = "억지로 쇠사슬을 채우는 자보다 우리 부족의 술잔을 기울여 주는 이가 더 무섭소." },
      { speaker = "비의", text = "서로 마음을 터놓을 수 있다면 험한 강산도 이웃집 마당처럼 오갈 수 있지요." },
    },
  },
  [pair_key("사마소", "서성")] = {
    title = "서늘한 권력의 계산가와 의로운 강동 명장이 나눈 짧은 대면",
    lines = {
      { speaker = "사마소", text = "대세의 물결이 기울었다면 굳이 험한 물목에서 버틸 까닭이 있겠소." },
      { speaker = "서성", text = "성벽 하나를 지키더라도 내가 맡은 날까지는 강동의 깃발을 내릴 수 없소." },
    },
  },
  [pair_key("손건", "손견")] = {
    title = "단정한 예의의 사신과 강동의 맹호가 주고받은 전장의 당부",
    lines = {
      { speaker = "손건", text = "먼 길마다 서신으로 신의를 다져 두었으니 인근 진영에서도 함부로 등을 돌리지 않을 겁니다." },
      { speaker = "손견", text = "고맙소. 뒤쪽의 약속이 든든해야 앞선 칼날도 거침없이 뻗어 나가는 법이지." },
    },
  },
  [pair_key("안량", "오의")] = {
    title = "기세 높은 북방 선봉과 신중한 노장의 마주 선 군영 어귀",
    lines = {
      { speaker = "안량", text = "적진이 움츠러들 때 곧장 들이치지 않으면 승기의 절반을 날려 버리는 것이오!" },
      { speaker = "오의", text = "돌격이 빠를수록 뒤따르는 기병의 숨고르기를 맞추어 두어야 함정을 피하오." },
    },
  },
  [pair_key("왕랑", "원소")] = {
    title = "장중한 유학자 출신 태수와 명문가의 주군이 나눈 격식의 담론",
    lines = {
      { speaker = "왕랑", text = "명분과 예법이 선 자리에서라야 사대부들이 기꺼이 붓을 들고 힘을 보탭니다." },
      { speaker = "원소", text = "허나 가문의 이름만으로는 부족하니 이제 천하를 묶을 큰 울타리를 세워야 하오." },
    },
  },
  [pair_key("장제", "전위")] = {
    title = "거친 서량의 옛 장수와 우직한 호위무장이 맞선 군영 문턱",
    lines = {
      { speaker = "장제", text = "천자를 모신다는 이름 아래 다들 제 몫의 창고만 노리는 판이 되었군." },
      { speaker = "전위", text = "누가 무슨 꾀를 부리든 주군 곁을 지키는 문턱은 한 치도 비워 두지 않소." },
    },
  },
  [pair_key("정보", "제갈근")] = {
    title = "강동의 노장과 인후한 문신이 나루터 안개 속에서 나눈 신뢰",
    lines = {
      { speaker = "정보", text = "젊은 장수들이 기운차게 달려갈수록 뒤에서 고삐를 잡아 주는 말씀이 귀하오." },
      { speaker = "제갈근", text = "어르신께서 먼저 세워 두신 물길과 방비 덕분에 오늘의 화평이 이어집니다." },
    },
  },
  [pair_key("조홍", "주창")] = {
    title = "호탕한 선봉의 친족 장수와 끝까지 깃발을 든 호위병의 기백",
    lines = {
      { speaker = "조홍", text = "말을 내어 주더라도 주군을 살려 내는 것이 신하의 가장 큼직한 도리 아니겠소." },
      { speaker = "주창", text = "내게는 화려한 갑옷은 없어도 이 깃발을 지키는 두 발만은 누구보다 단단하오!" },
    },
  },
  [pair_key("주태", "법정")] = {
    title = "온몸의 흉터로 충절을 증명한 무장과 예리한 익주 책사의 문답",
    lines = {
      { speaker = "주태", text = "말재주가 없어 상처 하나마다 그날의 싸움을 기억할 뿐입니다." },
      { speaker = "법정", text = "세상 어떤 화려한 상소문도 그대의 등 위에 남은 흔적만큼 무겁지는 않소." },
    },
  },
  [pair_key("한복", "사마사")] = {
    title = "주저하던 기주 목과 서늘한 결단의 후계자가 마주한 저울",
    lines = {
      { speaker = "한복", text = "큰 땅을 떠안고 있으면 하루하루가 칼날 위를 걷는 것처럼 위태롭기만 하오." },
      { speaker = "사마사", text = "망설임이 길어질수록 칼날은 밖이 아니라 안쪽에서 먼저 번져 오는 법입니다." },
    },
  },
  [pair_key("황보숭", "황조")] = {
    title = "절도 있는 한실 원로와 거친 강하 태수가 주고받은 방비의 논지",
    lines = {
      { speaker = "황보숭", text = "성벽을 높이 쌓아도 안쪽 장병의 마음을 잃으면 외침을 막아 내기 어렵소." },
      { speaker = "황조", text = "강물의 거센 흐름을 등지고 버텨 본 자라면 제 방식의 단단함도 알 것이오." },
    },
  },
  [pair_key("장제", "주창")] = {
    title = "노쇠한 무장의 탄식과 우직한 충신의 다짐이 스쳐 간 성문 앞",
    lines = {
      { speaker = "장제", text = "오랜 난세에 지쳐 가니 어디에 기대어야 끝이 보일지 모르겠구려." },
      { speaker = "주창", text = "끝을 따지기 전에 오늘 맡은 자리에서 한 걸음도 물러서지 않으면 됩니다!" },
    },
  },
  [pair_key("전위", "한복")] = {
    title = "바위 같은 호위 대장과 흔들리는 지방 수령의 대조적인 눈빛",
    lines = {
      { speaker = "전위", text = "생각이 복잡해질수록 내 손에 쥔 철극 두 자루만 믿고 앞을 막아서오." },
      { speaker = "한복", text = "부럽소. 그처럼 한길로 밀고 나갈 배짱이 있었다면 기주도 달라졌겠지요." },
    },
  },
  [pair_key("정보", "초선")] = {
    title = "강동의 노장이 건넨 조용한 격려와 난세를 건너온 이의 미소",
    lines = {
      { speaker = "정보", text = "칼과 창이 울부짖던 장안에서 그만큼 흔들리지 않았다니 보통 담력이 아니오." },
      { speaker = "초선", text = "작은 촛불도 바람을 잘 비껴가면 긴 밤을 끝까지 밝혀 줄 수 있는 법이지요." },
    },
  },
  [pair_key("제갈근", "화흠")] = {
    title = "온화한 오의 중신과 차분한 위의 상서가 나눈 평온한 담론",
    lines = {
      { speaker = "제갈근", text = "백성들이 안심하고 논을 갈 수 있는 날이 하루라도 더 빨리 오기를 바랄 뿐이오." },
      { speaker = "화흠", text = "그 뜻에는 어느 강 남쪽이나 북쪽의 법도가 다를 리가 없겠습니다." },
    },
  },
  [pair_key("서서", "손건")] = {
    title = "깊은 지략의 은사와 신의를 지켜 온 사신이 나눈 조용한 다짐",
    lines = {
      { speaker = "서서", text = "앞선 자리에서 물러나도 진영을 향한 마음까지 식는 법은 없습니다." },
      { speaker = "손건", text = "먼 길에 주고받은 작은 안부 하나가 오래도록 믿음을 이어 주는 법이지요." },
    },
  },
  [pair_key("손견", "순유")] = {
    title = "강동의 맹호와 말수 적은 명모사가 주고받은 전황의 핵심",
    lines = {
      { speaker = "손견", text = "적이 눈앞에서 흔들릴 때 주저하지 않고 밀어붙이는 것이 내 방식이오." },
      { speaker = "순유", text = "그 기세에 숨겨 둔 퇴로 하나만 짚어 두시면 어떤 진영도 버티지 못할 겁니다." },
    },
  },
  [pair_key("손책", "양수")] = {
    title = "호탕한 소패왕의 기백과 번뜩이는 재사가 맞선 짧은 논쟁",
    lines = {
      { speaker = "손책", text = "칼을 뽑아 하늘을 가를 기운이라면 천 리 강산도 금세 열린다!" },
      { speaker = "양수", text = "빠른 재주만큼이나 숨을 고르는 자리를 아셔야 끝까지 웃을 수 있답니다." },
    },
  },
  [pair_key("서서", "왕평")] = {
    title = "침착한 계책가와 우직한 협곡 수장이 나눈 방비의 호흡",
    lines = {
      { speaker = "서서", text = "산길은 화려한 전법보다 한 치 빈틈없는 진영 배치가 가장 무섭소." },
      { speaker = "왕평", text = "내게 맡겨진 좁은 목에서는 밤낮을 가리지 않고 방패벽을 세워 두겠소." },
    },
  },
  [pair_key("서서", "우금")] = {
    title = "깊은 사색의 모사와 엄정한 규율의 장수가 나눈 진영의 기준",
    lines = {
      { speaker = "서서", text = "위기가 닥쳤을 때 병사들이 움직이는 방향은 평소의 법도가 정해 주지요." },
      { speaker = "우금", text = "흔들리지 않는 군율이야말로 수많은 화살비보다 아군을 오래 지켜 주오." },
    },
  },
  [pair_key("서서", "유기")] = {
    title = "쓸쓸한 형주의 공자에게 전한 온화한 위로와 피신처의 당부",
    lines = {
      { speaker = "서서", text = "복잡한 궁중 다툼에 마음을 다치지 마시고 먼저 강가의 평온을 챙기시오." },
      { speaker = "유기", text = "먼 곳에서도 잊지 않고 안부를 물어 주시니 큰 위로가 됩니다." },
    },
  },
  [pair_key("유종", "이각")] = {
    title = "유약한 형주의 후계자와 거친 서량 무장이 스쳐 간 서늘한 대면",
    lines = {
      { speaker = "유종", text = "성벽을 열어 피를 줄이는 길도 백성을 살리는 하나의 선택이 아니겠소." },
      { speaker = "이각", text = "주인이 스스로 칼을 내려놓으면 다음 날엔 남의 처분만 기다리게 되는 법이지." },
    },
  },
  [pair_key("서서", "장각")] = {
    title = "학식 깊은 책사와 천하를 뒤흔든 도사가 마주 본 난세의 뿌리",
    lines = {
      { speaker = "서서", text = "백성의 고통을 읽은 눈은 밝았으나 그 끝을 다스릴 법도가 빠졌군요." },
      { speaker = "장각", text = "타는 목마름 앞에서는 낡은 서책보다 한 사발의 물이 먼저였을 뿐이다." },
    },
  },
  [pair_key("서서", "장소")] = {
    title = "고요히 물러난 지사와 강동의 깐깐한 원로가 나눈 치정의 이치",
    lines = {
      { speaker = "서서", text = "바른 길을 고집하는 목소리가 남아 있어야 조정의 저울이 기울지 않소." },
      { speaker = "장소", text = "화려한 공적보다 백성의 곡창을 지켜 내는 일이 언제나 더 무거운 법이지요." },
    },
  },
  [pair_key("손건", "손책")] = {
    title = "예의 바른 사신과 번개 같은 소패왕이 나눈 동맹의 약속",
    lines = {
      { speaker = "손건", text = "서둘러 칼을 맞대는 것보다 이웃의 신의를 얻어 두는 편이 훨씬 멀리 갑니다." },
      { speaker = "손책", text = "좋소! 앞장서서 길을 트는 일은 내가 맡을 테니 뒤쪽 약속은 그대가 챙겨 주오." },
    },
  },
  [pair_key("유선", "장굉")] = {
    title = "부드러운 촉의 후주와 강동 원로 문신이 나눈 예법의 대화",
    lines = {
      { speaker = "유선", text = "백성들이 고단해하지 않게 조용히 정사를 이어 가는 법을 배우고 있소." },
      { speaker = "장굉", text = "소란을 키우지 않고 고른 법도를 지키는 마음이 오래도록 나라를 붙들어 줍니다." },
    },
  },
  [pair_key("장수", "채옹")] = {
    title = "완성의 매서운 무장과 한실의 대학자가 마주한 세월의 간극",
    lines = {
      { speaker = "장수", text = "어르신께서 쓰신 글들이 불타는 난세에도 사람들에게 길을 밝혀 줄까요." },
      { speaker = "채옹", text = "종이는 타도 그 안에 담긴 도리를 기억하는 이가 있으면 다시 싹이 트는 법이오." },
    },
  },
  [pair_key("유선", "태사자")] = {
    title = "온화한 궁정의 주군과 의리 굳은 북해 명장이 나눈 신의의 서약",
    lines = {
      { speaker = "유선", text = "한 번 맺은 약속을 끝까지 지키려는 그대의 마음씨가 참으로 든든하구려." },
      { speaker = "태사자", text = "사나이의 맹세는 평온한 날보다 풍랑이 거센 날에 더욱 또렷해지는 법입니다." },
    },
  },
  [pair_key("유선", "채옹")] = {
    title = "고요한 서고의 묵향 속에서 후주와 노학자가 나눈 치국의 기본",
    lines = {
      { speaker = "유선", text = "어려운 경전 구절도 백성의 배고픔과 잇닿아 있다 들으니 다시 읽어 보고 싶소." },
      { speaker = "채옹", text = "그 한마디면 배움의 첫 단추는 이미 바르게 끼우신 셈입니다." },
    },
  },
  [pair_key("장굉", "장수")] = {
    title = "단정한 강동 문신과 거친 기습 명장이 주고받은 화해의 문답",
    lines = {
      { speaker = "장굉", text = "칼날을 꺾는 용기만큼이나 묵은 원한을 덮어 두는 도량도 귀한 법이오." },
      { speaker = "장수", text = "나 역시 피를 더 흘리기보다 고을의 평온을 지킬 길을 찾고 있소." },
    },
  },
  [pair_key("유선", "하후패")] = {
    title = "서쪽 산맥을 넘어온 귀순 장수에게 건넨 따뜻한 환대",
    lines = {
      { speaker = "유선", text = "먼 고개를 넘어온 수고가 컸으니 이제 이 성도 땅을 집처럼 편히 여기시오." },
      { speaker = "하후패", text = "허락해 주신 자리가 헛되지 않도록 변방의 방비에 힘을 다해 보답하겠습니다." },
    },
  },
  [pair_key("가규", "감택")] = {
    title = "수리 실무의 달인과 학식 깊은 강동 모사가 맞춘 계산의 정밀함",
    lines = {
      { speaker = "가규", text = "운하를 한 치만 깊게 파도 군량선의 운항 일수가 사흘은 줄어듭니다." },
      { speaker = "감택", text = "치밀한 계산이 뒷받침되면 백성들의 헛된 노역도 함께 덜 수 있겠군요." },
    },
  },
  [pair_key("장굉", "가규")] = {
    title = "강동의 원로 문신과 북방의 청렴한 태수가 나눈 목민의 길",
    lines = {
      { speaker = "장굉", text = "문서가 바르면 관아의 기강이 서고, 기강이 서야 백성의 시름이 줄어듭니다." },
      { speaker = "가규", text = "제방 하나를 쌓아도 기록을 맑게 남겨야 뒷사람이 흔들림 없이 잇는 법이지요." },
    },
  },
  [pair_key("곽사", "괴량")] = {
    title = "서량의 거친 호장과 형주의 온화한 책사가 마주 선 막사 안",
    lines = {
      { speaker = "곽사", text = "말 위에서 칼을 휘두르는 법은 알지만 백성 달래는 말재주는 영 어색하군." },
      { speaker = "괴량", text = "약탈을 멈추고 곡식을 나누는 작은 행동부터 시작하시면 충분합니다." },
    },
  },
  [pair_key("장굉", "공융")] = {
    title = "강동과 북해의 두 청류 문사가 나눈 학풍과 난세의 탄식",
    lines = {
      { speaker = "장굉", text = "전쟁 소식만 가득한 날에도 서찰로 안부를 나누니 잠시 숨통이 트이오." },
      { speaker = "공융", text = "선비들의 맑은 우정이 이어지는 한 천하의 예법도 쉽게 끊어지지 않겠지요." },
    },
  },
  [pair_key("괴월", "등애")] = {
    title = "형주 모사의 안목과 변방 둔전가의 흙 묻은 지도가 만난 자리",
    lines = {
      { speaker = "괴월", text = "싸움터가 열리기 전에 이미 그 땅의 곡식과 인심을 읽어 내는 눈이 놀랍소." },
      { speaker = "등애", text = "빈 배로 성을 지킬 수는 없으니 길 위의 보리 이삭부터 먼저 가꾸어 두었을 뿐이오." },
    },
  },
  [pair_key("괴월", "맹획")] = {
    title = "치밀한 문사의 저울질과 남중 수령의 호탕한 웃음이 교차한 객관",
    lines = {
      { speaker = "괴월", text = "먼 고개를 넘어와 교역을 청한다면 먼저 양쪽의 약속을 문서로 남기시오." },
      { speaker = "맹획", text = "우리 부족은 종이보다 서로 기울인 술잔을 더 오래 기억하는 법이오!" },
    },
  },
  [pair_key("괴월", "방통")] = {
    title = "신중한 형주의 책사와 파격적인 봉추의 시선이 맞부딪친 누각",
    lines = {
      { speaker = "괴월", text = "기발한 수 한 번으로 판을 흔들어도 뒷수습이 비면 오래가지 못하오." },
      { speaker = "방통", text = "반대로 너무 오래 재기만 하면 좋은 바람이 지나간 뒤에야 닻을 올리게 되지요." },
    },
  },
  [pair_key("괴월", "법정")] = {
    title = "서늘한 계산의 두 명참모가 조용히 주고받은 대세의 맥점",
    lines = {
      { speaker = "괴월", text = "은혜와 원한을 분명히 가르는 그대의 눈이 때로는 칼보다 날카롭군요." },
      { speaker = "법정", text = "흐릿한 정으로 일을 그르치는 것보다 선명한 저울을 쓰는 편이 백성에게도 낫소." },
    },
  },
  [pair_key("괴월", "비의")] = {
    title = "형주의 노련한 참모와 온화한 촉의 재상이 나눈 화합의 지혜",
    lines = {
      { speaker = "괴월", text = "서로 다른 뜻이 부딪칠 때 웃음으로 매듭을 푸는 재주는 아무나 못 배웁니다." },
      { speaker = "비의", text = "모진 바람에도 버드나무 가지가 부러지지 않듯, 유연함도 큰 힘이 되는 법이지요." },
    },
  },
  [pair_key("노식", "동윤")] = {
    title = "한실의 원로 학자와 촉한의 정직한 시중이 나눈 궁정의 기강",
    lines = {
      { speaker = "노식", text = "권세 있는 자의 눈치를 보며 입을 다무는 순간 조정의 뿌리는 이미 시듭니다." },
      { speaker = "동윤", text = "그 가르침대로 주군 곁에서 쓴소리를 아끼지 않는 신하로 남아 있겠습니다." },
    },
  },
  [pair_key("노식", "등애")] = {
    title = "경학에 깊은 노선생과 험지를 개척한 실무 무장의 뜻깊은 조우",
    lines = {
      { speaker = "노식", text = "책 속의 도리가 헛되지 않으려면 결국 백성이 배불리 먹는 땅에서 열매를 맺어야 하오." },
      { speaker = "등애", text = "황무지에 물길을 트며 배운 이치도 어르신 말씀과 다르지 않습니다." },
    },
  },
  [pair_key("노식", "맹획")] = {
    title = "예법의 스승과 남중의 대추장이 마주 앉아 나눈 다름과 존중",
    lines = {
      { speaker = "노식", text = "풍속과 말이 달라도 백성을 아끼는 마음의 뿌리는 결국 한곳으로 모이오." },
      { speaker = "맹획", text = "그렇게 먼저 존중해 주는 어른이라면 우리 부족도 기꺼이 말에서 내리겠소." },
    },
  },
  [pair_key("도겸", "등애")] = {
    title = "너그러운 서주 목과 둔전 장수가 함께 바라본 봄철 들판",
    lines = {
      { speaker = "도겸", text = "피란 온 이들이 저마다 쟁기를 다시 잡을 수 있다면 이보다 큰 복이 없소." },
      { speaker = "등애", text = "종자와 보리 수확을 미리 맞추어 두었으니 올해 가을은 한결 든든할 겁니다." },
    },
  },
  [pair_key("도겸", "맹획")] = {
    title = "온후한 지방 수령과 자유로운 남중 수령이 나눈 평안한 약속",
    lines = {
      { speaker = "도겸", text = "먼 길마다 칼을 세우기보다 따뜻한 차 한 잔과 곡식을 나누고 싶소." },
      { speaker = "맹획", text = "허허, 그런 주인이라면 우리 사내들도 함부로 들판을 어지럽히지 않겠소!" },
    },
  },
  [pair_key("사마소", "안량")] = {
    title = "서늘한 권력의 설계자와 거침없는 북방 선봉이 마주 선 자리",
    lines = {
      { speaker = "사마소", text = "앞줄의 함성이 아무리 우렁차도 전황의 결말은 뒤쪽 저울에서 결정되는 법이오." },
      { speaker = "안량", text = "책상 앞의 계산이 적진을 꿰뚫는 창날보다 빠를 수 있는지 어디 두고 봅시다!" },
    },
  },
  [pair_key("사마소", "엄안")] = {
    title = "냉철한 야심가와 굽히지 않는 백발 노장이 주고받은 서릿발 문답",
    lines = {
      { speaker = "사마소", text = "대세가 기울어졌음을 아는 노장이라면 헛된 고집을 접을 때가 되지 않았소." },
      { speaker = "엄안", text = "목이 떨어져도 굽히지 않는 뼈대가 남아 있는 한 나는 내 길을 걸을 뿐이오." },
    },
  },
  [pair_key("사마소", "오의")] = {
    title = "정밀한 정국의 지휘관과 묵묵한 노련 후군 대장의 차분한 대면",
    lines = {
      { speaker = "사마소", text = "변방의 긴 행군을 흔들림 없이 뒷받침하는 솜씨가 결코 가볍지 않군요." },
      { speaker = "오의", text = "빛나는 공적보다 병사들을 온전히 데리고 돌아오는 일이 언제나 더 무겁습니다." },
    },
  },
  [pair_key("사마소", "왕랑")] = {
    title = "권력의 새 시대를 여는 이와 옛 경학의 원로가 나눈 명분의 대화",
    lines = {
      { speaker = "사마소", text = "오랜 예법도 결국 천하를 하나로 묶어 낼 힘이 있을 때라야 빛을 발합니다." },
      { speaker = "왕랑", text = "허나 힘으로 눌러 얻은 복종은 백성의 마음속에 오래 뿌리내리지 못하오." },
    },
  },
  [pair_key("사마소", "원소")] = {
    title = "차가운 현실주의자와 명문가의 거두가 견준 천하 통솔의 저울",
    lines = {
      { speaker = "사마소", text = "가문의 이름을 내세우는 동안 실속 있는 기둥을 먼저 쥔 쪽이 판을 가져가오." },
      { speaker = "원소", text = "명망 없는 패권은 오래가지 못하오. 사방의 선비가 모이는 까닭을 아셔야지." },
    },
  },
  [pair_key("안량", "엄안")] = {
    title = "불같은 기병 돌격과 쇠처럼 단단한 노장의 결기가 부딪친 전선",
    lines = {
      { speaker = "안량", text = "내 기병이 치고 들어가면 어떤 성벽의 방패도 순식간에 무너질 것이오!" },
      { speaker = "엄안", text = "젊은 장수의 패기는 좋다만, 노병의 묵직한 창끝도 쉽게 꺾이진 않는다네." },
    },
  },
  [pair_key("안량", "왕랑")] = {
    title = "북방의 매서운 무장과 장중한 유학자 태수가 나눈 상반된 시선",
    lines = {
      { speaker = "안량", text = "적군이 성문 앞까지 왔는데도 긴 상소문부터 읊고 계실 참이십니까." },
      { speaker = "왕랑", text = "칼을 뽑기 전에 명분을 바로 세워 두어야 훗날 백성의 원망을 덜어 낼 수 있소." },
    },
  },
  [pair_key("안량", "유언")] = {
    title = "거친 하북 선봉과 익주 분지의 주인이 주고받은 변경의 긴장",
    lines = {
      { speaker = "안량", text = "좁은 협곡이라 해도 기세 좋게 몰아치면 길은 저절로 열리게 마련이오!" },
      { speaker = "유언", text = "그 길목을 지키는 산안개와 험준한 바위를 너무 가볍게 보지 마시게." },
    },
  },
  [pair_key("엄안", "왕랑")] = {
    title = "노익장을 과시하는 파군 태수와 학식 깊은 원로가 나눈 절개",
    lines = {
      { speaker = "엄안", text = "머리가 하얗게 세어도 부끄러운 항복 문서를 쓰는 일만은 할 수 없구려." },
      { speaker = "왕랑", text = "그 한결같은 절개가 어지러운 시국에 귀한 본보기가 되는 법이지요." },
    },
  },
  [pair_key("엄안", "원소")] = {
    title = "굽히지 않는 백발 무장과 하북 명문가의 주군이 나눈 기백의 문답",
    lines = {
      { speaker = "엄안", text = "큰 군세를 거느렸다고 해서 작은 고을의 자존심까지 꺾을 수는 없소." },
      { speaker = "원소", text = "허허, 그런 기개를 지닌 노장이 있으니 변방 수비가 쉽게 뚫리지 않는군." },
    },
  },
  [pair_key("장소", "장익")] = {
    title = "강동의 깐깐한 재정 원로와 촉한의 현실적 병참 장수가 맞춘 눈",
    lines = {
      { speaker = "장소", text = "나라의 곳간을 비우면서까지 치르는 출병은 백성에게 죄를 짓는 일이오." },
      { speaker = "장익", text = "저도 수레 바퀴가 감당하지 못할 원정을 앞장서서 말려 온 터라 뜻이 같구려." },
    },
  },
  [pair_key("장소", "정욱")] = {
    title = "원칙을 지키는 노신하와 냉혹한 실리의 모사가 겨룬 서늘한 문답",
    lines = {
      { speaker = "장소", text = "위급할수록 법도의 기준을 낮추지 않아야 조정의 무게가 남는 법이오." },
      { speaker = "정욱", text = "살아남지 못한 조정의 법도가 누구를 지켜 줄 수 있을지 먼저 따져 보셔야지." },
    },
  },
  [pair_key("장소", "조비")] = {
    title = "장중한 문신 원로와 치밀한 위의 황제가 나눈 국정 통솔의 논지",
    lines = {
      { speaker = "장소", text = "형벌과 은혜가 한쪽에만 치우치면 백성들은 어느 장단에 맞춰야 할지 헤매오." },
      { speaker = "조비", text = "좋은 충고구려. 상벌의 기준을 선명히 적어 두고 지방 수령들의 눈을 맞추겠소." },
    },
  },
  [pair_key("장소", "조창")] = {
    title = "차분한 내치의 기둥과 호탕한 기마 왕자가 마주 선 뜰",
    lines = {
      { speaker = "장소", text = "칼을 뽑아 세운 무공도 뒤쪽의 창고가 든든해야 오래 빛나는 법이지요." },
      { speaker = "조창", text = "어르신 말씀이 맞소. 돌아오면 군마와 병사의 씀씀이부터 깔끔히 정리하겠소." },
    },
  },
  [pair_key("장완", "정봉")] = {
    title = "온화한 촉의 재상과 노련한 강동 무장이 나눈 수비와 화평의 뜻",
    lines = {
      { speaker = "장완", text = "먼 국경에서 땀 흘려 주신 덕분에 두 고을의 백성이 숨을 고르고 있습니다." },
      { speaker = "정봉", text = "쓸데없는 싸움을 줄이고 제 자리를 묵묵히 지키는 것이 가장 큰 충성 아니겠소." },
    },
  },
  [pair_key("장완", "종요")] = {
    title = "성도의 정직한 재상과 위의 원로 명필이 주고받은 치국의 정론",
    lines = {
      { speaker = "장완", text = "공문 한 줄에도 백성의 한숨이 담겨 있다고 여기니 붓을 들 때마다 조심스럽소." },
      { speaker = "종요", text = "그 무거운 마음을 잃지 않는 신하가 있는 한 어느 고을도 쉽게 흔들리지 않지요." },
    },
  },
  [pair_key("장완", "채모")] = {
    title = "차분한 내치의 수장과 형주 수군 대장이 마주한 물길의 질서",
    lines = {
      { speaker = "장완", text = "장강의 나루터가 열려 있어야 곡식과 소금이 백성의 밥상에 고루 닿습니다." },
      { speaker = "채모", text = "물살이 거친 날에도 수군들이 순찰을 놓지 않는 까닭이 바로 거기에 있지요." },
    },
  },
  [pair_key("장익", "하후연")] = {
    title = "신중한 병참 장수와 질풍 같은 급습 명장이 나눈 속도와 보급의 공방",
    lines = {
      { speaker = "장익", text = "아무리 빠른 기병이라도 사흘 뒤의 곡식이 끊기면 길 위에서 멈추고 마오." },
      { speaker = "하후연", text = "그래서 적이 숨을 돌리기 전에 단숨에 매듭짓고 돌아오는 법을 익혀 둔 것이지!" },
    },
  },
  [pair_key("장완", "한당")] = {
    title = "촉의 묵직한 재상과 삼대를 섬긴 강동 노장이 나눈 신의의 담화",
    lines = {
      { speaker = "장완", text = "오랜 세월 흔들리지 않고 방어선을 지켜 오신 노고에 깊이 고개 숙입니다." },
      { speaker = "한당", text = "큰 공보다 맡겨진 강변을 온전히 넘겨주는 것이 노병의 마지막 보람이지요." },
    },
  },
  [pair_key("장완", "한수")] = {
    title = "조정 내치의 달인과 서량 변경의 노련 수령이 맞춘 교역의 호흡",
    lines = {
      { speaker = "장완", text = "산맥 너머의 소란을 잠재우려면 칼보다 먼저 고른 교역로를 열어야 합니다." },
      { speaker = "한수", text = "양쪽 백성이 배불리 나누어 가질 수만 있다면 기꺼이 고개의 문턱을 트겠소." },
    },
  },
  [pair_key("고순", "곽사")] = {
    title = "과묵한 함진영 대장과 거친 서량 무장이 나눈 군율의 경계",
    lines = {
      { speaker = "고순", text = "싸움을 이기고도 민가를 어지럽히는 부대는 결국 머지않아 스스로 무너집니다." },
      { speaker = "곽사", text = "칼밥 먹는 놈들한테 법도를 들이대다니 여전히 깐깐하기 짝이 없군." },
    },
  },
  [pair_key("고순", "곽회")] = {
    title = "흔들리지 않는 규율의 두 명장이 새벽 성벽에서 나눈 경의",
    lines = {
      { speaker = "고순", text = "초소 교대가 정확해야 밤안개 속에서도 적의 기척을 놓치지 않는 법입니다." },
      { speaker = "곽회", text = "과묵하시지만 기본을 다루는 솜씨는 누구보다 단단하시군요." },
    },
  },
  [pair_key("고순", "마등")] = {
    title = "함진영의 정제된 방진과 서량 기병의 거친 질주가 맞선 문답",
    lines = {
      { speaker = "고순", text = "질주하는 말발굽이 아무리 빨라도 흔들리지 않는 방패벽 앞에서는 멈추기 마련이오." },
      { speaker = "마등", text = "그렇기에 서량 기병도 틈을 찾는 눈을 함께 길러 두고 있다네." },
    },
  },
  [pair_key("고순", "마량")] = {
    title = "말수 적은 무장과 인후한 형주 명사가 조용히 주고받은 신뢰",
    lines = {
      { speaker = "고순", text = "화려한 찬사보다 병사들이 지칠 때 건네주는 맑은 약조가 더 고맙습니다." },
      { speaker = "마량", text = "묵묵히 진영을 지켜 내시는 그 정직함이야말로 모두가 기댈 수 있는 버팀목이지요." },
    },
  },
  [pair_key("고순", "미축")] = {
    title = "청렴한 군율의 대장과 정직한 거상 출신 참모가 맞춘 보급",
    lines = {
      { speaker = "고순", text = "장병들의 무기와 갑옷을 단정히 갖추어 두니 출진 준비가 한결 가볍습니다." },
      { speaker = "미축", text = "한 치도 헛되이 쓰지 않으시니 물자를 마련하는 보람이 절로 납니다." },
    },
  },
  [pair_key("공손찬", "곽사")] = {
    title = "북방 백마의 호쾌한 기동과 서량의 거친 야성이 부딪친 대치",
    lines = {
      { speaker = "공손찬", text = "탁 트인 평원이라면 내 백마의종이 적의 앞뒤를 순식간에 갈라 놓소!" },
      { speaker = "곽사", text = "흥, 사막 모래바람을 견뎌 본 놈들은 흰 말 깃발 따위에 놀라지 않지." },
    },
  },
  [pair_key("공손찬", "방덕")] = {
    title = "북방과 서량의 두 백마 명장이 말 위에서 주고받은 무인의 기개",
    lines = {
      { speaker = "공손찬", text = "흰 말을 타고 선봉을 가르는 그 기백을 보니 옛 북방의 전장이 떠오르는구려!" },
      { speaker = "방덕", text = "깃발의 색이 아니라 끝까지 물러서지 않는 창끝이 승부를 가르는 법이지요." },
    },
  },
  [pair_key("공손찬", "서성")] = {
    title = "평원의 질풍 기병과 강동의 철벽 수비장이 나눈 공방의 시선",
    lines = {
      { speaker = "공손찬", text = "장벽을 높여 둔다고 기병의 속도를 언제까지 막아 낼 수 있겠소." },
      { speaker = "서성", text = "강바람과 목책이 맞물린 곳에서는 말 한 필보다 침착한 화살이 더 멀리 가오." },
    },
  },
  [pair_key("공손찬", "손견")] = {
    title = "북방의 백마장군과 강동의 맹호가 마주 선 군영의 뜨거운 공기",
    lines = {
      { speaker = "공손찬", text = "북쪽 초원을 호령하던 기세로 남쪽의 강호와 뜻을 맞추니 가슴이 탁 트이오!" },
      { speaker = "손견", text = "서로의 등 뒤를 믿고 맡길 수 있다면 천하의 어떤 적진도 두렵지 않지." },
    },
  },
  [pair_key("공손찬", "악진")] = {
    title = "호쾌한 기병 선봉과 가장 먼저 성벽을 오르던 돌격장의 만남",
    lines = {
      { speaker = "공손찬", text = "키가 크지 않아도 성루를 가장 먼저 밟는다 들으니 과연 눈빛이 매섭구려." },
      { speaker = "악진", text = "장군의 백마가 들이치는 순간 그 뒤를 가장 먼저 메워 보이겠습니다." },
    },
  },
  [pair_key("오의", "왕윤")] = {
    title = "묵묵한 노련 무장과 고집스러운 한실 사도가 나눈 조정의 걱정",
    lines = {
      { speaker = "오의", text = "궁중의 정쟁이 깊어질수록 변방의 병사들은 누구를 믿어야 할지 헤매오." },
      { speaker = "왕윤", text = "어지러운 때일수록 중심을 지키는 한두 기둥이 나라의 명맥을 이어 주지요." },
    },
  },
  [pair_key("오의", "원술")] = {
    title = "검소한 후군 대장과 화려한 회남 주인이 견준 군영의 기강",
    lines = {
      { speaker = "오의", text = "수레와 막사가 지나치게 화려하면 험한 행군길에서 먼저 짐이 되고 맙니다." },
      { speaker = "원술", text = "위엄을 세울 줄 모르는 군영은 제후들 사이에서 가볍게 보이기 마련이오." },
    },
  },
  [pair_key("오의", "유표")] = {
    title = "단단한 노장과 형주의 온화한 목민관이 나눈 강산의 안녕",
    lines = {
      { speaker = "오의", text = "큰 싸움을 피하는 지혜도 좋지만 성문 밖의 경계만큼은 늦추지 마십시오." },
      { speaker = "유표", text = "형주의 물길과 학당을 지켜 내려면 장군 같은 든든한 방비가 꼭 필요하오." },
    },
  },
  [pair_key("오의", "이엄")] = {
    title = "촉한의 두 원로가 산악 수송로 앞에서 맞춘 보급의 박자",
    lines = {
      { speaker = "오의", text = "뒤쪽에서 길과 막사를 고쳐 두어야 앞선 장수들이 지치지 않고 버티오." },
      { speaker = "이엄", text = "배와 수레의 마감 시각만 흔들리지 않는다면 원정군의 걱정은 반으로 줄지요." },
    },
  },
  [pair_key("오의", "장각")] = {
    title = "절도 있는 관군 노장과 민란을 일으킨 도사가 마주 본 세상의 병",
    lines = {
      { speaker = "오의", text = "백성의 시름을 알았다 해도 전란의 불길을 키운 책임은 가볍지 않소." },
      { speaker = "장각", text = "창고 문을 닫아 둔 조정의 귀가 먼저 닫혀 있었기에 일어난 소리일 뿐이다." },
    },
  },
  [pair_key("왕윤", "원술")] = {
    title = "한실의 옛 충신과 옥새를 노리는 회남 세력이 맞선 서늘한 눈빛",
    lines = {
      { speaker = "왕윤", text = "신하가 제 주인의 자리를 넘보는 순간 천하는 끝없는 다툼에 빠지오." },
      { speaker = "원술", text = "힘을 잃은 옥좌에 매달리는 명분이 지금 누구를 먹여 살린단 말인가." },
    },
  },
  [pair_key("왕윤", "유기")] = {
    title = "근엄한 원로 사도가 병색 짙은 형주 공자에게 전한 짧은 격려",
    lines = {
      { speaker = "왕윤", text = "부드러운 성품이라고 해서 스스로를 작게 여기실 까닭은 없소." },
      { speaker = "유기", text = "어르신 말씀을 새겨 두고 강가의 평온부터 차분히 지켜 내겠습니다." },
    },
  },
  [pair_key("왕윤", "유표")] = {
    title = "장안의 사도와 형주의 주인이 서찰 끝에 나눈 한실의 앞날",
    lines = {
      { speaker = "왕윤", text = "형주만큼은 학풍과 질서가 남아 있으니 한실의 희망을 놓지 마시오." },
      { speaker = "유표", text = "무리하게 칼을 들지 않고도 이 땅의 평온을 오래도록 이어 가고 싶소." },
    },
  },
  [pair_key("왕윤", "이엄")] = {
    title = "강직한 조정 원로와 깐깐한 요충지 수령이 나눈 법도의 무게",
    lines = {
      { speaker = "왕윤", text = "원칙이 무너진 자리에서는 어떤 공적도 오래가지 못하는 법이오." },
      { speaker = "이엄", text = "백제성의 수비와 물류 규율만큼은 한 치도 흔들림 없이 지켜 두겠습니다." },
    },
  },
  [pair_key("왕윤", "장각")] = {
    title = "법도를 지키려는 사도와 새 하늘을 외치던 도사의 날 선 문답",
    lines = {
      { speaker = "왕윤", text = "어지러운 세상을 고친다는 말로 질서까지 무너뜨릴 수는 없소." },
      { speaker = "장각", text = "백성이 살지 못하는 질서를 누구를 위해 남겨 두어야 한단 말인가." },
    },
  },
  [pair_key("황조", "가규")] = {
    title = "강하의 거친 수군 수령과 북방의 청렴한 수리 전문가가 나눈 대면",
    lines = {
      { speaker = "황조", text = "물살을 가로막고 적을 쳐내는 데는 말재주보다 튼튼한 전선이 먼저지." },
      { speaker = "가규", text = "그 전선이 얕은 여울에 걸리지 않도록 물길과 둑을 먼저 살피는 것도 내 일입니다." },
    },
  },
  [pair_key("황조", "간옹")] = {
    title = "투박한 강하 태수에게 재치 있는 풍자를 던진 사신의 웃음",
    lines = {
      { speaker = "황조", text = "웃는 낯으로 남의 성벽에 들어오다니 간도 꽤나 큰 사신이로군." },
      { speaker = "간옹", text = "화살보다 가벼운 농담 한마디로 피를 줄일 수 있다면 이보다 남는 장사가 없지요." },
    },
  },
  [pair_key("황조", "동윤")] = {
    title = "거침없는 지방 수령과 궁정의 청렴한 감찰관이 맞선 세수의 기준",
    lines = {
      { speaker = "황조", text = "병사들에게 줄 몫을 아끼다가는 강변 성채를 하루도 못 버티는 법이오." },
      { speaker = "동윤", text = "쓰임이 분명한 군수비는 아끼지 않되, 출처가 흐릿한 낭비만큼은 막아야 합니다." },
    },
  },
  [pair_key("황조", "동탁")] = {
    title = "장강 중류의 거친 수령과 서량의 포효가 맞부딪친 군영 어귀",
    lines = {
      { speaker = "황조", text = "서량 말이 아무리 거세어도 물 위에서는 한 걸음조차 내딛지 못하오!" },
      { speaker = "동탁", text = "흥, 좁은 강변에 웅크린 자가 큰 천하의 바람을 어찌 다 알겠느냐." },
    },
  },
  [pair_key("황조", "마속")] = {
    title = "현장의 묵직한 수군 대장과 병서에 밝은 젊은 책사의 공방",
    lines = {
      { speaker = "황조", text = "지도 위에 선을 긋는 것과 거센 물결 위에서 활을 쏘는 것은 하늘과 땅 차이지." },
      { speaker = "마속", text = "그래도 큰 흐름을 먼저 읽어 두면 헛된 희생을 반으로 줄일 수 있답니다." },
    },
  },
  [pair_key("가규", "동탁")] = {
    title = "묵묵한 치정의 목민관과 서량의 거친 권세가 사이에 흐른 냉기",
    lines = {
      { speaker = "가규", text = "성벽을 쌓아 두어도 들판의 백성이 흩어지면 고을의 숨통은 곧 끊깁니다." },
      { speaker = "동탁", text = "듣기 좋은 소리보다 지금 당장 움직일 수 있는 칼과 말이 먼저다." },
    },
  },
  [pair_key("가규", "마속")] = {
    title = "실무를 닦아 온 수리 전문가와 이론에 밝은 젊은 참모의 대화",
    lines = {
      { speaker = "가규", text = "제방의 흙 한 줌도 빗물을 맞아 보아야 단단한지 무른지 알 수 있습니다." },
      { speaker = "마속", text = "좋은 깨우침이구려. 책 속의 계책도 현장의 흙냄새와 함께 맞추어 두겠소." },
    },
  },
  [pair_key("가규", "문추")] = {
    title = "치밀한 보급 실무자와 거침없는 하북 기병 장수가 맞춘 호흡",
    lines = {
      { speaker = "가규", text = "돌격이 빠를수록 강 건너편에 건초와 수레를 미리 준비해 두어야 합니다." },
      { speaker = "문추", text = "뒤쪽 길을 그렇게 깔끔히 터 준다 하니 앞장서서 달릴 맛이 절로 나는군!" },
    },
  },
  [pair_key("가규", "반장")] = {
    title = "운하를 정비하는 태수와 강변을 봉쇄하는 명장이 나눈 실리의 뜻",
    lines = {
      { speaker = "가규", text = "물길을 고르게 정비하면 군량선도 적의 추격을 피해 쉽게 움직입니다." },
      { speaker = "반장", text = "내가 지키는 둑마다 새 방패와 창을 세워 두고 그 물길을 든든히 막아 두겠소." },
    },
  },
  [pair_key("가규", "비의")] = {
    title = "청렴한 두 실무 명신이 조용한 관아에서 나눈 민생 회복의 길",
    lines = {
      { speaker = "가규", text = "작은 도랑 하나를 고쳐 두는 일이 백성에게는 백 마디 찬사보다 더 반갑습니다." },
      { speaker = "비의", text = "그렇게 묵묵히 쌓은 신뢰야말로 어떤 풍파에도 무너지지 않는 큰 성벽이지요." },
    },
  },
  [pair_key("사마사", "순유")] = {
    title = "냉철한 권력의 후계자와 말수 적은 명모사가 맞춘 정국의 저울",
    lines = {
      { speaker = "사마사", text = "겉으로 드러난 움직임보다 그 뒤에 숨겨진 의도를 먼저 읽어야 하오." },
      { speaker = "순유", text = "고요히 흐름을 지켜보시면 결정적인 틈은 제 발로 드러나는 법이지요." },
    },
  },
  [pair_key("사마사", "양수")] = {
    title = "서늘한 통솔자와 번뜩이는 재사가 마주 앉아 나눈 절제의 무게",
    lines = {
      { speaker = "사마사", text = "재주가 예리할수록 스스로의 혀를 다스릴 줄 아는 법부터 익히시오." },
      { speaker = "양수", text = "눈앞의 이치를 삼키고 침묵하는 일만큼 고된 수련도 없겠군요." },
    },
  },
  [pair_key("사마사", "여포")] = {
    title = "차분한 정국 장악자와 천하무쌍 무장이 맞선 서늘한 침묵",
    lines = {
      { speaker = "사마사", text = "칼끝이 아무리 매서워도 믿고 등을 맡길 기둥이 없으면 오래가지 못하오." },
      { speaker = "여포", text = "어쭙잖은 훈계보다 말 위에서 맞붙을 배짱부터 먼저 보여 보시오!" },
    },
  },
  [pair_key("사마사", "왕평")] = {
    title = "엄정한 위의 지휘관과 묵직한 촉한의 수비장이 나눈 경의",
    lines = {
      { speaker = "사마사", text = "협곡 하나를 맡겨도 한 치 빈틈없이 지켜 내는 솜씨가 참으로 단단하오." },
      { speaker = "왕평", text = "화려한 계책 없이도 기본을 지키는 진영이 가장 무너지기 어려운 법이지요." },
    },
  },
  [pair_key("사마사", "요화")] = {
    title = "치밀한 전략가와 오랜 세월 초소를 지켜 온 노병의 조용한 문답",
    lines = {
      { speaker = "사마사", text = "젊은 장수들이 지칠 때도 제 자리를 지키는 그 끈기가 가볍지 않군요." },
      { speaker = "요화", text = "오늘 맡겨진 성문을 내일 아침 온전히 넘기는 것이 제 전부의 도리입니다." },
    },
  },
  [pair_key("순유", "양수")] = {
    title = "말을 아끼는 명참모와 재치가 넘치는 주부가 나눈 침묵의 가르침",
    lines = {
      { speaker = "순유", text = "알고도 말하지 않는 순간이 때로는 열 마디 간언보다 훨씬 무겁습니다." },
      { speaker = "양수", text = "선생의 깊은 눈빛을 보니 제 가벼운 재담이 부끄러워지는구려." },
    },
  },
  [pair_key("순유", "요화")] = {
    title = "신중한 모사와 성실한 파수장이 새벽 야영지에서 나눈 호흡",
    lines = {
      { speaker = "순유", text = "계책이 빛나려면 먼저 초소에서 작은 기척을 놓치지 않아야 합니다." },
      { speaker = "요화", text = "어둠 속에서 깃발 하나 흔들리는 것까지 살피며 대기해 두겠습니다." },
    },
  },
  [pair_key("순유", "우금")] = {
    title = "조용한 병법가와 엄정한 군율의 대장이 함께 점검한 진영의 선",
    lines = {
      { speaker = "순유", text = "진형이 바르게 서 있으면 어떤 야습도 결국 스스로 꺾이고 맙니다." },
      { speaker = "우금", text = "규율을 뼈대로 삼아 둔 부대라면 계책도 한 치 오차 없이 펼쳐질 것이오." },
    },
  },
  [pair_key("순유", "원소")] = {
    title = "결단력 있는 모사와 망설이는 하북 거두가 주고받은 시기의 저울",
    lines = {
      { speaker = "순유", text = "좋은 기회는 회의실이 길어지는 동안 이미 강을 건너 떠나 버립니다." },
      { speaker = "원소", text = "큰 군세를 움직일 때는 사방의 뜻이 하나로 모이기를 기다려야 하오." },
    },
  },
  [pair_key("순유", "이각")] = {
    title = "차분한 전략가와 거친 서량 무장이 스쳐 간 서늘한 평가",
    lines = {
      { speaker = "순유", text = "날뛴다고 해서 성벽이 저절로 무너지는 법은 없는 줄 아셔야 합니다." },
      { speaker = "이각", text = "머리로만 따지는 놈들은 모래바람 속에서 금세 길을 잃기 마련이지." },
    },
  },
  [pair_key("정봉", "조식")] = {
    title = "노련한 강동 무장과 감수성 깊은 문인이 나눈 전장과 시구의 거리",
    lines = {
      { speaker = "정봉", text = "찬 강바람을 맞아 보신 분이라면 이 짧은 한숨의 무게도 아실 것입니다." },
      { speaker = "조식", text = "장군의 거친 손등에 새겨진 세월이 어떤 시구보다 더 묵직하게 다가오오." },
    },
  },
  [pair_key("정봉", "조홍")] = {
    title = "강동의 불굴 수비장과 위의 호탕한 돌파장이 주고받은 무인의 예",
    lines = {
      { speaker = "정봉", text = "물 위에서든 말 위에서든 끝까지 자리를 지키는 자가 결국 이기는 법이지요." },
      { speaker = "조홍", text = "좋소! 그 뚝심이라면 다음 전장에서도 정면으로 겨루어 볼 만하겠군!" },
    },
  },
  [pair_key("정봉", "종회")] = {
    title = "노장의 묵직한 경험과 청년 책사의 오만한 재주가 맞부딪친 회랑",
    lines = {
      { speaker = "정봉", text = "기발한 수 한 번에 기대다 보면 바람이 바뀌는 날에 크게 흔들리는 법이오." },
      { speaker = "종회", text = "허나 낡은 방패만 들고 있는 동안 승부의 물줄기는 이미 흘러가 버립니다." },
    },
  },
  [pair_key("정봉", "진군")] = {
    title = "현장의 노병과 조정의 법도 수호자가 나눈 상벌의 기준",
    lines = {
      { speaker = "정봉", text = "눈보라 속을 지켜 낸 병사들에게는 맑고 공정한 포상이 가장 큰 힘입니다." },
      { speaker = "진군", text = "공적 기록을 빠짐없이 챙겨 두었으니 그 수고가 결코 헛되지 않을 것입니다." },
    },
  },
  [pair_key("정봉", "진궁")] = {
    title = "강직한 두 인물이 각자의 신의를 두고 나눈 짧은 경의",
    lines = {
      { speaker = "정봉", text = "뜻을 굽히지 않으려는 고집이야말로 난세의 무장을 버티게 하는 뼈대이지요." },
      { speaker = "진궁", text = "끝까지 제 자리를 지키는 무장의 눈빛을 보니 마음이 한결 든든하구려." },
    },
  },
  [pair_key("제갈각", "조식")] = {
    title = "기민한 강동의 젊은 중신과 우아한 문인이 겨룬 문장의 결",
    lines = {
      { speaker = "제갈각", text = "칼을 뽑지 않고도 글줄로 사람의 마음을 움직이는 힘은 참으로 놀랍군요." },
      { speaker = "조식", text = "재주가 번뜩일수록 고운 여백을 남겨 두어야 오래도록 울림이 남는 법이오." },
    },
  },
  [pair_key("제갈각", "조홍")] = {
    title = "과감한 전략가와 호쾌한 친족 무장이 마주 선 국경 막사",
    lines = {
      { speaker = "제갈각", text = "적이 익숙한 수비에 기대는 틈을 파고들면 생각보다 쉽게 균열이 납니다." },
      { speaker = "조홍", text = "그렇게 열린 틈이라면 내 기병이 누구보다 먼저 꿰뚫어 보일 자신이 있소!" },
    },
  },
  [pair_key("제갈각", "종회")] = {
    title = "당대의 두 총명한 청년 책략가가 서로를 견준 서늘한 미소",
    lines = {
      { speaker = "제갈각", text = "서로 같은 수를 읽고 있다면 결국 누가 먼저 결단을 내리느냐의 싸움이군." },
      { speaker = "종회", text = "흥, 빠른 눈치만큼이나 뒷감당의 배짱도 있으신지 곧 확인해 보지요." },
    },
  },
  [pair_key("제갈각", "진궁")] = {
    title = "야심 찬 젊은 재사와 원칙을 고수하는 명참모의 엇갈린 조언",
    lines = {
      { speaker = "제갈각", text = "대담한 포석으로 판을 단숨에 키울 때가 바로 지금 아니겠습니까." },
      { speaker = "진궁", text = "기운이 앞설수록 백성의 피로와 법도의 무게부터 함께 헤아려 보셔야 합니다." },
    },
  },
  [pair_key("제갈각", "초선")] = {
    title = "기세가 들끓는 젊은 중신에게 건넨 고요하고 뼈 있는 당부",
    lines = {
      { speaker = "제갈각", text = "천하가 손바닥 안에 들어온 듯할 때가 가장 즐거운 순간이지요." },
      { speaker = "초선", text = "높이 올라갈수록 발아래 불어오는 바람을 조심히 살피셔야 한답니다." },
    },
  },
  [pair_key("손건", "유기")] = {
    title = "예의 바른 사신이 강하의 병약한 공자에게 전한 따뜻한 위로",
    lines = {
      { speaker = "손건", text = "먼 강길에 안부를 묻는 서찰을 올리니 부디 몸조리부터 잘 챙기십시오." },
      { speaker = "유기", text = "한결같은 정성 덕분에 고단한 하루도 한층 편안해지는구려." },
    },
  },
  [pair_key("손건", "유장")] = {
    title = "신의를 지켜 온 사신과 온건한 익주 목이 나눈 화평의 뜻",
    lines = {
      { speaker = "손건", text = "두 고을이 서로 등을 기대면 험한 산맥 너머의 바람도 막아 낼 수 있습니다." },
      { speaker = "유장", text = "백성이 피를 보지 않고 평온히 살 수만 있다면 기꺼이 손을 잡겠소." },
    },
  },
  [pair_key("손건", "유종")] = {
    title = "차분한 외교관과 망설이는 형주 후계자 사이에 흐른 조언",
    lines = {
      { speaker = "손건", text = "어려운 결정일수록 서두르지 말고 주변의 믿을 만한 목소리를 들어 보시오." },
      { speaker = "유종", text = "성안의 수많은 가족이 무사할 길만 찾을 수 있다면 무엇이든 듣겠소." },
    },
  },
  [pair_key("손건", "유표")] = {
    title = "단정한 사신과 형주의 학자 군주가 나눈 문물과 신의의 교류",
    lines = {
      { speaker = "손건", text = "형주의 맑은 학풍과 넉넉한 창고가 이웃 진영에게도 큰 본보기가 됩니다." },
      { speaker = "유표", text = "어지러운 때일수록 예절과 약속을 잃지 않는 사신의 발걸음이 반갑구려." },
    },
  },
  [pair_key("손건", "육항")] = {
    title = "온화한 촉의 원로 사신과 절도 있는 오의 명장이 맺은 신뢰",
    lines = {
      { speaker = "손건", text = "칼을 맞대지 않고도 평온을 지켜 내는 장군의 도량이 참으로 귀하십니다." },
      { speaker = "육항", text = "어르신께서 닦아 오신 신의의 길 덕분에 국경이 한결 조용하군요." },
    },
  },
  [pair_key("손책", "유기")] = {
    title = "강동의 소패왕이 부드러운 형주 공자에게 건넨 호탕한 격려",
    lines = {
      { speaker = "손책", text = "눈치 보며 움츠러들지 마시오! 제 몫을 지키겠다는 마음부터 세우면 되오." },
      { speaker = "유기", text = "시원한 말씀을 들으니 답답했던 가슴이 조금은 트이는 듯하군요." },
    },
  },
  [pair_key("손책", "유언")] = {
    title = "질풍 같은 젊은 영웅과 익주 분지의 노련 주인이 나눈 기세의 차",
    lines = {
      { speaker = "손책", text = "높은 산으로 문을 걸어 잠근다고 해서 천하의 대세를 영원히 피할 순 없소!" },
      { speaker = "유언", text = "허나 바람이 지나가길 기다리는 것도 땅을 지키는 하나의 지혜라네." },
    },
  },
  [pair_key("손책", "유장")] = {
    title = "불같은 소패왕과 온후한 성도 목이 마주한 기백의 대비",
    lines = {
      { speaker = "손책", text = "칼을 뽑을 때는 단숨에 승부를 내야 아군의 피도 줄어드는 법이오." },
      { speaker = "유장", text = "그 용맹이 헛되지 않도록 백성의 논밭과 창고만큼은 꼭 지켜 주시구려." },
    },
  },
  [pair_key("손책", "유종")] = {
    title = "거침없는 강동 영웅과 조심스러운 형주 공자의 짧은 조우",
    lines = {
      { speaker = "손책", text = "두려움에 먼저 고개를 숙이면 누구도 그대를 우러러보지 않는 법이지." },
      { speaker = "유종", text = "거친 바람을 맞을 자신이 없을 때는 고요히 몸을 낮추는 것도 방법 아니겠소." },
    },
  },
  [pair_key("손책", "유표")] = {
    title = "강동과 형주를 사이에 둔 두 주군의 팽팽한 기세와 자존심",
    lines = {
      { speaker = "손책", text = "장강의 물결이 흐르는 이상 강동의 기세는 결코 멈추지 않을 것이오." },
      { speaker = "유표", text = "허나 형주의 깊은 울타리도 젊은 호기가 단숨에 넘을 곳은 아니라네." },
    },
  },
  [pair_key("전위", "정욱")] = {
    title = "무쇠 같은 호위 대장과 냉철한 모사가 나눈 막사의 경계선",
    lines = {
      { speaker = "전위", text = "누가 무슨 계책을 꾸미든 내 두 철극 앞을 지나는 놈은 못 살아남소." },
      { speaker = "정욱", text = "그대의 든든한 어깨가 문턱을 막아 주니 안쪽 작전도 한결 수월하오." },
    },
  },
  [pair_key("전위", "조비")] = {
    title = "말없는 친위 대장에게 건넨 후계자의 묵직한 신임과 당부",
    lines = {
      { speaker = "조비", text = "위급한 밤마다 한 걸음도 물러서지 않던 그 충정을 결코 잊지 않소." },
      { speaker = "전위", text = "그저 맡겨진 자리를 지키며 제 할 일을 묵묵히 해낼 뿐입니다." },
    },
  },
  [pair_key("전위", "주창")] = {
    title = "위와 촉을 대표하는 두 우직한 호위장이 나눈 무인의 의리",
    lines = {
      { speaker = "전위", text = "화려한 말재주 따위 없어도 주군 곁을 지키는 힘만큼은 누구에도 안 지오." },
      { speaker = "주창", text = "내 깃발과 그대의 철극이 마주 서면 꽤나 볼만한 풍경이 되겠구려!" },
    },
  },
  [pair_key("전위", "진군")] = {
    title = "무골의 친위 대장과 단정한 법도 수호자가 나눈 기강의 무게",
    lines = {
      { speaker = "진군", text = "장군께서 막사 질서를 엄정히 잡아 주시니 조정의 법령도 잘 섭니다." },
      { speaker = "전위", text = "안팎이 모두 단정해야 헛된 소동도 끼어들 틈이 없는 법이지요." },
    },
  },
  [pair_key("전위", "하후연")] = {
    title = "바위 같은 수비와 질풍 같은 급습의 두 명장이 맞춘 호흡",
    lines = {
      { speaker = "하후연", text = "앞쪽은 내가 번개처럼 뚫을 테니 본진 문턱은 그대가 든든히 지켜 주오!" },
      { speaker = "전위", text = "걱정 마시오! 돌아올 때까지 털끝 하나 다치지 않게 막아 두겠소." },
    },
  },
  [pair_key("정욱", "하후패")] = {
    title = "냉혹한 전략가와 젊은 변경 무장이 주고받은 산악 방비의 눈",
    lines = {
      { speaker = "정욱", text = "지형을 읽지 못한 돌격은 결국 적에게 좋은 먹잇감이 될 뿐입니다." },
      { speaker = "하후패", text = "명심하겠습니다. 앞을 살피고 보급로까지 짚어 두고 움직이겠소." },
    },
  },
  [pair_key("정욱", "한당")] = {
    title = "치밀한 모사와 삼대를 섬긴 강동 노장이 나눈 냉정한 평가",
    lines = {
      { speaker = "정욱", text = "노장께서 묵묵히 지켜 온 물목은 어떤 계책으로도 쉽게 열리지 않는군." },
      { speaker = "한당", text = "세월을 버텨 온 경험이야말로 가장 단단한 방패가 되는 법이지요." },
    },
  },
  [pair_key("정욱", "한복")] = {
    title = "결단력 있는 책사가 주저하는 기주 목에게 던진 서늘한 충고",
    lines = {
      { speaker = "정욱", text = "결정을 미루는 동안 가장 먼저 흔들리는 것은 성안의 민심입니다." },
      { speaker = "한복", text = "무거운 자리를 지킨다는 일이 이토록 버거울 줄은 몰랐구려." },
    },
  },
  [pair_key("정욱", "화타")] = {
    title = "차가운 현실주의자와 인자한 명의가 마주 선 진영의 천막",
    lines = {
      { speaker = "정욱", text = "승부를 가르는 칼날에도 때로는 냉혹한 결단이 필요한 법이지요." },
      { speaker = "화타", text = "허나 칼을 거둔 뒤에 남은 상처를 돌보는 손길도 잊어선 안 됩니다." },
    },
  },
  [pair_key("정욱", "화흠")] = {
    title = "냉철한 두 실무가가 정갈한 장부 앞에서 맞춘 질서의 기준",
    lines = {
      { speaker = "정욱", text = "법도가 분명해야 위기 앞에서도 헛된 원망이 번지지 않습니다." },
      { speaker = "화흠", text = "한 치의 치우침 없는 기준이 결국 가장 큰 신뢰를 세우는 법이지요." },
    },
  },
  [pair_key("감택", "괴량")] = {
    title = "역법에 밝은 강동의 학자와 형주의 온화한 책사가 나눈 치국의 도리",
    lines = {
      { speaker = "감택", text = "절기를 바르게 알려 두면 백성들도 헛된 흉년의 근심을 덜어 낼 수 있습니다." },
      { speaker = "괴량", text = "그렇게 세심한 배려가 쌓여 갈수록 고을의 평온도 단단해지는 법이지요." },
    },
  },
  [pair_key("감택", "만총")] = {
    title = "정밀한 천문 계산과 견고한 성곽 설계가 어우러진 막사 안",
    lines = {
      { speaker = "감택", text = "장마철 수위 변화를 미리 적어 두었으니 돌벽의 배수로 위치도 잡기 쉬울 겁니다." },
      { speaker = "만총", text = "학자의 정밀한 숫자가 수비의 빈틈을 가장 확실하게 메워 주는군요." },
    },
  },
  [pair_key("감택", "방덕")] = {
    title = "차분한 학자와 불굴의 백마 무장이 주고받은 출진 전날의 문답",
    lines = {
      { speaker = "감택", text = "거센 바람이 잦아드는 새벽을 고르면 기병들의 행군이 한결 수월할 겁니다." },
      { speaker = "방덕", text = "하늘의 때를 알려 주시니 앞장서서 돌파할 힘이 절로 나는구려." },
    },
  },
  [pair_key("감택", "방통")] = {
    title = "꼼꼼한 실측과 번뜩이는 기책이 맞물려 빛난 두 모사의 담소",
    lines = {
      { speaker = "감택", text = "아무리 기발한 계책이라도 물때와 바람 방향을 놓치면 반쪽짜리가 됩니다." },
      { speaker = "방통", text = "허허, 선생이 짚어 주신 수위표 덕분에 오늘 밤 계책이 딱 맞아떨어지겠군." },
    },
  },
  [pair_key("감택", "법정")] = {
    title = "고요한 기록관과 예리한 전략가가 맞춘 전황의 시간표",
    lines = {
      { speaker = "감택", text = "날씨와 절기의 변수를 미리 계산해 두면 헛된 지체를 막을 수 있습니다." },
      { speaker = "법정", text = "분명한 시각을 알 수 있으니 결단의 칼끝도 훨씬 매섭게 쓸 수 있겠소." },
    },
  },
  [pair_key("괴량", "만총")] = {
    title = "형주의 온화한 안민과 위의 엄정한 법치가 나눈 질서의 저울",
    lines = {
      { speaker = "괴량", text = "백성의 마음이 편안할 때 성벽을 지키는 힘도 배로 단단해집니다." },
      { speaker = "만총", text = "허나 법령이 흐릿하면 그 평온도 오래 지켜 내기 어려운 법이지요." },
    },
  },
  [pair_key("괴량", "방덕")] = {
    title = "부드러운 책사와 강직한 백마 장수가 나눈 의리의 무게",
    lines = {
      { speaker = "괴량", text = "끝까지 신의를 지키려는 장군의 절개에 많은 장병들이 감화되고 있습니다." },
      { speaker = "방덕", text = "따뜻한 격려에 감사드리오. 맡겨진 전선을 끝까지 책임지겠소." },
    },
  },
  [pair_key("괴량", "방통")] = {
    title = "안정을 중시하는 형주 원로와 틀을 깨는 봉추가 나눈 토론",
    lines = {
      { speaker = "괴량", text = "파격적인 수 한 번으로 적을 놀라게 해도 민심을 잃으면 오래가지 못하오." },
      { speaker = "방통", text = "그렇기에 어르신께서 뒤쪽의 평온을 붙들어 주시는 것이 큰 힘이 되지요." },
    },
  },
  [pair_key("괴량", "법정")] = {
    title = "포용의 안목과 선명한 상벌의 눈이 마주 앉은 객관의 저녁",
    lines = {
      { speaker = "괴량", text = "너그러움이 있어야 원한을 풀고 흩어진 마음을 하나로 묶을 수 있습니다." },
      { speaker = "법정", text = "허나 잘잘못의 선이 뚜렷할 때 그 너그러움도 진짜 힘을 얻는 법이지요." },
    },
  },
  [pair_key("괴량", "사섭")] = {
    title = "형주와 남방의 두 온화한 원로가 나눈 평온한 교역의 약속",
    lines = {
      { speaker = "괴량", text = "백성들이 안심하고 오갈 수 있는 물길을 지켜 주시는 노고가 실로 큽니다." },
      { speaker = "사섭", text = "서로 돕고 나누는 교역이 어지러운 세월을 건너는 가장 큰 다리이지요." },
    },
  },
  [pair_key("여포", "왕랑")] = {
    title = "천하무쌍 무장의 위세와 유학자 태수의 장중한 예법이 만난 자리",
    lines = {
      { speaker = "여포", text = "칼을 뽑아 끝낼 일을 왜 긴 문장으로 질질 끌고 있단 말이오." },
      { speaker = "왕랑", text = "힘으로 누른 땅은 금세 흔들리나 예의로 얻은 민심은 오래 남는 법이지요." },
    },
  },
  [pair_key("여포", "정보")] = {
    title = "압도적 개인 무력과 노련한 강동 원로의 방비가 맞선 긴장",
    lines = {
      { speaker = "여포", text = "노장께서 아무리 성벽을 두껍게 쌓아도 내 방천화극 앞에서는 소용없소!" },
      { speaker = "정보", text = "전장의 승부는 한 사람의 칼이 아니라 천 명의 발걸음이 가르는 법이라네." },
    },
  },
  [pair_key("여포", "조창")] = {
    title = "두 기병 맹장이 연병장 너머로 주고받은 뜨거운 무인의 기백",
    lines = {
      { speaker = "여포", text = "말 위에서 활과 창을 함께 다룬다니 제법 볼만한 젊은이군." },
      { speaker = "조창", text = "명성만 듣던 천하무쌍과 한 번 나란히 달려 보고 싶었소!" },
    },
  },
  [pair_key("여포", "조홍")] = {
    title = "불같은 기세의 두 선봉 무장이 마주 선 군영의 문턱",
    lines = {
      { speaker = "여포", text = "누구든 앞줄을 가로막는 자는 말굽 아래서 후회하게 될 것이오!" },
      { speaker = "조홍", text = "허허, 말재주만큼이나 창끝이 매서운지 다음 싸움에서 확인해 보십시다." },
    },
  },
  [pair_key("여포", "종요")] = {
    title = "거침없는 무장의 호령과 차분한 명필 원로의 정갈한 시선",
    lines = {
      { speaker = "여포", text = "종이 위에서 붓만 놀리는 선비가 전장의 바람을 어찌 알겠소." },
      { speaker = "종요", text = "바른 글 한 줄이 수만 병사의 길을 잡아 준다는 사실을 잊지 마시오." },
    },
  },
  [pair_key("왕랑", "종회")] = {
    title = "고전 예법의 노신하와 총명한 청년 책략가가 겨룬 언변의 날",
    lines = {
      { speaker = "왕랑", text = "재주가 높을수록 겸손이라는 울타리를 먼저 세워 두셔야 하오." },
      { speaker = "종회", text = "낡은 울타리 안에 갇혀 있으면 눈앞의 큰 기회마저 놓치고 만답니다." },
    },
  },
  [pair_key("왕랑", "주창")] = {
    title = "장중한 경학의 원로와 우직한 대도 무장이 나눈 소박한 충의",
    lines = {
      { speaker = "왕랑", text = "화려한 글을 읽지 못해도 그대의 한결같은 마음은 경전과 다르지 않소." },
      { speaker = "주창", text = "좋은 말씀 감사합니다! 오늘도 이 깃발만 보고 꼿꼿이 서 있겠소!" },
    },
  },
  [pair_key("왕랑", "주태")] = {
    title = "학식 깊은 원로 태수가 묵묵한 수비장의 상처에 바친 경의",
    lines = {
      { speaker = "왕랑", text = "몸에 남은 흉터 하나마다 백성을 지켜 낸 공적이 서려 있구려." },
      { speaker = "주태", text = "그저 맡겨진 강변을 끝까지 지켜 냈을 뿐입니다." },
    },
  },
  [pair_key("왕랑", "진궁")] = {
    title = "원칙을 중히 여기는 두 강직한 인물이 나눈 난세의 도리",
    lines = {
      { speaker = "왕랑", text = "어지러운 때에 뜻을 굽히지 않으려는 고집이 참으로 귀하구려." },
      { speaker = "진궁", text = "명분이 사라진 자리에 남은 권세는 결국 허상에 지나지 않기 때문입니다." },
    },
  },
  [pair_key("왕랑", "채모")] = {
    title = "지방 행정의 원로와 형주 수군 수장이 맞춘 나루터의 규범",
    lines = {
      { speaker = "왕랑", text = "물길을 지키는 수병들의 기강이 바르게 서야 포구 상인들도 안심하오." },
      { speaker = "채모", text = "법도와 수군 규율을 함께 세워 형주의 평온을 단단히 지켜 두겠습니다." },
    },
  },
  [pair_key("맹획", "악진")] = {
    title = "남중의 자유로운 수령과 묵묵한 선봉 돌격장이 맞선 연병장",
    lines = {
      { speaker = "맹획", text = "덩치는 작아 보여도 성벽을 제일 먼저 오르는 눈빛이 제법 매섭구려!" },
      { speaker = "악진", text = "험한 산길이라도 맡겨진 명령이라면 가장 먼저 발을 디딜 뿐이오." },
    },
  },
  [pair_key("맹획", "여몽")] = {
    title = "호탕한 산야의 대추장과 병서를 닦은 강동 도독의 만남",
    lines = {
      { speaker = "맹획", text = "물 위에서 싸우는 이들이라 해도 우리 골짜기 안개는 쉽지 않을 것이오." },
      { speaker = "여몽", text = "지형을 읽는 배움만 게을리하지 않는다면 어떤 안개도 길이 보이기 마련이지요." },
    },
  },
  [pair_key("맹획", "왕평")] = {
    title = "남중 대왕과 침착한 협곡 수비장이 나눈 험지 방비의 공감",
    lines = {
      { speaker = "맹획", text = "큰 소리 없이 바위 능선을 막아 내다니 보통 단단한 장수가 아니구려." },
      { speaker = "왕평", text = "산악의 숨결을 아는 이라면 서로의 수비가 왜 무서운지 잘 알 것이오." },
    },
  },
  [pair_key("맹획", "요화")] = {
    title = "거침없는 남방 수령과 끈질긴 노병 파수장이 주고받은 격려",
    lines = {
      { speaker = "맹획", text = "세월이 흘러도 제 자리를 떠나지 않는 끈기가 참으로 듬직하오." },
      { speaker = "요화", text = "누구든 자기 땅의 평온을 지키는 마음은 한결같지 않겠습니까." },
    },
  },
  [pair_key("맹획", "우금")] = {
    title = "야성의 자유로운 기백과 서릿발 같은 군율이 마주 선 초소",
    lines = {
      { speaker = "맹획", text = "줄을 자로 잰 듯 서서 싸우니 숨 막히지 않소이까!" },
      { speaker = "우금", text = "그 단정한 줄이 비바람과 기습 속에서도 병사들의 목숨을 지켜 주는 법이오." },
    },
  },
  [pair_key("문추", "미축")] = {
    title = "거침없는 하북 선봉과 신의로운 거상 출신 참모가 맞춘 보급",
    lines = {
      { speaker = "문추", text = "전장의 속도가 빨라질수록 건초와 말발굽이 제때 와야 하오!" },
      { speaker = "미축", text = "행군로마다 예비 수레를 나누어 두었으니 안심하고 앞장서십시오." },
    },
  },
  [pair_key("문추", "비의")] = {
    title = "불같은 기병 장수의 호통을 웃음으로 풀어낸 재상의 여유",
    lines = {
      { speaker = "문추", text = "회의실에 앉아 웃고 있을 때가 아니오. 지금 당장 출진해야 하오!" },
      { speaker = "비의", text = "허허, 숨을 한 번 고르고 떠나시면 승률도 한층 넉넉해질 것입니다." },
    },
  },
  [pair_key("문추", "악진")] = {
    title = "말 위의 돌격과 성벽 위의 선봉이 겨룬 무인의 자존심",
    lines = {
      { speaker = "문추", text = "평원이라면 내 기병이 누구보다 먼저 적진의 중심을 꿰뚫을 것이오!" },
      { speaker = "악진", text = "성문이 닫혀 있더라도 가장 먼저 사다리를 밟는 이는 제가 될 것입니다." },
    },
  },
  [pair_key("문추", "여몽")] = {
    title = "하북의 강렬한 돌격과 강동의 치밀한 계책이 맞부딪친 논지",
    lines = {
      { speaker = "문추", text = "계책만 굴리다 보면 결국 칼날이 부딪칠 때 주저하게 되는 법이지!" },
      { speaker = "여몽", text = "준비를 마친 뒤에 뽑은 칼이야말로 가장 빠르고 정확하게 적을 베는 법이오." },
    },
  },
  [pair_key("문추", "왕평")] = {
    title = "질풍 같은 기병 돌진과 철벽 같은 협곡 방진이 마주한 전선",
    lines = {
      { speaker = "문추", text = "방패 몇 개 세워 둔다고 내 기병의 기세를 막아 낼 수 있겠소!" },
      { speaker = "왕평", text = "좁은 길목에서는 열 걸음만 버텨도 대군의 흐름이 꺾이는 법이지요." },
    },
  },
  [pair_key("반장", "유언")] = {
    title = "강변의 빈틈없는 차단망과 익주 관문의 노련한 수비가 나눈 공명",
    lines = {
      { speaker = "반장", text = "나루터의 샛길 하나만 막아 두어도 적의 숨통은 금세 좁아지게 됩니다." },
      { speaker = "유언", text = "산맥의 관문도 마찬가지라네. 작은 구멍을 먼저 메우는 자가 오래 버티지." },
    },
  },
  [pair_key("반장", "육항")] = {
    title = "강동의 거친 수비장과 절도 있는 도독이 맞춘 국경 경계의 결",
    lines = {
      { speaker = "반장", text = "도망치는 적의 발길을 끊으려면 갈대숲마다 매복을 깔아 두어야 하오." },
      { speaker = "육항", text = "그 치밀함에 질서 있는 교대까지 더하면 강동 국경은 철벽과 다름없겠군요." },
    },
  },
  [pair_key("반장", "이각")] = {
    title = "촘촘한 강안 파수장과 거친 서량 무장이 주고받은 날 선 시선",
    lines = {
      { speaker = "반장", text = "말을 타고 날뛴다고 해서 강변의 말뚝을 단숨에 뽑을 순 없는 법이오." },
      { speaker = "이각", text = "숨어 앉아 화살이나 쏘는 놈들이 평원의 기세를 어찌 알겠느냐." },
    },
  },
  [pair_key("반장", "장수")] = {
    title = "매복에 능한 강변 무장과 야간 기습의 명장이 마주한 눈빛",
    lines = {
      { speaker = "반장", text = "밤길을 걷는 척후병의 발소리는 갈대바람 속에서도 또렷하게 들리더군." },
      { speaker = "장수", text = "만만한 수비장이 아니구려. 오늘 밤은 발걸음을 한층 더 조심해야겠군." },
    },
  },
  [pair_key("반장", "장제")] = {
    title = "강동의 엄격한 차단장과 노련한 서량 수비장이 나눈 현실의 저울",
    lines = {
      { speaker = "반장", text = "보급선이 뚫리는 순간 성벽 안의 군량은 절반 값어치도 못 하게 됩니다." },
      { speaker = "장제", text = "그래서 나도 무리한 출진보다 창고의 자물쇠부터 먼저 확인하고 있소." },
    },
  },
  [pair_key("유언", "장수")] = {
    title = "익주 분지의 노련한 주인과 완성의 기습 무장이 나눈 관문의 문답",
    lines = {
      { speaker = "유언", text = "험한 고개를 넘는 적은 언제나 피곤한 발걸음으로 성문 앞에 도착하오." },
      { speaker = "장수", text = "그 피곤한 틈을 밤중에 한 번만 찔러 주면 대군도 순식간에 흔들리지요." },
    },
  },
  [pair_key("유언", "장제")] = {
    title = "평온을 지키려는 두 노련한 지방 수령이 주고받은 곡창의 걱정",
    lines = {
      { speaker = "유언", text = "사방이 들끓을수록 안쪽 창고의 곡식을 아껴 두는 것이 가장 큰 지혜라네." },
      { speaker = "장제", text = "무리하게 세력을 넓히려다 병사들의 밥줄부터 잃는 법을 너무 많이 보았소." },
    },
  },
  [pair_key("유언", "장포")] = {
    title = "산맥의 주인이 젊은 선봉 무장에게 전한 험지 행군의 충고",
    lines = {
      { speaker = "유언", text = "기운이 넘친다고 가파른 비탈길을 단숨에 달리면 말과 사람이 먼저 지치오." },
      { speaker = "장포", text = "명심하겠소! 숨을 고르고 대열을 추스르는 법도 함께 익혀 두겠소." },
    },
  },
  [pair_key("유언", "전풍")] = {
    title = "익주의 자치 수령과 굽히지 않는 간언가가 나눈 기강의 무게",
    lines = {
      { speaker = "유언", text = "험준한 지세만 믿고 내치를 게을리하면 결국 안쪽에서 먼저 금이 가오." },
      { speaker = "전풍", text = "어르신 말씀처럼 창고와 법도를 단정히 지켜야 외적도 넘보지 못합니다." },
    },
  },
  [pair_key("유언", "조비")] = {
    title = "서쪽 산맥의 원로와 위의 젊은 군주가 주고받은 대세와 자치",
    lines = {
      { speaker = "유언", text = "천하를 묶으려는 뜻이 크더라도 먼 고을의 풍속을 무시해선 안 되오." },
      { speaker = "조비", text = "고운 통찰이구려. 각 지역의 질서를 살피며 차분히 기강을 세워 나가겠소." },
    },
  },
  [pair_key("채옹", "초선")] = {
    title = "한실의 대학자와 난세를 건너온 이가 나눈 맑은 품격과 위로",
    lines = {
      { speaker = "채옹", text = "거친 바람 속에서도 잃지 않은 그 담담한 기품이 참으로 귀하구려." },
      { speaker = "초선", text = "어르신께서 지켜 오신 예악의 소리가 있어 마음이 흔들리지 않았답니다." },
    },
  },
  [pair_key("채옹", "축융")] = {
    title = "서고의 노학자와 남중 여장수가 마주 앉아 나눈 서로 다른 세계",
    lines = {
      { speaker = "채옹", text = "말과 풍속이 달라도 사람을 아끼는 마음의 뿌리는 모두 닮아 있구려." },
      { speaker = "축융", text = "어르신의 차분한 눈빛을 보니 서책 속의 세상도 궁금해지는군요!" },
    },
  },
  [pair_key("채옹", "한당")] = {
    title = "기록을 지켜 온 대학자와 삼대를 섬긴 노장의 조용한 존경",
    lines = {
      { speaker = "채옹", text = "장군께서 지켜 오신 강변의 세월을 글로 남겨 훗날에 전하고 싶소." },
      { speaker = "한당", text = "묵묵히 제 자리를 지켰을 뿐인데 그렇게 보아 주시니 고맙습니다." },
    },
  },
  [pair_key("채옹", "한복")] = {
    title = "강직한 노선비와 조심스러운 기주 목이 나눈 곡창과 학풍의 걱정",
    lines = {
      { speaker = "채옹", text = "흉년에도 서당의 불빛만은 꺼뜨리지 말아야 고을의 마음이 모입니다." },
      { speaker = "한복", text = "어르신 말씀대로 창고의 몫을 조금 덜어 학도들을 도와 두겠소." },
    },
  },
  [pair_key("채옹", "한수")] = {
    title = "학식 깊은 원로와 서량 변경 수령이 나눈 평안과 실리의 대화",
    lines = {
      { speaker = "채옹", text = "먼 변방의 교역길에 예법의 약속을 세워 두면 다툼도 줄어드는 법이오." },
      { speaker = "한수", text = "옳은 말씀이지. 서로 믿을 수 있는 규범이 있어야 장사도 오래가는 법이오." },
    },
  },
  [pair_key("초선", "태사자")] = {
    title = "고요한 달빛 아래서 의리의 명장과 나눈 변함없는 맹세의 무게",
    lines = {
      { speaker = "초선", text = "세상이 뒤바뀌어도 지킨 약속만큼은 오래도록 빛나는 법이군요." },
      { speaker = "태사자", text = "사나이의 맹세는 바람이 거셀수록 더욱 또렷해지는 법입니다." },
    },
  },
  [pair_key("초선", "하후연")] = {
    title = "폭풍 같은 기동 장수에게 건넨 잠시의 휴식과 고요한 안부",
    lines = {
      { speaker = "초선", text = "오백 리를 달려오셨으니 따뜻한 차로 거친 숨부터 고르십시오." },
      { speaker = "하후연", text = "고맙소. 안쪽을 평온히 지켜 주는 이가 있어 출진이 한결 가볍군." },
    },
  },
  [pair_key("초선", "하후패")] = {
    title = "산맥을 넘어온 젊은 장수에게 건네진 온화한 환영의 인사",
    lines = {
      { speaker = "초선", text = "먼 길을 건너오시느라 마음의 짐도 적지 않으셨겠군요." },
      { speaker = "하후패", text = "따뜻한 안부 덕분에 낯선 성안이 조금은 편안하게 다가옵니다." },
    },
  },
  [pair_key("초선", "화흠")] = {
    title = "맑은 법도를 세우는 원로와 안민의 손길이 나눈 성안의 질서",
    lines = {
      { speaker = "화흠", text = "관아의 판결이 공정하고 맑아야 성안 백성의 시름도 잦아듭니다." },
      { speaker = "초선", text = "그 단정한 질서 속에 작은 온기까지 더해진다면 더 바랄 것이 없겠지요." },
    },
  },
  [pair_key("초선", "황보숭")] = {
    title = "한실의 묵직한 원로와 난세를 건너온 이가 나눈 세월의 위로",
    lines = {
      { speaker = "황보숭", text = "긴 전란 끝에 지친 이들을 어루만지는 그 손길이 참으로 귀하구려." },
      { speaker = "초선", text = "어르신께서 지켜 오신 절도가 있었기에 우리도 버틸 수 있었습니다." },
    },
  },
  [pair_key("곽사", "동윤")] = {
    title = "거친 서량의 무장과 궁정의 청렴한 시중이 맞선 출납의 기준",
    lines = {
      { speaker = "곽사", text = "전선에서 땀 흘린 놈들에게 쓸 돈을 종이 한 장으로 막는 게 말이 되오." },
      { speaker = "동윤", text = "쓰임이 분명한 군수비는 아끼지 않되, 출처가 흐린 지출만큼은 용납 못 하오." },
    },
  },
  [pair_key("곽사", "등애")] = {
    title = "사막을 달리던 호장과 황무지를 개간하는 둔전가의 엇갈린 눈",
    lines = {
      { speaker = "곽사", text = "땅이나 파고 앉아 있는 동안 세상의 판도는 이미 칼날로 정해지고 만다." },
      { speaker = "등애", text = "그 칼을 휘두르는 병사들의 밥그릇을 먼저 채워 두는 것이 진짜 승부수지." },
    },
  },
  [pair_key("곽사", "마등")] = {
    title = "서량의 두 거친 사내가 마주 앉아 나눈 옛 초원의 바람",
    lines = {
      { speaker = "곽사", text = "함께 모래바람을 마시던 시절에 비하면 요즘은 다들 너무 얌전해졌군." },
      { speaker = "마등", text = "거친 기백은 간직하되 이제는 백성의 터전을 지키는 데 쓸 때라네." },
    },
  },
  [pair_key("곽사", "미축")] = {
    title = "난폭한 장수와 신의로운 거상 출신 참모의 조용한 흥정",
    lines = {
      { speaker = "곽사", text = "수레에 실린 곡식을 언제까지 묶어 둘 참인가. 당장 막사로 보내시오." },
      { speaker = "미축", text = "정해진 수량대로 서명만 해 두시면 해 지기 전에 반듯하게 실어 보내겠습니다." },
    },
  },
  [pair_key("곽사", "비의")] = {
    title = "험한 성미의 서량 무장을 웃음으로 누그러뜨린 재상의 여유",
    lines = {
      { speaker = "곽사", text = "웃기만 하는 선비 앞에서 오래 서 있으니 도리어 맥이 다 빠지는군." },
      { speaker = "비의", text = "허허, 성을 내기 전에 따뜻한 차 한 잔 들고 천천히 의논해 보십시다." },
    },
  },
  [pair_key("곽회", "동윤")] = {
    title = "옹주의 묵직한 변경 장수와 청렴한 내치 감찰관이 나눈 신뢰",
    lines = {
      { speaker = "곽회", text = "변방 초소에 보내는 물자가 한 치 오차도 없이 닿아 참으로 고맙습니다." },
      { speaker = "동윤", text = "국경을 지키는 수고가 헛되지 않도록 조정에서도 씀씀이를 바르게 챙기겠소." },
    },
  },
  [pair_key("곽회", "동탁")] = {
    title = "절도 있는 국경 방비장과 서량의 거친 권세가가 맞선 공기",
    lines = {
      { speaker = "곽회", text = "백성이 떠나 버린 땅에서는 어떤 성벽도 오래 지켜 내지 못하는 법입니다." },
      { speaker = "동탁", text = "얌전한 말로 서량 늑대들을 다룰 수 있다면 한 번 직접 해 보거라." },
    },
  },
  [pair_key("곽회", "마등")] = {
    title = "서쪽 국경을 지키는 두 무장이 나눈 말발굽과 망루의 이치",
    lines = {
      { speaker = "곽회", text = "고갯길의 봉수대를 정비해 두었으니 급한 변고도 한눈에 닿을 겁니다." },
      { speaker = "마등", text = "젊은 장수가 변경의 숨결을 잘 읽으니 이쪽도 마음이 한결 놓이는구려." },
    },
  },
  [pair_key("곽회", "마량")] = {
    title = "국경의 실무 무장과 형주의 신의로운 문사가 나눈 화평의 뜻",
    lines = {
      { speaker = "곽회", text = "변경의 소란이 줄어든 데는 사신께서 닦아 오신 신의의 몫이 큽니다." },
      { speaker = "마량", text = "장군께서 흔들림 없이 자리를 지켜 주시니 저도 떳떳하게 뜻을 전할 수 있지요." },
    },
  },
  [pair_key("곽회", "미축")] = {
    title = "서쪽 변경 수비장과 신의로운 물자 담당이 맞춘 겨울 보급",
    lines = {
      { speaker = "곽회", text = "눈이 깊어지기 전에 초소마다 건초와 마른 곡식을 올려 두어야 합니다." },
      { speaker = "미축", text = "상인들과 수송 수레를 미리 잡아 두었으니 제때 모두 채워 두겠습니다." },
    },
  },
  [pair_key("유장", "유종")] = {
    title = "익주와 형주의 두 온건한 주군이 나눈 평온과 안민의 탄식",
    lines = {
      { speaker = "유장", text = "무리하게 칼을 들지 않고 백성의 논밭을 지키는 일이 그리 어려운 세상이구려." },
      { speaker = "유종", text = "저 역시 성안의 무고한 피바람을 막고 싶었을 뿐인데 마음이 무겁습니다." },
    },
  },
  [pair_key("유장", "이엄")] = {
    title = "성도의 너그러운 목민관과 백제성 수장이 맞춘 수운의 질서",
    lines = {
      { speaker = "유장", text = "동쪽 나루터를 지켜 주니 성도의 창고도 한결 안심하고 문을 열 수 있소." },
      { speaker = "이엄", text = "물길의 규율과 적재 기한만큼은 한 치의 차질 없이 챙겨 두겠습니다." },
    },
  },
  [pair_key("유장", "조식")] = {
    title = "부드러운 익주 목과 감수성 깊은 문인이 나눈 시와 평안의 뜻",
    lines = {
      { speaker = "유장", text = "거친 전쟁 소식 사이에 고운 시구 한 줄을 들으니 마음이 잠시 쉬어 가는구려." },
      { speaker = "조식", text = "고을을 평온히 보듬으시는 그 마음 자체가 아름다운 시와 다르지 않소." },
    },
  },
  [pair_key("유장", "조창")] = {
    title = "온건한 성도 주군과 호탕한 기마 왕자가 마주 선 뜰 안",
    lines = {
      { speaker = "유장", text = "싸움을 즐기지 않는 고을이라 해도 성벽 밖의 경계만큼은 소홀히 할 수 없소." },
      { speaker = "조창", text = "기병의 발굽으로 지켜 낼 울타리라면 언제든 힘차게 달려 보이겠소." },
    },
  },
  [pair_key("유장", "종요")] = {
    title = "성도의 평온한 행정과 위의 단정한 법도가 주고받은 공감",
    lines = {
      { speaker = "유장", text = "어지러운 때일수록 공문을 반듯하게 적어 백성의 오해를 줄여야 하오." },
      { speaker = "종요", text = "정갈한 기록이 곧 조정의 믿음이 된다는 점은 어느 땅에서나 같지요." },
    },
  },
  [pair_key("유종", "조홍")] = {
    title = "조심스러운 형주 후계자와 호탕한 선봉 무장이 나눈 짧은 문답",
    lines = {
      { speaker = "유종", text = "칼을 거두고 성문을 열어 둔 뜻은 오직 백성의 목숨을 아끼려 함이었소." },
      { speaker = "조홍", text = "그 결단으로 헛된 희생을 줄였으니 장병들도 함부로 날뛰지 않을 것이오." },
    },
  },
  [pair_key("유종", "종회")] = {
    title = "온순한 젊은 공자와 야심 찬 청년 책략가가 마주한 대세의 선",
    lines = {
      { speaker = "유종", text = "크게 이기려 애쓰기보다 성안 사람들이 편히 살아남는 길이 먼저 아니겠소." },
      { speaker = "종회", text = "허나 스스로 쥐고 있는 패를 먼저 내려놓으면 남의 뜻에 휘둘리기 쉽습니다." },
    },
  },
  [pair_key("유종", "주창")] = {
    title = "주저하는 공자에게 우직한 호위장이 건넨 묵직한 한마디",
    lines = {
      { speaker = "유종", text = "앞뒤를 살피다 보면 결국 어느 쪽도 고르지 못한 채 날이 저물고 마오." },
      { speaker = "주창", text = "복잡한 생각은 접어 두고 옳다고 믿는 깃발 아래서 버티면 되는 법이오!" },
    },
  },
  [pair_key("유종", "주태")] = {
    title = "형주 공자가 온몸에 상처 입은 강동 수비장에게 전한 경의",
    lines = {
      { speaker = "유종", text = "한 마디 자랑도 없이 저토록 많은 상흔을 견뎌 오셨다니 놀랍구려." },
      { speaker = "주태", text = "그저 맡겨진 자리에서 끝까지 물러서지 않았을 뿐입니다." },
    },
  },
  [pair_key("유종", "진군")] = {
    title = "조심스러운 지방 수령과 반듯한 인사 원로가 나눈 안정의 길",
    lines = {
      { speaker = "유종", text = "고을을 오래 지키려면 어떤 사람들을 가까이 두어야 좋을지 고민이 되오." },
      { speaker = "진군", text = "화려한 말씨보다 평소 행실이 맑고 성실한 이들부터 살펴보셔야 합니다." },
    },
  },
  [pair_key("공융", "곽가")] = {
    title = "북해의 청류 문사와 시대를 꿰뚫는 귀재가 나눈 인심의 깊이",
    lines = {
      { speaker = "공융", text = "재주가 번뜩일수록 예절과 명분의 무게를 함께 품어 주셔야 하오." },
      { speaker = "곽가", text = "어르신의 맑은 뜻은 귀하나, 난세에는 사람의 속마음을 먼저 읽어야 삽니다." },
    },
  },
  [pair_key("공융", "동탁")] = {
    title = "서릿발 같은 선비의 직설과 서량 권세가 사이에 흐른 정적",
    lines = {
      { speaker = "공융", text = "천자를 앞세워 법도를 흔드는 힘은 결국 백성의 원망만 부를 뿐이오." },
      { speaker = "동탁", text = "붓대 하나 들고 큰 소리를 치는 배짱만큼은 썩 볼 만하구나." },
    },
  },
  [pair_key("공융", "마속")] = {
    title = "옛 경학의 원로와 병서에 밝은 젊은 책사가 나눈 학문의 쓰임",
    lines = {
      { speaker = "공융", text = "책 속의 지식이 빛나려면 결국 백성의 굶주린 소리부터 품어야 하오." },
      { speaker = "마속", text = "어르신 말씀을 새겨 두고 전황과 민심을 함께 살피는 눈을 기르겠습니다." },
    },
  },
  [pair_key("공융", "방덕")] = {
    title = "청아한 문사가 백마를 탄 불굴의 무장에게 바친 맑은 경의",
    lines = {
      { speaker = "공융", text = "한 번 세운 절개를 끝까지 지키려는 그 기개가 선비 못지않게 귀하구려." },
      { speaker = "방덕", text = "과분한 말씀이오. 그저 무인의 도리를 묵묵히 행할 뿐입니다." },
    },
  },
  [pair_key("공융", "방통")] = {
    title = "북해의 원로와 파격적인 봉추가 주고받은 정석과 기변의 담론",
    lines = {
      { speaker = "공융", text = "기발한 수로 난국을 풀더라도 고을의 예법만큼은 놓치지 마시오." },
      { speaker = "방통", text = "어르신께서 닦아 두신 맑은 기틀 위에서 제 기책도 빛을 볼 수 있겠지요." },
    },
  },
  [pair_key("곽가", "도겸")] = {
    title = "서늘한 통찰의 귀재와 온후한 서주 목이 나눈 안민의 저울",
    lines = {
      { speaker = "곽가", text = "피란민을 품는 온정은 귀하나 성안의 창고와 치안도 함께 살피셔야 합니다." },
      { speaker = "도겸", text = "좋은 조언이오. 구휼과 질서를 나란히 챙겨 혼란을 줄여 두겠소." },
    },
  },
  [pair_key("곽가", "동탁")] = {
    title = "날카로운 시대의 관찰자와 거친 서량 거두의 스산한 대면",
    lines = {
      { speaker = "곽가", text = "천하의 인심이 돌아선 권세는 아무리 철기가 많아도 오래 버티지 못합니다." },
      { speaker = "동탁", text = "젊은 녀석이 눈빛 하나는 매섭군. 허나 지금은 내 칼끝이 먼저다." },
    },
  },
  [pair_key("곽가", "마량")] = {
    title = "예리한 전략의 귀재와 인후한 형주 문사가 나눈 신의의 힘",
    lines = {
      { speaker = "곽가", text = "계책이 닿지 않는 먼 고을까지 사신께서 신의로 길을 열어 두시는군요." },
      { speaker = "마량", text = "지혜와 믿음이 함께 움직일 때 진정한 평온이 찾아오는 법이지요." },
    },
  },
  [pair_key("곽가", "마속")] = {
    title = "냉철한 기동 책사와 이론에 밝은 젊은 참모가 겨룬 전황의 맥",
    lines = {
      { speaker = "곽가", text = "전장은 책의 문장대로 움직이지 않으니 상대의 조급함부터 먼저 읽어 내시오." },
      { speaker = "마속", text = "선배의 날카로운 시선을 보니 발밑의 변수들을 다시 짚어 보게 되는군요." },
    },
  },
  [pair_key("곽가", "방덕")] = {
    title = "민첩한 두뇌의 책략가와 거침없는 백마 맹장이 맞춘 출진 호흡",
    lines = {
      { speaker = "곽가", text = "내가 열어 둔 틈으로 단숨에 파고들어 적의 중심을 흔들어 주시오." },
      { speaker = "방덕", text = "좋소! 그대가 짚어 준 길이라면 앞뒤 보지 않고 돌파해 보이겠소!" },
    },
  },
  [pair_key("등애", "원술")] = {
    title = "묵묵한 둔전 실무자와 화려한 회남 주군이 견준 국력의 뿌리",
    lines = {
      { speaker = "등애", text = "화려한 궁궐을 짓는 것보다 둑을 쌓고 보리를 심는 일이 훨씬 급합니다." },
      { speaker = "원술", text = "회남의 부유함은 이미 넘쳐나거늘 지나치게 검소한 소리를 하는군." },
    },
  },
  [pair_key("등애", "유선")] = {
    title = "실속을 챙기는 둔전 장수와 온건한 성도 군주가 나눈 수확의 문답",
    lines = {
      { speaker = "등애", text = "험한 산맥이라도 물길을 정비하면 백성이 넉넉히 먹고살 땅이 됩니다." },
      { speaker = "유선", text = "농사를 중히 여기는 장수의 마음을 들으니 고을의 미래가 밝아 보이오." },
    },
  },
  [pair_key("등애", "유표")] = {
    title = "회수의 수로 전문가와 형주의 학자 군주가 나눈 치수의 지혜",
    lines = {
      { speaker = "등애", text = "형주의 넓은 들판에 배수로를 덧대면 장마철 수확도 크게 지켜집니다." },
      { speaker = "유표", text = "실질적인 이치를 짚어 주시니 형주의 백성들에게 큰 도움이 되겠구려." },
    },
  },
  [pair_key("등애", "이각")] = {
    title = "치밀한 보급 개척자와 거친 서량 무장이 마주 선 황무지 길목",
    lines = {
      { speaker = "등애", text = "창고 없는 원정은 결국 사막 바람 속에서 제 발로 무너지는 법입니다." },
      { speaker = "이각", text = "땅이나 파면서 세월을 보내다가는 칼 한 번 못 휘둘러 볼 거다." },
    },
  },
  [pair_key("등애", "이엄")] = {
    title = "육상 둔전과 장강 수운의 두 실무 달인이 맞춘 보급의 흐름",
    lines = {
      { speaker = "등애", text = "밭이랑에서 거둔 곡식을 제때 강변 나루로 실어 내면 흐름이 끊기지 않습니다." },
      { speaker = "이엄", text = "그 물량을 받아 낼 선단과 적재 일정을 반듯하게 맞추어 두겠소." },
    },
  },
  [pair_key("원술", "이각")] = {
    title = "회남의 야심가와 장안의 거친 무장이 나눈 서늘한 권세의 눈빛",
    lines = {
      { speaker = "원술", text = "사방의 창고를 쥔 쪽이 결국 천하의 주인이 되는 법을 모르지는 않겠지." },
      { speaker = "이각", text = "그 창고 문을 지키는 칼날이 누구 손에 있는지도 함께 따져 보시오." },
    },
  },
  [pair_key("원술", "이엄")] = {
    title = "화려한 회남 포구의 주인과 엄정한 수운 수장이 맞선 세율의 기준",
    lines = {
      { speaker = "원술", text = "오가는 배들이 많아질수록 관세를 더 높여도 상인들은 몰려드는 법이오." },
      { speaker = "이엄", text = "과한 부담은 결국 물길의 숨통을 조여 군량 수송까지 늦추고 맙니다." },
    },
  },
  [pair_key("원술", "장각")] = {
    title = "옥좌를 탐하던 거두와 굶주림을 외치던 도사의 날 선 대비",
    lines = {
      { speaker = "원술", text = "거친 농부들을 몰아 세운다고 해서 천하의 질서가 서는 줄 아시오." },
      { speaker = "장각", text = "호화로운 잔치상을 차려 두고 백성의 한숨을 외면한 자가 누구인가." },
    },
  },
  [pair_key("원술", "장소")] = {
    title = "사치스러운 회남 주군과 깐깐한 강동 원로가 맞붙은 예산의 논지",
    lines = {
      { speaker = "원술", text = "큰 위업을 세우려면 그만한 위엄과 잔치 비용을 아끼지 말아야 하오." },
      { speaker = "장소", text = "곳간이 비어 가는데 위엄만 치장하는 일은 백성을 저버리는 짓입니다." },
    },
  },
  [pair_key("원술", "장익")] = {
    title = "호탕한 원정을 꿈꾸는 이와 냉정한 병참 장수가 나눈 현실의 벽",
    lines = {
      { speaker = "원술", text = "창고가 가득 찼는데 무엇을 두려워해 출병을 미루자는 말인가." },
      { speaker = "장익", text = "성안의 곡식과 먼 전선까지 수레로 닿는 곡식은 전혀 다른 숫자입니다." },
    },
  },
  [pair_key("가규", "공손찬")] = {
    title = "운하를 뚫어 길을 잇는 자와 백마 기병의 속도를 믿는 이의 대화",
    lines = {
      { speaker = "가규", text = "말발굽이 빨라도 수로와 보급선이 끊기면 먼 벌판에서 발이 묶입니다." },
      { speaker = "공손찬", text = "북방의 거친 바람 속에서는 기세가 늦어지는 쪽이 먼저 무너진다네." },
    },
  },
  [pair_key("가규", "괴월")] = {
    title = "치밀한 수로 행정을 따지는 이와 형주 세력 균형을 읽는 이의 문답",
    lines = {
      { speaker = "가규", text = "뱃길이 트인 고을은 세곡이 모이고 백성의 시름도 한결 덜어집니다." },
      { speaker = "괴월", text = "그 물길을 누가 쥐고 있는지 살펴야 형주의 평온도 오래가는 법이오." },
    },
  },
  [pair_key("가규", "노식")] = {
    title = "실무의 뼈대를 다지는 후배와 경학의 기강을 지킨 스승의 조우",
    lines = {
      { speaker = "가규", text = "현장의 장부가 어긋나면 조정의 큰 법령도 공허한 글자에 그칩니다." },
      { speaker = "노식", text = "배움이 현실의 백성에게 닿을 때 비로소 선비의 도리가 살아나지." },
    },
  },
  [pair_key("가규", "마등")] = {
    title = "제방과 수로를 정비하는 관리와 서량 초원의 군벌이 나눈 길 이야기",
    lines = {
      { speaker = "가규", text = "수레가 오갈 튼튼한 길과 둑을 세워 두면 변방의 결핍도 줄어듭니다." },
      { speaker = "마등", text = "서량의 사내들은 말등에서 길을 내지만, 그대 말에도 뼈가 있구려." },
    },
  },
  [pair_key("가규", "마량")] = {
    title = "북방 치수의 실무가와 남방 외교의 명사가 나눈 민심의 이치",
    lines = {
      { speaker = "가규", text = "굶주림을 막는 물길 하나가 열 편의 격문보다 백성을 빨리 모읍니다." },
      { speaker = "마량", text = "맞소. 신뢰란 말잔치가 아니라 해마다 쌓인 정직한 약속에서 자라지요." },
    },
  },
  [pair_key("가규", "미축")] = {
    title = "국가의 운하를 맡은 이와 가문의 재력을 내놓은 이의 셈법",
    lines = {
      { speaker = "가규", text = "창고에 곡식을 쌓기 전에 먼저 썩지 않을 통로와 출납을 정해야 하오." },
      { speaker = "미축", text = "큰 뜻을 도우려면 곳간을 여는 결단과 꼼꼼한 정산이 함께 가야 하지요." },
    },
  },
  [pair_key("가규", "방통")] = {
    title = "굳건한 제도와 운하를 중시하는 이와 파격의 책사가 맞댄 지론",
    lines = {
      { speaker = "가규", text = "기이한 꾀도 바탕이 되는 병참과 규율이 흔들리면 하루를 넘기기 어렵소." },
      { speaker = "방통", text = "반대로 규율에만 갇힌 군대는 판이 뒤집히는 순간 손쓸 틈을 놓치오." },
    },
  },
  [pair_key("가규", "법정")] = {
    title = "공정한 법도와 실무를 세우는 이와 대담한 기습을 즐기는 이의 공방",
    lines = {
      { speaker = "가규", text = "한 번의 대승보다 패배해도 무너지지 않을 행정의 기틀이 귀하외다." },
      { speaker = "법정", text = "그 기틀을 세울 시간조차 천하가 기다려 주지 않는 때가 있는 법이오." },
    },
  },
  [pair_key("가규", "사섭")] = {
    title = "중원 치수의 엄정한 관리와 교지 태평의 노재상이 나눈 안민의 길",
    lines = {
      { speaker = "가규", text = "먼 변방일수록 수로와 도로를 정비해 관아의 손길이 닿게 해야 합니다." },
      { speaker = "사섭", text = "남쪽은 험한 산과 긴 강 사이에서 서두르지 않고 평안을 가꾸는 곳이라네." },
    },
  },
  [pair_key("가규", "서성")] = {
    title = "육상의 운하를 여는 이와 강변의 성곽을 지키는 장수의 협력론",
    lines = {
      { speaker = "가규", text = "내륙의 물줄기가 이어지면 강변 수비대에도 끊김 없는 군량이 닿소." },
      { speaker = "서성", text = "그 곡식이 성안으로 무사히 들어오기만 한다면 저 강안은 결코 열리지 않소." },
    },
  },
  [pair_key("동윤", "손견")] = {
    title = "강직한 조정의 간언자와 거침없는 강동의 맹호가 마주한 예법",
    lines = {
      { speaker = "동윤", text = "큰 공을 세운 장수일수록 궁중의 규율과 언행을 더욱 삼가야 합니다." },
      { speaker = "손견", text = "전장에서 피를 닦는 사내에게도 바른 법도가 필요하다는 말은 새겨듣겠소." },
    },
  },
  [pair_key("동윤", "유표")] = {
    title = "맑은 기강을 지키는 사관과 온화한 형주 목이 나눈 통치의 균형",
    lines = {
      { speaker = "동윤", text = "아랫사람을 너그럽게 품는 것과 기강을 놓는 것은 엄연히 다른 일입니다." },
      { speaker = "유표", text = "어지러운 세월에는 때로 부드러운 울타리가 백성을 먼저 지키기도 하네." },
    },
  },
  [pair_key("동윤", "장굉")] = {
    title = "바른 말로 곁을 지키는 촉의 신하와 문장으로 강동을 세운 원로의 대화",
    lines = {
      { speaker = "동윤", text = "주군의 기분을 맞추는 글보다 나라의 내일을 밝히는 글이 귀합니다." },
      { speaker = "장굉", text = "그 곧은 뜻이 오래가야 주위 선비들의 등뼈도 함께 바로 서는 법이지요." },
    },
  },
  [pair_key("동윤", "장수")] = {
    title = "법도의 잣대를 든 간관과 거친 풍파를 건너온 장수의 담담한 조우",
    lines = {
      { speaker = "동윤", text = "지난 허물을 덮기보다 오늘의 행실로 신뢰를 다시 쌓는 편이 옳습니다." },
      { speaker = "장수", text = "그대의 말에 군더더기가 없어 듣기는 써도 마음속 걸림이 없구려." },
    },
  },
  [pair_key("동윤", "장제")] = {
    title = "질서를 앞세우는 젊은 문관과 변방을 떠돌던 무장의 엇갈린 시선",
    lines = {
      { speaker = "동윤", text = "군량이 넉넉하지 못해도 약탈을 용인하면 백성의 마음을 영영 잃습니다." },
      { speaker = "장제", text = "책상 위에서 하는 말과 굶주린 병사 앞에 서는 일은 무게가 다르다오." },
    },
  },
  [pair_key("동윤", "장포")] = {
    title = "차분한 간언의 문관과 불같은 기개의 젊은 장수가 나눈 절제론",
    lines = {
      { speaker = "동윤", text = "용맹함은 귀하나 분노가 앞설 때는 칼날이 스스로를 먼저 베게 됩니다." },
      { speaker = "장포", text = "좋은 충고는 달갑지 않아도 귀를 열어 두어야 오래 싸울 수 있겠지요." },
    },
  },
  [pair_key("동윤", "전풍")] = {
    title = "바른 말을 꺾지 않는 두 직언자가 마주 앉아 나눈 신하의 도리",
    lines = {
      { speaker = "동윤", text = "주군이 듣기 싫어할수록 더 또렷한 목소리로 옳은 길을 알려야 합니다." },
      { speaker = "전풍", text = "몸이 상할지언정 입을 닫고 나라가 기우는 꼴을 볼 수는 없는 노릇이지." },
    },
  },
  [pair_key("동윤", "정보")] = {
    title = "엄격한 원칙을 세운 촉의 간관과 산전수전 겪은 오의 노장의 만남",
    lines = {
      { speaker = "동윤", text = "공이 높은 원로일수록 스스로 규율을 지켜 주어야 후배들이 따릅니다." },
      { speaker = "정보", text = "젊은 나이에 눈빛이 매섭군. 그 곧음만 꺾이지 않으면 크게 쓰이겠소." },
    },
  },
  [pair_key("동윤", "조창")] = {
    title = "문치의 규율을 옹호하는 이와 무용의 기개를 뽐내는 이의 문답",
    lines = {
      { speaker = "동윤", text = "적진을 뚫는 힘도 조정의 질서가 받쳐 주어야 온전한 승리가 됩니다." },
      { speaker = "조창", text = "하하, 나도 북방 바람 속에서 규율 없는 기병이 무너지는 꼴은 수없이 보았소." },
    },
  },
  [pair_key("동윤", "조홍")] = {
    title = "검소와 원칙을 강조하는 이와 재물을 넉넉히 쌓아 둔 장수의 대조",
    lines = {
      { speaker = "동윤", text = "공신의 집안일수록 사치의 작은 틈부터 먼저 막아 두어야 합니다." },
      { speaker = "조홍", text = "듣고 보니 따끔한 소리로군. 곳간 문을 점검하는 셈 치고 새겨듣겠소." },
    },
  },
  [pair_key("하후패", "한복")] = {
    title = "풍파 속에서도 칼을 놓지 않는 장수와 평온을 원한 기주 목의 대화",
    lines = {
      { speaker = "하후패", text = "자리를 양보해 화를 피할 수 있다면 잠시 숨을 고르는 선택도 있겠지요." },
      { speaker = "한복", text = "그대는 험한 길을 걸으면서도 흔들리지 않는 눈빛을 지녔구려." },
    },
  },
  [pair_key("하후패", "화타")] = {
    title = "오랜 행군으로 닳은 무장을 살피는 명의와 노장의 조용한 문답",
    lines = {
      { speaker = "하후패", text = "고갯길을 넘는 동안 어깨가 뻣뻣해졌으나 칼자루를 놓을 수는 없소." },
      { speaker = "화타", text = "몸이 먼저 보내는 신호를 무시하면 가장 큰 싸움에서 발목을 잡히오." },
    },
  },
  [pair_key("하후패", "화흠")] = {
    title = "거친 변방의 무인과 냉정한 조정 원로가 마주한 시세의 눈높이",
    lines = {
      { speaker = "하후패", text = "변방에 서 있으면 도성의 명분보다 당장의 믿음이 먼저 보입니다." },
      { speaker = "화흠", text = "질서가 무너지지 않도록 판을 살피는 일 역시 조정의 묵직한 책무요." },
    },
  },
  [pair_key("하후패", "황보숭")] = {
    title = "고난을 견딘 후배 무장과 조정의 기둥을 지킨 노장의 담담한 회동",
    lines = {
      { speaker = "하후패", text = "대의를 좇아 낯선 땅에 발을 들인 뒤에도 군율만큼은 놓지 않았습니다." },
      { speaker = "황보숭", text = "어떤 거친 물결에도 뿌리가 흔들리지 않는 장수가 끝내 이름을 남기는 법이오." },
    },
  },
  [pair_key("하후패", "공손찬")] = {
    title = "서쪽 산악을 달리는 장수와 북방 벌판을 호령한 백마 장군의 만남",
    lines = {
      { speaker = "하후패", text = "험한 협곡에서는 속도만큼이나 말굽을 멈출 자리를 아는 눈이 귀합니다." },
      { speaker = "공손찬", text = "넓은 들판이든 좁은 고개든 승부는 먼저 기세를 쥔 쪽으로 기울지." },
    },
  },
  [pair_key("하후패", "노숙")] = {
    title = "전선을 넘나든 무장과 천하의 균형을 그리던 대도독의 조우",
    lines = {
      { speaker = "하후패", text = "한 치 앞의 승부도 중요하지만 긴 세월을 내다보는 눈이 더 무섭더군요." },
      { speaker = "노숙", text = "서로의 처지를 헤아려 큰 틀을 잡는 일이 곧 난세를 줄이는 지름길이지요." },
    },
  },
  [pair_key("하후패", "노식")] = {
    title = "칼날의 길을 걷는 장수와 경학의 기둥을 세운 스승의 고요한 담소",
    lines = {
      { speaker = "하후패", text = "세월이 흘러도 곧은 선비의 이름은 전장의 병사들 사이에서도 회자됩니다." },
      { speaker = "노식", text = "부끄럽지 않은 이름 하나 남길 수 있다면 무인이나 문사나 같은 길이라네." },
    },
  },
  [pair_key("하후패", "도겸")] = {
    title = "험난한 전선을 겪은 무장과 서주의 평온을 빌던 태수의 회화",
    lines = {
      { speaker = "하후패", text = "백성이 농기구를 내려놓지 않게 만드는 일이야말로 가장 큰 승리겠지요." },
      { speaker = "도겸", text = "전란의 바람 속에서도 벼가 익을 땅을 지키는 것이 내 유일한 소원이오." },
    },
  },
  [pair_key("하후패", "마속")] = {
    title = "현장의 산악 행군을 겪은 장수와 병법서를 끼고 사는 젊은 참모의 대화",
    lines = {
      { speaker = "하후패", text = "지도 위의 능선과 흙을 직접 밟으며 오르는 능선은 전혀 다른 얼굴을 하오." },
      { speaker = "마속", text = "그 말씀 깊이 새기겠소. 글과 땅이 맞물릴 때 비로소 이기는 수가 서지요." },
    },
  },
  [pair_key("하후패", "만총")] = {
    title = "옛 전우의 기운이 스친 변경 무장과 철벽 법관의 묵직한 인사",
    lines = {
      { speaker = "하후패", text = "성곽을 지키는 그대의 규율이 얼마나 단단한지 누구보다 잘 알고 있소." },
      { speaker = "만총", text = "가는 길이 달라져도 각자의 자리에서 부끄럽지 않은 수비를 이어 갑시다." },
    },
  },
  [pair_key("사마소", "서서")] = {
    title = "치밀한 권모의 후계자와 입을 닫은 현자의 차가운 조우",
    lines = {
      { speaker = "사마소", text = "재능 있는 선비가 침묵만 지키는 것도 조정에겐 적지 않은 손실이지요." },
      { speaker = "서서", text = "할 말이 없을 때는 입을 다무는 것이 오히려 도리에 가깝습니다." },
    },
  },
  [pair_key("사마소", "순유")] = {
    title = "판을 크게 읽는 후대의 권신과 말수를 아낀 선대 참모의 문답",
    lines = {
      { speaker = "사마소", text = "드러나지 않게 적의 숨통을 끊는 그 수법은 배울 점이 많구려." },
      { speaker = "순유", text = "계책은 사사로운 야심이 아니라 나라의 안정을 향해 쓸 때 빛이 납니다." },
    },
  },
  [pair_key("사마소", "악진")] = {
    title = "높은 자리에서 판을 보는 이와 성벽 아래 선봉을 맡던 노장의 대화",
    lines = {
      { speaker = "사마소", text = "선두에서 깃발을 꽂는 용맹이 없으면 어떤 원대한 구상도 헛수고지." },
      { speaker = "악진", text = "장수는 말보다 먼저 사다리 위로 발을 올릴 때 비로소 부하의 신뢰를 얻습니다." },
    },
  },
  [pair_key("사마소", "양수")] = {
    title = "속내를 감추는 권력자와 행간을 꿰뚫어 보는 재사의 팽팽한 눈빛",
    lines = {
      { speaker = "사마소", text = "지나치게 영리한 혀는 때로 주인의 칼보다 먼저 자신을 베기 마련이지." },
      { speaker = "양수", text = "그래서 요즘은 붓을 들기 전에 한 번 더 여백의 무게를 재어 봅니다." },
    },
  },
  [pair_key("사마소", "여몽")] = {
    title = "북방의 권모가와 강동의 지장이 마주 앉아 잰 형세의 저울",
    lines = {
      { speaker = "사마소", text = "힘을 기른 뒤 단숨에 판을 닫는 손길은 강동에서도 드문 솜씨였소." },
      { speaker = "여몽", text = "때를 기다려 배움으로 눈을 넓힌 덕에 물길의 빈틈이 보였을 뿐이지요." },
    },
  },
  [pair_key("사마소", "왕평")] = {
    title = "수 싸움에 능한 지휘관과 험지를 굳게 지키는 원칙 장수의 대조",
    lines = {
      { speaker = "사마소", text = "변화를 읽지 못하고 한자리만 지키면 포위망을 벗어나기 쉽지 않소." },
      { speaker = "왕평", text = "원칙이 흔들리지 않는 대오를 뚫는 일도 결코 만만하지 않을 것입니다." },
    },
  },
  [pair_key("사마소", "요화")] = {
    title = "새 시대를 여는 권신과 끝까지 깃발을 든 촉의 노장이 나눈 담소",
    lines = {
      { speaker = "사마소", text = "그 연세에도 변방을 달리는 집념에는 적장이라도 고개를 끄덕이겠소." },
      { speaker = "요화", text = "칼을 내려놓지 않는 한 지킬 약속도 아직 끝나지 않은 법입니다." },
    },
  },
  [pair_key("사마소", "우금")] = {
    title = "실리를 앞세우는 권세가와 군법의 무게를 짊어진 장수의 조우",
    lines = {
      { speaker = "사마소", text = "엄정한 규율로 다져 놓은 병영은 세월이 흘러도 무너지지 않더군." },
      { speaker = "우금", text = "기강은 누구의 기분도 봐주지 않을 때 비로소 모두를 지키는 법입니다." },
    },
  },
  [pair_key("사마소", "위연")] = {
    title = "치밀하게 기다리는 전략가와 정면 돌파를 부르짖는 맹장의 공방",
    lines = {
      { speaker = "사마소", text = "날카로운 창끝도 뒤에서 받쳐 주는 결속이 없으면 부러지기 십상이지." },
      { speaker = "위연", text = "겁먹고 주저하는 사이 기회는 이미 적의 손으로 넘어가고 맙니다." },
    },
  },
  [pair_key("사마소", "유기")] = {
    title = "거대한 판을 쥔 이와 고요한 강변을 지키던 군주의 담담한 문답",
    lines = {
      { speaker = "사마소", text = "난세의 바람이 거센데 강하의 성곽은 꽤나 조용히 버텨 냈군요." },
      { speaker = "유기", text = "큰 소리를 내기보다 백성이 잠들 수 있는 하루를 지키려 애썼을 뿐입니다." },
    },
  },
  [pair_key("유선", "정욱")] = {
    title = "온화한 수성의 군주와 차가운 결단의 참모가 나눈 조정의 균형",
    lines = {
      { speaker = "유선", text = "신하들이 마음 편히 의논할 수 있는 자리를 지키는 것도 제 몫입니다." },
      { speaker = "정욱", text = "너그러움도 좋지만 위급할 때는 단호히 칼을 뽑을 결심이 있어야 합니다." },
    },
  },
  [pair_key("유선", "조비")] = {
    title = "고요한 성도의 군주와 문치의 기강을 세운 낙양의 황제의 대화",
    lines = {
      { speaker = "유선", text = "백성이 전쟁의 불안을 덜어내고 농사에만 힘쓰길 바랄 뿐입니다." },
      { speaker = "조비", text = "그 평온을 지키기 위해서라도 법령의 틀은 한층 단단해야 하는 법이오." },
    },
  },
  [pair_key("유선", "조식")] = {
    title = "권력의 소란에서 한 발 물러선 두 후계자가 나눈 시와 평온의 이야기",
    lines = {
      { speaker = "유선", text = "큰 이름보다 따뜻한 밥상과 평온한 계절이 오래 남는 법이지요." },
      { speaker = "조식", text = "칼날을 벼리는 궁궐 밖에서 이런 고요한 말을 들으니 마음이 트입니다." },
    },
  },
  [pair_key("유선", "조인")] = {
    title = "너른 촉의 군주와 철벽 방진을 세운 북방 명장이 나눈 수성론",
    lines = {
      { speaker = "유선", text = "성벽을 지키는 장수들의 수고가 얼마나 무거운지 잘 알고 있습니다." },
      { speaker = "조인", text = "임금의 신뢰가 단단할수록 성안의 병사들도 흔들리지 않고 버텨 냅니다." },
    },
  },
  [pair_key("유선", "조홍")] = {
    title = "촉한의 군주와 넉넉한 재력을 쌓아 올린 위나라 원로의 조우",
    lines = {
      { speaker = "유선", text = "곳간이 넉넉해야 흉년에도 백성의 한숨이 깊어지지 않겠지요." },
      { speaker = "조홍", text = "모으는 일만큼이나 위급한 순간 아낌없이 내어놓는 결단이 귀한 법이오." },
    },
  },
  [pair_key("유선", "종회")] = {
    title = "고요한 궁중의 임금과 야심 찬 젊은 지휘관이 마주한 눈빛",
    lines = {
      { speaker = "유선", text = "재능이 빛날수록 주변의 호흡도 함께 살피며 나아가는 편이 좋겠습니다." },
      { speaker = "종회", text = "시대의 흐름은 기다려 주지 않으니 저는 제 몫의 판을 열 뿐입니다." },
    },
  },
  [pair_key("유선", "주창")] = {
    title = "온순한 젊은 군주와 선대의 무기를 기억하는 우직한 장수의 다짐",
    lines = {
      { speaker = "유선", text = "어려운 시절을 함께 지나온 어른께서 곁에 계시니 한결 든든합니다." },
      { speaker = "주창", text = "선주께서 지키신 깃발이니 제 목숨이 다할 때까지 굳게 받들겠습니다." },
    },
  },
  [pair_key("유선", "주태")] = {
    title = "말수 적은 강동의 철벽 호위와 촉의 군주가 나눈 신의의 대화",
    lines = {
      { speaker = "유선", text = "그 많은 상처에도 흔들리지 않는 충심은 어느 보물보다 귀합니다." },
      { speaker = "주태", text = "주군과 백성이 안심하고 눈을 붙일 수 있다면 그것으로 족합니다." },
    },
  },
  [pair_key("유선", "진군")] = {
    title = "어른들의 제도를 존중하는 군주와 법령의 틀을 짠 원로의 문답",
    lines = {
      { speaker = "유선", text = "인재를 공정히 가려 쓰는 법도야말로 나라를 오래 지탱해 주겠지요." },
      { speaker = "진군", text = "한 번 바로 세운 규범을 임금께서 지켜 주실 때 조정의 기강이 섭니다." },
    },
  },
  [pair_key("유선", "진궁")] = {
    title = "유순한 수성의 군주와 날카로운 기습을 꿈꾸던 책사의 엇갈린 시선",
    lines = {
      { speaker = "유선", text = "큰 위험을 감수하기 전에 백성의 안위를 먼저 살피고 싶습니다." },
      { speaker = "진궁", text = "지나치게 조심하다 보면 결국 남이 짜 놓은 판 안에 갇히고 마오." },
    },
  },
  [pair_key("방통", "비의")] = {
    title = "파격의 기책을 즐기는 봉추와 원만한 조율을 택하는 재사의 문답",
    lines = {
      { speaker = "방통", text = "판이 막혔을 때는 과감히 매듭을 잘라 버리는 손길도 필요한 법이오." },
      { speaker = "비의", text = "매듭을 풀고 이어 두는 쪽이 뒷날의 소모는 훨씬 덜어 줍니다." },
    },
  },
  [pair_key("방통", "서성")] = {
    title = "대담한 기습의 참모와 치밀한 위장 방어의 장수가 맞댄 수읽기",
    lines = {
      { speaker = "방통", text = "적의 눈길을 묶어 두고 뒤통수를 치는 수가 가장 값진 승리라오." },
      { speaker = "서성", text = "허실로 적의 발을 붙잡아 두는 데에는 저도 나름의 솜씨가 있지요." },
    },
  },
  [pair_key("방통", "순유")] = {
    title = "거침없는 기략을 펼치는 이와 말수를 아끼던 북방 책사의 고요한 조우",
    lines = {
      { speaker = "방통", text = "조용히 판을 눕히는 그대의 솜씨에는 시끌벅적한 군막이 어울리지 않는군." },
      { speaker = "순유", text = "소리 없는 물줄기가 깊은 골짜기를 파는 법이니 굳이 요란할 까닭이 없지요." },
    },
  },
  [pair_key("방통", "안량")] = {
    title = "기이한 꾀로 승부를 보는 이와 거센 정면 돌파를 믿는 맹장의 대화",
    lines = {
      { speaker = "방통", text = "힘이 넘칠수록 적의 함정에 발이 걸리기 쉽다는 걸 잊지 마시오." },
      { speaker = "안량", text = "정면의 칼날을 버텨 내지 못하는 꾀는 바람 앞의 먼지일 뿐이오." },
    },
  },
  [pair_key("방통", "양수")] = {
    title = "겉을 꾸미지 않는 지략가와 행간을 파고드는 재사의 날카로운 설전",
    lines = {
      { speaker = "방통", text = "남의 뜻을 너무 빨리 알아채면 오히려 앉을자리가 좁아지는 법이지." },
      { speaker = "양수", text = "알면서도 모르는 척할 줄 아는 지혜는 그대가 한 수 위이군요." },
    },
  },
  [pair_key("방통", "엄안")] = {
    title = "촉의 험한 산길을 앞둔 책사와 바위 같은 노장의 담백한 조우",
    lines = {
      { speaker = "방통", text = "고개가 가파를수록 안쪽의 지리를 꿰뚫는 노장의 안목이 귀하오." },
      { speaker = "엄안", text = "젊은 책사가 발밑의 돌부리까지 살펴 준다면 이 땅도 쉽게 열리지 않겠소." },
    },
  },
  [pair_key("방통", "오의")] = {
    title = "속도를 중시하는 책사와 익주의 오랜 질서를 지켜 온 원로의 문답",
    lines = {
      { speaker = "방통", text = "새 시대가 문 앞에 왔는데 낡은 관성에만 머물러 있을 수는 없지 않소." },
      { speaker = "오의", text = "그 새 시대가 뿌리내리려면 백성의 일상과 화합부터 챙겨야 합니다." },
    },
  },
  [pair_key("방통", "왕윤")] = {
    title = "난세를 단숨에 뒤집으려는 두 지략가가 나눈 독한 계책의 무게",
    lines = {
      { speaker = "방통", text = "큰 판을 바꾸는 수에는 언제나 쓰디쓴 대가가 따라붙기 마련이오." },
      { speaker = "왕윤", text = "그 대가를 감당할 결심 없이 칼을 들면 나라만 더 어지러워질 뿐이지." },
    },
  },
  [pair_key("방통", "원소")] = {
    title = "결단의 순간을 재촉하는 봉추와 뭇 의견을 저울질하는 기주 목의 대조",
    lines = {
      { speaker = "방통", text = "모두의 박수를 받으려다 보면 승리의 문은 이미 닫히고 마는 법이오." },
      { speaker = "원소", text = "큰 가문을 이끄는 자리는 함부로 외길에 발을 들일 수 없는 법이라네." },
    },
  },
  [pair_key("방통", "위연")] = {
    title = "과감한 수를 반기는 책사와 거침없는 선봉장이 맞춘 파격의 호흡",
    lines = {
      { speaker = "방통", text = "적의 정면이 두껍다면 아무도 걷지 않는 산길을 열어 버릴 차례오." },
      { speaker = "위연", text = "바로 그런 대담한 지시를 기다리고 있었소. 선봉은 내게 맡기시오." },
    },
  },
  [pair_key("장완", "장임")] = {
    title = "침착한 촉한의 살림꾼과 익주 충신의 고요하고 단단한 회동",
    lines = {
      { speaker = "장완", text = "충심이 깊은 장수가 지키는 성곽은 바깥바람에도 좀처럼 흔들리지 않습니다." },
      { speaker = "장임", text = "뒤를 맡아 주는 든든한 재상이 계시니 전선의 병사도 안심할 따름이오." },
    },
  },
  [pair_key("장완", "장제")] = {
    title = "내실을 다지는 승상과 거친 변경을 지나온 장수의 묵직한 문답",
    lines = {
      { speaker = "장완", text = "병사들이 약탈 없이 머물 수 있으려면 먼저 안정된 보급선이 서야 합니다." },
      { speaker = "장제", text = "먹을 것이 제때 닿는 병영이라면 누구라도 법도를 어길 까닭이 없지." },
    },
  },
  [pair_key("장완", "장포")] = {
    title = "차분한 조정의 기둥과 뜨거운 젊은 맹장이 나눈 절제와 추진력",
    lines = {
      { speaker = "장완", text = "선봉의 용맹은 귀하지만 전선 전체의 숨고르기도 함께 보아 주십시오." },
      { speaker = "장포", text = "승상께서 뒤를 받쳐 주시는 만큼 저도 대오의 호흡을 맞춰 나가겠습니다." },
    },
  },
  [pair_key("장완", "전위")] = {
    title = "부드럽지만 단단한 재상과 철벽 호위 무장이 마주한 신뢰의 무게",
    lines = {
      { speaker = "장완", text = "말이 적어도 맡은 문을 끝까지 지키는 이가 나라의 진짜 버팀목이지요." },
      { speaker = "전위", text = "어려운 정무는 어르신이 맡아 주십시오. 문앞을 막는 일은 제 몫입니다." },
    },
  },
  [pair_key("장완", "전풍")] = {
    title = "원만한 조율의 재상과 매서운 직언의 모사가 나눈 조정의 도리",
    lines = {
      { speaker = "장완", text = "쓴소리가 오갈수록 나라는 오히려 바른 길을 잃지 않고 나아갑니다." },
      { speaker = "전풍", text = "그 곧은 소리를 품어 안을 도량이 있다면 조정의 내일도 밝은 법이지." },
    },
  },
  [pair_key("장완", "정보")] = {
    title = "촉의 묵묵한 기둥과 강동의 세 세대를 지킨 노장이 나눈 연륜의 대화",
    lines = {
      { speaker = "장완", text = "공이 클수록 몸을 낮추시는 원로의 태도가 여러 장수를 하나로 묶는군요." },
      { speaker = "정보", text = "한 나라를 오래 지탱하는 힘은 결국 성실함과 화합에서 나오는 법이오." },
    },
  },
  [pair_key("장완", "제갈각")] = {
    title = "신중한 내실론의 장완과 예리한 기세를 뿜는 젊은 제갈각의 대조",
    lines = {
      { speaker = "장완", text = "나라의 힘을 먼저 길러 두지 않고 원정에 나서면 뒷감당이 무거워집니다." },
      { speaker = "제갈각", text = "기회를 보고도 움츠리는 사이 적의 성벽은 더 높아지고 마는 법이오." },
    },
  },
  [pair_key("장완", "조비")] = {
    title = "성도의 차분한 재상과 낙양의 문치 군주가 마주 잰 치국의 잣대",
    lines = {
      { speaker = "장완", text = "큰 소란 없이 백성의 일상을 지켜 내는 일이 정치의 첫걸음이라 봅니다." },
      { speaker = "조비", text = "법령의 날이 맑고 흔들리지 않아야 그 일상도 오래 보전되는 법이지요." },
    },
  },
  [pair_key("장완", "조인")] = {
    title = "안정된 수송을 다지는 이와 철벽 수비로 이름을 남긴 명장의 조우",
    lines = {
      { speaker = "장완", text = "무너지지 않는 성벽 뒤에는 언제나 빈틈없는 군량과 질서가 있습니다." },
      { speaker = "조인", text = "장수와 문관이 같은 방향을 바라볼 때 비로소 철벽이 완성되는 법이지." },
    },
  },
  [pair_key("장완", "조창")] = {
    title = "고요한 병참의 대가와 거센 북방 기병장이 나눈 출병의 균형",
    lines = {
      { speaker = "장완", text = "말발굽이 먼 곳까지 닿으려면 수레의 바퀴부터 단단히 정비해야 합니다." },
      { speaker = "조창", text = "앞에서 싸우는 사내도 그 바퀴 소리가 들려야 안심하고 칼을 뽑지." },
    },
  },
  [pair_key("고순", "괴월")] = {
    title = "말수 적은 함진영의 장수와 형주 균형을 재는 모사의 조우",
    lines = {
      { speaker = "고순", text = "병사들이 약탈을 삼가고 대오만 지킨다면 적은 스스로 물러납니다." },
      { speaker = "괴월", text = "어지러운 세월일수록 그런 단정한 군율이 가장 귀한 신뢰가 되는 법이오." },
    },
  },
  [pair_key("고순", "노숙")] = {
    title = "묵묵히 규율을 지킨 무장과 천하의 큰 틀을 그리던 대도독의 담소",
    lines = {
      { speaker = "고순", text = "큰 약속을 세우기 전에 맡겨진 칠백 병사부터 바로 세우는 것이 먼저입니다." },
      { speaker = "노숙", text = "한 부대의 기강이 흔들리지 않으면 결국 온 나라의 기둥이 되는 법이지요." },
    },
  },
  [pair_key("고순", "노식")] = {
    title = "청렴한 군율의 지휘관과 곧은 경학의 스승이 나눈 절개의 문답",
    lines = {
      { speaker = "고순", text = "술과 재물을 가까이하지 않는 편이 병사들 앞에 서기에 한결 떳떳합니다." },
      { speaker = "노식", text = "부끄럼 없는 지휘관 밑에서만 끝까지 싸울 정예병이 자라는 법이라네." },
    },
  },
  [pair_key("고순", "동탁")] = {
    title = "서늘한 기강의 함진영 장수와 거친 서량의 권신이 마주한 병영",
    lines = {
      { speaker = "고순", text = "위세로 억누른 병사는 위기가 닥치면 가장 먼저 대열을 이탈합니다." },
      { speaker = "동탁", text = "말은 옳으나 난세의 맹수들을 다루려면 그만큼 묵직한 주먹도 필요하지." },
    },
  },
  [pair_key("고순", "마속")] = {
    title = "실전의 규율로 단련된 고순과 병법서의 이치를 논하는 마속의 대화",
    lines = {
      { speaker = "고순", text = "글로 익힌 진형이라도 흙먼지 속에서 백 번 맞춰 보아야 제 힘을 냅니다." },
      { speaker = "마속", text = "말씀을 깊이 새기겠소. 이론과 훈련이 맞물릴 때 비로소 꺾이지 않겠지요." },
    },
  },
  [pair_key("고순", "만총")] = {
    title = "한 치의 흐트러짐도 용납 않는 두 철벽 규율가의 조용한 공명",
    lines = {
      { speaker = "고순", text = "법도가 무너진 진영은 적이 화살을 쏘기 전에 스스로 갈라집니다." },
      { speaker = "만총", text = "장군의 그 엄정한 태도가 바로 성곽을 지키는 가장 단단한 성문이지요." },
    },
  },
  [pair_key("고순", "방덕")] = {
    title = "정예 보병을 다스리는 고순과 백마 돌격을 이끄는 방덕의 시선",
    lines = {
      { speaker = "고순", text = "적이 밀려와도 한 걸음 물러서지 않는 대오가 승부를 결정짓습니다." },
      { speaker = "방덕", text = "앞줄의 창과 뒤줄의 방패가 같은 맹세로 설 때 적진은 반드시 열립니다." },
    },
  },
  [pair_key("고순", "비의")] = {
    title = "엄격한 원칙의 군인과 너그러운 화합을 찾는 재상의 균형 문답",
    lines = {
      { speaker = "고순", text = "봐주는 틈이 한 번 열리면 곧 군율 전체가 허물어지기 마련입니다." },
      { speaker = "비의", text = "엄한 법도 위에 따뜻한 헤아림이 더해지면 병사들의 마음도 오래 남지요." },
    },
  },
  [pair_key("고순", "사마사")] = {
    title = "묵묵한 함진영 지휘관과 서늘한 결단의 후계자가 마주한 기강",
    lines = {
      { speaker = "고순", text = "지휘관이 사사로운 욕심을 덜어 낼 때 군령도 맑게 통하는 법입니다." },
      { speaker = "사마사", text = "흔들리지 않는 규율이야말로 큰 판을 움직이는 가장 무거운 도구지." },
    },
  },
  [pair_key("고순", "사섭")] = {
    title = "엄정한 북방의 무장과 평온한 남방 교지의 노재상이 나눈 안민의 뜻",
    lines = {
      { speaker = "고순", text = "백성을 괴롭히지 않는 군대라야 어느 고을에 들어가도 등 돌리지 않습니다." },
      { speaker = "사섭", text = "그 곧은 마음만 있다면 칼을 든 장수도 평화의 수호자가 될 수 있지요." },
    },
  },
  [pair_key("마등", "육항")] = {
    title = "서량 벌판의 맹장과 장강 서릉의 지장이 나눈 방비와 기동의 대화",
    lines = {
      { speaker = "마등", text = "끝없이 트인 초원에서는 말발굽의 속도가 곧 살아남는 힘이라네." },
      { speaker = "육항", text = "강변에서는 서두르지 않고 목책을 다듬는 침착함이 더 멀리 갑니다." },
    },
  },
  [pair_key("마등", "이각")] = {
    title = "서량의 거친 바람을 함께 마신 두 무장이 마주한 의리와 패도",
    lines = {
      { speaker = "마등", text = "같은 변방의 흙을 밟고 자랐으나 조정의 법도는 가벼이 여기지 말게." },
      { speaker = "이각", text = "난세에서는 칼끝을 먼저 거머쥐는 자가 곧 법이 되는 법이오." },
    },
  },
  [pair_key("마등", "이엄")] = {
    title = "거침없는 기병의 군주와 깐깐한 병참 실무가가 나눈 수송의 무게",
    lines = {
      { speaker = "마등", text = "서량 말들이 아무리 빨라도 곡식 수레가 뒤처지면 먼 길을 못 가지." },
      { speaker = "이엄", text = "그래서 출병 전에 강가 창고와 일정부터 빈틈없이 묶어 두는 법입니다." },
    },
  },
  [pair_key("마등", "장각")] = {
    title = "서량 기병의 수령과 민심의 불길을 일으킨 태평도의 지도자",
    lines = {
      { speaker = "마등", text = "굶주린 백성의 울음은 변방의 찬 바람보다 훨씬 거세더군." },
      { speaker = "장각", text = "그 울음을 외면하지 않는 장수가 있다면 천하의 길도 달라질 것입니다." },
    },
  },
  [pair_key("마등", "장굉")] = {
    title = "말등에서 살아온 서량의 호걸과 문장을 세운 강동 원로의 조우",
    lines = {
      { speaker = "마등", text = "붓끝이 창끝보다 무섭다는 말을 예전에는 믿지 않았소." },
      { speaker = "장굉", text = "무력으로 얻은 땅도 글과 예법이 채워져야 비로소 오래가는 법이지요." },
    },
  },
  [pair_key("마등", "장소")] = {
    title = "호탕한 서량의 맹장과 검소한 강동의 재상이 맞댄 곳간의 셈법",
    lines = {
      { speaker = "마등", text = "말을 기르고 사내들을 먹이는 데에는 아낌없이 쓸 때도 있어야 하오." },
      { speaker = "장소", text = "아끼는 날이 있어야 정작 급한 날에 곳간을 활짝 열 수 있는 법입니다." },
    },
  },
  [pair_key("마등", "장수")] = {
    title = "서량 기병의 두 거친 무인이 먼지 날리는 연병장에서 나눈 격려",
    lines = {
      { speaker = "마등", text = "그대의 창끝은 여전히 매섭군. 풍파를 겪고도 기세가 꺾이지 않았어." },
      { speaker = "장수", text = "어르신의 서량 기풍을 본받았으니 어찌 쉽게 물러서겠습니까." },
    },
  },
  [pair_key("마등", "정봉")] = {
    title = "서쪽 초원의 노장과 눈보라 속 강동 선봉장이 나눈 추위의 담력",
    lines = {
      { speaker = "마등", text = "서량의 칼바람을 견뎌 보면 강가의 겨울바람쯤은 가볍지 않겠소." },
      { speaker = "정봉", text = "추위에 떨지 않고 먼저 칼을 뽑는 쪽이 늘 승기를 쥐는 법입니다." },
    },
  },
  [pair_key("마등", "제갈근")] = {
    title = "직선적인 서량의 무장과 온화한 강동 외교관이 나눈 신뢰의 문답",
    lines = {
      { speaker = "마등", text = "빙빙 돌리는 말은 싫어하오. 할 말이 있으면 곧장 꺼내 보시오." },
      { speaker = "제갈근", text = "성실한 약속 하나면 충분합니다. 서로 믿는 길이 가장 빠른 길이지요." },
    },
  },
  [pair_key("마등", "조비")] = {
    title = "거친 변방의 군벌과 문치의 기강을 세운 낙양 황제의 조용한 대조",
    lines = {
      { speaker = "마등", text = "말 위에서 거둔 질서는 도성 궁궐의 법령과는 결이 조금 다르오." },
      { speaker = "조비", text = "변방과 중원이 같은 법도 아래 놓일 때 비로소 천하가 고요해집니다." },
    },
  },
  [pair_key("하후연", "한수")] = {
    title = "서북 전선을 가르는 질풍 행군과 여울목을 지킨 서량 장수의 만남",
    lines = {
      { speaker = "하후연", text = "적이 강을 건널지 말지 망설이는 틈을 나는 절대 놓치지 않소." },
      { speaker = "한수", text = "서량의 여울목과 바람을 아는 자도 그리 쉽게 등을 내주진 않는다네." },
    },
  },
  [pair_key("하후연", "화타")] = {
    title = "멈추지 않고 달리는 장수와 몸의 한계를 짚어 주는 명의의 문답",
    lines = {
      { speaker = "하후연", text = "말 위에서 사흘을 달려도 고삐를 놓을 만큼 지치지는 않았소." },
      { speaker = "화타", text = "지친 기색을 감출수록 큰 싸움에서 문득 무릎이 꺾이는 법입니다." },
    },
  },
  [pair_key("하후연", "화흠")] = {
    title = "속전속결을 외치는 선봉장과 정중한 법도의 조정 원로가 나눈 시각",
    lines = {
      { speaker = "하후연", text = "문서가 도성에서 돌아올 때쯤이면 이미 전선의 바람이 바뀌고 마오." },
      { speaker = "화흠", text = "빠름도 귀하나 절차가 무너지면 뒷날의 질서를 수습하기 어렵습니다." },
    },
  },
  [pair_key("하후연", "황보숭")] = {
    title = "질풍 같은 기동 장수와 원칙을 지켜 온 노장의 묵직한 병법 문답",
    lines = {
      { speaker = "하후연", text = "적의 허를 찔러 단숨에 승부를 내는 편이 병력도 덜 상합니다." },
      { speaker = "황보숭", text = "그 속도 위에 진형의 단단함까지 얹을 줄 알아야 참된 대장이지." },
    },
  },
  [pair_key("하후연", "황조")] = {
    title = "산맥을 앞질러 넘는 기병장과 강하 포구를 굳게 틀어쥔 수비장",
    lines = {
      { speaker = "하후연", text = "물길을 등지고 버틴다고 언제까지 안쪽이 안전할 수는 없을 것이오." },
      { speaker = "황조", text = "물 위에서는 말발굽보다 노 젓는 소리가 먼저 승부를 가르는 법이지." },
    },
  },
  [pair_key("하후연", "노식")] = {
    title = "전선을 누비는 거침없는 무장과 곧은 선비의 길을 지킨 스승의 조우",
    lines = {
      { speaker = "하후연", text = "글을 읽는 시간이 아깝다고 여겼으나 어르신 말씀은 무게가 다르군요." },
      { speaker = "노식", text = "용맹에 바른 뜻이 더해지면 세월이 지나도 그 이름이 바래지 않는다네." },
    },
  },
  [pair_key("하후연", "도겸")] = {
    title = "먼 길을 단숨에 달린 장수와 서주의 평온을 빌던 태수의 대화",
    lines = {
      { speaker = "하후연", text = "싸움이 길어지면 결국 병사보다 백성의 들판이 먼저 황폐해집니다." },
      { speaker = "도겸", text = "그러기에 하루라도 빨리 전란의 불씨가 잦아들기를 바랄 뿐이오." },
    },
  },
  [pair_key("하후연", "마량")] = {
    title = "기습의 속도를 믿는 북방 명장과 신의를 앞세운 남방 명사의 문답",
    lines = {
      { speaker = "하후연", text = "외교 사절이 오가는 동안에도 나는 적의 뒷길을 먼저 훑어 두겠소." },
      { speaker = "마량", text = "칼을 아끼며 얻을 수 있는 땅이 있다면 먼저 그 문을 두드려 보시지요." },
    },
  },
  [pair_key("하후연", "미축")] = {
    title = "앞줄의 경량 기병을 이끄는 장수와 뒤의 수송망을 쥔 재정가의 협력",
    lines = {
      { speaker = "하후연", text = "짐이 가벼워야 빠르게 달릴 수 있으니 군량은 꼭 맞게 보내 주시오." },
      { speaker = "미축", text = "선봉의 속도에 맞추어 다음 기착지마다 식량을 미리 채워 두겠습니다." },
    },
  },
  [pair_key("하후연", "비의")] = {
    title = "서두르는 선봉의 기세와 여유 있게 호흡을 고르는 재사의 균형론",
    lines = {
      { speaker = "하후연", text = "조금만 늦어도 열린 성문은 다시 닫혀 버리는 법이오." },
      { speaker = "비의", text = "앞선 기세가 흔들리지 않도록 뒤의 발걸음과 민심도 함께 맞춰야지요." },
    },
  },
  [pair_key("왕윤", "왕평")] = {
    title = "연환의 독한 칼을 든 사도와 묵묵히 고갯길을 지킨 장수의 문답",
    lines = {
      { speaker = "왕윤", text = "난세의 매듭을 끊으려면 때로 거친 꾀를 쓰는 용기도 필요한 법이오." },
      { speaker = "왕평", text = "저는 맡은 대오를 흐트러뜨리지 않고 끝까지 버티는 길만 알 뿐입니다." },
    },
  },
  [pair_key("왕윤", "우금")] = {
    title = "도성의 권신을 노린 모략가와 군법의 기둥을 세운 장수의 조우",
    lines = {
      { speaker = "왕윤", text = "법도가 무너진 궁궐을 바로 세우는 일은 전장만큼이나 험난하더군." },
      { speaker = "우금", text = "군영 안팎에서 규율의 끈을 놓지 않는 것이 그 시작이겠지요." },
    },
  },
  [pair_key("왕윤", "원소")] = {
    title = "결단의 밤을 지나온 사도와 수많은 의론을 거느린 기주 목의 대화",
    lines = {
      { speaker = "왕윤", text = "큰 일을 치를 때는 망설이는 하루가 열 해의 공을 무너뜨리오." },
      { speaker = "원소", text = "여러 명사의 목소리를 고루 듣다 보면 오히려 더 단단한 길이 열리겠지." },
    },
  },
  [pair_key("왕윤", "위연")] = {
    title = "서늘한 기책의 원로와 정면 돌파를 외치는 선봉장이 마주한 시선",
    lines = {
      { speaker = "왕윤", text = "날카로운 창끝일수록 적이 눈치채지 못하는 순간에 뽑아야 하오." },
      { speaker = "위연", text = "계책이 섰다면 지체 없이 앞장서 문을 부수어 놓겠습니다." },
    },
  },
  [pair_key("왕윤", "유언")] = {
    title = "도성의 중심을 붙들던 사도와 익주의 험지로 내려간 종실의 대조",
    lines = {
      { speaker = "왕윤", text = "모두가 바깥으로만 눈길을 돌리면 도성의 기둥을 누가 떠받치겠소." },
      { speaker = "유언", text = "혼란이 잦아들 때까지 한 곳이라도 온전히 지켜 내는 편이 낫습니다." },
    },
  },
  [pair_key("왕윤", "장굉")] = {
    title = "비장한 결단의 조정 원로와 맑은 문장으로 기틀을 다진 강동 선비",
    lines = {
      { speaker = "왕윤", text = "거친 칼바람이 스친 자리에도 결국 바른 예법이 다시 서야 합니다." },
      { speaker = "장굉", text = "그 어른의 고뇌가 있었기에 오늘날 선비들의 붓끝도 더욱 무거워졌지요." },
    },
  },
  [pair_key("왕윤", "장수")] = {
    title = "서량의 거친 창수와 연환계를 세운 도성 사도의 팽팽한 인사",
    lines = {
      { speaker = "왕윤", text = "힘을 쓰는 장수라도 판의 이면을 들여다볼 줄 알아야 오래가오." },
      { speaker = "장수", text = "그 냉정한 눈빛을 보니 조정 안쪽 싸움도 전장 못지않게 매섭군요." },
    },
  },
  [pair_key("왕윤", "장임")] = {
    title = "나라의 안위를 걸고 버틴 두 충신이 나눈 묵직한 절개의 공명",
    lines = {
      { speaker = "왕윤", text = "부끄럽지 않은 이름 하나 지키려다 보면 길이 외롭기 마련이지." },
      { speaker = "장임", text = "그 외로운 길 위에 서 있는 장수라면 주군을 위해 두 번 망설이지 않소." },
    },
  },
  [pair_key("왕윤", "장제")] = {
    title = "거친 서량의 무장과 조정의 질서를 되찾으려던 사도의 엇갈림",
    lines = {
      { speaker = "왕윤", text = "도성을 흔드는 칼끝을 거두면 백성도 장수들도 살 길이 열리오." },
      { speaker = "장제", text = "난세에서는 먼저 믿을 만한 약속을 내놓는 쪽이 말을 들어야지." },
    },
  },
  [pair_key("왕윤", "장포")] = {
    title = "기개 높은 젊은 무장과 비장한 사도가 나눈 용기와 신중의 문답",
    lines = {
      { speaker = "왕윤", text = "젊은 호기가 귀하나 그 칼을 겨눌 정확한 때를 살필 줄 알아야 하네." },
      { speaker = "장포", text = "어르신의 무거운 충고를 새겨듣고 다음 전열을 더욱 단단히 세우겠습니다." },
    },
  },
  [pair_key("요화", "종요")] = {
    title = "오랜 전선을 버틴 노장과 관중 행정을 다진 원로의 묵직한 조우",
    lines = {
      { speaker = "요화", text = "먼 길에서 병사가 버티는 힘은 결국 뒤에서 오는 군량과 마초에서 나옵니다." },
      { speaker = "종요", text = "그대의 말발굽이 멈추지 않도록 관중 창고의 출납을 빈틈없이 지켜 두겠소." },
    },
  },
  [pair_key("요화", "종회")] = {
    title = "백발의 노장이 젊은 야심가에게 건넨 거친 산길의 경고",
    lines = {
      { speaker = "요화", text = "재주가 빛나는 젊은이일수록 협곡 안쪽의 돌부리를 가벼이 보곤 하더군." },
      { speaker = "종회", text = "노장의 경험은 귀하나 새 시대의 발걸음을 늦추는 핑계가 될 수는 없지요." },
    },
  },
  [pair_key("요화", "주창")] = {
    title = "끝까지 깃발을 지켜 낸 두 충직한 노장이 나눈 우직한 맹세",
    lines = {
      { speaker = "요화", text = "오랜 세월 칼을 쥐었으나 처음 먹은 마음은 아직 한 치도 변치 않았소." },
      { speaker = "주창", text = "우리 같은 사내들이 끝까지 버텨야 젊은 병사들도 등을 맡기는 법이지요." },
    },
  },
  [pair_key("요화", "주태")] = {
    title = "말수 적은 강동의 방패와 촉한의 노장이 나눈 상처의 연륜",
    lines = {
      { speaker = "요화", text = "몸에 남은 흉터가 서로의 충심을 말없이 증명해 주는구려." },
      { speaker = "주태", text = "지킬 사람이 남아 있는 한 다음 화살도 기꺼이 받아 낼 따름입니다." },
    },
  },
  [pair_key("요화", "진군")] = {
    title = "전선의 거친 흙을 밟는 노장과 조정 법제를 세우는 문신의 대화",
    lines = {
      { speaker = "요화", text = "상벌이 맑아야 늙은 병사나 젊은 신병이나 같은 힘으로 칼을 듭니다." },
      { speaker = "진군", text = "현장에서 쌓은 공적이 글로도 공정히 남도록 추천의 틀을 지켜 가겠소." },
    },
  },
  [pair_key("요화", "진궁")] = {
    title = "꾸준한 지구력의 요화와 기습을 노리는 진궁이 맞댄 승부관",
    lines = {
      { speaker = "요화", text = "한 번의 기책으로 판을 흔들어도 끝내 버텨 내는 건 단단한 대오입니다." },
      { speaker = "진궁", text = "기습으로 빈틈을 열지 못하면 버티는 일조차 허사가 되는 때가 있지." },
    },
  },
  [pair_key("요화", "채모")] = {
    title = "산악 전선의 노장과 형주 수군을 이끈 포구 지휘관의 지형담",
    lines = {
      { speaker = "요화", text = "좁은 능선을 지키는 일과 넓은 강안을 막는 일은 닮은 구석이 많더군." },
      { speaker = "채모", text = "길목을 아는 자가 먼저 자리를 잡아야 싸움이 쉬워지는 법이지요." },
    },
  },
  [pair_key("요화", "채옹")] = {
    title = "긴 전란을 건너온 노장과 기록을 지킨 대학자의 고요한 문답",
    lines = {
      { speaker = "요화", text = "전장의 병사들도 훗날 부끄럽지 않은 한 줄 기록을 바랄 뿐입니다." },
      { speaker = "채옹", text = "어지러운 세월일수록 꺾이지 않는 절개를 똑똑히 남겨 두어야 하는 법이지." },
    },
  },
  [pair_key("요화", "태사자")] = {
    title = "선봉을 지켜 온 두 무인이 연병장에서 나눈 신의와 기백",
    lines = {
      { speaker = "요화", text = "그대의 활시위처럼 곧은 사내가 전선에 있다는 것만으로도 든든하오." },
      { speaker = "태사자", text = "오랜 세월 흔들리지 않는 어르신의 기개를 저도 본받고 싶습니다." },
    },
  },
  [pair_key("요화", "하후돈")] = {
    title = "두 나라의 전선을 오래 버텨 낸 원로 장수들의 담담한 경례",
    lines = {
      { speaker = "요화", text = "서로 다른 깃발 아래 섰으나 병사를 아끼는 마음만큼은 다르지 않겠지요." },
      { speaker = "하후돈", text = "군율과 군량을 놓지 않고 끝까지 서 있는 장수에게 경의를 표하오." },
    },
  },
  [pair_key("사마사", "사섭")] = {
    title = "서늘한 기강을 다잡는 북방 권신과 남방 교지의 노재상이 나눈 질서",
    lines = {
      { speaker = "사마사", text = "먼 변방일수록 중앙의 법도와 연락선이 끊기지 않아야 합니다." },
      { speaker = "사섭", text = "교지의 평온도 결국 교역과 예법이라는 맑은 다리 위에서 지켜졌지요." },
    },
  },
  [pair_key("사마사", "서성")] = {
    title = "냉철한 도성의 후계자와 강변 위장 방어의 명수가 맞댄 시선",
    lines = {
      { speaker = "사마사", text = "적을 머뭇거리게 만드는 가짜 성벽의 솜씨는 북방에서도 유명하더군." },
      { speaker = "서성", text = "실력과 허실을 함께 읽을 줄 알아야 물길의 방비가 완성되는 법입니다." },
    },
  },
  [pair_key("사마사", "손건")] = {
    title = "단호한 원칙의 권세가와 온화한 화평의 사신이 마주한 교섭의 밤",
    lines = {
      { speaker = "사마사", text = "빈말뿐인 약속은 서찰의 먹물이 마르기도 전에 깨지기 마련이지." },
      { speaker = "손건", text = "진심을 담은 신의라면 칼날을 겨누던 사이도 숨을 고를 수 있습니다." },
    },
  },
  [pair_key("사마사", "손책")] = {
    title = "차가운 결단의 전략가와 불꽃 같은 강동 패왕의 팽팽한 기세",
    lines = {
      { speaker = "사마사", text = "앞만 보고 달리는 기세는 화려하나 뒤쪽의 균형도 함께 보아야 하오." },
      { speaker = "손책", text = "망설이다 때를 놓치는 일보다 내 칼끝으로 길을 여는 편이 낫지." },
    },
  },
  [pair_key("사마사", "악진")] = {
    title = "판 전체를 다잡는 이와 성벽 아래 선봉을 자처한 노장의 대화",
    lines = {
      { speaker = "사마사", text = "선봉의 흔들림 없는 발걸음이 전체 병영의 기강을 곧추세우더군." },
      { speaker = "악진", text = "말없이 먼저 사다리에 오르는 일이 제게 가장 익숙한 봉공입니다." },
    },
  },
  [pair_key("사마사", "안량")] = {
    title = "서늘한 권신과 거친 하북 맹장이 나눈 기율과 힘의 공방",
    lines = {
      { speaker = "사마사", text = "날뛰는 창끝도 지휘의 고삐 아래 놓여야 비로소 큰 공을 세우오." },
      { speaker = "안량", text = "고삐를 당기다 돌격의 때를 늦추면 적진만 웃을 따름이오." },
    },
  },
  [pair_key("사마사", "엄안")] = {
    title = "냉정한 법도의 지휘관과 백발의 절개를 지킨 노장의 무언의 경의",
    lines = {
      { speaker = "사마사", text = "협박에도 고개를 숙이지 않는 기개는 어느 진영에서나 드문 보배지." },
      { speaker = "엄안", text = "맡은 성문을 지키고 부끄럼 없이 늙어 가는 것이 무인의 도리요." },
    },
  },
  [pair_key("사마사", "여몽")] = {
    title = "빈틈없는 북방 전략가와 배움으로 눈을 뜬 강동 지장의 수읽기",
    lines = {
      { speaker = "사마사", text = "적을 안심시킨 뒤 한 번에 판을 접는 수법은 제법 서늘하더군." },
      { speaker = "여몽", text = "서책을 펴고 물길을 살피다 보니 움직일 때가 자연히 보였을 뿐이지요." },
    },
  },
  [pair_key("사마사", "우금")] = {
    title = "엄정한 두 규율가가 마주 앉아 확인한 군령과 법도의 무게",
    lines = {
      { speaker = "사마사", text = "한 치의 사정도 봐주지 않는 군법 덕분에 진영의 뼈대가 살아 있소." },
      { speaker = "우금", text = "누구에게나 같은 잣대를 세울 때 비로소 모두의 신뢰가 남는 법입니다." },
    },
  },
  [pair_key("사마사", "위연")] = {
    title = "차갑게 통제하는 지휘관과 대담한 돌파를 요구하는 선봉장의 충돌",
    lines = {
      { speaker = "사마사", text = "통제되지 않은 기습은 아군의 옆구리를 먼저 열어 주는 꼴이 되오." },
      { speaker = "위연", text = "움츠린 계산 속에서 썩힐 만한 기회가 아니기에 칼을 뽑자는 것입니다." },
    },
  },
  [pair_key("정보", "제갈각")] = {
    title = "세 세대를 지켜 온 강동 노장과 예리한 젊은 승상의 온도 차",
    lines = {
      { speaker = "정보", text = "젊은 승상의 뜻은 크나 백성과 병사의 숨결이 따라올 틈을 주어야 하오." },
      { speaker = "제갈각", text = "노장의 신중함은 귀하나 지금은 강동의 기세를 크게 세울 때입니다." },
    },
  },
  [pair_key("정보", "조비")] = {
    title = "오래 버틴 강동 원로와 문치의 법령을 세운 낙양 황제의 문답",
    lines = {
      { speaker = "정보", text = "군영의 화합은 엄한 글귀보다 함께 견딘 세월에서 단단히 자라는 법이지." },
      { speaker = "조비", text = "그 충정 위에 공정한 법도를 세우면 나라가 백년을 버티는 것이오." },
    },
  },
  [pair_key("정보", "조창")] = {
    title = "침착한 수군 원로와 거센 북방 기병장이 마주한 세대의 시선",
    lines = {
      { speaker = "정보", text = "젊은 장수의 호기는 보기 좋으나 물길 위에서는 기다림도 큰 무기라네." },
      { speaker = "조창", text = "그래도 적진이 흔들릴 때는 번개처럼 치고 들어가는 맛이 있어야지." },
    },
  },
  [pair_key("정보", "조홍")] = {
    title = "위와 오의 두 노장이 나눈 군량, 군자금, 그리고 오랜 의리",
    lines = {
      { speaker = "정보", text = "긴 세월을 버틴 장수들일수록 뒤에서 곳간을 지킨 수고를 먼저 알지." },
      { speaker = "조홍", text = "맞는 말이오. 칼끝이 빛나는 날은 언제나 평소의 비축 위에서 서는 법이지." },
    },
  },
  [pair_key("정보", "진군")] = {
    title = "장강을 지킨 노장과 추천의 법도를 짠 조정 원로의 정중한 대화",
    lines = {
      { speaker = "정보", text = "공이 있는 장수를 편견 없이 가려 세워 주면 젊은이들도 저절로 따르오." },
      { speaker = "진군", text = "현장의 묵직한 공적이 제도의 틀 속에서도 고스란히 빛나도록 살피겠소." },
    },
  },
  [pair_key("정보", "채모")] = {
    title = "강동의 노련한 수군 원로와 형주 포구를 지킨 지휘관의 물길론",
    lines = {
      { speaker = "정보", text = "큰 배를 띄우는 일보다 노 젓는 병사들의 호흡을 맞추는 일이 어렵더군." },
      { speaker = "채모", text = "물길을 아는 사공들과 단단한 포구 질서가 곧 수군의 생명이지요." },
    },
  },
  [pair_key("정보", "축융")] = {
    title = "장강의 백전노장과 남중의 불꽃 같은 여장수가 나눈 기백의 인사",
    lines = {
      { speaker = "정보", text = "거친 산악을 누비는 담력이 대단하군. 결코 얕볼 상대가 아니겠소." },
      { speaker = "축융", text = "오랜 세월 강을 지켜 낸 어르신의 기개 또한 묵직하게 느껴지는구려." },
    },
  },
  [pair_key("정보", "한수")] = {
    title = "동쪽 물길의 노장과 서쪽 벌판의 맹장이 나눈 오랜 전란의 회고",
    lines = {
      { speaker = "정보", text = "강바람을 맞든 모래바람을 맞든 오래 버틴 장수의 눈빛은 다 깊더군." },
      { speaker = "한수", text = "수많은 패배와 승리를 건너며 배운 것은 결국 병사를 아끼는 법이었소." },
    },
  },
  [pair_key("정보", "화타")] = {
    title = "오랜 싸움으로 닳은 노장의 어깨를 살피는 명의의 따뜻한 권고",
    lines = {
      { speaker = "정보", text = "아직 배 위에 설 기운은 충분하니 너무 무거운 약은 사양하고 싶구려." },
      { speaker = "화타", text = "오래 지켜야 할 전선이 있을수록 쉴 때 쉬는 법을 잊지 마십시오." },
    },
  },
  [pair_key("정보", "화흠")] = {
    title = "강동의 화평을 다진 원로와 조정의 예법을 지킨 중신의 조우",
    lines = {
      { speaker = "정보", text = "장수들이 먼저 칼을 거두고 화합할 줄 알아야 나라가 평안해지는 법이지." },
      { speaker = "화흠", text = "그 너그러운 어른의 품격이야말로 어지러운 세월의 귀한 기둥입니다." },
    },
  },
  [pair_key("만총", "미축")] = {
    title = "철벽 성문의 법관과 넉넉한 재정의 후원자가 맞춘 보급의 균형",
    lines = {
      { speaker = "만총", text = "창고가 채워져 있어도 출납과 경계가 흐트러지면 순식간에 바닥을 드러냅니다." },
      { speaker = "미축", text = "곳간을 채우는 일과 지키는 일이 맞물릴 때 비로소 전선이 오래 버티지요." },
    },
  },
  [pair_key("만총", "반장")] = {
    title = "합비 성벽의 엄정한 수비장과 강동의 거친 포박 장수가 나눈 기강",
    lines = {
      { speaker = "만총", text = "담력만으로 성을 지킬 수는 없소. 초소의 순번과 법도가 먼저입니다." },
      { speaker = "반장", text = "날랜 손으로 적의 목줄기를 잡는 일도 규율만큼은 무겁다네." },
    },
  },
  [pair_key("만총", "방덕")] = {
    title = "한 치의 틈도 허용치 않는 법관과 불퇴전의 백마 무장이 나눈 결기",
    lines = {
      { speaker = "만총", text = "앞줄의 용맹이 빛나려면 성안의 병참과 수비선이 먼저 단단해야 합니다." },
      { speaker = "방덕", text = "뒤의 법도가 맑다는 믿음이 있기에 저도 망설이지 않고 달려 나갑니다." },
    },
  },
  [pair_key("만총", "비의")] = {
    title = "엄격한 원칙의 만총과 원만한 중재의 비의가 마주한 치국의 온도",
    lines = {
      { speaker = "만총", text = "누구에게나 같은 법도를 세우지 않으면 조정의 무게가 금세 가벼워집니다." },
      { speaker = "비의", text = "원칙 위에 따뜻한 조율이 더해질 때 백성도 진심으로 따르는 법이지요." },
    },
  },
  [pair_key("만총", "양수")] = {
    title = "무거운 규율의 법관과 행간을 꿰뚫는 재사가 나눈 말과 법의 무게",
    lines = {
      { speaker = "만총", text = "재주가 번뜩일수록 문서의 선을 넘지 않는 절제가 더욱 귀합니다." },
      { speaker = "양수", text = "법도의 울타리가 또렷하니 저 역시 붓끝을 한층 조심히 놀리겠습니다." },
    },
  },
  [pair_key("만총", "엄안")] = {
    title = "철벽 합비의 수비장과 꺾이지 않는 익주 노장의 묵직한 공명",
    lines = {
      { speaker = "만총", text = "협박 앞에서도 성문을 열어 주지 않은 절개는 어디서나 본받을 만합니다." },
      { speaker = "엄안", text = "그대의 엄정한 군율 덕분에 젊은 장수들도 바른 길을 배우겠구려." },
    },
  },
  [pair_key("만총", "여몽")] = {
    title = "합비를 지켜 낸 법관과 형주를 들이친 강동 지장의 서늘한 수읽기",
    lines = {
      { speaker = "만총", text = "상선의 허울을 써서 경계를 허문 수법은 결코 가볍지 않더군." },
      { speaker = "여몽", text = "성벽을 단단히 세워 둔 합비 앞에서는 그 수법도 쉽지 않았지요." },
    },
  },
  [pair_key("만총", "오의")] = {
    title = "엄정한 북방의 수성가와 익주의 화합을 지켜 온 원로의 문답",
    lines = {
      { speaker = "만총", text = "성안의 질서를 먼저 다져 두면 바깥의 풍랑도 절반은 꺾여 들어옵니다." },
      { speaker = "오의", text = "그 질서가 민심의 신뢰와 맞닿아 있을 때 비로소 천년을 가는 법이지요." },
    },
  },
  [pair_key("만총", "왕랑")] = {
    title = "묵묵한 현장의 법관과 명쾌한 언변의 조정 원로가 나눈 설득과 법",
    lines = {
      { speaker = "만총", text = "유려한 변설도 현장의 병사와 성벽이 받쳐 주어야 힘을 얻습니다." },
      { speaker = "왕랑", text = "말로 마음을 여는 일과 법으로 질서를 묶는 일은 서로 맞물리는 톱니이지." },
    },
  },
  [pair_key("만총", "우금")] = {
    title = "위나라 군율의 두 기둥이 성벽 위에서 조용히 확인한 원칙",
    lines = {
      { speaker = "만총", text = "사사로운 정을 비워 낸 자리에 비로소 흔들리지 않는 군법이 섭니다." },
      { speaker = "우금", text = "그대와 같은 이가 성문을 지키고 있으니 밤잠이 한결 편하겠구려." },
    },
  },
  [pair_key("장임", "장제")] = {
    title = "익주의 험한 고개를 지킨 충신과 거친 서량을 떠돈 무장의 문답",
    lines = {
      { speaker = "장임", text = "성벽을 지키는 장수는 흔들리는 시세보다 맡겨진 약조를 먼저 봅니다." },
      { speaker = "장제", text = "거친 풍파 속에서도 그 고집을 놓지 않았다니 대단한 의리로군." },
    },
  },
  [pair_key("장임", "장포")] = {
    title = "침착한 매복의 명장과 불같은 젊은 선봉장이 나눈 산악전의 이치",
    lines = {
      { speaker = "장임", text = "좁은 골짜기에서는 서두른 발걸음이 먼저 화살밭에 갇히는 법이오." },
      { speaker = "장포", text = "어르신의 조언대로 고개 너머 시야부터 살피며 나아가겠습니다." },
    },
  },
  [pair_key("장임", "전풍")] = {
    title = "충절을 굽히지 않은 익주의 장수와 기주의 곧은 모사가 나눈 공명",
    lines = {
      { speaker = "장임", text = "주군을 위하는 마음이 깊을수록 바른 길에서 한 치도 물러서지 못하지요." },
      { speaker = "전풍", text = "그런 단단한 기개야말로 어지러운 세월의 마지막 버팀목이라네." },
    },
  },
  [pair_key("장임", "제갈근")] = {
    title = "단호한 수비 장수와 온화한 강동 외교관이 나눈 신의의 저울",
    lines = {
      { speaker = "장임", text = "달콤한 말로 성문을 열 수 있다고 여기신다면 발걸음을 돌리시오." },
      { speaker = "제갈근", text = "그대의 굳은 신의가 오히려 강동에서도 높이 존중받는 까닭이지요." },
    },
  },
  [pair_key("장임", "조비")] = {
    title = "낙봉파의 원칙을 지킨 장수와 법령의 기틀을 세운 황제의 조우",
    lines = {
      { speaker = "장임", text = "큰 자리의 위엄은 강제된 복종이 아니라 맑은 의리에서 나오는 법입니다." },
      { speaker = "조비", text = "절개를 지킬 줄 아는 신하가 많은 나라가 결국 오래 버티는 법이지." },
    },
  },
  [pair_key("장임", "조식")] = {
    title = "고요히 화살을 갈던 익주의 충신과 전란을 노래한 문객의 담소",
    lines = {
      { speaker = "장임", text = "칼을 든 사내도 때로 후세에 남을 맑은 글 한 줄을 생각하오." },
      { speaker = "조식", text = "장군의 꺾이지 않는 뜻 자체가 이미 오래 남을 한 편의 시입니다." },
    },
  },
  [pair_key("장임", "조인")] = {
    title = "익주와 번성, 두 철벽 수비장이 조용히 맞춘 성곽의 기본기",
    lines = {
      { speaker = "장임", text = "지형을 믿되 방심하지 않는 것이 좁은 길목을 지키는 첫 번째 법이오." },
      { speaker = "조인", text = "번성도 매 밤 초소마다 같은 마음으로 성문을 잠그고 있다네." },
    },
  },
  [pair_key("장임", "종회")] = {
    title = "묵묵한 노장의 매복과 야심 찬 젊은 지휘관의 팽팽한 시선",
    lines = {
      { speaker = "장임", text = "험한 촉의 산길은 젊은이들이 지도 위에서 재는 것보다 훨씬 깊소." },
      { speaker = "종회", text = "그러기에 더더욱 빠른 결단으로 먼저 산마루를 쥐어야 하지 않겠소." },
    },
  },
  [pair_key("장임", "주창")] = {
    title = "다른 깃발 아래에서도 같은 우직함으로 버틴 두 충신의 경례",
    lines = {
      { speaker = "장임", text = "말을 아끼며 맡은 문앞을 지키는 태도는 어디서 보아도 든든하구려." },
      { speaker = "주창", text = "한 번 정한 주군을 끝까지 받드는 마음이라면 저도 지지 않습니다." },
    },
  },
  [pair_key("장임", "주태")] = {
    title = "산길의 방패와 강변의 방패가 서로의 상처를 알아보며 나눈 인사",
    lines = {
      { speaker = "장임", text = "몸이 먼저 앞으로 나가는 버릇은 충심이 깊은 무인들의 닮은 점이지." },
      { speaker = "주태", text = "주군과 성안 백성이 온전히 남을 수 있다면 그걸로 충분합니다." },
    },
  },
  [pair_key("황보숭", "감택")] = {
    title = "난세의 기강을 세운 노장과 정밀한 역법·장부의 학사가 나눈 치국론",
    lines = {
      { speaker = "황보숭", text = "엄한 군율도 정직한 장부가 받쳐 주어야 백성의 원망을 피하는 법이오." },
      { speaker = "감택", text = "어르신의 청렴함이 곧 모든 숫자보다 맑은 본보기가 되어 줍니다." },
    },
  },
  [pair_key("황보숭", "곽회")] = {
    title = "조정의 오랜 기둥과 서북 변방을 굳힌 후배 명장의 묵직한 계승",
    lines = {
      { speaker = "황보숭", text = "변방에서는 큰 승리보다 무너지지 않는 수비를 잇는 일이 더 어렵지." },
      { speaker = "곽회", text = "어르신께서 다져 놓은 규율의 토대 위에서 서북을 지켜 가겠습니다." },
    },
  },
  [pair_key("황보숭", "괴량")] = {
    title = "강직한 원로 장수와 신의로 형주를 달랜 모사의 고요한 공명",
    lines = {
      { speaker = "황보숭", text = "무력으로 눌러 세운 질서는 오래가지 못하나 믿음으로 세운 질서는 깁니다." },
      { speaker = "괴량", text = "같은 뜻을 지닌 어른을 만나니 형주의 안민책에도 힘이 실리는군요." },
    },
  },
  [pair_key("황보숭", "괴월")] = {
    title = "바른 법도의 노장과 형주 균형의 모사가 맞댄 난세의 무게",
    lines = {
      { speaker = "황보숭", text = "이해관계만 따르다 보면 결국 나라의 뼈대가 굽어지고 마는 법이오." },
      { speaker = "괴월", text = "그러기에 큰 원칙 위에 섬세한 균형을 얹어 두려 애쓰고 있습니다." },
    },
  },
  [pair_key("황보숭", "노숙")] = {
    title = "한나라의 마지막 기둥과 강동의 큰 균형을 그린 대도독의 조우",
    lines = {
      { speaker = "황보숭", text = "좁은 이익보다 천하의 숨통을 넓히려는 그대의 배포가 귀하군." },
      { speaker = "노숙", text = "어르신의 곧은 절개를 기억하며 강동 역시 신의를 잃지 않겠습니다." },
    },
  },
  [pair_key("황보숭", "동탁")] = {
    title = "법도의 노장과 서량 철기의 권신이 도성 성문 앞에서 마주한 시선",
    lines = {
      { speaker = "황보숭", text = "군대는 백성을 지키기 위해 세우는 것이지 두려움을 심는 도구가 아니오." },
      { speaker = "동탁", text = "어지러운 세상에서는 강한 자만이 그 질서의 주인이 되는 법이지." },
    },
  },
  [pair_key("황보숭", "마속")] = {
    title = "전장의 산전수전 노장이 병법에 심취한 젊은 참모에게 남긴 당부",
    lines = {
      { speaker = "황보숭", text = "글 속의 이치도 흙과 빗물을 직접 밟아 보아야 제 색을 찾는 법이라네." },
      { speaker = "마속", text = "귀한 말씀을 잊지 않고 현장의 발걸음부터 차분히 챙기겠습니다." },
    },
  },
  [pair_key("황보숭", "맹획")] = {
    title = "도성의 엄정한 원로와 남중의 호방한 수령이 나눈 신의와 포용",
    lines = {
      { speaker = "황보숭", text = "거친 땅의 사내들이라도 공정한 약속 앞에서는 마음을 열기 마련이오." },
      { speaker = "맹획", text = "허세 없이 곧게 말하는 어르신이라면 남중에서도 기꺼이 맞이하겠소." },
    },
  },
  [pair_key("황보숭", "문추")] = {
    title = "원칙으로 다진 진영의 노장과 거침없는 북방 맹장의 묵직한 대조",
    lines = {
      { speaker = "황보숭", text = "돌격의 기세만큼이나 흔들리지 않는 대오를 유지할 인내가 필요하네." },
      { speaker = "문추", text = "내 창끝이 멈추지 않는 한 적의 전열은 먼저 갈라지고 말 것이오." },
    },
  },
  [pair_key("황보숭", "반장")] = {
    title = "엄정한 원로 장수와 날랜 강동 포박 장수가 나눈 규율과 담력",
    lines = {
      { speaker = "황보숭", text = "재빠른 공을 세우는 일보다 끝까지 군율을 지키는 일이 더 무겁소." },
      { speaker = "반장", text = "어르신의 호된 당부를 새기며 맡은 전선을 단단히 지켜 내겠습니다." },
    },
  },
  [pair_key("원소", "위연")] = {
    title = "명문의 위엄을 세우는 기주 주군과 과감한 돌파를 외치는 맹장",
    lines = {
      { speaker = "원소", text = "큰 군대를 거느릴 때는 한 장수의 혈기보다 전체의 조화가 먼저라네." },
      { speaker = "위연", text = "좋은 틈을 보고도 망설이는 사이 적의 성문은 다시 닫히고 맙니다." },
    },
  },
  [pair_key("원소", "유기")] = {
    title = "천하의 인재를 모으는 하북 주군과 강하를 조용히 지킨 종실의 문답",
    lines = {
      { speaker = "원소", text = "명문의 뜻을 잇는 일은 곧 사방의 흩어진 명성을 하나로 묶는 것이지." },
      { speaker = "유기", text = "거창한 이름보다 백성이 안심하고 잠들 수 있는 하루가 먼저입니다." },
    },
  },
  [pair_key("원소", "유언")] = {
    title = "중원을 바라본 기주 목과 촉의 험지를 택한 익주 목의 다른 시선",
    lines = {
      { speaker = "원소", text = "하북의 넉넉한 창고와 병마라면 이제 도성의 질서를 바로 세울 만하오." },
      { speaker = "유언", text = "외부의 풍랑이 거셀수록 험한 산세 뒤에서 먼저 뿌리를 내려야 합니다." },
    },
  },
  [pair_key("원소", "유장")] = {
    title = "수많은 의론의 원소와 온순한 수성의 유장이 나눈 통치의 근심",
    lines = {
      { speaker = "원소", text = "큰 가문을 이끄는 자리는 늘 여러 사람의 기대를 어깨에 짊어지는 법이오." },
      { speaker = "유장", text = "저는 그저 익주 백성이 전란에 휘말리지 않기를 바랄 뿐입니다." },
    },
  },
  [pair_key("원소", "이각")] = {
    title = "명문의 격식을 중시하는 기주 목과 거친 서량 무장의 팽팽한 기류",
    lines = {
      { speaker = "원소", text = "조정의 예법과 질서를 가벼이 여기면 천하의 인심이 등을 돌리오." },
      { speaker = "이각", text = "종이 위의 법도보다 성문 앞의 창끝이 먼저 힘을 쓰는 세상이오." },
    },
  },
  [pair_key("원소", "이엄")] = {
    title = "대군을 부리는 원소와 강가 창고의 출납을 틀어쥔 이엄의 보급론",
    lines = {
      { speaker = "원소", text = "기주의 곡창이 넉넉하니 원정의 길이가 길어져도 걱정은 덜하네." },
      { speaker = "이엄", text = "창고 안의 쌀과 전선에 닿는 쌀의 차이를 매번 따져 두어야 합니다." },
    },
  },
  [pair_key("원소", "장각")] = {
    title = "사세삼공의 가문과 굶주린 백성을 모은 태평도 수령의 마주침",
    lines = {
      { speaker = "원소", text = "난동으로 세상의 질서를 흔드는 일은 결코 하늘의 뜻이 아닐 것이오." },
      { speaker = "장각", text = "백성의 굶주림을 오래 외면한 조정의 허물부터 먼저 돌아보십시오." },
    },
  },
  [pair_key("원소", "장굉")] = {
    title = "하북의 명사들을 품은 원소와 강동 문치의 기틀을 다진 장굉",
    lines = {
      { speaker = "원소", text = "인재가 모인 곳에 큰 뜻이 서고, 큰 뜻 위에 새 시대가 열리는 법이지." },
      { speaker = "장굉", text = "그 인재의 목소리를 한 방향으로 모으는 결단이 더욱 귀할 따름입니다." },
    },
  },
  [pair_key("원소", "장소")] = {
    title = "호방한 위세의 기주 주군과 검소한 강동 재상이 맞댄 예산관",
    lines = {
      { speaker = "원소", text = "큰 나라의 체통을 세우려면 접빈과 의전에도 넉넉함이 있어야 하오." },
      { speaker = "장소", text = "위엄은 겉의 치장이 아니라 채워진 곳간과 백성의 신뢰에서 나옵니다." },
    },
  },
  [pair_key("원소", "장수")] = {
    title = "대군을 거느린 명문의 주군과 야습으로 이름을 알린 북방 창수의 조우",
    lines = {
      { speaker = "원소", text = "적은 병력으로 강대한 적의 등 뒤를 찌른 담력이 여간 아니더군." },
      { speaker = "장수", text = "수적 열세일수록 방심한 밤을 노리는 것이 가장 현실적인 길이지요." },
    },
  },
  [pair_key("장포", "초선")] = {
    title = "뜨거운 젊은 무장과 도성의 흐름을 읽던 지혜가 나눈 결단의 뜻",
    lines = {
      { speaker = "장포", text = "저희 무인은 창끝을 겨눌 곳만 분명하면 두려워할 것이 없습니다." },
      { speaker = "초선", text = "보이지 않는 곳의 조용한 수고가 있어 전선의 길도 열리는 법이지요." },
    },
  },
  [pair_key("장포", "축융")] = {
    title = "선대의 기백을 이은 촉의 장포와 남중의 불꽃 축융의 호쾌한 조우",
    lines = {
      { speaker = "장포", text = "험한 산세를 오르내리는 비도 솜씨가 대단하오. 한 수 배우고 싶구려." },
      { speaker = "축융", text = "기개 넘치는 젊은 장수를 만나니 남중의 바람도 한결 시원하구려." },
    },
  },
  [pair_key("장포", "태사자")] = {
    title = "창을 든 젊은 선봉장과 신궁의 명장이 나눈 기백과 호흡",
    lines = {
      { speaker = "장포", text = "화살이 앞을 열어 주면 제가 단숨에 적진을 뚫어 놓겠습니다." },
      { speaker = "태사자", text = "앞줄의 호기와 뒤줄의 정밀한 시위가 맞물릴 때 승부는 기울지." },
    },
  },
  [pair_key("장포", "하후돈")] = {
    title = "패기 넘치는 젊은 촉장과 군율의 원로 위장이 마주한 전열",
    lines = {
      { speaker = "장포", text = "어르신의 엄한 병영 기강만큼은 적장이라도 인정하지 않을 수 없습니다." },
      { speaker = "하후돈", text = "그대의 기세에 절제까지 더해진다면 결코 가벼운 상대가 아니겠군." },
    },
  },
  [pair_key("장포", "한수")] = {
    title = "촉한의 젊은 선봉과 서량 벌판을 누빈 노장의 바람 같은 문답",
    lines = {
      { speaker = "장포", text = "거친 벌판에서 끝까지 살아남은 비결이 무엇인지 듣고 싶습니다." },
      { speaker = "한수", text = "달릴 때와 멈출 때를 가릴 줄 아는 눈이 가장 오랜 갑옷이라네." },
    },
  },
  [pair_key("장포", "화흠")] = {
    title = "불같은 무장의 기개와 정중한 조정 원로의 법도가 만난 문무의 밤",
    lines = {
      { speaker = "장포", text = "전장에서 피를 닦는 일도 조정의 문서와 질서가 받쳐 주어야 하더군요." },
      { speaker = "화흠", text = "용맹을 바른 법도 안에 담아 두는 장수가 나라를 오래 지켜 줍니다." },
    },
  },
  [pair_key("장포", "가후")] = {
    title = "앞만 보고 달리는 장포와 판의 이면을 꿰뚫는 가후의 서늘한 대화",
    lines = {
      { speaker = "장포", text = "적이 도망치는 순간이라면 끝까지 쫓아 매듭을 지어야 하지 않습니까." },
      { speaker = "가후", text = "쫓기는 자의 등 뒤에 매복이 없다는 보장이 설 때 비로소 칼을 드시오." },
    },
  },
  [pair_key("장포", "간옹")] = {
    title = "긴장된 젊은 선봉장과 유쾌한 원로 사신이 나눈 숨고르기의 지혜",
    lines = {
      { speaker = "장포", text = "선배는 어째서 급한 출병 전에도 그리 느긋하게 웃을 수 있으십니까." },
      { speaker = "간옹", text = "어깨의 힘을 빼야 병사의 얼굴도 보이고 적의 빈틈도 보이는 법이네." },
    },
  },
  [pair_key("장포", "괴량")] = {
    title = "용맹한 촉장과 신의의 형주 모사가 나눈 민심과 전공의 무게",
    lines = {
      { speaker = "장포", text = "싸워서 이기는 일만큼 백성의 마음을 얻는 일도 중요함을 배우고 있습니다." },
      { speaker = "괴량", text = "칼끝을 거둔 뒤 백성이 먼저 웃어 줄 때 비로소 온전한 승리가 되지요." },
    },
  },
  [pair_key("장포", "노식")] = {
    title = "뜨거운 기개의 후배 무장이 곧은 대학자에게 받은 맑은 가르침",
    lines = {
      { speaker = "장포", text = "부끄럽지 않은 장수로 남으려면 무엇을 가장 먼저 지켜야 합니까." },
      { speaker = "노식", text = "승리의 크기보다 의리의 무게를 먼저 저울질하면 길을 잃지 않는다네." },
    },
  },
  [pair_key("손건", "악진")] = {
    title = "화평의 다리를 놓는 사신과 가장 먼저 사다리를 오르는 선봉장",
    lines = {
      { speaker = "손건", text = "서로 마음을 터놓으면 칼끝을 맞대지 않고도 얻을 평안이 있습니다." },
      { speaker = "악진", text = "그대의 성실한 전언 덕분에 양쪽 병사들의 시름도 한결 덜어지겠군요." },
    },
  },
  [pair_key("손건", "안량")] = {
    title = "온화한 말씨의 외교관과 거침없는 북방 맹장이 나눈 신의의 뜻",
    lines = {
      { speaker = "손건", text = "강한 장수일수록 지키겠다고 한 약속의 무게도 더욱 큰 법입니다." },
      { speaker = "안량", text = "겉치레 없이 곧게 말을 건네는 사신이라면 끝까지 들어 줄 만하오." },
    },
  },
  [pair_key("손건", "양수")] = {
    title = "성실한 서찰의 사신과 행간을 꿰뚫어 보는 재사의 조용한 교류",
    lines = {
      { speaker = "손건", text = "꾸미지 않고 솔직하게 적힌 글이 결국 가장 오래 신뢰를 얻습니다." },
      { speaker = "양수", text = "그 담백한 문장 속에 오히려 깊은 배려가 스며 있는 듯하군요." },
    },
  },
  [pair_key("손건", "엄안")] = {
    title = "부드러운 화법의 손건과 바위 같은 절개의 엄안이 나눈 공경",
    lines = {
      { speaker = "손건", text = "익주 백성과 장수를 아끼시는 어르신의 뜻은 멀리까지 전해집니다." },
      { speaker = "엄안", text = "예의를 잃지 않고 찾아온 사신에게는 나 역시 문을 열어 맞아야지." },
    },
  },
  [pair_key("손건", "여몽")] = {
    title = "신의를 앞세우는 사신과 물길의 균형을 쥔 강동 지장의 회담",
    lines = {
      { speaker = "손건", text = "서로의 믿음을 잃지 않는 동맹이라야 큰 바람 앞에서도 버텨 냅니다." },
      { speaker = "여몽", text = "그 믿음이 깨지지 않도록 물길의 질서와 방비를 단단히 챙겨 두겠소." },
    },
  },
  [pair_key("손건", "여포")] = {
    title = "온화한 외교의 손건과 거친 무쌍의 여포가 마주한 약속의 무게",
    lines = {
      { speaker = "손건", text = "천하제일의 무용이라도 신의가 빠지면 결국 곁에 남는 벗이 드뭅니다." },
      { speaker = "여포", text = "그대의 곧은 눈빛을 보니 빈말을 하러 온 사신은 아니구려." },
    },
  },
  [pair_key("손건", "오의")] = {
    title = "먼 길을 오간 사신과 익주의 화합을 다져 온 원로의 따뜻한 대화",
    lines = {
      { speaker = "손건", text = "성안 사람들의 얼굴이 한결 평온해진 것은 어르신의 조율 덕분입니다." },
      { speaker = "오의", text = "이웃과의 신뢰를 이어 주시는 사신의 노고 역시 결코 가볍지 않지요." },
    },
  },
  [pair_key("손건", "왕랑")] = {
    title = "성실한 화평의 사신과 명쾌한 변설의 조정 원로가 나눈 설득론",
    lines = {
      { speaker = "손건", text = "이기는 말보다 듣는 이의 마음을 여는 말이 더 멀리 가는 법입니다." },
      { speaker = "왕랑", text = "온화한 태도 속에 흔들리지 않는 진심이 담겨 있으니 반박하기 어렵군." },
    },
  },
  [pair_key("손건", "우금")] = {
    title = "유연한 외교관과 엄정한 법도의 장수가 확인한 약속과 규율",
    lines = {
      { speaker = "손건", text = "통행 절차가 이토록 분명하니 사절단도 안심하고 드나들 수 있습니다." },
      { speaker = "우금", text = "지킬 것을 지키는 사신이라면 군영에서도 마땅히 예우하는 법이지요." },
    },
  },
  [pair_key("손건", "장소")] = {
    title = "교섭의 문턱을 낮추는 사신과 곳간의 기강을 지키는 원로의 조우",
    lines = {
      { speaker = "손건", text = "접빈의 품격과 나라의 신의는 작은 성의에서부터 시작된다고 봅니다." },
      { speaker = "장소", text = "허세를 줄이되 꼭 필요한 예법은 챙기는 것이야말로 바른 길이지요." },
    },
  },
  [pair_key("종회", "주창")] = {
    title = "예리한 계산의 젊은 지휘관과 우직한 호위장의 다른 신념",
    lines = {
      { speaker = "종회", text = "이길 수 있는 지름길을 두고 굳이 험한 길을 고집할 까닭이 없소." },
      { speaker = "주창", text = "곧은 길이라면 조금 멀더라도 부끄럼 없이 걸어갈 뿐입니다." },
    },
  },
  [pair_key("종회", "진군")] = {
    title = "대담한 야심의 종회와 반듯한 법제의 원로 진군이 나눈 균형",
    lines = {
      { speaker = "종회", text = "낡은 격식이 때로 뛰어난 인재의 날개를 묶어 두곤 하지 않습니까." },
      { speaker = "진군", text = "그 날개가 나라 전체를 흔들지 않도록 붙잡아 주는 것이 제도라네." },
    },
  },
  [pair_key("종회", "채모")] = {
    title = "육상의 우회로를 그리는 종회와 장강 물길을 쥔 채모의 수읽기",
    lines = {
      { speaker = "종회", text = "큰 강을 건너는 길목만 열어 준다면 내륙의 판도 금세 흔들리겠군." },
      { speaker = "채모", text = "물 위의 닻을 쉽게 내어 줄 만큼 형주 수군이 허술하진 않지요." },
    },
  },
  [pair_key("종회", "채옹")] = {
    title = "재능을 뽐내는 젊은 지휘관과 기록의 품격을 지킨 대학자의 대화",
    lines = {
      { speaker = "종회", text = "이기는 장수의 이름은 결국 역사가 가장 먼저 적어 주는 법이지요." },
      { speaker = "채옹", text = "이름의 길이보다 그 뒤에 남는 덕망의 무게가 더 오래가는 법이라네." },
    },
  },
  [pair_key("종회", "축융")] = {
    title = "치밀한 도성 출신 지휘관과 남중의 거센 여장수가 나눈 기세",
    lines = {
      { speaker = "종회", text = "험한 밀림이라도 지도를 들고 살피면 결국 돌파구가 보이더군." },
      { speaker = "축융", text = "종이 위 지도가 젖은 계곡 바람까지 다 그려 주진 못할 것이오." },
    },
  },
  [pair_key("종회", "감택")] = {
    title = "과감한 전략의 종회와 정확한 셈법의 학사 감택이 나눈 보급론",
    lines = {
      { speaker = "종회", text = "기회가 열렸을 때 보급 수레가 조금 늦는다고 멈출 순 없지 않소." },
      { speaker = "감택", text = "숫자가 뒷받침되지 않는 속도는 결국 험한 고개에서 발목을 잡힙니다." },
    },
  },
  [pair_key("종회", "공융")] = {
    title = "날카로운 후대의 모략가와 명분과 예법을 중시한 원로의 설전",
    lines = {
      { speaker = "종회", text = "명분만으로 적의 성문이 열리던 시절은 이미 오래전에 지났습니다." },
      { speaker = "공융", text = "그렇다 해도 예법을 버린 승리는 결국 다음 난세를 부를 뿐이지." },
    },
  },
  [pair_key("종회", "곽사")] = {
    title = "치밀한 돌파를 노리는 종회와 거친 서량의 곽사가 나눈 힘과 꾀",
    lines = {
      { speaker = "종회", text = "거친 돌격만 반복하다가는 결국 적의 그물에 스스로 걸리고 마오." },
      { speaker = "곽사", text = "그물을 찢을 만큼 묵직한 창끝이라면 잔꾀 따윈 필요 없지." },
    },
  },
  [pair_key("종회", "괴량")] = {
    title = "빠른 야심의 지휘관과 신의를 중시하는 형주 모사의 조용한 대조",
    lines = {
      { speaker = "종회", text = "성안을 손에 쥐면 민심이야 차차 따라오기 마련 아니겠습니까." },
      { speaker = "괴량", text = "먼저 마음을 얻지 못한 성은 바람이 바뀌는 날 가장 먼저 열립니다." },
    },
  },
  [pair_key("종회", "괴월")] = {
    title = "두 예리한 전략가가 형주의 판을 내려다보며 주고받은 저울질",
    lines = {
      { speaker = "종회", text = "움직일 틈이 보일 때 주저 없이 칼을 꽂아야 승부가 빨리 끝납니다." },
      { speaker = "괴월", text = "힘을 숨기고 형세가 기울 때까지 기다리는 쪽이 덜 다치는 법이지요." },
    },
  },
  [pair_key("반장", "비의")] = {
    title = "거친 야전의 추적자와 여유로운 조정의 재사가 나눈 규율론",
    lines = {
      { speaker = "반장", text = "적의 퇴로를 끊는 일에는 한순간의 망설임도 끼어들 틈이 없소." },
      { speaker = "비의", text = "날랜 실행력 위에 너그러운 판단을 얹으면 공적이 더욱 오래 남지요." },
    },
  },
  [pair_key("반장", "손견")] = {
    title = "강동의 거친 매복 장수와 불꽃 같은 맹호가 나눈 선봉의 기개",
    lines = {
      { speaker = "반장", text = "어르신의 호령을 따라 강을 건넌 날부터 두려움을 잊었습니다." },
      { speaker = "손견", text = "날랜 손으로 적의 목줄을 잡을 줄 아는 장수는 언제나 귀한 법이지." },
    },
  },
  [pair_key("반장", "순유")] = {
    title = "빠른 포박의 반장과 말수 없는 참모 순유가 맞춘 기습의 박자",
    lines = {
      { speaker = "반장", text = "어느 길목에 그물을 쳐야 가장 굵은 고기가 걸릴지 짚어 주십시오." },
      { speaker = "순유", text = "보급 수레가 느려지는 강가 고개라면 그대의 매복이 빛을 발하겠지요." },
    },
  },
  [pair_key("반장", "안량")] = {
    title = "날랜 강동의 반장과 거센 하북의 안량이 마주한 힘과 속도",
    lines = {
      { speaker = "반장", text = "정면의 기세가 클수록 옆구리에서 올가미를 던질 자리도 넓어지는 법이지." },
      { speaker = "안량", text = "비겁한 매복 따위가 내 창끝의 정면 돌파를 멈추진 못할 것이오." },
    },
  },
  [pair_key("반장", "여포")] = {
    title = "퇴로를 조이는 강동의 추적자와 무쌍의 여포가 나눈 팽팽한 기류",
    lines = {
      { speaker = "반장", text = "적토마라도 좁은 협곡과 깊은 도랑 앞에서는 발걸음이 묶이겠군요." },
      { speaker = "여포", text = "그따위 그물로 나를 가둘 수 있다면 어디 한번 시험해 보라지." },
    },
  },
  [pair_key("반장", "오의")] = {
    title = "거친 강동 장수와 익주의 점잖은 원로가 나눈 질서와 전공",
    lines = {
      { speaker = "반장", text = "싸움이 끝나면 곧장 전리품을 챙겨 병사들과 나누는 게 제 방식이오." },
      { speaker = "오의", text = "병사의 마음을 잡는 일도 귀하나 성안의 규율 또한 가볍지 않지요." },
    },
  },
  [pair_key("반장", "왕랑")] = {
    title = "날랜 야전 장수와 명쾌한 언변의 조정 원로가 마주한 설전",
    lines = {
      { speaker = "반장", text = "말로 사람을 묶는 솜씨도 제가 적장을 붙잡는 일 못지않군요." },
      { speaker = "왕랑", text = "창과 붓은 쓰임이 달라도 결국 나라의 질서를 세우는 두 손이라네." },
    },
  },
  [pair_key("반장", "우금")] = {
    title = "거친 야전의 반장과 엄정한 법도의 우금이 확인한 군율의 선",
    lines = {
      { speaker = "반장", text = "전장의 숨이 가쁜데 일일이 법규를 따지다 보면 적을 놓치기 십상이지." },
      { speaker = "우금", text = "그 선을 넘은 승리야말로 병영 전체를 무너뜨리는 첫 균열입니다." },
    },
  },
  [pair_key("반장", "원술")] = {
    title = "실속 있는 포박을 노리는 장수와 화려한 회남 주군의 다른 셈법",
    lines = {
      { speaker = "반장", text = "비단 깃발이 화려해도 결국 적장의 목을 쥐는 쪽이 이기는 법이오." },
      { speaker = "원술", text = "큰 위세를 갖추어야 사방의 호걸들도 제 스스로 고개를 숙이는 법이지." },
    },
  },
  [pair_key("반장", "유기")] = {
    title = "거센 강변 추적자와 조용한 강하의 수호자가 나눈 안위의 대화",
    lines = {
      { speaker = "반장", text = "제가 바깥 물길을 단단히 막아 둘 테니 안쪽 백성은 염려 마십시오." },
      { speaker = "유기", text = "성실히 강변을 지켜 주는 장수가 있어 고을의 밤이 한결 고요합니다." },
    },
  },
  [pair_key("전위", "전풍")] = {
    title = "막사 앞 철벽 호위와 곧은 직언의 모사가 나눈 충성의 두 얼굴",
    lines = {
      { speaker = "전위", text = "어려운 말은 잘 모르지만 주군께 해가 되는 칼날은 제가 막습니다." },
      { speaker = "전풍", text = "앞에서 칼을 막는 이가 있다면 안에서 그릇된 길을 막는 이도 있어야지요." },
    },
  },
  [pair_key("전위", "제갈근")] = {
    title = "묵직한 호위 무장과 온화한 강동 외교관이 마주한 막사의 문턱",
    lines = {
      { speaker = "전위", text = "허가 없는 발걸음이라면 사신이라도 안으로 들일 수 없습니다." },
      { speaker = "제갈근", text = "예법과 절차가 이토록 단단하니 오히려 믿고 문서를 건넬 만하군요." },
    },
  },
  [pair_key("전위", "조식")] = {
    title = "쌍극을 쥔 호위장과 시를 읊는 젊은 공자가 나눈 고요한 밤",
    lines = {
      { speaker = "전위", text = "공자께서 글에 몰두하시는 동안 문밖의 어둠은 제가 지켜 두겠습니다." },
      { speaker = "조식", text = "그 무거운 발걸음 덕분에 성안의 밤이 참 든든하게 느껴집니다." },
    },
  },
  [pair_key("전위", "조인")] = {
    title = "막사의 방패 전위와 번성의 철벽 조인이 확인한 호위의 원칙",
    lines = {
      { speaker = "전위", text = "맡은 자리에서 한 걸음도 비켜서지 않으면 적은 스스로 물러납니다." },
      { speaker = "조인", text = "지키는 마음의 단단함이야말로 어떤 철갑보다 두꺼운 방패이지요." },
    },
  },
  [pair_key("전위", "조창")] = {
    title = "말수 적은 철벽 호위와 기세 넘치는 황금빛 기병장의 문답",
    lines = {
      { speaker = "전위", text = "밖으로 달려 나가는 일도 귀하나 주군 등 뒤를 지키는 일도 무겁습니다." },
      { speaker = "조창", text = "그대가 뒤에 버티고 있으니 나도 마음 놓고 앞줄을 뚫을 수 있지." },
    },
  },
  [pair_key("전위", "진궁")] = {
    title = "어둠 속 쌍극의 경계와 밤안개 기습을 노리는 책사의 팽팽한 시선",
    lines = {
      { speaker = "전위", text = "아무리 빠른 기습이라도 이 문앞을 지나가려면 제 쌍극을 넘어야 합니다." },
      { speaker = "진궁", text = "빈틈없는 문지기가 서 있으니 돌아가는 길부터 먼저 찾아야겠군." },
    },
  },
  [pair_key("전위", "한당")] = {
    title = "성문 앞 호위의 전위와 강변 포구의 노장 한당이 나눈 성실함",
    lines = {
      { speaker = "전위", text = "오랜 세월 같은 자리에서 묵묵히 닻을 지키는 일이 쉽지 않지요." },
      { speaker = "한당", text = "바람이 거세도 자리를 비우지 않는 것이 우리 같은 무인의 본분이지." },
    },
  },
  [pair_key("전위", "한수")] = {
    title = "묵묵한 북방 호위와 거친 서량 벌판의 맹장이 마주한 기세",
    lines = {
      { speaker = "전위", text = "눈빛에 거침이 없으나 막사 안으로 향하는 발걸음은 멈추셔야 합니다." },
      { speaker = "한수", text = "허허, 말수가 적어도 기세가 묵직하군. 좋은 문지기를 두었구려." },
    },
  },
  [pair_key("전위", "화타")] = {
    title = "지친 기색을 감추는 호위장과 맥을 짚는 명의의 조용한 권고",
    lines = {
      { speaker = "전위", text = "팔이 뻐근해도 쌍극의 무게를 놓을 수는 없는 노릇입니다." },
      { speaker = "화타", text = "몸이 먼저 꺾이면 주군을 지킬 날도 그만큼 짧아지는 법입니다." },
    },
  },
  [pair_key("전위", "화흠")] = {
    title = "단순하고 굳건한 호위 무장과 정갈한 법도의 원로가 나눈 질서",
    lines = {
      { speaker = "전위", text = "출입 패찰이 분명하면 누구라도 공평하게 막아설 수 있습니다." },
      { speaker = "화흠", text = "문밖의 칼과 안쪽의 법도가 같은 방향을 볼 때 조정도 평안해지지요." },
    },
  },
  [pair_key("노숙", "노식")] = {
    title = "대국의 균형을 그린 대도독과 곧은 스승이 나눈 도리와 신의",
    lines = {
      { speaker = "노숙", text = "눈앞의 작은 이득보다 멀리 내다보는 신의가 나라를 오래 지켜 줍니다." },
      { speaker = "노식", text = "곧은 뿌리 위에 세운 화친이라야 거친 바람에도 꺾이지 않는 법이라네." },
    },
  },
  [pair_key("노숙", "도겸")] = {
    title = "강동의 너그러운 전략가와 서주의 온화한 노태수가 나눈 안민의 뜻",
    lines = {
      { speaker = "노숙", text = "백성이 농사를 이어 갈 땅이 남아야 군대도 다시 일어설 수 있습니다." },
      { speaker = "도겸", text = "서로 돕는 우호가 이어진다면 서주의 평온도 조금은 길어지겠지요." },
    },
  },
  [pair_key("노숙", "동윤")] = {
    title = "포용의 대도독과 강직한 촉의 간언자가 맞춘 동맹의 예법",
    lines = {
      { speaker = "노숙", text = "서로 거슬리는 점까지 품어 주어야 큰 동맹이 오래 버텨 냅니다." },
      { speaker = "동윤", text = "그 포용이 맑은 원칙 위에 설 때 비로소 흔들리지 않는 신뢰가 되지요." },
    },
  },
  [pair_key("노숙", "동탁")] = {
    title = "신의와 균형의 노숙과 철기 위압의 동탁이 마주한 천하의 저울",
    lines = {
      { speaker = "노숙", text = "두려움으로 묶은 천하는 첫 균열이 생기는 날 통째로 무너집니다." },
      { speaker = "동탁", text = "힘을 쥐어 보지 못한 선비들의 한가한 소리일 따름이지." },
    },
  },
  [pair_key("노숙", "등애")] = {
    title = "외교로 숨통을 여는 노숙과 험로를 개척하는 등애의 시선 교차",
    lines = {
      { speaker = "노숙", text = "칼을 덜 뽑고도 얻을 수 있는 길이 있다면 먼저 그 문을 두드려야지요." },
      { speaker = "등애", text = "허나 적이 스스로 물러나지 않을 때는 험한 산을 넘을 준비도 필요합니다." },
    },
  },
  [pair_key("노숙", "마량")] = {
    title = "촉과 오의 두 온화한 외교가가 강변 찻자리에서 확인한 우호",
    lines = {
      { speaker = "노숙", text = "동맹의 매듭은 서찰의 화사한 글귀가 아니라 정직한 실행에서 굳습니다." },
      { speaker = "마량", text = "양쪽 백성이 함께 숨을 고를 수 있다면 이 찻잔의 의미도 깊어지겠지요." },
    },
  },
  [pair_key("노숙", "마속")] = {
    title = "큰 판을 조용히 짜는 대도독과 책 속 지략을 즐기는 젊은 참모",
    lines = {
      { speaker = "노숙", text = "적의 마음을 흔드는 꾀도 아군의 믿음을 다치지 않는 선에서 써야 하오." },
      { speaker = "마속", text = "어르신의 너른 안목을 본받아 큰 흐름부터 먼저 살피겠습니다." },
    },
  },
  [pair_key("노숙", "맹획")] = {
    title = "강동의 포용의 손길과 남중의 호방한 수령이 나눈 신의의 약속",
    lines = {
      { speaker = "노숙", text = "억지로 꺾는 정벌보다 서로 믿고 오가는 교역이 훨씬 값진 법입니다." },
      { speaker = "맹획", text = "진심으로 예를 갖추는 벗이라면 남중의 길도 기꺼이 열어 드리겠소." },
    },
  },
  [pair_key("노숙", "문추")] = {
    title = "대국을 보는 문사의 여유와 거침없는 북방 맹장의 단호한 기세",
    lines = {
      { speaker = "노숙", text = "앞줄의 승리가 길어지려면 뒤에서 힘을 모을 시간이 필요합니다." },
      { speaker = "문추", text = "칼을 뽑아 놓고 망설이는 일만큼 멍청한 노릇도 없는 법이지." },
    },
  },
  [pair_key("노숙", "법정")] = {
    title = "온화한 균형론의 노숙과 과감한 기책의 법정이 맞댄 전략관",
    lines = {
      { speaker = "노숙", text = "서로 숨 돌릴 여지를 남겨 두어야 다음 판에서도 손을 잡을 수 있소." },
      { speaker = "법정", text = "허나 천하가 움직일 때는 과감히 칼자루를 움켜쥐어야 승산이 서지요." },
    },
  },
  [pair_key("이각", "이엄")] = {
    title = "거친 병영의 호령과 까다로운 군수 규율이 맞부딪힌 군막의 신경전",
    lines = {
      { speaker = "이각", text = "군량 수레가 늦으면 말 따윈 필요 없고 목부터 내놓는 게 내 법도다." },
      { speaker = "이엄", text = "장부가 엉망인 채로 다그치기만 하면 병참선은 하루 만에 끊어지오." },
    },
  },
  [pair_key("이각", "장굉")] = {
    title = "서량의 거센 칼날과 강동의 온후한 문필가가 마주한 살벌한 회동",
    lines = {
      { speaker = "이각", text = "붓끝으로 글귀나 다듬는 선비가 병마의 거친 숨결을 어찌 알겠느냐." },
      { speaker = "장굉", text = "칼로 세운 권세도 백성의 마음을 얻는 글과 법이 없으면 오래 못 가오." },
    },
  },
  [pair_key("이각", "장소")] = {
    title = "거침없는 무인의 협박과 강직한 원로의 꼿꼿한 예법이 부딪힌 자리",
    lines = {
      { speaker = "이각", text = "영감의 잔소리가 길어지면 내 부하들 창끝이 먼저 대답할 수도 있소." },
      { speaker = "장소", text = "창끝이 두려워 도리를 접는다면 그날로 조정의 기둥은 무너지는 법이오." },
    },
  },
  [pair_key("이각", "장익")] = {
    title = "난폭한 수령의 기세와 묵직한 보병 장수의 냉정한 버팀",
    lines = {
      { speaker = "이각", text = "눈치 보지 말고 당장 앞줄로 뛰어나가 적진을 짓밟아 버려라." },
      { speaker = "장익", text = "방패 대열과 퇴로도 살피지 않은 돌격은 병사들만 헛되이 잃을 뿐이오." },
    },
  },
  [pair_key("이각", "정욱")] = {
    title = "거친 약탈자의 협박과 얼음처럼 차가운 모사의 응수",
    lines = {
      { speaker = "이각", text = "내 칼 앞에서도 표정 하나 안 바뀌는 걸 보니 꽤 간이 큰 양반이로군." },
      { speaker = "정욱", text = "허세에 흔들리는 사람은 계략을 짤 자격도 없고 오래 살지도 못하오." },
    },
  },
  [pair_key("이각", "제갈각")] = {
    title = "무모한 완력의 큰소리와 오만한 젊은 재사의 날카로운 조소",
    lines = {
      { speaker = "이각", text = "애송이가 말재주만 믿고 전장의 피비린내를 우습게 보는 모양이구나." },
      { speaker = "제갈각", text = "무턱대고 소리만 지르는 장수는 판 위에서 가장 먼저 잡히는 말이오." },
    },
  },
  [pair_key("이각", "조비")] = {
    title = "서량의 거친 권신과 서늘한 위왕의 후계자가 나눈 불쾌한 대면",
    lines = {
      { speaker = "이각", text = "천자를 끼고 있다고 해서 힘없는 서생이 천하를 쥔 건 아니지 않소." },
      { speaker = "조비", text = "법도와 격식을 모르는 칼은 결국 제 주인의 목을 가장 먼저 겨누게 되오." },
    },
  },
  [pair_key("이각", "조홍")] = {
    title = "거친 서량 기병과 날랜 위군 맹장이 말머리를 맞댄 신경전",
    lines = {
      { speaker = "이각", text = "네놈의 갑옷이 아무리 번쩍여도 내 철기 앞에서는 쇳조각에 불과하다." },
      { speaker = "조홍", text = "입으로만 뽐내지 말고 다음 들판에서 말 달려 승부를 가려 보시지!" },
    },
  },
  [pair_key("이각", "주태")] = {
    title = "요란한 호령의 이각과 말없이 칼자루를 쥔 주태의 정적",
    lines = {
      { speaker = "이각", text = "흉터투성이로 벙어리처럼 서 있지 말고 한마디라도 내뱉어 보아라." },
      { speaker = "주태", text = "주군을 막아설 때 외에는 쓸데없는 말을 아끼는 편이오." },
    },
  },
  [pair_key("이각", "진군")] = {
    title = "무법의 병영과 구품의 질서를 세우려는 문신의 팽팽한 거리",
    lines = {
      { speaker = "이각", text = "조정의 법전 따위는 불쏘시개로 써도 이 난세에서는 아무 짝에도 못 써." },
      { speaker = "진군", text = "질서를 불태운 자리에는 늘 배신과 약탈만 남아 스스로를 태울 뿐이오." },
    },
  },
  [pair_key("가규", "가후")] = {
    title = "둔전과 수로를 다듬는 실무 장수와 속내를 숨긴 노모사의 차분한 대화",
    lines = {
      { speaker = "가규", text = "장강으로 이어질 물길은 미리 파 두지 않으면 큰 싸움 때 발목을 잡히오." },
      { speaker = "가후", text = "남들이 칼끝만 바라볼 때 흙길과 배삯을 살피는 분이 진정한 버팀목이지요." },
    },
  },
  [pair_key("가규", "공융")] = {
    title = "성실한 변방 태수와 명망 높은 북해 선비가 나눈 지방 치세론",
    lines = {
      { speaker = "가규", text = "고을을 살리려면 글귀를 읊는 시간만큼 제방 둑을 걷는 시간도 필요하오." },
      { speaker = "공융", text = "맞소. 다만 예법과 학문이 바로 서야 백성들의 고된 땀도 빛을 보는 법이지." },
    },
  },
  [pair_key("가규", "곽사")] = {
    title = "묵직한 지방 수비관과 난폭한 서량 두목이 마주한 서늘한 경계",
    lines = {
      { speaker = "가규", text = "내 고을 창고에 손을 대면 농기구를 든 백성들까지 창을 들고 나설 것이오." },
      { speaker = "곽사", text = "고집 센 태수 양반이군. 제 목숨값보다 곡식 가마니가 더 소중한 모양이야." },
    },
  },
  [pair_key("가규", "도겸")] = {
    title = "실무를 중시하는 두 지방관이 마주 앉아 걱정한 서주의 민생",
    lines = {
      { speaker = "가규", text = "피난민이 늘수록 우물과 곡창 관리표를 일찍 손보아야 소란을 막을 수 있소." },
      { speaker = "도겸", text = "부족한 힘이지만 성문을 열어 둔 이상 한 사람도 굶기지 않고 싶구려." },
    },
  },
  [pair_key("가규", "사마소")] = {
    title = "노련한 주군 보좌관과 야심을 감춘 젊은 권력자가 나눈 군수 문답",
    lines = {
      { speaker = "가규", text = "병마를 움직이는 법은 늘 한 걸음 앞의 보급선과 퇴로에서 판가름 나지요." },
      { speaker = "사마소", text = "어르신의 신중함을 배워 두면 큰 판을 짤 때도 흔들림이 적을 듯합니다." },
    },
  },
  [pair_key("가규", "서서")] = {
    title = "묵묵히 길을 닦는 가규와 맑은 안목의 서서가 나눈 정사 담론",
    lines = {
      { speaker = "가규", text = "천하를 바꾸는 책략도 결국 백성이 건널 다리 하나 놓는 데서 시작하오." },
      { speaker = "서서", text = "공의 말이 옳습니다. 작은 빈틈을 메우는 손길이 큰 승리를 떠받치니까요." },
    },
  },
  [pair_key("가규", "손견")] = {
    title = "강직한 수군 보급관과 거침없는 강동 호랑이의 뜻밖의 의기투합",
    lines = {
      { speaker = "가규", text = "앞줄에서 칼을 휘두르시는 동안 뒷길 배편과 곡식은 제가 책임지겠소." },
      { speaker = "손견", text = "그 말 한마디면 만 군을 얻은 셈이오! 마음 놓고 적진을 뚫고 오리다." },
    },
  },
  [pair_key("가규", "순유")] = {
    title = "말수 적은 실무가와 조용한 책사가 맞춘 전선의 보급 시계",
    lines = {
      { speaker = "가규", text = "기습 시기를 사흘만 늦추어 주시면 강변 창고에 군량을 넉넉히 채우겠소." },
      { speaker = "순유", text = "기다리겠습니다. 굶주린 채 서두른 기책보다 든든한 정공법이 나으니까요." },
    },
  },
  [pair_key("가규", "악진")] = {
    title = "성실하게 길을 트는 가규와 가장 먼저 사다리를 오르는 악진의 신의",
    lines = {
      { speaker = "가규", text = "성벽 아래 진흙을 다져 놓았으니 공성 사다리가 미끄러지지 않을 것이오." },
      { speaker = "악진", text = "덕분에 발 디딜 걱정은 덜었구려! 첫 깃발은 내가 꼭 꽂아 보이겠소." },
    },
  },
  [pair_key("가규", "안량")] = {
    title = "차분한 수성 보급관과 호방한 하북 선봉장이 주고받은 짧은 문답",
    lines = {
      { speaker = "가규", text = "강한 군세일수록 물길과 나루터 하나를 가볍게 여겼다가 발목이 잡히오." },
      { speaker = "안량", text = "호오, 겁주는 말인 줄 알았더니 꽤 뼈가 있는 충고로군. 기억해 두지." },
    },
  },
  [pair_key("곽회", "괴월")] = {
    title = "서북 전선의 노련한 방어관과 형주 호족을 어루만진 모사의 담론",
    lines = {
      { speaker = "곽회", text = "거친 변방의 부족들도 결국 약속과 물자가 흔들리지 않으면 칼을 거두오." },
      { speaker = "괴월", text = "지역의 어른들과 마주 앉아 이해관계를 푸는 길이 가장 적은 피를 흘리지요." },
    },
  },
  [pair_key("곽회", "유기")] = {
    title = "굳건한 방어 장수와 조용히 강변을 지켜 낸 형주 장남의 차분한 대화",
    lines = {
      { speaker = "곽회", text = "성벽을 지키는 일은 화려한 공훈보다 매일 아침 망루를 살피는 성실함이오." },
      { speaker = "유기", text = "제게 맡겨진 강하의 작은 성이라도 백성들이 편히 잠들게 지켜 내고 싶습니다." },
    },
  },
  [pair_key("곽회", "유선")] = {
    title = "산악 전선을 다진 위군 숙장과 유화한 평안을 바란 촉한 황제의 문답",
    lines = {
      { speaker = "곽회", text = "병사들을 아끼시는 마음은 귀하나 경계가 느슨해지면 국경이 흔들립니다." },
      { speaker = "유선", text = "싸움을 줄이면서도 백성이 안심할 수 있는 온화한 방도를 찾고 있을 뿐이오." },
    },
  },
  [pair_key("곽회", "유언")] = {
    title = "변방 수비의 원칙과 익주의 문을 걸어 잠근 노목의 엇갈린 안목",
    lines = {
      { speaker = "곽회", text = "산길에 기댄 방어라도 바깥 소식을 끊어 두면 결국 우물 안의 고립이 될 뿐이오." },
      { speaker = "유언", text = "중원의 불씨가 번지지 않는 것만으로도 우리 땅 백성에게는 큰 복이지요." },
    },
  },
  [pair_key("곽회", "유장")] = {
    title = "단단한 군율을 세운 곽회와 부드러운 수성을 바란 유장의 대조",
    lines = {
      { speaker = "곽회", text = "어질다는 평판도 튼튼한 성문과 군량 장부가 뒷받침되어야 빛을 발하오." },
      { speaker = "유장", text = "거친 다툼 없이 그저 풍요로운 들판을 지켜 내고 싶은 마음이 앞설 따름이오." },
    },
  },
  [pair_key("곽회", "유종")] = {
    title = "험한 전선을 버틴 노장과 이른 짐을 짊어진 젊은 영주의 조용한 대면",
    lines = {
      { speaker = "곽회", text = "어린 나이에 큰 결정을 내리는 일이 결코 가볍지 않다는 걸 알고 있소." },
      { speaker = "유종", text = "백성들의 터전이 불타는 광경만큼은 어떤 일이 있어도 피하고 싶었습니다." },
    },
  },
  [pair_key("곽회", "유표")] = {
    title = "질서 있는 방어선을 중시한 곽회와 한수의 풍요를 지킨 유표의 담소",
    lines = {
      { speaker = "곽회", text = "선비들이 모여드는 학당과 든든한 수성 태세는 서로 떼어 놓기 어려운 법이오." },
      { speaker = "유표", text = "창끝이 아닌 법도와 평화로 형주의 내일을 지켜 내고 싶을 뿐이지요." },
    },
  },
  [pair_key("곽회", "장각")] = {
    title = "변방 질서의 수호자와 들불처럼 일어난 민초의 지도자가 마주한 시각",
    lines = {
      { speaker = "곽회", text = "고을이 어지러워지면 가장 먼저 굶주리고 쓰러지는 건 결국 힘없는 백성이오." },
      { speaker = "장각", text = "굶주린 백성이 기댈 곳을 잃었기에 스스로 등불을 들고 일어선 것뿐이네." },
    },
  },
  [pair_key("곽회", "장굉")] = {
    title = "서북 방어선의 장수와 강동 문필의 원로가 나눈 안정된 치세론",
    lines = {
      { speaker = "곽회", text = "변방의 병사들도 제때 편지와 봉급이 닿아야 마음을 놓고 창을 잡는 법이오." },
      { speaker = "장굉", text = "정갈한 행정과 따뜻한 배려가 맞물려야 군민이 한뜻으로 움직이는 법이지요." },
    },
  },
  [pair_key("곽회", "장수")] = {
    title = "산성 보급을 지킨 곽회와 야간 기습에 능한 장수의 팽팽한 군사 논쟁",
    lines = {
      { speaker = "곽회", text = "아무리 빠른 기습이라도 낮의 방비와 성곽 보수가 뒤따라야 승리가 굳어지오." },
      { speaker = "장수", text = "허나 적이 방비를 마칠 때까지 기다려 주면 내 칼은 녹슬고 말 것이오." },
    },
  },
  [pair_key("간옹", "공융")] = {
    title = "느긋한 재담의 간옹과 격식을 아끼는 공융이 나눈 술자리 문답",
    lines = {
      { speaker = "간옹", text = "예법도 좋지만 목마른 손님에게 농담 한 마디 얹어 주는 것도 큰 대접이지요." },
      { speaker = "공융", text = "허허, 공의 능청스러운 화술 앞에서는 깐깐한 선비들도 웃음을 참기 어렵군." },
    },
  },
  [pair_key("간옹", "곽가")] = {
    title = "가벼운 농담 속에 핵심을 찌른 간옹과 자유분방한 천재 곽가의 대작",
    lines = {
      { speaker = "간옹", text = "세상일이 바둑판이라면 술 한 잔 기울이며 보는 눈이 제일 맑은 법이오." },
      { speaker = "곽가", text = "그 말은 참 마음에 드오. 굳은 어깨로는 날카로운 수가 떠오르지 않으니까." },
    },
  },
  [pair_key("간옹", "곽사")] = {
    title = "구수한 화술의 사신과 거친 서량 두목이 마주한 아슬아슬한 협상",
    lines = {
      { speaker = "간옹", text = "성난 얼굴로 창을 들이미셔도 빈 배를 채울 곡식은 말로 풀어야 나오지요." },
      { speaker = "곽사", text = "입담 하나는 질기구려. 어디 그 혀로 내 부하들 먹을 쌀부터 내놓아 보시오." },
    },
  },
  [pair_key("간옹", "괴량")] = {
    title = "유쾌한 유세객 간옹과 침착한 형주 책사 괴량의 정다운 교감",
    lines = {
      { speaker = "간옹", text = "딱딱한 공문으로는 백 걸음 걸려도 차 한 잔 나누면 한 걸음에 풀리곤 하오." },
      { speaker = "괴량", text = "맞는 말씀입니다. 사람의 마음을 먼저 열어야 진짜 조율이 시작되는 법이지요." },
    },
  },
  [pair_key("간옹", "도겸")] = {
    title = "유비의 곁을 지킨 간옹과 온후한 서주 목 도겸이 나눈 평화의 소망",
    lines = {
      { speaker = "간옹", text = "피난 온 백성들이 성문 안에서 편히 웃을 수 있다면 그만한 정사도 없지요." },
      { speaker = "도겸", text = "부족한 노인에게 그리 따뜻한 말씀을 건네주시니 한결 마음이 놓이는구려." },
    },
  },
  [pair_key("간옹", "동윤")] = {
    title = "느긋한 선배 간옹과 강직한 후배 동윤이 주고받은 조정의 균형론",
    lines = {
      { speaker = "간옹", text = "곧은 말만 들이대면 상대가 귀를 닫으니 가끔은 부드러운 비유도 써 보게나." },
      { speaker = "동윤", text = "어르신의 여유를 본받되 그른 일에 침묵하지 않는 기개만큼은 잃지 않겠소." },
    },
  },
  [pair_key("간옹", "동탁")] = {
    title = "서슬 퍼런 권신의 앞에서 넉살로 위기를 넘긴 간옹의 대담한 재치",
    lines = {
      { speaker = "간옹", text = "큰 산처럼 위엄을 세우신 분께서 작은 사신의 말버릇쯤은 웃어넘기시지요." },
      { speaker = "동탁", text = "하하, 겁먹고 떠는 놈들만 보다가 꽤 뻔뻔한 재담꾼을 만났구나." },
    },
  },
  [pair_key("간옹", "등애")] = {
    title = "소탈한 유세의 대가와 성실하게 흙을 밟는 둔전 명장의 만남",
    lines = {
      { speaker = "간옹", text = "지도 위를 손가락으로 짚는 사람보다 직접 고개를 넘어 본 사람이 무섭소." },
      { speaker = "등애", text = "말주변은 없지만 물길과 곡식 수레의 무게만큼은 누구보다 정확히 기억합니다." },
    },
  },
  [pair_key("간옹", "마량")] = {
    title = "온화한 간옹과 흰 눈썹의 명사 마량이 나눈 사신의 덕목",
    lines = {
      { speaker = "간옹", text = "사신이 전하는 것은 문장의 멋보다 서로 믿고 손을 잡을 수 있다는 신호지요." },
      { speaker = "마량", text = "그렇기에 공의 담백한 화법이 수많은 위태로운 자리에서 빛을 발한 것입니다." },
    },
  },
  [pair_key("간옹", "마속")] = {
    title = "노련한 세상 경험의 간옹과 자신감 넘치는 젊은 책사 마속의 문답",
    lines = {
      { speaker = "간옹", text = "병서의 글귀는 늘 깔끔하지만 들판의 바람과 진흙탕은 책장 밖에서 불어오네." },
      { speaker = "마속", text = "어르신의 걱정은 새겨듣겠으나 큰 승리는 결국 담대한 구상에서 나오는 법이지요." },
    },
  },
  [pair_key("왕랑", "원술")] = {
    title = "법도를 세우려는 노유학자와 위세를 뽐내는 회남 군웅의 엇갈린 예법",
    lines = {
      { speaker = "왕랑", text = "조정의 격식과 신의를 저버린 화려함은 모래 위에 쌓은 누각과 다를 바 없소." },
      { speaker = "원술", text = "고루한 옛글만 붙들고 있는 늙은이 눈에는 내 회남의 번영이 보이지 않겠지." },
    },
  },
  [pair_key("왕랑", "유기")] = {
    title = "너그러운 원로 왕랑과 차분한 강하 수비관 유기의 따뜻한 담소",
    lines = {
      { speaker = "왕랑", text = "다툼을 피해 백성을 돌보려는 공자의 마음가짐이 참으로 어질고 귀하구려." },
      { speaker = "유기", text = "어르신의 맑은 가르침 덕분에 어지러운 세월 속에서도 중심을 잡고 있습니다." },
    },
  },
  [pair_key("왕랑", "유선")] = {
    title = "예법과 평안을 논하는 원로와 온화한 촉한 황제의 조용한 대면",
    lines = {
      { speaker = "왕랑", text = "백성이 농사를 쉬지 않고 송사가 줄어들면 그것이 곧 어진 정사의 본보기지요." },
      { speaker = "유선", text = "칼을 덜 뽑고 백성을 편히 쉬게 하는 방도를 늘 귀 기울여 듣고 있소." },
    },
  },
  [pair_key("왕랑", "유언")] = {
    title = "고전 학덕의 왕랑과 촉의 문을 굳게 닫은 유언이 나눈 지방 치세",
    lines = {
      { speaker = "왕랑", text = "먼 고을의 안정은 반갑지만 조정과의 예의와 소식은 이어 두어야 하는 법이오." },
      { speaker = "유언", text = "중원의 불길이 거세니 우선 이 땅의 백성과 학당부터 지켜 내고 싶을 뿐이오." },
    },
  },
  [pair_key("왕랑", "유종")] = {
    title = "부드러운 원로의 위로와 무거운 인장을 넘겨받은 젊은 영주의 침묵",
    lines = {
      { speaker = "왕랑", text = "전쟁을 멈추려 애쓴 결단은 결코 나약함만이 아니니 너무 자책하지 마시게." },
      { speaker = "유종", text = "백성들의 집이 불타지 않기만 바랐을 뿐입니다. 말씀이 큰 위로가 되네요." },
    },
  },
  [pair_key("왕랑", "유표")] = {
    title = "학덕을 아끼는 두 원로가 한수 강변에서 나눈 예악과 평화의 논리",
    lines = {
      { speaker = "왕랑", text = "선비들을 품어 안은 형주의 학당이야말로 이 난세에 가장 값진 등불이지요." },
      { speaker = "유표", text = "공 같은 학덕 높은 분과 옛 경전을 논할 수 있어 오늘 하루가 참 평온하오." },
    },
  },
  [pair_key("왕랑", "육항")] = {
    title = "예법의 노학자와 신의를 아는 젊은 명장이 주고받은 전선 너머의 예의",
    lines = {
      { speaker = "왕랑", text = "칼끝을 맞대고서도 상대의 도리를 존중하는 장수는 시대를 넘어 귀히 여겨지오." },
      { speaker = "육항", text = "어르신의 말씀처럼 떳떳한 신의가 있어야 싸움이 끝난 뒤에도 길이 열립니다." },
    },
  },
  [pair_key("왕랑", "장각")] = {
    title = "관아의 법도를 말하는 원로와 굶주린 민초를 이끈 장각의 팽팽한 문답",
    lines = {
      { speaker = "왕랑", text = "나라의 기강이 한 번 무너지면 수십 년을 고생해도 되돌리기 어렵지 않소." },
      { speaker = "장각", text = "그 기강이 백성의 배고픔을 가려 주지 못했기에 들불이 타오른 것이네." },
    },
  },
  [pair_key("왕랑", "장굉")] = {
    title = "강동의 온후한 문장가와 원로 학자 왕랑이 나눈 문서와 예법의 격",
    lines = {
      { speaker = "왕랑", text = "정갈한 문장 한 줄이 천 명의 군사보다 더 오래 마음을 움직이는 법이지요." },
      { speaker = "장굉", text = "공의 깊은 학식을 본받아 조정의 공문과 예법을 한층 단정히 다듬고 있습니다." },
    },
  },
  [pair_key("왕랑", "장소")] = {
    title = "두 강직한 원로가 고개를 맞대고 걱정한 조정의 기강과 백성의 안녕",
    lines = {
      { speaker = "왕랑", text = "젊은 장수들의 혈기를 꺾자는 게 아니라 백성이 버틸 시간을 벌자는 것이오." },
      { speaker = "장소", text = "그렇지요. 나라의 기둥은 한 번의 승리보다 오랜 안정에서 단단해지는 법입니다." },
    },
  },
  [pair_key("하후돈", "하후패")] = {
    title = "한쪽 눈을 바친 위군 숙장과 거친 산길을 건넌 종친 장수의 침묵",
    lines = {
      { speaker = "하후돈", text = "어느 깃발 아래 서 있든 백성을 괴롭히지 않는 장수의 도리만큼은 잊지 말게나." },
      { speaker = "하후패", text = "어르신의 무거운 가르침을 가슴에 새기고 험한 전선에서도 떳떳이 서겠습니다." },
    },
  },
  [pair_key("하후돈", "한당")] = {
    title = "진흙탕 보 공사를 마친 숙장과 강동의 물결을 헤친 노장의 호쾌한 대면",
    lines = {
      { speaker = "하후돈", text = "오랜 세월 깃발을 놓지 않은 장수끼리는 말없이도 서로의 무게를 아는 법이지." },
      { speaker = "한당", text = "그렇소. 땀과 상처가 쌓여야 병사들도 마음 놓고 등을 맡길 수 있는 거요." },
    },
  },
  [pair_key("하후돈", "한복")] = {
    title = "강직한 군인의 일갈과 풍요로운 기주의 곡창을 지키려 애쓴 자사의 고민",
    lines = {
      { speaker = "하후돈", text = "곳간이 가득 차도 지킬 의지와 대열이 없으면 남의 잔칫상이 될 뿐이오." },
      { speaker = "한복", text = "그걸 모르는 바 아니나 백성들의 피를 덜 흘릴 길을 찾는 일이 쉽지 않구려." },
    },
  },
  [pair_key("하후돈", "한수")] = {
    title = "곧은 선을 지키는 하후돈과 서량 협곡의 바람을 재는 한수의 냉정한 문답",
    lines = {
      { speaker = "하후돈", text = "약속을 저울 위에 올려 두고 이득을 따지는 자와는 등을 맞대기 어렵소." },
      { speaker = "한수", text = "척박한 변방에서는 때로 그 저울질이 부족 전체를 살리는 유일한 길이지." },
    },
  },
  [pair_key("하후돈", "화흠")] = {
    title = "호탕한 진영의 숙장과 차분한 조정의 재상이 나눈 군정 조율의 원칙",
    lines = {
      { speaker = "하후돈", text = "전선에서 땀 흘린 병사들의 봉급과 보급만은 조정에서 제때 챙겨 주셔야 하오." },
      { speaker = "화흠", text = "장부의 군더더기를 덜어 내어 변방의 군량과 급료부터 우선 보내고 있습니다." },
    },
  },
  [pair_key("하후돈", "공손찬")] = {
    title = "둔전과 수로를 챙긴 숙장과 북방 백마를 몰았던 맹장의 직설적인 조언",
    lines = {
      { speaker = "하후돈", text = "싸움에 이긴 날일수록 괭이를 들고 둑을 손보아야 다음 해에도 버틸 힘이 나오오." },
      { speaker = "공손찬", text = "허허, 농사꾼 장수 같은 말이지만 긴 전쟁에서는 틀린 소리도 아니로군." },
    },
  },
  [pair_key("하후돈", "공융")] = {
    title = "거친 병영을 다잡은 하후돈과 예법과 학당을 지킨 공융의 엇갈린 온도",
    lines = {
      { speaker = "하후돈", text = "책장을 덮고 나올 줄 모르는 선비보다 흙탕물에 뛰어드는 사람이 아쉽소." },
      { speaker = "공융", text = "칼끝이 아무리 매서워도 사람의 도리를 적는 글이 사라지면 세상은 어두워지오." },
    },
  },
  [pair_key("하후돈", "곽사")] = {
    title = "곧은 군율의 숙장과 난폭한 서량 수령이 마주 선 서늘한 대치",
    lines = {
      { speaker = "하후돈", text = "백성의 곡식을 빼앗아 배를 불리는 무리를 군대라 부를 수는 없다!" },
      { speaker = "곽사", text = "큰소리치는 외눈 장수 양반이로군. 내 창끝 앞에서도 그 배짱이 가는지 보자." },
    },
  },
  [pair_key("하후돈", "괴량")] = {
    title = "성실하게 백성을 돌본 숙장과 형주 인심을 다독인 모사의 조화",
    lines = {
      { speaker = "하후돈", text = "보와 제방을 터 놓으면 거친 농민들도 먼저 나서서 성벽 수리를 돕더구려." },
      { speaker = "괴량", text = "그렇습니다. 장군처럼 몸소 앞장서는 어른이 계시면 민심은 자연히 따르는 법이지요." },
    },
  },
  [pair_key("하후돈", "도겸")] = {
    title = "강직한 위군 장수와 온후한 서주 목이 서로의 진심을 확인한 짧은 대화",
    lines = {
      { speaker = "하후돈", text = "성 안의 피난민들이 굶지 않도록 수로와 창고를 살피시는 노고가 적지 않으시오." },
      { speaker = "도겸", text = "칼을 든 분들 가운데서도 민생을 먼저 헤아려 주시니 고마운 마음뿐이오." },
    },
  },
  [pair_key("순유", "악진")] = {
    title = "말수 적은 책사와 앞장서 성벽을 오르는 선봉장의 든든한 호흡",
    lines = {
      { speaker = "순유", text = "서쪽 문이 비는 순간에 횃불을 올릴 테니 그때 사다리를 기대시면 됩니다." },
      { speaker = "악진", text = "공의 신호가 어긋난 적이 없으니 오늘도 마음 놓고 뛰어오르겠소." },
    },
  },
  [pair_key("순유", "안량")] = {
    title = "고요히 판을 읽는 순유와 우렁찬 기세를 앞세운 안량의 짧은 문답",
    lines = {
      { speaker = "순유", text = "앞줄의 위세가 클수록 옆으로 빠져나간 소규모 정찰대를 경계하셔야 하오." },
      { speaker = "안량", text = "흥, 잔재주를 부리는 적들쯤은 정면에서 한 번에 쓸어 버리면 그만이지." },
    },
  },
  [pair_key("순유", "엄안")] = {
    title = "침착한 전략가 순유와 익주의 굽히지 않는 노장 엄안이 나눈 신의",
    lines = {
      { speaker = "순유", text = "험한 산악의 성은 군세보다 지키는 이의 곧은 의지가 더 단단한 성벽이 되지요." },
      { speaker = "엄안", text = "지혜로운 분께서 그리 알아주시니 백발을 휘날려도 보람이 있구려." },
    },
  },
  [pair_key("순유", "여몽")] = {
    title = "말을 아끼는 위군 참모와 병서를 손에 든 강동 지장의 묵직한 존중",
    lines = {
      { speaker = "순유", text = "적의 허점을 조용히 기다렸다가 단번에 치는 솜씨가 날로 깊어지시는군요." },
      { speaker = "여몽", text = "어르신의 신중한 지략을 본받아 헛된 싸움을 줄이려 애쓸 뿐입니다." },
    },
  },
  [pair_key("순유", "오의")] = {
    title = "조용한 군막의 책사와 한중 변방을 성실히 지킨 숙장의 차분한 담소",
    lines = {
      { speaker = "순유", text = "드러나지 않게 초소와 보급을 챙기는 손길이 긴 전쟁을 이기게 만듭니다." },
      { speaker = "오의", text = "공께서도 큰 공을 다투지 않고 늘 전체의 안전을 먼저 살피시지 않습니까." },
    },
  },
  [pair_key("순유", "원술")] = {
    title = "신중한 책사의 직언과 화려한 허세를 즐기는 회남 군웅의 어긋난 시선",
    lines = {
      { speaker = "순유", text = "지금 필요한 것은 화려한 의례가 아니라 백성의 배를 채울 실질적인 정비요." },
      { speaker = "원술", text = "답답한 소리로군. 천하의 명성과 위엄이 없으면 누가 내 아래에 모이겠느냐." },
    },
  },
  [pair_key("순유", "유기")] = {
    title = "고요한 지혜의 순유와 조용히 평안을 바란 유기의 부드러운 문답",
    lines = {
      { speaker = "순유", text = "거친 바람이 지나갈 때까지 강변의 질서를 지키는 것도 결코 작은 일이 아니오." },
      { speaker = "유기", text = "따뜻한 말씀 고맙습니다. 성 안의 백성들이 편히 쉬도록 최선을 다하겠소." },
    },
  },
  [pair_key("순유", "유선")] = {
    title = "신중한 전략가와 무리한 싸움을 피하려 한 황제가 나눈 치세 문답",
    lines = {
      { speaker = "순유", text = "백성을 쉬게 하는 마음은 귀하나 주변 정세에 대한 정찰만큼은 늦추지 마시오." },
      { speaker = "유선", text = "조언을 명심하겠소. 나라의 안정을 지키는 데 신중함을 더하겠소이다." },
    },
  },
  [pair_key("순유", "유언")] = {
    title = "중원의 흐름을 짚는 순유와 익주의 문을 닫아건 유언의 조용한 견해차",
    lines = {
      { speaker = "순유", text = "높은 산맥에 기대어 잠시 평안해도 바깥 물결은 결국 고개를 넘어오는 법이오." },
      { speaker = "유언", text = "그래도 당장은 중원의 불길이 이 땅에 옮겨 붙지 않게 막는 것이 급선무지요." },
    },
  },
  [pair_key("순유", "유장")] = {
    title = "빈틈없는 책사의 충고와 부드러운 수성을 바란 익주 목의 대조",
    lines = {
      { speaker = "순유", text = "풍요로운 고장일수록 방비가 느슨해지면 주변의 탐욕을 부르기 쉽습니다." },
      { speaker = "유장", text = "알고는 있소. 다만 백성들에게 거친 부역을 지우고 싶지 않은 마음뿐이지요." },
    },
  },
  [pair_key("장수", "종요")] = {
    title = "기습에 능한 무장과 서북의 법도를 다듬은 원로의 차분한 담소",
    lines = {
      { speaker = "장수", text = "밤길 기습을 잘하는 장수라도 돌아와서 쉴 성문과 법도는 든든해야 하오." },
      { speaker = "종요", text = "공의 말이 옳소. 칼끝의 속도와 행정이 맞물릴 때 비로소 변방이 편안해지지요." },
    },
  },
  [pair_key("장수", "주태")] = {
    title = "날렵한 기습의 장수와 말없이 곁을 지키는 경비의 주태가 나눈 존중",
    lines = {
      { speaker = "장수", text = "어두운 밤중에도 자네는 창을 쥐고 한 번도 졸아 본 적이 없는 모양이군." },
      { speaker = "주태", text = "기습을 아는 장수일수록 야간 경비의 무게를 잘 이해하시는구려." },
    },
  },
  [pair_key("장수", "진궁")] = {
    title = "기민한 선봉의 감각과 치밀한 모사의 계산이 맞닿은 전략 문답",
    lines = {
      { speaker = "장수", text = "적이 쉬는 틈을 파고들려면 길목마다 말 갈아탈 초소가 꼭 필요하오." },
      { speaker = "진궁", text = "지도를 보며 그 지점을 미리 짚어 두었습니다. 군량 수레도 곧 도착할 것이오." },
    },
  },
  [pair_key("장수", "채모")] = {
    title = "육지의 번개 같은 기습과 형주 수군의 물길 방비가 맞댄 견해",
    lines = {
      { speaker = "장수", text = "강변 나루터를 비워 두었다가는 밤사이 기병들이 불화살을 쏘고 빠질 거요." },
      { speaker = "채모", text = "안개 낀 밤마다 순찰 배를 띄워 두고 있으니 그리 허술한 틈은 없을 것이오." },
    },
  },
  [pair_key("장수", "축융")] = {
    title = "서북의 매서운 기습과 남중의 거침없는 비도가 나눈 호탕한 대화",
    lines = {
      { speaker = "장수", text = "숲과 고개를 안방처럼 누비는 솜씨가 내 기병 못지않게 날렵하구려!" },
      { speaker = "축융", text = "어둠을 틈타 치고 빠지는 법은 남중 전사들도 누구에게 뒤지지 않는다고!" },
    },
  },
  [pair_key("장수", "태사자")] = {
    title = "기민한 창술의 장수와 신의 깊은 궁기병 태사자의 떳떳한 비무 약속",
    lines = {
      { speaker = "장수", text = "들판에서 마주치면 활시위와 말발굽 중 어느 쪽이 빠를지 궁금해지는군." },
      { speaker = "태사자", text = "좋소. 다음 조련 날 맑은 마음으로 한 합 겨루어 보도록 합시다." },
    },
  },
  [pair_key("장수", "하후연")] = {
    title = "속전속결을 아는 두 맹장이 맞춘 행군 속도와 야간 기습의 호흡",
    lines = {
      { speaker = "장수", text = "적이 짐을 풀기 전에 들이닥치는 쾌감은 달려 본 장수만 알지." },
      { speaker = "하후연", text = "맞소! 다만 앞줄이 빠를수록 말 발굽과 화살 보급을 두 배로 챙겨야 하오." },
    },
  },
  [pair_key("장수", "한당")] = {
    title = "기민한 젊은 장수와 강동의 오랜 파도를 견뎌 온 노장의 든든한 담소",
    lines = {
      { speaker = "장수", text = "노장께서 묵묵히 앞줄을 막아 주시니 측면 기습을 펼치기가 한결 수월하오." },
      { speaker = "한당", text = "젊은 장수가 날개를 펴도록 튼튼한 방패가 되어 주는 것이 내 몫이지." },
    },
  },
  [pair_key("장수", "한복")] = {
    title = "거친 전선을 누빈 장수와 풍요로운 기주를 걱정하는 자사의 대조",
    lines = {
      { speaker = "장수", text = "적의 발소리가 들리는데도 문고리를 잡고 망설이면 기회는 달아나 버리오." },
      { speaker = "한복", text = "그래도 섣불리 칼을 뽑았다가 들녘이 불타는 꼴은 보고 싶지 않구려." },
    },
  },
  [pair_key("장수", "한수")] = {
    title = "서량의 바람을 기억하는 두 무장이 나눈 변방 기병과 길목의 기억",
    lines = {
      { speaker = "장수", text = "협곡 너머 바람 냄새만 맡아도 비가 올지 적이 올지 짐작하던 시절이 있었지." },
      { speaker = "한수", text = "변방에서 오래 버틴 사내들은 늘 퇴로 하나를 더 품고 달리는 법이라네." },
    },
  },
  [pair_key("맹획", "방통")] = {
    title = "남중의 호탕한 수령과 익살스러운 봉추가 나눈 기발한 문답",
    lines = {
      { speaker = "맹획", text = "산골 사람이라고 얕보지 마시오! 우리도 밤낮으로 물길과 덫을 살피며 살거든." },
      { speaker = "방통", text = "허허, 그래서 내가 화려한 말보다 솔직한 대왕의 배짱을 더 믿는 법이지요." },
    },
  },
  [pair_key("맹획", "법정")] = {
    title = "호방한 남중 왕과 매서운 촉한 참모가 맞댄 기습과 신의의 저울",
    lines = {
      { speaker = "맹획", text = "뒷덜미를 치는 잔꾀보다 앞에서 맞붙는 정정당당한 승부가 더 사내답지 않소!" },
      { speaker = "법정", text = "그래도 틈이 보일 때 칼을 멈추면 아군 병사들이 피를 더 흘리게 되는 법이오." },
    },
  },
  [pair_key("맹획", "사마소")] = {
    title = "거침없는 남중 수령과 속내를 숨긴 중원 권력자의 서늘한 온도 차",
    lines = {
      { speaker = "맹획", text = "웃는 얼굴 뒤에 계산서를 숨겨 둔 사람은 우리 산중에서도 환영받지 못하오." },
      { speaker = "사마소", text = "험한 세상을 다스리려면 때로는 속마음을 감추는 법도 익혀 두어야 하는 법이지." },
    },
  },
  [pair_key("맹획", "사섭")] = {
    title = "남중의 붉은 산맥과 교주의 평온한 항구가 나눈 오랜 남방 교역론",
    lines = {
      { speaker = "맹획", text = "먼 바닷가와 깊은 산골이 서로 물건을 나누면 양쪽 다 배불리 살 수 있지!" },
      { speaker = "사섭", text = "맞는 말씀이오. 소금과 약재, 비단이 오가는 길을 오래도록 지켜 나갑시다." },
    },
  },
  [pair_key("맹획", "서서")] = {
    title = "호탕한 남중의 왕과 담백한 선비 서서가 마주한 맑은 약속",
    lines = {
      { speaker = "맹획", text = "글만 읽은 선비인 줄 알았는데 눈빛이 꽤 곧고 따뜻해서 마음이 놓이구려." },
      { speaker = "서서", text = "약속을 소중히 여기는 대왕의 마음이 남중 백성들의 가장 큰 복이 될 것입니다." },
    },
  },
  [pair_key("맹획", "서성")] = {
    title = "산악 전사의 호기와 장강 방어선을 지킨 서성의 듬직한 인사",
    lines = {
      { speaker = "맹획", text = "강변에 가짜 성벽을 세워 적을 속였다는 이야기를 들었소! 꽤 통쾌한 솜씨군." },
      { speaker = "서성", text = "지형을 잘 읽는 분이라면 산이든 강이든 같은 이치로 적을 막아 내실 겁니다." },
    },
  },
  [pair_key("맹획", "안량")] = {
    title = "남중의 호방한 기세와 하북의 우렁찬 맹장이 주고받은 쾌남의 웃음",
    lines = {
      { speaker = "맹획", text = "말 위에서 소리 한 번 크게 지르면 벌써 마음이 통하는 사내로구려!" },
      { speaker = "안량", text = "하하, 복잡한 꾀보다 힘과 배짱으로 부딪히는 사나이는 언제든 반갑지!" },
    },
  },
  [pair_key("맹획", "양수")] = {
    title = "솔직한 남중 수령과 잔머리가 빠른 중원 재사의 어긋난 대화",
    lines = {
      { speaker = "맹획", text = "말을 빙빙 돌리지 말고 원하는 게 있으면 그냥 털어놓는 게 어떻소!" },
      { speaker = "양수", text = "대왕의 시원한 직언 앞에서는 글쟁이의 수수께끼가 다 부질없어 보이는군요." },
    },
  },
  [pair_key("맹획", "엄안")] = {
    title = "남중의 왕과 굽히지 않는 익주 노장이 서로에게 건넨 깊은 존중",
    lines = {
      { speaker = "맹획", text = "머리가 하얗게 세고도 고개 숙이지 않는 어르신이라면 어디서든 대접받으실 거요." },
      { speaker = "엄안", text = "당당한 기백을 지닌 대왕과 술 한 잔 나눌 수 있어 오늘이 참 유쾌하구려." },
    },
  },
  [pair_key("맹획", "여포")] = {
    title = "남중의 거친 자존심과 천하무쌍의 무인이 마주한 뜨거운 기세",
    lines = {
      { speaker = "맹획", text = "중원에서 가장 힘센 장수라니 우리 남중 산길에서도 버틸 수 있는지 보겠소!" },
      { speaker = "여포", text = "흥, 험한 숲이든 넓은 들판이든 내 적토마가 못 달릴 곳은 어디에도 없다!" },
    },
  },
  [pair_key("요화", "유기")] = {
    title = "오랜 세월을 버텨 온 백전노장과 온화한 강하 수비관의 따뜻한 대화",
    lines = {
      { speaker = "요화", text = "화려한 공훈보다 고을 사람들이 밤마다 평안히 잠드는 일이 가장 값지오." },
      { speaker = "유기", text = "오랜 전장을 건너오신 어르신의 한마디가 제게 큰 힘이 되어 줍니다." },
    },
  },
  [pair_key("요화", "유언")] = {
    title = "촉한의 긴 세월을 지킨 노장과 익주의 문을 닫아건 노목의 담론",
    lines = {
      { speaker = "요화", text = "험한 산맥 덕분에 숨은 돌릴 수 있으나 바깥 정세를 잊어서는 안 됩니다." },
      { speaker = "유언", text = "내 땅을 먼저 지탱해야 바깥 바람에도 흔들리지 않고 설 수 있는 법이지." },
    },
  },
  [pair_key("요화", "정욱")] = {
    title = "끈질긴 생명력의 노장 요화와 얼음 같은 계산의 정욱이 나눈 문답",
    lines = {
      { speaker = "요화", text = "끝까지 포기하지 않고 대열을 지키는 병사들이 결국 판을 뒤집곤 하오." },
      { speaker = "정욱", text = "그래서 살아남아 다시 칼을 쥐는 장수만큼 까다로운 상대도 없는 법이지." },
    },
  },
  [pair_key("요화", "제갈각")] = {
    title = "세월의 무게를 아는 요화와 기세가 하늘을 찌르는 젊은 재사의 대조",
    lines = {
      { speaker = "요화", text = "젊은 패기는 귀하나 먼 원정길의 진흙탕과 곡식 수레도 함께 보셔야 하오." },
      { speaker = "제갈각", text = "어르신의 조심스러움은 새겨듣겠으나 기회를 놓치지 않는 속도도 중요합니다." },
    },
  },
  [pair_key("요화", "제갈근")] = {
    title = "오랜 신의의 요화와 차분한 중재자 제갈근이 주고받은 묵직한 격려",
    lines = {
      { speaker = "요화", text = "큰 소리를 내지 않고도 수많은 위기를 풀어내신 공의 노고가 적지 않으시오." },
      { speaker = "제갈근", text = "묵묵히 선봉과 후방을 지켜 주신 장군의 성실함이 더 큰 본보기이지요." },
    },
  },
  [pair_key("요화", "조비")] = {
    title = "전장의 세월을 견딘 요화와 법도를 세우려는 위문황제의 차분한 대면",
    lines = {
      { speaker = "요화", text = "조정의 법령이 맑게 서면 변방 병사들의 마음도 한결 가벼워지는 법입니다." },
      { speaker = "조비", text = "오랜 공을 쌓은 노장의 목소리야말로 법도를 다듬을 때 가장 귀한 기준이오." },
    },
  },
  [pair_key("요화", "조식")] = {
    title = "백발의 노장과 맑은 문장의 시인이 진영 뒤뜰에서 나눈 짧은 회고",
    lines = {
      { speaker = "요화", text = "많은 벗들을 전장에 남기고 왔더니 공자의 시구가 유난히 가슴에 닿는구려." },
      { speaker = "조식", text = "장군의 묵묵한 발자취를 잊히지 않게 맑은 글 한 편으로 남겨 두고 싶습니다." },
    },
  },
  [pair_key("요화", "조인")] = {
    title = "끝까지 살아남아 싸운 요화와 포위 성을 지켜 낸 조인의 무인 교감",
    lines = {
      { speaker = "요화", text = "이길 수 있을 때만 싸우는 장수보다 질 듯한 판에서 버티는 장수가 귀하오." },
      { speaker = "조인", text = "그러기에 긴 세월 깃발을 지켜 오신 공과 마주 서니 마음부터 든든하구려." },
    },
  },
  [pair_key("요화", "조창")] = {
    title = "끈기의 백전노장과 북방의 맹렬한 황수염 장수가 나눈 기병 담소",
    lines = {
      { speaker = "요화", text = "기병의 질주가 매서운 만큼 고삐를 당겨 멈추는 순간도 잘 살펴야 하오." },
      { speaker = "조창", text = "하하, 노장님의 뼈 있는 충고로군. 다음 훈련 때 꼭 새겨 두겠소!" },
    },
  },
  [pair_key("요화", "조홍")] = {
    title = "묵묵히 선두를 따른 요화와 주군을 구원해 온 조홍의 호쾌한 악수",
    lines = {
      { speaker = "요화", text = "위태로운 순간마다 곁을 지켜 낸 장수의 이름만큼 빛나는 훈장도 없지요." },
      { speaker = "조홍", text = "공께서도 수십 년을 한결같이 달려오셨으니 우리 둘 다 떳떳한 무인이구려." },
    },
  },
  [pair_key("곽가", "곽사")] = {
    title = "서늘한 기책의 천재 모사와 거친 서량 두목이 마주한 날카로운 문답",
    lines = {
      { speaker = "곽가", text = "내분이 잦은 진영일수록 밖의 적보다 먼저 안의 의심에 무너지는 법이오." },
      { speaker = "곽사", text = "재주 있는 선비 나리가 남의 병영 사정까지 참 잘도 꿰뚫어 보는구려." },
    },
  },
  [pair_key("곽가", "괴량")] = {
    title = "과감한 승부사 곽가와 형주의 안정책을 다듬은 괴량의 잔잔한 바둑",
    lines = {
      { speaker = "곽가", text = "형주의 호족들을 어루만지는 솜씨는 칼날 없는 명장이라 부를 만하오." },
      { speaker = "괴량", text = "공의 과감한 시선과 제 차분한 조율이 맞닿는 지점이 꽤 많을 듯합니다." },
    },
  },
  [pair_key("곽가", "동윤")] = {
    title = "자유분방한 귀재와 엄정한 원칙을 세우는 충신이 나눈 조정의 균형",
    lines = {
      { speaker = "곽가", text = "규율이 너무 빡빡하면 번쩍이는 기책이 숨을 쉴 틈이 좁아지곤 하지요." },
      { speaker = "동윤", text = "그래도 뼈대가 되는 원칙이 흔들리면 재주 많은 사람도 길을 잃는 법이오." },
    },
  },
  [pair_key("곽가", "마등")] = {
    title = "북방 원정을 앞둔 모사와 서량의 굳건한 수령이 나눈 기병 담소",
    lines = {
      { speaker = "곽가", text = "서량의 말발굽은 먼 길에서도 지치지 않으니 기동전에 더없이 귀한 힘이오." },
      { speaker = "마등", text = "말의 기운을 헤아릴 줄 아는 모사라면 우리 기병들도 기꺼이 호흡을 맞추겠소." },
    },
  },
  [pair_key("곽가", "미축")] = {
    title = "번쩍이는 전략의 곽가와 든든한 재력의 미축이 맞댄 현실의 무게",
    lines = {
      { speaker = "곽가", text = "기책이 하늘을 날아도 말 먹이와 쌀값이 없으면 한 걸음도 못 떼는 법이지요." },
      { speaker = "미축", text = "상단을 굴려 본 저도 늘 같은 생각입니다. 창고 숫자가 먼저입니다." },
    },
  },
  [pair_key("곽가", "비의")] = {
    title = "날카로운 승부수의 곽가와 온화한 균형의 비의가 나눈 시대의 속도",
    lines = {
      { speaker = "곽가", text = "기회는 늘 짧은 바람처럼 스쳐 가니 주저하면 좋은 판을 놓치는 법이오." },
      { speaker = "비의", text = "맞으나 지친 나라가 숨을 고를 시간까지 놓쳐 버리면 뒷날이 더 고달프지요." },
    },
  },
  [pair_key("곽가", "사마사")] = {
    title = "일찍 빛난 천재 책사와 냉정히 판세를 다진 후계자가 마주한 밤",
    lines = {
      { speaker = "곽가", text = "큰 권력을 쥔 사람일수록 제 목소리보다 곁의 침묵을 더 주의해 들어야 하오." },
      { speaker = "사마사", text = "공의 날카로운 안목이 아직도 조정의 여러 굽이에서 빛나는 듯합니다." },
    },
  },
  [pair_key("곽가", "사마소")] = {
    title = "솔직한 기책의 곽가와 속내를 감춘 사마소가 주고받은 미소의 거리",
    lines = {
      { speaker = "곽가", text = "판 위의 돌을 너무 많이 감추면 정작 본인의 수도 막히는 날이 오는 법이오." },
      { speaker = "사마소", text = "어르신의 충고를 새겨듣겠으나 아직은 조용히 판을 지켜보고 싶습니다." },
    },
  },
  [pair_key("곽가", "사섭")] = {
    title = "중원의 바람을 짚는 곽가와 먼 남방 교주를 다스린 사섭의 담론",
    lines = {
      { speaker = "곽가", text = "싸움의 소음이 닿지 않는 바닷가 포구에서 학문을 지켜 낸 노고가 크시오." },
      { speaker = "사섭", text = "평안한 땅을 가꾸는 일도 난세의 한쪽 기둥을 받치는 길이라 믿을 뿐이오." },
    },
  },
  [pair_key("곽가", "서성")] = {
    title = "기만과 허실을 즐긴 곽가와 가짜 성벽을 세운 서성의 유쾌한 공감",
    lines = {
      { speaker = "곽가", text = "천과 갈대로 적의 눈을 돌려 놓은 솜씨가 내 마음에 쏙 드는구려!" },
      { speaker = "서성", text = "천하의 기책가께서 그리 칭찬해 주시니 강변 수비의 보람이 납니다." },
    },
  },
  [pair_key("동탁", "마량")] = {
    title = "위압적인 서량 권신과 담백한 흰 눈썹 명사가 마주한 차가운 거리",
    lines = {
      { speaker = "동탁", text = "글자나 다듬는 선비의 입으로 내 철기병의 발걸음을 멈출 수 있겠느냐!" },
      { speaker = "마량", text = "힘으로 막아선 길은 오래가지 못하오. 백성이 따르는 신의가 먼저입니다." },
    },
  },
  [pair_key("동탁", "양수")] = {
    title = "호탕한 권신의 질문과 총명한 재사의 아슬아슬한 재치 대결",
    lines = {
      { speaker = "동탁", text = "내 속내를 꿰뚫어 보는 눈치가 제법 매섭구나. 쓸모 있는 자로군." },
      { speaker = "양수", text = "과찬이십니다. 다만 지혜는 말보다 조용히 적을 때 더 안전한 법이옵니다." },
    },
  },
  [pair_key("동탁", "엄안")] = {
    title = "포효하는 서량 권신과 백발을 휘날리며 고개 숙이지 않은 익주 노장",
    lines = {
      { speaker = "동탁", text = "고집 센 늙은이 같으니! 내 칼앞에서 무릎 꿇기가 그리도 어렵더냐?" },
      { speaker = "엄안", text = "머리를 벨 수는 있어도 굽힌 적 없는 장수의 기개까지 베지는 못할 것이오." },
    },
  },
  [pair_key("동탁", "유표")] = {
    title = "거친 중원의 권세와 형주의 풍요를 감싼 온화한 태수의 서늘한 대비",
    lines = {
      { speaker = "동탁", text = "형주의 창고가 가득 찼다는데 왜 조정으로 보내는 수레는 이리도 적으냐?" },
      { speaker = "유표", text = "사방에서 피난 온 백성들을 돌보느라 성 안 살림도 여의치 않을 따름이오." },
    },
  },
  [pair_key("동탁", "육항")] = {
    title = "무력만을 앞세운 권신과 신의를 지키는 명장의 선명한 대조",
    lines = {
      { speaker = "동탁", text = "적에게 약과 술을 나누어 주다니 전쟁을 아이들 장난으로 아는 모양이군." },
      { speaker = "육항", text = "도리를 잃은 승리는 부끄러울 뿐이며 신의는 끝내 병사들의 마음을 묶어 주오." },
    },
  },
  [pair_key("동탁", "장굉")] = {
    title = "난세의 호령과 예법의 문장가가 부딪힌 무거운 침묵의 대면",
    lines = {
      { speaker = "동탁", text = "두루마리 펴고 읊는 법전이 불길 앞에서도 도움이 되는지 어디 보자." },
      { speaker = "장굉", text = "불길은 잠시 타오르다 꺼지나 백성을 살리는 법도는 대를 이어 남는 법이오." },
    },
  },
  [pair_key("동탁", "장소")] = {
    title = "거침없는 권력과 한 치도 물러서지 않는 강직한 원로의 정면 충돌",
    lines = {
      { speaker = "동탁", text = "늙은 문신의 잔소리를 더 들어 줄 인내가 남아 있을 거라 믿지 마라." },
      { speaker = "장소", text = "두려움에 입을 닫는다면 그날로 조정의 뿌리는 스스로 썩어 버릴 것이오." },
    },
  },
  [pair_key("동탁", "장완")] = {
    title = "급박한 위압감과 흔들림 없는 재상의 차분함이 맞선 자리",
    lines = {
      { speaker = "동탁", text = "느긋한 걸음으로 이 거친 시대의 속도를 따라잡을 수 있겠느냐?" },
      { speaker = "장완", text = "서둘러 쌓은 권세는 금세 기울지만 차분히 다진 국력은 오래 버티는 법이오." },
    },
  },
  [pair_key("동탁", "정봉")] = {
    title = "거대한 철기의 기세와 짧은 칼날로 틈을 노리는 노장의 날카로운 눈",
    lines = {
      { speaker = "동탁", text = "덩치도 작은 장수가 내 앞에서 덤빌 배짱을 품고 서 있단 말이냐?" },
      { speaker = "정봉", text = "거친 갑옷일수록 빈틈 하나만 열려도 칼날이 먼저 닿기 마련이지요." },
    },
  },
  [pair_key("동탁", "정욱")] = {
    title = "거친 폭풍 같은 권신과 차가운 바위 같은 모사의 숨 막히는 대면",
    lines = {
      { speaker = "동탁", text = "눈빛 하나 흔들리지 않는 걸 보니 꽤 담력이 두둑한 책사로구나." },
      { speaker = "정욱", text = "헛된 위압에 흔들리면 천하의 판세를 읽을 자격이 없는 법입니다." },
    },
  },
  [pair_key("조인", "조창")] = {
    title = "성벽을 굳게 지키는 위군의 방패와 들판을 가르는 황수염 맹장의 호흡",
    lines = {
      { speaker = "조인", text = "기병의 기동력이 살아 있으려면 본진이 흔들리지 않고 버텨 주어야 하네." },
      { speaker = "조창", text = "숙부께서 성문을 지켜 주시니 저도 마음 놓고 들판으로 달려 나갈 수 있소!" },
    },
  },
  [pair_key("조인", "한당")] = {
    title = "오랜 전선을 버텨 온 두 숙장이 성문 안팎에서 나눈 무인의 신의",
    lines = {
      { speaker = "조인", text = "젊은 날의 혈기보다 오래도록 대열을 지키는 성실함이 더 귀한 법이지요." },
      { speaker = "한당", text = "공께서도 수많은 포위망을 뚫어 내셨으니 우리 둘 다 땀의 무게를 아는구려." },
    },
  },
  [pair_key("조인", "한복")] = {
    title = "엄정한 수성 명장의 충고와 풍요로운 기주 자사의 조심스러운 침묵",
    lines = {
      { speaker = "조인", text = "곳간이 넉넉한 고을일수록 성문의 군율부터 바로잡아야 지켜 낼 수 있소." },
      { speaker = "한복", text = "알고는 있으나 백성들의 부담을 덜면서 방비를 세우는 일이 쉽진 않구려." },
    },
  },
  [pair_key("조인", "한수")] = {
    title = "원칙을 지키는 위군 숙장과 서량 협곡의 저울을 쥔 한수의 팽팽한 거리",
    lines = {
      { speaker = "조인", text = "약속을 쉽게 바꾸는 상대와는 한 치의 방어도 함께 맡기기 어려운 법이오." },
      { speaker = "한수", text = "거친 변방의 바람 속에서는 오늘의 약속이 내일의 짐이 될 때도 있는 법이지." },
    },
  },
  [pair_key("조인", "화타")] = {
    title = "긴 포위전을 겪은 조인이 부상병을 돌보는 명의에게 건넨 깊은 감사",
    lines = {
      { speaker = "조인", text = "어르신께서 밤낮으로 상처를 씻어 주신 덕분에 병사들이 다시 일어섰소." },
      { speaker = "화타", text = "병사를 아끼는 장수의 마음이 약초보다 더 큰 힘을 내는 법이라네." },
    },
  },
  [pair_key("조인", "화흠")] = {
    title = "전선의 방어선을 맡은 조인과 조정의 실무를 조율하는 화흠의 신뢰",
    lines = {
      { speaker = "조인", text = "성벽을 보수할 목재와 군량이 제때 닿아 주니 장병들도 한결 든든하오." },
      { speaker = "화흠", text = "전선의 수고를 덜어 드리는 것이 조정 문서와 재정의 첫째 책무이지요." },
    },
  },
  [pair_key("조인", "황조")] = {
    title = "강변 성곽의 방어를 책임진 두 수비 장수가 나눈 포구 경계론",
    lines = {
      { speaker = "조인", text = "적의 기습선이 닿기 전에 강변 목책과 횃불 간격부터 바로잡아 두어야 하오." },
      { speaker = "황조", text = "강하의 물길과 암초를 꿰뚫고 있으니 내 구역의 문턱은 결코 열리지 않지." },
    },
  },
  [pair_key("조인", "고순")] = {
    title = "군율을 생명으로 여기는 두 정예 지휘관이 말없이 주고받은 존경",
    lines = {
      { speaker = "조인", text = "공의 함진영은 술과 허세 없이도 천하가 두려워하는 대열을 이루었구려." },
      { speaker = "고순", text = "장군의 방진 또한 어떤 포위 앞에서도 흔들리지 않는 단단한 본보기입니다." },
    },
  },
  [pair_key("조인", "공손찬")] = {
    title = "북방 백마의 호쾌한 돌격과 위군 성곽 방어의 원칙이 마주한 문답",
    lines = {
      { speaker = "조인", text = "아무리 빠른 기병이라도 단단한 성문과 촘촘한 방진 앞에서는 속도를 잃소." },
      { speaker = "공손찬", text = "하하, 들판에서 부딪혀 보면 알겠지만 수성 솜씨 하나는 인정할 만하군." },
    },
  },
  [pair_key("조인", "공융")] = {
    title = "민가를 지켜 낸 수성 명장과 예법을 소중히 여긴 원로의 따뜻한 대화",
    lines = {
      { speaker = "조인", text = "성 안의 주민을 괴롭히지 않는 군율이야말로 진짜 이기는 싸움의 시작이오." },
      { speaker = "공융", text = "장군 같은 분이 계시기에 전란 속에서도 사람의 도리가 살아남는 것입니다." },
    },
  },
  [pair_key("손책", "엄안")] = {
    title = "소패왕의 거침없는 기세와 굽히지 않는 익주 노장의 유쾌한 만남",
    lines = {
      { speaker = "손책", text = "백발을 휘날리며 성문을 굳게 지킨 어르신이라니 벌써 마음이 통하는구려!" },
      { speaker = "엄안", text = "젊은 장수가 예의까지 갖추었으니 강동의 앞날이 참 환해 보이는군." },
    },
  },
  [pair_key("손책", "여포")] = {
    title = "강동의 소패왕과 천하무쌍의 맹장이 들판에서 맞댄 불꽃 같은 시선",
    lines = {
      { speaker = "손책", text = "적토마와 방천화극의 이름값만큼 내 창끝도 쉽게 지나치진 못할 것이오!" },
      { speaker = "여포", text = "호오, 겁 없는 젊은 호랑이로구나! 어디 한 합 시원하게 받아 보아라!" },
    },
  },
  [pair_key("손책", "오의")] = {
    title = "빠른 기동의 손책과 묵묵히 한중을 지킨 숙장 오의의 차분한 교감",
    lines = {
      { speaker = "손책", text = "앞줄을 뚫는 힘만큼이나 뒤쪽 성벽을 돌보는 성실함도 귀한 법이지요." },
      { speaker = "오의", text = "장군께서 그리 알아주시니 변방에서 땀 흘린 보람이 한결 큽니다." },
    },
  },
  [pair_key("손책", "왕윤")] = {
    title = "강동의 뜨거운 패기와 한실의 기강을 붙든 노대신이 나눈 무거운 문답",
    lines = {
      { speaker = "손책", text = "어지러운 조정을 바로 세우려면 결국 젊은 장수들이 먼저 깃발을 들어야 하오!" },
      { speaker = "왕윤", text = "그 곧은 기개를 잃지 말고 백성들의 눈물을 닦아 주는 칼로 써 주시게." },
    },
  },
  [pair_key("손책", "왕평")] = {
    title = "거침없는 소패왕과 바위 같은 방진의 왕평이 맞춘 공방의 호흡",
    lines = {
      { speaker = "손책", text = "밀고 들어가는 힘이 내 장점이라면 버티는 힘은 자네가 천하제일이군!" },
      { speaker = "왕평", text = "맡긴 고개만 굳게 지키면 공의 기병도 마음 놓고 들판을 누빌 수 있을 거요." },
    },
  },
  [pair_key("손책", "위연")] = {
    title = "날카로운 공격 본능을 닮은 두 맹장이 주고받은 쾌활한 승부담",
    lines = {
      { speaker = "손책", text = "적의 허점을 노려 과감히 파고드는 기질이 나와 꼭 닮아 있구려!" },
      { speaker = "위연", text = "하하, 망설이다 기회를 놓치는 것보다 정면으로 뚫어 버리는 게 속 편하지!" },
    },
  },
  [pair_key("손책", "유선")] = {
    title = "강동의 젊은 주군과 평안을 바란 촉한의 황제가 마주한 다른 온도",
    lines = {
      { speaker = "손책", text = "백성을 쉬게 하는 마음은 좋으나 칼을 쥐는 기백까지 놓아 버려선 안 되오." },
      { speaker = "유선", text = "고마운 충고로군. 나라의 방비와 백성의 평안을 함께 살펴 나가겠소." },
    },
  },
  [pair_key("손책", "육항")] = {
    title = "선대의 뜨거운 기상과 후대의 단단한 신의가 장강 위에서 만난 순간",
    lines = {
      { speaker = "손책", text = "우리 강동의 깃발을 훗날까지 맑고 든든히 지켜 줄 장수가 여기 있었구려!" },
      { speaker = "육항", text = "어르신들이 열어 두신 강변의 기틀을 신의와 규율로 끝까지 이어 가겠습니다." },
    },
  },
  [pair_key("손책", "장각")] = {
    title = "불꽃 같은 젊은 군웅과 민초의 등불을 들었던 장각의 짧은 대화",
    lines = {
      { speaker = "손책", text = "거친 들판에 불이 번지면 결국 죄 없는 백성들부터 다치게 되는 법이오." },
      { speaker = "장각", text = "그 불을 끄고 싶다면 먼저 백성의 배고픔과 억울함을 들어 주게나." },
    },
  },
  [pair_key("손책", "장완")] = {
    title = "폭풍 같은 돌파의 손책과 고요한 내정의 장완이 나눈 균형론",
    lines = {
      { speaker = "손책", text = "내 기세가 앞설 때마다 공처럼 차분히 살림을 챙겨 주는 사람이 꼭 필요하오." },
      { speaker = "장완", text = "전선의 열기가 지나간 자리에 곳간과 법도를 채워 두는 일이 제 몫이지요." },
    },
  },
  [pair_key("정보", "정욱")] = {
    title = "강동의 원로 숙장과 냉혹한 위군 모사가 마주한 전선의 무게",
    lines = {
      { speaker = "정보", text = "젊은 장수들이 제 공만 다투면 오랜 세월 쌓아 온 진영의 결속이 금세 흔들리오." },
      { speaker = "정욱", text = "그래서 지휘관은 늘 냉철한 눈으로 공과를 나누고 기강을 다잡아야 하는 법이지." },
    },
  },
  [pair_key("정보", "진궁")] = {
    title = "수십 년 강동을 지킨 노장과 치밀한 모사가 나눈 군량과 기율",
    lines = {
      { speaker = "정보", text = "먼 원정길일수록 군량 수레와 아픈 병사를 돌보는 정성이 승부를 가르오." },
      { speaker = "진궁", text = "어르신처럼 경험 깊은 장수의 말에 늘 정답의 절반이 담겨 있더군요." },
    },
  },
  [pair_key("정보", "채옹")] = {
    title = "강동의 오랜 충신 정보와 예악의 기록을 지킨 채옹의 따뜻한 대면",
    lines = {
      { speaker = "정보", text = "칼끝을 닦는 날이 길수록 어르신이 지켜 오신 글과 예법이 더 그리워지오." },
      { speaker = "채옹", text = "묵묵히 백성을 지켜 내신 장군의 공훈 역시 맑은 기록으로 남길 만합니다." },
    },
  },
  [pair_key("정보", "태사자")] = {
    title = "강동의 노장과 의리의 궁기병이 강변에서 나눈 신의의 대화",
    lines = {
      { speaker = "정보", text = "처음 합을 겨룬 날부터 자네의 곧은 기백만큼은 믿을 만하다고 여겼네." },
      { speaker = "태사자", text = "어르신의 너그러운 품 덕분에 강동을 제 고향처럼 아끼며 싸우고 있습니다." },
    },
  },
  [pair_key("정보", "하후연")] = {
    title = "침착한 강동 원로와 번개 같은 서북 맹장이 주고받은 전술의 대비",
    lines = {
      { speaker = "정보", text = "빠른 발걸음은 무섭지만 물길과 안개 속에서는 차분한 기다림이 이기오." },
      { speaker = "하후연", text = "하긴! 들판에서는 속도가 왕이지만 강변에서는 경험이 한 수 위일 테지." },
    },
  },
  [pair_key("정보", "한복")] = {
    title = "거친 세월을 견딘 숙장의 조언과 풍요로운 기주를 걱정한 자사의 망설임",
    lines = {
      { speaker = "정보", text = "지킬 게 많을수록 주저하면 안 되오. 결단이 늦으면 남의 손에 넘어가기 쉽소." },
      { speaker = "한복", text = "어르신의 무거운 충고를 들으니 내 조심스러움이 부끄러워지는구려." },
    },
  },
  [pair_key("정보", "고순")] = {
    title = "조용히 대열을 지켜 온 두 정예 장수가 나눈 병영 규율의 본질",
    lines = {
      { speaker = "정보", text = "큰소리치는 장수는 쉽게 잊혀도 단단한 대열을 남긴 장수는 오래 기억되오." },
      { speaker = "고순", text = "공께서 세우신 강동의 오랜 규율 또한 제게 큰 귀감이 되고 있습니다." },
    },
  },
  [pair_key("정보", "공손찬")] = {
    title = "강동의 백전노장과 북방 백마를 몰았던 맹장이 나눈 지휘의 회고",
    lines = {
      { speaker = "정보", text = "오랜 싸움을 겪어 보니 젊은 시절의 호기보다 병사를 아끼는 마음이 남더군." },
      { speaker = "공손찬", text = "세월을 건너온 어르신의 말이라 그런지 귓전에 무겁게 남는구려." },
    },
  },
  [pair_key("정보", "공융")] = {
    title = "강동의 기둥인 노장과 북해의 원로 학자가 나눈 인재와 화합의 길",
    lines = {
      { speaker = "정보", text = "젊은 장수들과 선비들이 마음을 모으려면 어른들이 먼저 양보의 본을 보여야 하오." },
      { speaker = "공융", text = "장군의 너그러운 도량 덕분에 강동의 기틀이 더욱 단단히 자리 잡은 것이지요." },
    },
  },
  [pair_key("정보", "괴량")] = {
    title = "강동의 노장 정보와 형주 인심을 다듬은 모사 괴량의 잔잔한 차담",
    lines = {
      { speaker = "정보", text = "호족들과 장수들의 마음을 하나로 묶는 솜씨가 참 부럽고 귀하구려." },
      { speaker = "괴량", text = "공께서 오랜 세월 보여 주신 신의가 있었기에 화합도 가능했던 법입니다." },
    },
  },
  [pair_key("도겸", "방덕")] = {
    title = "온후한 서주 목과 침착하고 늠름한 방덕이 나눈 신의의 무게",
    lines = {
      { speaker = "도겸", text = "말수가 적고 곧은 장수께서 성문 앞을 지켜 주시니 백성들도 안심하오." },
      { speaker = "방덕", text = "어르신의 너그러운 뜻에 어긋나지 않도록 끝까지 제 자리를 지키겠소." },
    },
  },
  [pair_key("도겸", "법정")] = {
    title = "평안을 바라는 노목과 과감한 기책을 품은 참모가 마주한 전략관",
    lines = {
      { speaker = "도겸", text = "되도록 싸움을 줄이고 백성들이 농사를 이어 가기를 바랄 뿐이오." },
      { speaker = "법정", text = "허나 튼튼한 방어와 매서운 반격이 뒷받침되어야 평화도 지켜지는 법입니다." },
    },
  },
  [pair_key("도겸", "비의")] = {
    title = "민생을 아낀 서주 목 도겸과 국력 회복을 중시한 비의의 공감",
    lines = {
      { speaker = "도겸", text = "곳간을 채우고 피난민의 눈물을 닦아 주는 정사가 가장 오래 남더군." },
      { speaker = "비의", text = "어르신의 온화한 뜻이 바로 제가 지향하는 내정의 뿌리이기도 합니다." },
    },
  },
  [pair_key("도겸", "사마사")] = {
    title = "너그러운 지방관 도겸과 냉철한 조정 지휘관 사마사의 엇갈린 온도",
    lines = {
      { speaker = "도겸", text = "성 안의 질서는 엄격함만큼이나 따뜻한 배려에서 단단해지는 법이오." },
      { speaker = "사마사", text = "어지러운 시기에는 흔들리지 않는 기강이 먼저 서야 민심도 보호할 수 있지요." },
    },
  },
  [pair_key("도겸", "사마소")] = {
    title = "소박한 평화를 바란 도겸과 긴 판을 재는 사마소의 조용한 대화",
    lines = {
      { speaker = "도겸", text = "욕심을 덜어 내고 고을의 쌀과 우물을 살피는 하루면 충분하오." },
      { speaker = "사마소", text = "그 소박한 안정 위에서도 큰 조정의 법도는 단단히 받쳐 주어야 하지요." },
    },
  },
  [pair_key("도겸", "사섭")] = {
    title = "피난민을 품은 서주 목과 남방의 평온을 지킨 사섭의 정다운 교감",
    lines = {
      { speaker = "도겸", text = "전란의 소음이 닿지 않는 고을을 가꾸어 오신 공의 노고가 참 귀하구려." },
      { speaker = "사섭", text = "서주에서도 백성들을 먼저 보듬으셨으니 우리 둘 다 같은 길을 걸은 셈이지요." },
    },
  },
  [pair_key("도겸", "서서")] = {
    title = "어진 서주 목 도겸과 맑은 양심의 선비 서서가 나눈 따뜻한 신뢰",
    lines = {
      { speaker = "도겸", text = "높은 벼슬보다 고향 사람들의 안녕을 떠올리는 그 마음이 참 아름답소." },
      { speaker = "서서", text = "어르신처럼 백성을 아끼는 분 곁에서라면 붓을 잡는 보람이 클 것입니다." },
    },
  },
  [pair_key("도겸", "서성")] = {
    title = "서주의 평온을 바란 도겸과 장강을 막아선 서성의 든든한 약속",
    lines = {
      { speaker = "도겸", text = "강변의 방어선이 튼튼하니 내륙 고을의 백성들도 한시름 놓을 듯하오." },
      { speaker = "서성", text = "피난민과 상인들이 안심하고 오갈 수 있게 강변 초소를 더욱 굳히겠습니다." },
    },
  },
  [pair_key("도겸", "양수")] = {
    title = "후덕한 지방 어른과 재기 넘치는 서생이 나눈 문서와 민심의 조율",
    lines = {
      { speaker = "도겸", text = "장부가 아무리 맑아도 배고픈 백성의 탄식까지 빠뜨려서는 안 되오." },
      { speaker = "양수", text = "어르신의 따뜻한 안목 덕분에 문서 속 숫자에도 온기를 담아야겠군요." },
    },
  },
  [pair_key("도겸", "엄안")] = {
    title = "서주의 온화한 노목과 익주의 굽히지 않는 백발 노장이 나눈 존경",
    lines = {
      { speaker = "도겸", text = "어려운 순간에도 떳떳한 이름을 지켜 내신 장군의 절개가 참 귀하구려." },
      { speaker = "엄안", text = "피난민을 굶기지 않으려 애쓴 어르신의 인덕 역시 잊히지 않을 것입니다." },
    },
  },
  [pair_key("여몽", "왕평")] = {
    title = "병서를 익힌 강동의 지장과 협곡을 지키는 묵직한 보병 명장의 공감",
    lines = {
      { speaker = "여몽", text = "글을 적을 줄 몰라도 지형과 대열의 이치를 몸으로 꿰뚫고 계시구려." },
      { speaker = "왕평", text = "장군처럼 배움을 멈추지 않고 현장을 살피는 분과 마주하니 든든하오." },
    },
  },
  [pair_key("여몽", "유선")] = {
    title = "강동의 침착한 도독과 백성의 평안을 바란 촉한 황제의 짧은 문답",
    lines = {
      { speaker = "여몽", text = "민가를 해치지 않는 군율이 서야 점령한 땅의 인심도 비로소 마음을 엽니다." },
      { speaker = "유선", text = "부드러운 통치와 단단한 방비가 함께 가야 한다는 말씀이 참 귀하구려." },
    },
  },
  [pair_key("여몽", "장제")] = {
    title = "물길의 흐름을 읽는 여몽과 서량 변경 기병을 이끈 장제의 대비",
    lines = {
      { speaker = "여몽", text = "강변의 안개와 들판의 먼지 바람은 다르지만 보급의 원리는 한가지이지요." },
      { speaker = "장제", text = "허허, 책과 지도를 함께 쥔 장수라면 서북에서도 꽤 까다로울 듯하군." },
    },
  },
  [pair_key("여몽", "장포")] = {
    title = "차분히 성장한 강동 지장과 젊은 호걸 장포가 나눈 지혜와 패기",
    lines = {
      { speaker = "여몽", text = "부친의 호기를 닮았으니 거기에 지도와 퇴로를 살피는 눈매만 보태 보시오." },
      { speaker = "장포", text = "좋은 충고 고맙소! 다음 전선에서는 무작정 달리지 않고 살피며 싸우겠소." },
    },
  },
  [pair_key("여몽", "정욱")] = {
    title = "날카롭게 변모한 강동 지장과 냉철한 위군 모사의 팽팽한 수싸움",
    lines = {
      { speaker = "여몽", text = "적의 망루가 방심한 틈을 타는 일에는 굳이 큰 함성이 필요하지 않지요." },
      { speaker = "정욱", text = "옛날의 무장으로만 여겼다가는 누구든 큰 코를 다칠 법한 안목이구려." },
    },
  },
  [pair_key("여몽", "제갈각")] = {
    title = "꾸준히 정진한 강동의 도독과 젊은 재사 제갈각이 나눈 겸손의 무게",
    lines = {
      { speaker = "여몽", text = "재주가 앞설수록 남의 허술함을 웃지 말고 내 빈틈부터 먼저 살펴야 하네." },
      { speaker = "제갈각", text = "어르신의 차분한 발자취를 거울삼아 큰 판을 더 신중히 보겠습니다." },
    },
  },
  [pair_key("여몽", "조비")] = {
    title = "글을 익혀 거듭난 무장과 문예와 법도를 아낀 황제의 깊은 대화",
    lines = {
      { speaker = "여몽", text = "병영에서도 틈틈이 책을 펴 보니 세상일이 훨씬 맑게 보이더이다." },
      { speaker = "조비", text = "칼과 붓을 함께 쥔 장수야말로 새 시대가 가장 필요로 하는 인재요." },
    },
  },
  [pair_key("여몽", "조식")] = {
    title = "지혜로운 강동 지장과 시를 빚는 젊은 문인이 나눈 조용한 차담",
    lines = {
      { speaker = "여몽", text = "전쟁을 멈추게 하는 것도 결국 사람의 마음을 움직이는 맑은 글이지요." },
      { speaker = "조식", text = "장군께서 배움의 등불을 소중히 여기시니 오늘 자리가 한층 따뜻하군요." },
    },
  },
  [pair_key("여몽", "조홍")] = {
    title = "강동의 지략가 여몽과 빠른 구원의 조홍이 주고받은 전술의 조언",
    lines = {
      { speaker = "여몽", text = "적의 유혹에 흔들리지 않고 본진의 호흡을 지키는 편이 오래 승리합니다." },
      { speaker = "조홍", text = "하하, 공의 꼼꼼한 눈매 덕분에 다음 출격이 한결 든든해지겠구려." },
    },
  },
  [pair_key("여몽", "종요")] = {
    title = "강동의 성실한 도독과 서북의 법도를 다듬은 원로 종요의 교감",
    lines = {
      { speaker = "여몽", text = "배움에는 늦은 때가 없으니 오늘도 문서와 지도를 다시 펼쳐 보고 있소." },
      { speaker = "종요", text = "그 꾸준한 정진이야말로 어떤 명문장보다 더 깊은 울림을 남기는 법이지요." },
    },
  },
  [pair_key("고순", "괴량")] = {
    title = "침묵의 함진영을 이끈 고순과 형주 인심을 조율한 괴량의 조화",
    lines = {
      { speaker = "고순", text = "군령이 엄하고 보급이 투명해야 병사들이 두려움 없이 대열을 지키오." },
      { speaker = "괴량", text = "그 위에 지역 백성을 배려하는 온기가 더해지면 천하에 무적이 되겠군요." },
    },
  },
  [pair_key("고순", "등애")] = {
    title = "묵묵히 훈련장을 지킨 고순과 묵묵히 수로를 파 낸 등애의 신뢰",
    lines = {
      { speaker = "고순", text = "말을 줄이고 발걸음을 맞추는 습관이 결국 큰 전쟁을 이기게 하오." },
      { speaker = "등애", text = "공의 부대를 보며 내 둔전병들도 같은 성실함을 배우길 바라고 있습니다." },
    },
  },
  [pair_key("고순", "마초")] = {
    title = "철벽의 정예 보병 고순과 은갑옷 기병 마초가 나눈 조련 문답",
    lines = {
      { speaker = "고순", text = "아무리 빠른 기병이라도 틈 없는 방패 대열을 함부로 가르지는 못하오." },
      { speaker = "마초", text = "호오, 들판에서 부딪혀 보기에 꽤 손맛이 좋을 법한 단단한 부대로군!" },
    },
  },
  [pair_key("고순", "방통")] = {
    title = "절제의 지휘관 고순과 자유로운 기책의 방통이 나눈 색다른 문답",
    lines = {
      { speaker = "고순", text = "기발한 계책이 통하려면 본진이 흔들리지 않고 시간을 벌어 주어야 하오." },
      { speaker = "방통", text = "장군 같은 든든한 기둥이 버티고 계시니 나도 과감한 수를 펴기 좋군요." },
    },
  },
  [pair_key("고순", "법정")] = {
    title = "원칙의 함진영과 매서운 기습론을 펼치는 법정의 짧은 시선 교환",
    lines = {
      { speaker = "고순", text = "술에 취해 대열을 흐트러뜨리는 자는 승리가 눈앞에 있어도 패배하오." },
      { speaker = "법정", text = "규율을 쥔 정예 부대라면 어떤 좁은 틈을 찔러도 승산이 두 배는 서지요." },
    },
  },
  [pair_key("고순", "사마소")] = {
    title = "한결같은 충절의 고순과 깊은 속내의 사마소가 마주한 서늘한 정적",
    lines = {
      { speaker = "고순", text = "지휘관은 제가 섬긴 주군의 법도를 끝까지 지키는 것으로 이름을 남기오." },
      { speaker = "사마소", text = "공처럼 흔들림 없는 무장은 어느 시대에 두어도 무거운 존경을 받기 마련이지." },
    },
  },
  [pair_key("고순", "서서")] = {
    title = "과묵한 정예 장수 고순과 맑은 양심의 선비 서서가 나눈 존경",
    lines = {
      { speaker = "고순", text = "백성을 괴롭히지 않는 군대가 결국 가장 오래도록 성문을 지키는 법이오." },
      { speaker = "서서", text = "공의 단정한 군율이야말로 난세에 가장 필요한 등불 중 하나입니다." },
    },
  },
  [pair_key("고순", "서성")] = {
    title = "돌파의 함진영 고순과 강변 수성의 서성이 주고받은 기본기 담론",
    lines = {
      { speaker = "고순", text = "방패 간격과 신호 북소리 하나가 수천 병사의 목숨을 좌우하더군." },
      { speaker = "서성", text = "강변 목책의 배치 역시 같은 이치로 매일 아침 다시 점검하고 있습니다." },
    },
  },
  [pair_key("고순", "손견")] = {
    title = "차분한 정예 지휘와 강동 호랑이의 거침없는 선봉이 나눈 호흡",
    lines = {
      { speaker = "고순", text = "앞줄이 무너지지 않으면 어떤 거센 적진도 천천히 밀어낼 수 있소." },
      { speaker = "손견", text = "허허, 말수는 적어도 속이 꽉 찬 명장이군! 함께 달리면 든든하겠소!" },
    },
  },
  [pair_key("고순", "양수")] = {
    title = "실전의 규율에 엄격한 고순과 재치 빠른 서생 양수의 엇갈린 온도",
    lines = {
      { speaker = "고순", text = "잔머리로 요령을 피우는 병졸보다 묵묵히 땀 흘리는 병졸이 더 귀하오." },
      { speaker = "양수", text = "장군의 꼿꼿한 원칙 앞에서는 말장난도 조용히 접어 두어야겠군요." },
    },
  },
  [pair_key("마등", "마속")] = {
    title = "서북 들판의 노장과 병서에 밝은 젊은 책사가 나눈 말과 지형의 뜻",
    lines = {
      { speaker = "마등", text = "서량의 말발굽은 험한 길에서도 지치지 않으나 물길과 풀밭은 먼저 챙겨야 하오." },
      { speaker = "마속", text = "어르신의 산전 경험이 지도 위의 어떤 글귀보다 더 생생히 들리는군요." },
    },
  },
  [pair_key("마등", "만총")] = {
    title = "찬 바람을 견딘 서량 수령과 신성을 다듬은 만총의 공방 문답",
    lines = {
      { speaker = "마등", text = "먼 들판에서 달려온 기병에게 물러나 세운 성벽만큼 성가신 것도 없지요." },
      { speaker = "만총", text = "허나 기병을 막아 낸 뒤에도 변경을 오갈 신의의 길은 열어 두어야 하오." },
    },
  },
  [pair_key("마등", "미축")] = {
    title = "서북의 군마 수령과 든든한 상단 재정가가 나눈 교역의 약속",
    lines = {
      { speaker = "마등", text = "우리 땅의 준마와 가죽을 제값에 바꾸어 줄 상단이라면 언제든 반갑소." },
      { speaker = "미축", text = "공정한 거래와 안전한 길목만 지켜 주신다면 비단과 곡식을 넉넉히 보내겠습니다." },
    },
  },
  [pair_key("마등", "방덕")] = {
    title = "서량을 지켜 온 주군과 묵직한 신의의 방덕이 나눈 변방의 정",
    lines = {
      { speaker = "마등", text = "어떤 거센 바람 속에서도 자네처럼 등 뒤를 믿고 맡길 수 있는 장수가 드물지." },
      { speaker = "방덕", text = "어르신께 배운 곧은 무인의 도리를 끝까지 잊지 않고 지켜 나가겠소." },
    },
  },
  [pair_key("마등", "장완")] = {
    title = "호방한 서량의 수령과 차분한 촉한의 재상이 나눈 변경 안정책",
    lines = {
      { speaker = "마등", text = "말을 기르는 들판에도 쉴 틈이 있어야 해마다 좋은 군마가 나오는 법이오." },
      { speaker = "장완", text = "백성과 들판을 쉬게 하는 마음이 결국 가장 오래가는 국력을 만드는 법이지요." },
    },
  },
  [pair_key("마등", "장임")] = {
    title = "서북과 익주의 강직한 두 무장이 서로의 절개를 알아본 만남",
    lines = {
      { speaker = "마등", text = "험한 산골의 문턱을 끝까지 지켜 내신 그 고집이 참으로 든든하구려." },
      { speaker = "장임", text = "서량의 의리와 기개 역시 세월이 흘러도 바래지 않는 무인의 본보기입니다." },
    },
  },
  [pair_key("마등", "장제")] = {
    title = "같은 서량의 모래바람을 마신 두 무장이 나눈 변경의 회고",
    lines = {
      { speaker = "마등", text = "고개 너머 찬 바람만 불어도 어느 부족이 움직일지 알던 날들이 있었지." },
      { speaker = "장제", text = "그래도 흩어진 옛 벗들의 말발굽 소리만큼은 아직도 귀에 선하군." },
    },
  },
  [pair_key("마등", "장포")] = {
    title = "서량의 백전 수령이 패기 넘치는 젊은 호걸 장포에게 건넨 덕담",
    lines = {
      { speaker = "마등", text = "부친을 닮아 기세가 굵직하니 말의 숨결과 고삐의 완급만 잘 다스려 보게나." },
      { speaker = "장포", text = "어르신의 가르침을 새겨듣고 서북 들판에서도 당당히 달려 보이겠소!" },
    },
  },
  [pair_key("마등", "전풍")] = {
    title = "곧은 무인의 기개와 직언을 아끼지 않는 강직한 모사의 만남",
    lines = {
      { speaker = "마등", text = "듣기 좋은 아첨보다 아픈 충고를 건네주는 사람이 곁에 있어야 오래 버티오." },
      { speaker = "전풍", text = "장군의 넉넉한 도량이 계시기에 직언하는 선비도 마음을 놓고 말할 수 있소." },
    },
  },
  [pair_key("마등", "정욱")] = {
    title = "의리를 중시하는 서량 수령과 냉철한 위군 모사의 팽팽한 시선",
    lines = {
      { speaker = "마등", text = "계산만으로 움직이는 판에서는 끝까지 곁에 남을 벗을 찾기 어려운 법이오." },
      { speaker = "정욱", text = "허나 감정에만 기대어 고삐를 놓으면 수많은 병사가 길을 잃게 되지요." },
    },
  },
  [pair_key("종요", "종회")] = {
    title = "글씨와 법도를 다듬은 부친 종요와 패기가 넘치는 아들 종회의 서재 문답",
    lines = {
      { speaker = "종요", text = "붓끝의 기세보다 먼저 획을 가라앉혀야 먼 날까지 흔들리지 않는 법이다." },
      { speaker = "종회", text = "아버님 말씀은 새겨듣겠으나 때로는 대담하게 판을 여는 결단도 필요하옵니다." },
    },
  },
  [pair_key("종요", "한당")] = {
    title = "서북 행정을 정돈한 원로와 강동 물길을 지킨 노장이 나눈 오랜 성실함",
    lines = {
      { speaker = "종요", text = "오랜 세월 묵묵히 뱃머리를 지켜 온 장수 덕분에 나라의 근간이 편안해지오." },
      { speaker = "한당", text = "공께서 장부와 법도를 바로 세워 주시니 전선 병사들도 든든히 버티는 법이지요." },
    },
  },
  [pair_key("종요", "한복")] = {
    title = "명필 원로 종요와 기주의 넉넉한 들녘을 걱정한 한복의 차분한 회담",
    lines = {
      { speaker = "종요", text = "풍요로운 고을일수록 세입의 질서와 군율의 기준을 단정히 세워 두어야 하오." },
      { speaker = "한복", text = "맞는 말씀이오. 백성들에게 짐을 덜 지우면서 곳간을 지킬 길을 찾고 있소이다." },
    },
  },
  [pair_key("종요", "한수")] = {
    title = "서북의 안정을 다진 종요와 협곡의 바람을 읽은 한수의 신중한 대면",
    lines = {
      { speaker = "종요", text = "변방이 평온하려면 칼날의 위세보다 약속을 지키는 신의가 먼저 서야 하오." },
      { speaker = "한수", text = "오랜 세월 서량 바람을 맞아 본 사람이라면 공의 그 말을 가볍게 듣지 않겠지." },
    },
  },
  [pair_key("종요", "화타")] = {
    title = "법도를 세운 노원로와 병영의 아픈 숨결을 돌본 명의의 고요한 담소",
    lines = {
      { speaker = "종요", text = "어르신의 처방과 맑은 물 한 그릇이 수백 장의 공문보다 더 큰 힘이 되더구려." },
      { speaker = "화타", text = "백성의 살림을 고르게 다스리는 정사 또한 좋은 약초 못지않은 보약이라네." },
    },
  },
  [pair_key("종요", "황보숭")] = {
    title = "문서의 기틀을 세운 종요와 전장의 기율을 바로잡은 황보숭의 공감",
    lines = {
      { speaker = "종요", text = "싸움이 끝난 뒤 고을의 질서를 곧게 세우는 솜씨야말로 명장의 품격이오." },
      { speaker = "황보숭", text = "공께서 남겨 주신 바른 법도가 있었기에 백성들도 금세 안정을 찾은 법이지요." },
    },
  },
  [pair_key("종회", "화흠")] = {
    title = "거침없는 젊은 책사 종회와 절제의 노재상 화흠이 맞댄 시대의 속도",
    lines = {
      { speaker = "종회", text = "기회가 눈앞에 열렸을 때 주저하면 세월이 다시는 문을 열어 주지 않소." },
      { speaker = "화흠", text = "서둘러 얻은 승리는 자칫 뿌리가 얕으니 뒤를 단단히 다지는 일도 잊지 마시게." },
    },
  },
  [pair_key("한당", "황조")] = {
    title = "강동의 노장 한당과 강하 물길을 지킨 황조가 맞댄 급류 수비론",
    lines = {
      { speaker = "한당", text = "강변의 밤안개 속에서는 북소리보다 노 젓는 물결 소리에 귀를 열어야 하오." },
      { speaker = "황조", text = "오랜 세월 배 위에서 늙어 온 장수끼리는 눈빛만 보아도 물길을 아는 법이지." },
    },
  },
  [pair_key("한복", "한수")] = {
    title = "기주 곡창을 돌본 한복과 서량 마필을 관리한 한수의 교역 문답",
    lines = {
      { speaker = "한복", text = "먼 서북의 마필과 기주의 곡식이 고르게 오가면 백성들도 한결 든든하겠소." },
      { speaker = "한수", text = "길이 열리고 약속이 지켜지는 동안에는 칼을 뽑지 않고도 이익을 나눌 수 있지." },
    },
  },
  [pair_key("화흠", "황조")] = {
    title = "조정의 재정을 다듬은 화흠과 강하 포구를 막아선 황조의 실무 조율",
    lines = {
      { speaker = "화흠", text = "포구 창고와 순찰선의 수선 비용은 장부에서 누락 없이 챙겨 보내겠소." },
      { speaker = "황조", text = "제때 닿는 목재와 화살 다발 덕분에 장병들도 안심하고 물길을 지키는 거요." },
    },
  },
  [pair_key("공융", "등애")] = {
    title = "예법의 노학자 공융과 둔전과 지형을 헤아린 실무 장수 등애의 담소",
    lines = {
      { speaker = "공융", text = "먼 산길을 넘는 수완만큼이나 고을 백성의 밭과 학당을 돌보는 마음도 귀하오." },
      { speaker = "등애", text = "물길을 열고 곡창을 채워 두어야 군사의 행보도 비로소 길게 이어지는 법이지요." },
    },
  },
  [pair_key("공융", "마초")] = {
    title = "학당을 지킨 문사 공융과 서량의 호탕한 기병 장수 마초의 대조",
    lines = {
      { speaker = "공융", text = "들판을 가르는 말발굽의 기세가 크다면 그 칼끝을 바른 도리 위에 얹어 두시게." },
      { speaker = "마초", text = "어르신의 곧은 말씀처럼 백성을 지켜 내는 창이라면 언제든 기꺼이 들겠소!" },
    },
  },
  [pair_key("공융", "만총")] = {
    title = "너그러운 원로 공융과 빈틈없는 수성의 만총이 나눈 고을의 질서",
    lines = {
      { speaker = "공융", text = "법도가 엄정할수록 백성이 숨을 쉴 작은 여유와 예의도 함께 남겨 두어야 하오." },
      { speaker = "만총", text = "그렇기에 성벽을 단단히 지키면서 억울한 송사가 없도록 살피고 있습니다." },
    },
  },
  [pair_key("공융", "미축")] = {
    title = "선비의 풍도를 지킨 공융과 든든한 재력으로 버팀목이 된 미축의 교감",
    lines = {
      { speaker = "공융", text = "어려운 시절에 집안의 재산을 털어 의리를 지킨 공의 품격이 참으로 맑구려." },
      { speaker = "미축", text = "어르신께서 지켜 오신 예악과 학풍을 따르는 이들에게 작은 보탬이 될 뿐입니다." },
    },
  },
  [pair_key("공융", "반장")] = {
    title = "단정한 예법의 공융과 거친 전선을 누빈 반장이 주고받은 군율 문답",
    lines = {
      { speaker = "공융", text = "전공을 세운 뒤에도 군율을 아끼지 않으면 백성들의 마음이 먼저 돌아서는 법이오." },
      { speaker = "반장", text = "거친 입담을 가진 저라도 어르신의 뼈 있는 충고만큼은 새겨듣겠습니다." },
    },
  },
  [pair_key("공융", "법정")] = {
    title = "온후한 명사 공융과 날카로운 계산의 법정이 마주한 도리와 실리",
    lines = {
      { speaker = "공융", text = "당장의 이익을 위해 신의를 덜어 내면 결국 남는 것이 껍데기뿐이지 않겠소." },
      { speaker = "법정", text = "그래도 무너지는 판을 살려 내려면 때로는 매서운 칼질을 피할 수 없는 법이오." },
    },
  },
  [pair_key("공융", "비의")] = {
    title = "선비의 품격을 지킨 공융과 온화한 균형의 비의가 나눈 화평의 뜻",
    lines = {
      { speaker = "공융", text = "다툼이 잦은 조정일수록 공처럼 차분히 사이를 이어 주는 사람이 귀한 법이오." },
      { speaker = "비의", text = "어르신의 너그러운 학풍 덕분에 저도 갈등보다 화합의 길을 먼저 찾고 있습니다." },
    },
  },
  [pair_key("공융", "사마사")] = {
    title = "예악의 원로 공융과 치밀하게 판세를 다잡은 사마사의 조용한 시선",
    lines = {
      { speaker = "공융", text = "질서를 세우는 손길이 무거울수록 아랫사람의 목소리를 들을 창도 열어 두시게." },
      { speaker = "사마사", text = "조정의 오랜 기강을 지켜 오신 어르신의 말씀은 언제나 무겁게 들립니다." },
    },
  },
  [pair_key("공융", "사마소")] = {
    title = "곧은 선비 공융과 속내를 감춘 사마소가 주고받은 미소의 거리",
    lines = {
      { speaker = "공융", text = "속마음을 너무 깊이 감추고 판을 두면 오랜 벗들도 곁을 떠나기 마련이오." },
      { speaker = "사마소", text = "어지러운 세월을 건너는 나름의 조심스러움이라 너그러이 보아 주시구려." },
    },
  },
  [pair_key("공융", "사섭")] = {
    title = "북해의 학당을 지킨 공융과 남방 교주의 평안을 가꾼 사섭의 반가운 대화",
    lines = {
      { speaker = "공융", text = "먼 바닷가 포구에서도 경전을 읽는 소리가 끊이지 않는다니 참 반갑구려." },
      { speaker = "사섭", text = "북해의 맑은 학풍을 본받아 남방의 선비들과 백성을 함께 돌보고 있을 뿐이오." },
    },
  },
  [pair_key("엄안", "여포")] = {
    title = "꺾이지 않는 익주 노장 엄안과 천하무쌍의 맹장 여포가 맞댄 기개",
    lines = {
      { speaker = "엄안", text = "힘이 하늘을 찔러도 백성과 신의를 저버리면 이름값은 금세 바래는 법이오." },
      { speaker = "여포", text = "흥, 고집 센 어르신이지만 눈빛만큼은 만 명의 군사보다 단단하구려!" },
    },
  },
  [pair_key("엄안", "왕윤")] = {
    title = "성문을 지킨 백발의 엄안과 조정의 충절을 붙든 왕윤의 무거운 교감",
    lines = {
      { speaker = "엄안", text = "어디서 칼을 들든 굽히지 않는 절개가 살아 있어야 나라가 다시 서는 법이지." },
      { speaker = "왕윤", text = "노장의 맑은 충절 덕분에 어두운 시절에도 아직 희망의 불씨가 남아 있소이다." },
    },
  },
  [pair_key("엄안", "위연")] = {
    title = "익주 노장의 침착한 방어와 선봉 맹장 위연의 매서운 돌격이 나눈 조언",
    lines = {
      { speaker = "엄안", text = "산악의 고개를 뚫는 기세도 귀하나 그 뒤의 퇴로와 방진도 꼭 살펴야 하오." },
      { speaker = "위연", text = "어르신의 경험 깊은 말씀은 가볍지 않군. 한중 경계에서 꼭 새겨 두겠소!" },
    },
  },
  [pair_key("엄안", "유선")] = {
    title = "오랜 세월 촉을 지킨 노장 엄안과 평안을 바란 촉한 황제의 차분한 대면",
    lines = {
      { speaker = "엄안", text = "백성이 농사를 쉬지 않도록 고개의 빗장을 굳게 걸어 두는 일이 제 몫입니다." },
      { speaker = "유선", text = "노장의 변함없는 충심 덕분에 성도 백성들이 밤마다 편히 잠들고 있소." },
    },
  },
  [pair_key("엄안", "유종")] = {
    title = "곧은 절개의 익주 노장과 평온한 수성을 바란 젊은 영주의 조용한 담소",
    lines = {
      { speaker = "엄안", text = "피를 아끼려는 마음은 귀하나 스스로 지킬 기개까지 내려놓아서는 안 되오." },
      { speaker = "유종", text = "어르신의 단단한 말씀이 망설이던 마음에 큰 중심을 잡아 주시는군요." },
    },
  },
  [pair_key("엄안", "유표")] = {
    title = "파군의 백발 노장과 형주 학당을 품은 온후한 태수가 나눈 보전의 길",
    lines = {
      { speaker = "엄안", text = "고을을 오래 지키려면 글의 온기와 성문의 단단한 방비가 함께 가야 하오." },
      { speaker = "유표", text = "맞는 말씀이오. 노장처럼 변방의 문을 굳게 지켜 주시는 분들이 참 귀합니다." },
    },
  },
  [pair_key("엄안", "육항")] = {
    title = "굽히지 않는 엄안과 신의를 지키는 명장 육항이 나눈 무인의 품격",
    lines = {
      { speaker = "엄안", text = "상대의 도리를 먼저 존중하는 젊은 장수가 있다니 세월이 아깝지 않구려." },
      { speaker = "육항", text = "어르신의 곧은 절개를 본받아 강변 방어선에서도 신의를 잃지 않겠습니다." },
    },
  },
  [pair_key("엄안", "이엄")] = {
    title = "익주의 오랜 터줏대감 엄안과 치밀한 병참가 이엄이 맞춘 수비의 호흡",
    lines = {
      { speaker = "엄안", text = "험한 고개일수록 군량 수레와 물통 하나가 성벽 열 길보다 더 귀한 법이지." },
      { speaker = "이엄", text = "노장의 감각대로 좁은 길목마다 예비 창고와 교대 초소를 미리 손보아 두었소." },
    },
  },
  [pair_key("엄안", "장각")] = {
    title = "성문을 지킨 노장 엄안과 지친 민초를 이끈 장각의 서늘하고 깊은 문답",
    lines = {
      { speaker = "엄안", text = "난동으로 고을이 불타면 결국 가장 먼저 우는 이들은 죄 없는 백성들뿐이오." },
      { speaker = "장각", text = "그 눈물을 닦아 줄 손길이 없었기에 굶주린 이들이 산에서 내려온 것이라네." },
    },
  },
  [pair_key("엄안", "장굉")] = {
    title = "단단한 무인 엄안과 정갈한 문장가 장굉이 나눈 기강과 예법의 조화",
    lines = {
      { speaker = "엄안", text = "병사들에게 맑은 규율을 세우려면 먼저 단정한 공문과 공정한 상벌이 필요하오." },
      { speaker = "장굉", text = "노장께서 현장을 지켜 주시니 저도 조정 문서에 바른 원칙을 세우기 수월합니다." },
    },
  },
  [pair_key("정욱", "제갈각")] = {
    title = "냉철한 노모사 정욱과 기세 등등한 젊은 재사 제갈각의 날카로운 대면",
    lines = {
      { speaker = "정욱", text = "반짝이는 지혜도 좋지만 지친 보급선 하나가 대군을 무너뜨리는 법을 잊지 마시오." },
      { speaker = "제갈각", text = "어르신의 차가운 경계는 새겨듣겠으나 기회는 늘 대담한 쪽에 먼저 웃는 법이지요." },
    },
  },
  [pair_key("정욱", "조식")] = {
    title = "단호한 전략가 정욱과 맑은 시심의 조식이 나눈 문학과 현실의 거리",
    lines = {
      { speaker = "정욱", text = "아름다운 시구도 평화를 지켜 주는 성벽과 군량 위에서만 오래 남는 법이오." },
      { speaker = "조식", text = "그렇기에 어르신의 엄정한 판단이 백성의 하루를 지켜 준다고 믿고 있습니다." },
    },
  },
  [pair_key("정욱", "조홍")] = {
    title = "얼음 같은 계산의 정욱과 충직한 기병 장수 조홍이 맞춘 구원의 시기",
    lines = {
      { speaker = "정욱", text = "병력이 적은 길목이라도 제때 기병만 들이닥치면 적은 스스로 물러나는 법이지." },
      { speaker = "조홍", text = "공께서 신호만 올려 주시면 말발굽이 닿는 데까지 지체 없이 달려가겠소!" },
    },
  },
  [pair_key("정욱", "주창")] = {
    title = "차분한 책사 정욱과 우직한 충성심의 주창이 주고받은 짧은 문답",
    lines = {
      { speaker = "정욱", text = "잔꾀가 넘치는 전장에서도 한결같이 자리를 지키는 힘은 결코 얕볼 수 없소." },
      { speaker = "주창", text = "내 할 일은 단순하오. 맡은 방패를 놓지 않고 끝까지 앞을 막아서는 것뿐이지!" },
    },
  },
  [pair_key("정욱", "주태")] = {
    title = "서늘한 안목의 정욱과 말없이 곁을 지킨 주태가 나눈 묵직한 존중",
    lines = {
      { speaker = "정욱", text = "밤사이 진영을 돌며 아무도 모르게 구멍을 막는 손길이 진짜 승리를 만들지요." },
      { speaker = "주태", text = "보이지 않는 수고를 알아봐 주시는 분께는 굳이 길게 말할 필요가 없구려." },
    },
  },
  [pair_key("정욱", "진군")] = {
    title = "위급한 전황을 다잡은 정욱과 조정 법도를 세운 진군의 단정한 대화",
    lines = {
      { speaker = "정욱", text = "전쟁이 길어질수록 공정한 인재 등용이 흔들리지 않는 방패가 되는 법이오." },
      { speaker = "진군", text = "어르신의 냉철한 현실 감각을 받쳐 바른 기준과 법도를 꾸준히 다듬겠습니다." },
    },
  },
  [pair_key("정욱", "채모")] = {
    title = "중원의 엄격한 모사 정욱과 형주 수군을 다스린 채모의 물길 점검",
    lines = {
      { speaker = "정욱", text = "강 위의 대열이 아무리 크더라도 바람이 바뀔 때 흩어질 대비를 꼭 두시오." },
      { speaker = "채모", text = "포구마다 예비 선박과 신호 깃발을 정비해 두었으니 빈틈을 줄여 보겠습니다." },
    },
  },
  [pair_key("정욱", "채옹")] = {
    title = "현실을 직시하는 정욱과 예악의 기록을 지킨 채옹의 조용한 문답",
    lines = {
      { speaker = "정욱", text = "거친 시대를 건너고 나면 결국 어르신이 적어 두신 기록이 길을 비추어 주겠지요." },
      { speaker = "채옹", text = "혼란 속에서도 흔들리지 않고 질서를 세우는 공의 결단 역시 잊히지 않을 거요." },
    },
  },
  [pair_key("정욱", "초선")] = {
    title = "차가운 눈매의 정욱과 고요한 지혜를 품은 초선이 나눈 짧은 대화",
    lines = {
      { speaker = "정욱", text = "칼과 갑옷보다 사람의 마음속 균열을 먼저 읽어 내는 솜씨가 결코 가볍지 않소." },
      { speaker = "초선", text = "피를 덜 흘리고 어두운 밤을 건널 수 있다면 그저 맡은 몫을 다할 뿐이지요." },
    },
  },
  [pair_key("정욱", "축융")] = {
    title = "냉정한 전략가 정욱과 남중의 불꽃 같은 여걸 축융이 맞댄 기세",
    lines = {
      { speaker = "정욱", text = "험한 숲과 절벽을 제 안방처럼 쓰는 부대는 중원의 대군도 다루기 까다롭소." },
      { speaker = "축융", text = "후후, 눈치 빠른 모사 양반이구려! 우리 남중 전사들의 발걸음을 얕보지 마시게." },
    },
  },
  [pair_key("가후", "감택")] = {
    title = "고요한 처세의 가후와 강동의 침착한 학자 감택이 나눈 판세 읽기",
    lines = {
      { speaker = "가후", text = "수많은 말보다 상대가 듣고 싶어 하는 한 줄을 고르는 편이 훨씬 빠르지요." },
      { speaker = "감택", text = "공의 깊은 통찰처럼 고요히 때를 기다리는 솜씨도 배울 만하구려." },
    },
  },
  [pair_key("가후", "괴량")] = {
    title = "말수를 아끼는 가후와 형주의 균형을 다듬은 괴량의 조용한 대담",
    lines = {
      { speaker = "가후", text = "남이 먼저 움직이기를 기다리면 실수는 줄고 퇴로는 넓어지는 법이오." },
      { speaker = "괴량", text = "큰 싸움을 피하고 형주의 안녕을 지켜 온 제 방식과 꽤 닮아 있구려." },
    },
  },
  [pair_key("가후", "노식")] = {
    title = "신중한 생존의 책사 가후와 곧은 기강의 노스승 노식이 나눈 온도 차",
    lines = {
      { speaker = "가후", text = "거센 바람이 불어올 때는 꺾이지 않기 위해 고개를 살짝 낮출 줄도 알아야 하오." },
      { speaker = "노식", text = "그래도 끝내 지켜야 할 도리까지 바람에 넘겨 주어선 안 되는 법이지." },
    },
  },
  [pair_key("가후", "등애")] = {
    title = "판의 균형을 보는 가후와 험한 산길을 계산한 등애의 실무 문답",
    lines = {
      { speaker = "가후", text = "큰 기책을 쓸수록 실패했을 때 빠져나올 좁은 길부터 확보해 두셔야 하오." },
      { speaker = "등애", text = "둔전과 보급로 거리를 미리 재어 두니 위험 부담도 한결 줄어들었습니다." },
    },
  },
  [pair_key("가후", "미축")] = {
    title = "냉철한 현실 감각의 가후와 든든한 재력의 미축이 맞댄 창고의 무게",
    lines = {
      { speaker = "가후", text = "세상에서 가장 정직한 군사는 화려한 구호가 아니라 곳간의 쌀 숫자로구려." },
      { speaker = "미축", text = "상단을 지켜 본 저 역시 같은 생각입니다. 살림이 튼튼해야 의리도 이어지지요." },
    },
  },
  [pair_key("가후", "방덕")] = {
    title = "조심스러운 모사 가후와 묵묵히 칼을 지킨 방덕의 짧은 안부",
    lines = {
      { speaker = "가후", text = "말이 적고 약속을 어기지 않는 장수 곁이라면 밤잠을 편히 잘 수 있지요." },
      { speaker = "방덕", text = "어르신의 신중한 지략 덕분에 쓸데없는 희생을 줄이고 전선에 서고 있습니다." },
    },
  },
  [pair_key("가후", "서성")] = {
    title = "허실을 감춘 가후와 가짜 성벽으로 적을 막은 서성의 묵직한 공감",
    lines = {
      { speaker = "가후", text = "칼을 뽑지 않고도 상대가 발길을 돌리게 만드는 수완이 참으로 능숙하구려." },
      { speaker = "서성", text = "천하의 모사께 그런 말씀을 들으니 강변 방비의 보람이 더욱 큽니다." },
    },
  },
  [pair_key("가후", "손건")] = {
    title = "침착한 가후와 온화한 신의로 먼 길을 오간 사신 손건의 담소",
    lines = {
      { speaker = "가후", text = "험한 진영 사이를 오갈 때일수록 말의 모서리를 다듬는 솜씨가 귀하지요." },
      { speaker = "손건", text = "상대의 걱정을 먼저 헤아려 주는 일이 협상을 푸는 첫걸음이더군요." },
    },
  },
  [pair_key("가후", "손견")] = {
    title = "조용히 물러설 줄 아는 가후와 거침없이 돌진하는 손견의 선명한 대비",
    lines = {
      { speaker = "가후", text = "강동의 호랑이처럼 빠른 장수일수록 옆구리의 빈틈을 한 번 더 돌아보시게." },
      { speaker = "손견", text = "뼈 있는 충고로군. 그래도 깃발을 들고 앞장서는 기개만큼은 놓지 않을 거요!" },
    },
  },
  [pair_key("가후", "오의")] = {
    title = "고요한 처세의 가후와 한중 변방을 성실히 지킨 오의의 조용한 존중",
    lines = {
      { speaker = "가후", text = "앞줄의 영광보다 뒤쪽 성벽의 안정을 챙기는 장수가 가장 오래 남는 법이오." },
      { speaker = "오의", text = "공께서도 요란한 공명 대신 긴 안정을 지켜 오시지 않으셨습니까." },
    },
  },
  [pair_key("이각", "장비")] = {
    title = "거친 서량 수령 이각과 우렁찬 함성의 장비가 들판에서 맞댄 불꽃",
    lines = {
      { speaker = "이각", text = "험한 서량 기병 앞에서도 그렇게 큰 소리를 칠 수 있는지 어디 보자!" },
      { speaker = "장비", text = "흥, 백성을 괴롭히는 무리라면 내 장팔사모가 먼저 길을 쓸어 버릴 테다!" },
    },
  },
  [pair_key("이각", "장완")] = {
    title = "거친 권력을 앞세운 이각과 고요한 내정의 장완이 마주한 선명한 대조",
    lines = {
      { speaker = "이각", text = "창고와 장부만 끼고 앉은 선비가 이 거친 난세를 버틸 수 있겠느냐?" },
      { speaker = "장완", text = "칼로 빼앗은 질서는 금세 무너지지만 차분히 다진 국력은 오래가는 법이오." },
    },
  },
  [pair_key("이각", "장임")] = {
    title = "사나운 서량 군벌 이각과 굳건한 익주의 충신 장임이 맞댄 기세",
    lines = {
      { speaker = "이각", text = "고집 센 익주 장수로구나. 협곡 하나 막았다고 천하를 다 쥔 줄 아는가." },
      { speaker = "장임", text = "의리가 있는 곳에선 좁은 고개 하나도 대군보다 단단히 버티는 법이오." },
    },
  },
  [pair_key("이각", "장포")] = {
    title = "노련한 서량 두목 이각과 패기 넘치는 젊은 호걸 장포의 정면 대치",
    lines = {
      { speaker = "이각", text = "애송이 장수가 겁도 없이 선봉 깃발을 들고 내 앞에 뛰어들었군." },
      { speaker = "장포", text = "아버님께 배운 기백이 어떤 것인지 오늘 똑똑히 보여 주겠노라!" },
    },
  },
  [pair_key("이각", "전풍")] = {
    title = "거침없는 무력가 이각과 곧은 직언의 모사 전풍이 부딪힌 냉랭한 자리",
    lines = {
      { speaker = "이각", text = "귀에 거슬리는 잔소리를 늘어놓는 선비는 내 진영에서 오래 못 버티는 법이지." },
      { speaker = "전풍", text = "직언을 막는 진영은 밖의 적보다 먼저 안의 혼란에 쓰러지는 법이오." },
    },
  },
  [pair_key("이각", "제갈근")] = {
    title = "거친 말투의 이각과 온화한 신의의 중재자 제갈근이 나눈 온도 차",
    lines = {
      { speaker = "이각", text = "빙빙 돌리는 외교 수작 따위보다 눈앞의 실속부터 내놓는 게 빠르오." },
      { speaker = "제갈근", text = "서로 약속을 지켜야 다음 교역과 평안의 길도 열릴 수 있는 법이지요." },
    },
  },
  [pair_key("이각", "진궁")] = {
    title = "거친 서량 수령 이각과 치밀한 병참의 책사 진궁이 맞댄 냉정한 시선",
    lines = {
      { speaker = "이각", text = "계획표만 길게 적어 두는 책사는 바람이 바뀌면 쓸모가 없어지는 법이지." },
      { speaker = "진궁", text = "보급과 퇴로를 챙기지 않는 군대는 아무리 사나워도 멀리 가지 못하오." },
    },
  },
  [pair_key("이각", "태사자")] = {
    title = "사나운 이각과 맑은 신의의 궁기병 태사자가 마주 선 팽팽한 긴장",
    lines = {
      { speaker = "이각", text = "활 솜씨가 제법이라는 소문은 들었으나 거친 전장에서도 통할지 궁금하군." },
      { speaker = "태사자", text = "떳떳한 신의로 선 장수의 화살은 언제나 흔들림 없이 과녁을 찾는 법이오." },
    },
  },
  [pair_key("장굉", "장비")] = {
    title = "정갈한 문장가 장굉과 호쾌한 맹장 장비가 주고받은 유쾌한 균형",
    lines = {
      { speaker = "장굉", text = "장군의 우렁찬 기세가 부럽지만 때로는 부드러운 말 한마디가 더 큰 힘을 냅니다." },
      { speaker = "장비", text = "하하, 공이 글로 길을 닦아 주면 나는 창으로 튼튼히 지켜 주면 되겠구려!" },
    },
  },
  [pair_key("장굉", "장소")] = {
    title = "강동의 두 기둥 장굉과 장소가 등불 아래 맞춘 법도와 재정의 원칙",
    lines = {
      { speaker = "장굉", text = "조정의 공문이 정갈할수록 아랫사람의 원망도 자연히 줄어드는 법이지요." },
      { speaker = "장소", text = "절제된 국고 위에 바른 법도가 서면 강동의 앞날도 오래도록 든든할 것이오." },
    },
  },
  [pair_key("가규", "노숙")] = {
    title = "치밀한 수운의 실무가 가규와 넓은 안목의 노숙이 나눈 물길과 동맹론",
    lines = {
      { speaker = "가규", text = "강과 운하가 원활히 이어져야 군량도 백성의 살림도 흔들리지 않지요." },
      { speaker = "노숙", text = "물길을 함께 열어 두고 신의를 나누면 두 고을 모두 오래 버틸 수 있소." },
    },
  },
  [pair_key("가규", "마초")] = {
    title = "단정한 내정가 가규와 호방한 기병 장수 마초가 맞춘 보급의 호흡",
    lines = {
      { speaker = "가규", text = "서량의 기병이 빠르게 달릴수록 뒤쪽 수레의 바퀴와 사료부터 챙겨 두어야 하오." },
      { speaker = "마초", text = "공의 치밀한 손길이 뒤를 받쳐 주니 말 위에서 한결 마음이 놓이는구려!" },
    },
  },
  [pair_key("가규", "손건")] = {
    title = "묵묵한 행정가 가규와 신의 깊은 사신 손건이 나눈 문서와 예의의 조화",
    lines = {
      { speaker = "가규", text = "약속한 물량과 기한을 어기지 않는 것이 외교 문서의 가장 단단한 근본이지요." },
      { speaker = "손건", text = "공처럼 성실히 뒤를 챙겨 주시는 분이 있어 사절의 길도 한결 떳떳합니다." },
    },
  },
  [pair_key("가규", "양수")] = {
    title = "성실한 실무의 가규와 번쩍이는 재치의 양수가 마주한 행정의 속도",
    lines = {
      { speaker = "가규", text = "재치 있는 해답도 좋지만 먼 날까지 남을 정확한 기록이 먼저 갖추어져야 하오." },
      { speaker = "양수", text = "공의 꼼꼼함 덕분에 제 성급한 문장도 한결 정갈하게 다듬어지는군요." },
    },
  },
  [pair_key("가규", "여포")] = {
    title = "곧은 기강의 가규와 천하무쌍의 무인 여포가 맞댄 무거운 시선",
    lines = {
      { speaker = "가규", text = "아무리 강한 창끝도 군율과 곡창이 비어 버리면 오래 버티지 못하는 법이오." },
      { speaker = "여포", text = "흥, 고집 있는 관리지만 맞는 소리까지 귀를 막을 생각은 없다!" },
    },
  },
  [pair_key("가규", "오의")] = {
    title = "보이지 않는 수로를 판 가규와 한중 변방을 지킨 오의의 조용한 공감",
    lines = {
      { speaker = "가규", text = "드러나지 않는 자리에서 땀을 흘리는 사람이 결국 전체 전선을 버티게 하지요." },
      { speaker = "오의", text = "공께서도 큰 소리 내지 않고 실속 있는 공업을 쌓아 오시지 않으셨습니까." },
    },
  },
  [pair_key("가규", "왕윤")] = {
    title = "법도를 세운 가규와 한실의 기강을 붙든 왕윤이 나눈 청렴한 다짐",
    lines = {
      { speaker = "가규", text = "흔들리는 시대일수록 관리 한 사람의 정직한 장부가 나라를 지켜 주는 법이오." },
      { speaker = "왕윤", text = "공처럼 단정한 선비가 곁에 있으니 아직 조정의 희망이 남아 있소이다." },
    },
  },
  [pair_key("가규", "우금")] = {
    title = "치밀한 수송의 가규와 엄정한 군율의 우금이 맞춘 행군과 보급 원칙",
    lines = {
      { speaker = "가규", text = "수레의 간격과 교대 시각을 맞추어 두면 긴 행군에도 낙오자가 크게 줄어듭니다." },
      { speaker = "우금", text = "현장의 규율과 후방의 치밀함이 맞물릴 때 비로소 정예군이 완성되는 법이지." },
    },
  },
  [pair_key("가규", "원소")] = {
    title = "실무를 중시하는 가규와 명문가의 기상을 품은 원소가 나눈 곡창론",
    lines = {
      { speaker = "가규", text = "기주의 넓은 들녘이 살아 있으려면 잦은 징발보다 수로와 배수 정비부터 챙기시오." },
      { speaker = "원소", text = "실속 있는 조언이구려. 곳간을 넉넉히 지켜야 큰 뜻도 펼칠 수 있을 테니." },
    },
  },
  [pair_key("가규", "원술")] = {
    title = "검소한 행정가 가규와 화려함을 즐긴 원술이 마주한 선명한 온도 차",
    lines = {
      { speaker = "가규", text = "화려한 잔치와 의례에 쓰일 재물을 수로와 성벽 보수에 돌리셔야 하오." },
      { speaker = "원술", text = "답답한 소리로군. 위엄이 있어야 천하의 인재가 회남으로 모이지 않겠느냐." },
    },
  },
  [pair_key("위연", "유선")] = {
    title = "한중을 지킨 맹장 위연과 평안을 바란 촉한 황제 유선의 조용한 보고",
    lines = {
      { speaker = "위연", text = "한중의 문턱은 제가 지켜 낼 테니 폐하께서는 성도의 민생을 돌보시옵소서." },
      { speaker = "유선", text = "장군의 오랜 수고를 잊지 않고 있소. 부디 무리하지 말고 방비를 챙겨 주시오." },
    },
  },
  [pair_key("위연", "유언")] = {
    title = "거침없는 북방 선봉 위연과 익주 관문을 걸어 잠근 유언의 온도 차",
    lines = {
      { speaker = "위연", text = "산맥 뒤에 숨어 버티기만 해선 적에게 주도권을 내줄 뿐이오!" },
      { speaker = "유언", text = "그 기개는 귀하나 먼저 성 안의 곳간과 백성부터 지켜야 나아갈 힘도 나오오." },
    },
  },
  [pair_key("위연", "유장")] = {
    title = "매서운 공격 본능의 위연과 온화한 수성을 바란 유장의 선명한 대비",
    lines = {
      { speaker = "위연", text = "풍요로운 성도가 탐나는 자들은 가만히 앉아 있다고 물러서지 않소." },
      { speaker = "유장", text = "알고는 있소. 다만 백성들에게 거친 전쟁의 짐을 지우고 싶지 않을 뿐이지." },
    },
  },
  [pair_key("위연", "유종")] = {
    title = "기습의 명장 위연과 피를 피하려 했던 젊은 영주 유종의 어긋난 시선",
    lines = {
      { speaker = "위연", text = "칼을 뽑아 볼 용기가 없다면 성문 밖으로 나가는 길부터 좁아지는 법이오." },
      { speaker = "유종", text = "싸움을 멈추어 백성들의 집을 지키려던 마음이 그리 부끄럽기만 할까요." },
    },
  },
  [pair_key("위연", "육항")] = {
    title = "불꽃 같은 돌파의 위연과 신의 깊은 방어의 육항이 맞댄 병법관",
    lines = {
      { speaker = "위연", text = "적의 허점을 찌를 순간이 오면 주저 없이 파고드는 것이 이기는 길이오!" },
      { speaker = "육항", text = "날카로운 창끝도 단단한 방진과 군율 위에 놓일 때 비로소 빛나는 법이지요." },
    },
  },
  [pair_key("위연", "장각")] = {
    title = "전장의 호령 위연과 지친 민초를 이끈 장각이 나눈 짧은 대면",
    lines = {
      { speaker = "위연", text = "들판에서 칼을 든 무리라면 군대의 법도로 정면에서 맞붙어야 하는 법이지." },
      { speaker = "장각", text = "백성이 왜 산에서 내려왔는지 묻지 않고서야 이 불길이 쉽게 멎지 않으리다." },
    },
  },
  [pair_key("위연", "조비")] = {
    title = "한중의 선봉장 위연과 법도를 세우는 위문황제 조비의 팽팽한 긴장",
    lines = {
      { speaker = "위연", text = "화려한 조칙보다 좁은 산길에서 살아남는 칼끝이 전장의 진짜 언어지!" },
      { speaker = "조비", text = "거친 무인의 기개도 인정하오. 허나 긴 세월을 지탱하는 것은 결국 제도요." },
    },
  },
  [pair_key("위연", "조식")] = {
    title = "날카로운 무장 위연과 맑은 시인 조식이 진영 뒤뜰에서 나눈 짧은 담소",
    lines = {
      { speaker = "위연", text = "피와 흙먼지가 날리는 고개에서도 글 한 줄이 병사들의 마음을 달래 주더군." },
      { speaker = "조식", text = "장군께서 변방을 지켜 주시는 수고를 맑은 시구로 잊히지 않게 적고 싶소." },
    },
  },
  [pair_key("위연", "조홍")] = {
    title = "기동전을 아는 두 맹장 위연과 조홍이 맞춘 산악 돌파의 호흡",
    lines = {
      { speaker = "위연", text = "적의 예비대가 닿기 전에 먼저 치고 빠지면 대군도 맥을 못 추는 법이지!" },
      { speaker = "조홍", text = "하하, 말발굽 소리로 판을 흔드는 솜씨가 나와 꼭 닮아 있구려!" },
    },
  },
  [pair_key("위연", "주창")] = {
    title = "날렵한 기습의 위연과 우직한 힘의 주창이 주고받은 든든한 농담",
    lines = {
      { speaker = "위연", text = "앞줄에서 적을 흔들어 놓을 테니 자네는 묵묵히 깃발을 지켜 주시게!" },
      { speaker = "주창", text = "맡겨만 두시오! 비가 오나 눈이 오나 내 방패가 밀리는 일은 없을 테니!" },
    },
  },
  [pair_key("간옹", "곽회")] = {
    title = "유쾌한 익살의 사신 간옹과 옹주 방어선을 지킨 곽회의 차분한 담소",
    lines = {
      { speaker = "간옹", text = "굳은 얼굴로 협상하면 작은 오해도 커지니 농담 한마디쯤은 보탬이 되지요." },
      { speaker = "곽회", text = "허허, 서북의 찬 바람 속에서 오랜만에 마음이 풀리는 이야기를 듣는구려." },
    },
  },
  [pair_key("간옹", "괴월")] = {
    title = "여유로운 입담의 간옹과 치밀한 현실 감각의 괴월이 나눈 형주 이야기",
    lines = {
      { speaker = "간옹", text = "다들 무거운 계산만 늘어놓을 때 가볍게 한마디 던지면 빈틈이 보이곤 하오." },
      { speaker = "괴월", text = "그 유연함이야말로 딱딱한 협상장에서 가장 까다로운 재주일지도 모르겠군." },
    },
  },
  [pair_key("간옹", "만총")] = {
    title = "자유분방한 간옹과 엄정한 법도의 만총이 주고받은 유쾌한 대조",
    lines = {
      { speaker = "간옹", text = "규율이 너무 팽팽하면 병사들이 숨 쉴 틈을 찾다가 엉뚱한 데서 실수하지요." },
      { speaker = "만총", text = "그래도 기준이 느슨해지면 성 안의 백성이 먼저 흔들리는 법이라 어쩔 수 없소." },
    },
  },
  [pair_key("간옹", "문추")] = {
    title = "능청스러운 간옹과 우직하고 호방한 하북 맹장 문추의 짧은 만남",
    lines = {
      { speaker = "간옹", text = "창끝이 아무리 매서워도 말 한마디로 싸움을 줄일 수 있다면 그게 상책이지요." },
      { speaker = "문추", text = "허허, 복잡한 말은 잘 모르지만 배짱만큼은 얕볼 수 없는 사내로구려!" },
    },
  },
  [pair_key("간옹", "반장")] = {
    title = "부드러운 직언의 간옹과 거친 야전 장수 반장이 맞댄 농담과 실리",
    lines = {
      { speaker = "간옹", text = "화낼 때 크게 소리치는 대신 웃으면서 한 발 물러서면 더 많은 걸 얻는다오." },
      { speaker = "반장", text = "말솜씨가 보통이 아니군. 술자리에서 만나면 꽤 재미있는 벗이 되겠소." },
    },
  },
  [pair_key("간옹", "방덕")] = {
    title = "넉살 좋은 간옹과 말수 적은 충직한 무장 방덕의 따뜻한 안부",
    lines = {
      { speaker = "간옹", text = "그렇게 무거운 갑옷을 입고 늘 묵묵히 서 계시면 어깨가 굳어 버리지 않소?" },
      { speaker = "방덕", text = "덕분에 마음이 조금 가벼워지는구려. 전선에서의 농담도 꽤 큰 힘이 되오." },
    },
  },
  [pair_key("간옹", "방통")] = {
    title = "익살로 세상을 푼 간옹과 능청스러운 지혜의 방통이 나눈 통쾌한 웃음",
    lines = {
      { speaker = "간옹", text = "다들 겉모습과 체면만 따지다가 정작 중요한 실속을 놓치곤 하지요." },
      { speaker = "방통", text = "하하, 공과는 말없이도 속내를 훤히 들여다볼 수 있을 듯하구려!" },
    },
  },
  [pair_key("간옹", "법정")] = {
    title = "유머로 긴장을 푼 간옹과 매서운 계산의 법정이 나눈 성도 입성 회고",
    lines = {
      { speaker = "간옹", text = "칼을 뽑지 않고 성문이 열린 날만큼 보람찬 순간도 드물지 않았겠소?" },
      { speaker = "법정", text = "공의 담백한 설득 덕분에 병사들과 백성들이 피를 덜 흘릴 수 있었지요." },
    },
  },
  [pair_key("간옹", "비의")] = {
    title = "넉넉한 웃음의 간옹과 온화한 조율의 비의가 맞춘 조정의 분위기",
    lines = {
      { speaker = "간옹", text = "모두가 얼굴을 붉힐 때 작은 웃음 하나가 다툼을 끝내 주곤 하는 법이지." },
      { speaker = "비의", text = "어르신의 여유로운 품격 덕분에 저도 화합의 길을 한결 수월히 찾고 있습니다." },
    },
  },
  [pair_key("간옹", "사마사")] = {
    title = "자유로운 간옹과 냉철히 절제를 지킨 사마사의 조용한 시선 교차",
    lines = {
      { speaker = "간옹", text = "어깨의 힘을 조금만 빼셔도 주변 사람들이 훨씬 편하게 다가올 겁니다." },
      { speaker = "사마사", text = "허허, 무거운 조정의 공기 속에서도 공 같은 분이 있으면 숨이 트이는군요." },
    },
  },
  [pair_key("여포", "오의")] = {
    title = "천하무쌍의 무인 여포와 묵묵히 한중을 지킨 숙장 오의의 선명한 대조",
    lines = {
      { speaker = "여포", text = "적토마로 단숨에 뚫고 들어오면 굳건한 성문도 그리 오래 못 버티는 법이지!" },
      { speaker = "오의", text = "화려한 돌파보다 오랜 세월 대열을 지키는 성실함이 결국 남는 법이오." },
    },
  },
  [pair_key("여포", "유언")] = {
    title = "거침없는 여포의 기세와 익주의 문을 굳게 닫은 유언의 서늘한 거리",
    lines = {
      { speaker = "여포", text = "높은 산맥 뒤에 숨어 지내면 천하가 조용히 지나갈 줄 아시는가?" },
      { speaker = "유언", text = "거친 중원의 불길이 넘어오지 않게 내 땅의 울타리부터 지키는 것뿐이오." },
    },
  },
  [pair_key("여포", "유표")] = {
    title = "들판의 호랑이 여포와 형주 학당을 품은 유표가 나눈 힘과 예의",
    lines = {
      { speaker = "여포", text = "글만 읽는 선비들이 가득한 성이 칼바람 앞에서도 온전할 수 있겠소?" },
      { speaker = "유표", text = "칼은 잠시 다스릴 뿐이나 학문과 인심은 오래도록 백성을 지켜 주는 법이지." },
    },
  },
  [pair_key("여포", "이엄")] = {
    title = "방천화극의 위세와 백제성 수운을 쥔 이엄의 현실적인 보급 문답",
    lines = {
      { speaker = "여포", text = "싸울 준비는 끝났으니 뒤쪽 군량 수레나 지체 없이 따라붙게 하시오!" },
      { speaker = "이엄", text = "아무리 빠른 기병이라도 말 먹이와 쌀가마니가 끊기면 한 걸음도 못 가는 법이오." },
    },
  },
  [pair_key("여포", "장각")] = {
    title = "천하무쌍의 무장과 굶주린 민초를 이끈 장각이 마주 선 팽팽한 밤",
    lines = {
      { speaker = "여포", text = "하늘의 뜻을 말하기 전에 내 방천화극 앞에서 대열부터 세워 보아라!" },
      { speaker = "장각", text = "강한 무력만으로는 지친 백성의 배고픔과 원망을 잠재울 수 없느니라." },
    },
  },
  [pair_key("여포", "장익")] = {
    title = "맹렬한 돌격의 여포와 흔들림 없는 방비의 장익이 맞댄 전장의 호흡",
    lines = {
      { speaker = "여포", text = "좁은 길목을 막아서고 물러서지 않겠다니 제법 배짱 있는 장수로군!" },
      { speaker = "장익", text = "무리한 공세를 막고 백성의 하루를 지켜 내는 것이 내 무인의 도리요." },
    },
  },
  [pair_key("여포", "장임")] = {
    title = "거친 천하무쌍과 익주의 충직한 명장 장임이 나눈 기개와 신의",
    lines = {
      { speaker = "여포", text = "좋은 창술과 담력이 아깝군. 더 넓은 들판으로 나와 겨루어 보지 않겠나?" },
      { speaker = "장임", text = "화려한 이름보다 맡은 고개와 주군을 지키는 신의가 제겐 더 무겁소." },
    },
  },
  [pair_key("여포", "장제")] = {
    title = "적토마의 여포와 서량 변방을 누빈 숙장 장제가 주고받은 기병 담소",
    lines = {
      { speaker = "여포", text = "서량 말의 지구력과 내 기병의 속도가 맞물리면 들판을 휩쓸 수 있지!" },
      { speaker = "장제", text = "말발굽이 거친 만큼 물길과 퇴로 표식까지 챙겨야 오래 달릴 수 있는 법이오." },
    },
  },
  [pair_key("여포", "장포")] = {
    title = "천하무쌍의 무인과 패기 넘치는 젊은 장수 장포의 불꽃 같은 비무",
    lines = {
      { speaker = "여포", text = "겁 없이 내 창끝 앞에 뛰어드는 꼴이 꽤 당돌하고 볼 만하구나!" },
      { speaker = "장포", text = "이름값에 주눅 들지 않고 정면에서 한 합 제대로 받아 내겠노라!" },
    },
  },
  [pair_key("여포", "전풍")] = {
    title = "호방한 맹장 여포와 곧은 직언의 모사 전풍이 부딪힌 서늘한 온도 차",
    lines = {
      { speaker = "여포", text = "잔소리만 길어지면 앞줄에서 뛰어야 할 장수의 기세만 꺾이는 법이오!" },
      { speaker = "전풍", text = "앞줄의 용맹이 빛나려면 먼저 뒷줄의 신중한 계산과 보급이 바로 서야 하오." },
    },
  },
  [pair_key("태사자", "화타")] = {
    title = "맑은 신의의 궁기병 태사자와 상처를 돌본 명의 화타의 따뜻한 대면",
    lines = {
      { speaker = "태사자", text = "어르신께서 약초를 달여 주신 덕분에 병사들이 다시 활을 들 수 있었습니다." },
      { speaker = "화타", text = "동료를 아끼는 장수의 곧은 마음이야말로 가장 좋은 보약이라네." },
    },
  },
  [pair_key("태사자", "화흠")] = {
    title = "강동의 의리파 무장 태사자와 절제의 노재상 화흠이 나눈 군정 담소",
    lines = {
      { speaker = "태사자", text = "전선에서 땀 흘린 장병들의 보급만큼은 제때 닿도록 살펴 주시구려." },
      { speaker = "화흠", text = "군더더기를 덜어 낸 국고에서 변방의 화살과 군량부터 우선 챙기고 있소." },
    },
  },
  [pair_key("태사자", "황보숭")] = {
    title = "신의 깊은 태사자와 엄정한 기율의 노장 황보숭이 주고받은 존경",
    lines = {
      { speaker = "태사자", text = "어지러운 전장에서도 끝까지 흐트러지지 않으신 어르신의 기율이 큰 본보기요." },
      { speaker = "황보숭", text = "약속을 소중히 여기는 젊은 장수가 있어 앞날이 한결 든든하구려." },
    },
  },
  [pair_key("태사자", "황조")] = {
    title = "강동의 활잡이 태사자와 강하 물길을 막아선 황조의 팽팽한 물가 대면",
    lines = {
      { speaker = "태사자", text = "강변의 안개가 짙어도 떳떳한 승부를 피할 생각은 조금도 없소." },
      { speaker = "황조", text = "험한 물살 위에서 내 배를 넘어가기가 그리 쉽지는 않을 것이오." },
    },
  },
  [pair_key("하후돈", "황보숭")] = {
    title = "묵묵히 보와 제방을 쌓은 하후돈과 기율의 명장 황보숭의 공감",
    lines = {
      { speaker = "하후돈", text = "싸움이 끝난 뒤 백성의 농토와 제방을 손보는 일이 장수의 진짜 도리요." },
      { speaker = "황보숭", text = "공처럼 몸소 흙탕물에 뛰어드는 숙장이 있어 나라의 뿌리가 버티는 법이지." },
    },
  },
  [pair_key("하후돈", "황조")] = {
    title = "곧은 군율의 위군 숙장과 강하 포구를 지킨 황조의 묵직한 대치",
    lines = {
      { speaker = "하후돈", text = "거친 물길을 지키느라 애쓰는 줄은 아나 무턱대고 대립해선 얻는 게 없소." },
      { speaker = "황조", text = "내 포구의 문턱을 지키는 건 장수로서 물러설 수 없는 몫일 뿐이오." },
    },
  },
  [pair_key("하후패", "황조")] = {
    title = "산악의 전선을 누빈 하후패와 강하 물길을 익힌 황조의 지형 문답",
    lines = {
      { speaker = "하후패", text = "산길은 고갯마루의 바람을, 강변은 암초와 물결을 먼저 읽어야 하는 법이지." },
      { speaker = "황조", text = "발로 뛰며 지형을 익힌 장수끼리는 말없이도 통하는 데가 있구려." },
    },
  },
  [pair_key("화타", "황보숭")] = {
    title = "병영의 역병을 막은 명의 화타와 엄정한 군율의 황보숭의 고요한 협력",
    lines = {
      { speaker = "화타", text = "장군께서 진영의 우물과 청결을 엄히 다스려 주신 덕분에 병자가 크게 줄었소." },
      { speaker = "황보숭", text = "어르신의 정성 어린 처방이 수많은 병사의 목숨을 구해 준 덕분이지요." },
    },
  },
  [pair_key("하후연", "손권")] = {
    title = "신속한 기병 돌파의 하후연과 강동의 균형을 지킨 손권의 팽팽한 시선",
    lines = {
      { speaker = "하후연", text = "강변의 방비가 느슨해지는 순간이라면 내 기병대가 지체 없이 파고들겠소!" },
      { speaker = "손권", text = "그만큼 강동의 물길과 목책을 단단히 세워 두고 대비해 두었소이다." },
    },
  },
  [pair_key("하후연", "노숙")] = {
    title = "번개 같은 행군의 하후연과 먼 판세를 재는 노숙의 차분한 온도 차",
    lines = {
      { speaker = "하후연", text = "망설이는 동안 기회는 바람처럼 지나가니 빨리 치고 나가는 게 상책이지." },
      { speaker = "노숙", text = "그 빠른 걸음 뒤를 받칠 보급과 동맹의 무게도 함께 살피셔야 오래갑니다." },
    },
  },
  [pair_key("감택", "괴월")] = {
    title = "침착한 학자 감택과 형주의 균형을 잰 괴월이 나눈 조용한 내정론",
    lines = {
      { speaker = "감택", text = "번잡한 시국일수록 맑은 기준을 세워 두면 흔들림이 크게 줄어드는 법이오." },
      { speaker = "괴월", text = "공의 정갈한 학풍이 형주의 차분한 실리와 잘 맞닿는 듯하구려." },
    },
  },
  [pair_key("감택", "노식")] = {
    title = "강동의 온후한 스승 감택과 조정의 곧은 노스승 노식의 깊은 존중",
    lines = {
      { speaker = "감택", text = "어르신이 지켜 오신 청렴한 학덕이 난세의 어린 선비들에게 큰 등불이 됩니다." },
      { speaker = "노식", text = "먼 강동에서도 경전을 읽는 소리가 끊이지 않는다니 마음이 참 따뜻하구려." },
    },
  },
  [pair_key("감택", "등애")] = {
    title = "단정한 서재의 감택과 둔전 현장을 누빈 등애가 맞댄 실용의 지혜",
    lines = {
      { speaker = "감택", text = "좋은 기록이 있어도 결국 들녘의 수확과 이어져야 백성에게 도움이 되지요." },
      { speaker = "등애", text = "공께서 세입 장부를 깔끔히 정리해 주시니 물길 공사도 한결 수월해졌습니다." },
    },
  },
  [pair_key("감택", "마초")] = {
    title = "고요한 문사 감택과 서량의 호탕한 기병 장수 마초가 나눈 도리의 무게",
    lines = {
      { speaker = "감택", text = "드높은 무용이 바른 명분과 예의 위에 놓일 때 비로소 천하가 따르는 법이오." },
      { speaker = "마초", text = "어르신의 맑은 가르침을 새겨 백성을 지켜 내는 창끝으로 삼겠소!" },
    },
  },
  [pair_key("감택", "미축")] = {
    title = "청빈한 학자 감택과 든든한 재력의 미축이 나눈 신의와 살림의 조화",
    lines = {
      { speaker = "감택", text = "어려운 시절에 집안의 재물을 털어 의리를 지킨 공의 품격이 귀합니다." },
      { speaker = "미축", text = "어르신의 바른 학식 덕분에 우리 진영의 기틀도 한층 단정해졌지요." },
    },
  },
  [pair_key("감택", "비의")] = {
    title = "차분한 강동의 원로 감택과 온화한 균형의 비의가 나눈 화합의 담소",
    lines = {
      { speaker = "감택", text = "다투는 목소리가 커질수록 공처럼 고요히 중심을 잡아 주는 이가 필요하오." },
      { speaker = "비의", text = "어르신의 맑은 태도를 본받아 갈등보다 화해의 길을 먼저 찾고 있습니다." },
    },
  },
  [pair_key("감택", "사섭")] = {
    title = "강동의 학덕 감택과 남방 교주를 다스린 사섭이 나눈 평안의 안부",
    lines = {
      { speaker = "감택", text = "먼 바닷가 포구에서도 예악과 학당이 온전히 이어진다니 참 반갑구려." },
      { speaker = "사섭", text = "강동과 교주가 서신과 서적을 나누며 이 난세의 등불을 함께 지켜 갑시다." },
    },
  },
  [pair_key("감택", "서서")] = {
    title = "맑은 선비 감택과 담백한 신의의 서서가 등불 아래 나눈 조용한 교감",
    lines = {
      { speaker = "감택", text = "요란한 공훈을 다투지 않고 자리를 지키는 성품이 어찌 그리 맑으시오." },
      { speaker = "서서", text = "어르신의 곧은 학풍을 가까이서 뵐 수 있어 오늘 하루가 참 고요합니다." },
    },
  },
  [pair_key("감택", "서성")] = {
    title = "정갈한 문사 감택과 강안 방어를 책임진 서성의 듬직한 인사",
    lines = {
      { speaker = "감택", text = "장강을 지키는 든든한 방패 덕분에 성 안의 학당도 밤마다 평온하구려." },
      { speaker = "서성", text = "어르신께서 조정을 맑게 다듬어 주시니 전선 병사들도 마음 놓고 버팁니다." },
    },
  },
  [pair_key("감택", "손건")] = {
    title = "강동의 감택과 온화한 사신 손건이 나눈 동맹과 예법의 이야기",
    lines = {
      { speaker = "감택", text = "먼 길을 오가며 양쪽의 오해를 녹여 주신 공의 노고가 적지 않으시오." },
      { speaker = "손건", text = "예법과 신의를 지켜 주는 어르신이 계시기에 사신의 말에도 힘이 실립니다." },
    },
  },
  [pair_key("원소", "유선")] = {
    title = "하북의 명문 주군 원소와 평안을 바란 촉한 황제 유선의 조용한 대비",
    lines = {
      { speaker = "원소", text = "수많은 인재를 모아 두고도 결단이 늦으면 좋은 기회를 놓치는 법이지." },
      { speaker = "유선", text = "무리한 싸움을 피해 백성이 쉬도록 살피는 일도 결코 가볍진 않소." },
    },
  },
  [pair_key("원소", "유종")] = {
    title = "하북 사주를 거느린 원소와 형주의 평안을 지키려 한 젊은 영주 유종",
    lines = {
      { speaker = "원소", text = "큰 세력을 물려받았을수록 주변의 눈치보다 중심의 의지가 먼저 서야 하오." },
      { speaker = "유종", text = "무거운 자리를 지키며 백성들의 눈물을 덜 흘리게 하는 일이 쉽지 않군요." },
    },
  },
  [pair_key("원소", "육항")] = {
    title = "명문의 위엄을 세운 원소와 신의와 규율로 버틴 명장 육항의 문답",
    lines = {
      { speaker = "원소", text = "하북의 대군을 모을 때도 가장 먼저 따진 것은 명분과 기풍이었소." },
      { speaker = "육항", text = "좋은 명분 위에 엄정한 군율과 결단이 더해져야 끝내 이기는 법이지요." },
    },
  },
  [pair_key("원소", "장완")] = {
    title = "화려한 참모진을 둔 원소와 묵묵히 곡창을 채운 장완의 내정 대조",
    lines = {
      { speaker = "원소", text = "기주의 넉넉한 들녘 덕분에 대군을 일으키는 일이 어렵진 않았소." },
      { speaker = "장완", text = "들녘이 넉넉할수록 낭비를 줄이고 긴 세월을 내다보는 절제가 필요합니다." },
    },
  },
  [pair_key("원소", "장임")] = {
    title = "하북의 명문 주군과 익주의 충직한 무장 장임이 나눈 신의의 무게",
    lines = {
      { speaker = "원소", text = "명성을 좇아 모인 장수보다 묵묵히 자리를 지키는 장수가 더 귀한 법이지." },
      { speaker = "장임", text = "한 번 섬긴 주군과 맡은 고개를 끝까지 지켜 내는 것이 제 도리입니다." },
    },
  },
  [pair_key("원소", "장포")] = {
    title = "웅대한 기상의 원소와 패기 넘치는 젊은 장수 장포의 짧은 문답",
    lines = {
      { speaker = "원소", text = "젊은 호걸의 눈빛이 살아 있으니 선봉의 사기도 덩달아 오르겠구려." },
      { speaker = "장포", text = "망설이지 않고 가장 앞줄에서 길을 여는 것이 제 방식이옵니다!" },
    },
  },
  [pair_key("원소", "전위")] = {
    title = "사주의 주군 원소와 쌍철극으로 문턱을 지킨 전위의 묵직한 조우",
    lines = {
      { speaker = "원소", text = "말없이 진영의 입구를 막아선 위세가 어지간한 정예 부대보다 무겁군." },
      { speaker = "전위", text = "맡은 문턱을 내주는 법은 없다! 어떤 적도 내 앞을 못 지나가오!" },
    },
  },
  [pair_key("원소", "제갈각")] = {
    title = "참모들의 의견을 모은 원소와 날카로운 젊은 재사 제갈각의 시선",
    lines = {
      { speaker = "원소", text = "지혜로운 이들이 많으면 논의가 깊어져 더 넓은 길을 보게 되는 법이오." },
      { speaker = "제갈각", text = "허나 논의가 길어져 시기를 놓치면 그 지혜도 빛을 바래기 마련이지요." },
    },
  },
  [pair_key("원소", "제갈근")] = {
    title = "하북의 명문 주군 원소와 온화한 중재자 제갈근이 나눈 화합의 뜻",
    lines = {
      { speaker = "원소", text = "여러 목소리를 하나로 묶어 내는 솜씨가 얼마나 어려운지 잘 아오." },
      { speaker = "제갈근", text = "서로 다른 의견의 장점을 살려 주는 포용력이 곧 큰 세력의 기틀입니다." },
    },
  },
  [pair_key("원소", "조비")] = {
    title = "구세력의 명문 원소와 법도를 다듬은 위문황제 조비의 차분한 회고",
    lines = {
      { speaker = "원소", text = "시대가 바뀌어도 명분과 인재를 아끼는 뜻만큼은 쉽게 잊히지 않더군." },
      { speaker = "조비", text = "그 위에 흔들리지 않는 제도와 결단을 세워 두어야 오래 버티는 법이지요." },
    },
  },
  [pair_key("채모", "채옹")] = {
    title = "형주 수군을 지휘한 채모와 맑은 기록을 지킨 노학자 채옹의 담소",
    lines = {
      { speaker = "채모", text = "장강 물길을 안전히 열어 두어야 서신과 서적도 제때 오가는 법이오." },
      { speaker = "채옹", text = "어지러운 세월에도 물길과 학당을 함께 지켜 준 노고가 적지 않구려." },
    },
  },
  [pair_key("채모", "축융")] = {
    title = "형주 수군의 물안개 전법과 남중 여걸 축융의 거침없는 산악 기세",
    lines = {
      { speaker = "채모", text = "배 위에서는 노의 박자와 바람의 결을 읽는 눈이 승부를 가르오." },
      { speaker = "축융", text = "물 위든 숲속이든 상대가 눈치채기 전에 먼저 흔드는 쪽이 이기는 거지!" },
    },
  },
  [pair_key("채모", "한당")] = {
    title = "형주 수군 도독 채모와 강동 수군의 오랜 버팀목 한당의 물길 문답",
    lines = {
      { speaker = "채모", text = "안개 낀 밤에 암초를 비껴가는 솜씨는 오랜 세월 배를 타 본 장수만 알지요." },
      { speaker = "한당", text = "그렇소. 뱃머리를 지켜 온 땀과 신의가 전선의 가장 든든한 방패구려." },
    },
  },
  [pair_key("채모", "한복")] = {
    title = "강변 포구를 관리한 채모와 기주 곡창을 돌본 한복의 수운 협의",
    lines = {
      { speaker = "채모", text = "곡식 수송선은 바람이 잔잔한 새벽에 묶어 보내면 손실이 크게 줄어듭니다." },
      { speaker = "한복", text = "세심한 수운 안목 덕분에 기주의 알곡도 한결 안전히 오가겠구려." },
    },
  },
  [pair_key("채모", "한수")] = {
    title = "장강의 파도를 잰 채모와 서량 협곡의 바람을 읽은 한수의 냉정한 교차",
    lines = {
      { speaker = "채모", text = "물의 흐름을 거슬러 오르려 애쓰기보다 물결의 방향을 타는 편이 낫소." },
      { speaker = "한수", text = "서량의 모래바람 속에서도 순리를 타되 퇴로 하나는 늘 품고 달리지." },
    },
  },
  [pair_key("초선", "한당")] = {
    title = "고요한 지혜의 초선과 오랜 파도를 견뎌 온 강동 노장 한당의 따뜻한 인사",
    lines = {
      { speaker = "초선", text = "오랜 세월 묵묵히 깃발을 지켜 오신 어르신의 성실함이 참 귀합니다." },
      { speaker = "한당", text = "지친 병영의 마음을 다독여 주는 따뜻한 말 한마디도 큰 힘이 되지요." },
    },
  },
  [pair_key("초선", "한복")] = {
    title = "달빛 아래 평안을 바란 초선과 기주의 안녕을 걱정한 한복의 조용한 담소",
    lines = {
      { speaker = "초선", text = "칼을 덜 뽑고 백성들이 편히 쉴 길을 찾으시려는 마음이 잘 전해지네요." },
      { speaker = "한복", text = "어수선한 시대에도 마음을 헤아려 주는 말벗이 있어 큰 위로가 되오." },
    },
  },
  [pair_key("초선", "한수")] = {
    title = "맑은 통찰의 초선과 냉철한 서량 수령 한수가 주고받은 짧은 문답",
    lines = {
      { speaker = "초선", text = "거친 바람 속에서도 사람의 마음을 읽는 눈이 가장 날카로운 무기더군요." },
      { speaker = "한수", text = "소란한 들판에서 조용히 중심을 지키는 솜씨 역시 결코 가볍지 않소." },
    },
  },
  [pair_key("축융", "한복")] = {
    title = "호방한 남중 여걸 축융과 온화한 기주 자사 한복의 선명한 온도 차",
    lines = {
      { speaker = "축융", text = "창고가 가득 찼는데도 그리 망설이다간 호랑이 떼가 먼저 들이닥칠 거요!" },
      { speaker = "한복", text = "그만큼 백성들의 들녘이 불타지 않기를 바라는 마음이 무거울 뿐이라오." },
    },
  },
  [pair_key("축융", "한수")] = {
    title = "남중의 붉은 불꽃 축융과 서량의 냉철한 수령 한수가 나눈 변방의 생존법",
    lines = {
      { speaker = "축융", text = "험한 고개와 숲을 제 집처럼 누비는 기질은 서량이나 남중이나 비슷하군!" },
      { speaker = "한수", text = "맞소. 중원의 대군이 놓치는 길목을 먼저 쥐는 쪽이 오래 버티는 법이지." },
    },
  },
  [pair_key("곽사", "곽회")] = {
    title = "거친 서량 수령 곽사와 침착한 옹주 수비의 곽회가 맞댄 서북 전선",
    lines = {
      { speaker = "곽사", text = "모래바람 속에서 살아남으려면 먼저 칼을 뽑고 기세를 잡는 게 빠르오!" },
      { speaker = "곽회", text = "그래도 초소와 군율이 흔들리면 거센 기병도 오래 버티지 못하는 법이지." },
    },
  },
  [pair_key("곽사", "노숙")] = {
    title = "거침없는 곽사와 넓은 안목의 노숙이 나눈 실리와 동맹의 거리",
    lines = {
      { speaker = "곽사", text = "먼 날의 약속보다 오늘 당장 손에 쥘 곡식과 마필이 먼저 아니오?" },
      { speaker = "노숙", text = "오늘의 작은 이익을 참을 줄 알아야 더 큰 평안과 신뢰가 열립니다." },
    },
  },
  [pair_key("곽사", "만총")] = {
    title = "사나운 곽사와 엄정한 수성의 만총이 성문 안팎에서 마주한 법도",
    lines = {
      { speaker = "곽사", text = "조금 거칠어도 이기는 장수가 최고지, 법도만 따지다간 늦어 버리오." },
      { speaker = "만총", text = "성 안의 백성과 군율이 바로 서 있어야 이긴 뒤에도 자리를 지키지요." },
    },
  },
  [pair_key("곽사", "맹획")] = {
    title = "서량의 거친 두목 곽사와 남중의 호탕한 수령 맹획이 나눈 야성의 웃음",
    lines = {
      { speaker = "곽사", text = "중원 선비들의 잔소리보다 우리처럼 배짱으로 부딪히는 게 훨씬 시원하군!" },
      { speaker = "맹획", text = "하하, 험한 땅에서 자란 사내끼리는 말이 길 필요도 없는 법이지!" },
    },
  },
  [pair_key("곽사", "문추")] = {
    title = "서량 철기의 곽사와 하북의 호방한 맹장 문추가 들판에서 맞댄 창끝",
    lines = {
      { speaker = "곽사", text = "하북에서 이름 높은 장수라니 내 창끝을 받아 낼 힘이 있는지 보자!" },
      { speaker = "문추", text = "겁먹을 것 없으니 정면에서 시원하게 한 합 겨루어 보세나!" },
    },
  },
  [pair_key("곽사", "반장")] = {
    title = "거친 입담의 곽사와 강동 야전의 반장이 주고받은 팽팽한 기세",
    lines = {
      { speaker = "곽사", text = "전선에선 험하게 몰아붙이는 쪽이 결국 상대의 숨을 끊는 법이지." },
      { speaker = "반장", text = "흥, 나도 거칠기론 누구에게 뒤지지 않으니 만만히 보진 마시게!" },
    },
  },
  [pair_key("곽사", "방덕")] = {
    title = "난폭한 서량 수령 곽사와 곧은 신의의 무장 방덕이 마주 선 침묵",
    lines = {
      { speaker = "곽사", text = "같은 서량 바람을 맞고도 자네는 어찌 그리 반듯하고 말이 적은가." },
      { speaker = "방덕", text = "칼은 백성을 지키고 맹세를 이을 때 써야 부끄럽지 않은 법이오." },
    },
  },
  [pair_key("곽사", "방통")] = {
    title = "거침없는 무력가 곽사와 능청스러운 지략의 방통이 나눈 온도 차",
    lines = {
      { speaker = "곽사", text = "빙빙 돌리며 웃기만 하는 책사 속내는 도무지 알 수가 없구려." },
      { speaker = "방통", text = "허허, 복잡한 매듭은 힘으로 당기는 것보다 슬쩍 푸는 게 더 빠른 법이지요." },
    },
  },
  [pair_key("곽사", "법정")] = {
    title = "사나운 곽사와 서늘한 계산의 법정이 주고받은 전장의 현실 문답",
    lines = {
      { speaker = "곽사", text = "말 많은 책사들 가운데서도 공의 눈빛만큼은 꽤 매섭구려." },
      { speaker = "법정", text = "거친 힘에도 빈틈이 열릴 때가 있으니 그 순간을 놓치지 않을 뿐이오." },
    },
  },
  [pair_key("곽사", "사마사")] = {
    title = "폭풍 같은 곽사와 얼음처럼 절제된 사마사의 선명한 시선 대비",
    lines = {
      { speaker = "곽사", text = "표정 하나 바꾸지 않는 걸 보니 꽤 담력이 두둑한 양반이로군." },
      { speaker = "사마사", text = "소란스러운 위압에 흔들리면 조정의 질서를 세울 수 없는 법이지." },
    },
  },
  [pair_key("장비", "손견")] = {
    title = "장비와 손견, 강동의 맹호와 연인의 폭뢰가 나눈 호쾌한 눈빛",
    lines = {
      { speaker = "장비", text = "강동의 맹호라더니 적진 앞에서도 걸음이 한 치도 물러서지 않는구려!" },
      { speaker = "손견", text = "그대의 장팔사모 역시 천둥을 품었구먼. 전장에서 다시 만납시다." },
    },
  },
  [pair_key("장비", "왕랑")] = {
    title = "장비의 우렁찬 호통과 왕랑의 굳은 의관이 마주한 짧은 대치",
    lines = {
      { speaker = "장비", text = "말만 길게 늘어놓는다고 병사들의 배가 부르거나 성벽이 굳어지지는 않소!" },
      { speaker = "왕랑", text = "조정의 예법과 명분 또한 군사를 움직이는 큰 기둥임을 잊지 마시오." },
    },
  },
  [pair_key("장비", "왕윤")] = {
    title = "장비와 왕윤, 묵직한 의기와 깊은 사려가 교차한 도성의 밤",
    lines = {
      { speaker = "장비", text = "사도께서 간신들을 바로잡으시려거든 칼날을 쓸 때도 주저 마십시오." },
      { speaker = "왕윤", text = "장군의 그 직설적인 충심이 난세의 어둠 속에서 오히려 큰 힘이 되오." },
    },
  },
  [pair_key("장비", "요화")] = {
    title = "장비와 요화, 백전노장과 선봉 맹장이 주고받은 든든한 격려",
    lines = {
      { speaker = "요화", text = "선봉 길이 험하더라도 뒤따르는 본진의 보급선은 제가 끝까지 지키겠습니다." },
      { speaker = "장비", text = "하하! 요화 자네가 등 뒤를 맡아 주면 앞만 보고 달려도 마음이 놓이는군." },
    },
  },
  [pair_key("장비", "우금")] = {
    title = "장비의 파격적 돌격과 우금의 철벽 군율이 부딪힌 강변 진지",
    lines = {
      { speaker = "우금", text = "아무리 용맹해도 진형과 깃발을 잃은 군사는 오래 버티지 못한다." },
      { speaker = "장비", text = "규율이 단단하다면 내 창끝으로 그 틈새부터 시원하게 뚫어 주마!" },
    },
  },
  [pair_key("장비", "유언")] = {
    title = "장비와 유언, 험준한 익주 산길에서 나눈 짧은 경계와 예의",
    lines = {
      { speaker = "장비", text = "파촉의 산세가 험해 수레가 더디니 초소와 길목부터 넓혀 두어야 하오." },
      { speaker = "유언", text = "변방 방비에 힘써 주는 장군의 노고를 잊지 않고 군량을 준비하겠소." },
    },
  },
  [pair_key("장비", "유장")] = {
    title = "장비의 직언과 유장의 조심스러운 태도가 엇갈린 익주 성문 앞",
    lines = {
      { speaker = "장비", text = "성문을 걸어 잠근 채 망설이기만 해서는 백성들을 지켜 낼 수 없소!" },
      { speaker = "유장", text = "백성들의 피를 덜 흘릴 길이 있다면 언제든 조용히 귀를 기울이겠소." },
    },
  },
  [pair_key("장비", "이엄")] = {
    title = "장비와 이엄, 강직한 기개와 치밀한 군정이 맞부딪힌 군영 회동",
    lines = {
      { speaker = "이엄", text = "군량 운송 일정을 어기면 전선의 공세 전체가 흔들릴 수밖에 없습니다." },
      { speaker = "장비", text = "알았소! 보급 마차는 손대지 않고 선봉 돌격 날짜에 맞춰 진군하지." },
    },
  },
  [pair_key("장비", "장소")] = {
    title = "장비의 호탕한 기백과 장소의 단호한 법도가 마주 선 강동 회랑",
    lines = {
      { speaker = "장소", text = "난폭한 기세만으로 나라를 세우면 민심은 곧 등을 돌리기 마련이오." },
      { speaker = "장비", text = "내 성미는 급해도 죄 없는 백성을 건드리는 법은 결코 없으니 안심하시오." },
    },
  },
  [pair_key("장비", "장수")] = {
    title = "장비와 장수, 밤안개 낀 진영에서 창끝을 겨누며 나눈 긴장된 문답",
    lines = {
      { speaker = "장수", text = "경계선 밖에서 불빛을 숨기고 접근한 담력만큼은 높이 사 주겠소." },
      { speaker = "장비", text = "서로의 창술이 녹슬지 않았음을 확인했으니 오늘은 여기서 물러나지." },
    },
  },
  [pair_key("유표", "장각")] = {
    title = "유표의 유려한 통치론과 장각의 거센 민중 열기가 엇갈린 형주 객사",
    lines = {
      { speaker = "유표", text = "백성이 배부르고 글소리가 끊이지 않으면 난리의 씨앗도 자라지 않는 법이오." },
      { speaker = "장각", text = "기근에 지친 농민들에게 경전의 구절이 밥을 대신해 주지는 못합니다." },
    },
  },
  [pair_key("유표", "장굉")] = {
    title = "유표와 장굉, 장강 양안의 문치와 학문을 논하며 나눈 차 한 잔",
    lines = {
      { speaker = "장굉", text = "강동과 형주가 물길을 열어 교류하면 백성들의 살림이 크게 나아질 것입니다." },
      { speaker = "유표", text = "칼보다 붓과 배가 먼저 오가는 세상이 된다면 나 역시 기꺼이 손을 잡겠소." },
    },
  },
  [pair_key("유표", "장임")] = {
    title = "유표와 장임, 형주와 익주의 험준한 경계 산맥을 살피며 나눈 안보 대화",
    lines = {
      { speaker = "장임", text = "삼협을 끼고 있는 두 땅은 서로 경계하되 외적을 막을 땐 힘을 합쳐야 하오." },
      { speaker = "유표", text = "장군의 단단한 충의가 서쪽 변방을 지켜 주고 있으니 마음이 한결 놓이는구려." },
    },
  },
  [pair_key("유표", "장제")] = {
    title = "유표와 장제, 형주 북쪽 국경의 유랑 군세를 앞에 두고 오간 냉정한 타협",
    lines = {
      { speaker = "장제", text = "배고픈 군사가 남쪽으로 흘러드니 군량 한 가마니가 전쟁을 막아 줄 것이오." },
      { speaker = "유표", text = "국경을 지키는 질서만 지켜 준다면 형주의 창고에서 양식을 나누어 주겠소." },
    },
  },
  [pair_key("유표", "장포")] = {
    title = "유표와 장포, 원로의 신중한 경륜과 젊은 맹장의패기가 만난 회랑",
    lines = {
      { speaker = "장포", text = "어르신께서는 너무 오래 망설이십니다. 좋은 기회는 눈 깜짝할 새 지나갑니다!" },
      { speaker = "유표", text = "젊은이의 패기가 부럽구나. 다만 한 번 낸 군사는 백성의 삶과 직결된다는 걸 잊지 마라." },
    },
  },
  [pair_key("유표", "전위")] = {
    title = "유표와 전위, 형주 관아 문턱을 지키는 묵묵한 철갑 호위의 위엄",
    lines = {
      { speaker = "유표", text = "말수 적은 호위 무사일수록 주군을 향한 마음이 바위처럼 굳은 법이지." },
      { speaker = "전위", text = "불필요한 말은 사양하겠습니다. 맡은 문턱만 빈틈없이 지키겠습니다." },
    },
  },
  [pair_key("유표", "전풍")] = {
    title = "유표와 전풍, 직언의 날카로움과 원만한 관용이 교차한 누각 문답",
    lines = {
      { speaker = "전풍", text = "우유부단한 중립은 강대국들에게 그저 먹잇감을 숙성시키는 시간일 뿐이오." },
      { speaker = "유표", text = "따끔한 직언이오. 형주의 백성들을 위해 더 단단한 대비책을 세워 두겠소." },
    },
  },
  [pair_key("유표", "정봉")] = {
    title = "유표와 정봉, 눈보라 속 강변 초소를 순시하며 주고받은 짧은 인사",
    lines = {
      { speaker = "정봉", text = "강바람이 매서워도 적선이 모습을 드러낼 틈은 단 한 순간도 주지 않겠습니다." },
      { speaker = "유표", text = "강동의 젊은 장수가 이토록 침착하니 양쪽 강변이 모두 든든하구먼." },
    },
  },
  [pair_key("유표", "제갈각")] = {
    title = "유표와 제갈각, 늙은 문사와 총명한 재사가 벌인 격조 높은 시사 문답",
    lines = {
      { speaker = "제갈각", text = "지혜가 넘치는 자는 물길의 방향을 미리 바꾸어 싸우지 않고 이깁니다." },
      { speaker = "유표", text = "재주가 빼어날수록 자만심을 경계해야 큰 뜻을 오래 지켜 낼 수 있느니라." },
    },
  },
  [pair_key("유표", "제갈근")] = {
    title = "유표와 제갈근, 온화한 두 중재자가 형주와 강동의 평화를 다진 차담",
    lines = {
      { speaker = "제갈근", text = "큰 파도가 몰아칠수록 가까운 이웃끼리 다투지 않는 것이 지혜로운 길입니다." },
      { speaker = "유표", text = "그대의 진실한 태도가 마음에 드오. 강상 교역부터 차분히 이어 갑시다." },
    },
  },
  [pair_key("장익", "조비")] = {
    title = "장익의 묵직한 신의와 조비의 냉정한 제왕술이 마주한 짧은 대담",
    lines = {
      { speaker = "조비", text = "촉의 장수들은 험한 산세만큼이나 원칙을 쉽게 굽히지 않는구먼." },
      { speaker = "장익", text = "법도를 지키지 않는 승리는 오래가지 못한다고 믿을 뿐입니다." },
    },
  },
  [pair_key("장익", "조식")] = {
    title = "장익과 조식, 강직한 변방 수장과 시심 깊은 문사가 나눈 차 한 잔",
    lines = {
      { speaker = "조식", text = "변경의 차가운 달빛 아래서도 백성을 먼저 떠올리는 마음이 시보다 아름답군요." },
      { speaker = "장익", text = "공자님의 글귀가 병사들의 지친 마음을 어루만지는 힘이 있겠습니다." },
    },
  },
  [pair_key("장익", "조창")] = {
    title = "장익과 조창, 굳건한 방어선과 호쾌한 기병 돌파가 맞선 야전 진지",
    lines = {
      { speaker = "조창", text = "수비만 굳게 다지지 말고 들판으로 나와 정정당당히 겨루어 봅시다!" },
      { speaker = "장익", text = "지켜야 할 성문과 백성이 있는 한 진형을 흐트러뜨릴 생각은 없소." },
    },
  },
  [pair_key("장익", "조홍")] = {
    title = "장익과 조홍, 험난한 산악 초소에서 서로의 노련함을 인정한 마주침",
    lines = {
      { speaker = "조홍", text = "수송로 하나까지 놓치지 않고 막아 세우는 솜씨가 꽤나 매섭구려." },
      { speaker = "장익", text = "장군께서도 보급선을 끝까지 지켜 내시니 긴 싸움이 되겠군요." },
    },
  },
  [pair_key("장익", "종회")] = {
    title = "장익의 원숙한 신중함과 종회의 날카로운 자부심이 엇갈린 성문 앞",
    lines = {
      { speaker = "종회", text = "촉의 옛 법도는 이미 시대에 뒤처졌소. 빠른 결단이 살길이지." },
      { speaker = "장익", text = "서두르다가 민심을 잃으면 아무리 큰 승리도 모래성처럼 무너집니다." },
    },
  },
  [pair_key("장익", "주창")] = {
    title = "장익과 주창, 묵묵히 뒤를 받치는 두 충신이 나눈 든든한 격려",
    lines = {
      { speaker = "주창", text = "아무리 험한 길이라도 대의를 위해 걷는다면 발걸음이 가볍습니다!" },
      { speaker = "장익", text = "그대의 변함없는 충성 덕분에 진영 모두가 마음을 다잡는구려." },
    },
  },
  [pair_key("장익", "주태")] = {
    title = "장익과 주태, 말이 적은 두 백전노장이 상처를 보며 나눈 짧은 인사",
    lines = {
      { speaker = "주태", text = "몸에 남은 상처는 부끄러운 게 아니라 동료를 지켜 낸 증표일 뿐이오." },
      { speaker = "장익", text = "말없이 책임을 다하는 장군과 마주하니 절로 고개가 숙여집니다." },
    },
  },
  [pair_key("장익", "진군")] = {
    title = "장익과 진군, 백성에게 부담을 덜어 주는 법도를 두고 맞닿은 뜻",
    lines = {
      { speaker = "진군", text = "인재를 공정하게 뽑고 세제를 정비해야 나라의 뿌리가 튼튼해집니다." },
      { speaker = "장익", text = "그 말씀에 공감하오. 변경에서도 백성이 믿을 수 있는 법을 세워야지요." },
    },
  },
  [pair_key("장익", "진궁")] = {
    title = "장익과 진궁, 강직한 집념을 지닌 두 사람이 나눈 묵직한 문답",
    lines = {
      { speaker = "진궁", text = "옳다고 믿은 길을 끝까지 걸어가는 사람은 결국 역사가 기억하는 법이오." },
      { speaker = "장익", text = "비록 선 자리가 달라도 맡은 도리를 다하려는 마음만은 같구려." },
    },
  },
  [pair_key("장익", "곽가")] = {
    title = "장익의 견고한 원칙과 곽가의 자유로운 기지가 대조된 군막 앞",
    lines = {
      { speaker = "곽가", text = "교본에 없는 한 수가 때로는 백 번의 수비보다 더 값진 결과를 부르오." },
      { speaker = "장익", text = "기책의 묘미는 알겠으나, 저는 먼저 병사들이 안심할 터전부터 다지겠소." },
    },
  },
  [pair_key("괴량", "동윤")] = {
    title = "괴량과 동윤, 부드러운 말투 속에 강직한 균형을 지닌 두 책사의 조우",
    lines = {
      { speaker = "괴량", text = "백성의 신뢰를 잃지 않는 정치가 결국 전선보다 더 오래 나라를 지켜 줍니다." },
      { speaker = "동윤", text = "저 역시 작은 법도와 인사 하나에서부터 나라의 기강이 선다고 믿습니다." },
    },
  },
  [pair_key("괴량", "동탁")] = {
    title = "괴량의 치밀한 형주 안무론과 동탁의 거친 위압감이 충돌한 객사",
    lines = {
      { speaker = "동탁", text = "호족들을 칼로 눌러 놓으면 될 일을 왜 그리 복잡하게 설득하려 드느냐." },
      { speaker = "괴량", text = "칼로 억누른 불만은 반드시 등을 돌리나, 명분으로 품은 민심은 방패가 됩니다." },
    },
  },
  [pair_key("괴량", "마량")] = {
    title = "괴량과 마량, 형주의 두 선비가 강상 질서와 문치를 논하며 나눈 차담",
    lines = {
      { speaker = "마량", text = "어려운 시기일수록 각 고을의 인재와 백성을 잇는 다리를 먼저 다져야 합니다." },
      { speaker = "괴량", text = "공의 온화한 안목이 형주의 오랜 지혜와 어우러지니 앞길이 밝구먼." },
    },
  },
  [pair_key("괴량", "마초")] = {
    title = "괴량과 마초, 서량의 번개 같은 기세와 형주의 차분한 경륜이 만난 회랑",
    lines = {
      { speaker = "마초", text = "선봉의 창날이 준비되었는데 지나치게 시간을 끌 필요는 없지 않소?" },
      { speaker = "괴량", text = "장군의 위명이 이미 적을 압도하고 있으니, 보급선만 다지면 승리는 따 놓은 것입니다." },
    },
  },
  [pair_key("괴량", "맹획")] = {
    title = "괴량과 맹획, 남중의 거친 자존심을 부드럽게 어루만지는 설득의 순간",
    lines = {
      { speaker = "맹획", text = "남방의 길과 바람을 모르는 자들이 이 땅의 주인 노릇을 하려 드는가!" },
      { speaker = "괴량", text = "억지로 빼앗으려는 게 아니오. 서로 교역하고 평화를 지킬 길을 묻는 것뿐이지." },
    },
  },
  [pair_key("괴량", "미축")] = {
    title = "괴량과 미축, 두 실무 명신이 창고 장부와 세입을 점검하며 맞닿은 뜻",
    lines = {
      { speaker = "미축", text = "군량이 넉넉해야 장병도 백성도 흔들리지 않고 한 해를 버틸 수 있습니다." },
      { speaker = "괴량", text = "공의 세심한 재정 운영 덕분에 변경의 방비도 한결 든든해졌구려." },
    },
  },
  [pair_key("괴량", "비의")] = {
    title = "괴량과 비의, 너그러운 품성과 치밀한 조율 능력을 나눈 두 재상의 대화",
    lines = {
      { speaker = "비의", text = "서로 다른 의견을 한데 묶어 같은 방향으로 이끄는 일이 가장 어렵습니다." },
      { speaker = "괴량", text = "그래서 공처럼 조용히 귀 기울여 주는 조정의 기둥이 더욱 귀한 법이지요." },
    },
  },
  [pair_key("괴량", "사마사")] = {
    title = "괴량의 관용적 안무론과 사마사의 냉정한 질서관이 교차한 문답",
    lines = {
      { speaker = "사마사", text = "느슨한 관용만으로는 흔들리는 제국의 기강을 붙들어 둘 수 없소." },
      { speaker = "괴량", text = "기강을 세우되 백성이 숨 쉴 틈까지 막아서는 안 된다고 생각합니다." },
    },
  },
  [pair_key("괴량", "사마소")] = {
    title = "괴량과 사마소, 담백한 통찰과 속내를 감춘 여유가 마주한 바둑판 앞",
    lines = {
      { speaker = "사마소", text = "형주의 노련한 책사께서는 다음 수보다 열 수 앞을 먼저 보시는군요." },
      { speaker = "괴량", text = "승부보다 백성들의 안위가 담긴 판이니 쉽게 수를 놓을 수 없는 법이지요." },
    },
  },
  [pair_key("괴량", "서서")] = {
    title = "괴량과 서서, 의리와 경륜을 함께 짊어진 두 선비가 나눈 깊은 공감",
    lines = {
      { speaker = "서서", text = "어지러운 세상에서도 끝내 꺾이지 않는 신의가 있다면 언젠가 빛이 납니다." },
      { speaker = "괴량", text = "그 말씀이 참 든든하구먼. 각자 맡은 자리에서 백성을 위한 길을 이어 갑시다." },
    },
  },
  [pair_key("법정", "서성")] = {
    title = "법정의 매서운 승부수와 서성의 묵직한 강변 방비가 맞닿은 문답",
    lines = {
      { speaker = "법정", text = "수비만 굳게 다져선 판을 바꿀 수 없소. 빈틈이 보이면 바로 찔러야지." },
      { speaker = "서성", text = "강변 성벽이 튼튼해야 역습의 칼날도 마음껏 휘두를 수 있는 법이오." },
    },
  },
  [pair_key("법정", "손건")] = {
    title = "법정과 손건, 차가운 계책가와 따뜻한 외교관이 주고받은 균형 있는 시각",
    lines = {
      { speaker = "손건", text = "말 한마디로 동맹의 마음을 붙드는 일도 전장의 승리 못지않게 중요합니다." },
      { speaker = "법정", text = "공이 밖에서 신의를 다져 주시니, 저는 안쪽에서 날카로운 한 수를 준비하지요." },
    },
  },
  [pair_key("법정", "순유")] = {
    title = "법정과 순유, 말 없는 깊이와 번득이는 기지가 교차한 모사들의 조우",
    lines = {
      { speaker = "순유", text = "적의 허점을 노릴 때는 욕심을 덜어 내고 가장 확실한 길 하나를 택하오." },
      { speaker = "법정", text = "역시 소문대로 군더더기가 없으시구려. 배울 점이 많은 문답이었소." },
    },
  },
  [pair_key("법정", "악진")] = {
    title = "법정의 정밀한 기습 구상과 악진의 단단한 선봉 돌격이 만난 진지",
    lines = {
      { speaker = "악진", text = "길만 열어 주신다면 성벽 맨 앞자리는 언제든 제가 먼저 밟겠습니다." },
      { speaker = "법정", text = "장군 같은 선봉이 있으니 과감한 작전을 그릴 맛이 절로 나는구먼." },
    },
  },
  [pair_key("법정", "안량")] = {
    title = "법정의 냉철한 시선과 안량의 거센 위세가 엇갈린 전선 회동",
    lines = {
      { speaker = "안량", text = "하북의 대군을 앞에 두고 작은 잔꾀가 통할 것이라 여기는가!" },
      { speaker = "법정", text = "크게 움직이는 군사일수록 옆구리의 틈새 또한 넓게 열리는 법이오." },
    },
  },
  [pair_key("법정", "양수")] = {
    title = "법정과 양수, 지나치게 빠른 눈치를 지닌 두 재사가 나눈 날카로운 대화",
    lines = {
      { speaker = "양수", text = "어르신께서는 다음 수의 의도를 이미 첫 문장에서 간파하시는군요." },
      { speaker = "법정", text = "알고도 말을 아끼는 법을 배우면 훨씬 오래 큰일을 할 수 있을 것이오." },
    },
  },
  [pair_key("법정", "원술")] = {
    title = "법정의 냉정한 실리론과 원술의 화려한 명분론이 부딪힌 객사",
    lines = {
      { speaker = "원술", text = "천하의 인재는 결국 명문 세가의 깃발 아래로 모이게 되어 있노라." },
      { speaker = "법정", text = "사람은 화려한 깃발보다 자신을 제대로 알아주는 주군을 따르는 법이지요." },
    },
  },
  [pair_key("법정", "유기")] = {
    title = "법정과 유기, 강하의 고요한 나루에서 오간 사려 깊은 조언",
    lines = {
      { speaker = "유기", text = "힘을 키우는 일보다 지금 가진 백성의 평온을 지키는 일이 먼저 버겁소." },
      { speaker = "법정", text = "방어선의 약한 고리부터 미리 메워 두면 마음의 짐이 한결 덜어질 것입니다." },
    },
  },
  [pair_key("법정", "유선")] = {
    title = "법정과 유선, 매서운 책략가가 젊은 주군에게 건넨 짧은 경륜",
    lines = {
      { speaker = "유선", text = "어른들께서 전선에서 애써 주시니 백성들의 생활도 편안해지기를 바랍니다." },
      { speaker = "법정", text = "신하를 믿고 쓰시되, 상벌의 저울추만큼은 늘 고르게 잡아 주십시오." },
    },
  },
  [pair_key("법정", "유종")] = {
    title = "법정과 유종, 형주의 갈림길에서 나눈 냉철하고 현실적인 문답",
    lines = {
      { speaker = "유종", text = "큰 세력 사이에서 형주의 백성들을 지킬 가장 안전한 길은 무엇입니까." },
      { speaker = "법정", text = "스스로 설 수 있는 방비를 갖추어야 비로소 협상 자리에서도 목소리가 섭니다." },
    },
  },
  [pair_key("유언", "장완")] = {
    title = "유언과 장완, 파촉의 오랜 경륜과 묵묵한 재상이 마주한 익주 관아",
    lines = {
      { speaker = "장완", text = "험준한 익주는 서두르기보다 곡창과 도로를 차분히 다져야 제 힘을 냅니다." },
      { speaker = "유언", text = "과연 젊은 기둥이오. 내 정사와 뜻을 이어받을 만한 안목이 보이는구려." },
    },
  },
  [pair_key("유언", "제갈근")] = {
    title = "유언과 제갈근, 삼협 너머에서 온 온화한 사신과의 조용한 환담",
    lines = {
      { speaker = "제갈근", text = "동오와 익주가 물길을 열고 화목하면 백성들이 전란의 시름을 덜 것입니다." },
      { speaker = "유언", text = "예의를 갖춘 사신을 보니 마음이 놓이오. 교역의 길부터 터 봅시다." },
    },
  },
  [pair_key("유언", "조인")] = {
    title = "유언의 수성론과 조인의 철벽 진지가 멀리서 공명한 짧은 회동",
    lines = {
      { speaker = "조인", text = "성의 높이가 아니라 병사의 결속과 곡창의 깊이가 수성을 가릅니다." },
      { speaker = "유언", text = "익주의 험준한 관문도 바로 그 원칙으로 오랜 세월 지켜 왔소." },
    },
  },
  [pair_key("유언", "하후패")] = {
    title = "유언과 하후패, 한중 고개를 넘나든 두 변방 수장의 담백한 인사",
    lines = {
      { speaker = "하후패", text = "서부 산길의 바람이 매섭지만, 백성들이 길목에서 따뜻한 물을 내어주더군요." },
      { speaker = "유언", text = "변방을 지키는 장수가 백성의 마음을 얻었으니 더 바랄 것이 없구먼." },
    },
  },
  [pair_key("유언", "허저")] = {
    title = "유언과 허저, 느긋한 태수와 우직한 호위 무사가 나눈 뜻밖의 대화",
    lines = {
      { speaker = "허저", text = "어르신께서 다스리시는 성에는 곡식이 넉넉해 병사들이 힘이 넘쳐 보입니다." },
      { speaker = "유언", text = "배가 든든해야 칼날도 바르게 쓰는 법이지. 편히 쉬었다 가시오." },
    },
  },
  [pair_key("유언", "공손찬")] = {
    title = "유언과 공손찬, 북방 변경의 질주와 서남 익주의 은둔이 엇갈린 문답",
    lines = {
      { speaker = "공손찬", text = "백마를 타고 달려야 변경의 적이 두려워합니다. 성안에만 갇혀선 안 되오." },
      { speaker = "유언", text = "북쪽의 벌판과 남쪽의 산악은 쓰임이 다르지. 각자 맞는 방비를 세워야 하오." },
    },
  },
  [pair_key("유언", "곽가")] = {
    title = "유언과 곽가, 노련한 태수의 안정감과 젊은 책사의 통찰이 만난 누각",
    lines = {
      { speaker = "곽가", text = "익주의 산세가 천연의 방패이나, 문을 지나치게 닫아 두면 흐름을 놓칩니다." },
      { speaker = "유언", text = "날카로운 지적이오. 바깥 소식을 들을 눈과 귀는 열어 두겠소." },
    },
  },
  [pair_key("유언", "괴월")] = {
    title = "유언과 괴월, 형주와 익주의 두 원로가 변방의 평온을 논한 차담",
    lines = {
      { speaker = "괴월", text = "큰 제후들이 다툴 때일수록 안쪽의 호족과 백성부터 한마음으로 묶어야 합니다." },
      { speaker = "유언", text = "나 역시 그 뜻에 공감하오. 서로 이웃하여 평화를 지켜 갑시다." },
    },
  },
  [pair_key("유언", "노숙")] = {
    title = "유언과 노숙, 장강 상류와 하류를 잇는 대범한 평화 구상",
    lines = {
      { speaker = "노숙", text = "강을 따라 상하류가 손을 잡으면 북쪽의 어떤 압박도 능히 견뎌 냅니다." },
      { speaker = "유언", text = "공의 넓은 도량이 마음에 드오. 삼협의 물길을 안전하게 유지하겠소." },
    },
  },
  [pair_key("유언", "등애")] = {
    title = "유언과 등애, 파촉의 험한 절벽길을 측량하며 나눈 전략적 경고",
    lines = {
      { speaker = "등애", text = "지나치게 험해서 안심하던 그 능선길이 바로 가장 먼저 뚫리는 길입니다." },
      { speaker = "유언", text = "무서운 통찰이군. 서둘러 산악 초소를 하나 더 보강해 두어야겠소." },
    },
  },
  [pair_key("곽회", "만총")] = {
    title = "곽회와 만총, 서부와 동부의 두 철벽 수성장이 나눈 요새 축조론",
    lines = {
      { speaker = "만총", text = "합비의 물길과 서량의 산길은 다르지만, 적의 발을 묶는 원리는 같습니다." },
      { speaker = "곽회", text = "보급로와 예비 진지를 겹겹이 두어 적이 스스로 지치게 만드는 것이 핵심이지요." },
    },
  },
  [pair_key("곽회", "문추")] = {
    title = "곽회의 침착한 산악 경계와 문추의 호쾌한 기병 기세가 엇갈린 초소",
    lines = {
      { speaker = "문추", text = "굳건한 보루 뒤에 숨어만 있으면 들판의 기세는 누가 가져오겠소!" },
      { speaker = "곽회", text = "성급히 나섰다가 허리가 끊기면 돌격의 힘도 하루아침에 무너지는 법이오." },
    },
  },
  [pair_key("곽회", "반장")] = {
    title = "곽회와 반장, 거친 변방의 질서와 엄격한 군율을 두고 맞닿은 시선",
    lines = {
      { speaker = "반장", text = "전선이 어수선할수록 군법 하나가 백 번의 훈계보다 더 빨리 먹히는 법이오." },
      { speaker = "곽회", text = "군율을 세우되, 교대 근무하는 병사들의 피로까지 헤아려야 오래 갑니다." },
    },
  },
  [pair_key("곽회", "방덕")] = {
    title = "곽회와 방덕, 서량 전선의 매서운 바람 속에서 다진 흔들리지 않는 전우애",
    lines = {
      { speaker = "방덕", text = "험한 고개를 지키는 데는 요란한 말보다 끝까지 버티는 어깨가 필요하오." },
      { speaker = "곽회", text = "장군이 선두에서 중심을 잡아 주시니 옹주와 양주의 방비가 든든합니다." },
    },
  },
  [pair_key("곽회", "비의")] = {
    title = "곽회와 비의, 장기 대치선 너머로 서로의 지구력을 가늠한 두 기둥",
    lines = {
      { speaker = "비의", text = "전쟁이 길어질수록 백성들의 숨통을 틔워 주는 쪽이 끝내 웃게 됩니다." },
      { speaker = "곽회", text = "그래서 저 역시 무리한 공세 대신 변경 둔전과 치안부터 다지고 있소." },
    },
  },
  [pair_key("곽회", "사섭")] = {
    title = "곽회와 사섭, 서북의 변경과 남해의 항구가 전령을 통해 나눈 평화론",
    lines = {
      { speaker = "사섭", text = "멀리 떨어진 땅이라도 백성들이 편안히 살길 바라는 마음은 한결같소." },
      { speaker = "곽회", text = "교주처럼 번성하고 평온한 고을을 보면 변경을 지킬 보람이 더욱 커집니다." },
    },
  },
  [pair_key("곽회", "서서")] = {
    title = "곽회와 서서, 차분한 책임감을 지닌 두 사람이 나눈 사려 깊은 인사",
    lines = {
      { speaker = "서서", text = "말수 적게 맡은 책무를 다하는 장수가 결국 나라를 오래 지탱합니다." },
      { speaker = "곽회", text = "과찬이오. 공의 맑은 안목에서 많은 것을 배워 가고 있습니다." },
    },
  },
  [pair_key("곽회", "손책")] = {
    title = "곽회의 견고한 방어선과 손책의 질풍 같은 돌격이 마주한 가상 대련",
    lines = {
      { speaker = "손책", text = "바람처럼 밀고 들어가면 아무리 단단한 목책도 흔들리기 마련이지!" },
      { speaker = "곽회", text = "첫 파도를 버텨 낼 예비 진지를 두 번째 언덕에 미리 세워 두었소." },
    },
  },
  [pair_key("곽회", "오의")] = {
    title = "곽회와 오의, 한중과 농서를 사이에 두고 마주 선 두 백전노장",
    lines = {
      { speaker = "오의", text = "서로 잔꾀를 부리기보다 튼튼한 진지와 정직한 보급으로 맞서는구려." },
      { speaker = "곽회", text = "오랜 전장을 견뎌 낸 장수와 겨루니 매번 긴장을 늦출 수 없습니다." },
    },
  },
  [pair_key("곽회", "왕평")] = {
    title = "곽회와 왕평, 산악 지형을 꿰뚫는 두 명장이 전선 능선에서 나눈 경의",
    lines = {
      { speaker = "왕평", text = "험한 골짜기에 물길을 막고 목책을 세우니 적이 우회할 길이 없습니다." },
      { speaker = "곽회", text = "정확히 급소를 짚어 두었구먼. 섣불리 넘볼 수 없는 방어선이야." },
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
