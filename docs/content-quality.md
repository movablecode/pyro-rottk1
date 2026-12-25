# ROTK-1 Content Quality Audit

## Summary

- Total entries: **4,510**
- Total lines: **10,884**
- Exact duplicate lines (global): **221**
- Curated officers: **129** (zero-coverage gaps: **0**, min: **37**, avg: **57.0**, max: **200**)

| Source | Entries | Lines | Exact Dups | `< 6` chars | `> 120` chars | `< 2` lines |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `data/encounter_lines.lua` | 1,588 | 3,176 | 1 | 0 | 0 | 0 |
| `data/novel_events.lua` | 1,326 | 3,530 | 0 | 0 | 0 | 1 |
| `data/dialogues.lua` | 1,596 | 4,178 | 220 | 0 | 0 | 10 |

## Exact Duplicate Lines (Top 25)

| Count | Sample Locations | Text |
| ---: | --- | --- |
| 4 | `dialogues:dlg_p67_zhugejin_09, dialogues:dlg_p76_zhugejin_11, dialogues:dlg_p83_zhugejin_12` | 칼끝이 맞닿기 전에 말로 풀 수 있다면 그것이 백성을 위한 길입니다. |
| 3 | `dialogues:dlg_p82_panzhang_03, dialogues:dlg_p83_panzhang_04, dialogues:dlg_p84_panzhang_05` | 강변의 밤안개와 험한 수풀이 우리 병사들의 좋은 방패입니다. |
| 3 | `dialogues:dlg_p76_xusheng_11, dialogues:dlg_p83_xusheng_12, dialogues:dlg_p84_xusheng_13` | 강변의 흐름을 읽으면 적은 병력으로도 넓은 강을 지킬 수 있지요. |
| 3 | `dialogues:dlg_p95_liuzhang_05, dialogues:dlg_p99_liuzhang_06, dialogues:dlg_p105_liuzhang_08` | 거친 말과 무거운 세금으로 다그치기보다 원로들의 지혜를 고루 듣겠습니다. |
| 3 | `dialogues:dlg_p76_dingfeng_11, dialogues:dlg_p83_dingfeng_12, dialogues:dlg_p84_dingfeng_13` | 두꺼운 갑옷을 벗을 때 발걸음이 바람보다 훨씬 빨라집니다. |
| 3 | `dialogues:dlg_p76_xusheng_11, dialogues:dlg_p83_xusheng_12, dialogues:dlg_p84_xusheng_13` | 밤사이 목책과 위장 깃발을 손질해 두었습니다. |
| 3 | `dialogues:dlg_p95_liushan_04, dialogues:dlg_p99_liushan_06, dialogues:dlg_p105_liushan_08` | 백성들이 조용히 농사짓고 웃을 수 있는 해가 가장 복된 해지요. |
| 3 | `dialogues:dlg_p77_zhuge_11, dialogues:dlg_p78_zhuge_12, dialogues:dlg_p84_zhuge_14` | 백성의 삶이 편안해야 전선 장병들의 발걸음도 가볍지요. |
| 3 | `dialogues:dlg_p76_zhugejin_11, dialogues:dlg_p83_zhugejin_12, dialogues:dlg_p84_zhugejin_13` | 서로의 체면을 지켜 주는 절충안을 늘 마음속에 준비해 둡니다. |
| 3 | `dialogues:dlg_p77_zhuge_11, dialogues:dlg_p78_zhuge_12, dialogues:dlg_p84_zhuge_14` | 오늘 밤에도 군량과 치안 장부를 고요히 살펴보았습니다. |
| 3 | `dialogues:dlg_p93_liuyan_04, dialogues:dlg_p98_liuyan_06, dialogues:dlg_p105_liuyan_08` | 오늘도 각 관문의 수비병과 비상 양곡 잔량을 직접 살폈습니다. |
| 3 | `dialogues:dlg_p76_feiyi_10, dialogues:dlg_p77_feiyi_11, dialogues:dlg_p78_feiyi_12` | 오늘도 각지 보고서를 차분히 읽고 균형을 맞추었습니다. |
| 3 | `dialogues:dlg_p75_simazhao_11, dialogues:dlg_p83_simazhao_12, dialogues:dlg_p84_simazhao_13` | 오늘도 군량 비축과 민생 보고를 두루 살폈습니다. |
| 3 | `dialogues:dlg_p81_zhangyi_02, dialogues:dlg_p82_zhangyi_03, dialogues:dlg_p84_zhangyi_04` | 오늘도 군량 소모와 방비 기록을 점검했습니다. |
| 3 | `dialogues:dlg_p95_zhangxiu_05, dialogues:dlg_p101_zhangxiu_06, dialogues:dlg_p103_zhangxiu_07` | 오늘도 기병들과 빠른 선회와 돌격 호흡을 단단히 맞추어 두었습니다. |
| 3 | `dialogues:dlg_p82_panzhang_03, dialogues:dlg_p83_panzhang_04, dialogues:dlg_p84_panzhang_05` | 오늘도 매복 지점과 밧줄을 손질하고 돌아왔습니다. |
| 3 | `dialogues:dlg_p95_liushan_04, dialogues:dlg_p99_liushan_06, dialogues:dlg_p105_liushan_08` | 오늘도 승상과 대장군이 올린 내정 보고를 차분히 살폈습니다. |
| 3 | `dialogues:dlg_p81_maliang_03, dialogues:dlg_p83_maliang_04, dialogues:dlg_p84_maliang_05` | 오늘도 외교 서신과 민생 보고를 차분히 살폈습니다. |
| 3 | `dialogues:dlg_p76_zhugejin_11, dialogues:dlg_p83_zhugejin_12, dialogues:dlg_p84_zhugejin_13` | 오늘도 외교 서신의 어조를 세심하게 다듬어 두었습니다. |
| 3 | `dialogues:dlg_p92_hansui_02, dialogues:dlg_p95_hansui_04, dialogues:dlg_p105_hansui_07` | 오늘도 위수 강변의 척후 보고를 들으며 병력 배치를 새로 손보았습니다. |
| 3 | `dialogues:dlg_p75_simashi_10, dialogues:dlg_p83_simashi_11, dialogues:dlg_p84_simashi_12` | 오늘도 인사 장부와 경비 기록을 꼼꼼히 대조했습니다. |
| 3 | `dialogues:dlg_p76_dingfeng_11, dialogues:dlg_p83_dingfeng_12, dialogues:dlg_p84_dingfeng_13` | 오늘도 정예병들과 강변 기습 훈련을 마쳤습니다. |
| 3 | `dialogues:dlg_p92_chengong_08, dialogues:dlg_p97_chengong_10, dialogues:dlg_p105_chengong_11` | 오늘도 주변 고을의 민심 동향과 수비 태세를 꼼꼼히 살폈습니다. |
| 3 | `dialogues:dlg_p77_zhuge_11, dialogues:dlg_p78_zhuge_12, dialogues:dlg_p84_zhuge_14` | 작은 일 하나를 소홀히 하지 않을 때 큰 기틀도 흔들리지 않습니다. |
| 3 | `dialogues:dlg_p76_xusheng_11, dialogues:dlg_p83_xusheng_12, dialogues:dlg_p84_xusheng_13` | 적의 눈을 속이는 일은 돌을 쌓는 것보다 훨씬 가볍고 빠릅니다. |

### Entries with `< 2` Lines in `data/novel_events.lua` (1)
- `nov_ten_ambushes` (1 line)

### Entries with `< 2` Lines in `data/dialogues.lua` (10)
- `dlg_lubu_ambition_01` (1 line)
- `dlg_machao_valor_01` (1 line)
- `dlg_zhangliao_valor_01` (1 line)
- `dlg_dongzhuo_ambition_01` (1 line)
- `dlg_generic_ambition_01` (1 line)
- `dlg_generic_loyalty_01` (1 line)
- `dlg_generic_valor_01` (1 line)
- `dlg_generic_cunning_01` (1 line)
- `dlg_generic_benevolence_01` (1 line)
- `dlg_generic_scheme_01` (1 line)

## Per-Officer Coverage Gaps

- Zero coverage gaps: **0** (all curated officers appear in narrative content).
- Officers with `< 10` appearances: **0**.
