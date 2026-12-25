-- data/traits.lua — MBTI-style 6-axis personality traits for ROTTK-1 (v0.122.7)
-- READ-ONLY during gameplay: traits are fixed at creation and never mutated by events/turns.
-- Values 0..100 (higher = left pole). Completely decoupled from combat/admin stats.
--   social    사교 (외향 ↔ 내향)
--   daring    대담 (모험 ↔ 신중)
--   cold      냉철 (이성 ↔ 감정)
--   principle 원칙 (원칙 ↔ 기회주의)
--   dominance 지배욕 (권력 ↔ 복종)
--   suspicion 의심 (의심 ↔ 신뢰)
--
-- Note: data/generals.lua currently contains 32 famous historical officers (g001..g032)
-- plus 악진 (g501); the remaining 495 are procedurally named. This FAMOUS table holds
-- 130+ curated Romance/Records historical presets so future roster expansions match automatically.

local M = {}

M.AXES = {
  "social",
  "daring",
  "cold",
  "principle",
  "dominance",
  "suspicion",
}

M.LABELS = {
  social    = "사교",
  daring    = "대담",
  cold      = "냉철",
  principle = "원칙",
  dominance = "지배욕",
  suspicion = "의심",
}

M.POLES = {
  social    = "외향↔내향",
  daring    = "모험↔신중",
  cold      = "이성↔감정",
  principle = "원칙↔기회주의",
  dominance = "권력↔복종",
  suspicion = "의심↔신뢰",
}

