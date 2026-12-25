-- data/scene_art.lua — Event / Encounter -> Scene Art Key mapping (S1)
-- Pure Lua 5.1. Maps novel_events.lua IDs (and optional encounter pair keys)
-- to keys from /tmp/mgr/rottk1_grand/scene_prompts.txt (assets/scenes/<key>.png).
-- If an illustration PNG is not yet generated on disk, src/render.lua silently
-- falls back to the standard 2-portrait dialogue layout.

local M = {}

M.SCENES = {
  -- Classic opening & Han twilight
  ["nov_oath_peach_garden"]      = "peach_oath",
  ["nov_yellow_turban"]          = "yellow_turbans",
  ["nov_dongzhuo_luoyang"]       = "dong_zhuo_arrival",
  ["nov_dongzhuo_deposition"]    = "dong_zhuo_fire",
  ["nov_anti_dong_coalition"]    = "dong_zhuo_arrival",
  ["nov_coalition_discord"]      = "dong_zhuo_fire",
  ["nov_sishui_pass"]            = "lv_bu_fight",
  ["nov_hulao_san_ying"]         = "lv_bu_fight",
  ["nov_imperial_seal"]          = "dong_zhuo_fire",
  ["nov_baimen_final"]           = "lübu_falling",
  ["nov_lu_bu_yuan_shoot"]       = "lübu_falling",
  ["nov_xuchang_move"]           = "cao_cao_counsel",
  ["nov_caocao_xudu_hunt"]       = "cao_cao_counsel",
  ["nov_wancheng_escape"]        = "wancheng_loss",
  ["nov_caocao_nanyang_retreat"] = "wancheng_loss",
  ["nov_caocao_xuzhou_aftermath"]= "yuzhou_betrayal",
  ["nov_caocao_qingzhou_corps"]  = "yellow_turbans",
  ["nov_xunyu_empty_box"]        = "cao_cao_counsel",
  ["nov_caocao_bronze_sparrow"]  = "cao_cao_poem",
  ["nov_caocao_short_song"]      = "cao_cao_poem",
  ["nov_caocao_duke_wei"]        = "cao_cao_counsel",
  ["nov_caocao_ye_capital"]      = "cao_cao_poem",
  ["nov_caocao_ye_scholars"]     = "cao_cao_poem",
  ["nov_caocao_luoyang_rebuild"] = "cao_cao_counsel",
  ["nov_caocao_wu_huan"]         = "guandu_charge",
  ["nov_caocao_north_peace"]     = "guandu_charge",
  ["nov_caocao_hexin_code"]      = "cao_cao_counsel",

  -- Guandu & Northern campaigns
  ["nov_guandu_supply_burn"]     = "guandu_burn",
  ["nov_wuchao_fire"]            = "guandu_burn",
  ["nov_caocao_guan_du_grain"]   = "guandu_burn",
  ["nov_guandu_victory"]         = "guandu_siege",
  ["nov_caocao_guandu_letters"]  = "guandu_ravages",
  ["nov_baima_duel"]             = "guandu_charge",
  ["nov_guanyu_baima_slash"]     = "guandu_charge",
  ["nov_caocao_baima_relief"]    = "guandu_charge",
  ["nov_guanyu_yanliang_wenchou"]= "guandu_charge",

  -- Three Visits, Longzhong, Jingzhou & Chibi
  ["nov_three_visits"]           = "three_visits",
  ["nov_zhuge_longzhong_map"]    = "longzhong_plan",
  ["nov_tripartite_oath"]        = "longzhong_plan",
  ["nov_xu_shu_farewell"]        = "longzhong_plan",
  ["nov_bowang_fire"]            = "bowang_expulse",
  ["nov_liubei_xinye_fire"]      = "bowang_expulse",
  ["nov_liubei_bowang_retreat"]  = "bowang_expulse",
  ["nov_changban_zhaoyun"]       = "chao_run",
  ["nov_changban_bridge"]        = "hankui_bridge",
  ["nov_zhangfei_dangyang_roar"] = "hankui_bridge",
  ["nov_liubei_jingzhou_flight"] = "chaisang_river_escape",
  ["nov_red_cliffs_fire"]        = "change_fire",
  ["nov_zhouyu_chibi_feast"]     = "chibi_cliffs",
  ["nov_huanggai_plan"]          = "change_fire",
  ["nov_huarong_mercy"]          = "huarong_trail",
  ["nov_guanyu_chibi_guard"]     = "huarong_trail",
  ["nov_sunquan_chibi_sword"]    = "lu_su_negotiation",
  ["nov_sunquan_zhuge_alliance"] = "lu_su_negotiation",
  ["nov_single_blade"]           = "borrow_jingzhou",
  ["nov_guanyu_single_blade"]    = "borrow_jingzhou",
  ["nov_sunce_taishici"]         = "sunce_ferry",
  ["nov_sunce_taishici_duel"]    = "sunce_ferry",
  ["nov_sunce_jade_seal"]        = "sunce_unify",
  ["nov_sunce_lujiang_oath"]     = "sunce_unify",
  ["nov_zhouyu_nan_jun"]         = "chibi_cliffs",
  ["nov_zhouyu_wu_training"]     = "sun_shu_water",
  ["nov_lumeng_white_robe"]      = "white_clothes",
  ["nov_white_coat_cross"]       = "white_clothes",
  ["nov_luxun_shiting_trap"]     = "fire_island",
  ["nov_hefei_800"]              = "feixin_bridge",
  ["nov_sunquan_hefei_retreat"]  = "feixin_bridge",
  ["nov_sunquan_hefei_gate"]     = "feixin_bridge",
  ["nov_hefei_castle"]           = "feitang_siege",
  ["nov_sunquan_nanjing_move"]   = "sunce_unify",
  ["nov_sunquan_jiangdong_council"] = "lu_su_counsel",
  ["nov_sunquan_wu_fleet"]       = "sun_shu_water",
  ["nov_sunquan_river_watch"]    = "sun_shu_water",
  ["nov_sunquan_danyang_recruit"]= "sunce_unify",
  ["nov_wu_foundation"]          = "sunce_unify",

  -- Guan Yu, Jingzhou & Yiling
  ["nov_guanyu_thousand_li"]     = "chao_run",
  ["nov_thousand_li_ride"]       = "chao_run",
  ["nov_jingzhou_flood"]         = "fancheng_flood",
  ["nov_guanyu_flood"]           = "fancheng_flood",
  ["nov_fancheng_siege"]         = "guanyu_flood",
  ["nov_guanyu_fancheng_siege"]  = "guanyu_flood",
  ["nov_guanyu_scratch_bone"]    = "guanyu_arm",
  ["nov_guanyu_xuzhou_guard"]    = "guanyu_end",
  ["nov_guanyu_xiangyang_banner"]= "maicheng_escape",
  ["nov_yiling_fire"]            = "yiling_fire",
  ["nov_sunquan_yiling_victory"] = "yiling_fire",
  ["nov_baidi_entrust"]          = "baidicheng_oath",
  ["nov_zhuge_bai_di_legacy"]    = "baidicheng_oath",

  -- Shu, Hanzhong, Nanman & Northern Campaigns
  ["nov_liubei_enters_shu"]      = "bowang_expulse",
  ["nov_luocheng_ambush"]        = "white_gate_avalanche",
  ["nov_tongguan_chase"]         = "tong_pass",
  ["nov_caocao_tong_pass_beard"] = "tong_pass",
  ["nov_dingjunshan"]            = "dingjun_mountain",
  ["nov_chicken_rib"]            = "dingjun_mountain",
  ["nov_zhaoyun_han_river"]      = "empty_city",
  ["nov_empty_fort"]             = "empty_city",
  ["nov_seven_captures"]         = "seven_captures",
  ["nov_zhuge_nanman_peace"]     = "seven_captures",
  ["nov_zhuge_southern_campaign"]= "nanman_rebellion",
  ["nov_zhuge_nanman_bridge"]    = "red_water",
  ["nov_northern_memorial"]      = "zhuge_liang_fu",
  ["nov_chushibiao_v2"]          = "zhuge_liang_fu",
  ["nov_jieting_loss"]           = "jieting_loss",
  ["nov_zhuge_jieting_lesson"]   = "jieting_loss",
  ["nov_zhuge_wooden_ox"]        = "qishan_first",
  ["nov_zhuge_liang_tactics_manual"] = "qishan_first",
  ["nov_zhuge_wuzhang_rain"]     = "wuzhang_lantern",
  ["nov_wuzhangyuan_star"]       = "wuzhang_lantern",
  ["nov_zhuge_autumn_scroll"]    = "wuzhang_lantern",
  ["nov_sima_wuzhang_dress"]     = "simayi_illness",
  ["nov_ten_ambushes"]           = "white_gate_avalanche",

  -- Late Era, Sima Clan & Fall of Shu
  ["nov_jiangwei_north"]         = "jiang_wei_nine",
  ["nov_jiangwei_nine_campaigns"]= "jiang_wei_nine",
  ["nov_jiangwei_shu_twilight"]  = "wei_killing_shu",
  ["nov_sword_pass"]             = "jiang_wei_nine",
  ["nov_jiangwei_taozhou_stand"] = "jiang_wei_nine",
  ["nov_yinpings_trail"]         = "wei_killing_shu",
  ["nov_dengai_yinping"]         = "wei_killing_shu",
  ["nov_dengai_chengdu_entry"]   = "chengdu_surrender",
  ["nov_liubei_chengdu_relief"]  = "chengdu_surrender",
  ["nov_gaoping_incident"]       = "simayi_coup",
  ["nov_simayi_gaoping_tombs"]   = "simayi_coup",
  ["nov_sima_wei_regency"]       = "simayi_family",
  ["nov_simayi_liaodong_snow"]   = "gong_snow",
  ["nov_liaodong_campaign"]      = "gong_snow",
  ["nov_simayi_meng_da"]         = "jicheng_defense",
  ["nov_sima_xincheng_raid"]     = "jicheng_defense",
  ["nov_caopi_abdication"]       = "three_jin",
  ["nov_three_kingdoms_finale"]  = "three_jin",
  ["nov_liubei_hanzhong_king"]   = "dingjun_mountain",
  ["nov_chengdu_emperor"]        = "chengdu_surrender",
  ["nov_yuanshu_emperor"]        = "dong_zhuo_arrival",

  -- S3 additions: ensure every assets/scenes/*.png key is mapped
  ["nov_diaochan_moon_prayer"]        = "diaochan_dance",
  ["nov_p98_diaochan_dongzhuo_night"] = "diaochan_dance",
  ["nov_p62_tianfeng_prison"]         = "guangling_prison",
  ["nov_luxun_merchant_fleet"]        = "penglai_island",
  ["nov_p55_zhouyu_wu_horizon"]       = "penglai_island",

  -- S4 Cycle 2 additions
  ["nov_p51_guanyu_chibi_moon"]       = "borrow_east_wind",
  ["nov_p55_guanyu_river_fog"]        = "straw_boat_borrow",
  ["nov_p57_xu_sheng_fake_wall"]      = "reed_mats",
  ["nov_zhuge_shu_justice"]           = "seven_reforms",
  ["nov_liubei_jing_south_pacify"]    = "three_captures",
  ["nov_caocao_ye_autumn_banquet"]    = "wcc_chu_table",

  -- S4 Cycle 3 additions
  ["nov_p64_zhaoyun_bow_rain"]        = "empty_strategy",
  ["nov_p101_jiakui_manchong_wall"]   = "jiangwan_defense",
  ["nov_p108_menghuo_masu_nanman"]    = "naiman_cavalry",
  ["nov_p97_xiahouba_jiangwei_pass"]  = "suplai_defection",
  ["nov_p113_zhangyi_madai_north"]    = "wei_yan_sprint",
  ["nov_p68_simashi_manchong_east"]   = "yanghugu_defense",
  ["nov_p57_gongsun_zan_tower"]       = "zhaoren_death",

  -- S4 Cycle 4 additions
  ["nov_p63_sima_wuzhang_autumn"]     = "dead_generals",
  ["nov_p67_sunquan_zhugejin_envoy"]  = "kongming_tongue_duel",
  ["nov_sunquan_wu_river_peace"]      = "marriage_gambit",
  ["nov_zhuge_qi_shan_camp"]          = "weijin_defeat",
  ["nov_p64_zhuge_wuzhang_lamp"]      = "zhuge_liang_last",

  -- S6 final 19 additions (100/100 scene art coverage)
  ["nov_caoren_fancheng_vow"]         = "caoren_flood",
  ["nov_p61_han_dang_veteran"]        = "ce_farewell",
  ["nov_p117_diaochan_guanyu_moon"]   = "diao_farewell",
  ["nov_p81_wangyun_caiyong_scrolls"] = "diaoche_tempt",
  ["nov_p60_zhuge_ke_dongxing"]       = "dongling_coup",
  ["nov_p60_yu_jin_rain"]             = "hansui_weir",
  ["nov_p83_liubei_liyan_baidi"]      = "liu_bei_end",
  ["nov_lumeng_scholar_lamp"]         = "lu_meng_study",
  ["nov_p61_huangfusong_night"]       = "puyang_fire",
  ["nov_p69_lingtong_dingfeng_river"] = "ruoxu_escape",
  ["nov_p110_guosi_jiaxu_changan"]    = "sichang_pavilion",
  ["nov_caocao_ye_granary"]           = "taiming_coup",
  ["nov_p58_ma_dai_legacy"]           = "wei_yan_end",
  ["nov_machao_western_wind"]         = "white_water",
  ["nov_caocao_xuchu_river"]          = "xuchuang_bone",
  ["nov_p75_zhangfei_machao_night"]   = "zhangfei_end",
  ["nov_p67_zhouyu_lusu_handover"]    = "zhou_yu_farewell",
  ["nov_caocao_hefei_wall"]           = "zhuge_dan_jiang_wei",
  ["nov_p50_liubei_oath_renew"]       = "zhugeliang_pear",
}

-- S8: Encounter pair key -> Scene Art Key mapping (pair_key(a, b) from data/encounter_lines.lua)
M.PAIR_SCENES = {
  ["관우|유비"]   = "peach_oath",
  ["유비|장비"]   = "peach_oath",
  ["관우|장비"]   = "peach_oath",
  ["유비|제갈량"] = "three_visits",
  ["제갈량|주유"] = "change_fire",
  ["사마의|제갈량"] = "empty_strategy",
  ["유비|조조"]   = "chibi_cliffs",
  ["관우|조조"]   = "huarong_trail",
  ["원소|조조"]   = "guandu_charge",
  ["순욱|조조"]   = "cao_cao_counsel",
  ["곽가|조조"]   = "puyang_fire",
  ["사마의|조조"] = "simayi_family",
  ["손권|주유"]   = "chibi_cliffs",
  ["노숙|손권"]   = "lu_su_counsel",
  ["손권|육손"]   = "yiling_fire",
  ["손권|여몽"]   = "lu_meng_study",
  ["노숙|주유"]   = "zhou_yu_farewell",
  ["주유|황개"]   = "borrow_east_wind",
  ["관우|여몽"]   = "white_clothes",
  ["관우|장료"]   = "guandu_siege",
  ["관우|조인"]   = "fancheng_flood",
  ["관우|황충"]   = "dingjun_mountain",
  ["관우|마초"]   = "white_water",
  ["동탁|여포"]   = "sichang_pavilion",
  ["여포|초선"]   = "diao_farewell",
  ["여포|조조"]   = "lv_bu_fight",
  ["여포|진궁"]   = "white_gate_avalanche",
  ["왕윤|초선"]   = "diaoche_tempt",
  ["동탁|왕윤"]   = "dong_zhuo_fire",
  ["강유|제갈량"] = "jiang_wei_nine",
  ["위연|제갈량"] = "wei_yan_sprint",
  ["맹획|제갈량"] = "seven_captures",
  ["마속|제갈량"] = "jieting_loss",
  ["방통|제갈량"] = "longzhong_plan",
  ["유비|조운"]   = "chao_run",
  ["손권|유비"]   = "marriage_gambit",
  ["유비|육손"]   = "yiling_fire",
  ["손권|조조"]   = "red_water",
  ["하후연|황충"] = "dingjun_mountain",
  ["강유|등애"]   = "weijin_defeat",
  ["손책|주유"]   = "sunce_ferry",
  ["손책|태사자"] = "sunce_unify",
  ["동탁|손견"]   = "dong_zhuo_arrival",
  ["원소|전풍"]   = "guangling_prison",
  ["원소|저수"]   = "guandu_burn",
  ["장각|황보숭"] = "yellow_turbans",
}

-- S10: Domestic assignment event -> Scene Art Key mapping (data/domestic_lines.lua tasks & axes)
M.DOMESTIC_SCENES = {
  -- 6 domestic tasks
  ["agri"]               = "seven_reforms",
  ["commerce"]           = "borrow_jingzhou",
  ["develop"]            = "longzhong_plan",
  ["fortify"]            = "jicheng_defense",
  ["order"]              = "seven_reforms",
  ["recruit"]            = "guandu_charge",
  -- 6 personality axes
  ["cold"]               = "lu_meng_study",
  ["daring"]             = "wei_yan_sprint",
  ["dominance"]          = "cao_cao_counsel",
  ["principle"]          = "three_visits",
  ["social"]             = "wcc_chu_table",
  ["suspicion"]          = "guangling_prison",
  -- 6 iconic task:axis pairings
  ["agri:principle"]     = "seven_reforms",
  ["commerce:social"]    = "lu_su_negotiation",
  ["develop:suspicion"]  = "cao_cao_counsel",
  ["fortify:daring"]     = "yanghugu_defense",
  ["order:cold"]         = "empty_strategy",
  ["recruit:dominance"]  = "naiman_cavalry",
}

-- S10: Emergent officer event -> Scene Art Key mapping (data/emergent_lines.lua axes & engine/emergent.lua action_kinds)
M.EMERGENT_SCENES = {
  -- 10 emergent action_kinds
  ["ambition_move"]   = "simayi_coup",
  ["bold_sortie"]     = "chao_run",
  ["intel_plan"]      = "suplai_defection",
  ["oath_pledge"]     = "peach_oath",
  ["guard_watch"]     = "jicheng_defense",
  ["fellowship"]      = "wcc_chu_table",
  ["faction_rally"]   = "dongling_coup",
  ["counter_intel"]   = "diaoche_tempt",
  ["rogue_sortie"]    = "wei_yan_sprint",
  ["loyal_sacrifice"] = "zhaoren_death",
  -- 6 personality axes
  ["cold"]            = "lu_meng_study",
  ["daring"]          = "bowang_expulse",
  ["dominance"]       = "simayi_family",
  ["principle"]       = "baidicheng_oath",
  ["social"]          = "lu_su_counsel",
  ["suspicion"]       = "taiming_coup",
}

function M.lookup(event_id, pair_key, opts)
  if event_id and M.SCENES[event_id] then
    return M.SCENES[event_id]
  end
  if pair_key and M.PAIR_SCENES and M.PAIR_SCENES[pair_key] then
    return M.PAIR_SCENES[pair_key]
  end
  if pair_key and M.SCENES[pair_key] then
    return M.SCENES[pair_key]
  end
  if event_id and M.DOMESTIC_SCENES and M.DOMESTIC_SCENES[event_id] then
    return M.DOMESTIC_SCENES[event_id]
  end
  if event_id and M.EMERGENT_SCENES and M.EMERGENT_SCENES[event_id] then
    return M.EMERGENT_SCENES[event_id]
  end
  if type(opts) == "table" then
    local kind = opts.kind
    local task = opts.task
    local axis = opts.axis
    local action_kind = opts.action_kind
    if kind == "domestic" or task then
      if task and axis and M.DOMESTIC_SCENES[task .. ":" .. axis] then
        return M.DOMESTIC_SCENES[task .. ":" .. axis]
      end
      if task and M.DOMESTIC_SCENES[task] then
        return M.DOMESTIC_SCENES[task]
      end
      if axis and M.DOMESTIC_SCENES[axis] then
        return M.DOMESTIC_SCENES[axis]
      end
    end
    if kind == "emergent" or action_kind then
      if action_kind and M.EMERGENT_SCENES[action_kind] then
        return M.EMERGENT_SCENES[action_kind]
      end
      if axis and M.EMERGENT_SCENES[axis] then
        return M.EMERGENT_SCENES[axis]
      end
    end
  end
  return nil
end

-- S12: Canonical Korean caption titles for all 100 scene art keys
M.TITLES = {
  ["baidicheng_oath"]       = "백제성의 탁고",
  ["borrow_east_wind"]      = "동남풍을 빌다",
  ["borrow_jingzhou"]       = "형주를 빌린 맹약",
  ["bowang_expulse"]        = "박망파의 화공",
  ["cao_cao_counsel"]       = "조조의 위왕 책봉",
  ["cao_cao_poem"]          = "동작대의 시",
  ["caoren_flood"]          = "번성 수공의 사투",
  ["ce_farewell"]           = "손책의 마지막 부탁",
  ["chaisang_river_escape"] = "백성과 함께 건넌 강",
  ["change_fire"]           = "적벽의 고육지계",
  ["chao_run"]              = "장판파의 조운",
  ["chengdu_surrender"]     = "성도의 귀부",
  ["chibi_cliffs"]          = "적벽의 불꽃",
  ["dead_generals"]         = "죽은 공명이 산 중달을 쫓다",
  ["diao_farewell"]         = "달빛 아래 이별",
  ["diaochan_dance"]        = "초선의 춤과 맹세",
  ["diaoche_tempt"]         = "연환계의 밀모",
  ["dingjun_mountain"]      = "정군산의 승전",
  ["dong_zhuo_arrival"]     = "반동탁 연합",
  ["dong_zhuo_fire"]        = "동탁의 낙양 방화",
  ["dongling_coup"]         = "동흥의 대승",
  ["empty_city"]            = "공성계",
  ["empty_strategy"]        = "열린 성문의 지략",
  ["fancheng_flood"]        = "수엄칠군",
  ["feitang_siege"]         = "합비신성 공방",
  ["feixin_bridge"]         = "소요진의 기습",
  ["fire_island"]           = "석정의 거짓 항복",
  ["gong_snow"]             = "요동 설원의 정벌",
  ["guandu_burn"]           = "오소 군량 소각",
  ["guandu_charge"]         = "관도 기병 돌격",
  ["guandu_ravages"]        = "관도의 서신 소각",
  ["guandu_siege"]          = "관도대전의 결말",
  ["guangling_prison"]      = "옥중의 마지막 충언",
  ["guanyu_arm"]            = "관우의 괄골요독",
  ["guanyu_end"]            = "하비성의 굳은 뜻",
  ["guanyu_flood"]          = "번성 수전의 위용",
  ["hankui_bridge"]         = "장판교의 일갈",
  ["hansui_weir"]           = "한수 범람의 승기",
  ["huarong_trail"]         = "화용도의 의리",
  ["jiang_wei_nine"]        = "강유의 아홉 번 북벌",
  ["jiangwan_defense"]      = "강변 성채의 방어",
  ["jicheng_defense"]       = "기성의 굳건한 수비",
  ["jieting_loss"]          = "읍참마속",
  ["kongming_tongue_duel"]  = "설전군유",
  ["liu_bei_end"]           = "백제성의 마지막 유언",
  ["longzhong_plan"]        = "융중대",
  ["lu_meng_study"]         = "괄목상대",
  ["lu_su_counsel"]         = "건업의 군신 회의",
  ["lu_su_negotiation"]     = "탁자를 벤 결단",
  ["lv_bu_fight"]           = "호뢰관 삼영전여포",
  ["lübu_falling"]          = "백문루의 최후",
  ["maicheng_escape"]       = "맥성의 탈출",
  ["marriage_gambit"]       = "강동 혼인 계략",
  ["naiman_cavalry"]        = "남중 철기 격파",
  ["nanman_rebellion"]      = "남정 출병의 서막",
  ["peach_oath"]            = "도원결의",
  ["penglai_island"]        = "동오 상선의 원항",
  ["puyang_fire"]           = "복양의 화공",
  ["qishan_first"]          = "제1차 기산 북벌",
  ["red_water"]             = "적벽의 붉은 강물",
  ["reed_mats"]             = "갈대 성벽의 기적",
  ["ruoxu_escape"]          = "포위를 뚫은 돌파",
  ["seven_captures"]        = "칠종칠금",
  ["seven_reforms"]         = "촉한의 엄정한 법도",
  ["sichang_pavilion"]      = "장안 누각의 정변",
  ["simayi_coup"]           = "고평릉의 변",
  ["simayi_family"]         = "사마씨의 권좌",
  ["simayi_illness"]        = "여인의 의복 도발",
  ["straw_boat_borrow"]     = "초선차전",
  ["sun_shu_water"]         = "장강 야간의 봉화",
  ["sunce_ferry"]           = "신정령의 일기토",
  ["sunce_unify"]           = "강동 평정의 깃발",
  ["suplai_defection"]      = "밀서와 귀순의 밤",
  ["taiming_coup"]          = "창고 성문의 정변",
  ["three_captures"]        = "형남 사군의 귀부",
  ["three_jin"]             = "조비의 선양",
  ["three_visits"]          = "삼고초려",
  ["tong_pass"]             = "동관의 추격전",
  ["wancheng_loss"]         = "완성의 기습과 퇴각",
  ["wcc_chu_table"]         = "업성의 가을 연회",
  ["wei_killing_shu"]       = "음평의 기습",
  ["wei_yan_end"]           = "위연의 최후",
  ["wei_yan_sprint"]        = "자오곡 선봉 행군",
  ["weijin_defeat"]         = "기산 진영의 포위",
  ["white_clothes"]         = "백의도강",
  ["white_gate_avalanche"]  = "낙봉파의 별",
  ["white_water"]           = "서량의 백의 철기",
  ["wuzhang_lantern"]       = "오장원의 등불",
  ["xuchuang_bone"]         = "위수 도강의 방패",
  ["yanghugu_defense"]      = "수춘 신성의 방어",
  ["yellow_turbans"]        = "황건적의 난",
  ["yiling_fire"]           = "이릉의 불길",
  ["yuzhou_betrayal"]       = "서주의 배신",
  ["zhangfei_end"]          = "장비 진영의 마지막 밤",
  ["zhaoren_death"]         = "역경루의 마지막 불빛",
  ["zhou_yu_farewell"]      = "주유의 마지막 당부",
  ["zhuge_dan_jiang_wei"]   = "수춘의 공성전",
  ["zhuge_liang_fu"]        = "출사표",
  ["zhuge_liang_last"]      = "오장원의 별",
  ["zhugeliang_pear"]       = "다시 세운 도원의 맹세",
}

-- S7: Gallery metadata helpers (lazy, read-only, pure Lua 5.1)
local _keys_cache = nil
local _first_event_cache = nil
local _meta_cache = nil
local _novel_index = nil

local function build_key_index()
  if _keys_cache and _first_event_cache then return end
  local by_key = {}
  for ev_id, skey in pairs(M.SCENES) do
    if type(skey) == "string" and skey ~= "" then
      local list = by_key[skey]
      if not list then
        list = {}
        by_key[skey] = list
      end
      list[#list + 1] = tostring(ev_id)
    end
  end
  local keys = {}
  local first_ev = {}
  for skey, list in pairs(by_key) do
    table.sort(list)
    keys[#keys + 1] = skey
    first_ev[skey] = list[1]
  end
  table.sort(keys)
  _keys_cache = keys
  _first_event_cache = first_ev
end

local function load_novel_index()
  if _novel_index then return _novel_index end
  local idx = {}
  local ok, ne = pcall(require, "data.novel_events")
  if ok and type(ne) == "table" then
    local list = ne.EVENTS or ne.LIST or ne
    for k, ev in pairs(list) do
      if type(ev) == "table" then
        local id = ev.id or (type(k) == "string" and k or nil)
        if id then idx[id] = ev end
      end
    end
  end
  _novel_index = idx
  return idx
end

function M.list_keys()
  build_key_index()
  return _keys_cache
end

-- S17: Gallery category tabs & filter helpers computed from scene_art tables
M.CATEGORIES = {
  { id = "all",      label = "전체" },
  { id = "novel",    label = "소설" },
  { id = "pair",     label = "조우" },
  { id = "domestic", label = "내정" },
  { id = "emergent", label = "창발" },
}

local _cat_keys_cache = nil

local function unique_sorted_values(tbl)
  local seen_k = {}
  local out = {}
  if type(tbl) == "table" then
    for _, v in pairs(tbl) do
      if type(v) == "string" and v ~= "" and not seen_k[v] then
        seen_k[v] = true
        out[#out + 1] = v
      end
    end
  end
  table.sort(out)
  return out
end

function M.list_keys_by_category(cat_id)
  if not _cat_keys_cache then
    _cat_keys_cache = {
      all      = M.list_keys(),
      novel    = unique_sorted_values(M.SCENES),
      pair     = unique_sorted_values(M.PAIR_SCENES),
      domestic = unique_sorted_values(M.DOMESTIC_SCENES),
      emergent = unique_sorted_values(M.EMERGENT_SCENES),
    }
  end
  local cid = (cat_id and _cat_keys_cache[cat_id]) and cat_id or "all"
  return _cat_keys_cache[cid]
end

function M.category_stats(seen)
  seen = type(seen) == "table" and seen or {}
  local stats = {}
  for _, cat in ipairs(M.CATEGORIES) do
    local list = M.list_keys_by_category(cat.id)
    local unlocked = 0
    for _, k in ipairs(list) do
      if seen[k] then unlocked = unlocked + 1 end
    end
    stats[cat.id] = { unlocked = unlocked, total = #list }
  end
  return stats
end

function M.next_locked(cat_id, seen)
  seen = type(seen) == "table" and seen or {}
  local list = M.list_keys_by_category(cat_id)
  for _, k in ipairs(list) do
    if not seen[k] then
      return k
    end
  end
  return nil
end

function M.event_for_key(scene_key)
  build_key_index()
  return _first_event_cache[scene_key]
end

local function make_hint(ev, scene_key)
  if type(ev) ~= "table" then
    return "연의 이벤트를 통해 해금됩니다."
  end
  local parts = {}
  if ev.min_year and ev.max_year then
    parts[#parts + 1] = string.format("%d~%d년경", ev.min_year, ev.max_year)
  elseif ev.min_year then
    parts[#parts + 1] = string.format("%d년 이후", ev.min_year)
  end
  if ev.speaker and ev.speaker ~= "" then
    parts[#parts + 1] = tostring(ev.speaker) .. " 관련"
  elseif type(ev.required_generals) == "table" and ev.required_generals[1] then
    parts[#parts + 1] = tostring(ev.required_generals[1]) .. " 등장"
  end
  if #parts == 0 then
    return "캠페인 중 " .. tostring(scene_key) .. " 관련 이벤트"
  end
  return table.concat(parts, " · ") .. " 이벤트"
end

function M.meta(scene_key)
  if not _meta_cache then _meta_cache = {} end
  if _meta_cache[scene_key] then return _meta_cache[scene_key] end
  local ev_id = M.event_for_key(scene_key)
  local idx = load_novel_index()
  local ev = ev_id and idx[ev_id] or nil
  local summary = nil
  if ev and type(ev.lines) == "table" and ev.lines[1] then
    local l1 = ev.lines[1]
    summary = (type(l1) == "table" and (l1.text or l1.line)) or (type(l1) == "string" and l1 or nil)
  elseif ev and type(ev.text) == "string" and ev.text ~= "" then
    summary = ev.text
  end
  local hint_txt = make_hint(ev, scene_key)
  local info = {
    key = scene_key,
    event_id = ev_id,
    title = (M.TITLES and M.TITLES[scene_key]) or (ev and ev.title) or scene_key,
    hint = hint_txt,
    summary = summary or hint_txt,
  }
  _meta_cache[scene_key] = info
  return info
end

return M
