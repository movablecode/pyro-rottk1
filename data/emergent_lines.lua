-- data/emergent_lines.lua — P9: Trait-driven emergent action & dialogue pools (Korean)
-- Traits are strictly read-only; variety/emergence comes from lines, choices, and probabilities.

local M = {}

-- Contextual lines grouped by MBTI 6-axis trait & emergent action type.
-- Each entry: { line = "...", followup = "...", action_label = "..." }
M.BY_AXIS = {
  dominance = {
    { line = "기다리기만 해서는 천하를 얻지 못한다. 내가 먼저 나서겠다.", followup = "주변 장수들이 긴장 속에 시선을 모은다.", action_label = "주도권 주장" },
    { line = "이 성의 지휘권을 내게 맡기면 병사들의 기강을 바로잡겠다.", followup = "군령이 한층 엄격해졌다.", action_label = "권한 요구" },
    { line = "약한 자가 자리를 지키면 모두가 흔들릴 뿐이다.", followup = "조정 내 권력 균형이 미묘하게 움직였다.", action_label = "권력 다툼" },
    { line = "모두 내 명령에 따르라. 다른 길은 없다.", followup = "병사들의 시선이 일제히 쏠렸다.", action_label = "강경 통솔" },
    { line = "이번 출병의 총대장은 내가 맡아야 승산이 있다.", followup = "출진 준비의 주도권이 재편되었다.", action_label = "지휘권 요청" },
    { line = "결단은 위에서 내리는 법. 주저하는 동안 적은 강해진다.", followup = "군령 전달 속도가 빨라졌다.", action_label = "단호한 지시" },
  },
  daring = {
    { line = "망설이다가 기회를 놓칠 바에야 먼저 정찰대를 몰고 나가겠다!", followup = "전방 정찰 보고가 빠르게 돌아왔다.", action_label = "무모한 정찰" },
    { line = "적의 허점이 보이면 소수 정예로라도 쳐야 하는 법이다.", followup = "병사들의 사기가 잠시 치솟았다.", action_label = "선제 돌격 건의" },
    { line = "위험 없는 공적은 없다. 오늘 밤 내가 앞장서겠다.", followup = "야간 순찰이 강화되었다.", action_label = "모험적 기동" },
    { line = "적진에 불을 지르고 돌아올 용사가 있다면 내 뒤를 따르라!", followup = "기습을 자원하는 병사들이 나섰다.", action_label = "야습 자원" },
    { line = "지도 밖의 샛길도 내가 직접 밟아 보겠다!", followup = "새로운 우회로 정보가 확보되었다.", action_label = "우회 탐사" },
    { line = "성벽 뒤에 숨는 건 내 성미에 맞지 않소!", followup = "전위대의 투지가 크게 올랐다.", action_label = "돌파 주장" },
  },
  cold = {
    { line = "감정에 휘둘리면 패한다. 병량과 수비를 다시 계산해야 한다.", followup = "군수 장부를 점검해 낭비를 줄였다.", action_label = "계략·군수 분석" },
    { line = "적의 움직임에 일정한 규칙이 있다. 첩보를 더 모아라.", followup = "인근 성곽의 동향을 파악했다.", action_label = "첩보 수집" },
    { line = "승산이 서기 전에는 칼을 뽑지 않는 것이 상책이다.", followup = "신중한 방비 태세가 유지된다.", action_label = "냉정한 판단" },
    { line = "보급선 길이를 따져 보면 지금 공격은 손실이 더 크다.", followup = "무리한 출병을 미루고 내실을 다졌다.", action_label = "보급 계산" },
    { line = "승리는 분노가 아니라 수학과 지형에서 나온다.", followup = "방어 배치가 합리적으로 조정되었다.", action_label = "전술 재편" },
    { line = "말로 흔들 수 있다면 칼을 쓸 이유가 없지요.", followup = "외교적 대응안이 마련되었다.", action_label = "이성적 협상" },
  },
  principle = {
    { line = "신의를 버린 승리는 오래가지 못한다. 원칙을 지켜야 한다.", followup = "동료들의 신뢰가 더욱 깊어졌다.", action_label = "의리 발언" },
    { line = "백성과 약속한 것은 어떤 어려움이 있어도 지켜야 하오.", followup = "민심과 군심이 안정되었다.", action_label = "충성 강화" },
    { line = "옳지 않은 길로는 한 걸음도 가지 않겠다.", followup = "장수들이 그 절개를 높이 평가했다.", action_label = "절개 표명" },
    { line = "법과 기강이 서야 소수도 대군을 이길 수 있습니다.", followup = "성내 질서가 한층 바로잡혔다.", action_label = "기강 확립" },
    { line = "주공과 맺은 맹세를 목숨으로 지키겠습니다.", followup = "충직한 태도가 진영을 든든히 했다.", action_label = "충절 다짐" },
    { line = "약탈로 얻은 재물은 결국 우리 군의 근간을 썩게 할 뿐이오.", followup = "백성들의 원성이 크게 줄었다.", action_label = "정의 고수" },
  },
  suspicion = {
    { line = "저자의 미소가 마음에 걸린다. 겉과 속이 다른지 살펴봐야겠다.", followup = "동료 사이에 미묘한 경계심이 감돌았다.", action_label = "동료 견제" },
    { line = "갑자기 호의를 베푸는 자는 반드시 따로 노리는 바가 있다.", followup = "경계가 강화되어 암약이 어려워졌다.", action_label = "의심 발언" },
    { line = "밀서를 두 번 확인하고, 전령의 동선도 기록해 두어라.", followup = "보안 절차가 한층 까다로워졌다.", action_label = "보안 감찰" },
    { line = "적의 투항병 속에 첩자가 섞여 있을지 모른다. 분리 배치하라.", followup = "수비 보안이 강화되었다.", action_label = "첩자 경계" },
    { line = "오늘은 아무도 믿지 말고 내 눈으로 직접 성문을 점검하겠다.", followup = "야간 경비가 촘촘해졌다.", action_label = "직접 감찰" },
    { line = "좋은 소식일수록 먼저 함정부터 의심해 보아야 한다.", followup = "성급한 움직임을 막았다.", action_label = "위험 경보" },
  },
  social = {
    { line = "장수들끼리 술 한잔 나누며 속마음을 털어놓는 것도 전략이지.", followup = "진영 내 분위기가 한층 화기애애해졌다.", action_label = "사교·관계 개선" },
    { line = "처음 온 장수라도 먼저 손을 내밀면 든든한 아군이 된다.", followup = "동료와의 유대가 깊어졌다.", action_label = "화합 주선" },
    { line = "웃음꽃이 피는 진영은 쉽게 무너지지 않는 법이오.", followup = "민심과 사기가 소폭 올랐다.", action_label = "민심 위무" },
    { line = "장터 백성들의 안부를 묻고 돌아왔더니 반응이 좋습니다.", followup = "성내 분위기가 한결 온화해졌다.", action_label = "민생 소통" },
    { line = "다투는 동료가 있다면 내가 가운데서 화해시켜 보겠소.", followup = "장수 간 불화가 누그러졌다.", action_label = "중재 활동" },
    { line = "이웃 영지 선비와 서신을 나누어 좋은 소식을 들었습니다.", followup = "주변 동향이 부드럽게 파악되었다.", action_label = "교류 확장" },
  },
}

