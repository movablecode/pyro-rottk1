-- data/event_chains.lua — C5/C9 CK-style Multi-step Narrative Event Chains (12 chains)

return {
  {
    id = "chain_heir_education",
    title = "후계자 제왕학",
    category = "family",
    steps = {
      {
        id = "s1",
        title = "스승 초빙",
        text = "가문의 후계자가 성장하여 학문과 무예를 익힐 때가 되었습니다. 어떤 스승을 초빙하시겠습니까?",
        choices = {
          { label = "명유를 초빙해 경서와 정치를 가르친다", effects = { gold = -150, legitimacy = 5, loyalty = 4 }, next_step = "s2_pol" },
          { label = "노장에게 맡겨 병법과 무예를 연마시킨다", effects = { gold = -150, troops = 200, legitimacy = 3 }, next_step = "s2_war" },
        },
      },
      {
        id = "s2_pol",
        title = "조정 시찰",
        text = "후계자가 문관들과 더불어 백성의 조세와 곡창을 살폈습니다. 어떤 교훈을 새기게 하시겠습니까?",
        choices = {
          { label = "애민과 절제를 강조한다", effects = { stability = 1, legitimacy = 6, unrest = -5 }, next_step = "s3" },
          { label = "엄격한 법치와 기강을 강조한다", effects = { gold = 250, legitimacy = 4 }, next_step = "s3" },
        },
      },
      {
        id = "s2_war",
        title = "변경 순시",
        text = "후계자가 전선 장졸들과 함께 야영하며 사기를 드높였습니다. 군의 신망이 크게 올랐습니다.",
        choices = {
          { label = "장졸들에게 주식을 내린다", effects = { gold = -100, troops = 300, legitimacy = 6 }, next_step = "s3" },
          { label = "군율과 진법 훈련을 강화한다", effects = { legitimacy = 5, loyalty = 5 }, next_step = "s3" },
        },
      },
      {
        id = "s3",
        title = "후계자 성인식",
        text = "성대한 관례가 거행되어 온 가문이 후계자의 앞날을 축복했습니다. 명분이 크게 굳건해졌습니다.",
        choices = {
          { label = "온 세력에 후계자의 덕망을 선포한다", effects = { legitimacy = 8, claim = 12, loyalty = 6 } },
        },
      },
    },
  },
  {
    id = "chain_marriage_feast",
    title = "성대한 혼례와 사신단",
    category = "marriage",
    steps = {
      {
        id = "s1",
        title = "혼례 준비",
        text = "두 명문 가문의 혼례 소식이 중원에 퍼졌습니다. 예식의 격을 어떻게 정하시겠습니까?",
        choices = {
          { label = "황실급 성대한 혼례를 연다", effects = { gold = -300, legitimacy = 8, loyalty = 6 }, next_step = "s2" },
          { label = "실리를 중시하여 검소하게 치른다", effects = { gold = 100, stability = 1 }, next_step = "s2" },
        },
      },
      {
        id = "s2",
        title = "외교 사신단 접대",
        text = "인근 제후들이 보낸 축하 사신단이 도착했습니다. 혼인 동맹의 위상을 드러낼 기회입니다.",
        choices = {
          { label = "연회를 베풀어 우호를 다진다", effects = { gold = -120, legitimacy = 5, loyalty = 5 } },
          { label = "군사 열병으로 위엄을 과시한다", effects = { troops = 250, legitimacy = 4 } },
        },
      },
    },
  },
  {
    id = "chain_sibling_rivalry",
    title = "형제의 알력",
    category = "succession",
    steps = {
      {
        id = "s1",
        title = "파벌 분화",
        text = "두 형제를 따르는 문무 백관이 나뉘어 조정에 긴장이 감돌고 있습니다.",
        choices = {
          { label = "적장자의 명분을 분명히 세운다", effects = { legitimacy = 6, loyalty = -3 }, next_step = "s2" },
          { label = "양측을 불러 화해를 중재한다", effects = { gold = -150, stability = 1 }, next_step = "s2" },
        },
      },
      {
        id = "s2",
        title = "결단의 순간",
        text = "알력이 잦아들 기미가 보이지 않습니다. 가문의 안정을 위해 최종 조치를 내려야 합니다.",
        choices = {
          { label = "차남에게 변경의 중책을 맡겨 분리한다", effects = { troops = 200, unrest = -4, legitimacy = 4 } },
          { label = "공동 맹약으로 형제애를 다진다", effects = { legitimacy = 5, loyalty = 6, unrest = -6 } },
        },
      },
    },
  },
  {
    id = "chain_regent_ambition",
    title = "섭정의 야심",
    category = "ambition",
    steps = {
      {
        id = "s1",
        title = "권력 집중",
        text = "유력한 중신이 조정의 인사와 재정을 손아귀에 쥐며 야심을 드러내고 있습니다.",
        choices = {
          { label = "포상과 관직으로 마음을 산다", effects = { gold = -250, loyalty = 10 }, next_step = "s2" },
          { label = "비밀리에 측근을 심어 감시한다", effects = { gold = -100, legitimacy = 4 }, next_step = "s2" },
        },
      },
      {
        id = "s2",
        title = "군주의 위엄",
        text = "조정의 시선이 군주에게 쏠립니다. 이제 주도권을 되찾을지, 타협할지 결정해야 합니다.",
        choices = {
          { label = "정면으로 어명을 내려 권위를 세운다", effects = { legitimacy = 8, stability = 1, unrest = 4 } },
          { label = "공로를 인정하고 맹세를 받는다", effects = { loyalty = 8, legitimacy = 3, unrest = -4 } },
        },
      },
    },
  },
  {
    id = "chain_court_gossip",
    title = "궁중 밀담과 소문",
    category = "court",
    steps = {
      {
        id = "s1",
        title = "수상한 밀서",
        text = "내명부에서 오간 밀담이 외부 세력과 연관되어 있다는 소문이 돌고 있습니다.",
        choices = {
          { label = "철저히 조사하여 진위를 가린다", effects = { gold = -100, unrest = -5, legitimacy = 3 }, next_step = "s2" },
          { label = "소문을 묵살해 동요를 막는다", effects = { stability = 1, unrest = 3 }, next_step = "s2" },
        },
      },
      {
        id = "s2",
        title = "사건 종결",
        text = "궁중의 기강이 서서히 바로잡히고 있습니다.",
        choices = {
          { label = "법도를 엄히 공표한다", effects = { legitimacy = 5, unrest = -4 } },
        },
      },
    },
  },
  {
    id = "chain_bloodline_legacy",
    title = "가문의 유산",
    category = "family",
    steps = {
      {
        id = "s1",
        title = "선대의 유훈",
        text = "선대 군주가 남긴 가훈과 비책이 종묘에서 발견되었습니다.",
        choices = {
          { label = "종묘 제사를 올리며 유훈을 기린다", effects = { gold = -120, legitimacy = 9, loyalty = 6 }, next_step = "s2" },
          { label = "병법 비책을 전군에 반포한다", effects = { troops = 300, legitimacy = 5 }, next_step = "s2" },
        },
      },
      {
        id = "s2",
        title = "천하의 명문",
        text = "가문의 정통성이 온 중원에 드높이 울려 퍼졌습니다.",
        choices = {
          { label = "사관에게 역사를 기록하게 한다", effects = { legitimacy = 7, claim = 10 } },
        },
      },
    },
  },
  {
    id = "chain_alliance_rift",
    title = "혼인 동맹 파기 위기",
    category = "marriage",
    steps = {
      {
        id = "s1",
        title = "국경의 마찰",
        text = "혼인 동맹국 변경에서 상인과 수비병 사이에 충돌이 벌어져 사신이 항의했습니다.",
        choices = {
          { label = "예물과 서한을 보내 화친을 유지한다", effects = { gold = -180, legitimacy = 4, loyalty = 3 }, next_step = "s2" },
          { label = "강경히 맞서 자존심을 지킨다", effects = { troops = 150, unrest = 4 }, next_step = "s2" },
        },
      },
      {
        id = "s2",
        title = "동맹의 재확인",
        text = "양 가문의 원로들이 회동하여 혼인 동맹의 지속 여부를 논의하고 있습니다.",
        choices = {
          { label = "맹약을 갱신하여 신뢰를 회복한다", effects = { legitimacy = 6, loyalty = 4, unrest = -3 } },
          { label = "실리를 챙기며 병비를 정비한다", effects = { gold = 160, troops = 200 } },
        },
      },
    },
  },
  {
    id = "chain_western_steeds",
    title = "서량 명마 진상",
    category = "court",
    steps = {
      {
        id = "s1",
        title = "명마의 도착",
        text = "서량 상단이 뛰어난 전마 수십 필을 진상하며 무역 특혜를 청했습니다.",
        choices = {
          { label = "전량을 사들여 기병대에 배치한다", effects = { gold = -240, troops = 350 }, next_step = "s2" },
          { label = "상단에 관작을 내려 우호를 맺는다", effects = { legitimacy = 5, gold = 100 }, next_step = "s2" },
        },
      },
      {
        id = "s2",
        title = "장수의 호응",
        text = "명마를 얻은 전선의 장수들이 출진 의지를 불태우고 있습니다.",
        choices = {
          { label = "전군 사열을 열어 기세를 드높인다", effects = { loyalty = 6, legitimacy = 4 } },
        },
      },
    },
  },
  {
    id = "chain_imperial_seal",
    title = "황실 옥새 수색",
    category = "succession",
    steps = {
      {
        id = "s1",
        title = "낡은 우물의 단서",
        text = "폐허가 된 옛 궁터에서 전국옥새의 행방에 관한 증언이 나왔습니다.",
        choices = {
          { label = "밀사를 파견해 극비리에 수색한다", effects = { gold = -200, legitimacy = 8 }, next_step = "s2" },
          { label = "헛소문으로 규정하고 백성을 안심시킨다", effects = { stability = 1, unrest = -4 }, next_step = "s2" },
        },
      },
      {
        id = "s2",
        title = "천명의 향방",
        text = "옥새를 둘러싼 논의가 조정의 정통성을 다시금 일깨웠습니다.",
        choices = {
          { label = "한실의 법통을 잇는다고 천명한다", effects = { legitimacy = 10, claim = 10 } },
          { label = "백성의 안위가 곧 천명이라 선포한다", effects = { loyalty = 5, unrest = -6 } },
        },
      },
    },
  },
  {
    id = "chain_loyalist_petition",
    title = "선왕의 충신 청원",
    category = "ambition",
    steps = {
      {
        id = "s1",
        title = "백발 노신의 간언",
        text = "선대를 모신 노신이 조정에 올라 새 군주의 인사 정책을 간곡히 청원했습니다.",
        choices = {
          { label = "노신의 청을 받아들여 공신을 우대한다", effects = { gold = -150, loyalty = 8, legitimacy = 4 }, next_step = "s2" },
          { label = "젊은 인재를 중용해 쇄신을 꾀한다", effects = { legitimacy = 5, unrest = 3 }, next_step = "s2" },
        },
      },
      {
        id = "s2",
        title = "신구 조화",
        text = "조정의 원로와 신진 관료들이 균형을 찾기 시작했습니다.",
        choices = {
          { label = "합동 연회를 열어 화합을 다진다", effects = { loyalty = 5, stability = 1 } },
        },
      },
    },
  },
  {
    id = "chain_inner_court_charity",
    title = "내명부의 자선",
    category = "court",
    steps = {
      {
        id = "s1",
        title = "흉년의 구휼",
        text = "가뭄이 든 고을에 내명부가 사재를 털어 구휼미를 나누겠다고 아뢰었습니다.",
        choices = {
          { label = "조정의 창고를 열어 함께 돕는다", effects = { gold = -180, unrest = -10, legitimacy = 6 }, next_step = "s2" },
          { label = "내명부의 뜻만 가상히 여겨 허락한다", effects = { unrest = -5, loyalty = 4 }, next_step = "s2" },
        },
      },
      {
        id = "s2",
        title = "민심의 칭송",
        text = "백성들이 가문의 어진 덕을 칭송하며 거리가 평온을 되찾았습니다.",
        choices = {
          { label = "덕치를 기록해 사방에 알린다", effects = { legitimacy = 6, loyalty = 4 } },
        },
      },
    },
  },
  {
    id = "chain_heir_embassy",
    title = "왕자·공주 유학",
    category = "family",
    steps = {
      {
        id = "s1",
        title = "유학지 선정",
        text = "가문의 어린 후손을 당대의 명사 밑으로 보내 견문을 넓힐 때가 되었습니다.",
        choices = {
          { label = "서원의 대유에게 경학을 배우게 한다", effects = { gold = -140, legitimacy = 6 }, next_step = "s2" },
          { label = "동맹국의 수도로 보내 외교를 익히게 한다", effects = { gold = -140, loyalty = 5, legitimacy = 5 }, next_step = "s2" },
        },
      },
      {
        id = "s2",
        title = "금의환향",
        text = "수업을 마친 후손이 당당한 풍모로 돌아와 가문의 기둥이 되었습니다.",
        choices = {
          { label = "귀환을 축하하고 중임을 맡긴다", effects = { claim = 10, legitimacy = 6, loyalty = 5 } },
        },
      },
    },
  },
}
