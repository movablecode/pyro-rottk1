-- data/event_chains.lua — C5 CK-style Multi-step Narrative Event Chains (6 chains)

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
}
