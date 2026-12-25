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

  -- S78 Batch 2 additions: +30 new scene illustrations (100 -> 130 unique keys, 174 -> 204 novel mappings)
  ["nov_caocao_xudu_harvest"]         = "autumn_rice_harvest",
  ["nov_caocao_ye_market"]            = "ye_bustling_market",
  ["nov_liubei_jianning_peace"]       = "village_well_gossip",
  ["nov_p101_jiakui_simayi_canal"]    = "canal_irrigation_build",
  ["nov_p101_huatuo_xunyu_care"]      = "winter_hearth_refugees",
  ["nov_zhuge_shu_school"]            = "chengdu_academy_hall",
  ["nov_zhouyu_chaisang_autumn"]      = "jianye_poetry_garden",
  ["nov_p92_caiyong_wangyun_scrolls"] = "luoyang_library_restoration",
  ["nov_p63_xunyu_ye_archive"]        = "bamboo_scroll_scribe",
  ["nov_p54_simayi_luoyang_watch"]    = "astronomer_star_tower",
  ["nov_liubei_chengdu_lanterns"]     = "chengdu_lantern_festival",
  ["nov_guanyu_jing_banquet"]         = "new_year_drum_dance",
  ["nov_liubei_hanzhong_spring"]      = "village_children_kite",
  ["nov_liubei_chengdu_spring"]       = "spring_peach_market",
  ["nov_zhuge_lusu_mourning"]         = "river_boat_lanterns",
  ["nov_sunquan_wu_shipyard"]         = "jiangdong_shipyard_dawn",
  ["nov_sunquan_chaisang_watch"]      = "yangtze_fleet_review",
  ["nov_p117_liuqi_guanyu_river"]     = "foggy_river_ferry",
  ["nov_sima_wei_granary"]            = "canal_grain_barge",
  ["nov_guanyu_jiangling_watch"]      = "coastal_lighthouse_watch",
  ["nov_caocao_hefei_edict"]          = "catapult_battery_hill",
  ["nov_p62_yuejin_ladder"]           = "siege_tower_approach",
  ["nov_zhuge_shu_bridge"]            = "shu_cliff_plank_road",
  ["nov_p51_simayi_fancheng_snow"]    = "wooden_ox_supply_train",
  ["nov_sima_guanzhong_watch"]        = "border_beacon_chain",
  ["nov_p103_menghuo_jiangwei_south"] = "huatuo_herb_clinic",
  ["nov_p52_zhangliao_north_watch"]   = "blacksmith_forge_night",
  ["nov_liubei_hanzhong_autumn"]      = "silk_loom_workshop",
  ["nov_simayi_patience_tea"]         = "tea_house_truce",
  ["nov_sunquan_wu_diplomacy_hall"]   = "envoy_gate_welcome",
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

  -- S26 additions: +54 iconic encounter pairs (46 -> 100 total)
  ["법정|유비"]   = "dingjun_mountain",
  ["유비|황충"]   = "dingjun_mountain",
  ["마초|유비"]   = "white_water",
  ["위연|유비"]   = "wei_yan_sprint",
  ["방통|유비"]   = "white_gate_avalanche",
  ["강유|유비"]   = "baidicheng_oath",
  ["서서|유비"]   = "three_visits",
  ["미축|유비"]   = "chaisang_river_escape",
  ["간옹|유비"]   = "zhugeliang_pear",
  ["장비|제갈량"] = "hankui_bridge",
  ["관우|제갈량"] = "borrow_jingzhou",
  ["비의|제갈량"] = "seven_reforms",
  ["법정|제갈량"] = "qishan_first",
  ["서서|제갈량"] = "longzhong_plan",
  ["제갈량|황충"] = "dingjun_mountain",
  ["제갈량|조조"] = "straw_boat_borrow",
  ["관우|주창"]   = "maicheng_escape",
  ["관우|관평"]   = "guanyu_flood",
  ["관우|조운"]   = "borrow_jingzhou",
  ["마초|장비"]   = "white_water",
  ["엄안|장비"]   = "zhangfei_end",
  ["마대|위연"]   = "wei_yan_end",
  ["맹획|축융"]   = "nanman_rebellion",
  ["강유|종회"]   = "wei_killing_shu",
  ["비의|장완"]   = "jiangwan_defense",
  ["조조|하후돈"] = "bowang_expulse",
  ["조조|하후연"] = "tong_pass",
  ["장료|조조"]   = "feixin_bridge",
  ["조조|허저"]   = "xuchuang_bone",
  ["전위|조조"]   = "wancheng_loss",
  ["서황|조조"]   = "guandu_siege",
  ["우금|조조"]   = "hansui_weir",
  ["조인|조조"]   = "caoren_flood",
  ["가후|조조"]   = "wancheng_loss",
  ["정욱|조조"]   = "cao_cao_counsel",
  ["순유|조조"]   = "guandu_ravages",
  ["조조|진궁"]   = "puyang_fire",
  ["동탁|조조"]   = "dong_zhuo_fire",
  ["사마사|사마의"] = "simayi_coup",
  ["사마소|사마의"] = "simayi_family",
  ["사마의|장합"] = "jieting_loss",
  ["등애|사마의"] = "wei_killing_shu",
  ["조비|조식"]   = "three_jin",
  ["악진|장료"]   = "feixin_bridge",
  ["감녕|장료"]   = "feitang_siege",
  ["손권|장소"]   = "lu_su_counsel",
  ["감녕|손권"]   = "sun_shu_water",
  ["능통|손권"]   = "ruoxu_escape",
  ["손권|황개"]   = "change_fire",
  ["손권|정봉"]   = "dongling_coup",
  ["서성|손권"]   = "reed_mats",
  ["여몽|육손"]   = "white_clothes",
  ["감녕|능통"]   = "sun_shu_water",
  ["유비|유장"]   = "chengdu_surrender",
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
  -- S27: +18 curated famous officers from data/domestic_lines.lua (18 -> 36 total)
  ["제갈량"]             = "seven_reforms",
  ["조조"]               = "cao_cao_counsel",
  ["손권"]               = "sunce_unify",
  ["유비"]               = "chaisang_river_escape",
  ["사마의"]             = "simayi_family",
  ["순욱"]               = "cao_cao_counsel",
  ["노숙"]               = "lu_su_counsel",
  ["육손"]               = "yiling_fire",
  ["장완"]               = "jiangwan_defense",
  ["비의"]               = "seven_reforms",
  ["미축"]               = "borrow_jingzhou",
  ["정욱"]               = "guandu_ravages",
  ["곽가"]               = "puyang_fire",
  ["주유"]               = "chibi_cliffs",
  ["여몽"]               = "lu_meng_study",
  ["관우"]               = "guanyu_arm",
  ["장비"]               = "hankui_bridge",
  ["조운"]               = "chao_run",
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
  -- S27: +14 curated famous officers from data/emergent_lines.lua (16 -> 30 total)
  ["조조"]            = "guandu_charge",
  ["사마의"]          = "simayi_coup",
  ["제갈량"]          = "zhuge_liang_fu",
  ["여포"]            = "lv_bu_fight",
  ["관우"]            = "huarong_trail",
  ["장비"]            = "zhangfei_end",
  ["조운"]            = "chao_run",
  ["강유"]            = "jiang_wei_nine",
  ["위연"]            = "wei_yan_sprint",
  ["가후"]            = "wancheng_loss",
  ["주유"]            = "borrow_east_wind",
  ["손권"]            = "marriage_gambit",
  ["동탁"]            = "dong_zhuo_fire",
  ["원소"]            = "guandu_burn",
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

  -- S78 Batch 2 titles (+30 -> 130 total)
  ["astronomer_star_tower"]       = "관성대의 밤하늘",
  ["autumn_rice_harvest"]         = "황금 들판의 추수",
  ["bamboo_scroll_scribe"]        = "죽간에 새긴 기록",
  ["blacksmith_forge_night"]      = "밤새 달군 대장간",
  ["border_beacon_chain"]         = "능선 위의 연쇄 봉화",
  ["canal_grain_barge"]           = "운하를 건너는 군량선",
  ["canal_irrigation_build"]      = "수리와 물레방아 정비",
  ["catapult_battery_hill"]       = "능선의 투석기 포진",
  ["chengdu_academy_hall"]        = "성도의 학당",
  ["chengdu_lantern_festival"]    = "성도의 등불 축제",
  ["coastal_lighthouse_watch"]    = "강변 등대의 밤경계",
  ["envoy_gate_welcome"]          = "사신을 맞는 성문",
  ["foggy_river_ferry"]           = "안개 낀 아침 나룻배",
  ["huatuo_herb_clinic"]          = "약초 향기 감도는 막사",
  ["jiangdong_shipyard_dawn"]     = "새벽빛 강동 조선소",
  ["jianye_poetry_garden"]        = "건업 누정의 시회",
  ["luoyang_library_restoration"] = "낙양 서고의 복원",
  ["new_year_drum_dance"]         = "눈 내리는 새해 북춤",
  ["river_boat_lanterns"]         = "강물 위의 연등",
  ["shu_cliff_plank_road"]        = "촉도의 험준한 잔도",
  ["siege_tower_approach"]        = "성벽 앞의 거대 충차",
  ["silk_loom_workshop"]          = "촉금 베틀의 빛깔",
  ["spring_peach_market"]         = "봄날 복숭아 꽃길",
  ["tea_house_truce"]             = "비 오는 국경 찻집의 화친",
  ["village_children_kite"]       = "봄바람과 아이들의 연",
  ["village_well_gossip"]         = "버드나무 아래 우물가",
  ["winter_hearth_refugees"]      = "눈보라 속 구휼 솥",
  ["wooden_ox_supply_train"]      = "목우유마 보급 행렬",
  ["yangtze_fleet_review"]        = "장강 수군의 대열병",
  ["ye_bustling_market"]          = "업성의 활기찬 장터",
}