-- Signature spontaneous lines for famous characters
M.FAMOUS = {
  ["유비"] = {
    { line = "천하를 얻는 것보다 사람의 마음을 잃지 않는 것이 먼저요.", followup = "장수들이 깊이 고개를 끄덕인다.", action_label = "인덕의 언행" },
    { line = "우리가 함께라면 어떤 험난한 길도 넘을 수 있소.", followup = "아군의 유대가 한층 단단해졌다.", action_label = "사기 진작" },
  },
  ["관우"] = {
    { line = "이 관우의 목숨은 형님과 의리를 위해 존재한다.", followup = "진영의 기강이 묵직하게 자리 잡았다.", action_label = "의리 맹세" },
    { line = "적장이 누구든 정정당당히 상대해 주겠다.", followup = "장병들의 투지가 끓어올랐다.", action_label = "무인의 자부심" },
  },
  ["장비"] = {
    { line = "답답하게 앉아 있을 거면 술이나 한 동이 가져와라! 내가 먼저 치겠다!", followup = "전방 수비병들이 깜짝 놀라며 경계를 세운다.", action_label = "호방한 돌격" },
    { line = "형님을 건드리는 놈은 이 장비가 가만두지 않는다!", followup = "우렁찬 고함에 사기가 올랐다.", action_label = "기세 과시" },
  },
  ["제갈량"] = {
    { line = "바람과 지형, 사람의 마음까지 계산해야 비로소 이길 수 있습니다.", followup = "치밀한 계획이 장수들에게 공유되었다.", action_label = "천하 계책" },
    { line = "작은 틈 하나가 대세를 가릅니다. 경계를 늦추지 마십시오.", followup = "방비와 군수가 세밀하게 조정되었다.", action_label = "신중한 조언" },
  },
  ["조조"] = {
    { line = "재능이 있다면 출신도 과거도 묻지 않겠다. 천하의 인재를 모두 모아라.", followup = "진영의 야망과 결속이 동시에 고조되었다.", action_label = "패왕의 포고" },
    { line = "먼저 의심하고, 검증된 자만 곁에 두어라. 그것이 난세의 법이다.", followup = "첩보와 감찰이 강화되었다.", action_label = "권모 운용" },
  },
  ["사마의"] = {
    { line = "서두를 것 없다. 적이 스스로 지칠 때까지 기다리면 된다.", followup = "장기전에 대비한 조용한 준비가 이어진다.", action_label = "인내와 모략" },
    { line = "겉으로는 복종하되, 속으로는 다음 수를 세 번 더 읽어 두어라.", followup = "은밀한 계책이 차곡차곡 쌓였다.", action_label = "은밀한 포석" },
  },
  ["여포"] = {
    { line = "천하에 나를 막을 자가 어디 있단 말이냐! 원하는 것은 힘으로 취한다.", followup = "위압감에 주변 장수들이 숨을 죽인다.", action_label = "패기의 시위" },
  },
  ["주유"] = {
    { line = "강동의 물결처럼 유연하되, 결정적 순간에는 불꽃처럼 몰아친다.", followup = "수군과 화공 준비가 매끄럽게 진행되었다.", action_label = "화공 구상" },
  },
  ["손권"] = {
    { line = "형님의 뜻을 잇되, 강동의 백성과 장수들을 함께 살리는 길을 찾겠소.", followup = "내부 균형이 안정적으로 유지된다.", action_label = "균형 통치" },
  },
  ["조운"] = {
    { line = "신은 언제나 주공의 등 뒤를 지키겠습니다. 안심하고 앞을 보십시오.", followup = "호위 태세가 빈틈없이 유지된다.", action_label = "충직한 호위" },
  },
  ["황충"] = {
    { line = "백발을 비웃는 자에게 이 활의 무게를 똑똑히 알려 주마!", followup = "노장의 기백에 병사들이 환호했다.", action_label = "노익장 과시" },
  },
  ["마초"] = {
    { line = "서량의 바람을 등에 업고 단숨에 적진을 가르겠다!", followup = "기병의 기동 의욕이 치솟았다.", action_label = "기병 돌진" },
  },
  ["강유"] = {
    { line = "승상의 뜻은 아직 살아 있습니다. 포기하지 않고 길을 찾겠습니다.", followup = "북벌에 대한 의지가 되살아났다.", action_label = "유지 계승" },
  },
  ["방통"] = {
    { line = "남들이 보지 못하는 기이한 수 하나가 판을 뒤집는 법이지요.", followup = "파격적인 계책이 제안되었다.", action_label = "기책 제안" },
  },
  ["서서"] = {
    { line = "지혜로운 자는 조용히 때를 살피며 큰 뜻을 지킵니다.", followup = "신중한 대비책이 마련되었다.", action_label = "신중한 조언" },
  },
  ["순욱"] = {
    { line = "왕좌의 길은 백성과 선비의 신의를 얻는 데서 시작됩니다.", followup = "조정의 명분이 더욱 굳건해졌다.", action_label = "명분 강조" },
  },
  ["곽가"] = {
    { line = "망설이는 적의 허리부터 베는 것이 가장 빠른 승리입니다!", followup = "과감한 공세안이 주목받았다.", action_label = "신속 계책" },
  },
  ["가후"] = {
    { line = "먼저 살아남으십시오. 그래야 다음 수도 둘 수 있습니다.", followup = "방어와 첩보가 조용히 강화되었다.", action_label = "처세 진언" },
  },
  ["장료"] = {
    { line = "적의 수에 떨지 마라. 먼저 치는 쪽이 기선을 잡는다!", followup = "전선의 사기가 크게 올랐다.", action_label = "위풍당당" },
  },
  ["하후돈"] = {
    { line = "한쪽 눈이 없어도 주공을 향한 충성만은 두 배로 선명하다!", followup = "병사들의 기강이 단단히 섰다.", action_label = "강직한 수비" },
  },
  ["육손"] = {
    { line = "적의 조급함이 무르익을 때까지 묵묵히 기다리십시오.", followup = "지구전 태세가 매끄럽게 유지되었다.", action_label = "인내의 전술" },
  },
  ["초선"] = {
    { line = "달빛처럼 조용한 미소 하나로도 큰 성을 흔들 수 있답니다.", followup = "주변 인물들의 관심이 모였다.", action_label = "은밀한 회유" },
  },
  ["동탁"] = {
    { line = "힘이 곧 법이고 내가 곧 조정이다! 불복하는 자는 용서치 마라!", followup = "공포와 반발이 함께 커졌다.", action_label = "강압 통치" },
  },
  ["원소"] = {
    { line = "사세삼공의 명문답게 격식과 대의를 갖추어 움직여야 하오.", followup = "명문의 위세로 사기가 정돈되었다.", action_label = "명문의 위엄" },
  },
}

return M