-- 130+ curated historical character presets (32 in g001..g032 + 100+ major supporting figures)
M.FAMOUS = {
  -- === 촉한 (Shu-Han) 핵심 10인 (g001..g010) ===
  ["유비"]   = { social = 92, daring = 58, cold = 30, principle = 88, dominance = 34, suspicion = 24 }, -- 인덕·포용, 사람을 믿음
  ["관우"]   = { social = 42, daring = 72, cold = 36, principle = 96, dominance = 78, suspicion = 34 }, -- 의리와 자존심의 화신
  ["장비"]   = { social = 34, daring = 94, cold = 18, principle = 76, dominance = 68, suspicion = 28 }, -- 직정적·호방·다혈질
  ["제갈량"] = { social = 36, daring = 42, cold = 94, principle = 92, dominance = 44, suspicion = 80 }, -- 냉철·신중·원칙주의
  ["조운"]   = { social = 52, daring = 76, cold = 56, principle = 94, dominance = 24, suspicion = 36 }, -- 침착한 충절과 절제
  ["마초"]   = { social = 46, daring = 90, cold = 28, principle = 64, dominance = 76, suspicion = 58 }, -- 서량의 맹장·자긍심
  ["황충"]   = { social = 58, daring = 82, cold = 46, principle = 84, dominance = 42, suspicion = 32 }, -- 노익장·강직함
  ["강유"]   = { social = 44, daring = 78, cold = 68, principle = 90, dominance = 54, suspicion = 52 }, -- 제갈량의 뜻을 잇는 충신
  ["방통"]   = { social = 40, daring = 80, cold = 82, principle = 46, dominance = 58, suspicion = 64 }, -- 봉추·기발하고 현실적
  ["서서"]   = { social = 56, daring = 48, cold = 66, principle = 88, dominance = 26, suspicion = 44 }, -- 효심과 의리의 책사

  -- === 위국 (Wei) 핵심 10인 (g011..g020) ===
  ["조조"]   = { social = 84, daring = 82, cold = 86, principle = 26, dominance = 94, suspicion = 88 }, -- 난세의 간웅·실리·의심
  ["사마의"] = { social = 38, daring = 34, cold = 96, principle = 22, dominance = 86, suspicion = 95 }, -- 은인자중·극도의 신중
  ["하후돈"] = { social = 48, daring = 78, cold = 44, principle = 82, dominance = 52, suspicion = 38 }, -- 강직하고 믿음직한 측근
  ["장료"]   = { social = 56, daring = 84, cold = 64, principle = 78, dominance = 58, suspicion = 44 }, -- 합비의 용장·기세
  ["순욱"]   = { social = 62, daring = 36, cold = 76, principle = 94, dominance = 28, suspicion = 52 }, -- 한실 원칙의 왕좌지재
  ["곽가"]   = { social = 74, daring = 86, cold = 88, principle = 38, dominance = 42, suspicion = 72 }, -- 자유분방한 천재 책사
  ["가후"]   = { social = 24, daring = 38, cold = 92, principle = 18, dominance = 36, suspicion = 94 }, -- 독사·처세와 보신의 달인
  ["전위"]   = { social = 30, daring = 88, cold = 22, principle = 86, dominance = 26, suspicion = 24 }, -- 순박하고 충직한 호위
  ["허저"]   = { social = 28, daring = 84, cold = 20, principle = 84, dominance = 24, suspicion = 26 }, -- 우직한 호치
  ["장합"]   = { social = 54, daring = 62, cold = 70, principle = 68, dominance = 46, suspicion = 56 }, -- 유연하고 신중한 명장

  -- === 오국 (Wu) 핵심 6인 (g021..g026) ===
  ["손권"]   = { social = 76, daring = 58, cold = 72, principle = 52, dominance = 78, suspicion = 68 }, -- 균형감각과 현실적 야망
  ["주유"]   = { social = 78, daring = 74, cold = 80, principle = 72, dominance = 68, suspicion = 58 }, -- 미주랑·지략과 기품
  ["태사자"] = { social = 54, daring = 82, cold = 48, principle = 86, dominance = 44, suspicion = 32 }, -- 의협심 강한 무장
  ["감녕"]   = { social = 64, daring = 92, cold = 38, principle = 44, dominance = 66, suspicion = 56 }, -- 호방하고 거침없는 기질
  ["육손"]   = { social = 52, daring = 46, cold = 86, principle = 78, dominance = 48, suspicion = 66 }, -- 침착하고 노련한 전략가
  ["손책"]   = { social = 86, daring = 94, cold = 42, principle = 66, dominance = 84, suspicion = 36 }, -- 소패왕·과감한 추진력

  -- === 군웅·기타 핵심 6인 (g027..g032) ===
  ["여포"]   = { social = 52, daring = 96, cold = 24, principle = 12, dominance = 92, suspicion = 68 }, -- 무쌍·배신과 오만
  ["초선"]   = { social = 82, daring = 64, cold = 68, principle = 58, dominance = 34, suspicion = 62 }, -- 담력과 기지의 가인
  ["원소"]   = { social = 80, daring = 42, cold = 38, principle = 54, dominance = 82, suspicion = 64 }, -- 우유부단한 명문가 수장
  ["동탁"]   = { social = 44, daring = 86, cold = 32, principle = 10, dominance = 96, suspicion = 86 }, -- 포악하고 탐욕스러운 권신
  ["유표"]   = { social = 66, daring = 28, cold = 54, principle = 68, dominance = 56, suspicion = 58 }, -- 수성에 안주하는 온건파
  ["마등"]   = { social = 62, daring = 74, cold = 42, principle = 74, dominance = 62, suspicion = 42 }, -- 서량의 강직한 수령

  -- === 주요 조연 · 촉한 (Supporting Shu) ===
  ["법정"]   = { social = 48, daring = 80, cold = 84, principle = 32, dominance = 60, suspicion = 74 }, -- 은원 분명한 기책가
  ["위연"]   = { social = 34, daring = 88, cold = 44, principle = 46, dominance = 84, suspicion = 66 }, -- 자만심과 반골 기질
  ["엄안"]   = { social = 46, daring = 76, cold = 52, principle = 90, dominance = 40, suspicion = 34 }, -- 노장의 강직한 기개
  ["이엄"]   = { social = 44, daring = 58, cold = 68, principle = 40, dominance = 78, suspicion = 72 }, -- 권모와 경쟁심이 강한 중신
  ["마속"]   = { social = 68, daring = 86, cold = 64, principle = 48, dominance = 70, suspicion = 36 }, -- 이상론과 과신
  ["왕평"]   = { social = 38, daring = 52, cold = 74, principle = 86, dominance = 30, suspicion = 48 }, -- 신중하고 성실한 수비장
  ["장익"]   = { social = 52, daring = 48, cold = 68, principle = 82, dominance = 34, suspicion = 46 }, -- 신중한 북벌 동행자
  ["비의"]   = { social = 76, daring = 42, cold = 74, principle = 80, dominance = 32, suspicion = 38 }, -- 원만한 중재자형 재상
  ["동윤"]   = { social = 50, daring = 36, cold = 78, principle = 92, dominance = 28, suspicion = 54 }, -- 엄격하고 공정한 원칙가
  ["장완"]   = { social = 58, daring = 38, cold = 76, principle = 86, dominance = 30, suspicion = 44 }, -- 너그럽고 침착한 승상
  ["마대"]   = { social = 54, daring = 68, cold = 58, principle = 82, dominance = 36, suspicion = 40 }, -- 성실하고 믿을 수 있는 장수
  ["관평"]   = { social = 52, daring = 72, cold = 54, principle = 90, dominance = 32, suspicion = 28 }, -- 의리의 젊은 장수
  ["관흥"]   = { social = 50, daring = 78, cold = 46, principle = 86, dominance = 46, suspicion = 34 }, -- 아버지를 닮은 기상
  ["장포"]   = { social = 44, daring = 86, cold = 30, principle = 78, dominance = 54, suspicion = 30 }, -- 용맹하고 직선적
  ["요화"]   = { social = 48, daring = 66, cold = 62, principle = 84, dominance = 30, suspicion = 42 }, -- 노련하고 충직한 선봉
  ["미축"]   = { social = 78, daring = 46, cold = 60, principle = 86, dominance = 24, suspicion = 28 }, -- 가산을 바친 호상 출신
  ["간옹"]   = { social = 88, daring = 52, cold = 56, principle = 64, dominance = 22, suspicion = 30 }, -- 유쾌하고 능숙한 사신
  ["손건"]   = { social = 74, daring = 44, cold = 66, principle = 80, dominance = 24, suspicion = 34 }, -- 예의 바른 외교관
  ["주창"]   = { social = 46, daring = 80, cold = 28, principle = 88, dominance = 22, suspicion = 24 }, -- 순박하고 강직한 충신
  ["유선"]   = { social = 62, daring = 22, cold = 36, principle = 54, dominance = 18, suspicion = 26 }, -- 유약하고 평화를 바라는 군주
  ["마량"]   = { social = 68, daring = 42, cold = 72, principle = 88, dominance = 28, suspicion = 34 }, -- 백미·온화하고 명석
  ["오의"]   = { social = 56, daring = 54, cold = 64, principle = 78, dominance = 36, suspicion = 42 }, -- 안정적인 원로 장수
  ["맹획"]   = { social = 66, daring = 88, cold = 26, principle = 62, dominance = 82, suspicion = 46 }, -- 호방한 남만 왕
  ["축융"]   = { social = 60, daring = 92, cold = 34, principle = 70, dominance = 68, suspicion = 40 }, -- 강렬한 여걸

  -- === 주요 조연 · 위국 (Supporting Wei) ===
  ["악진"]   = { social = 42, daring = 82, cold = 58, principle = 84, dominance = 34, suspicion = 38 }, -- g501 실존! 묵묵한 선봉장
  ["서황"]   = { social = 44, daring = 72, cold = 72, principle = 90, dominance = 38, suspicion = 42 }, -- 군율 엄정한 주아부의 풍모
  ["우금"]   = { social = 38, daring = 58, cold = 74, principle = 76, dominance = 46, suspicion = 58 }, -- 엄격하지만 말년 흔들림
  ["하후연"] = { social = 52, daring = 90, cold = 46, principle = 78, dominance = 54, suspicion = 34 }, -- 속전속결의 맹장
  ["하후패"] = { social = 50, daring = 74, cold = 52, principle = 72, dominance = 48, suspicion = 54 }, -- 정변 속 망명한 결단
  ["조인"]   = { social = 50, daring = 68, cold = 70, principle = 86, dominance = 48, suspicion = 46 }, -- 철벽 수비의 종실 명장
  ["조홍"]   = { social = 54, daring = 76, cold = 40, principle = 74, dominance = 56, suspicion = 38 }, -- 충성스러우나 인색함
  ["조비"]   = { social = 62, daring = 56, cold = 82, principle = 34, dominance = 88, suspicion = 84 }, -- 냉혹하고 의심 많은 황제
  ["조식"]   = { social = 74, daring = 48, cold = 28, principle = 64, dominance = 30, suspicion = 26 }, -- 감성적 천재 시인
  ["조창"]   = { social = 44, daring = 88, cold = 38, principle = 68, dominance = 62, suspicion = 34 }, -- 황수아·무골 기질
  ["사마사"] = { social = 46, daring = 74, cold = 90, principle = 28, dominance = 90, suspicion = 86 }, -- 과단성 있는 권력자
  ["사마소"] = { social = 64, daring = 68, cold = 86, principle = 20, dominance = 92, suspicion = 82 }, -- 야심을 감추지 않는 실세
  ["종회"]   = { social = 62, daring = 84, cold = 82, principle = 18, dominance = 94, suspicion = 78 }, -- 재능과 야심의 반골
  ["등애"]   = { social = 28, daring = 86, cold = 84, principle = 64, dominance = 56, suspicion = 52 }, -- 말더듬이 천재 기습가
  ["방덕"]   = { social = 38, daring = 88, cold = 54, principle = 94, dominance = 42, suspicion = 32 }, -- 관을 짊어진 결사의 충절
  ["곽회"]   = { social = 48, daring = 62, cold = 76, principle = 74, dominance = 44, suspicion = 56 }, -- 서부 전선의 실무형 명장
  ["만총"]   = { social = 46, daring = 66, cold = 80, principle = 82, dominance = 38, suspicion = 52 }, -- 냉철한 수성 전문가
  ["가규"]   = { social = 50, daring = 58, cold = 78, principle = 86, dominance = 36, suspicion = 48 }, -- 강직한 재무·군정가
  ["왕랑"]   = { social = 68, daring = 38, cold = 58, principle = 62, dominance = 54, suspicion = 48 }, -- 체면을 중시하는 노신
  ["화흠"]   = { social = 56, daring = 36, cold = 76, principle = 38, dominance = 52, suspicion = 68 }, -- 현실적 타협가
  ["진군"]   = { social = 54, daring = 34, cold = 80, principle = 82, dominance = 40, suspicion = 50 }, -- 구품관인법의 제도 설계자
  ["종요"]   = { social = 58, daring = 44, cold = 78, principle = 74, dominance = 42, suspicion = 52 }, -- 명필·행정 원로
  ["순유"]   = { social = 28, daring = 48, cold = 90, principle = 82, dominance = 22, suspicion = 68 }, -- 속내를 감춘 지모가
  ["정욱"]   = { social = 42, daring = 78, cold = 88, principle = 34, dominance = 52, suspicion = 80 }, -- 냉혹한 현실주의 책사
  ["양수"]   = { social = 72, daring = 76, cold = 78, principle = 36, dominance = 58, suspicion = 60 }, -- 재주를 뽐내다 화를 입음

  -- === 주요 조연 · 오국 (Supporting Wu) ===
  ["손견"]   = { social = 72, daring = 92, cold = 46, principle = 80, dominance = 78, suspicion = 34 }, -- 강동의 호랑이
  ["정보"]   = { social = 48, daring = 66, cold = 64, principle = 84, dominance = 46, suspicion = 44 }, -- 3대를 섬긴 묵직한 원로
  ["황개"]   = { social = 56, daring = 88, cold = 50, principle = 88, dominance = 42, suspicion = 32 }, -- 고육계의 충절 노장
  ["한당"]   = { social = 48, daring = 70, cold = 58, principle = 82, dominance = 36, suspicion = 38 }, -- 성실하고 묵묵한 장수
  ["노숙"]   = { social = 82, daring = 58, cold = 70, principle = 86, dominance = 36, suspicion = 28 }, -- 큰 판을 읽는 온후한 책사
  ["여몽"]   = { social = 54, daring = 74, cold = 82, principle = 64, dominance = 56, suspicion = 62 }, -- 괄목상대의 실리형 전략가
  ["제갈근"] = { social = 68, daring = 36, cold = 74, principle = 88, dominance = 28, suspicion = 44 }, -- 원만하고 성실한 형님
  ["감택"]   = { social = 58, daring = 64, cold = 78, principle = 78, dominance = 26, suspicion = 40 }, -- 강단 있는 문신
  ["주태"]   = { social = 24, daring = 88, cold = 46, principle = 94, dominance = 24, suspicion = 26 }, -- 상처투성이의 절대 충신
  ["능통"]   = { social = 58, daring = 78, cold = 54, principle = 82, dominance = 42, suspicion = 46 }, -- 대의를 택하는 젊은 장수
  ["서성"]   = { social = 50, daring = 70, cold = 68, principle = 84, dominance = 38, suspicion = 42 }, -- 위성을 세운 침착한 수비장
  ["정봉"]   = { social = 44, daring = 82, cold = 60, principle = 80, dominance = 40, suspicion = 44 }, -- 설중분전의 노장
  ["반장"]   = { social = 52, daring = 76, cold = 52, principle = 38, dominance = 68, suspicion = 58 }, -- 거칠고 실리에 밝은 장수
  ["장소"]   = { social = 54, daring = 28, cold = 76, principle = 86, dominance = 48, suspicion = 62 }, -- 강직한 보수 원로
  ["장굉"]   = { social = 60, daring = 34, cold = 78, principle = 88, dominance = 26, suspicion = 40 }, -- 온화한 강동의 석학
  ["육항"]   = { social = 62, daring = 52, cold = 86, principle = 84, dominance = 44, suspicion = 54 }, -- 마지막 명장·절도와 지략
  ["제갈각"] = { social = 76, daring = 88, cold = 64, principle = 36, dominance = 86, suspicion = 62 }, -- 총명하나 오만한 야심가

  -- === 주요 조연 · 군웅 / 한실 / 후기 (Supporting Others) ===
  ["원술"]   = { social = 68, daring = 72, cold = 28, principle = 16, dominance = 96, suspicion = 74 }, -- 허영과 황제 욕심
  ["유장"]   = { social = 58, daring = 20, cold = 38, principle = 64, dominance = 24, suspicion = 32 }, -- 나약하고 온건한 익주목
  ["장수"]   = { social = 44, daring = 68, cold = 64, principle = 44, dominance = 54, suspicion = 72 }, -- 처세에 능한 완의 군벌
  ["진궁"]   = { social = 56, daring = 72, cold = 74, principle = 84, dominance = 48, suspicion = 66 }, -- 강직한 비운의 책사
  ["전풍"]   = { social = 38, daring = 68, cold = 86, principle = 94, dominance = 34, suspicion = 64 }, -- 직언을 아끼지 않는 모사
  ["문추"]   = { social = 44, daring = 88, cold = 28, principle = 68, dominance = 58, suspicion = 30 }, -- 하북의 호쾌한 맹장
  ["안량"]   = { social = 46, daring = 86, cold = 30, principle = 70, dominance = 56, suspicion = 32 }, -- 문추와 쌍벽을 이루는 용장
  ["고순"]   = { social = 26, daring = 76, cold = 70, principle = 96, dominance = 24, suspicion = 34 }, -- 함진영의 엄격한 충신
  ["한수"]   = { social = 56, daring = 64, cold = 68, principle = 32, dominance = 72, suspicion = 76 }, -- 서량의 교활한 군벌
  ["한복"]   = { social = 62, daring = 22, cold = 40, principle = 56, dominance = 26, suspicion = 54 }, -- 소심하고 우유부단
  ["장각"]   = { social = 90, daring = 84, cold = 38, principle = 62, dominance = 88, suspicion = 42 }, -- 태평도의 카리스마 지도자
  ["공손찬"] = { social = 64, daring = 86, cold = 38, principle = 54, dominance = 78, suspicion = 64 }, -- 백마장군·오만한 무인
  ["도겸"]   = { social = 72, daring = 26, cold = 48, principle = 74, dominance = 24, suspicion = 36 }, -- 온후하고 양보심 깊은 노인
  ["공융"]   = { social = 82, daring = 48, cold = 54, principle = 90, dominance = 32, suspicion = 30 }, -- 이상주의 명사
  ["유언"]   = { social = 56, daring = 54, cold = 62, principle = 44, dominance = 78, suspicion = 64 }, -- 익주에 웅거한 야심가
  ["유기"]   = { social = 52, daring = 30, cold = 54, principle = 78, dominance = 26, suspicion = 40 }, -- 온순하고 병약한 장자
  ["유종"]   = { social = 48, daring = 24, cold = 42, principle = 48, dominance = 22, suspicion = 38 }, -- 겁 많고 순종적인 후계자
  ["괴량"]   = { social = 44, daring = 48, cold = 86, principle = 68, dominance = 36, suspicion = 66 }, -- 냉철한 형주 책사
  ["괴월"]   = { social = 58, daring = 44, cold = 82, principle = 44, dominance = 46, suspicion = 70 }, -- 실리적 형주 참모
  ["채모"]   = { social = 60, daring = 58, cold = 60, principle = 26, dominance = 72, suspicion = 68 }, -- 정략과 처세에 밝은 호족
  ["황조"]   = { social = 40, daring = 72, cold = 28, principle = 42, dominance = 68, suspicion = 62 }, -- 성급하고 거친 태수
  ["장임"]   = { social = 44, daring = 72, cold = 68, principle = 92, dominance = 38, suspicion = 46 }, -- 끝까지 절개를 지킨 명장
  ["장제"]   = { social = 48, daring = 66, cold = 52, principle = 36, dominance = 68, suspicion = 66 }, -- 난세의 서량 군벌
  ["이각"]   = { social = 38, daring = 82, cold = 26, principle = 16, dominance = 86, suspicion = 78 }, -- 조급하고 거친 동탁 잔당
  ["곽사"]   = { social = 40, daring = 80, cold = 24, principle = 14, dominance = 84, suspicion = 80 }, -- 의심 많고 잔혹한 군벌
  ["사섭"]   = { social = 74, daring = 32, cold = 74, principle = 70, dominance = 46, suspicion = 48 }, -- 교주를 안정시킨 노련한 태수
  ["왕윤"]   = { social = 54, daring = 70, cold = 66, principle = 86, dominance = 44, suspicion = 62 }, -- 연환계의 충신
  ["채옹"]   = { social = 70, daring = 28, cold = 62, principle = 82, dominance = 18, suspicion = 28 }, -- 온유한 대학자
  ["황보숭"] = { social = 52, daring = 64, cold = 76, principle = 90, dominance = 34, suspicion = 44 }, -- 한실의 정통 명장
  ["노식"]   = { social = 50, daring = 58, cold = 78, principle = 94, dominance = 32, suspicion = 40 }, -- 강직한 스승이자 장군
  ["화타"]   = { social = 60, daring = 52, cold = 74, principle = 88, dominance = 20, suspicion = 34 }, -- 권력에 무심한 신의
}