-- S23: Short 1-2 line Korean flavor blurbs for all 100 scene keys (shown in gallery detail view)
M.BLURBS = {
  ["baidicheng_oath"]       = "죽음을 앞둔 유비가 백제성에서 제갈량에게 어린 후주와 촉한의 대업을 눈물로 맡겼다.",
  ["borrow_east_wind"]      = "한겨울 장강 위에서 제갈량이 기단을 쌓고 기도하자, 적벽의 판도를 뒤집는 동남풍이 불어왔다.",
  ["borrow_jingzhou"]       = "손권과의 동맹 속에 유비 측이 형주를 빌려 기반을 다지며 삼국 정립의 발판을 마련했다.",
  ["bowang_expulse"]        = "신야를 지킨 제갈량이 좁은 박망파 협곡으로 하후돈을 유인해 불길로 첫 승리를 거뒀다.",
  ["cao_cao_counsel"]       = "중원의 패권을 잡은 조조가 위왕의 자리에서 책사들과 천하 경영의 다음 수를 논했다.",
  ["cao_cao_poem"]          = "높은 동작대 위에서 조조가 북방 통일의 감회를 시에 담아 군웅의 기개를 읊었다.",
  ["caoren_flood"]          = "거센 빗물과 강물이 번성을 덮쳐 와도 조인은 성벽 위에서 끝까지 버티며 전선을 지켜 냈다.",
  ["ce_farewell"]           = "젊은 소패왕 손책이 불의의 화살에 쓰러지며 아우 손권과 주유에게 강동의 앞날을 부탁했다.",
  ["chaisang_river_escape"] = "쫓기는 와중에도 유비는 백성들을 버리지 않고 장강을 건너며 인의의 군주로서 이름을 남겼다.",
  ["change_fire"]           = "황개의 몸을 아끼지 않은 고육지계와 주유의 지략이 맞물려 적벽 화공의 준비가 끝났다.",
  ["chao_run"]              = "조조의 대군 속 장판파를 홀로 질주한 조운이 품에 아두를 안고 일곱 번 적진을 뚫었다.",
  ["chengdu_surrender"]     = "오랜 공성 끝에 유장이 성도 성문을 열어 바치며, 익주가 촉한의 새로운 터전이 되었다.",
  ["chibi_cliffs"]          = "붉게 타오르는 장강 절벽 아래 조조의 대함대가 무너지며 천하 삼분의 막이 올랐다.",
  ["dead_generals"]         = "제갈량의 목상을 본 사마의가 급히 군을 물려, 죽은 공명이 산 중달을 쫓는 일화를 남겼다.",
  ["diao_farewell"]         = "붉은 노을이 내려앉은 성벽 위에서 초선과 여포가 다가오는 운명 앞에 조용히 작별을 나눴다.",
  ["diaochan_dance"]        = "달빛이 흐르는 후원에서 초선이 춤과 눈물로 동탁과 여포 사이의 균열을 깊이 파고들었다.",
  ["diaoche_tempt"]         = "기름등불 아래 왕윤과 초선이 조정을 구하기 위한 연환계의 마지막 퍼즐을 맞췄다.",
  ["dingjun_mountain"]      = "황충이 정군산의 높은 기세를 타고 하후연을 격파하며 한중 쟁탈전의 승기를 거머쥐었다.",
  ["dong_zhuo_arrival"]     = "폭정을 휘두르는 동탁에 맞서 천하의 제후들이 한자리에 모여 반동탁 연합의 깃발을 올렸다.",
  ["dong_zhuo_fire"]        = "연합군이 다가오자 동탁이 낙양을 불태우고 천도를 강행하며 천년 도성이 잿더미가 되었다.",
  ["dongling_coup"]         = "눈보라가 몰아치는 동흥 강변에서 수문과 제방을 활용한 기습으로 대군의 포위를 깨뜨렸다.",
  ["empty_city"]            = "성문을 활짝 열고 거문고를 탄 제갈량의 침착함이 사마의의 의심을 자극해 위기를 넘겼다.",
  ["empty_strategy"]        = "텅 빈 성벽 위 향불과 거문고 소리만이 흐르자, 의심 깊은 적장은 함정을 두려워해 물러섰다.",
  ["fancheng_flood"]        = "관우가 한수의 둑을 터뜨려 우금의 칠군을 물속에 잠기게 하며 중원을 뒤흔들었다.",
  ["feitang_siege"]         = "물가에서 물러난 고지에 세운 합비신성이 거센 공격을 받아내며 위나라 동남 전선을 지켜 냈다.",
  ["feixin_bridge"]         = "안개 낀 새벽 장료가 팔백 기병으로 소요진을 돌파하며 강동 대군의 기세를 단숨에 꺾었다.",
  ["fire_island"]           = "거짓 항복에 속아 석정에 깊숙이 들어온 위나라 군영이 밤새 타오른 불길에 무너졌다.",
  ["gong_snow"]             = "눈보라를 뚫고 요동 벌판을 달린 사마의의 기습이 공손연의 세력을 단숨에 평정했다.",
  ["guandu_burn"]           = "조조가 오소의 군량 창고를 기습해 불태우면서 관도대전의 균형이 하루아침에 기울었다.",
  ["guandu_charge"]         = "북방의 거센 바람 속에서 기병들이 정면으로 격돌하며 중원의 패자를 가르는 혈전이 시작됐다.",
  ["guandu_ravages"]        = "승리 후 조조는 자신에게 내통했던 신하들의 서신을 태워 버리며 내부의 불안을 잠재웠다.",
  ["guandu_siege"]          = "오랜 대치 끝에 원소군이 무너지며 조조가 하북으로 나아갈 결정적 기반을 손에 쥐었다.",
  ["guangling_prison"]      = "차가운 옥중에서도 전풍은 끝까지 주군을 위한 직언을 거두지 않은 채 마지막 탄식을 남겼다.",
  ["guanyu_arm"]            = "독화살을 맞은 팔뼈를 긁어내는 동안에도 관우는 흔들리지 않고 바둑을 두며 태연함을 지켰다.",
  ["guanyu_end"]            = "하비성에 고립된 관우가 조조의 회유 앞에서도 옛 형님과의 의리를 굽히지 않고 지켜 냈다.",
  ["guanyu_flood"]          = "불어난 한수 위에서 붉은 깃발을 세운 관우의 수군이 번성 전선을 압박했다.",
  ["hankui_bridge"]         = "장비가 홀로 장판교에 서서 천둥 같은 일갈을 토해내자 조조군이 다리 앞에서 숨을 멈췄다.",
  ["hansui_weir"]           = "폭우로 불어난 한수의 수위가 적진을 덮치는 순간, 고지대를 택한 군율이 빛을 발했다.",
  ["huarong_trail"]         = "패주하는 조조를 화용도 좁은 길에서 가로막았던 관우는 옛 은혜를 잊지 않고 길을 열어 주었다.",
  ["jiang_wei_nine"]        = "제갈량의 뜻을 이어받은 강유가 기울어진 국력 속에서도 아홉 차례나 북벌의 깃발을 올렸다.",
  ["jiangwan_defense"]      = "수로와 철벽 성채가 맞물린 강변 요새가 쏟아지는 공세를 막아내며 후방을 굳건히 지켰다.",
  ["jicheng_defense"]       = "가파른 성벽을 등진 수비군이 한 치도 물러서지 않으며 적의 포위망을 버텨 냈다.",
  ["jieting_loss"]          = "가정의 요충지를 잃은 제갈량이 눈물을 머금고 군율에 따라 아끼던 마속을 베었다.",
  ["kongming_tongue_duel"]  = "젊은 제갈량이 백발이 성성한 동오의 유생들을 상대로 날카로운 언변으로 항복론을 잠재웠다.",
  ["liu_bei_end"]           = "백제성 침상에서 숨을 거두는 순간까지 유비는 한실 부흥과 아들의 안위를 신하에게 부탁했다.",
  ["longzhong_plan"]        = "초가집의 등불 아래 제갈량이 천하를 셋으로 나누는 융중대의 원대한 청사진을 펼쳐 보였다.",
  ["lu_meng_study"]         = "바쁜 군무 속에서도 학문을 놓지 않은 여몽이 놀라운 안목으로 모두를 감탄케 했다.",
  ["lu_su_counsel"]         = "건업 조정에서 노숙이 대세의 균형을 짚으며 항복이 아닌 항전과 동맹의 길을 제시했다.",
  ["lu_su_negotiation"]     = "탁자를 단칼에 내려친 결단으로 동오의 의지가 하나로 모이며 적벽 항전의 서막이 열렸다.",
  ["lv_bu_fight"]           = "호뢰관 앞에서 유비·관우·장비 세 형제가 천하무쌍 여포와 맞서 명승부를 펼쳤다.",
  ["lübu_falling"]          = "백문루의 포위망 속에서 방천화극의 영웅 여포도 결국 시대의 흐름 앞에 쓰러졌다.",
  ["maicheng_escape"]       = "깊은 밤 안개를 뚫고 맥성을 빠져나가려던 관우 일행이 사방의 매복 속에 최후를 맞았다.",
  ["marriage_gambit"]       = "화려한 혼례 깃발을 단 누선이 장강을 건너며 강동의 계략이 새로운 동맹으로 뒤바뀌었다.",
  ["naiman_cavalry"]        = "촉한의 견고한 보병 방진이 험한 남중 들판을 질주하는 철갑 기병의 돌격을 받아내어 깨뜨렸다.",
  ["nanman_rebellion"]      = "북벌에 앞서 후방을 안정시키기 위해 제갈량이 험준한 남중 땅으로 군사를 이끌었다.",
  ["peach_oath"]            = "복숭아꽃이 만발한 정원에서 유비·관우·장비가 한날한시에 죽기를 맹세하며 의형제를 맺었다.",
  ["penglai_island"]        = "장강 하구를 떠난 동오의 상선과 함대가 안개 낀 먼 바다로 뻗어나가며 국력을 키웠다.",
  ["puyang_fire"]           = "치솟는 화염 속에 복양의 성문이 닫히며, 치밀한 매복과 대담한 돌파가 맞부딪쳤다.",
  ["qishan_first"]          = "긴 준비 끝에 기산에 모습을 드러낸 촉군의 정갈한 진영이 북방 전선을 크게 흔들었다.",
  ["red_water"]             = "적벽의 불빛이 강물을 붉게 물들이며 수많은 군선과 야망이 장강 물결에 휩쓸려 갔다.",
  ["reed_mats"]             = "물안개 속에 갈대와 천으로 꾸민 거짓 성벽이 적의 수군을 속여 강동의 방어선을 구했다.",
  ["ruoxu_escape"]          = "겹겹이 에워싼 포위망 속에서도 젊은 장수가 마지막 빛이 다할 때까지 길을 뚫고 빠져나왔다.",
  ["seven_captures"]        = "일곱 번 사로잡고 일곱 번 놓아준 끝에 맹획이 진심으로 무릎을 꿇으며 남중이 평온해졌다.",
  ["seven_reforms"]         = "엄정한 법도와 공정한 상벌로 촉한의 내정을 정비하며 북벌을 지탱할 기틀을 다졌다.",
  ["sichang_pavilion"]      = "높은 장안 누각에서 폭군을 향한 칼날이 번뜩이며 어지러웠던 도성의 권력이 요동쳤다.",
  ["simayi_coup"]           = "고평릉의 변으로 낙양 성문이 굳게 닫히며 위나라의 실권이 사마씨 손에 넘어갔다.",
  ["simayi_family"]         = "긴 인내 끝에 낙양 조정의 중심에 선 사마의가 다음 세대의 대업을 조용히 다졌다.",
  ["simayi_illness"]        = "성문을 닫고 버티는 사마의에게 제갈량이 여인의 의복을 보내며 날카로운 심리전을 펼쳤다.",
  ["straw_boat_borrow"]     = "짙은 안개 속 허수아비 배로 적의 화살 십만 발을 빌려 오며 전선의 전세를 단숨에 바꿨다.",
  ["sun_shu_water"]         = "어두운 장강 밤하늘에 수군의 봉화가 연이어 타오르며 강동의 경계선이 굳건히 유지됐다.",
  ["sunce_ferry"]           = "신정령 언덕에서 맞붙은 손책과 태사자가 승부를 가리지 못한 호각의 일기토로 벗이 되었다.",
  ["sunce_unify"]           = "아버지의 뜻을 이은 손책이 강동의 호걸들을 아우르며 오나라 백 년 기틀을 세웠다.",
  ["suplai_defection"]      = "촛불이 흔들리는 막사 안에서 밀서 한 통과 금인이 오가며 적장의 마음이 조용히 돌아섰다.",
  ["taiming_coup"]          = "어둠이 내린 틈을 타 갑옷을 입은 병사들이 곳간 성문을 장악하며 정변의 막이 올랐다.",
  ["three_captures"]        = "형남 사군의 장수들과 백성이 차례로 귀부하며 유비의 기반이 남쪽으로 넓게 뻗어 나갔다.",
  ["three_jin"]             = "후한의 마지막 황제가 선양의 조서를 내리고 조비가 황제에 오르며 새 시대가 열렸다.",
  ["three_visits"]          = "눈보라 속에서도 세 번이나 초가집을 찾은 유비의 정성이 마침내 와룡 제갈량을 움직였다.",
  ["tong_pass"]             = "마초의 거센 추격에 동관 벌판이 들끓고, 조조가 위기 끝에 간신히 전선을 수습했다.",
  ["wancheng_loss"]         = "완성의 기습 속에서 값비싼 희생을 치른 조조군이 뼈아픈 교훈을 안고 물러났다.",
  ["wcc_chu_table"]         = "가을바람이 부는 업성 연회장에서 시와 술잔이 오가며 승리의 여운이 깊어졌다.",
  ["wei_killing_shu"]       = "아무도 예상 못 한 음평의 험한 산길을 넘어 등애가 성도 코앞에 모습을 드러냈다.",
  ["wei_yan_end"]           = "오장원 철군 후 불화가 폭발하며, 촉한의 맹장이었던 위연이 막사 안에서 최후를 맞았다.",
  ["wei_yan_sprint"]        = "새벽 안개가 걷히기 전 가벼운 무장의 선봉대가 깎아지른 협곡 산길을 빠르게 돌파했다.",
  ["weijin_defeat"]         = "기산의 깊은 골짜기에 갇힌 위나라 병사들이 겹겹이 에워싸인 포위망 속에서 흔들렸다.",
  ["white_clothes"]         = "상인으로 변장한 여몽의 수군이 흰옷을 입고 강을 건너 형주의 망루를 기습했다.",
  ["white_gate_avalanche"]  = "좁은 낙봉파 협곡의 매복에 걸려 봉추 방통이 익주의 하늘 아래에서 짧게 빛나다 졌다.",
  ["white_water"]           = "아버지의 원한을 품고 흰 상복의 갑옷을 입은 서량 철기가 중원 들판을 거세게 휩쓸었다.",
  ["wuzhang_lantern"]       = "오장원 막사의 밤바람 속에 일곱 개의 등불이 흔들리며 승상의 마지막 기도가 깊어갔다.",
  ["xuchuang_bone"]         = "화살이 빗발치는 위수 나루터에서 허저가 안장을 방패 삼아 조조의 목숨을 끝까지 지켜 냈다.",
  ["yanghugu_defense"]      = "반란의 불길이 번진 수춘 성벽 위에서 수비군이 끝까지 진형을 잃지 않고 농성을 이어 갔다.",
  ["yellow_turbans"]        = "가난과 폭정에 지친 백성들이 누런 두건을 쓰고 일어서며 후한 말 대난세의 서막이 열렸다.",
  ["yiling_fire"]           = "깊은 숲속 촉군의 진영이 육손의 화공에 휩싸여, 이릉의 불길이 긴 밤하늘을 밝혔다.",
  ["yuzhou_betrayal"]       = "서주의 뼈아픈 혼란과 배신 속에서 영웅들은 사람을 읽는 법과 의리의 무게를 배웠다.",
  ["zhangfei_end"]          = "험난한 출정을 앞둔 밤, 횃불이 타오르는 진영에서 장비의 긴 밤이 고요하게 저물어 갔다.",
  ["zhaoren_death"]         = "타오르는 역경루 위에서 마지막 순간까지 깃발을 놓지 않은 젊은 전사가 충정을 남겼다.",
  ["zhou_yu_farewell"]      = "장강 위에서 병세가 깊어진 주유가 노숙에게 천하의 계책을 맡기며 쓸쓸히 눈을 감았다.",
  ["zhuge_dan_jiang_wei"]   = "수춘 성벽 아래 사다리가 솟아오르고 공성전이 치열해지며 회남의 전운이 짙어졌다.",
  ["zhuge_liang_fu"]        = "출사표를 올린 제갈량이 충정과 결의를 한 줄 한 줄 새겨 넣으며 북벌의 길에 올랐다.",
  ["zhuge_liang_last"]      = "가을바람이 스치는 오장원 들판, 등불이 꺼지는 가마 위에서 제갈량의 긴 여정이 멈췄다.",
  ["zhugeliang_pear"]       = "궁궐 정원의 복숭아나무 아래 숨은 자객의 칼날이 번뜩이자 조정에 긴장이 감돌았다.",

  -- S78 Batch 2 blurbs (+30 -> 130 total)
  ["astronomer_star_tower"]       = "별이 쏟아지는 밤, 관성대의 두 노학자가 혼천의 너머로 천하의 기운을 읽었다.",
  ["autumn_rice_harvest"]         = "노을빛 계단식 논에서 농부들이 벼 단을 거두어 실으며 풍년의 기쁨을 나누었다.",
  ["bamboo_scroll_scribe"]        = "흔들리는 등불 아래 서기가 먹물을 찍어 죽간 한 줄마다 국정과 외교의 결단을 적었다.",
  ["blacksmith_forge_night"]      = "붉은 화덕 불빛 속에 대장장이들이 창과 갑옷을 두드리며 전선을 든든히 뒷받침했다.",
  ["border_beacon_chain"]         = "굽이진 산맥 능선 위 다섯 망루에 봉화가 연이어 오르며 변방의 경계가 깨어났다.",
  ["canal_grain_barge"]           = "곡식을 가득 실은 바지선들이 호위병의 감시 속에 운하를 따라 전선으로 흘러갔다.",
  ["canal_irrigation_build"]      = "거대한 물레방아와 수문이 새로 놓이면서 메마른 들판에 맑은 물길이 열렸다.",
  ["catapult_battery_hill"]       = "언덕 위에 늘어선 투석기들이 일제히 돌덩이를 쏘아 올리며 성벽을 흔들어 댔다.",
  ["chengdu_academy_hall"]        = "햇살이 스미는 학당에서 젊은 선비들이 죽간을 펼치고 스승의 가르침을 새겼다.",
  ["chengdu_lantern_festival"]    = "전란이 멎은 성도 거리에 수백 개의 등불이 켜지며 백성들의 웃음소리가 울려 퍼졌다.",
  ["coastal_lighthouse_watch"]    = "어두운 절벽 위 횃불이 짙은 안개를 가르고 먼 강물 위의 상선을 안전히 이끌었다.",
  ["envoy_gate_welcome"]          = "높은 아치형 성문이 활짝 열리며 깃발을 앞세운 외교 사신단의 수레를 정중히 맞았다.",
  ["foggy_river_ferry"]           = "이른 아침 물안개 속에서 소박한 나룻배가 사람과 말, 곡식 자루를 싣고 강을 건넜다.",
  ["huatuo_herb_clinic"]          = "약초 향기가 은은한 막사 안에서 의원이 정성껏 탕약을 달여 다친 병사를 돌보았다.",
  ["jiangdong_shipyard_dawn"]     = "동틀 녘 장강 기슭 조선소에서 거대한 누선들이 웅장한 모습을 드러내며 완성되어 갔다.",
  ["jianye_poetry_garden"]        = "매화가 흐드러진 정자에서 선비들이 거문고 소리에 맞춰 시를 읊으며 평온을 즐겼다.",
  ["luoyang_library_restoration"] = "불탔던 서고의 서가마다 옛 기록과 두루마리가 다시 정갈히 채워지며 역사가 이어졌다.",
  ["new_year_drum_dance"]         = "하얀 눈이 내리는 광장에서 붉은 깃발과 북춤이 어우러져 새해의 희망을 밝혔다.",
  ["river_boat_lanterns"]         = "초승달 아래 잔잔한 강물 위로 수백 개의 연등이 흘러가며 떠난 이들을 추모했다.",
  ["shu_cliff_plank_road"]        = "깎아지른 절벽에 매단 좁은 나무 잔도 위로 촉한의 병사들이 묵묵히 행군을 이어 갔다.",
  ["siege_tower_approach"]        = "해자를 건너 성벽으로 다가가는 거대한 공성탑 앞에서 공방전의 긴장이 최고조에 달했다.",
  ["silk_loom_workshop"]          = "햇빛이 비치는 공방에서 장인들이 붉고 금빛 찬란한 촉금 비단을 정성껏 짜 올렸다.",
  ["spring_peach_market"]         = "흩날리는 복숭아꽃잎 아래 작은 찻집과 꽃수레가 이어지며 봄날의 평화가 스며들었다.",
  ["tea_house_truce"]             = "비 내리는 국경 찻집에서 마주 앉은 두 사신이 따뜻한 차 한 잔과 함께 화친을 논의했다.",
  ["village_children_kite"]       = "봄바람 부는 언덕 위에서 아이들이 알록달록한 연을 띄우며 평화로운 들판을 달렸다.",
  ["village_well_gossip"]         = "버드나무 그늘 아래 돌우물가에 모인 마을 사람들이 물동이를 이고 소식을 나누었다.",
  ["winter_hearth_refugees"]      = "눈보라가 부는 밤, 모닥불 곁에서 병사들이 굶주린 백성들에게 따뜻한 죽을 나누었다.",
  ["wooden_ox_supply_train"]      = "험준한 산길을 따라 목우유마 수레 행렬이 끊이지 않고 이어지며 북벌군을 지탱했다.",
  ["yangtze_fleet_review"]        = "붉은 깃발을 단 수군 함대가 장강을 가득 메운 채 위풍당당한 열병식을 펼쳤다.",
  ["ye_bustling_market"]          = "비단 가게와 향신료 바구니, 등불이 어우러진 업성 장터에 상인들의 활기가 넘쳤다.",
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
  local sum_txt = summary or hint_txt
  local info = {
    key = scene_key,
    event_id = ev_id,
    title = (M.TITLES and M.TITLES[scene_key]) or (ev and ev.title) or scene_key,
    hint = hint_txt,
    summary = sum_txt,
    blurb = (M.BLURBS and M.BLURBS[scene_key]) or sum_txt,
  }
  _meta_cache[scene_key] = info
  return info
end

return M
