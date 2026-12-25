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
  },
  daring = {
    { line = "망설이다가 기회를 놓칠 바에야 먼저 정찰대를 몰고 나가겠다!", followup = "전방 정찰 보고가 빠르게 돌아왔다.", action_label = "무모한 정찰" },
    { line = "적의 허점이 보이면 소수 정예로라도 쳐야 하는 법이다.", followup = "병사들의 사기가 잠시 치솟았다.", action_label = "선제 돌격 건의" },
    { line = "위험 없는 공적은 없다. 오늘 밤 내가 앞장서겠다.", followup = "야간 순찰이 강화되었다.", action_label = "모험적 기동" },
  },
  cold = {
    { line = "감정에 휘둘리면 패한다. 병량과 수비를 다시 계산해야 한다.", followup = "군수 장부를 점검해 낭비를 줄였다.", action_label = "계략·군수 분석" },
    { line = "적의 움직임에 일정한 규칙이 있다. 첩보를 더 모아라.", followup = "인근 성곽의 동향을 파악했다.", action_label = "첩보 수집" },
    { line = "승산이 서기 전에는 칼을 뽑지 않는 것이 상책이다.", followup = "신중한 방비 태세가 유지된다.", action_label = "냉정한 판단" },
  },
  principle = {
    { line = "신의를 버린 승리는 오래가지 못한다. 원칙을 지켜야 한다.", followup = "동료들의 신뢰가 더욱 깊어졌다.", action_label = "의리 발언" },
    { line = "백성과 약속한 것은 어떤 어려움이 있어도 지켜야 하오.", followup = "민심과 군심이 안정되었다.", action_label = "충성 강화" },
    { line = "옳지 않은 길로는 한 걸음도 가지 않겠다.", followup = "장수들이 그 절개를 높이 평가했다.", action_label = "절개 표명" },
  },
  suspicion = {
    { line = "저자의 미소가 마음에 걸린다. 겉과 속이 다른지 살펴봐야겠다.", followup = "동료 사이에 미묘한 경계심이 감돌았다.", action_label = "동료 견제" },
    { line = "갑자기 호의를 베푸는 자는 반드시 따로 노리는 바가 있다.", followup = "경계가 강화되어 암약이 어려워졌다.", action_label = "의심 발언" },
    { line = "밀서를 두 번 확인하고, 전령의 동선도 기록해 두어라.", followup = "보안 절차가 한층 까다로워졌다.", action_label = "보안 감찰" },
  },
  social = {
    { line = "장수들끼리 술 한잔 나누며 속마음을 털어놓는 것도 전략이지.", followup = "진영 내 분위기가 한층 화기애애해졌다.", action_label = "사교·관계 개선" },
    { line = "처음 온 장수라도 먼저 손을 내밀면 든든한 아군이 된다.", followup = "동료와의 유대가 깊어졌다.", action_label = "화합 주선" },
    { line = "웃음꽃이 피는 진영은 쉽게 무너지지 않는 법이오.", followup = "민심과 사기가 소폭 올랐다.", action_label = "민심 위무" },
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
}

return M