local function clamp(v)
  v = math.floor(tonumber(v) or 50)
  if v < 0 then return 0 end
  if v > 100 then return 100 end
  return v
end

local function hash_id(id)
  local s = tostring(id or "g000")
  local h = 5381
  for i = 1, #s do
    h = (h * 33 + string.byte(s, i)) % 2147483647
  end
  return h
end

local function rng_val(rng, seed_h, salt)
  if rng and type(rng.int) == "function" then
    return rng:int(12, 88)
  elseif rng and type(rng.float) == "function" then
    return 12 + math.floor(rng:float() * 77)
  end
  return 12 + ((seed_h + salt * 7919) % 77)
end

-- Deterministic one-time trait assignment (fixed thereafter for the entire game).
function M.assign(g, rng)
  local name = g and g.name
  local famous = name and M.FAMOUS[name] or nil
  if famous then
    return {
      social    = clamp(famous.social),
      daring    = clamp(famous.daring),
      cold      = clamp(famous.cold),
      principle = clamp(famous.principle),
      dominance = clamp(famous.dominance),
      suspicion = clamp(famous.suspicion),
    }
  end

  local h = hash_id(g and g.id)
  return {
    social    = clamp(rng_val(rng, h, 1)),
    daring    = clamp(rng_val(rng, h, 2)),
    cold      = clamp(rng_val(rng, h, 3)),
    principle = clamp(rng_val(rng, h, 4)),
    dominance = clamp(rng_val(rng, h, 5)),
    suspicion = clamp(rng_val(rng, h, 6)),
  }
end

return M
