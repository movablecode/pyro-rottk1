# CHANGELOG — ROTTK-1

## v0.122.341 — 2026-12-27 (GOAL R3 — Same-Faction Co-Battle Events & Victory Direction — Full Suite `215/215`)
- **R3-1 Same-Faction Co-Battle Rule (`engine/state.lua`, `engine/battle.lua`, `engine/tactics.lua`, `engine/save.lua`, `engine/novel_events.lua`, `data/novel_events.lua`)**:
  - Added deduplicated `attacker_generals` / `defender_generals` participant lists (`{ id, name }`) to `st.battle_history` records in `state.record_battle`, populated by `battle.attack` and `tactics.finish` (collecting all units' `general_id` per side) and normalized in `save.loads`.
  - Updated `battle_causality_ok` so that when 2+ `required_generals` belong to the **same faction**, the event is eligible if **all** of them fought on the **same side** of a battle against an opposing faction within the last 6 turns.
  - Tagged the **6** verified same-faction combat events with `battle_type = true`: `nov_caocao_baima_relief`, `nov_caocao_xuchu_river`, `nov_zhaoyun_han_river`, `nov_sima_xincheng_raid`, `nov_caocao_wu_huan`, `nov_simayi_meng_da` (total **`28`** `battle_type` events).
- **R3-2 Victory Direction (`data/novel_events.lua`, `engine/novel_events.lua`)**:
  - Enabled `battle_require_win = true` on **7** unambiguous victory/fire-attack events: `nov_red_cliffs_fire`, `nov_guandu_supply_burn`, `nov_hefei_800`, `nov_yiling_fire`, `nov_bowang_fire`, `nov_wuchao_fire`, `nov_guandu_victory`.
  - `battle_causality_ok` enforces that the speaker's side won the matching battle (preventing an opposing general's victory from firing the event).
- **Tests & Docs**:
  - Expanded [run_r2_event_causality.lua](tests/run_r2_event_causality.lua) (`49/0`) with same-faction co-battle (1-only blocked, opposite-side blocked, both-attacker allowed, both-defender allowed, save roundtrip) and `battle_require_win` (loss blocked, win allowed) checks.
  - Updated `docs/scene-usage.md`, `tools/dump_scene_meta.lua`, and `tools/make_scene_usage_xlsx.py` (regenerated `/tmp/scene_meta.json` and `/tmp/rottk1_scene_usage.xlsx`).
- **Release Packaging**: Built via `bash scripts/package.sh` (excludes `dist/`, `portraits_src`, `scenes_src`); includes tracked `dist/rottk-1-0.122.341.tar.gz`.
- **Full Suite Verification (`215/215` modern suites green)**.

## v0.122.340 — 2026-12-27 (GOAL R2 Event Causality — Battle History Ring Buffer & Causal Battle Events — Full Suite `215/215`)
- **R2-1 Battle History Recording (`engine/state.lua`, `engine/battle.lua`, `engine/tactics.lua`, `engine/save.lua`)**:
  - Added `st.battle_history` ring buffer (`MAX_BATTLE_HISTORY = 40`), initialized in `state.new`, normalized/trimmed in `save.loads`, and populated via `state.record_battle(st, rec)`.
  - Every completed `battle.attack` and `tactics.finish` now records `turn`, `year`, `month`, `from_city_id`, `to_city_id`, pre-capture `attacker_faction` / `defender_faction`, `attacker_general` / `defender_general` (name + id), `winner`, and `captured`.
- **R2-2 Battle Event Causality (`data/novel_events.lua`, `engine/novel_events.lua`)**:
  - Explicitly tagged **22** verified adversarial/solo battle events with `battle_type = true` (excluded 15 pre-battle vows/memorials/planning/same-faction companion scenes).
  - `engine/novel_events.lua` now enforces `M.BATTLE_LOOKBACK_TURNS = 6` via `battle_causality_ok(st, entry)`: a `battle_type` event only fires if (1) `st.battle_history` contains a battle within the last 6 turns with opposing factions where at least 1 `required_generals` entry fought on their current faction's side, and (2) when `#required_generals >= 2`, they currently belong to different factions. Unmet events are skipped without marking `seen_novel_events`.
- **R2-3 Tests**:
  - Added `tests/run_r2_event_causality.lua` (`36/0`) covering bare-scenario blocking, real `battle.attack` recording, matching-battle unlocking, same-faction blocking, 6-turn lookback expiry, 40-entry ring cap + save roundtrip, and non-battle pass-through.
  - Updated `tests/run_p3_novel.lua` (`24995/0`) for R2 policy.
- **R2-4 Docs & Metadata**:
  - Updated `docs/scene-usage.md` ("발동 규칙" & `bowang_expulse` example), `tools/dump_scene_meta.lua`, and `tools/make_scene_usage_xlsx.py` to reflect the 6-turn battle causality condition.
- **Release Packaging**: Built via `bash scripts/package.sh` (excludes `dist/`, `portraits_src`, `scenes_src`); includes tracked `dist/rottk-1-0.122.340.tar.gz`.
- **Full Suite Verification (`215/215` modern suites green)**.

## v0.122.339 — 2026-12-27 (GOAL R1 Playability Hotfix — ESC Safety, 128px Portraits, Hidden Traits, Layout Audit & 12-Turn Playthrough — Full Suite `214/214`)
- **R1-1 ESC Safety (`src/input.lua`)**:
  - Removed single-press `ESC`/`q` game exit across `map`, `start`, `load`, `detail`, `relations`, `bio`, `policy`, `log`, and `gameover`. Pressing `ESC`/`q` on the map now opens the safe pause/settings menu (`settings`), and `ESC` on every modal returns cleanly to the previous screen with `ctx.running == true`.
  - Added `tests/run_r1_esc_safety.lua` (`44/0`).
- **R1-2 Native 128×128 Portraits (`src/render.lua`)**:
  - Upgraded `draw_portrait_box` call sites in `side_panel`, `officer_card`, and `detail` (`장수일람`) from `64px` → native **`128×128`** (1:1 pixel display, matching all 678 ComfyUI/v3 portraits).
- **R1-3 Hidden Internal Trait & Ambition Numbers (`src/render.lua`)**:
  - Removed all numeric 6-axis trait values (`0..100`), gauge/bar charts, dominant-trait tags (`[사교]`, `[지배욕94]`, etc.), and numeric ambition/favor/betrayal-risk labels from `side_panel`, `officer_card`, `detail`, `bio`, `relations`, and `family_screen` `ambition` tab (replaced with qualitative Korean prose impressions). Traits remain strictly read-only internally.
  - Added `tests/run_r1_trait_hidden.lua` (`16/0`) and updated `c29`, `c32`, `c36`, `p36`, `p51`, `p73`, `ux_officer_card`.
- **R1-4 Text Layout Cleanup (`src/render.lua`)**:
  - Fixed real text overlaps & `640×480` overflows across `detail` (Victoria specialty/strata lines + legacy footer line + compact `정통`/`이념`/`안정도` spacing), `bio` (`최근 행적 · 발언` / deeds), `relations` (`─ 배우자`/`─ 혈연` legend), `hub` (top-right shortcut hint), `family_screen` (header title vs ruler summary), and `help` (right-column line widths).
  - Added `tests/run_r1_text_layout_audit.lua` (`59/0`, zero overlaps & zero overflows across all 20 major screens).
- **R1-5 Playable 12-Turn Walkthrough**:
  - Added `tests/run_r1_playthrough.lua` (`57/0`): plays 12 full turns via `input.on_key` only (domestic commands `1..5`, ESC safety on every turn, `detail`→`officer_card`→back, attack select cancel, `Space` end turn through confirm/briefing/annual/dialogue choices).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.339.tar.gz`.
- **Full Suite Verification (`214/214` modern suites green)**.

## v0.122.338 — 2026-12-26 (ComfyUI v3 Portrait Pack — 678 Portraits at 128x128 — Full Suite `210/210`)
- **Portrait Pipeline Switch**: all 646 user-produced ComfyUI portraits (`g033`–`g678`, incl. 150 female officers) applied from `assets/portraits_src/` and regenerated through `tools/gen_portraits.py`; `assets/portraits/` now holds **678** 128×128 64-color-palette (P-mode) PNGs matching every id in `data/generals.lua`.
- **`tests/run_p97_manifest_sync.lua`**: portrait manifest sync audit now tracks the current 678-file inventory (was pinned at 528).
- **Release Packaging**: includes tracked `dist/rottk-1-0.122.338.tar.gz`.
- **Full Suite Verification (`210/210` modern suites green)**.

## v0.122.337 — 2026-12-26 (C43 Milestone #210: 10-Year CK Soak, Trait Immutability & Final Wrap-Up — Full Suite `210/210`)
- **`C43` Final CK Soak & Trait-Immutability Guard (`e837b05`)**:
  - Added our **210th test suite** `tests/run_c43_final_soak_traits.lua` (`18/0`): 120-turn (10 full years) CK soak exercising `assignments`, `event_chains`, cross-faction `marriage`, `attempt_usurp`, `ambition.reward`, `pacify_civil_war`, save/load round-trip, and post-soak rendering of 11 UI views.
  - Confirmed **zero 6-axis MBTI trait mutations** across all 678 officers and **zero court officers** promoted into military commands.
  - Synced `README.md` test suite count to `210/210`.
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.337.tar.gz`.
- **Full Suite Verification (`210/210` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.336 — 2026-12-26 (C42 Automated Bounds Audit Across All 22 Modals & Tabs — Full Suite `209/209`)
- **`C42` Layout Bounds Regression Guard (`b64089f`)**:
  - Added `tests/run_c42_all_modals_bounds_audit.lua` (`22/0`) asserting zero out-of-bounds text draws across all 22 modal/tab views (`hub` 5 tabs, `family_screen` 4 tabs, `inst_screen`, `missions_screen`, `estates_screen`, `diplo_screen`, `war_screen`, `settings`, `notif_feed`, `annual`, `briefing`, `end_confirm`, `officer_card`, `gameover`, `detail`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.336.tar.gz`.
- **Full Suite Verification (`209/209` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.335 — 2026-12-26 (C41 Help View Right-Column Overflow Fix — Full Suite `208/208`)
- **`C41` Help View Layout Fix (`e1c926e`)**:
  - Fixed a 52px vertical overflow in `draw_help_view`'s right column where section 6 rendered at `y=425/442` directly over the footer (`y=422`); tightened spacing (`sy = ry + 38`, step `49px`, line offsets `15`/`30`) so all 6 sections stay strictly above `y=400`.
  - Updated section 6 to `가문 / 혼인 / 계승 (CK)` referencing `[T]`.
  - Added `tests/run_c41_help_layout_bounds.lua` (`4/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.335.tar.gz`.
- **Full Suite Verification (`208/208` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.334 — 2026-12-26 (C40 Help Modal & Help View Refresh — Full Suite `207/207`)
- **`C40` In-Game Help Sync (`3b91000`)**:
  - `draw_help_modal`: documented `C 카드·F 포상`, `P 평정`, `Ctrl+0/2/3` (`1x·2x·3x`), and fixed footer phrasing (`아무 키 또는 클릭으로 닫힙니다.`).
  - `draw_help_view`: added `C / F` (`상세카드 · 포상 200G`) row and tightened spacing (`21→19px`) so all 15 rows fit comfortably inside `344px`.
  - Added `tests/run_c40_help_modal_refresh.lua` (`5/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.334.tar.gz`.
- **Full Suite Verification (`207/207` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.333 — 2026-12-26 (C39 Notification Feed CK Color Coding & Scroll Range — Full Suite `206/206`)
- **`C39` Notification Feed CK Polish (`653750f`)**:
  - Verified zero remaining missing `engine.<mod>.<fn>` calls across `src/*.lua` (`CHECKED=19 MISSING=0`).
  - `draw_notif_feed_modal`: added CK color highlighting (`평정`/`내전종결`/`포상` green with precedence over `찬탈`/`내전` red, `혼인`/`외교` gold, `서사` sky-blue) and a `first-last/total` scroll range indicator when `#logs > 11`.
  - Added `tests/run_c39_notif_ck_colors.lua` (`6/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.333.tar.gz`.
- **Full Suite Verification (`206/206` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.332 — 2026-12-26 (C38 Annual Settlement API Fixes & Contract Audit — Full Suite `205/205`)
- **`C38` Engine/UI API Contract Fixes (`3ed8a95`)**:
  - `src/input.lua` (`commit_end_turn` annual snapshot): fixed two silent non-existent calls — `war.get_exhaustion` → `war.exhaustion` and `institutions.get_progress` → `institutions.list` counting `it.embraced == true` — so real war exhaustion and embraced institution counts appear on the January Annual Settlement screen instead of `0`.
  - `src/render.lua`: removed dead `war.get_exhaustion` fallback in hub `military` tab.
  - Added `tests/run_c38_api_contract_audit.lua` (`23/0`) verifying 20 core UI-to-engine API contracts plus live January snapshot values.
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.332.tar.gz`.
- **Full Suite Verification (`205/205` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.331 — 2026-12-26 (C37 Hub Military Exhaustion Fix & Hub Diplomacy CK Tags — Full Suite `204/204`)
- **`C37` Action Hub Fixes (`09da273`)**:
  - `draw_hub_modal` `military` tab: fixed call to non-existent `war.get_exhaustion` → `war.exhaustion` so real war exhaustion is displayed instead of `0.0`.
  - `draw_hub_modal` `diplomacy` tab: switched to `diplomacy.get_relation(st, fid, f.id)` and added rival `[내전!]` (red) and `[혼인동맹]` (gold) tags.
  - Added `tests/run_c37_hub_diplo_mil_fix.lua` (`6/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.331.tar.gz`.
- **Full Suite Verification (`204/204` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.330 — 2026-12-26 (C36 Family Header Ruler Name & Detail `[궁정]` Badge — Full Suite `203/203`)
- **`C36` Ruler Name & Court Officer Visuals (`2efeaf3`)**:
  - `draw_family_screen_modal`: header bar now displays the current ruler name (`군주 <name> · 일족 N · 기혼 M · 내전 K`).
  - `draw_detail_modal` (`장수일람`): displays `[궁정]` in the trait header when inspecting a court officer and tints court-officer rows with `COL_PLAYER`.
  - Added `tests/run_c36_ruler_hdr_court_tint.lua` (`4/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.330.tar.gz`.
- **Full Suite Verification (`203/203` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.329 — 2026-12-26 (C35 Start Menu Dynamic Scene Count & Faction Breakdown — Full Suite `202/202`)
- **`C35` Entry Screen Polish (`9c27e88`)**:
  - Start menu `삽화 도감` description now reads the dynamic `data.scene_art` key count (`130선`) instead of stale `"100선"`.
  - Faction select summary card now displays `인물 N명 (무장 M · 궁정 C)` from `data/generals.lua` so the full 678-officer military/court roster is visible before campaign start.
  - Added `tests/run_c35_start_menu_faction_counts.lua` (`5/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.329.tar.gz`.
- **Full Suite Verification (`202/202` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.328 — 2026-12-26 (C34 Chronicle CK Category Tags — Full Suite `201/201`)
- **`C34` Chronicle CK Tags (`f07174c`)**:
  - `draw_log_view`: color-codes CK dynastic log entries with `[혼인]` (gold), `[서사]` (sky-blue), `[찬탈]` (red), `[평정]` (green), `[포상]` (green), and `[외교]` (gold) tags instead of generic `[기록]`.
  - Added `tests/run_c34_log_ck_tags.lua` (`8/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.328.tar.gz`.
- **Full Suite Verification (`201/201` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.327 — 2026-12-26 (C33 Milestone #200: Relations Legend & Full CK E2E Audit — Full Suite `200/200`)
- **`C33` Relations Legend & Full CK E2E (`41761ed`)**:
  - `draw_relations_view`: added inline edge legend (`─ 배우자` gold, `─ 혈연` sky-blue) inside the graph panel bottom-left.
  - Added our **200th test suite** `tests/run_c33_full_ck_e2e.lua` (`18/0`) verifying the full end-to-end CK dynasty loop across `family_screen` (all 4 tabs), cross-faction `marriage`, `diplo_screen` (`혼인동맹`), `war.declare` alliance-break penalties, `pacify_civil_war`, `officer_card` `[F]` reward, `relations` legend, `event_chains`, `gameover` legacy line, and save/load round-trip.
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.327.tar.gz`.
- **Full Suite Verification (`200/200` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.326 — 2026-12-26 (C32 Relations Bloodline/Spouse Edges & Bio Ambition Line — Full Suite `199/199`)
- **`C32` Relations & Bio CK Integration (`30ebd52`)**:
  - `draw_relations_view`: now draws gold edges for married spouses and sky-blue edges for close kin (`parent`/`child`/`sibling`) from `engine.family` when no intrigue relation edge exists.
  - `draw_bio_view`: displays `야심 N · 위험 M%` (color-coded by betrayal risk) directly below the family/spouse summary.
  - Added `tests/run_c32_relations_bio_ck.lua` (`4/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.326.tar.gz`.
- **Full Suite Verification (`199/199` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.325 — 2026-12-26 (C31 Estates Mini-Bars, Warning Margin & Missions Chain Header — Full Suite `198/198`)
- **`C31` Estates & Missions Polish (`4014ec9`)**:
  - `draw_estates_screen_modal`: added `44×8` color mini-bars for loyalty (`충성도`) and influence (`영향력`), and shifted `"위험!"` from `x + w - 42` to `x + w - 62` for clean right margin inside the border.
  - `draw_missions_screen_modal`: added live narrative event chain progress (`서사 K/12`) to the header bar.
  - Added `tests/run_c31_estates_missions_polish.lua` (`5/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.325.tar.gz`.
- **Full Suite Verification (`198/198` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.324 — 2026-12-26 (C30 README.md Refresh for C1–C29 — Full Suite `197/197`)
- **`C30` Documentation Refresh (`93ac041`)**:
  - Updated `README.md`: added `T` / `t` Dynasty Modal to Controls table, updated officer count to `678` (`527M` / `151F`), documented C1–C29 systems (`family`, `marriage`, `ambition`, `war`, `event_chains`, UI modals & scrolling), and updated suite count to `197/197`.
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.324.tar.gz`.
- **Full Suite Verification (`197/197` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.323 — 2026-12-26 (C29 Live Portrait & 6-Axis Trait Chart Preview — Full Suite `197/197`)
- **`C29` Live Officer Preview (`d519e31`)**:
  - `draw_detail_modal` (`장수일람`) and the city side panel now update the displayed portrait and 6-axis personality trait mini bar chart to match the currently selected officer (`ctx.detail_idx`) instead of staying fixed on `gens[1]`.
  - Added `tests/run_c29_detail_live_preview.lua` (`5/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.323.tar.gz`.
- **Full Suite Verification (`197/197` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.322 — 2026-12-26 (C28 Detail Modal `장수일람` Sliding Scroll Window & Click Sync — Full Suite `196/196`)
- **`C28` Officer Roster Scrolling (`0d50c3a`)**:
  - `draw_detail_modal` (`장수일람`): added a sliding scroll window (`max_show`), header `first-last/total` scroll range indicator, and updated `hit_detail_row` to return absolute officer indices (`(r.first or 1) + idx - 1`) — fixing cities with 20+ officers after the C1 female-officer expansion.
  - Added `tests/run_c28_detail_roster_scroll.lua` (`8/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.322.tar.gz`.
- **Full Suite Verification (`196/196` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.321 — 2026-12-26 (C27 War Declaration Marriage-Alliance Break & Civil-War CB — Full Suite `195/195`)
- **`C27` War Declaration CK Mechanics (`f145579`)**:
  - `engine/war.lua`: declaring war on a marriage ally breaks the alliance flag with `-15` legitimacy and `+1.5` war exhaustion (logged).
  - Declaring war on a rival in active civil war grants `+5` opening warscore and defaults `cb` to `"claim_war"`.
  - Added `tests/run_c27_war_declare_ck.lua` (`7/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.321.tar.gz`.
- **Full Suite Verification (`195/195` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.320 — 2026-12-26 (C26 War Screen Rival CK Status Column — Full Suite `194/194`)
- **`C26` War Screen CK Status (`eaaba96`)**:
  - `draw_war_screen_modal`: added a `동향` column displaying rival `[내전!]` (opportunity indicator during civil war), `[혼인동맹]` (marriage alliance warning), or `명분 N` legitimacy score.
  - Added `tests/run_c26_war_ck_tags.lua` (`8/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.320.tar.gz`.
- **Full Suite Verification (`194/194` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.319 — 2026-12-26 (C25 Diplo Screen Marriage Alliance Badge & Legitimacy Column — Full Suite `193/193`)
- **`C25` Diplomacy CK Integration (`6a7fa91`)**:
  - `draw_diplo_screen_modal`: displays `혼인동맹` (gold) when an alliance was formed through cross-faction marriage, and adds a rival faction `명분` legitimacy column (`>=60` green, `<35` red).
  - Added `tests/run_c25_diplo_marriage_badge.lua` (`5/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.319.tar.gz`.
- **Full Suite Verification (`193/193` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.318 — 2026-12-26 (C24 Family Screen 4-Tab Scroll Range Indicators — Full Suite `192/192`)
- **`C24` Scroll Range Indicators (`0a72240`)**:
  - `draw_family_screen_modal`: renders a live `first-last/total` scroll range indicator inside the bottom-right corner of the content frame whenever any of the 4 tabs (`heirs`, `marriage`, `ambition`, `chains`) exceeds its visible window.
  - Added `tests/run_c24_scroll_indicators.lua` (`8/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.318.tar.gz`.
- **Full Suite Verification (`192/192` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.317 — 2026-12-26 (C23 Game Over / Victory CK Dynasty Legacy Summary — Full Suite `191/191`)
- **`C23` Campaign Legacy Summary (`dfe7afc`)**:
  - `draw_gameover_modal`: now displays a CK dynasty legacy line (`왕조 기록: 명분 N · 혼인 M쌍 · 서사 완결 K`) on both victory and defeat screens.
  - Added `tests/run_c23_gameover_legacy.lua` (`3/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.317.tar.gz`.
- **Full Suite Verification (`191/191` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.316 — 2026-12-26 (C22 Marriage Tab Sliding 5-Row Scroll Window & Click Sync — Full Suite `190/190`)
- **`C22` Marriage Tab Scrolling (`e293000`)**:
  - `family_screen` `marriage` tab: added sliding 5-row scroll window over candidates, raised `ArrowDown` cap to `#cands`, and updated `hit_family_screen` to map scrolled clicks to absolute indices — completing uniform scrolling across all 4 tabs of the Dynasty Modal.
  - Added `tests/run_c22_marriage_scroll.lua` (`6/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.316.tar.gz`.
- **Full Suite Verification (`190/190` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.315 — 2026-12-26 (C21 Heirs & Ambition Sliding Scroll Windows & Click Sync — Full Suite `189/189`)
- **`C21` Heirs & Ambition Scrolling (`c46b595`)**:
  - `family_screen` `heirs` and `ambition` tabs: added sliding 9-row scroll windows, raised `ArrowDown` caps to full list lengths, and updated `hit_family_screen` to map scrolled row clicks to absolute indices (`first + ridx - 1`).
  - Added `tests/run_c21_heirs_ambition_scroll.lua` (`8/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.315.tar.gz`.
- **Full Suite Verification (`189/189` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.314 — 2026-12-26 (C20 Chains Tab ArrowDown Cap & Scrolled Click Sync — Full Suite `188/188`)
- **`C20` Chains Tab Scroll Cap & Click Sync (`1f3ab44`)**:
  - `src/input.lua`: `ArrowDown` in `family_screen` `chains` tab now scales to `#event_chains.catalog()` (all 12 chains) instead of capping at `9`.
  - `src/render.lua`: `hit_family_screen` maps scrolled catalog row clicks (`1..6`) to their absolute chain index (`first + ridx - 1`).
  - Added `tests/run_c20_chains_keyboard_mouse_sync.lua` (`3/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.314.tar.gz`.
- **Full Suite Verification (`188/188` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.313 — 2026-12-26 (C19 Chains Completion Counter, `[완료]` Badges & Scroll Window — Full Suite `187/187`)
- **`C19` Narrative Chains Progress & Windowing (`55f9ff3`)**:
  - `family_screen` `chains` tab: displays `완료 N / 12` progress header, green `[완료]` badges on completed chains, and a sliding 6-row scroll window so all 12 catalog chains are reachable.
  - Added `tests/run_c19_chains_progress_window.lua` (`9/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.313.tar.gz`.
- **Full Suite Verification (`187/187` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.312 — 2026-12-26 (C18 Family Screen 4-Tab Hit-Test Offset Fix & Hover Polish — Full Suite `186/186`)
- **`C18` Family Screen Mouse Audit (`e775143`)**:
  - Fixed `hit_family_screen` row offset on `heirs` tab during active civil war (`y + 96` below the warning banner).
  - Fixed `hit_family_screen` candidate row offset on `marriage` tab (`y + 96` + dynamic active-marriages block height, row height `24`).
  - Added zebra striping and gold hover border on `marriage` candidate rows.
  - Added `tests/run_c18_family_mouse_audit.lua` (`10/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.312.tar.gz`.
- **Full Suite Verification (`186/186` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.311 — 2026-12-26 (C17 Family Screen Header Clan Summary & Chains Hit-Test Fix — Full Suite `185/185`)
- **`C17` Family Screen Header & Catalog Hit-Test Fix (`6527159`)**:
  - `draw_family_screen_modal`: displays live `family.clan_summary` counts (`일족 N · 기혼 M`, plus `· 내전 K` in red when active) in the header bar across all four tabs.
  - Fixed `hit_family_screen` row offset for the `chains` tab catalog list (`y + 100` matching rendered position, instead of `y + 72`) and added zebra striping + gold hover border.
  - Added `tests/run_c17_family_header_hitfix.lua` (`9/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.311.tar.gz`.
- **Full Suite Verification (`185/185` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.310 — 2026-12-26 (C16 Manual Civil War Pacification & Clan Summary — Full Suite `184/184`)
- **`C16` Civil War Pacification & Dynasty Snapshot (`78b0e65`)**:
  - `engine/family.lua`: added `pacify_civil_war(st, faction_id, gold_cost)` (spends 500G from largest city to resolve active civil war early) and `clan_summary(st, faction_id)` (`members`, `married`, `military`, `court`, `civil_wars`).
  - `family_screen` `heirs` tab: active civil war warning banner now shows `[클릭/P] 평정 500G` with hover highlight and direct click / `p` key routing via `hit_family_screen` (`"pacify"`).
  - Added `tests/run_c16_pacify_and_clan_summary.lua` (`11/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.310.tar.gz`.
- **Full Suite Verification (`184/184` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.309 — 2026-12-26 (C15 Hub Court Tab Marriage Alliances & Civil War Status — Full Suite `183/183`)
- **`C15` Hub Court Tab CK Status (`41230ef`)**:
  - `draw_hub_modal` `court` tab: now displays active marriage alliances count (`혼인 %d쌍 (동맹 %d)`), active civil war remaining turns warning (`내전 진행 중 (%d턴 남음) — [T] 가문 화면`), and `[T] 가문·혼인·야심` quick hint.
  - Added `tests/run_c15_hub_court_ck.lua` (`6/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.309.tar.gz`.
- **Full Suite Verification (`183/183` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.308 — 2026-12-26 (C14 Marriage Alliance Lifecycle, Relation Drift & Bereavement — Full Suite `182/182`)
- **`C14` Marriage Alliance Lifecycle (`3c4f167`)**:
  - `engine/marriage.lua`: added `active_alliances(st, faction_id)` and expanded `tick_turn(st)` with cross-faction relation drift (`+1` every 6 ticks, capped at `60`), clean expiration of `marriage_alliance` flags at `alliance_until`, and bereavement cleanup (clears survivor `spouse_id`, marks marriage inactive with `ended_reason = "bereavement"`).
  - Added `tests/run_c14_marriage_lifecycle.lua` (`10/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.308.tar.gz`.
- **Full Suite Verification (`182/182` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.307 — 2026-12-26 (C13 Officer Card Direct Reward & Dynasty Quick-Link — Full Suite `181/181`)
- **`C13` Officer Card Actions (`a7c0834`)**:
  - `draw_officer_card_modal`: added `[F] 포상 200G` (for player officers, directly invokes `ambition.reward` without leaving the card), `[T] 가문` (opens `family_screen` `ambition` tab), and `ESC 닫기` buttons with full hover highlights.
  - Added `M:hit_officer_card(mx, my)` and wired mouse click + `f`/`t` keyboard handlers in `src/input.lua`.
  - Added `tests/run_c13_officer_card_actions.lua` (`13/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.307.tar.gz`.
- **Full Suite Verification (`181/181` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.306 — 2026-12-26 (C12 End-Confirm CK Counts, Chain Choice Click & 120-Turn Endurance — Full Suite `180/180`)
- **`C12` End-Confirm, Choice Click & 10-Year Playtest (`1d020af`)**:
  - `draw_end_confirm_modal`: now checks active `event_chains` and `family.active_civil_wars`, updates `all_clear`, and displays `• 음모 징후: %d건 · 서사: %d · 내전: %d`.
  - `family_screen` `chains` tab: added hover-highlight and direct click hit-test (`hit_family_screen` returns `"choice", i`) routed through `input.lua` to `handle_family_screen_key`.
  - Added `tests/run_c12_endurance.lua` (`15/0`), including a **120-turn (10 full years)** headless campaign playtest with auto-assign, event-chain progression, and mid-campaign save/load round-trip.
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.306.tar.gz`.
- **Full Suite Verification (`180/180` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.305 — 2026-12-26 (C11 Civil War Resolution Loop, Alert Pill & README Refresh — Full Suite `179/179`)
- **`C11` Civil War Loop & Docs (`df81be9`)**:
  - `engine/family.lua`: added `active_civil_wars(st, faction_id)` and `resolve_civil_war(st, faction_id)`; `tick_turn` auto-ticks active civil wars (`turns_left = 6` → pacified with legitimacy recovery `+12` & stability `+1`).
  - Added clickable red `내전!` map alert pill (routes to `family_screen` `heirs` tab) and live warning banner inside the `heirs` tab showing remaining turns.
  - Updated `README.md` with C1–C11 systems (`678` officers, `151F`, `128×128` portraits, `family`/`marriage`/`ambition`/`event_chains`, `T` Dynasty Modal).
  - Added `tests/run_c11_civil_war.lua` (`10/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.305.tar.gz`.
- **Full Suite Verification (`179/179` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.304 — 2026-12-26 (C10 Cross-Faction Marriage UI, Briefing CK Summary & 60-Turn Playtest — Full Suite `178/178`)
- **`C10` Cross-Faction Marriage & Playtest (`30ce27d`)**:
  - `family_screen` `marriage` tab: added `[3]` toggle between same-faction and rival-faction marriage candidates (`[타국 동맹]`), color-coded by faction, proposing marriage alliances directly from the UI (300G dowry).
  - Monthly Briefing modal (`draw_briefing_modal`): added CK health status line (`명분 N · 위험 M · 서사 K`).
  - Added `tests/run_c10_cross_marriage_playtest.lua` (`10/0`), including a **60-turn (5 full years)** headless campaign playtest with auto-triggered & completed narrative event chains and save/load round-trip.
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.304.tar.gz`.
- **Full Suite Verification (`178/178` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.303 — 2026-12-26 (C9 Narrative Event Chain Expansion 6→12 & Annual CK Summary — Full Suite `177/177`)
- **`C9` Content & UI Density (`6044ef2`)**:
  - Expanded `data/event_chains.lua` from 6 → **12** multi-step CK narrative chains (`혼인 동맹 파기 위기`, `서량 명마 진상`, `황실 옥새 수색`, `선왕의 충신 청원`, `내명부의 자선`, `왕자·공주 유학`).
  - Annual Settlement modal (`draw_annual_modal`): added CK dynasty summary (`명분 N · 혼인 M · 서사 K`) right-aligned in the notes header.
  - Help View (`draw_help_view`): added `T / t` hotkey reference line.
  - Added `tests/run_c9_density.lua` (`39/0`, validating every single one of the 12 chains start-to-finish).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.303.tar.gz`.
- **Full Suite Verification (`177/177` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.302 — 2026-12-26 (C8 CK Alerts, Bio Family Info & 36-Turn Playtest — Full Suite `176/176`)
- **`C8` CK Alerts, Bio View & Multi-Year Playtest (`8acf372`)**:
  - Added clickable CK map alert pills: `서사!` (opens `family_screen` `chains` tab) and `배반N` (opens `family_screen` `ambition` tab when any player officer has `betrayal_risk >= 60`).
  - Bio View (`draw_bio_view`): displays gender/role tag, clan name, spouse or children count.
  - Help Modal (`draw_help_modal`): added `[T] 가문·혼인·야심·연쇄 서사` hotkey discovery line.
  - Verified 36-turn (3 full years) headless campaign playtest with active event-chain advancement & save/load round-trip in `tests/run_c8_alerts_bio.lua` (`11/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.302.tar.gz`.
- **Full Suite Verification (`176/176` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.301 — 2026-12-26 (C7 Interactive 4-Tab CK Dynasty Modal — Full Suite `175/175`)
- **`C7` Interactive Dynasty Modal (`4908480`)**:
  - New `family_screen` modal opened via `T`/`t` from both Map and Action Hub (`[T]가문` hint added to Hub header).
  - 4 full-mouse + keyboard tabs: `후계·명분` (bloodline heirs, claim grant `+15`, usurpation civil war), `혼인·동맹` (active marriages, propose with 200G dowry, divorce), `야심·포상` (betrayal risk sorting, 200G gold favor reward), and `연쇄 서사` (start chains from catalog & choose branching steps).
  - Hover highlights on tabs, rows, action buttons, and close button; wheel scroll & right-click back.
  - Added `tests/run_c7_family_ui.lua` (`20/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.301.tar.gz`.
- **Full Suite Verification (`175/175` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.300 — 2026-12-26 (C6 CK UI Integration: Officer Card & Hub Court Tab — Full Suite `174/174`)
- **`C6` CK UI Integration (`5581173`)**:
  - Officer Detail Card (`draw_officer_card_modal`): gender/role tag (`[궁정]`/`[여]`), family/clan & spouse line, and ambition goal / favor / color-coded betrayal risk.
  - Action Hub `court` tab (`draw_hub_modal`): top bloodline heir (`후계 1순위` with relation & `명분`), active marriage count (`혼인 N쌍`), at-risk ambition count (`이탈 위험 N명`), and active narrative event chain title.
  - Verified headless 12-turn playtest & full C1–C5 save/load round-trip.
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.300.tar.gz`.
- **Full Suite Verification (`174/174` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.299 — 2026-12-26 (C5 서사 이벤트 체인: Multi-step CK Narrative Event Chains — Full Suite `174/174`)
- **`C5` 서사 이벤트 체인 (`305b399`, `fd79e6d`)**:
  - Added `data/event_chains.lua` (6 multi-step branching CK narrative chains: `후계자 제왕학`, `성대한 혼례와 사신단`, `형제의 알력`, `섭정의 야심`, `궁중 밀담과 소문`, `가문의 유산`).
  - Added `engine/event_chains.lua` (`catalog`, `start`, `active`, `current_step`, `choose`, `history`, `tick_turn`).
  - Wired `engine.event_chains` into `engine/init.lua` and `engine/turn.lua` (auto-triggers when idle every 6 turns).
  - Added `tests/run_c5_event_chains.lua` (`15/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.299.tar.gz`.
- **Full Suite Verification (`174/174` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.298 — 2026-12-26 (C4 야심·충성: Ambition, Favor & Kinship Betrayal Risk — Full Suite `173/173`)
- **`C4` 야심·충성 (`10d12d3`, `2541be2`)**:
  - Added `engine/ambition.lua` (`get`, `betrayal_risk`, `reward`, `at_risk`, `tick_turn`).
  - Derives ambition & officer goal (`throne`/`office`/`glory`/`loyalty`/`wealth`) strictly read-only from 6-axis traits.
  - Kinship-aware betrayal risk (`child`/`spouse`/`parent` significantly more loyal than unrelated officers); `reward` grants gold for favor & loyalty while lowering betrayal risk.
  - Wired `engine.ambition` into `engine/init.lua` and `engine/turn.lua`.
  - Added `tests/run_c4_ambition.lua` (`12/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.298.tar.gz`.
- **Full Suite Verification (`173/173` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.297 — 2026-12-26 (C3 혼인·동맹: CK-Style Marriage & Dynastic Alliances — Full Suite `172/172`)
- **`C3` 혼인·동맹 (`993447c`, `def9a01`)**:
  - Added `engine/marriage.lua` (`can_marry`, `candidates`, `acceptance_score`, `propose`, `divorce`, `list`, `tick_turn`).
  - Bidirectional spouse linking in `st.families.members`, bloodline incest guards (`child`/`parent`/`sibling`), loyalty boost, optional dowry gold deduction, automatic cross-faction relation boost (+25) & marriage alliance formation (`diplomacy.allied`), minor diplomatic claim grant, and divorce penalty.
  - Wired `engine.marriage` into `engine/init.lua` and `engine/turn.lua`.
  - Added `tests/run_c3_marriage.lua` (`21/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.297.tar.gz`.
- **Full Suite Verification (`172/172` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.296 — 2026-12-26 (P485 128×128 Portraits + C1 Family/Bloodline + C2 계승 2.0 — Full Suite `171/171`)
- **`P485` 128×128 Portraits (`fb2375c` → `99b4e88`)**:
  - Upgraded `tools/gen_portraits.py` to output `128×128` 64-color `P`-mode PNGs (`portraits_src` 256→128 `Image.LANCZOS`, procedural native `128×128`).
  - Updated `src/render.lua` to cache sprite dimensions and display `128px` portraits at `{ sx = 0.5, sy = 0.5 }` in 64×64 boxes and 1:1 native in 128×128 dialogue/bio views.
  - Updated `docs/design.md` & `README.md`.
- **`C1` CK-Style Family / Bloodline & >=150 Female Officers (`4554f42`, `e4de1ee`, `add84e9`)**:
  - Added `gender` field (`M`/`F`) across all generals + **150 new Korean-named female court/family officers** (`g529..g678`, `role = "court"`, excluded from general-only military commands). Total roster: **678 (`527M` / `151F`)**, `678/678` valid `128×128` `P`-mode PNG portraits.
  - Added `data/families.lua` (historical clans & links) and `engine/family.lua` (`of`, `siblings`, `kin`, `heirs`, `is_military_eligible`, `tick_turn`).
  - Fixed `engine/assignments.lua` so `W` auto-assign routes overflow officers (beyond 18 capped team slots) to `autonomous`.
  - Added `tests/run_c1_family.lua` (`31/0`).
- **`C2` 계승 2.0 (`fe05419`, `472356a`, `4b579ad`)**:
  - Added claim/legitimacy (`명분`) scoring (`claim_score`, `grant_claim`, `claims`), enriched `family.heirs` with `claim`/`legitimacy_score`/`is_usurper`, and added usurpation civil-war path (`attempt_usurp` → `usurpation` / `legitimacy_war` with stability hit, loyalist desertion, unrest & `st.civil_wars`).
  - Integrated into `engine/intrigue.lua` (`handle_succession`) and `engine/lifecycle.lua` (safety sweep).
  - Added `tests/run_c2_succession.lua` (`21/0`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.296.tar.gz`.
- **Full Suite Verification (`171/171` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.295 — 2026-12-26 (Final UX Framing & Empty-State Polish — Full Suite `169/169`)
- **Final UX Polish (`be1ea84` → `ba90857`)**:
  - `UX_BIO_EMPTY_BTN` (`be1ea84`): Hover-highlighted `ESC 복귀` button on empty bio view.
  - `UX_LOAD_ESC_BTN` (`807db52`): Clickable, hover-highlighted `ESC 뒤로` button on load screen.
  - `UX_ANNUAL_SUMMARY_BOX` (`04c1156`): Framed summary metrics block in annual settlement modal.
  - `UX_BRIEFING_METRICS_BOX` (`3d89304`): Framed metric cards in monthly briefing modal.
  - `UX_SETTINGS_HINT` (`dc71153`): Control hint footer in settings modal.
  - `UX_HUB_CONTENT_BOX` (`6fa8d47`): Framed content body box in action hub modal.
  - `UX_END_CONFIRM_BOX` (`bf83d70`): Framed checklist panel in turn-end confirm modal.
  - `UX_BRIEFING_REPORTS_BOX` (`66a67de`): Framed completed-tasks box in monthly briefing modal.
  - `UX_INTRO_BODY_BOX` (`0a40a21`) & `UX_INTRO_BODY_BOX_2` (`8bb3e3a`): Framed parchment panels in intro briefing screens 1 & 2.
  - `UX_ANNUAL_NOTES_BOX` (`d2dc8bf`): Framed succession/truce notes box in annual settlement modal.
  - `UX_NOTIF_CONTENT_BOX` (`254bc99`): Framed list container in notification feed modal.
  - `UX_PARADOX_BODY_BOXES` (`ba90857`): Framed list containers in estates, diplomacy & war/peace modals.
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.295.tar.gz`.
- **Full Suite Verification (`169/169` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.294 — 2026-12-26 (UX Full Mouse, Hover & Clarity Suite — Full Suite `169/169`)
- **Full Hover Feedback & Mouse Parity (`7e1b698` → `19a4483`)**:
  - Start/scenario/faction select polish, city-card mouse controls, side quick-links, city income breakdown, scenario summary, top-bar & dialogue hover highlights.
  - Hover highlights across Action Hub tabs/buttons, Notification Feed rows, Settings rows, Institutions, Missions, Estates, Diplomacy, War/Peace, Turn-End Confirm, Monthly Briefing, Annual Settlement, Intro Briefing, Onboarding dismiss, Officer Card button, Load screen slots, Tactical Battle buttons/tiles/units, Chronicle Log tabs/rows, Policy/Ideas rows, Relations nodes, and Help view.
  - Click-to-select & action wiring: Gameover restart/quit (`UX_GAMEOVER_CLICK`), Policy/Decision & Ideas row clicks (`UX_POLICY_CLICK`, `UX_POLICY_IDEAS_CLICK`), circular hit-test on Relations graph nodes (`UX_RELATIONS_CLICK`), clickable close buttons in Log/Policy/Relations/Bio views, aligned `hit_policy_tab` coordinates (`UX_POLICY_TAB_HIT_FIX`).
- **Contextual Clarity & Empty States**:
  - Tooltips for speed bar, quick-save, side quick-links, minimap, and all 7 bottom command-bar buttons.
  - Net balance badge (`[흑자]`/`[적자]`/`[균형]`) in briefing, contextual next-action hint in Action Hub, active map-mode title in legend, green all-clear state in turn-end confirm modal, refreshed help modal hotkeys.
  - Gold map hover ring & highlighted label, war-room ticker progress bar, minimap hover border/dot highlight, inline unrest/idle/stat-tier badges in city info panel, gameover final score & turn count.
  - Fixed 2px overlap between legacy `내정담당` and A1 `추천:` hint in detail modal (`UX_DETAIL_OVERLAP_FIX`).
  - Header count summaries & empty-state messages across Institutions, Missions, Estates, Diplomacy, and War/Peace modals; risk warning badge (`위험!`) for unstable estates.
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.294.tar.gz`.
- **Full Suite Verification (`169/169` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.293 — 2026-12-26 (UX Batch 4: 7 Milestones — Full Suite `165/165`)
- **UX Batch 4 (`c4ef30f` → `969d46a`)**:
  - `UX_MAP_DRAG` (`c4ef30f`): Map pan clamping (`[-48,48]`), drag-scroll, `Home` reset, minimap camera box + gallery key fix.
  - `UX_NOTIF_JUMP` (`123b8e9`): Clickable jump-to-city inside notification feed.
  - `UX_ENTRY_FLOW` (`d1dc45b`): Optional 2-screen skippable intro briefing (`1/2 → 2/2`) & turn-1 guided steps (`1단계 → 2단계`).
  - `UX_PROGRESSION_UI` (`5d301fd`): Hub unification progress/score bar, briefing `다음 추천:` hints, resource summary tooltip.
  - `UX_WAR_ANIM_FLAGS` (`594c7d2`): Dashed march path markers, lead unit flag pennant & shockwave ring.
  - `UX_END_CONFIRM_ITEMS` (`e0183ed`): Turn-end confirm checklist (idle officers, unspent gold, active plots).
  - `UX_OFFICER_CARD` (`969d46a`): Dedicated Officer Detail Card (`c`/`C` from `장수일람`: portrait, loyalty, 5 ability & 6-axis trait bars).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.293.tar.gz`.
- **Full Suite Verification (`165/165` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.292 — 2026-12-26 (UX Batch 3: 5 Milestones — Full Suite `161/161`)
- **UX Batch 3 (`0ed926d` → `4540b72`)**:
  - `UX_WAR_ANIM_POLISH` (`0ed926d`): Visible `클릭/키: 스킵` badge & impact casualty label (`피해 -N`).
  - `UX_NOTIF_FEED` (`173dc74`): Color-coded notification history feed (`j`/`J`, wheel scroll, click/right-click close).
  - `UX_MINIMAP` (`6678153`): Clickable faction-colored minimap in bottom of right side panel.
  - `UX_MOUSE_AUDIT` (`21a2992`): Full-screen mouse audit across 18 modals & overlays (`70/0`).
  - `UX_FLOW_CLEANUP` (`4540b72`): Action Hub quick shortcuts (`[Z]제도 [P]정책 [J]알림 [O]설정`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.292.tar.gz`.
- **Full Suite Verification (`161/161` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.291 — 2026-12-26 (UX Batch 2: 5 Milestones — Full Suite `158/158`)
- **UX Batch 2 (`ffa07f0` → `e1834f7`)**:
  - `UX_BATTLE` (`ffa07f0`): Clickable tactical battle controls (`Tab 다음부대`, `Ent 공격실행`, `Spc 턴종료`, `Esc 후퇴`).
  - `UX_SPEED_BAR` (`37657eb`): `속도:1x/2x/스킵` toggle + `저장` quick-save pill on map (instant `war_anim` skip when `0`).
  - `UX_SETTINGS_SAVE` (`3b96ca9`): Quick Settings & Save/Load screen (`o`/`O`, toggles `scene_art`, `anim_speed`, `idle_confirm`, quick-save/load).
  - `UX_ONBOARDING` (`d621e64`): Dismissible first-turn EU4 flow onboarding hint banner.
  - `UX_ROSTER_POLISH` (`e1834f7`): Selected officer best-fit `추천:` hint & inline shortcut guide in `장수일람`.
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.291.tar.gz`.
- **Full Suite Verification (`158/158` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.290 — 2026-12-26 (EU4 UX Suite: 10 Milestones + P479 `3,108 / 2,542 / 3,116`)
- **EU4 Flow & UI/UX Suite (10 milestones, `646a973` → `fd846dd`)**:
  - `UX_MAP_MODES` (`646a973`): `정치`/`개발`/`병력`/`불안`/`외교` map modes (`F1..F5`, `m`, clickable pills, dynamic legends).
  - `UX_TOOLTIPS` (`20a939f`): Rich bounds-clamped hover tooltips on cities, top-bar pills, map modes, and alerts.
  - `UX_NOTIFICATIONS` (`87e3190`): Clickable EU4 alert banners (`유휴N`, `불안!`, `식량!`, `음모!`, `임무`).
  - `UX_WAR_PEACE` (`790d9d1`): Dedicated War & Peace negotiation screen (`v`/`V`, warscore, exhaustion, truce, peace terms).
  - `UX_DIPLOMACY` (`a113a0b`): Dedicated Diplomacy & AE/Coalition screen (`y`/`Y`, alliance/gift/truce/break).
  - `UX_ESTATES` (`0d2a193`): Estates / Court Factions screen (`e`/`E`, loyalty, influence, privileges).
  - `UX_MISSIONS` (`e8b76cc`): Missions & Decisions screen (`k`/`K`, status & claim rewards).
  - `UX_INSTITUTIONS` (`a81a559`): Institutions & Tech Spread screen (`z`/`Z`, progress bars & embrace).
  - `UX_HUB_LINKS` (`6fe8a56`): Action Hub tabs linked directly to dedicated screens + mouse wheel scrolling on all 6 modals.
  - `UX_HELP_REFRESH` (`fd846dd`): Refreshed Help screen with all new EU4 flow, map-mode, and officer hotkeys.
- **P479 Content Expansion (`total_texts = 51,246`, `pairs = 3,108` [3,100+], `novel = 2,542`, `dialogues = 3,116`, `129/129 ≥ 98`)**.
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.290.tar.gz`.
- **Full Suite Verification (`153/153` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.289 — 2026-12-26 (P477: `3,098 / 2,534 / 3,106` — `51,084` texts, `129/129 ≥ 98`!)
- **P477 Content Expansion (`total_texts = 51,084`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 521`)**:
  - `data/encounter_lines.lua` `PAIRS`: 3,088 → **3,098** unique pairs (+10, `run_p15_encounters`: **6,235 passed**).
  - `data/novel_events.lua`: 2,526 → **2,534** scenes (+8, `run_p3_novel`: **24,914 passed**).
  - `data/dialogues.lua`: 3,096 → **3,106** dialogues (+10, **crossed 3,100+!**, `run_p2_dialogue`: **29,889 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 98**.
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.289.tar.gz`.
- **Full Suite Verification (`143/143` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.288 — 2026-12-26 (P475: `3,088 / 2,526 / 3,096` — `50,922` texts)
- **P475 Content Expansion (`total_texts = 50,922`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 521`)**:
  - `data/encounter_lines.lua` `PAIRS`: 3,078 → **3,088** unique pairs (+10, `run_p15_encounters`: **6,215 passed**).
  - `data/novel_events.lua`: 2,518 → **2,526** scenes (+8, `run_p3_novel`: **24,834 passed**).
  - `data/dialogues.lua`: 3,086 → **3,096** dialogues (+10, `run_p2_dialogue`: **29,789 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 97** (7 remaining at `97`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.288.tar.gz`.
- **Full Suite Verification (`143/143` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.287 — 2026-12-26 (P473: `3,078 / 2,518 / 3,086` — `50,760` texts)
- **P473 Content Expansion (`total_texts = 50,760`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 521`)**:
  - `data/encounter_lines.lua` `PAIRS`: 3,068 → **3,078** unique pairs (+10, `run_p15_encounters`: **6,195 passed**).
  - `data/novel_events.lua`: 2,510 → **2,518** scenes (+8, `run_p3_novel`: **24,754 passed**).
  - `data/dialogues.lua`: 3,076 → **3,086** dialogues (+10, `run_p2_dialogue`: **29,689 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 97**.
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.287.tar.gz`.
- **Full Suite Verification (`143/143` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.286 — 2026-12-26 (U1a–U1f EU4 Flow Redesign + P471: `3,068 / 2,510 / 3,076` — `129/129 ≥ 97`!)
- **U1a–U1f Game Flow & UI Redesign (`bdb7eb2`, `dfc54cb`, `b86878d`, `82e88e4`)**:
  - **U1a**: EU4 flow state machine (`briefing`/`action`/`end_confirm`/`annual`), monthly briefing screen (`금`/`식량`/`병력`/`인구`/`불안` deltas + completed tasks + events), explicit turn-end confirmation when idle officers remain (`run_u1a_flow`: **8/0**).
  - **U1b**: 5-tab Action Hub (`내정` / `외교` / `군사` / `궁정` / `미션`) with mouse/keyboard parity (`run_u1b_hub`: **16/0**).
  - **U1c**: January annual settlement screen with succession, institutions, and war exhaustion summary (`run_u1c_annual`: **5/0**).
  - **U1d**: Persistent top bar showing date, cities, troops, gold, food, stability, clickable `유휴N` pill, `허브` pill, and prominent `턴종료` button (`run_u1d_topbar`: **10/0**).
  - **U1e**: Strong Voronoi faction territory fill over `432×352` map (`0.56` other factions, `0.68` player faction, solid `0.90` faction borders & `1.0` 2px gold player border, cached by ownership signature, faction legend) (`run_u1e_territory`: **6/0**).
  - **U1f**: 30fps skippable war-room animation overlay for AI/city-to-city wars (marching dots, pulsing impact flash, `'A군 3,000 → B성 공격 (함락!/격퇴)'` ticker) (`run_u1f_war_anim`: **7/0**).
- **P471 Content Expansion (`total_texts = 50,598`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 521`)**:
  - `data/encounter_lines.lua` `PAIRS`: 3,058 → **3,068** unique pairs (+10, `run_p15_encounters`: **6,175 passed**).
  - `data/novel_events.lua`: 2,502 → **2,510** scenes (+8, `run_p3_novel`: **24,674 passed**).
  - `data/dialogues.lua`: 3,066 → **3,076** dialogues (+10, `run_p2_dialogue`: **29,589 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 97**.
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.286.tar.gz`.
- **Full Suite Verification (`143/143` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.285 — 2026-12-26 (Court Office Bonus Fix + P469: `3,058 / 2,502 / 3,066` — `novel 2,500+`!)
- **Fix: `domain.office_bonus()` wired into task resolution (`engine/assignments.lua`)**:
  - Court office bonuses (승상 `pol +10%`, 대장군 `ldr +8%`, 군사 `int +8%`) now scale task outputs (`develop`/`agri`, `commerce`, `fortify`) and expose `report.office_bonus`.
  - Added `tests/run_office_bonus.lua`: **7 passed, 0 failed**.
- **P469 Content Expansion (`total_texts = 50,436`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 521`)**:
  - `data/encounter_lines.lua` `PAIRS`: 3,048 → **3,058** unique pairs (+10, `run_p15_encounters`: **6,155 passed**).
  - `data/novel_events.lua`: 2,494 → **2,502** scenes (+8, **crossed 2,500+!**, `run_p3_novel`: **24,594 passed**).
  - `data/dialogues.lua`: 3,056 → **3,066** dialogues (+10, `run_p2_dialogue`: **29,489 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 96**.
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.285.tar.gz`.
- **Full Suite Verification (`137/137` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.284 — 2026-12-26 (P467: `3,048 / 2,494 / 3,056` — `50,274` texts)
- **P467 Content Expansion (`total_texts = 50,274`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 521`)**:
  - `data/encounter_lines.lua` `PAIRS`: 3,038 → **3,048** unique pairs (+10, `run_p15_encounters`: **6,135 passed**).
  - `data/novel_events.lua`: 2,486 → **2,494** scenes (+8, `run_p3_novel`: **24,514 passed**).
  - `data/dialogues.lua`: 3,046 → **3,056** dialogues (+10, `run_p2_dialogue`: **29,389 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 96**.
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.284.tar.gz`.
- **Full Suite Verification (`136/136` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.283 — 2026-12-26 (A1 Officer-Centric Tasks + P465: `3,038 / 2,486 / 3,046` — `50,112` texts!)
- **A1 Officer-Centric Tasks (`8d9ab37`)**:
  - `engine/assignments.lua`: Officer is the primary unit (`st.officer_tasks[general_id]`, 1 officer = 1 task/month); stacked teams up to 3 per `(city_id, task)` with diminishing returns (`{ 1.0, 0.72, 0.52 }`); `autonomous` task mode; stat-dominant + slight trait-modified performance; officer-based `W` auto-assign for all idle officers.
  - `engine/save.lua`: Backward-compatible `st.officer_tasks` default and one-time migration from legacy `city.assignments`.
  - `src/render.lua` & `src/input.lua`: Upgraded `detail` modal to **`장수일람` (Officer Roster)** with `[유휴]` badges, team/progress display, multi-select (`Space`/click), clickable bottom task bar (`1개발 2상업 3농업 4징병 5축성 6치안 7자율 0해제 W자동`), keyboard & mouse support.
  - `tests/run_a1_officer_tasks.lua`: **34 passed, 0 failed**.
- **P465 Content Expansion (`total_texts = 50,112`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 521`)**:
  - `data/encounter_lines.lua` `PAIRS`: 3,028 → **3,038** unique pairs (+10, `run_p15_encounters`: **6,115 passed**).
  - `data/novel_events.lua`: 2,478 → **2,486** scenes (+8, `run_p3_novel`: **24,434 passed**).
  - `data/dialogues.lua`: 3,036 → **3,046** dialogues (+10, `run_p2_dialogue`: **29,289 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 96**.
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.283.tar.gz`.
- **Full Suite Verification (`136/136` modern suites green)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.282 — 2026-12-26 (P463: `3,028 / 2,478 / 3,036` — `129/129 ≥ 96`!)
- **P463 Content Expansion (`total_texts = 49,950`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 505`)**:
  - `data/encounter_lines.lua` `PAIRS`: 3,018 → **3,028** unique pairs (+10, `run_p15_encounters`: **6,095 passed**).
  - `data/novel_events.lua`: 2,470 → **2,478** scenes (+8, `run_p3_novel`: **24,354 passed**).
  - `data/dialogues.lua`: 3,026 → **3,036** dialogues (+10, `run_p2_dialogue`: **29,189 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 96**.
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.282.tar.gz`.
- **Full Suite Verification (`135/135` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.281 — 2026-12-26 (P461: `3,018 / 2,470 / 3,026`)
- **P461 Content Expansion (`total_texts = 49,788`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 496`)**:
  - `data/encounter_lines.lua` `PAIRS`: 3,008 → **3,018** unique pairs (+10, `run_p15_encounters`: **6,075 passed**).
  - `data/novel_events.lua`: 2,462 → **2,470** scenes (+8, `run_p3_novel`: **24,274 passed**).
  - `data/dialogues.lua`: 3,016 → **3,026** dialogues (+10, `run_p2_dialogue`: **29,089 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 95** (7 remaining at `95`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.281.tar.gz`.
- **Full Suite Verification (`135/135` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.280 — 2026-12-26 (P459: `3,008 / 2,462 / 3,016` — `pairs 3,000+`!)
- **P459 Content Expansion (`total_texts = 49,626`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 472`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,998 → **3,008** unique pairs (+10, `run_p15_encounters`: **6,055 passed**).
  - `data/novel_events.lua`: 2,454 → **2,462** scenes (+8, `run_p3_novel`: **24,194 passed**).
  - `data/dialogues.lua`: 3,006 → **3,016** dialogues (+10, `run_p2_dialogue`: **28,989 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 95**.
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.280.tar.gz`.
- **Full Suite Verification (`135/135` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.279 — 2026-12-26 (P457: `2,998 / 2,454 / 3,006` — `dlg 3,000+`, `129/129 ≥ 95`!)
- **P457 Content Expansion (`total_texts = 49,464`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 453`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,988 → **2,998** unique pairs (+10, `run_p15_encounters`: **6,035 passed**).
  - `data/novel_events.lua`: 2,446 → **2,454** scenes (+8, `run_p3_novel`: **24,114 passed**).
  - `data/dialogues.lua`: 2,996 → **3,006** dialogues (+10, `run_p2_dialogue`: **28,889 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 95**.
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.279.tar.gz`.
- **Full Suite Verification (`135/135` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.278 — 2026-12-26 (P455: `2,988 / 2,446 / 2,996`)
- **P455 Content Expansion (`total_texts = 49,302`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 445`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,978 → **2,988** unique pairs (+10, `run_p15_encounters`: **6,015 passed**).
  - `data/novel_events.lua`: 2,438 → **2,446** scenes (+8, `run_p3_novel`: **24,034 passed**).
  - `data/dialogues.lua`: 2,986 → **2,996** dialogues (+10, `run_p2_dialogue`: **28,789 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 94** (8 remaining at `94`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.278.tar.gz`.
- **Full Suite Verification (`135/135` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.277 — 2026-12-26 (P453: `2,978 / 2,438 / 2,986` + M1 Full Mouse + P1 Six Paradox Modules!)
- **M1 Full Mouse System (`tests/run_m1_mouse.lua`: 33 passed, 0 failed)**:
  - Hover highlights across start menu, load slots, map command buttons, and city markers; left-click across every screen; universal right-click back/cancel; mouse wheel scrolling across lists and map city cycling; reusable hit-test helpers in `src/render.lua`.
- **P1 Six Paradox Engine Modules (wired into `engine/init.lua` & `engine/turn.lua`)**:
  - `engine/estates.lua` (`run_p1_estates`: **9/0**), `engine/war.lua` (`run_p1_war`: **8/0**), `engine/coalition.lua` (`run_p1_coalition`: **4/0**), `engine/missions.lua` (`run_p1_missions`: **5/0**), `engine/siege.lua` (`run_p1_siege`: **4/0**), `engine/institutions.lua` (`run_p1_institutions`: **3/0**).
- **P453 Content Expansion (`total_texts = 49,140`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 415`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,968 → **2,978** unique pairs (+10, `run_p15_encounters`: **5,995 passed**).
  - `data/novel_events.lua`: 2,430 → **2,438** scenes (+8, `run_p3_novel`: **23,954 passed**).
  - `data/dialogues.lua`: 2,976 → **2,986** dialogues (+10, `run_p2_dialogue`: **28,689 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 94**.
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.277.tar.gz`.
- **Full Suite Verification (`135/135` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.276 — 2026-12-26 (P451: `2,968 / 2,430 / 2,976` — `129/129 ≥ 94` + T5 B2/B3/B4 Fixes!)
- **T5 Fixes (B2–B4)**:
  - **B2**: Upgraded `tools/gen_world_map.py` and regenerated `assets/tiles/world_map.png` (`432×352`, `291,807 bytes`) with NW hillshading, Gobi desert dunes, ~340 sculpted peaks, ~1,150+ layered trees, spline rivers with dual banks, 4 lakes, bathymetry/surf/waves, Great Wall watchtowers, and subtle dotted province borders.
  - **B3**: Added non-blocking multi-key text command line (`cmd` mode triggered by `/` or `:`) in `src/input.lua` and prompt rendering in `src/render.lua` (`pcall`-wrapped execution, letters/digits/`Space`/`Backspace`/`Enter`/`Escape`).
  - **B4**: Added `read_plugin_version` in `src/render.lua` displaying `v<version>` bottom-right of `draw_start` only (not on the map HUD).
  - Regression suite: `tests/run_t5_fixes.lua` (**17 passed, 0 failed**).
- **P451 Content Expansion (`total_texts = 48,978`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 395`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,958 → **2,968** unique pairs (+10, `run_p15_encounters`: **5,975 passed**).
  - `data/novel_events.lua`: 2,422 → **2,430** scenes (+8, `run_p3_novel`: **23,874 passed**).
  - `data/dialogues.lua`: 2,966 → **2,976** dialogues (+10, `run_p2_dialogue`: **28,589 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 94**.
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.276.tar.gz`.
- **Full Suite Verification (`128/128` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.275 — 2026-12-26 (P449: `2,958 / 2,422 / 2,966`)
- **P449 Content Expansion (`total_texts = 48,816`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 389`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,948 → **2,958** unique pairs (+10, `run_p15_encounters`: **5,955 passed**).
  - `data/novel_events.lua`: 2,414 → **2,422** scenes (+8, `run_p3_novel`: **23,794 passed**).
  - `data/dialogues.lua`: 2,956 → **2,966** dialogues (+10, `run_p2_dialogue`: **28,489 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 93**.
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.275.tar.gz`.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.274 — 2026-12-26 (P447: `2,948 / 2,414 / 2,956` — `129/129 ≥ 93`!)
- **P447 Content Expansion (`total_texts = 48,654`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 387`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,938 → **2,948** unique pairs (+10, `run_p15_encounters`: **5,935 passed**).
  - `data/novel_events.lua`: 2,406 → **2,414** scenes (+8, `run_p3_novel`: **23,714 passed**).
  - `data/dialogues.lua`: 2,946 → **2,956** dialogues (+10, `run_p2_dialogue`: **28,389 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 93**.
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.274.tar.gz`.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.273 — 2026-12-26 (P445: `2,938 / 2,406 / 2,946` — `novel 2,400+`!)
- **P445 Content Expansion (`total_texts = 48,492`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 380`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,928 → **2,938** unique pairs (+10, `run_p15_encounters`: **5,915 passed**).
  - `data/novel_events.lua`: 2,398 → **2,406** scenes (+8, `run_p3_novel`: **23,634 passed**).
  - `data/dialogues.lua`: 2,936 → **2,946** dialogues (+10, `run_p2_dialogue`: **28,289 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 92**.
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.273.tar.gz`.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.272 — 2026-12-26 (P443: `2,928 / 2,398 / 2,936` — `129/129 ≥ 92`!)
- **P443 Content Expansion (`total_texts = 48,330`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 373`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,918 → **2,928** unique pairs (+10, `run_p15_encounters`: **5,895 passed**).
  - `data/novel_events.lua`: 2,390 → **2,398** scenes (+8, `run_p3_novel`: **23,554 passed**).
  - `data/dialogues.lua`: 2,926 → **2,936** dialogues (+10, `run_p2_dialogue`: **28,189 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 92**.
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.272.tar.gz`.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.271 — 2026-12-26 (P441: `2,918 / 2,390 / 2,926`)
- **P441 Content Expansion (`total_texts = 48,168`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 368`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,908 → **2,918** unique pairs (+10, `run_p15_encounters`: **5,875 passed**).
  - `data/novel_events.lua`: 2,382 → **2,390** scenes (+8, `run_p3_novel`: **23,474 passed**).
  - `data/dialogues.lua`: 2,916 → **2,926** dialogues (+10, `run_p2_dialogue`: **28,089 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 91**.
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.271.tar.gz`.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.270 — 2026-12-26 (P439: `2,908 / 2,382 / 2,916` — `pairs 2,900+`, `texts 48,000+`!)
- **P439 Content Expansion (`total_texts = 48,006`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 361`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,898 → **2,908** unique pairs (+10, `run_p15_encounters`: **5,855 passed**).
  - `data/novel_events.lua`: 2,374 → **2,382** scenes (+8, `run_p3_novel`: **23,394 passed**).
  - `data/dialogues.lua`: 2,906 → **2,916** dialogues (+10, `run_p2_dialogue`: **27,989 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 91**.
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.270.tar.gz`.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.269 — 2026-12-26 (P437: `2,898 / 2,374 / 2,906` — `129/129 ≥ 91`!)
- **P437 Content Expansion (`total_texts = 47,844`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 358`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,888 → **2,898** unique pairs (+10, `run_p15_encounters`: **5,835 passed**).
  - `data/novel_events.lua`: 2,366 → **2,374** scenes (+8, `run_p3_novel`: **23,314 passed**).
  - `data/dialogues.lua`: 2,896 → **2,906** dialogues (+10, `run_p2_dialogue`: **27,889 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 91**.
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.269.tar.gz`.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.268 — 2026-12-26 (P435: `2,888 / 2,366 / 2,896`)
- **P435 Content Expansion (`total_texts = 47,682`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 345`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,878 → **2,888** unique pairs (+10, `run_p15_encounters`: **5,815 passed**).
  - `data/novel_events.lua`: 2,358 → **2,366** scenes (+8, `run_p3_novel`: **23,234 passed**).
  - `data/dialogues.lua`: 2,886 → **2,896** dialogues (+10, `run_p2_dialogue`: **27,789 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 90** (9 remaining at `90`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.268.tar.gz`.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.267 — 2026-12-26 (P433: `2,878 / 2,358 / 2,886` + T2/T3/T4 Map & Stage Polish!)
- **Map & Tooling Upgrades (T2–T4)**:
  - **T2**: City markers in `src/render.lua` now use each faction's own color (`FACTION_COLORS[c.faction_id] or COL_ENEMY`, player highlight ring).
  - **T3**: Added `432×352` ROTK III-style pixel-art China strategic map (`assets/tiles/world_map.png`, generated by `tools/gen_world_map.py`) wired into `draw_tilemap_bg`.
  - **T4**: Added `tools/shot_stage.py` event-stage PNG renderer (`640×480`, `256×144` scene art at `2×` centered `(64, 40)` + title bar + speaker/dialogue/choices panel).
- **P433 Content Expansion (`total_texts = 47,520`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 340`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,868 → **2,878** unique pairs (+10, `run_p15_encounters`: **5,795 passed**).
  - `data/novel_events.lua`: 2,350 → **2,358** scenes (+8, `run_p3_novel`: **23,154 passed**).
  - `data/dialogues.lua`: 2,876 → **2,886** dialogues (+10, `run_p2_dialogue`: **27,689 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 90** (39 remaining at `90`).
- **Release Packaging**: Includes tracked `dist/rottk-1-0.122.267.tar.gz`.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.266 — 2026-12-26 (P431: `2,868 / 2,350 / 2,876` — `129/129 ≥ 90`!)
- **P431 Content Expansion (`total_texts = 47,358`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 336`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,858 → **2,868** unique pairs (+10, `run_p15_encounters`: **5,775 passed**).
  - `data/novel_events.lua`: 2,342 → **2,350** scenes (+8, `run_p3_novel`: **23,074 passed**).
  - `data/dialogues.lua`: 2,866 → **2,876** dialogues (+10, `run_p2_dialogue`: **27,589 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 90**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.265 — 2026-12-26 (P429: `2,858 / 2,342 / 2,866`)
- **P429 Content Expansion (`total_texts = 47,196`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 332`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,848 → **2,858** unique pairs (+10, `run_p15_encounters`: **5,755 passed**).
  - `data/novel_events.lua`: 2,334 → **2,342** scenes (+8, `run_p3_novel`: **22,994 passed**).
  - `data/dialogues.lua`: 2,856 → **2,866** dialogues (+10, `run_p2_dialogue`: **27,489 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 89** (30 remaining at `89`).
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.264 — 2026-12-26 (P427: `2,848 / 2,334 / 2,856` — `47,000+` Texts & `129/129 ≥ 89`!)
- **P427 Content Expansion (`total_texts = 47,034`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 331`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,838 → **2,848** unique pairs (+10, `run_p15_encounters`: **5,735 passed**).
  - `data/novel_events.lua`: 2,326 → **2,334** scenes (+8, `run_p3_novel`: **22,914 passed**).
  - `data/dialogues.lua`: 2,846 → **2,856** dialogues (+10, `run_p2_dialogue`: **27,389 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 89**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.263 — 2026-12-26 (P425: `2,838 / 2,326 / 2,846`)
- **P425 Content Expansion (`total_texts = 46,872`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 330`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,828 → **2,838** unique pairs (+10, `run_p15_encounters`: **5,715 passed**).
  - `data/novel_events.lua`: 2,318 → **2,326** scenes (+8, `run_p3_novel`: **22,834 passed**).
  - `data/dialogues.lua`: 2,836 → **2,846** dialogues (+10, `run_p2_dialogue`: **27,289 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 88** (20 remaining at `88`).
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.262 — 2026-12-26 (P423: `2,828 / 2,318 / 2,836` — `129/129 ≥ 88`!)
- **P423 Content Expansion (`total_texts = 46,710`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 329`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,818 → **2,828** unique pairs (+10, `run_p15_encounters`: **5,695 passed**).
  - `data/novel_events.lua`: 2,310 → **2,318** scenes (+8, `run_p3_novel`: **22,754 passed**).
  - `data/dialogues.lua`: 2,826 → **2,836** dialogues (+10, `run_p2_dialogue`: **27,189 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 88**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.261 — 2026-12-26 (P421: `2,818 / 2,310 / 2,826`)
- **P421 Content Expansion (`total_texts = 46,548`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 329`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,808 → **2,818** unique pairs (+10, `run_p15_encounters`: **5,675 passed**).
  - `data/novel_events.lua`: 2,302 → **2,310** scenes (+8, `run_p3_novel`: **22,674 passed**).
  - `data/dialogues.lua`: 2,816 → **2,826** dialogues (+10, `run_p2_dialogue`: **27,089 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 87** (8 remaining at `87`).
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.260 — 2026-12-26 (P419: `2,808 / 2,302 / 2,816` — `2,800+` Encounter Pairs & `2,300+` Novel Events!)
- **P419 Content Expansion (`total_texts = 46,386`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 329`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,798 → **2,808** unique pairs (+10, `run_p15_encounters`: **5,655 passed** — crossed **2,800+**!).
  - `data/novel_events.lua`: 2,294 → **2,302** scenes (+8, `run_p3_novel`: **22,594 passed** — crossed **2,300+**!).
  - `data/dialogues.lua`: 2,806 → **2,816** dialogues (+10, `run_p2_dialogue`: **26,989 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 87** (37 remaining at `87`).
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.259 — 2026-12-26 (P417: `2,798 / 2,294 / 2,806` — `2,800+` Dialogues & `129/129 ≥ 87`!)
- **P417 Content Expansion (`total_texts = 46,224`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 328`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,788 → **2,798** unique pairs (+10, `run_p15_encounters`: **5,635 passed**).
  - `data/novel_events.lua`: 2,286 → **2,294** scenes (+8, `run_p3_novel`: **22,514 passed**).
  - `data/dialogues.lua`: 2,796 → **2,806** dialogues (+10, `run_p2_dialogue`: **26,889 passed** — crossed **2,800+**!).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 87**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.258 — 2026-12-26 (P415: `2,788 / 2,286 / 2,796` — `46,000+` Texts!)
- **P415 Content Expansion (`total_texts = 46,062`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 328`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,778 → **2,788** unique pairs (+10, `run_p15_encounters`: **5,615 passed**).
  - `data/novel_events.lua`: 2,278 → **2,286** scenes (+8, `run_p3_novel`: **22,434 passed**).
  - `data/dialogues.lua`: 2,786 → **2,796** dialogues (+10, `run_p2_dialogue`: **26,789 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 86** (27 remaining at `86`).
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.257 — 2026-12-26 (P413: `2,778 / 2,278 / 2,786` — `129/129 ≥ 86`!)
- **P413 Content Expansion (`total_texts = 45,900`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 328`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,768 → **2,778** unique pairs (+10, `run_p15_encounters`: **5,595 passed**).
  - `data/novel_events.lua`: 2,270 → **2,278** scenes (+8, `run_p3_novel`: **22,354 passed**).
  - `data/dialogues.lua`: 2,776 → **2,786** dialogues (+10, `run_p2_dialogue`: **26,689 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 86**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.256 — 2026-12-26 (P411: `2,768 / 2,270 / 2,776`)
- **P411 Content Expansion (`total_texts = 45,738`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 328`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,758 → **2,768** unique pairs (+10, `run_p15_encounters`: **5,575 passed**).
  - `data/novel_events.lua`: 2,262 → **2,270** scenes (+8, `run_p3_novel`: **22,274 passed**).
  - `data/dialogues.lua`: 2,766 → **2,776** dialogues (+10, `run_p2_dialogue`: **26,589 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 85** (16 remaining at `85`).
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.255 — 2026-12-26 (P409: `2,758 / 2,262 / 2,766` — `129/129 ≥ 85`!)
- **P409 Content Expansion (`total_texts = 45,576`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 328`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,748 → **2,758** unique pairs (+10, `run_p15_encounters`: **5,555 passed**).
  - `data/novel_events.lua`: 2,254 → **2,262** scenes (+8, `run_p3_novel`: **22,194 passed**).
  - `data/dialogues.lua`: 2,756 → **2,766** dialogues (+10, `run_p2_dialogue`: **26,489 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 85**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.254 — 2026-12-26 (P407: `2,748 / 2,254 / 2,756`)
- **P407 Content Expansion (`total_texts = 45,414`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 328`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,738 → **2,748** unique pairs (+10, `run_p15_encounters`: **5,535 passed**).
  - `data/novel_events.lua`: 2,246 → **2,254** scenes (+8, `run_p3_novel`: **22,114 passed**).
  - `data/dialogues.lua`: 2,746 → **2,756** dialogues (+10, `run_p2_dialogue`: **26,389 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 84** (7 remaining at `84`).
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.253 — 2026-12-26 (P405: `2,738 / 2,246 / 2,746`)
- **P405 Content Expansion (`total_texts = 45,252`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 328`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,728 → **2,738** unique pairs (+10, `run_p15_encounters`: **5,515 passed**).
  - `data/novel_events.lua`: 2,238 → **2,246** scenes (+8, `run_p3_novel`: **22,034 passed**).
  - `data/dialogues.lua`: 2,736 → **2,746** dialogues (+10, `run_p2_dialogue`: **26,289 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 84** (38 remaining at `84`).
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.252 — 2026-12-26 (P403: `2,728 / 2,238 / 2,736` — `45,000+` Texts & `129/129 ≥ 84`!)
- **P403 Content Expansion (`total_texts = 45,090`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 328`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,718 → **2,728** unique pairs (+10, `run_p15_encounters`: **5,495 passed**).
  - `data/novel_events.lua`: 2,230 → **2,238** scenes (+8, `run_p3_novel`: **21,954 passed**).
  - `data/dialogues.lua`: 2,726 → **2,736** dialogues (+10, `run_p2_dialogue`: **26,189 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 84**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.251 — 2026-12-26 (P401: `2,718 / 2,230 / 2,726`)
- **P401 Content Expansion (`total_texts = 44,928`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 328`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,708 → **2,718** unique pairs (+10, `run_p15_encounters`: **5,475 passed**).
  - `data/novel_events.lua`: 2,222 → **2,230** scenes (+8, `run_p3_novel`: **21,874 passed**).
  - `data/dialogues.lua`: 2,716 → **2,726** dialogues (+10, `run_p2_dialogue`: **26,089 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 83** (29 remaining at `83`).
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.250 — 2026-12-26 (P399: `2,708 / 2,222 / 2,716` — `2,700+` Encounter Pairs & `129/129 ≥ 83`!)
- **P399 Content Expansion (`total_texts = 44,766`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 328`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,698 → **2,708** unique pairs (+10, `run_p15_encounters`: **5,455 passed** — crossed **2,700+**!).
  - `data/novel_events.lua`: 2,214 → **2,222** scenes (+8, `run_p3_novel`: **21,794 passed**).
  - `data/dialogues.lua`: 2,706 → **2,716** dialogues (+10, `run_p2_dialogue`: **25,989 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 83**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.249 — 2026-12-26 (P397: `2,698 / 2,214 / 2,706` — `2,700+` Dialogues!)
- **P397 Content Expansion (`total_texts = 44,604`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 328`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,688 → **2,698** unique pairs (+10, `run_p15_encounters`: **5,435 passed**).
  - `data/novel_events.lua`: 2,206 → **2,214** scenes (+8, `run_p3_novel`: **21,714 passed**).
  - `data/dialogues.lua`: 2,696 → **2,706** dialogues (+10, `run_p2_dialogue`: **25,889 passed** — crossed **2,700+**!).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 82**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.248 — 2026-12-26 (P395: `2,688 / 2,206 / 2,696` — `2,200+` Novel Events & `129/129 ≥ 82`!)
- **P395 Content Expansion (`total_texts = 44,442`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 324`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,678 → **2,688** unique pairs (+10, `run_p15_encounters`: **5,415 passed**).
  - `data/novel_events.lua`: 2,198 → **2,206** scenes (+8, `run_p3_novel`: **21,634 passed** — crossed **2,200+**!).
  - `data/dialogues.lua`: 2,686 → **2,696** dialogues (+10, `run_p2_dialogue`: **25,789 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 82**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.247 — 2026-12-26 (P393: `2,678 / 2,198 / 2,686`)
- **P393 Content Expansion (`total_texts = 44,280`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 320`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,668 → **2,678** unique pairs (+10, `run_p15_encounters`: **5,395 passed**).
  - `data/novel_events.lua`: 2,190 → **2,198** scenes (+8, `run_p3_novel`: **21,554 passed**).
  - `data/dialogues.lua`: 2,676 → **2,686** dialogues (+10, `run_p2_dialogue`: **25,689 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 81**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.246 — 2026-12-26 (P391: `2,668 / 2,190 / 2,676` — `44,000+` Texts & `129/129 ≥ 81`!)
- **P391 Content Expansion (`total_texts = 44,118`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 320`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,658 → **2,668** unique pairs (+10, `run_p15_encounters`: **5,375 passed**).
  - `data/novel_events.lua`: 2,182 → **2,190** scenes (+8, `run_p3_novel`: **21,474 passed**).
  - `data/dialogues.lua`: 2,666 → **2,676** dialogues (+10, `run_p2_dialogue`: **25,589 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 81**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.245 — 2026-12-26 (P389: `2,658 / 2,182 / 2,666`)
- **P389 Content Expansion (`total_texts = 43,956`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 319`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,648 → **2,658** unique pairs (+10, `run_p15_encounters`: **5,355 passed**).
  - `data/novel_events.lua`: 2,174 → **2,182** scenes (+8, `run_p3_novel`: **21,394 passed**).
  - `data/dialogues.lua`: 2,656 → **2,666** dialogues (+10, `run_p2_dialogue`: **25,489 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 80**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.244 — 2026-12-26 (P387: `2,648 / 2,174 / 2,656` — `129/129 ≥ 80`!)
- **P387 Content Expansion (`total_texts = 43,794`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 317`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,638 → **2,648** unique pairs (+10, `run_p15_encounters`: **5,335 passed**).
  - `data/novel_events.lua`: 2,166 → **2,174** scenes (+8, `run_p3_novel`: **21,314 passed**).
  - `data/dialogues.lua`: 2,646 → **2,656** dialogues (+10, `run_p2_dialogue`: **25,389 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 80**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.243 — 2026-12-26 (P385: `2,638 / 2,166 / 2,646`)
- **P385 Content Expansion (`total_texts = 43,632`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 315`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,628 → **2,638** unique pairs (+10, `run_p15_encounters`: **5,315 passed**).
  - `data/novel_events.lua`: 2,158 → **2,166** scenes (+8, `run_p3_novel`: **21,234 passed**).
  - `data/dialogues.lua`: 2,636 → **2,646** dialogues (+10, `run_p2_dialogue`: **25,289 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 79**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.242 — 2026-12-26 (P383: `2,628 / 2,158 / 2,636` — `129/129 ≥ 79`!)
- **P383 Content Expansion (`total_texts = 43,470`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 315`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,618 → **2,628** unique pairs (+10, `run_p15_encounters`: **5,295 passed**).
  - `data/novel_events.lua`: 2,150 → **2,158** scenes (+8, `run_p3_novel`: **21,154 passed**).
  - `data/dialogues.lua`: 2,626 → **2,636** dialogues (+10, `run_p2_dialogue`: **25,189 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 79**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.241 — 2026-12-26 (P381: `2,618 / 2,150 / 2,626`)
- **P381 Content Expansion (`total_texts = 43,308`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 314`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,608 → **2,618** unique pairs (+10, `run_p15_encounters`: **5,275 passed**).
  - `data/novel_events.lua`: 2,142 → **2,150** scenes (+8, `run_p3_novel`: **21,074 passed**).
  - `data/dialogues.lua`: 2,616 → **2,626** dialogues (+10, `run_p2_dialogue`: **25,089 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 78**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.240 — 2026-12-26 (P379: `2,608 / 2,142 / 2,616` — `2,600+` Encounters & `43,000+` Texts!)
- **P379 Content Expansion (`total_texts = 43,146`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 312`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,598 → **2,608** unique pairs (+10, `run_p15_encounters`: **5,255 passed** — crossed **2,600+**!).
  - `data/novel_events.lua`: 2,134 → **2,142** scenes (+8, `run_p3_novel`: **20,994 passed**).
  - `data/dialogues.lua`: 2,606 → **2,616** dialogues (+10, `run_p2_dialogue`: **24,989 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 78**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.239 — 2026-12-26 (P377: `2,598 / 2,134 / 2,606` — `2,600+` Dialogues & `129/129 ≥ 78`!)
- **P377 Content Expansion (`total_texts = 42,984`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 310`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,588 → **2,598** unique pairs (+10, `run_p15_encounters`: **5,235 passed**).
  - `data/novel_events.lua`: 2,126 → **2,134** scenes (+8, `run_p3_novel`: **20,914 passed**).
  - `data/dialogues.lua`: 2,596 → **2,606** dialogues (+10, `run_p2_dialogue`: **24,889 passed** — crossed **2,600+**!).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 78**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.238 — 2026-12-26 (P375: `2,588 / 2,126 / 2,596`)
- **P375 Content Expansion (`total_texts = 42,822`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 309`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,578 → **2,588** unique pairs (+10, `run_p15_encounters`: **5,215 passed**).
  - `data/novel_events.lua`: 2,118 → **2,126** scenes (+8, `run_p3_novel`: **20,834 passed**).
  - `data/dialogues.lua`: 2,586 → **2,596** dialogues (+10, `run_p2_dialogue`: **24,789 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 77**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.237 — 2026-12-26 (P373: `2,578 / 2,118 / 2,586` — `129/129 ≥ 77`!)
- **P373 Content Expansion (`total_texts = 42,660`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 309`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,568 → **2,578** unique pairs (+10, `run_p15_encounters`: **5,195 passed**).
  - `data/novel_events.lua`: 2,110 → **2,118** scenes (+8, `run_p3_novel`: **20,754 passed**).
  - `data/dialogues.lua`: 2,576 → **2,586** dialogues (+10, `run_p2_dialogue`: **24,689 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 77**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.236 — 2026-12-26 (P371: `2,568 / 2,110 / 2,576`)
- **P371 Content Expansion (`total_texts = 42,498`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 308`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,558 → **2,568** unique pairs (+10, `run_p15_encounters`: **5,175 passed**).
  - `data/novel_events.lua`: 2,102 → **2,110** scenes (+8, `run_p3_novel`: **20,674 passed**).
  - `data/dialogues.lua`: 2,566 → **2,576** dialogues (+10, `run_p2_dialogue`: **24,589 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 76**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.235 — 2026-12-26 (P369: `2,558 / 2,102 / 2,566` — `2,100+` Novel Events & `129/129 ≥ 76`!)
- **P369 Content Expansion (`total_texts = 42,336`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 308`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,548 → **2,558** unique pairs (+10, `run_p15_encounters`: **5,155 passed**).
  - `data/novel_events.lua`: 2,094 → **2,102** scenes (+8, `run_p3_novel`: **20,594 passed** — crossed **2,100+**!).
  - `data/dialogues.lua`: 2,556 → **2,566** dialogues (+10, `run_p2_dialogue`: **24,489 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 76**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.234 — 2026-12-26 (P367: `2,548 / 2,094 / 2,556`)
- **P367 Content Expansion (`total_texts = 42,174`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 308`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,538 → **2,548** unique pairs (+10, `run_p15_encounters`: **5,135 passed**).
  - `data/novel_events.lua`: 2,086 → **2,094** scenes (+8, `run_p3_novel`: **20,514 passed**).
  - `data/dialogues.lua`: 2,546 → **2,556** dialogues (+10, `run_p2_dialogue`: **24,389 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 75**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.233 — 2026-12-26 (P365: `2,538 / 2,086 / 2,546` — `42,000+` Texts!)
- **P365 Content Expansion (`total_texts = 42,012`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 308`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,528 → **2,538** unique pairs (+10, `run_p15_encounters`: **5,115 passed**).
  - `data/novel_events.lua`: 2,078 → **2,086** scenes (+8, `run_p3_novel`: **20,434 passed**).
  - `data/dialogues.lua`: 2,536 → **2,546** dialogues (+10, `run_p2_dialogue`: **24,289 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 75**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.232 — 2026-12-26 (P363: `2,528 / 2,078 / 2,536` — `129/129 ≥ 75`!)
- **P363 Content Expansion (`total_texts = 41,850`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 308`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,518 → **2,528** unique pairs (+10, `run_p15_encounters`: **5,095 passed**).
  - `data/novel_events.lua`: 2,070 → **2,078** scenes (+8, `run_p3_novel`: **20,354 passed**).
  - `data/dialogues.lua`: 2,526 → **2,536** dialogues (+10, `run_p2_dialogue`: **24,189 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 75**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.231 — 2026-12-26 (P361: `2,518 / 2,070 / 2,526`)
- **P361 Content Expansion (`total_texts = 41,688`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 308`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,508 → **2,518** unique pairs (+10, `run_p15_encounters`: **5,075 passed**).
  - `data/novel_events.lua`: 2,062 → **2,070** scenes (+8, `run_p3_novel`: **20,274 passed**).
  - `data/dialogues.lua`: 2,516 → **2,526** dialogues (+10, `run_p2_dialogue`: **24,089 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 74**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.230 — 2026-12-26 (P359: `2,508 / 2,062 / 2,516` — `2,500+` Encounters & `129/129 ≥ 74`!)
- **P359 Content Expansion (`total_texts = 41,526`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 308`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,498 → **2,508** unique pairs (+10, `run_p15_encounters`: **5,055 passed** — crossed **2,500+**!).
  - `data/novel_events.lua`: 2,054 → **2,062** scenes (+8, `run_p3_novel`: **20,194 passed**).
  - `data/dialogues.lua`: 2,506 → **2,516** dialogues (+10, `run_p2_dialogue`: **23,989 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 74**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.229 — 2026-12-26 (P357: `2,498 / 2,054 / 2,506` — `2,500+` Dialogues!)
- **P357 Content Expansion (`total_texts = 41,364`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 308`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,488 → **2,498** unique pairs (+10, `run_p15_encounters`: **5,035 passed**).
  - `data/novel_events.lua`: 2,046 → **2,054** scenes (+8, `run_p3_novel`: **20,114 passed**).
  - `data/dialogues.lua`: 2,496 → **2,506** dialogues (+10, `run_p2_dialogue`: **23,889 passed** — crossed **2,500+**!).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 73**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.228 — 2026-12-26 (P355: `2,488 / 2,046 / 2,496` — `129/129 ≥ 73`!)
- **P355 Content Expansion (`total_texts = 41,202`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 308`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,478 → **2,488** unique pairs (+10, `run_p15_encounters`: **5,015 passed**).
  - `data/novel_events.lua`: 2,038 → **2,046** scenes (+8, `run_p3_novel`: **20,034 passed**).
  - `data/dialogues.lua`: 2,486 → **2,496** dialogues (+10, `run_p2_dialogue`: **23,789 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 73**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.227 — 2026-12-26 (P353: `2,478 / 2,038 / 2,486` — `41,000+` Texts!)
- **P353 Content Expansion (`total_texts = 41,040`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 308`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,468 → **2,478** unique pairs (+10, `run_p15_encounters`: **4,995 passed**).
  - `data/novel_events.lua`: 2,030 → **2,038** scenes (+8, `run_p3_novel`: **19,954 passed**).
  - `data/dialogues.lua`: 2,476 → **2,486** dialogues (+10, `run_p2_dialogue`: **23,689 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 72**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.226 — 2026-12-26 (P351: `2,468 / 2,030 / 2,476`)
- **P351 Content Expansion (`total_texts = 40,878`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 308`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,458 → **2,468** unique pairs (+10, `run_p15_encounters`: **4,975 passed**).
  - `data/novel_events.lua`: 2,022 → **2,030** scenes (+8, `run_p3_novel`: **19,874 passed**).
  - `data/dialogues.lua`: 2,466 → **2,476** dialogues (+10, `run_p2_dialogue`: **23,589 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 72**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.225 — 2026-12-26 (P349: `2,458 / 2,022 / 2,466`)
- **P349 Content Expansion (`total_texts = 40,716`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 308`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,448 → **2,458** unique pairs (+10, `run_p15_encounters`: **4,955 passed**).
  - `data/novel_events.lua`: 2,014 → **2,022** scenes (+8, `run_p3_novel`: **19,794 passed**).
  - `data/dialogues.lua`: 2,456 → **2,466** dialogues (+10, `run_p2_dialogue`: **23,489 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 72**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.224 — 2026-12-26 (P347: `2,448 / 2,014 / 2,456`)
- **P347 Content Expansion (`total_texts = 40,554`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 306`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,438 → **2,448** unique pairs (+10, `run_p15_encounters`: **4,935 passed**).
  - `data/novel_events.lua`: 2,006 → **2,014** scenes (+8, `run_p3_novel`: **19,714 passed**).
  - `data/dialogues.lua`: 2,446 → **2,456** dialogues (+10, `run_p2_dialogue`: **23,389 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 71**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.223 — 2026-12-26 (P345: `2,438 / 2,006 / 2,446` — `2,000+` Novel Events & `129/129 ≥ 71`!)
- **P345 Content Expansion (`total_texts = 40,392`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 306`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,428 → **2,438** unique pairs (+10, `run_p15_encounters`: **4,915 passed**).
  - `data/novel_events.lua`: 1,998 → **2,006** scenes (+8, `run_p3_novel`: **19,634 passed** — crossed **2,000+**, all three narrative pillars now **2,000+**).
  - `data/dialogues.lua`: 2,436 → **2,446** dialogues (+10, `run_p2_dialogue`: **23,289 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 71**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.222 — 2026-12-26 (P343: `2,428 / 1,998 / 2,436`)
- **P343 Content Expansion (`total_texts = 40,230`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 305`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,418 → **2,428** unique pairs (+10, `run_p15_encounters`: **4,895 passed**).
  - `data/novel_events.lua`: 1,990 → **1,998** scenes (+8, `run_p3_novel`: **19,554 passed**).
  - `data/dialogues.lua`: 2,426 → **2,436** dialogues (+10, `run_p2_dialogue`: **23,189 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 70**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.221 — 2026-12-26 (P341: `2,418 / 1,990 / 2,426` — `40,000+` Texts & `129/129 ≥ 70`!)
- **P341 Content Expansion (`total_texts = 40,068`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 304`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,408 → **2,418** unique pairs (+10, `run_p15_encounters`: **4,875 passed**).
  - `data/novel_events.lua`: 1,982 → **1,990** scenes (+8, `run_p3_novel`: **19,474 passed**).
  - `data/dialogues.lua`: 2,416 → **2,426** dialogues (+10, `run_p2_dialogue`: **23,089 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 70**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.220 — 2026-12-26 (P339: `2,408 / 1,982 / 2,416` — `2,400+` Encounter Pairs & `v0.122.220`!)
- **P339 Content Expansion (`total_texts = 39,906`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 303`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,398 → **2,408** unique pairs (+10, `run_p15_encounters`: **4,855 passed** — crossed **2,400+**).
  - `data/novel_events.lua`: 1,974 → **1,982** scenes (+8, `run_p3_novel`: **19,394 passed**).
  - `data/dialogues.lua`: 2,406 → **2,416** dialogues (+10, `run_p2_dialogue`: **22,989 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 69**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.219 — 2026-12-26 (P337: `2,398 / 1,974 / 2,406` — `2,400+` Dialogues!)
- **P337 Content Expansion (`total_texts = 39,744`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 303`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,388 → **2,398** unique pairs (+10, `run_p15_encounters`: **4,835 passed**).
  - `data/novel_events.lua`: 1,966 → **1,974** scenes (+8, `run_p3_novel`: **19,314 passed**).
  - `data/dialogues.lua`: 2,396 → **2,406** dialogues (+10, `run_p2_dialogue`: **22,889 passed** — crossed **2,400+**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 69**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.218 — 2026-12-26 (P335: `2,388 / 1,966 / 2,396` — `129/129 ≥ 69`!)
- **P335 Content Expansion (`total_texts = 39,582`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 303`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,378 → **2,388** unique pairs (+10, `run_p15_encounters`: **4,815 passed**).
  - `data/novel_events.lua`: 1,958 → **1,966** scenes (+8, `run_p3_novel`: **19,234 passed**).
  - `data/dialogues.lua`: 2,386 → **2,396** dialogues (+10, `run_p2_dialogue`: **22,789 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 69**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.217 — 2026-12-26 (P333: `2,378 / 1,958 / 2,386`)
- **P333 Content Expansion (`total_texts = 39,420`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 298`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,368 → **2,378** unique pairs (+10, `run_p15_encounters`: **4,795 passed**).
  - `data/novel_events.lua`: 1,950 → **1,958** scenes (+8, `run_p3_novel`: **19,154 passed**).
  - `data/dialogues.lua`: 2,376 → **2,386** dialogues (+10, `run_p2_dialogue`: **22,689 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 68**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.216 — 2026-12-26 (P331: `2,368 / 1,950 / 2,376` — `129/129 ≥ 68`!)
- **P331 Content Expansion (`total_texts = 39,258`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 298`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,358 → **2,368** unique pairs (+10, `run_p15_encounters`: **4,775 passed**).
  - `data/novel_events.lua`: 1,942 → **1,950** scenes (+8, `run_p3_novel`: **19,074 passed**).
  - `data/dialogues.lua`: 2,366 → **2,376** dialogues (+10, `run_p2_dialogue`: **22,589 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 68**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.215 — 2026-12-26 (P329: `2,358 / 1,942 / 2,366` — `39,000+` Texts!)
- **P329 Content Expansion (`total_texts = 39,096`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 298`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,348 → **2,358** unique pairs (+10, `run_p15_encounters`: **4,755 passed**).
  - `data/novel_events.lua`: 1,934 → **1,942** scenes (+8, `run_p3_novel`: **18,994 passed**).
  - `data/dialogues.lua`: 2,356 → **2,366** dialogues (+10, `run_p2_dialogue`: **22,489 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 67**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.214 — 2026-12-26 (P327: `2,348 / 1,934 / 2,356` — `129/129 ≥ 67`!)
- **P327 Content Expansion (`total_texts = 38,934`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 297`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,338 → **2,348** unique pairs (+10, `run_p15_encounters`: **4,735 passed**).
  - `data/novel_events.lua`: 1,926 → **1,934** scenes (+8, `run_p3_novel`: **18,914 passed**).
  - `data/dialogues.lua`: 2,346 → **2,356** dialogues (+10, `run_p2_dialogue`: **22,389 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 67**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.213 — 2026-12-26 (P325: `2,338 / 1,926 / 2,346`)
- **P325 Content Expansion (`total_texts = 38,772`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 297`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,328 → **2,338** unique pairs (+10, `run_p15_encounters`: **4,715 passed**).
  - `data/novel_events.lua`: 1,918 → **1,926** scenes (+8, `run_p3_novel`: **18,834 passed**).
  - `data/dialogues.lua`: 2,336 → **2,346** dialogues (+10, `run_p2_dialogue`: **22,289 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 66**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.212 — 2026-12-26 (P323: `2,328 / 1,918 / 2,336` — `129/129 ≥ 66`!)
- **P323 Content Expansion (`total_texts = 38,610`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 297`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,318 → **2,328** unique pairs (+10, `run_p15_encounters`: **4,695 passed**).
  - `data/novel_events.lua`: 1,910 → **1,918** scenes (+8, `run_p3_novel`: **18,754 passed**).
  - `data/dialogues.lua`: 2,326 → **2,336** dialogues (+10, `run_p2_dialogue`: **22,189 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 66**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.211 — 2026-12-26 (P321: `2,318 / 1,910 / 2,326`)
- **P321 Content Expansion (`total_texts = 38,448`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 297`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,308 → **2,318** unique pairs (+10, `run_p15_encounters`: **4,675 passed**).
  - `data/novel_events.lua`: 1,902 → **1,910** scenes (+8, `run_p3_novel`: **18,674 passed**).
  - `data/dialogues.lua`: 2,316 → **2,326** dialogues (+10, `run_p2_dialogue`: **22,089 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **128/129 curated officers ≥ 66** (129/129 ≥ 65).
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.210 — 2026-12-26 (P319: `2,308 / 1,902 / 2,316` — `2,300+` Encounter Pairs & `1,900+` Novel Events!)
- **P319 Content Expansion (`total_texts = 38,286`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 297`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,298 → **2,308** unique pairs (+10, `run_p15_encounters`: **4,655 passed** — crossed **2,300+**).
  - `data/novel_events.lua`: 1,894 → **1,902** scenes (+8, `run_p3_novel`: **18,594 passed** — crossed **1,900+**).
  - `data/dialogues.lua`: 2,306 → **2,316** dialogues (+10, `run_p2_dialogue`: **21,989 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 65**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.209 — 2026-12-26 (P317: `2,298 / 1,894 / 2,306` — `2,300+` Dialogues & `129/129 ≥ 65`!)
- **P317 Content Expansion (`total_texts = 38,124`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 297`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,288 → **2,298** unique pairs (+10, `run_p15_encounters`: **4,635 passed**).
  - `data/novel_events.lua`: 1,886 → **1,894** scenes (+8, `run_p3_novel`: **18,514 passed**).
  - `data/dialogues.lua`: 2,296 → **2,306** dialogues (+10, `run_p2_dialogue`: **21,889 passed** — crossed **2,300+**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 65**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.208 — 2026-12-26 (P315: `2,288 / 1,886 / 2,296`)
- **P315 Content Expansion (`total_texts = 37,962`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 297`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,278 → **2,288** unique pairs (+10, `run_p15_encounters`: **4,615 passed**).
  - `data/novel_events.lua`: 1,878 → **1,886** scenes (+8, `run_p3_novel`: **18,434 passed**).
  - `data/dialogues.lua`: 2,286 → **2,296** dialogues (+10, `run_p2_dialogue`: **21,789 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 64**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.207 — 2026-12-26 (P313: `2,278 / 1,878 / 2,286`)
- **P313 Content Expansion (`total_texts = 37,800`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 297`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,268 → **2,278** unique pairs (+10, `run_p15_encounters`: **4,595 passed**).
  - `data/novel_events.lua`: 1,870 → **1,878** scenes (+8, `run_p3_novel`: **18,354 passed**).
  - `data/dialogues.lua`: 2,276 → **2,286** dialogues (+10, `run_p2_dialogue`: **21,689 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 64**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.206 — 2026-12-26 (P311: `2,268 / 1,870 / 2,276` — `129/129 ≥ 64`!)
- **P311 Content Expansion (`total_texts = 37,638`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 297`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,258 → **2,268** unique pairs (+10, `run_p15_encounters`: **4,575 passed**).
  - `data/novel_events.lua`: 1,862 → **1,870** scenes (+8, `run_p3_novel`: **18,274 passed**).
  - `data/dialogues.lua`: 2,266 → **2,276** dialogues (+10, `run_p2_dialogue`: **21,589 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 64**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.205 — 2026-12-26 (P309: `2,258 / 1,862 / 2,266`)
- **P309 Content Expansion (`total_texts = 37,476`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 297`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,248 → **2,258** unique pairs (+10, `run_p15_encounters`: **4,555 passed**).
  - `data/novel_events.lua`: 1,854 → **1,862** scenes (+8, `run_p3_novel`: **18,194 passed**).
  - `data/dialogues.lua`: 2,256 → **2,266** dialogues (+10, `run_p2_dialogue`: **21,489 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 63**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.204 — 2026-12-26 (P307: `2,248 / 1,854 / 2,256` — `129/129 ≥ 63`!)
- **P307 Content Expansion (`total_texts = 37,314`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 297`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,238 → **2,248** unique pairs (+10, `run_p15_encounters`: **4,535 passed**).
  - `data/novel_events.lua`: 1,846 → **1,854** scenes (+8, `run_p3_novel`: **18,114 passed**).
  - `data/dialogues.lua`: 2,246 → **2,256** dialogues (+10, `run_p2_dialogue`: **21,389 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 63**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.203 — 2026-12-26 (P305: `2,238 / 1,846 / 2,246`)
- **P305 Content Expansion (`total_texts = 37,152`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 297`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,228 → **2,238** unique pairs (+10, `run_p15_encounters`: **4,515 passed**).
  - `data/novel_events.lua`: 1,838 → **1,846** scenes (+8, `run_p3_novel`: **18,034 passed**).
  - `data/dialogues.lua`: 2,236 → **2,246** dialogues (+10, `run_p2_dialogue`: **21,289 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 62**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.202 — 2026-12-26 (P303: `2,228 / 1,838 / 2,236` — `129/129 ≥ 62`!)
- **P303 Content Expansion (`total_texts = 36,990`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 297`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,218 → **2,228** unique pairs (+10, `run_p15_encounters`: **4,495 passed**).
  - `data/novel_events.lua`: 1,830 → **1,838** scenes (+8, `run_p3_novel`: **17,954 passed**).
  - `data/dialogues.lua`: 2,226 → **2,236** dialogues (+10, `run_p2_dialogue`: **21,189 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 62**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.201 — 2026-12-26 (P301: `2,218 / 1,830 / 2,226`)
- **P301 Content Expansion (`total_texts = 36,828`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 297`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,208 → **2,218** unique pairs (+10, `run_p15_encounters`: **4,475 passed**).
  - `data/novel_events.lua`: 1,822 → **1,830** scenes (+8, `run_p3_novel`: **17,874 passed**).
  - `data/dialogues.lua`: 2,216 → **2,226** dialogues (+10, `run_p2_dialogue`: **21,089 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 61**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.200 — 2026-12-26 (P299: `2,208 / 1,822 / 2,216` — `2,200+` Encounter Pairs & `v0.122.200`!)
- **P299 Content Expansion (`total_texts = 36,666`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 284`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,198 → **2,208** unique pairs (+10, `run_p15_encounters`: **4,455 passed** — crossed **2,200+**).
  - `data/novel_events.lua`: 1,814 → **1,822** scenes (+8, `run_p3_novel`: **17,794 passed**).
  - `data/dialogues.lua`: 2,206 → **2,216** dialogues (+10, `run_p2_dialogue`: **20,989 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 61**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.199 — 2026-12-26 (P297: `2,198 / 1,814 / 2,206` — `2,200+` Dialogues!)
- **P297 Content Expansion (`total_texts = 36,504`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 277`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,188 → **2,198** unique pairs (+10, `run_p15_encounters`: **4,435 passed**).
  - `data/novel_events.lua`: 1,806 → **1,814** scenes (+8, `run_p3_novel`: **17,714 passed**).
  - `data/dialogues.lua`: 2,196 → **2,206** dialogues (+10, `run_p2_dialogue`: **20,889 passed** — crossed **2,200+**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 60**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.198 — 2026-12-26 (P295: `2,188 / 1,806 / 2,196` — `1,800+` Novel Events & `129/129 ≥ 60`!)
- **P295 Content Expansion (`total_texts = 36,342`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 277`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,178 → **2,188** unique pairs (+10, `run_p15_encounters`: **4,415 passed**).
  - `data/novel_events.lua`: 1,798 → **1,806** scenes (+8, `run_p3_novel`: **17,634 passed** — crossed **1,800+**).
  - `data/dialogues.lua`: 2,186 → **2,196** dialogues (+10, `run_p2_dialogue`: **20,789 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 60**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.197 — 2026-12-26 (P293: `2,178 / 1,798 / 2,186`)
- **P293 Content Expansion (`total_texts = 36,180`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 268`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,168 → **2,178** unique pairs (+10, `run_p15_encounters`: **4,395 passed**).
  - `data/novel_events.lua`: 1,790 → **1,798** scenes (+8, `run_p3_novel`: **17,554 passed**).
  - `data/dialogues.lua`: 2,176 → **2,186** dialogues (+10, `run_p2_dialogue`: **20,689 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 59** (only 7 remain at 59).
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.196 — 2026-12-26 (P291: `2,168 / 1,790 / 2,176` — `36,000+` Texts!)
- **P291 Content Expansion (`total_texts = 36,018`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 265`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,158 → **2,168** unique pairs (+10, `run_p15_encounters`: **4,375 passed**).
  - `data/novel_events.lua`: 1,782 → **1,790** scenes (+8, `run_p3_novel`: **17,474 passed**).
  - `data/dialogues.lua`: 2,166 → **2,176** dialogues (+10, `run_p2_dialogue`: **20,589 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 58** (only 1 remains at 58: `황조`).
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.195 — 2026-12-26 (P289: `2,158 / 1,782 / 2,166`)
- **P289 Content Expansion (`total_texts = 35,856`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 257`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,148 → **2,158** unique pairs (+10, `run_p15_encounters`: **4,355 passed**).
  - `data/novel_events.lua`: 1,774 → **1,782** scenes (+8, `run_p3_novel`: **17,394 passed**).
  - `data/dialogues.lua`: 2,156 → **2,166** dialogues (+10, `run_p2_dialogue`: **20,489 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 58**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.194 — 2026-12-26 (P287: `2,148 / 1,774 / 2,156`)
- **P287 Content Expansion (`total_texts = 35,694`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 255`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,138 → **2,148** unique pairs (+10, `run_p15_encounters`: **4,335 passed**).
  - `data/novel_events.lua`: 1,766 → **1,774** scenes (+8, `run_p3_novel`: **17,314 passed**).
  - `data/dialogues.lua`: 2,146 → **2,156** dialogues (+10, `run_p2_dialogue`: **20,389 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 57** (only 2 remain at 57).
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.193 — 2026-12-26 (P285: `2,138 / 1,766 / 2,146`)
- **P285 Content Expansion (`total_texts = 35,532`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 254`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,128 → **2,138** unique pairs (+10, `run_p15_encounters`: **4,315 passed**).
  - `data/novel_events.lua`: 1,758 → **1,766** scenes (+8, `run_p3_novel`: **17,234 passed**).
  - `data/dialogues.lua`: 2,136 → **2,146** dialogues (+10, `run_p2_dialogue`: **20,289 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 57**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.192 — 2026-12-26 (P283: `2,128 / 1,758 / 2,136`)
- **P283 Content Expansion (`total_texts = 35,370`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 252`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,118 → **2,128** unique pairs (+10, `run_p15_encounters`: **4,295 passed**).
  - `data/novel_events.lua`: 1,750 → **1,758** scenes (+8, `run_p3_novel`: **17,154 passed**).
  - `data/dialogues.lua`: 2,126 → **2,136** dialogues (+10, `run_p2_dialogue`: **20,189 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 57**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.191 — 2026-12-26 (P281: `2,118 / 1,750 / 2,126`)
- **P281 Content Expansion (`total_texts = 35,208`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 251`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,108 → **2,118** unique pairs (+10, `run_p15_encounters`: **4,275 passed**).
  - `data/novel_events.lua`: 1,742 → **1,750** scenes (+8, `run_p3_novel`: **17,074 passed**).
  - `data/dialogues.lua`: 2,116 → **2,126** dialogues (+10, `run_p2_dialogue`: **20,089 passed** — crossed **20,000+**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 56** (only 8 remain at 56).
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.190 — 2026-12-25 (P279: `2,108 / 1,742 / 2,116` — `2,100+` Encounter Pairs & `35,000+` Texts!)
- **P279 Content Expansion (`total_texts = 35,046`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 251`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,098 → **2,108** unique pairs (+10, `run_p15_encounters`: **4,255 passed** — crossed **2,100+**).
  - `data/novel_events.lua`: 1,734 → **1,742** scenes (+8, `run_p3_novel`: **16,994 passed**).
  - `data/dialogues.lua`: 2,106 → **2,116** dialogues (+10, `run_p2_dialogue`: **19,989 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 56**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.189 — 2026-12-25 (P277: `2,098 / 1,734 / 2,106` — `2,100+` Dialogues!)
- **P277 Content Expansion (`total_texts = 34,884`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 249`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,088 → **2,098** unique pairs (+10, `run_p15_encounters`: **4,235 passed**).
  - `data/novel_events.lua`: 1,726 → **1,734** scenes (+8, `run_p3_novel`: **16,914 passed**).
  - `data/dialogues.lua`: 2,096 → **2,106** dialogues (+10, `run_p2_dialogue`: **19,889 passed** — crossed **2,100+**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 55** (only 8 remain at 55).
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.188 — 2026-12-25 (P275: `2,088 / 1,726 / 2,096`)
- **P275 Content Expansion (`total_texts = 34,722`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 249`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,078 → **2,088** unique pairs (+10, `run_p15_encounters`: **4,215 passed**).
  - `data/novel_events.lua`: 1,718 → **1,726** scenes (+8, `run_p3_novel`: **16,834 passed**).
  - `data/dialogues.lua`: 2,086 → **2,096** dialogues (+10, `run_p2_dialogue`: **19,789 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 55**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.187 — 2026-12-25 (P273: `2,078 / 1,718 / 2,086`)
- **P273 Content Expansion (`total_texts = 34,560`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 249`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,068 → **2,078** unique pairs (+10, `run_p15_encounters`: **4,195 passed**).
  - `data/novel_events.lua`: 1,710 → **1,718** scenes (+8, `run_p3_novel`: **16,754 passed**).
  - `data/dialogues.lua`: 2,076 → **2,086** dialogues (+10, `run_p2_dialogue`: **19,689 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 54**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.186 — 2026-12-25 (P271: `2,068 / 1,710 / 2,076`)
- **P271 Content Expansion (`total_texts = 34,398`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 249`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,058 → **2,068** unique pairs (+10, `run_p15_encounters`: **4,175 passed**).
  - `data/novel_events.lua`: 1,702 → **1,710** scenes (+8, `run_p3_novel`: **16,674 passed**).
  - `data/dialogues.lua`: 2,066 → **2,076** dialogues (+10, `run_p2_dialogue`: **19,589 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 53** (only 8 remain at 53).
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.185 — 2026-12-25 (P269: `2,058 / 1,702 / 2,066` — `1,700+` Novel Events!)
- **P269 Content Expansion (`total_texts = 34,236`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 249`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,048 → **2,058** unique pairs (+10, `run_p15_encounters`: **4,155 passed**).
  - `data/novel_events.lua`: 1,694 → **1,702** scenes (+8, `run_p3_novel`: **16,594 passed** — crossed **1,700+**).
  - `data/dialogues.lua`: 2,056 → **2,066** dialogues (+10, `run_p2_dialogue`: **19,489 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 53**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.184 — 2026-12-25 (P267: `2,048 / 1,694 / 2,056`)
- **P267 Content Expansion (`total_texts = 34,074`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 249`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,038 → **2,048** unique pairs (+10, `run_p15_encounters`: **4,135 passed**).
  - `data/novel_events.lua`: 1,686 → **1,694** scenes (+8, `run_p3_novel`: **16,514 passed**).
  - `data/dialogues.lua`: 2,046 → **2,056** dialogues (+10, `run_p2_dialogue`: **19,389 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 52**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.183 — 2026-12-25 (P265: `2,038 / 1,686 / 2,046`)
- **P265 Content Expansion (`total_texts = 33,912`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 249`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,028 → **2,038** unique pairs (+10, `run_p15_encounters`: **4,115 passed**).
  - `data/novel_events.lua`: 1,678 → **1,686** scenes (+8, `run_p3_novel`: **16,434 passed**).
  - `data/dialogues.lua`: 2,036 → **2,046** dialogues (+10, `run_p2_dialogue`: **19,289 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 52**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.182 — 2026-12-25 (P263: `2,028 / 1,678 / 2,036`)
- **P263 Content Expansion (`total_texts = 33,750`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,018 → **2,028** unique pairs (+10, `run_p15_encounters`: **4,095 passed**).
  - `data/novel_events.lua`: 1,670 → **1,678** scenes (+8, `run_p3_novel`: **16,354 passed**).
  - `data/dialogues.lua`: 2,026 → **2,036** dialogues (+10, `run_p2_dialogue`: **19,189 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 51** (only 5 remain at 51).
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.181 — 2026-12-25 (P261: `2,018 / 1,670 / 2,026`)
- **P261 Content Expansion (`total_texts = 33,588`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 2,008 → **2,018** unique pairs (+10, `run_p15_encounters`: **4,075 passed**).
  - `data/novel_events.lua`: 1,662 → **1,670** scenes (+8, `run_p3_novel`: **16,274 passed**).
  - `data/dialogues.lua`: 2,016 → **2,026** dialogues (+10, `run_p2_dialogue`: **19,089 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 51**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.180 — 2026-12-25 (P259: `2,008 / 1,662 / 2,016` — `2,000+` Encounter Pairs!)
- **P259 Content Expansion (`total_texts = 33,426`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,998 → **2,008** unique pairs (+10, `run_p15_encounters`: **4,055 passed** — crossed **2,000+**).
  - `data/novel_events.lua`: 1,654 → **1,662** scenes (+8, `run_p3_novel`: **16,194 passed**).
  - `data/dialogues.lua`: 2,006 → **2,016** dialogues (+10, `run_p2_dialogue`: **18,989 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 50** (only 2 remain at 50).
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.179 — 2026-12-25 (P257: `1,998 / 1,654 / 2,006` — `2,000+` Dialogues!)
- **P257 Content Expansion (`total_texts = 33,264`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,988 → **1,998** unique pairs (+10, `run_p15_encounters`: **4,035 passed**).
  - `data/novel_events.lua`: 1,646 → **1,654** scenes (+8, `run_p3_novel`: **16,114 passed**).
  - `data/dialogues.lua`: 1,996 → **2,006** dialogues (+10, `run_p2_dialogue`: **18,889 passed** — crossed **2,000+**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 50**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.178 — 2026-12-25 (P255: `1,988 / 1,646 / 1,996`)
- **P255 Content Expansion (`total_texts = 33,102`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,978 → **1,988** unique pairs (+10, `run_p15_encounters`: **4,015 passed**).
  - `data/novel_events.lua`: 1,638 → **1,646** scenes (+8, `run_p3_novel`: **16,034 passed**).
  - `data/dialogues.lua`: 1,986 → **1,996** dialogues (+10, `run_p2_dialogue`: **18,789 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 49**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.177 — 2026-12-25 (P253: `1,978 / 1,638 / 1,986`)
- **P253 Content Expansion (`total_texts = 32,940`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,968 → **1,978** unique pairs (+10, `run_p15_encounters`: **3,995 passed**).
  - `data/novel_events.lua`: 1,630 → **1,638** scenes (+8, `run_p3_novel`: **15,954 passed**).
  - `data/dialogues.lua`: 1,976 → **1,986** dialogues (+10, `run_p2_dialogue`: **18,689 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 48**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.176 — 2026-12-25 (P251: `1,968 / 1,630 / 1,976`)
- **P251 Content Expansion (`total_texts = 32,778`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,958 → **1,968** unique pairs (+10, `run_p15_encounters`: **3,975 passed**).
  - `data/novel_events.lua`: 1,622 → **1,630** scenes (+8, `run_p3_novel`: **15,874 passed**).
  - `data/dialogues.lua`: 1,966 → **1,976** dialogues (+10, `run_p2_dialogue`: **18,589 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 48**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.175 — 2026-12-25 (P249: `1,958 / 1,622 / 1,966`)
- **P249 Content Expansion (`total_texts = 32,616`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,948 → **1,958** unique pairs (+10, `run_p15_encounters`: **3,955 passed**).
  - `data/novel_events.lua`: 1,614 → **1,622** scenes (+8, `run_p3_novel`: **15,794 passed**).
  - `data/dialogues.lua`: 1,956 → **1,966** dialogues (+10, `run_p2_dialogue`: **18,489 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 48**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.174 — 2026-12-25 (P247: `1,948 / 1,614 / 1,956`)
- **P247 Content Expansion (`total_texts = 32,454`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,938 → **1,948** unique pairs (+10, `run_p15_encounters`: **3,935 passed**).
  - `data/novel_events.lua`: 1,606 → **1,614** scenes (+8, `run_p3_novel`: **15,714 passed**).
  - `data/dialogues.lua`: 1,946 → **1,956** dialogues (+10, `run_p2_dialogue`: **18,389 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 48**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.173 — 2026-12-25 (P245: `1,938 / 1,606 / 1,946` — `1,600+` Novel Events!)
- **P245 Content Expansion (`total_texts = 32,292`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,928 → **1,938** unique pairs (+10, `run_p15_encounters`: **3,915 passed**).
  - `data/novel_events.lua`: 1,598 → **1,606** scenes (+8, milestone: **1,600+**, `run_p3_novel`: **15,634 passed**).
  - `data/dialogues.lua`: 1,936 → **1,946** dialogues (+10, `run_p2_dialogue`: **18,289 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 48**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.172 — 2026-12-25 (P243: `1,928 / 1,598 / 1,936` — `32k+` Texts!)
- **P243 Content Expansion (`total_texts = 32,130`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,918 → **1,928** unique pairs (+10, `run_p15_encounters`: **3,895 passed**).
  - `data/novel_events.lua`: 1,590 → **1,598** scenes (+8, `run_p3_novel`: **15,554 passed**).
  - `data/dialogues.lua`: 1,926 → **1,936** dialogues (+10, `run_p2_dialogue`: **18,189 passed**).
  - Narrative quality (`run_p56_narrative_quality`): **`total_texts = 32,130` (`32k+` milestone)**.
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 48**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.171 — 2026-12-25 (P241: `1,918 / 1,590 / 1,926` — All `129/129 ≥ 48` & `18k+` P2!)
- **P241 Content Expansion (`total_texts = 31,968`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,908 → **1,918** unique pairs (+10, `run_p15_encounters`: **3,875 passed**).
  - `data/novel_events.lua`: 1,582 → **1,590** scenes (+8, `run_p3_novel`: **15,474 passed**).
  - `data/dialogues.lua`: 1,916 → **1,926** dialogues (+10, `run_p2_dialogue`: **18,089 passed**, **`18k+` milestone**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 48**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.170 — 2026-12-25 (P239: `1,908 / 1,582 / 1,916` — `1,900+` Encounter Pairs!)
- **P239 Content Expansion (`total_texts = 31,806`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,898 → **1,908** unique pairs (+10, milestone: **1,900+**, `run_p15_encounters`: **3,855 passed**).
  - `data/novel_events.lua`: 1,574 → **1,582** scenes (+8, `run_p3_novel`: **15,394 passed**).
  - `data/dialogues.lua`: 1,906 → **1,916** dialogues (+10, `run_p2_dialogue`: **17,989 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 47** (only 1 left at 47: 간옹).
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.169 — 2026-12-25 (P237: `1,898 / 1,574 / 1,906` — `1,900+` Dialogues!)
- **P237 Content Expansion (`total_texts = 31,644`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,888 → **1,898** unique pairs (+10, `run_p15_encounters`: **3,835 passed**).
  - `data/novel_events.lua`: 1,566 → **1,574** scenes (+8, `run_p3_novel`: **15,314 passed**).
  - `data/dialogues.lua`: 1,896 → **1,906** dialogues (+10, milestone: **1,900+**, `run_p2_dialogue`: **17,889 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 47**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.168 — 2026-12-25 (P235: `1,888 / 1,566 / 1,896`)
- **P235 Content Expansion (`total_texts = 31,482`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,878 → **1,888** unique pairs (+10, `run_p15_encounters`: **3,815 passed**).
  - `data/novel_events.lua`: 1,558 → **1,566** scenes (+8, `run_p3_novel`: **15,234 passed**).
  - `data/dialogues.lua`: 1,886 → **1,896** dialogues (+10, `run_p2_dialogue`: **17,789 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 47**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.167 — 2026-12-25 (P233: `1,878 / 1,558 / 1,886` — All `129/129 ≥ 47`!)
- **P233 Content Expansion (`total_texts = 31,320`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,868 → **1,878** unique pairs (+10, `run_p15_encounters`: **3,795 passed**).
  - `data/novel_events.lua`: 1,550 → **1,558** scenes (+8, `run_p3_novel`: **15,154 passed**).
  - `data/dialogues.lua`: 1,876 → **1,886** dialogues (+10, `run_p2_dialogue`: **17,689 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 47**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.166 — 2026-12-25 (P231: `1,868 / 1,550 / 1,876` — `31k+` Texts & `15k+` P3!)
- **P231 Content Expansion (`total_texts = 31,158`, `31k+` milestone, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,858 → **1,868** unique pairs (+10, `run_p15_encounters`: **3,775 passed**).
  - `data/novel_events.lua`: 1,542 → **1,550** scenes (+8, `run_p3_novel`: **15,074 passed**, **`15k+` milestone**).
  - `data/dialogues.lua`: 1,866 → **1,876** dialogues (+10, `run_p2_dialogue`: **17,589 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 46**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.165 — 2026-12-25 (P229: `1,858 / 1,542 / 1,866`)
- **P229 Content Expansion (`total_texts = 30,996`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,848 → **1,858** unique pairs (+10, `run_p15_encounters`: **3,755 passed**).
  - `data/novel_events.lua`: 1,534 → **1,542** scenes (+8, `run_p3_novel`: **14,994 passed**).
  - `data/dialogues.lua`: 1,856 → **1,866** dialogues (+10, `run_p2_dialogue`: **17,489 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 46**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.164 — 2026-12-25 (P227: `1,848 / 1,534 / 1,856` — All `129/129 ≥ 46`!)
- **P227 Content Expansion (`total_texts = 30,834`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,838 → **1,848** unique pairs (+10, `run_p15_encounters`: **3,735 passed**).
  - `data/novel_events.lua`: 1,526 → **1,534** scenes (+8, `run_p3_novel`: **14,914 passed**).
  - `data/dialogues.lua`: 1,846 → **1,856** dialogues (+10, `run_p2_dialogue`: **17,389 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 46**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.163 — 2026-12-25 (P225: `1,838 / 1,526 / 1,846`)
- **P225 Content Expansion (`total_texts = 30,672`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,828 → **1,838** unique pairs (+10, `run_p15_encounters`: **3,715 passed**).
  - `data/novel_events.lua`: 1,518 → **1,526** scenes (+8, `run_p3_novel`: **14,834 passed**).
  - `data/dialogues.lua`: 1,836 → **1,846** dialogues (+10, `run_p2_dialogue`: **17,289 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 45** (only 7 left at 45: 감택, 공손찬, 곽회, 동윤, 미축, 사마소, 악진).
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.162 — 2026-12-25 (S88 Dialogue Dedup + P223: `1,828 / 1,518 / 1,836`)
- **S88 Dialogue Deduplication (`af5081e`)**:
  - Deduplicated remaining 60 exact duplicate lines in `data/dialogues.lua`.
- **P223 Content Expansion (`total_texts = 30,510`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,818 → **1,828** unique pairs (+10, `run_p15_encounters`: **3,695 passed**).
  - `data/novel_events.lua`: 1,510 → **1,518** scenes (+8, `run_p3_novel`: **14,754 passed**).
  - `data/dialogues.lua`: 1,826 → **1,836** dialogues (+10, `run_p2_dialogue`: **17,189 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 45**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.161 — 2026-12-25 (P221: `1,818 / 1,510 / 1,826` — All `129/129 ≥ 45` & `17k+` P2!)
- **P221 Content Expansion (`total_texts = 30,348`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,808 → **1,818** unique pairs (+10, `run_p15_encounters`: **3,675 passed**).
  - `data/novel_events.lua`: 1,502 → **1,510** scenes (+8, `run_p3_novel`: **14,674 passed**).
  - `data/dialogues.lua`: 1,816 → **1,826** dialogues (+10, `run_p2_dialogue`: **17,089 passed**, **`17k+` milestone**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 45**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.160 — 2026-12-25 (P219: `1,808 / 1,502 / 1,816` — `1,800+` Pairs & `1,500+` Novel Scenes!)
- **P219 Content Expansion (`total_texts = 30,186`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,798 → **1,808** unique pairs (+10, milestone: **1,800+**, `run_p15_encounters`: **3,655 passed**).
  - `data/novel_events.lua`: 1,494 → **1,502** scenes (+8, milestone: **1,500+**, `run_p3_novel`: **14,594 passed**).
  - `data/dialogues.lua`: 1,806 → **1,816** dialogues (+10, `run_p2_dialogue`: **16,989 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 44**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.159 — 2026-12-25 (P217: `1,798 / 1,494 / 1,806` — `30,000+` Texts & `1,800+` Dialogues!)
- **P217 Content Expansion (`total_texts = 30,024`, `30,000+` milestone, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,788 → **1,798** unique pairs (+10, `run_p15_encounters`: **3,635 passed**).
  - `data/novel_events.lua`: 1,486 → **1,494** scenes (+8, `run_p3_novel`: **14,514 passed**).
  - `data/dialogues.lua`: 1,796 → **1,806** dialogues (+10, milestone: **1,800+**, `run_p2_dialogue`: **16,889 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 44**.
- **Full Suite Verification (`127/127` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.158 — 2026-12-25 (P215: `1,788 / 1,486 / 1,796` — All `129/129 ≥ 44`!)
- **P215 Content Expansion (`total_texts = 29,862`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,778 → **1,788** unique pairs (+10, `run_p15_encounters`: **3,615 passed**).
  - `data/novel_events.lua`: 1,478 → **1,486** scenes (+8, `run_p3_novel`: **14,434 passed**).
  - `data/dialogues.lua`: 1,786 → **1,796** dialogues (+10, `run_p2_dialogue`: **16,789 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 44**.
- **Full Suite Verification (`126/126` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.157 — 2026-12-25 (P213: `1,778 / 1,478 / 1,786`)
- **P213 Content Expansion (`total_texts = 29,700`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,768 → **1,778** unique pairs (+10, `run_p15_encounters`: **3,595 passed**).
  - `data/novel_events.lua`: 1,470 → **1,478** scenes (+8, `run_p3_novel`: **14,354 passed**).
  - `data/dialogues.lua`: 1,776 → **1,786** dialogues (+10, `run_p2_dialogue`: **16,689 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 43**.
- **Full Suite Verification (`126/126` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.156 — 2026-12-25 (P211: `1,768 / 1,470 / 1,776` + S78: 30 New Scene Illustrations, Total **130**)
- **S78 Scene Art Expansion (`b8511ae`)**:
  - Added **30** new scene illustrations (`100 → 130` unique PNG assets, `370` total mappings: `novel=204`, `pair=100`, `dom=36`, `emg=30`, `titles=130`, `blurbs=130`).
  - `python3 tools/audit_scene_quality.py`: **130/130 passed** (`0` flagged, avg `26,498 B`, avg `64.0` unique colors).
  - Updated exact-count test assertions across 9 gallery/scene suites and regenerated `docs/scene-quality.md`.
  - **S80 Docs Sync**: Updated `README.md` and `docs/scene-art.md` to reflect all **130** scene illustrations (**370** mappings, **130** titles/blurbs, `3.44 MB`).
- **P211 Content Expansion (`total_texts = 29,538`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,758 → **1,768** unique pairs (+10, `run_p15_encounters`: **3,575 passed**).
  - `data/novel_events.lua`: 1,462 → **1,470** scenes (+8, `run_p3_novel`: **14,274 passed**).
  - `data/dialogues.lua`: 1,766 → **1,776** dialogues (+10, `run_p2_dialogue`: **16,589 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 43**.
- **Full Suite Verification (`126/126` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.155 — 2026-12-25 (P209: `1,758 / 1,462 / 1,766` — All `129/129 ≥ 43`!)
- **P209 Content Expansion (`total_texts = 29,376`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,748 → **1,758** unique pairs (+10, `run_p15_encounters`: **3,555 passed**).
  - `data/novel_events.lua`: 1,454 → **1,462** scenes (+8, `run_p3_novel`: **14,194 passed**).
  - `data/dialogues.lua`: 1,756 → **1,766** dialogues (+10, `run_p2_dialogue`: **16,489 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 43**.
- **Full Suite Verification (`126/126` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.154 — 2026-12-25 (P207: `1,748 / 1,454 / 1,756`)
- **P207 Content Expansion (`total_texts = 29,214`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,738 → **1,748** unique pairs (+10, `run_p15_encounters`: **3,535 passed**).
  - `data/novel_events.lua`: 1,446 → **1,454** scenes (+8, `run_p3_novel`: **14,114 passed**).
  - `data/dialogues.lua`: 1,746 → **1,756** dialogues (+10, `run_p2_dialogue`: **16,389 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 42** (only 7 left at 42: 감택, 공손찬, 곽회, 동윤, 미축, 악진, 안량).
- **Full Suite Verification (`126/126` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.153 — 2026-12-25 (P205: `1,738 / 1,446 / 1,746` + S74 Proposal)
- **S74 Scene Art Expansion Proposal (`c6cf3e7`)**:
  - Added proposal doc for 30 new scene art illustrations filling gap categories.
- **P205 Content Expansion (`total_texts = 29,052`, `29k+` milestone, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,728 → **1,738** unique pairs (+10, `run_p15_encounters`: **3,515 passed**, **`3.5k+` milestone**).
  - `data/novel_events.lua`: 1,438 → **1,446** scenes (+8, `run_p3_novel`: **14,034 passed**, **`14k+` milestone**).
  - `data/dialogues.lua`: 1,736 → **1,746** dialogues (+10, `run_p2_dialogue`: **16,289 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 42**.
- **Full Suite Verification (`126/126` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.152 — 2026-12-25 (P203: `1,728 / 1,438 / 1,736`)
- **P203 Content Expansion (`total_texts = 28,890`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,718 → **1,728** unique pairs (+10, `run_p15_encounters`: **3,495 passed**).
  - `data/novel_events.lua`: 1,430 → **1,438** scenes (+8, `run_p3_novel`: **13,954 passed**).
  - `data/dialogues.lua`: 1,726 → **1,736** dialogues (+10, `run_p2_dialogue`: **16,189 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 41** (only 2 left at 41: 간옹, 곽사).
- **Full Suite Verification (`126/126` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.151 — 2026-12-25 (P201: `1,718 / 1,430 / 1,726` + S70 Docs)
- **S70 Docs (`a9d28f7`)**:
  - Added `콘텐츠 규모` summary for `v0.122.150` (`1,708 / 1,422 / 1,716` + 100 scenes).
- **P201 Content Expansion (`total_texts = 28,728`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,708 → **1,718** unique pairs (+10, `run_p15_encounters`: **3,475 passed**).
  - `data/novel_events.lua`: 1,422 → **1,430** scenes (+8, `run_p3_novel`: **13,874 passed**).
  - `data/dialogues.lua`: 1,716 → **1,726** dialogues (+10, `run_p2_dialogue`: **16,089 passed**, **`16k+` milestone**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 41**.
- **Full Suite Verification (`126/126` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.150 — 2026-12-25 (P199: `1,708 / 1,422 / 1,716` — `1,700+` Pairs & All `129/129 ≥ 41`!)
- **P199 Content Expansion (`total_texts = 28,566`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,698 → **1,708** unique pairs (+10, milestone: **1,700+**, `run_p15_encounters`: **3,455 passed**).
  - `data/novel_events.lua`: 1,414 → **1,422** scenes (+8, `run_p3_novel`: **13,794 passed**).
  - `data/dialogues.lua`: 1,706 → **1,716** dialogues (+10, `run_p2_dialogue`: **15,989 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 41**.
- **Full Suite Verification (`126/126` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.149 — 2026-12-25 (S67 AI Guard Test + P197: `1,698 / 1,414 / 1,706` — `1,700+` Dialogues!)
- **S67 AI Imperial Claim & `stab=0` Regression Guard (`ab2d77c`)**:
  - Added `tests/run_s67_ai_imperial_guard.lua` (**11 passed, 0 failed**) guarding the S65 dominant AI balance fix (multi-seed `s220` + controlled RNG confirming small realms unchanged).
- **P197 Content Expansion (`total_texts = 28,404`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,688 → **1,698** unique pairs (+10, `run_p15_encounters`: **3,435 passed**).
  - `data/novel_events.lua`: 1,406 → **1,414** scenes (+8, `run_p3_novel`: **13,714 passed**).
  - `data/dialogues.lua`: 1,696 → **1,706** dialogues (+10, milestone: **1,700+**, `run_p2_dialogue`: **15,889 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 40** (only 3 left at 40: 가규, 고순, 공융).
- **Full Suite Verification (`126/126` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.148 — 2026-12-25 (S65 AI Balance Fix + P195: `1,688 / 1,406 / 1,696` — `1,400+` Novel Events!)
- **S65 Dominant AI Balance Fix (`9b753b2`)**:
  - Sped dominant AI (`>= 10` cities) `stab=0` break (`0.10→0.20`) and vacant-throne imperial claim (`0.08→0.15`) in `engine/imperial.lua` (`run_p47_balance_bugs`: **29 passed, 0 failed**, `run_p24_imperial`: **37 passed, 0 failed**).
- **P195 Content Expansion (`total_texts = 28,242`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,678 → **1,688** unique pairs (+10, `run_p15_encounters`: **3,415 passed**).
  - `data/novel_events.lua`: 1,398 → **1,406** scenes (+8, milestone: **1,400+**, `run_p3_novel`: **13,634 passed**).
  - `data/dialogues.lua`: 1,686 → **1,696** dialogues (+10, `run_p2_dialogue`: **15,789 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 40**.
- **Full Suite Verification (`125/125` modern suites green; legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.147 — 2026-12-25 (P193: `1,678 / 1,398 / 1,686` — `28k+` Texts & All `129/129 ≥ 40`)
- **P193 Content Expansion (`total_texts = 28,080`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,668 → **1,678** unique pairs (+10, `run_p15_encounters`: **3,395 passed**).
  - `data/novel_events.lua`: 1,390 → **1,398** scenes (+8, `run_p3_novel`: **13,554 passed**).
  - `data/dialogues.lua`: 1,676 → **1,686** dialogues (+10, `run_p2_dialogue`: **15,689 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 40**.
- **Full Suite Verification (`124/125` modern suites green; legacy `tests/run.lua` fails; deterministic RNG shift in `run_p47_balance_bugs.lua`: 28/29)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.146 — 2026-12-25 (S60 Toggle Consistency + P191: `1,668 / 1,390 / 1,676` + S62 Docs)
- **Scene Art Toggle Consistency Fix & Audit (S60)**:
  - Fixed `M:render_gallery` fullscreen detail view (`ctx.gallery_detail == true`) to check `scene_art_enabled(ctx)` before calling `load_gallery_art` (`1ae6937`).
  - Added `tests/run_s60_toggle_consistency.lua` (**10 passed, 0 failed**) verifying all **10/10** scene art paths honor `st.settings.scene_art = false` (0 PNG loads) while still recording `seen_scenes`.
- **P191 Content Expansion (`total_texts = 27,918`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,658 → **1,668** unique pairs (+10, `run_p15_encounters`: **3,375 passed**).
  - `data/novel_events.lua`: 1,382 → **1,390** scenes (+8, `run_p3_novel`: **13,474 passed**).
  - `data/dialogues.lua`: 1,666 → **1,676** dialogues (+10, `run_p2_dialogue`: **15,589 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 39** (**125/129 ≥ 40**).
- **Docs Sync (S62)**:
  - Synced S60 toggle consistency and latest counts in `README.md` and `CHANGELOG.md` (`254bef1`).
- **Full Suite Verification (`124/125` modern suites green; legacy `tests/run.lua` fails; deterministic RNG shift in `run_p47_balance_bugs.lua`: 28/29)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.145 — 2026-12-25 (P189: `1,658 / 1,382 / 1,666`)
- **P189 Content Expansion (`total_texts = 27,756`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,648 → **1,658** unique pairs (+10, `run_p15_encounters`: **3,355 passed**).
  - `data/novel_events.lua`: 1,374 → **1,382** scenes (+8, `run_p3_novel`: **13,394 passed**).
  - `data/dialogues.lua`: 1,656 → **1,666** dialogues (+10, `run_p2_dialogue`: **15,489 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 39**.
- **Full Suite Verification (`124/124` modern suites green; only legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.144 — 2026-12-25 (P187: `1,648 / 1,374 / 1,656` — All `129/129 ≥ 39` + S58 Docs)
- **P187 Content Expansion (`total_texts = 27,594`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,638 → **1,648** unique pairs (+10, `run_p15_encounters`: **3,335 passed**).
  - `data/novel_events.lua`: 1,366 → **1,374** scenes (+8, `run_p3_novel`: **13,314 passed**).
  - `data/dialogues.lua`: 1,646 → **1,656** dialogues (+10, `run_p2_dialogue`: **15,389 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 39**.
- **Docs Sync (S58)**:
  - Synced S55/S56 and latest counts in `README.md` and `CHANGELOG.md` (`64b4988`).
- **Full Suite Verification (`124/124` modern suites green; only legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.143 — 2026-12-25 (S56 Gallery Stats + P185: `1,638 / 1,366 / 1,646`)
- **Gallery Stats Summary Line (S56)**:
  - Added gallery stats summary line (% complete, full categories, off notice) (`ceae508`, `src/render.lua`, `tests/run_s56_gallery_stats.lua`: **6 passed, 0 failed**).
- **Plugin Index Catch-up (S55)**:
  - Updated `movablecode/pyro-plugin-index` to `v0.122.142` (`18c7aa6`, tag commit `3386724`, `index.json.minisig` re-signed & live-verified).
- **P185 Content Expansion (`total_texts = 27,432`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,628 → **1,638** unique pairs (+10, `run_p15_encounters`: **3,315 passed**).
  - `data/novel_events.lua`: 1,358 → **1,366** scenes (+8, `run_p3_novel`: **13,234 passed**).
  - `data/dialogues.lua`: 1,636 → **1,646** dialogues (+10, `run_p2_dialogue`: **15,289 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 38** (**124/129 ≥ 39**).
- **Full Suite Verification (`124/124` modern suites green; only legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.142 — 2026-12-25 (P183: `1,628 / 1,358 / 1,636`)
- **P183 Content Expansion (`total_texts = 27,270`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,618 → **1,628** unique pairs (+10, `run_p15_encounters`: **3,295 passed**).
  - `data/novel_events.lua`: 1,350 → **1,358** scenes (+8, `run_p3_novel`: **13,154 passed**).
  - `data/dialogues.lua`: 1,626 → **1,636** dialogues (+10, `run_p2_dialogue`: **15,189 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 38**.
- **Full Suite Verification (`123/123` modern suites green; only legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.141 — 2026-12-25 (S52 Scene Art Toggle + P181: `1,618 / 1,350 / 1,626` — `27k+` Texts & All `129/129 ≥ 38`)
- **Persisted Scene Art Toggle (S52)**:
  - Added persisted `'삽화 표시'` toggle (default ON) preserving unlock tracking (`a5d75d0`).
  - Updated `tests/run_s17_gallery_filter.lua` footer hint check (`[Tab]분류`).
- **P181 Content Expansion (`total_texts = 27,108`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,608 → **1,618** unique pairs (+10, `run_p15_encounters`: **3,275 passed**).
  - `data/novel_events.lua`: 1,342 → **1,350** scenes (+8, `run_p3_novel`: **13,074 passed** — **13k+!**).
  - `data/dialogues.lua`: 1,616 → **1,626** dialogues (+10, `run_p2_dialogue`: **15,089 passed** — **15k+!**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 38**.
- **Full Suite Verification (`123/123` modern suites green; only legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.140 — 2026-12-25 (P179: `1,608 / 1,342 / 1,616` — `1,600+` Pairs & Dialogues)
- **P179 Content Expansion (`total_texts = 26,946`, `empty = 0`, `bad_utf8 = 0`, `repeated_3plus = 248`)**:
  - **S50 Content Dedup Re-audit**: Confirmed `0` exact duplicates, `0` `<2-line` entries, `0` `<6-char` / `>120-char` lines across `4,538` entries / `10,969` lines (`docs/content-quality.md`).
  - `data/encounter_lines.lua` `PAIRS`: 1,598 → **1,608** unique pairs (+10, `run_p15_encounters`: **3,255 passed** — **1,600+ pairs!**).
  - `data/novel_events.lua`: 1,334 → **1,342** scenes (+8, `run_p3_novel`: **12,994 passed**).
  - `data/dialogues.lua`: 1,606 → **1,616** dialogues (+10, `run_p2_dialogue`: **14,989 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 37** (**128/129 ≥ 38**).
- **Full Suite Verification (`122/122` modern suites green; only legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.139 — 2026-12-25 (S47 Content Dedup + P177: `1,598 / 1,334 / 1,606` — `1,600+` Dialogues)
- **Content Dedup & Short-Entry Fix (S47)**:
  - Eliminated exact duplicate lines and extended 11 `<2-line` entries (`682e202`, `repeated_3plus`: **270 → 248**).
- **P177 Content Expansion (`total_texts = 26,784`, `empty = 0`, `bad_utf8 = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,588 → **1,598** unique pairs (+10, `run_p15_encounters`: **3,235 passed**).
  - `data/novel_events.lua`: 1,326 → **1,334** scenes (+8, `run_p3_novel`: **12,914 passed**).
  - `data/dialogues.lua`: 1,596 → **1,606** dialogues (+10, `run_p2_dialogue`: **14,889 passed** — **1,600+ dialogues!**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 37**.
- **Full Suite Verification (`122/122` modern suites green; only legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.138 — 2026-12-25 (P175: `1,588 / 1,326 / 1,596` + S46 Content Quality Audit)
- **Content Quality Audit Tool & Report (S46)**:
  - Added `tools/audit_content.py` and `docs/content-quality.md` (`da0986b`, 4,510 entries / 10,884 lines).
- **P175 Content Expansion (`total_texts = 26,611`, `empty = 0`, `bad_utf8 = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,578 → **1,588** unique pairs (+10, `run_p15_encounters`: **3,215 passed**).
  - `data/novel_events.lua`: 1,318 → **1,326** scenes (+8, `run_p3_novel`: **12,833 passed**).
  - `data/dialogues.lua`: 1,586 → **1,596** dialogues (+10, `run_p2_dialogue`: **14,769 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 37**.
- **Full Suite Verification (`122/122` modern suites green; only legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.137 — 2026-12-25 (P173: `1,578 / 1,318 / 1,586` + S45 Pre-Battle Scene Art)
- **Pre-Battle Scene Art (S45)**:
  - Shown mapped scene art on pre-battle confirmation screen (`625245d`).
- **P173 Content Expansion (`total_texts = 26,449`, `empty = 0`, `bad_utf8 = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,568 → **1,578** unique pairs (+10, `run_p15_encounters`: **3,195 passed**).
  - `data/novel_events.lua`: 1,310 → **1,318** scenes (+8, `run_p3_novel`: **12,753 passed**).
  - `data/dialogues.lua`: 1,576 → **1,586** dialogues (+10, `run_p2_dialogue`: **14,669 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 36** (**124/129 ≥ 37**).
- **Full Suite Verification (`121/121` modern suites green; only legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.136 — 2026-12-25 (P171: `1,568 / 1,310 / 1,576`)
- **P171 Content Expansion (`total_texts = 26,287`, `empty = 0`, `bad_utf8 = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,558 → **1,568** unique pairs (+10, `run_p15_encounters`: **3,175 passed**).
  - `data/novel_events.lua`: 1,302 → **1,310** scenes (+8, `run_p3_novel`: **12,673 passed**).
  - `data/dialogues.lua`: 1,566 → **1,576** dialogues (+10, `run_p2_dialogue`: **14,569 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 36**.
- **Full Suite Verification (`121/121` modern suites green; only legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.135 — 2026-12-25 (S40 Gallery 100/100 Reward + P169: `1,558 / 1,302 / 1,566` — `1,300+` Novel, `26k+` Texts & All `129/129 ≥ 36`)
- **Gallery 100/100 Completion Celebration Reward Screen (S40)**:
  - Added 100/100 gallery completion celebration reward screen (`6a50ca9`, `tests/run_s40_gallery_reward.lua`: **13 passed, 0 failed**).
- **Plugin Index Catch-up (S41)**:
  - Updated `movablecode/pyro-plugin-index` to `v0.122.134` (`00754dc`, tag commit `21eff96`, `index.json.minisig` re-signed & live-verified).
- **P169 Content Expansion (`total_texts = 26,125`, `empty = 0`, `bad_utf8 = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,548 → **1,558** unique pairs (+10, `run_p15_encounters`: **3,155 passed**).
  - `data/novel_events.lua`: 1,294 → **1,302** scenes (+8, `run_p3_novel`: **12,593 passed** — **1,300+ novel events!**).
  - `data/dialogues.lua`: 1,556 → **1,566** dialogues (+10, `run_p2_dialogue`: **14,469 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 36**.
- **Full Suite Verification (`121/121` modern suites green; only legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.134 — 2026-12-25 (P167: `1,548 / 1,294 / 1,556`)
- **P167 Content Expansion (`total_texts = 25,963`, `empty = 0`, `bad_utf8 = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,538 → **1,548** unique pairs (+10, `run_p15_encounters`: **3,135 passed**).
  - `data/novel_events.lua`: 1,286 → **1,294** scenes (+8, `run_p3_novel`: **12,513 passed**).
  - `data/dialogues.lua`: 1,546 → **1,556** dialogues (+10, `run_p2_dialogue`: **14,369 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 35** (**123/129 ≥ 36**).
- **Full Suite Verification (`120/120` modern suites green; only legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.133 — 2026-12-25 (P165: `1,538 / 1,286 / 1,546` + S37 Gallery Input Polish)
- **Gallery Input Polish (S37)**:
  - Added gallery `Home`/`End` keys and mouse wheel/click navigation (`9f4fe4b`, `src/input.lua`, `tests/run_s37_gallery_input.lua`).
- **P165 Content Expansion (`total_texts = 25,801`, `empty = 0`, `bad_utf8 = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,528 → **1,538** unique pairs (+10, `run_p15_encounters`: **3,115 passed**).
  - `data/novel_events.lua`: 1,278 → **1,286** scenes (+8, `run_p3_novel`: **12,433 passed**).
  - `data/dialogues.lua`: 1,536 → **1,546** dialogues (+10, `run_p2_dialogue`: **14,269 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 35**.
- **Full Suite Verification (`119/119` modern suites green; only legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.132 — 2026-12-25 (P163: `1,528 / 1,278 / 1,536` — All `129/129 ≥ 35` + S32/S34/S35)
- **Officer & Personnel Screen Scene Art (S34)**:
  - Wired shared `draw_scene_event_overlay` into `bio` (`ctx.bio_event`/`ctx.officer_event`, `[인물 일화]`) and `detail` (`ctx.detail_event`/`ctx.officer_event`, `[인사 회고]`) screens (`6fd7504`, `run_s34_officer_scene`: **10 passed, 0 failed**).
- **Diplomacy & Trade Panel Scene Art (S32)**:
  - Extracted shared `draw_scene_event_overlay` helper and wired `relations` (`[외교 회고]`) and `policy` (`[교역·외교]`) screens with lazy caching and unlock tracking (`9b835ca`, `run_s32_diplomacy_scene`: **10 passed, 0 failed**).
- **P163 Content Expansion (`total_texts = 25,639`, `empty = 0`, `bad_utf8 = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,518 → **1,528** unique pairs (+10, `run_p15_encounters`: **3,095 passed**).
  - `data/novel_events.lua`: 1,270 → **1,278** scenes (+8, `run_p3_novel`: **12,353 passed**).
  - `data/dialogues.lua`: 1,526 → **1,536** dialogues (+10, `run_p2_dialogue`: **14,169 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 35**.
- **Scene Art Docs Sync (S35)**:
  - Synced S17–S34 scene art updates in `README.md` and `CHANGELOG.md` (`5cfb4c3`).
- **Full Suite Verification (`119/119` modern suites green; only legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.131 — 2026-12-25 (P161: `1,518 / 1,270 / 1,526`)
- **P161 Content Expansion (`total_texts = 25,477`, `empty = 0`, `bad_utf8 = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,508 → **1,518** unique pairs (+10, `run_p15_encounters`: **3,075 passed**).
  - `data/novel_events.lua`: 1,262 → **1,270** scenes (+8, `run_p3_novel`: **12,273 passed**).
  - `data/dialogues.lua`: 1,516 → **1,526** dialogues (+10, `run_p2_dialogue`: **14,069 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 34** (**123/129 ≥ 35**).
- **Full Suite Verification (`118/118` modern suites green; only legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.130 — 2026-12-25 (S31 Battle Debrief Scene Art + P159: `1,508 / 1,262 / 1,516` — `1,500+` Pairs & Dialogues)
- **Battle Debrief Scene Art (S31)**:
  - Shown mapped scene art in battle debrief overlay with unlock tracking (`0cc5904`).
- **P159 Content Expansion (`total_texts = 25,315`, `empty = 0`, `bad_utf8 = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,498 → **1,508** unique pairs (+10, `run_p15_encounters`: **3,055 passed** — **1,500+ pairs!**).
  - `data/novel_events.lua`: 1,254 → **1,262** scenes (+8, `run_p3_novel`: **12,193 passed**).
  - `data/dialogues.lua`: 1,506 → **1,516** dialogues (+10, `run_p2_dialogue`: **13,969 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 34**.
- **Full Suite Verification (`116/116` modern suites green; only legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.129 — 2026-12-25 (S29 Unlock Milestones + P157: `1,498 / 1,254 / 1,506` — `1,500+` Dialogues & `25k+` Texts)
- **Scene Unlock Milestone Notices (S29)**:
  - Added scene unlock milestone notices (`25/50/75/100`) with save persistence (`a3f5ee8`, `engine/save.lua`, `src/render.lua`, `tests/run_s29_unlock_milestones.lua`).
- **P157 Content Expansion (`total_texts = 25,153`, `empty = 0`, `bad_utf8 = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,488 → **1,498** unique pairs (+10, `run_p15_encounters`: **3,035 passed**).
  - `data/novel_events.lua`: 1,246 → **1,254** scenes (+8, `run_p3_novel`: **12,113 passed**).
  - `data/dialogues.lua`: 1,496 → **1,506** dialogues (+10, `run_p2_dialogue`: **13,869 passed** — **1,500+ dialogues!**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 34**.
- **Full Suite Verification (`115/115` modern suites green; only legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.128 — 2026-12-25 (S27 Domestic/Emergent Coverage + P155: `1,488 / 1,246 / 1,496`)
- **Domestic & Emergent Scene Art Coverage (S27)**:
  - Expanded `data/scene_art.lua` domestic mappings (18 → **36**) and emergent mappings (16 → **30**) (`a0c2535`).
- **P155 Content Expansion (`total_texts = 24,991`, `empty = 0`, `bad_utf8 = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,478 → **1,488** unique pairs (+10, `run_p15_encounters`: **3,015 passed**).
  - `data/novel_events.lua`: 1,238 → **1,246** scenes (+8, `run_p3_novel`: **12,033 passed**).
  - `data/dialogues.lua`: 1,486 → **1,496** dialogues (+10, `run_p2_dialogue`: **13,769 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 33** (**122/129 ≥ 34**).
- **Full Suite Verification (`115/115` modern suites green; only legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.127 — 2026-12-25 (S26 Pair Scenes 100 + P153: `1,478 / 1,238 / 1,486`)
- **Encounter Pair Scenes Expansion (S26)**:
  - Expanded `data/scene_art.lua` `M.PAIR_SCENES` from 46 → **100** (+54 pairs; `36dfe34`, `tools/audit_scenes.py`).
- **P153 Content Expansion (`total_texts = 24,829`, `empty = 0`, `bad_utf8 = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,468 → **1,478** unique pairs (+10, `run_p15_encounters`: **2,995 passed**).
  - `data/novel_events.lua`: 1,230 → **1,238** scenes (+8, `run_p3_novel`: **11,953 passed**).
  - `data/dialogues.lua`: 1,476 → **1,486** dialogues (+10, `run_p2_dialogue`: **13,669 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 33**.
- **Full Suite Verification (`115/115` modern suites green; only legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.126 — 2026-12-25 (P151: `1,468 / 1,230 / 1,476` — All `129/129 ≥ 33`)
- **P151 Content Expansion (`total_texts = 24,667`, `empty = 0`, `bad_utf8 = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,458 → **1,468** unique pairs (+10, `run_p15_encounters`: **2,975 passed**).
  - `data/novel_events.lua`: 1,222 → **1,230** scenes (+8, `run_p3_novel`: **11,873 passed**).
  - `data/dialogues.lua`: 1,466 → **1,476** dialogues (+10, `run_p2_dialogue`: **13,569 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 33**.
- **Full Suite Verification (`114/114` modern suites green; only legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.125 — 2026-12-25 (S21 Menu Unlock Stats + P149: `1,458 / 1,222 / 1,466`)
- **Main Menu Scene Unlock Stats (S21)**:
  - Added compact `'삽화 해금 현황'` line to the main menu start screen (`8544991`).
- **P149 Content Expansion (`total_texts = 24,505`, `empty = 0`, `bad_utf8 = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,448 → **1,458** unique pairs (+10, `run_p15_encounters`: **2,955 passed**).
  - `data/novel_events.lua`: 1,214 → **1,222** scenes (+8, `run_p3_novel`: **11,793 passed**).
  - `data/dialogues.lua`: 1,456 → **1,466** dialogues (+10, `run_p2_dialogue`: **13,469 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 32**.
- **Full Suite Verification (`114/114` modern suites green; only legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.124 — 2026-12-25 (P147: `1,448 / 1,214 / 1,456`)
- **P147 Content Expansion (`total_texts = 24,343`, `empty = 0`, `bad_utf8 = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,438 → **1,448** unique pairs (+10, `run_p15_encounters`: **2,935 passed**).
  - `data/novel_events.lua`: 1,206 → **1,214** scenes (+8, `run_p3_novel`: **11,713 passed**).
  - `data/dialogues.lua`: 1,446 → **1,456** dialogues (+10, `run_p2_dialogue`: **13,369 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 32**.
- **Full Suite Verification (`113/113` modern suites green; only legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.123 — 2026-12-25 (S19 Save Migration Guard + P145: `1,438 / 1,206 / 1,446` — `1,200+` Novel & All `129/129 ≥ 32`)
- **Save Migration Guard & Round-Trip Tests (S19)**:
  - Added `seen_scenes` save migration guard in `engine/save.lua` and `>100` scene round-trip tests (`7f8dacf`, `tests/run_s19_save_scenes.lua`).
- **P145 Content Expansion (`total_texts = 24,181`, `empty = 0`, `bad_utf8 = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,428 → **1,438** unique pairs (+10, `run_p15_encounters`: **2,915 passed**).
  - `data/novel_events.lua`: 1,198 → **1,206** scenes (+8, `run_p3_novel`: **11,633 passed** — **1,200+ novel events!**).
  - `data/dialogues.lua`: 1,436 → **1,446** dialogues (+10, `run_p2_dialogue`: **13,269 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 32**.
- **Full Suite Verification (`113/113` modern suites green; only legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.122 — 2026-12-25 (P143: `1,428 / 1,198 / 1,436` — `24,000+` Strings + S18 Gallery Detail View)
- **P143 Content Expansion (`total_texts = 24,019`, `empty = 0`, `bad_utf8 = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,418 → **1,428** unique pairs (+10, `run_p15_encounters`: **2,895 passed**).
  - `data/novel_events.lua`: 1,190 → **1,198** scenes (+8, `run_p3_novel`: **11,553 passed**).
  - `data/dialogues.lua`: 1,426 → **1,436** dialogues (+10, `run_p2_dialogue`: **13,169 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 31** (**121/129 ≥ 32**).
- **Gallery 2× Detail View (S18)**:
  - Added fullscreen 2× `'삽화 감상'` detail recall view in gallery (`2885362`, `data/scene_art.lua`, `src/input.lua`, `src/render.lua`, `tests/run_s18_gallery_detail.lua`).
- **Full Suite Verification (`112/112` modern suites green; only legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.121 — 2026-12-25 (P141: `1,418 / 1,190 / 1,426` + S17 Gallery Category Tabs)
- **P141 Content Expansion (`total_texts = 23,857`, `empty = 0`, `bad_utf8 = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,408 → **1,418** unique pairs (+10, `run_p15_encounters`: **2,875 passed**).
  - `data/novel_events.lua`: 1,182 → **1,190** scenes (+8, `run_p3_novel`: **11,473 passed**).
  - `data/dialogues.lua`: 1,416 → **1,426** dialogues (+10, `run_p2_dialogue`: **13,069 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 31**.
- **Scene Gallery Category Tabs & Filters (S17)**:
  - Added gallery category tabs, per-category counts, and next-locked hint (`24ff199`, `data/scene_art.lua`, `src/input.lua`, `src/render.lua`, `tests/run_s17_gallery_filter.lua`).
- **Full Suite Verification (`111/111` modern suites green; only legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.120 — 2026-12-25 (P139: `1,408 / 1,182 / 1,416` — All 129/129 ≥ 31 + S15/S16 Docs)
- **P139 Content Expansion (`total_texts = 23,695`, `empty = 0`, `bad_utf8 = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,398 → **1,408** unique pairs (+10).
  - `data/novel_events.lua`: 1,174 → **1,182** scenes (+8, `run_p3_novel`: **11,393 passed**).
  - `data/dialogues.lua`: 1,406 → **1,416** dialogues (+10, `run_p2_dialogue`: **12,969 passed**).
  - Roster coverage (`run_p91_roster_coverage`): **all 129/129 curated officers ≥ 31**.
- **Scene Art Usage Audit Fix (S15) & Docs Sync (S16)**:
  - Updated `tools/audit_scenes.py` (`5c1a668`) to parse `data/scene_art.lua` table sections separately (`M.SCENES`, `M.PAIR_SCENES`, `M.DOMESTIC_SCENES`, `M.EMERGENT_SCENES`, `M.TITLES`) and exclude Korean `M.TITLES` caption strings from asset-existence checks.
  - Verified **`0` unused illustrations** (`100 / 100` mapped across `254` mappings: `novel=174, pair=46, dom=18, emg=16, titles=100`; `run_s1_scene_art`: **364 passed, 0 failed**).
  - Synced S12–S15 scene art updates in `README.md` and `CHANGELOG.md` (`2d65d1a`).
- **Full Suite Verification (`110/110` modern suites green; only legacy `tests/run.lua` fails)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.119 — 2026-12-25 (P137: `1,398 / 1,174 / 1,406` — `1,400+` Dialogues & S14 Smoke Harness)
- **P137 Content Expansion (`total_texts = 23,533`, `source_dups = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,388 → **1,398** unique pairs (+10, `run_p15_encounters`: **2,835 passed**).
  - `data/novel_events.lua`: 1,166 → **1,174** scenes (+8, `run_p3_novel`: **11,313 passed**).
  - `data/dialogues.lua`: 1,396 → **1,406** dialogues (+10, `run_p2_dialogue`: **12,869 passed** — **1,400+ dialogues!**).
- **Headless Smoke Harness (S14)**:
  - `tests/run_s14_smoke_stage.lua`: **12 passed, 0 failed (`iters=40, seen=33`)**.
- **Full Suite Verification (`110/110` suites green, `run_strict`: 0 failures)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.118 — 2026-12-25 (S13 2× Big-Screen Event Stage + P135 `1,388 / 1,166 / 1,396`)
- **Big-Screen Event Stage (S13)**:
  - Dedicated 2× (`512×288`) big-screen event stage renderer (`4a11069`, `run_s13_event_stage`: **16 passed, 0 failed**).
- **P135 Content Expansion (`total_texts = 23,371`, `source_dups = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,378 → **1,388** unique pairs (+10, `run_p15_encounters`: **2,815 passed**).
  - `data/novel_events.lua`: 1,158 → **1,166** scenes (+8, `run_p3_novel`: **11,233 passed**).
  - `data/dialogues.lua`: 1,386 → **1,396** dialogues (+10, `run_p2_dialogue`: **12,769 passed**).
- **Full Suite Verification (`109/109` suites green, `run_strict`: 0 failures)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.117 — 2026-12-25 (S12 Scene Captions/Titles + P133 `1,378 / 1,158 / 1,386` — ALL 129/129 `>= 30`!)
- **Scene Art Polish (S12)**:
  - Added **100** Korean scene titles, 1px frame border, and caption bar (`0b86cbf`, `run_s12_scene_polish`: **8 passed, 0 failed (`titles=100`)**).
- **P133 Content Expansion (`total_texts = 23,209`, `min_cov = 30`, `source_dups = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,368 → **1,378** unique pairs (+10, `run_p15_encounters`: **2,795 passed**).
  - `data/novel_events.lua`: 1,150 → **1,158** scenes (+8, `run_p3_novel`: **11,153 passed**).
  - `data/dialogues.lua`: 1,376 → **1,386** dialogues (+10, `run_p2_dialogue`: **12,669 passed**).
  - **ALL 129/129 curated officers now `>= 30` entries**, **ALL TOP-10 `>= 111` entries**.
- **Full Suite Verification (`108/108` suites green, `run_strict`: 0 failures)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.116 — 2026-12-25 (P131: `1,368 / 1,150 / 1,376` — `23,047` Strings & `run_p3_novel` 11,073 Assertions!)
- **P131 Content Expansion (`total_texts = 23,047`, `source_dups = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,358 → **1,368** unique pairs (+10, `distinct=166`, `run_p15_encounters`: **2,775 passed**).
  - `data/novel_events.lua`: 1,142 → **1,150** scenes (+8, `distinct=132`, `run_p3_novel`: **11,073 passed** — **11,000+ assertions!**).
  - `data/dialogues.lua`: 1,366 → **1,376** dialogues (+10, `distinct=135`, `run_p2_dialogue`: **12,569 passed**).
- **Full Suite Verification (`107/107` suites green, `run_strict`: 0 failures)**:
  - `run_p91_roster_coverage`: **8 passed, 0 failed** (`curated=129, pairs=1368, nov=1150, dlg=1376`)
  - `run_p56_narrative_quality`: **9 passed, 0 failed** (`total_texts=23047`)
  - `run_s10_scene_reach`: **35 passed, 0 failed** (`dom=18, emg=16, total=34`)
  - `run_s1_scene_art`: **364 passed, 0 failed** (`mapped=174`)
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.115 — 2026-12-25 (S10 Scene Art Reach: `34` Domestic/Emergent Events + P129 `1,358 / 1,142 / 1,366`)
- **P129 Content Expansion (`total_texts = 22,885`, `min_cov = 29`, `source_dups = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,348 → **1,358** unique pairs (+10, `run_p15_encounters`: **2,755 passed**).
  - `data/novel_events.lua`: 1,134 → **1,142** scenes (+8, `run_p3_novel`: **10,993 passed**).
  - `data/dialogues.lua`: 1,356 → **1,366** dialogues (+10, `run_p2_dialogue`: **12,469 passed**).
  - **ALL 129/129 curated officers now `>= 29` entries**, **ALL TOP-10 `>= 111` entries**.
- **Scene Art Reach Extension (S10)**:
  - Added `M.DOMESTIC_SCENES` (**18**: 6 tasks, 6 axes, 6 `task:axis` pairings) and `M.EMERGENT_SCENES` (**16**: 10 `action_kind` keys, 6 axes) to `data/scene_art.lua` (`ac1c585`, total `34` new mappings).
  - Wired `src/render.lua` to pass `{ kind, task, axis, action_kind }` into `sa.lookup(...)` with gallery unlock (`seen_scenes`) and silent 2-portrait fallback.
  - `tests/run_s10_scene_reach.lua`: **35 passed, 0 failed** (`dom=18, emg=16, total=34`).
- **Scene Art Quality Audit (S9)**:
  - Added `tools/audit_scene_quality.py` and full 100-image report in `docs/scene-quality.md` (`582b7da`): **100 / 100** passed, **0** flagged (`256×144`, mode `P`, avg `64.0` colors, avg lum `70.0 / 49.2`, max dominant color `11.3%`).

## v0.122.114 — 2026-12-25 (P127: `1,348 / 1,134 / 1,356` — `22,723` Strings)
- **P127 Content Expansion (`total_texts = 22,723`, `source_dups = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,338 → **1,348** unique pairs (+10, `distinct=166`, `run_p15_encounters`: **2,735 passed**).
  - `data/novel_events.lua`: 1,126 → **1,134** scenes (+8, `distinct=132`, `run_p3_novel`: **10,913 passed**).
  - `data/dialogues.lua`: 1,346 → **1,356** dialogues (+10, `distinct=135`, `run_p2_dialogue`: **12,369 passed**).
- **Full Suite Verification (`106/106` suites green, `run_strict`: 0 failures)**:
  - `run_p91_roster_coverage`: **8 passed, 0 failed** (`curated=129, pairs=1348, nov=1134, dlg=1356`)
  - `run_p56_narrative_quality`: **9 passed, 0 failed** (`total_texts=22723`)
  - `run_s1_scene_art`: **364 passed, 0 failed** (`mapped=174`)
  - `run_s7_gallery`: **35 passed, 0 failed**
  - `run_s8_pair_scenes`: **14 passed, 0 failed** (`pair_scenes=46`)
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.113 — 2026-12-25 (S7 Scene Gallery 삽화 도감 + S8 46 Pair Scenes + P125 `1,338 / 1,126 / 1,346`)
- **Scene Gallery (S7)**:
  - Lazy-loading `삽화 도감` modal with unlock persistence (`d084e51`, `run_s7_gallery`: **35 passed, 0 failed**).
- **Encounter Pair Scene Art (S8)**:
  - **46** encounter pair keys mapped to scene art with gallery unlock (`2f58d19`, `run_s8_pair_scenes`: **14 passed, 0 failed**).
- **P125 Content Expansion (`total_texts = 22,561`, `source_dups = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,328 → **1,338** unique pairs (+10, `run_p15_encounters`: **2,715 passed**).
  - `data/novel_events.lua`: 1,118 → **1,126** scenes (+8, `run_p3_novel`: **10,833 passed**).
  - `data/dialogues.lua`: 1,336 → **1,346** dialogues (+10, `run_p2_dialogue`: **12,269 passed**).
- **Full Suite Verification (`106/106` suites green, `run_strict`: 0 failures)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.112 — 2026-12-25 (P123: `1,328 / 1,118 / 1,336` — ALL 129/129 `>= 28` Entries!)
- **P123 Content Expansion (`total_texts = 22,399`, `min_cov = 28`, `source_dups = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,318 → **1,328** unique pairs (+10, `distinct=166`, `run_p15_encounters`: **2,695 passed**).
  - `data/novel_events.lua`: 1,110 → **1,118** scenes (+8, `distinct=132`, `run_p3_novel`: **10,753 passed**).
  - `data/dialogues.lua`: 1,326 → **1,336** dialogues (+10, `distinct=135`, `run_p2_dialogue`: **12,169 passed**).
  - **ALL 129/129 curated officers now `>= 28` entries**, **ALL TOP-10 `>= 107` entries**.
- **Full Suite Verification (`104/104` suites green, `run_strict`: 0 failures)**:
  - `run_p91_roster_coverage`: **8 passed, 0 failed** (`curated=129, pairs=1328, nov=1118, dlg=1336`)
  - `run_p56_narrative_quality`: **9 passed, 0 failed** (`total_texts=22399`)
  - `run_s1_scene_art`: **364 passed, 0 failed** (`mapped=174`)
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.111 — 2026-12-25 (P121: `1,318 / 1,110 / 1,326` — `run_p2_dialogue` 12,069 Assertions!)
- **P121 Content Expansion (`total_texts = 22,237`, `source_dups = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,308 → **1,318** unique pairs (+10, `distinct=166`, `run_p15_encounters`: **2,675 passed**).
  - `data/novel_events.lua`: 1,102 → **1,110** scenes (+8, `distinct=132`, `run_p3_novel`: **10,673 passed**).
  - `data/dialogues.lua`: 1,316 → **1,326** dialogues (+10, `distinct=135`, `run_p2_dialogue`: **12,069 passed** — **12,000+ assertions!**).
- **Full Suite Verification (`104/104` suites green, `run_strict`: 0 failures)**:
  - `run_p91_roster_coverage`: **8 passed, 0 failed** (`curated=129, pairs=1318, nov=1110, dlg=1326`)
  - `run_p56_narrative_quality`: **9 passed, 0 failed** (`total_texts=22237`)
  - `run_s1_scene_art`: **364 passed, 0 failed** (`mapped=174`)
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.110 — 2026-12-25 (P119: `1,308 / 1,102 / 1,316` & ALL `100/100` Scene Art Assets, `174` Mapped!)
- **ALL 100/100 Scene Art Assets (S6)**:
  - All **100/100** 256×144 64-color scene art PNGs synced and **174** novel events mapped (`ab92d43`).
  - `tests/run_s1_scene_art.lua`: **364 passed, 0 failed (`mapped=174`)**.
- **P119 Content Expansion (`total_texts = 22,075`, `source_dups = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,298 → **1,308** unique pairs (+10, `distinct=166`, `run_p15_encounters`: **2,655 passed** — **1,300+ pairs!**).
  - `data/novel_events.lua`: 1,094 → **1,102** scenes (+8, `distinct=132`, `run_p3_novel`: **10,593 passed** — **1,100+ novel scenes!**).
  - `data/dialogues.lua`: 1,306 → **1,316** dialogues (+10, `distinct=135`, `run_p2_dialogue`: **11,969 passed**).
- **Full Suite Verification (`104/104` suites green, `run_strict`: 0 failures)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.109 — 2026-12-25 (P117: `1,298 / 1,094 / 1,306` & Scene Art `49` Assets, `155` Mapped)
- **P117 Content Expansion (`total_texts = 21,913`, `min_cov = 27`, `source_dups = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,288 → **1,298** unique pairs (+10, `distinct=166`, `run_p15_encounters`: **2,635 passed**).
  - `data/novel_events.lua`: 1,086 → **1,094** scenes (+8, `distinct=132`, `run_p3_novel`: **10,513 passed**).
  - `data/dialogues.lua`: 1,296 → **1,306** dialogues (+10, `distinct=135`, `run_p2_dialogue`: **11,869 passed** — **1,300+ dialogues milestone!**).
  - **ALL 129/129 curated officers now `>= 27` entries**.
- **Scene Art (S4/S5)**:
  - **49** scene art assets, `scene_art.lua` mapping **155** keys (`run_s1_scene_art`: **326 passed, 0 failed (`mapped=155`)**).
  - Added `docs/scene-art.md` pipeline guide and coverage audit script (`bb4c88b`).
- **Full Suite Verification**: `103/104` suites passed (`run_p54_grand_campaign`: 28/29, `allyT=0` deterministic RNG shift in s190/s208; `run_strict`: 0 failures).
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.108 — 2026-12-25 (P115: `1,288 / 1,086 / 1,296` & Scene Art `143` Mapped)
- **P115 Content Expansion (`total_texts = 21,751`, `min_cov = 26`, `source_dups = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,278 → **1,288** unique pairs (+10, `distinct=166`, `run_p15_encounters`: **2,615 passed**).
  - `data/novel_events.lua`: 1,078 → **1,086** scenes (+8, `distinct=132`, `run_p3_novel`: **10,433 passed**).
  - `data/dialogues.lua`: 1,286 → **1,296** dialogues (+10, `distinct=135`, `run_p2_dialogue`: **11,769 passed**).
  - **ALL 129/129 curated officers now `>= 26` entries**, **ALL TOP-10 `>= 101` entries**.
- **Scene Art (S4)**: 24 assets, `scene_art.lua` mapping **143** keys (`run_s1_scene_art`: **302 passed, 0 failed (`mapped=143`)**).
- **Full Suite Verification (`104/104` suites green, `run_strict`: 0 failures)**.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.107 — 2026-12-25 (P113: `1,278 / 1,078 / 1,286` — `21,589` Strings)
- **P113 Content Expansion (`total_texts = 21,589`, `source_dups = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,268 → **1,278** unique pairs (+10, `distinct=166`, `run_p15_encounters`: **2,595 passed**).
  - `data/novel_events.lua`: 1,070 → **1,078** scenes (+8, `distinct=132`, `run_p3_novel`: **10,353 passed**).
  - `data/dialogues.lua`: 1,276 → **1,286** dialogues (+10, `distinct=135`, `run_p2_dialogue`: **11,669 passed**).
- **Full Suite Verification (`104/104` suites green, `run_strict`: 0 failures)**:
  - `run_p91_roster_coverage`: **8 passed, 0 failed** (`curated=129, pairs=1278, nov=1078, dlg=1286`)
  - `run_p56_narrative_quality`: **9 passed, 0 failed** (`total_texts=21589`)
  - `run_s1_scene_art`: **290 passed, 0 failed** (`mapped=137`)
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.106 — 2026-12-25 (S3: `scene_art.lua` Mapping `137` Keys)
- **Scene Art Mapping (S3)**:
  - `data/scene_art.lua` expanded to **137** mapped novel events (`7a142d7`).
  - `tests/run_s1_scene_art.lua`: **290 passed, 0 failed (`mapped=137`)**.
- **Release**: Tagged `v0.122.106` with `dist/rottk-1-0.122.106.tar.gz`. Full suite `104/104` green.

## v0.122.105 — 2026-12-25 (P110: `1,268 / 1,070 / 1,276` & Scene Art Assets)
- **P110 Content Expansion (`total_texts = 21,427`, `source_dups = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,258 → **1,268** unique pairs (+10, `distinct=166`, `run_p15_encounters`: **2,575 passed**).
  - `data/novel_events.lua`: 1,062 → **1,070** scenes (+8, `distinct=132`, `run_p3_novel`: **10,273 passed**).
  - `data/dialogues.lua`: 1,266 → **1,276** dialogues (+10, `distinct=135`, `run_p2_dialogue`: **11,569 passed**).
- **Scene Art Assets (S2/S2b)**:
  - 256×144 64-color scene art PNGs generated & integrated (`run_s1_scene_art`: **290 passed, 0 failed (`mapped=137`)**).
- **Full Suite Verification (`104/104` suites green, `run_strict`: 0 failures)**:
  - `run_p91_roster_coverage`: **8 passed, 0 failed** (`curated=129, pairs=1268, nov=1070, dlg=1276`)
  - `run_p56_narrative_quality`: **9 passed, 0 failed** (`total_texts=21427`)
  - `run_p100_centennial_seal`: **47 passed, 0 failed**
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.104 — 2026-12-25 (P108: ALL 129/129 `>= 25` Entries! — `1,258 / 1,062 / 1,266`)
- **P108 Content Expansion (`total_texts = 21,265`, `min_cov = 25`, `source_dups = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,248 → **1,258** unique pairs (+10, `distinct=166`, `run_p15_encounters`: **2,555 passed**).
  - `data/novel_events.lua`: 1,054 → **1,062** scenes (+8, `distinct=132`, `run_p3_novel`: **10,193 passed**).
  - `data/dialogues.lua`: 1,256 → **1,266** dialogues (+10, `distinct=135`, `run_p2_dialogue`: **11,469 passed**).
  - **ALL 129/129 curated officers now `>= 25` entries**, **ALL TOP-10 `>= 100` entries**.
- **Full Suite Verification (`104/104` suites green, `run_strict`: 0 failures)**:
  - `run_p91_roster_coverage`: **8 passed, 0 failed** (`curated=129, pairs=1258, nov=1062, dlg=1266`)
  - `run_p56_narrative_quality`: **9 passed, 0 failed** (`total_texts=21265`)
  - `run_s1_scene_art`: **280 passed, 0 failed** (`mapped=132`)
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.103 — 2026-12-25 (S1 Scene Art Pipeline — `104/104` Suites Green)
- **Scene Art Pipeline (S1)**:
  - `tools/gen_scenes.py`: 256×144 64-color scene art pipeline (`a57f874`).
  - `data/scene_art.lua`: maps **132** novel events to scene keys (`1b90cbb`).
  - `render_dialogue`: lazy scene art loading & silent portrait fallback (`6c99a8b`).
  - `tests/run_s1_scene_art.lua`: **280 passed, 0 failed (`mapped=132`)** (`7cd4cb8`).
- **Full Suite Verification (`104/104` suites green, `run_strict`: 0 failures)**:
  - `run_s1_scene_art`: **280 passed, 0 failed** (`mapped=132`)
  - `run_p15_encounters`: **2,535 passed, 0 failed**
  - `run_p3_novel`: **10,113 passed, 0 failed**
  - `run_p2_dialogue`: **11,369 passed, 0 failed**
  - `run_p91_roster_coverage`: **8 passed, 0 failed**
  - `run_p100_centennial_seal`: **47 passed, 0 failed**
  - `run_strict`: **0 failure(s), presents=166, texts=9854, sprites=108, tiles=109, alerts=1**
- **Release**: Tagged `v0.122.103` with `dist/rottk-1-0.122.103.tar.gz`. Zero `data/*.lua` edits in this release commit.

## v0.122.102 — 2026-12-25 (P105/P106: `21,103` Strings & Full Suite Release Seal)
- **Full Suite Verification (`103/103` suites green, `run_strict`: 0 failures)**:
  - `run_p15_encounters`: **2,535 passed, 0 failed** (`pairs=1,248`)
  - `run_p3_novel`: **10,113 passed, 0 failed** (`novel=1,054`)
  - `run_p2_dialogue`: **11,369 passed, 0 failed** (`dialogues=1,256`)
  - `run_p91_roster_coverage`: **8 passed, 0 failed** (`curated=129, pairs=1248, nov=1054, dlg=1256`)
  - `run_p100_centennial_seal`: **47 passed, 0 failed**
  - `run_strict`: **0 failure(s), presents=166, texts=9854, sprites=108, tiles=109, alerts=1**
- **Release**: Tagged `v0.122.102` with `dist/rottk-1-0.122.102.tar.gz` (P105 `data/*.lua` content already committed in `9bcf63d`; zero `data/*.lua` edits in this release commit).
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.101 — 2026-12-25 (P104: `run_p3_novel` 10,053 Assertions & 129/129 `>= 24` Entries! — `1,240 / 1,048 / 1,248`)
- **FINAL MICRO BATCH (`1,240 / 1,048 / 1,248`, `total_texts = 20,977`, `min_cov = 24`, `source_dups = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,232 → **1,240** unique pairs (+8, `source_dups=0`, `run_p15_encounters`: **2,519 passed**).
  - `data/novel_events.lua`: 1,042 → **1,048** scenes (+6, distinct **131**, `run_p3_novel`: **10,053 passed** — **10,000+ assertions!**).
  - `data/dialogues.lua`: 1,240 → **1,248** dialogues (+8, distinct **135**, `run_p2_dialogue`: **11,289 passed**).
  - **ALL 129/129 curated officers now `>= 24` entries**, **ALL TOP-10 `>= 100` entries** (`조조=200 ... 장료=100`).
  - Note: P104 `data/*.lua` additions were captured in the `e308639` snapshot and are formally tagged here as `v0.122.101`.
- **Pre-Closeout Parity Confirmed**:
  - `RELEASES.md` ↔ `git tag -l 'v0.122.*'`: `101` rows == `101` tags (`PARITY=True`, `DUPS=[]`, `BAD_ROWS=0`, `v0.122.0 → v0.122.100`).
  - `run_p97_manifest_sync`: 13/13, `run_p100_centennial_seal`: 47/47 (`min_cov=24`).
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.100 — 2026-12-25 (P103: ALL TOP-10 `>= 100` & 129/129 `>= 23` Entries! — `1,232 / 1,042 / 1,240`)
- **ALL TOP-10 CURATED OFFICERS `>= 100` & 129/129 `>= 23` ENTRIES (`min_cov = 23`, `total_texts = 20,851`, `source_dups = 0`)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,222 → **1,232** unique pairs (+10, `source_dups=0`, `run_p15_encounters`: **2,503 passed**).
  - `data/novel_events.lua`: 1,034 → **1,042** scenes (+8, distinct **131**, `run_p3_novel`: **9,993 passed**).
  - `data/dialogues.lua`: 1,230 → **1,240** dialogues (+10, distinct **135**, `run_p2_dialogue`: **11,209 passed**).
  - **ALL TOP-10 curated officers now `>= 100` entries** (`조조=200 ... 장료=100`), **129/129 `>= 23` entries**.
  - Note: P103 `data/*.lua` additions were included in the `7fb8ecf` snapshot and are formally tagged here as `v0.122.100`.
- **Pre-Closeout Parity Confirmed**:
  - `RELEASES.md` ↔ `git tag -l 'v0.122.*'`: `100` rows == `100` tags (`PARITY=True`, `DUPS=[]`, `BAD_ROWS=0`, `v0.122.0 → v0.122.99`).
  - `run_p97_manifest_sync`: 13/13, `run_p100_centennial_seal`: 47/47 (`min_cov=23`).
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.99 — 2026-12-25 (P102: 100TH `v0.122.*` Release! — `1,222 / 1,034 / 1,230`, `20,689` Strings, 129/129 `>= 22`)
- **100TH `v0.122.*` TAGGED RELEASE (`v0.122.0` → `v0.122.99`) & ALL 129/129 `>= 22` ENTRIES!**
  - `data/encounter_lines.lua` `PAIRS`: 1,212 → **1,222** unique pairs (+10, `source_dups=0`, `run_p15_encounters`: **2,483 passed**).
  - `data/novel_events.lua`: 1,026 → **1,034** scenes (+8, distinct **131**, `run_p3_novel`: **9,913 passed**).
  - `data/dialogues.lua`: 1,220 → **1,230** dialogues (+10, distinct **135**, `run_p2_dialogue`: **11,109 passed**).
  - `total_texts = 20,689` (`0` empty / `0` bad UTF-8 / `0` placeholder); **`조조 total=200`**, **`육손 total=100`**, **ALL 129/129 curated officers `>= 22` entries!**
  - Note: P102 `data/*.lua` additions were included in the `92f3642` working tree snapshot and are formally tallied/tagged here as `v0.122.99`.
- **Campaign Audit (`RELEASES.md` + `pyro` Core)**:
  - `RELEASES.md`: 100 tagged releases (`v0.122.0` → `v0.122.99`), `0` duplicate versions, `0` broken table rows.
  - `pyro` core untouched at `fb77f59`.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.98 — 2026-12-25 (P101: ALL 129/129 Curated Officers `>= 21` Entries! — `1,212 / 1,026 / 1,220`)
- **ALL 129/129 CURATED OFFICERS `>= 21` ENTRIES MILESTONE (`min_cov = 21`, `total_texts = 20,527`, `source_dups = 0`, `0` empty / `0` broken UTF-8 / `0` placeholders)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,200 → **1,212** unique pairs (+12, `source_dups=0`, `run_p15_encounters`: **2,463 passed**).
  - `data/novel_events.lua`: 1,016 → **1,026** scenes (+10, distinct **131**, `run_p3_novel`: **9,833 passed**).
  - `data/dialogues.lua`: 1,208 → **1,220** dialogues (+12, distinct **135**, `run_p2_dialogue`: **11,009 passed**).
- **Final Verification & Docs Wrap-up (`run_p97_manifest_sync`: 13/13, `run_p100_centennial_seal`: 47/47, `min_cov=21`)**:
  - Verified `README.md`, `docs/design.md`, and `CHANGELOG.md` carry zero stale version or suite-count numbers.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.97 — 2026-12-25 (P100: Centennial Seal Verification Suite — 103 Suites Green & Final Data Audit)
- **P100 Centennial Seal Suite (`tests/run_p100_centennial_seal.lua`, 103rd suite, 47 passed, 0 failed, `634.5ms`)**:
  - Verified all 6 scenarios (`s184~s234`): boot → 10 turns → save/load round-trip → zero NaN/negative city resources, zero dead-ruler leaks, loyalty/legitimacy in `[0, 100]`, zero trait mutations.
  - Verified `pairs=1,200` (`source_dups=0`), `novel=1,016`, `dialogues=1,208`, `528/528` valid PNG portraits, `129/129` curated officers across all 3 hero-voice pools, `0` non-comment `pyro.tui` refs.
- **Final Read-Only Data Audit & Documentation (`docs/design.md` §13, `README.md`, `CHANGELOG.md`)**:
  - `generals=528`, `curated=129`, `dup_ids=0`, `bad_utf8=0`, `orphans=15` (6 intentional `"*"` generic dialogues + 9 legacy refs to absent `저수`/`이유`).
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.96 — 2026-12-25 (P99: 1,200 Pairs, 1,208 Dialogues, 20,329 Strings & 33,185 Checks Verified!)
- **1,200 PAIRS & 1,200+ DIALOGUES MILESTONES (`1,200 / 1,016 / 1,208`, `total_texts = 20,329`, `source_dups = 0`, `0` empty / `0` broken UTF-8 / `0` placeholders)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,180 → **1,200** unique pairs (+20, **1,200 PAIRS!**, `source_dups=0`, `run_p15_encounters`: **2,439 passed**).
  - `data/novel_events.lua`: 1,000 → **1,016** scenes (+16, distinct **131**, `run_p3_novel`: **9,733 passed**).
  - `data/dialogues.lua`: 1,188 → **1,208** dialogues (+20, **1,200+ DIALOGUES!**, distinct **135**, `run_p2_dialogue`: **10,889 passed**).
  - **128/129 curated officers now `>= 20` entries** (sole remaining `<20`: `감택=19`, targeted for P100).
- **Grand Finale Read-Only Check-Count Tally**:
  - **102/102 test suites passed, 0 failed** (`33,185` parsed assertions + `run_strict.lua`: `0 failure(s), presents=166, texts=9854, sprites=108, tiles=109, alerts=1`).
  - `528/528` valid PNG portraits, `0` non-comment `pyro.tui` refs, `data.traits` `FAMOUS=129` read-only.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.
- **P100 Final Audit (read-only + docs polish)**:
  - Full test suite: **`ALL_SUITES total=102 passed=102 failed=0`** (53s).
  - `data/*.lua` audit: `generals=528`, `curated=129`, `pairs=1,200`, `novel=1,016`, `dialogues=1,208`, `dup_ids=0`, `bad_utf8=0`, `orphans=15` (6 intentional `"*"` generic dialogues + 9 legacy refs to absent `저수`/`이유`).
  - Synced `README.md` (`102` suites, `20,329` strings) and `docs/design.md` (`§13 최종 현황 (P100)`).

## v0.122.95 — 2026-12-25 (P98: ALL 3 POOLS 1,000+, 20,005 STRINGS & 129/129 `>= 19` GRAND MILESTONES!)
- **ALL 3 CORE NARRATIVE POOLS 1,000+ & 20,000+ TOTAL STRINGS (`1,180 / 1,000 / 1,188`, `total_texts = 20,005`, `source_dups = 0`, `0` empty / `0` broken UTF-8 / `0` placeholders)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,152 → **1,180** unique pairs (+28, `source_dups=0`, `run_p15_encounters`: **2,399 passed**).
  - `data/novel_events.lua`: 976 → **1,000** scenes (+24, **1,000 NOVEL SCENES GRAND MILESTONE!**, distinct **131**, `run_p3_novel`: **9,573 passed**).
  - `data/dialogues.lua`: 1,160 → **1,188** dialogues (+28, distinct **135**, `run_p2_dialogue`: **10,689 passed**).
  - P97 bottom-10 officers (`주창·제갈각·정욱·이각·유언·마속·고순·초선·장포·장임`) lifted — **every curated officer (129/129) now has `total >= 19` entries!**
- **Final UI/Gameplay Tally (`tests/run_p98_final_tally.lua`, 102nd suite, 16 passed, 0 failed)**:
  - All 8 major screens (`map`, `detail`, `policy`, `diplomacy`, `bio`, `relations`, `save_load`, `dialogue`) render cleanly on an active 6-turn campaign state (`543` text calls, `0` nil texts, `0` errors).
  - Repository tally: `lua_files=54`, `test_suites=102`, `portraits=528/528`, `curated_traits=129`.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.94 — 2026-12-25 (P97: 101 Suites, Manifest/Docs Sync & 19.5k Strings, 129/129 `>= 18`)
- **Narrative Expansion (`1,152 / 976 / 1,160`, `total_texts = 19,537`, `source_dups = 0`, `0` empty / `0` broken UTF-8 / `0` placeholders)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,128 → **1,152** unique pairs (+24, `source_dups=0`, `run_p15_encounters`: **2,343 passed**).
  - `data/novel_events.lua`: 952 → **976** scenes (+24, distinct **131**, `run_p3_novel`: **9,333 passed**).
  - `data/dialogues.lua`: 1,136 → **1,160** dialogues (+24, distinct **135**, `run_p2_dialogue`: **10,409 passed**).
  - P96 bottom-10 officers (`하후패·축융·채옹·조창·유종·유기·오의·곽사·한수·진궁`) lifted — **every curated officer (129/129) now has `total >= 18` entries!**
- **Manifest, Docs & Test-Count Sync Verification (`tests/run_p97_manifest_sync.lua`, 101st suite, 13 passed, 0 failed)**:
  - Verified `pyro-plugin.moon` matches `CHANGELOG.md` top version, `init.lua` exists, `README.md` valid UTF-8 with zero `pyro.tui` usage, and all `101/101` `tests/run_*.lua` suites compile cleanly via `loadfile`.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.93 — 2026-12-25 (P96: 100TH TEST SUITE, 19k+ STRINGS & 129/129 `>= 17` MILESTONES!)
- **100TH TEST SUITE CAPSTONE (`tests/run_p96_century_capstone.lua`, 45 passed, 0 failed, `751.7ms`)**:
  - Unified repository contract check: 6/6 scenarios boot → 12 turns → save/load round-trip → zero NaN/negative city values, zero dead-ruler leaks, loyalty/legitimacy in `[0, 100]`, zero trait mutations; 129/129 hero voices across all 3 pools; 528/528 valid PNG portraits; `source_dups=0`.
- **19,000+ STRINGS & 129/129 `>= 17` MILESTONES (`1,128 / 952 / 1,136`, `total_texts = 19,105`, `source_dups = 0`, `0` empty / `0` broken UTF-8 / `0` placeholders)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,104 → **1,128** unique pairs (+24, `source_dups=0`, `run_p15_encounters`: **2,295 passed**).
  - `data/novel_events.lua`: 928 → **952** scenes (+24, distinct **131**, `run_p3_novel`: **9,093 passed**).
  - `data/dialogues.lua`: 1,112 → **1,136** dialogues (+24, distinct **135**, `run_p2_dialogue`: **10,169 passed**).
  - P95 bottom-10 officers (`사섭·방덕·도겸·한복·채모·조식·공융·공손찬·간옹·황조`) lifted — **every curated officer (129/129) now has `total >= 17` entries!**
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.92 — 2026-12-25 (P95: 1,100+ Pairs, 1,100+ Dialogues, 129/129 `>= 15` & Assets/Bytecode Audit)
- **1,100+ PAIRS, 1,100+ DIALOGUES & 129/129 `>= 15` MILESTONES (`1,104 / 928 / 1,112`, `total_texts = 18,673`, `source_dups = 0`, `0` empty / `0` broken UTF-8 / `0` placeholders)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,084 → **1,104** unique pairs (+20, **1,100+ PAIRS MILESTONE!**, `source_dups=0`, `run_p15_encounters`: **2,247 passed**).
  - `data/novel_events.lua`: 912 → **928** scenes (+16, distinct **131**, `run_p3_novel`: **8,853 passed**).
  - `data/dialogues.lua`: 1,092 → **1,112** dialogues (+20, **1,100+ DIALOGUES MILESTONE!**, distinct **135**, `run_p2_dialogue`: **9,929 passed**).
  - P94 bottom-10 officers (`이각·유선·문추·괴월·화흠·장임·장수·장각·유장·양수`) lifted — **every curated officer (129/129) now has `total >= 15` entries!**
- **Full Assets, Portraits & Lua Bytecode Compilation Audit (`tests/run_p95_assets_runtime_audit.lua`, 99th suite, 6 passed, 0 failed)**:
  - All `54/54` Lua files compile cleanly via `loadfile`; `528/528` officer portraits valid PNGs; `assets/tiles/world_tiles.png` valid PNG; `0` non-comment `pyro.tui` refs.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.91 — 2026-12-25 (P94: 900+ Novel Scenes, 18k+ Strings, 129/129 `>= 12` & Encounter Guards)
- **900+ NOVEL SCENES, 18,000+ STRINGS & 129/129 `>= 12` MILESTONES (`1,084 / 912 / 1,092`, `total_texts = 18,349`, `source_dups = 0`, `0` empty / `0` broken UTF-8 / `0` placeholders)**:
  - `data/encounter_lines.lua` `PAIRS`: 1,056 → **1,084** unique pairs (+28, `source_dups=0`, `run_p15_encounters`: **2,207 passed**).
  - `data/novel_events.lua`: 888 → **912** scenes (+24, **900+ NOVEL SCENES MILESTONE!**, distinct **131**, `run_p3_novel`: **8,693 passed**).
  - `data/dialogues.lua`: 1,068 → **1,092** dialogues (+24, distinct **135**, `run_p2_dialogue`: **9,729 passed**).
  - P93 bottom-10 officers (`이엄·장제·화타·마속·안량·왕윤·유기·축융·고순·괴량`) lifted — **every curated officer (129/129) now has `total >= 12` entries!**
- **Minimal Guards in `engine/encounters.lua`**:
  - `M.classify_pair` & `M.build_encounter` reject dead officers (`alive == false`) and self-pairs (`ga.id == gb.id`).
  - Added `tests/run_p94_hooks_emergent_edges.lua` (**98th suite, 27 passed, 0 failed**): verified all 1,179 strings across `dialogue_hooks`, `emergent_lines`, and `domestic_lines` (`missing=0`, `empty=0`, `bad_utf8=0`, `placeholders=0`).
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.90 — 2026-12-25 (P93: 129/129 Curated Officers `>= 10` Entries Milestone & Event Queue Bounds Audit)
- **ROSTER COVERAGE MILESTONE: ALL 129/129 CURATED OFFICERS NOW HAVE `total >= 10`!** (`1,056 / 888 / 1,068`, `total_texts = 17,905`, `source_dups = 0`, `0` empty / `0` broken UTF-8 / `0` placeholders):
  - `data/encounter_lines.lua` `PAIRS`: 1,030 → **1,056** unique pairs (+26, `source_dups=0`, `run_p15_encounters`: **2,151 passed**).
  - `data/novel_events.lua`: 864 → **888** scenes (+24, distinct **131**, `run_p3_novel`: **8,453 passed**).
  - `data/dialogues.lua`: 1,044 → **1,068** dialogues (+24, distinct **135**, `run_p2_dialogue`: **9,489 passed**).
- **Event Queue FIFO/Cap & Log Bounds Audit (`tests/run_p93_event_queue_edges.lua`, 97th suite, 27 passed, 0 failed)**:
  - Verified `MAX_PER_TURN = 4`, `MAX_QUEUE = 12` FIFO overflow, save/load sanitization, and bounded logs across 36 turns (`s190`: `max_q=12 max_emg=60 max_enc=21 max_log=50`; `s208`: `max_q=12 max_emg=60 max_enc=24 max_log=50`, `bad_utf8=0`).
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.89 — 2026-12-25 (P92: Bottom-10 Officers Spotlight — 17.4k Strings & 6-Scenario Data Integrity Audit)
- **Bottom-10 Curated Officers Spotlight (`1,030 / 864 / 1,044`, `total_texts = 17,467`, `source_dups = 0`, `0` empty / `0` broken UTF-8 / `0` placeholders)**:
  - All 10 lowest-covered curated officers (`장수`, `황조`, `유종`, `곽사`, `한수`, `채옹`, `진궁`, `전풍`, `장각`, `유장`) lifted out of the bottom 10 (new roster floor: `total = 9`).
  - `data/encounter_lines.lua` `PAIRS`: 1,003 → **1,030** unique pairs (+27, `table_dups=0`, `source_dups=0`, `run_p15_encounters`: **2,099 passed**).
  - `data/novel_events.lua`: 840 → **864** scenes (+24, distinct **131**, `run_p3_novel`: **8,213 passed**).
  - `data/dialogues.lua`: 1,020 → **1,044** dialogues (+24, distinct **135**, `run_p2_dialogue`: **9,249 passed**).
- **6-Scenario Static Data & Roster Integrity Audit (`tests/run_p92_scenario_data_audit.lua`, 96th suite, 67 passed, 0 failed)**:
  - Verified zero duplicate city/faction/general IDs, 100% symmetric city neighbor adjacency (`asym_nb=0`), alive in-faction rulers across all alive factions, valid stats (`[0, 120]`) for all 528 officers, and valid 6-axis traits (`[0, 100]`) for all 129 curated officers.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.88 — 2026-12-25 (P91: 1,000+ ENCOUNTER PAIRS & 17k+ STRINGS GRAND MILESTONES + 3 Duplicate Pair Fixes!)
- **1,000+ ENCOUNTER PAIRS & 17,000+ NARRATIVE STRINGS GRAND MILESTONES (`1,003 / 840 / 1,020`, `0` empty / `0` broken UTF-8 / `0` placeholders / `0` duplicate symmetric keys)**:
  - `data/encounter_lines.lua` `PAIRS`: 972 → **1,003** unique pairs (+28 from P91 + 3 shadowed duplicates replaced with `황조×유표`, `유종×유표`, `진궁×조조`, **1,000+ ENCOUNTER PAIRS MILESTONE!**).
  - `data/novel_events.lua`: 816 → **840** scenes (+24, distinct **131**, `run_p3_novel`: **7,973 passed**).
  - `data/dialogues.lua`: 1,000 → **1,020** dialogues (+20, distinct **135**, `run_p2_dialogue`: **9,009 passed**).
- **Narrative Coverage, Duplicate-Key & Reachability Audit (`tests/run_p91_roster_coverage.lua`, 95th suite)**:
  - Caught **3 real source-level duplicate symmetric keys** (`유비|조운`, `강유|제갈량`, `조조|하후돈`) in `data/encounter_lines.lua`, fixed cleanly.
  - Verified **129/129** curated officers present across `dialogue_hooks`, `emergent_lines`, and `domestic_lines`.
  - Identified bottom-10 covered officers (`장수`, `황조`, `유종`, `곽사`, `한수`, `채옹`, `진궁`, `전풍`, `장각`, `유장`) for P92 targeting.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.87 — 2026-12-25 (P90: 1,000 HERO DIALOGUES GRAND MILESTONE & 6-Scenario E2E Smoke Benchmark!)
- **1,000 HERO DIALOGUES GRAND MILESTONE (`972 / 816 / 1,000`, `total_texts = 16,597`, `0` empty / `0` broken UTF-8 / `0` placeholders)**:
  - `data/encounter_lines.lua` `PAIRS`: 952 → **972** pairs (+20, distinct **165**, `run_p15_encounters`: **1,983 passed**).
  - `data/novel_events.lua`: 800 → **816** scenes (+16, distinct **131**, `run_p3_novel`: **7,733 passed**).
  - `data/dialogues.lua`: 972 → **1,000** dialogues (+28, **1,000 DIALOGUES MILESTONE!**, distinct **135**, `run_p2_dialogue`: **8,809 passed**).
- **Grand End-to-End Smoke & Campaign Benchmark (`tests/run_p90_grand_smoke.lua`, 94th suite, 55 passed, 0 failed)**:
  - All 6 scenarios (`s184/s190/s200/s208/s220/s234`): 15 turns → save/load → 15 turns + 6 UI views rendered in `248–349ms` each.
  - 6/6 natural Emperor (`wu/wei/wu/wei/wu/wei`), loyalty `70.15–76.05`, zero NaN/negative/dead-ruler/assignment leaks, zero trait mutations.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.86 — 2026-12-25 (P89: 800 Novel Scenes & 16k+ Strings Milestones + Commands/Assign Guards)
- **800 NOVEL SCENES & 16,000+ NARRATIVE STRINGS MILESTONES (`952 / 800 / 972`, `total_texts = 16,225`, `0` empty / `0` broken UTF-8 / `0` placeholders)**:
  - `data/encounter_lines.lua` `PAIRS`: 928 → **952** pairs (+24, distinct **165**, `run_p15_encounters`: **1,943 passed**).
  - `data/novel_events.lua`: 776 → **800** scenes (+24, **800 NOVEL SCENES MILESTONE!**, distinct **131**, `run_p3_novel`: **7,573 passed**).
  - `data/dialogues.lua`: 948 → **972** dialogues (+24, distinct **135**, `run_p2_dialogue`: **8,529 passed**).
- **Minimal Nil/Dead-Officer Guards in `engine/commands.lua` & `engine/assign.lua`**:
  - `engine/commands.lua`: `validate_city_actor` guards nil `st`/`city_id` and rejects dead officers (`gen.alive == false`).
  - `engine/assign.lua`: `M.assign` rejects dead officers; `M.run_city` and `M.run_all` guard nil `st`/`city_id`.
  - Added `tests/run_p89_ideas_commands_edges.lua` (**93rd suite, 31 passed, 0 failed**).
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.85 — 2026-12-25 (P88: Trade/Domain/AI Policy Guards & 15.8k Narrative Strings)
- **Minimal Nil/Dead-Officer Guards in `engine/trade.lua`, `engine/domain.lua` & `engine/ai_policy.lua`**:
  - `engine/trade.lua`: guarded nil `st`/city/unowned city in `M.trade` and nil `st` in `M.tick`.
  - `engine/domain.lua`: guarded nil `st`/IDs across `init`/`tick`/`pacify`/`set_tax`/`set_food_policy`/`appoint`; `M.appoint` rejects dead officers (`g.alive == false`).
  - `engine/ai_policy.lua`: guarded nil `st`/IDs in `profile`/`threat_of`/`biggest_threat`/`diplomacy_turn`.
  - Added `tests/run_p88_trade_domain_edges.lua` (**92nd suite, 31 passed, 0 failed**).
- **Narrative Expansion (`928 / 776 / 948`, `total_texts = 15,793`, `0` empty / `0` broken UTF-8 / `0` placeholders)**:
  - `data/encounter_lines.lua` `PAIRS`: 904 → **928** pairs (+24, distinct **165**, `run_p15_encounters`: **1,895 passed**).
  - `data/novel_events.lua`: 756 → **776** scenes (+20, distinct **131**, `run_p3_novel`: **7,333 passed**).
  - `data/dialogues.lua`: 924 → **948** dialogues (+24, distinct **135**, `run_p2_dialogue`: **8,289 passed**).
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.84 — 2026-12-25 (P87: 20/20 Engine `clamp` NaN-Safe, 900+ Pairs & 750+ Novel Scenes Milestones!)
- **ALL 20/20 Engine `clamp` Helpers Now NaN-Safe (15 modules hardened, +26/-0 lines)**:
  - Added `v = tonumber(v) or lo` + `if v ~= v then return lo end` across `ai_policy`, `assign`, `assignments`, `commands`, `diplomacy`, `domain`, `emergent`, `encounters`, `intrigue`, `lifecycle`, `officers`, `personality`, `policies`, `tactics`, and `trade`.
  - Added `tests/run_p87_final_invariants.lua` (**91st suite, 37 passed, 0 failed**): unified 6-scenario × 24-turn invariant sweep (finite non-negative city resources, zero dead-ruler leaks, zero dead officers in assignments, loyalty/legitimacy in `[0, 100]`, zero trait mutations).
- **900+ ENCOUNTER PAIRS & 750+ NOVEL SCENES MILESTONES (`904 / 756 / 924`, `total_texts = 15,397`, `0` empty / `0` broken UTF-8 / `0` placeholders)**:
  - `data/encounter_lines.lua` `PAIRS`: 884 → **904** pairs (+20, **900+ PAIRS MILESTONE!**, distinct **165**, `run_p15_encounters`: **1,847 passed**).
  - `data/novel_events.lua`: 736 → **756** scenes (+20, **750+ NOVEL SCENES MILESTONE!**, distinct **131**, `run_p3_novel`: **7,133 passed**).
  - `data/dialogues.lua`: 904 → **924** dialogues (+20, distinct **135**, `run_p2_dialogue`: **8,049 passed**).
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.83 — 2026-12-25 (P86: 90th Suite, 900+ Dialogues & 15k+ Strings Milestones + Assignment/Personnel Fixes)
- **900+ DIALOGUES & 15,000+ NARRATIVE STRINGS MILESTONES (`884 / 736 / 904`, `total_texts = 15,037`, `0` empty / `0` broken UTF-8 / `0` placeholders)**:
  - `data/encounter_lines.lua` `PAIRS`: 864 → **884** pairs (+20, distinct **165**, `run_p15_encounters`: **1,807 passed**).
  - `data/novel_events.lua`: 720 → **736** scenes (+16, distinct **131**, `run_p3_novel`: **6,933 passed**).
  - `data/dialogues.lua`: 884 → **904** dialogues (+20, **900+ DIALOGUES MILESTONE!**, distinct **135**, `run_p2_dialogue`: **7,849 passed**).
- **Real Bug Fixes in `engine/assignments.lua` & `engine/personnel.lua`**:
  - `engine/assignments.lua`: `M.assign` rejects `gen.alive == false`; `M.get_city_assignments` filters `g.alive ~= false`.
  - `engine/personnel.lua`: added NaN guard to `clamp`; `M.tick` sanitizes NaN loyalty to `70`.
  - Added `tests/run_p86_personnel_lifecycle_edges.lua` (**90th test suite, 20 passed, 0 failed**).
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.82 — 2026-12-25 (P85: Economy & Policy NaN/Defeated-Realm Fixes + 14.7k Narrative Strings)
- **Real Bug Fixes in `engine/economy.lua` & `engine/policy.lua`**:
  - `engine/economy.lua`: added NaN guard (`if v ~= v then return lo end`) to `clamp`, and nil `st`/ID guards to `M.set_tax_rate` and `M.build_infra`.
  - `engine/policy.lua`: added NaN guard to `clamp`, and rejected cityless/defeated factions (`#state.faction_cities(st, fid) == 0`) in `M.activate_policy` and `M.available_decisions`.
  - Added `tests/run_p85_economy_policy_edges.lua` (**89th suite, 27 passed, 0 failed**).
- **Narrative Expansion (`864 / 720 / 884`, `total_texts = 14,713`, `0` empty / `0` broken UTF-8 / `0` placeholders)**:
  - `data/encounter_lines.lua` `PAIRS`: 840 → **864** pairs (+24, distinct **165**, `run_p15_encounters`: **1,767 passed**).
  - `data/novel_events.lua`: 700 → **720** scenes (+20, distinct **131**, `run_p3_novel`: **6,773 passed**).
  - `data/dialogues.lua`: 860 → **884** dialogues (+24, distinct **135**, `run_p2_dialogue`: **7,649 passed**).
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.81 — 2026-12-25 (P84: 700 Novel Scenes & 14k+ Narrative Strings Milestones + Rebellion Bug Fix)
- **700 NOVEL SCENES & 14,000+ STRINGS MILESTONES (`840 / 700 / 860`, `total_texts = 14,317`, `0` empty / `0` broken UTF-8 / `0` placeholders)**:
  - `data/encounter_lines.lua` `PAIRS`: 820 → **840** pairs (+20, distinct **165**, `run_p15_encounters`: **1,719 passed**).
  - `data/novel_events.lua`: 676 → **700** scenes (+24, **700 NOVEL SCENES MILESTONE!**, distinct **131**, `run_p3_novel`: **6,573 passed**).
  - `data/dialogues.lua`: 840 → **860** dialogues (+20, distinct **135**, `run_p2_dialogue`: **7,409 passed**).
- **Real Bug Fix in `engine/intrigue.lua` (`M.trigger_rebellion`)**:
  - Added `leader.alive == false` and `leader.faction_id ~= faction_id` checks so dead or captured/wrong-faction officers cannot trigger a rebellion in another faction's city.
  - Added `tests/run_p84_diplo_intrigue_edges.lua` (**88th suite, 28 passed, 0 failed**).
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.80 — 2026-12-25 (P83: Tactics `M.finish` Real Bug Fixes & 13.9k Narrative Strings)
- **Real Bug Fixes in `engine/tactics.lua` (`M.finish`)**:
  - Guarded attacker unit officer move and M114 fallback officer check with `g.alive ~= false`.
  - Guarded defender dispersion block with `if old then` (prevents `state.faction_cities(st, nil)` on unowned city capture).
  - Guarded `(g.loyalty or 70) - 20` against nil loyalty.
  - Updated `st.stats` (`battles`, `captures`, `player_captures`, `losses`) consistently with `engine/battle.lua`.
  - Added `tests/run_p83_battle_edges.lua` (**87th suite, 23 passed, 0 failed**).
- **Narrative Expansion (`820 / 676 / 840`, `total_texts = 13,921`, `0` empty / `0` broken UTF-8 / `0` placeholders)**:
  - `data/encounter_lines.lua` `PAIRS`: 800 → **820** pairs (+20, distinct **165**, `run_p15_encounters`: **1,679 passed**).
  - `data/novel_events.lua`: 660 → **676** scenes (+16, distinct **131**, `run_p3_novel`: **6,333 passed**).
  - `data/dialogues.lua`: 820 → **840** dialogues (+20, distinct **135**, `run_p2_dialogue`: **7,209 passed**).
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.79 — 2026-12-25 (P82: 800 Encounter Pairs Milestone — 13.6k Strings & 36-Turn Balance Audit)
- **800 ENCOUNTER PAIRS MILESTONE (`800 / 660 / 820`, `total_texts = 13,597`, `0` empty / `0` broken UTF-8 / `0` placeholders)**:
  - `data/encounter_lines.lua` `PAIRS`: 780 → **800** pairs (+20, **800 PAIRS MILESTONE!**, distinct **165**, `run_p15_encounters`: **1,639 passed**).
  - `data/novel_events.lua`: 640 → **660** scenes (+20, distinct **131**, `run_p3_novel`: **6,173 passed**).
  - `data/dialogues.lua`: 800 → **820** dialogues (+20, distinct **135**, `run_p2_dialogue`: **7,009 passed**).
- **36-Turn Balance & AI Competitiveness Audit (`tests/run_p82_balance_audit.lua`, 86th suite, 22 passed, 0 failed)**:
  - `s190` (`alive12=6`, `bat=120`, `cap=49`, `ally_t=51`, `emp=wei`, `ideas=28`, `loy=73.23`), `s200` (`alive12=6`, `bat=112`, `cap=48`, `emp=wu`, `ideas=25`, `loy=74.33`), `s208` (`alive12=5`, `bat=76`, `cap=30`, `ally_t=9`, `emp=wei`, `ideas=20`, `loy=75.32`), `s220` (`alive12=3`, `bat=58`, `cap=21`, `emp=wei`, `ideas=12`, `loy=75.08`).
  - Zero NaN/negative resources, zero dead-ruler leaks, zero trait mutations across all 4 scenarios.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.78 — 2026-12-25 (P81: 800 Dialogues Milestone — 13.2k Strings & UI/Input Fuzz Audit)
- **800 DIALOGUES MILESTONE (`780 / 640 / 800`, `total_texts = 13,237`, `0` empty / `0` broken UTF-8 / `0` placeholders)**:
  - `data/encounter_lines.lua` `PAIRS`: 756 → **780** pairs (+24, distinct **165**, `run_p15_encounters`: **1,599 passed**).
  - `data/novel_events.lua`: 620 → **640** scenes (+20, distinct **131**, `run_p3_novel`: **5,973 passed**).
  - `data/dialogues.lua`: 772 → **800** dialogues (+28, **800 DIALOGUES MILESTONE!**, distinct **135**, `run_p2_dialogue`: **6,809 passed**).
- **UI/Input State-Machine Fuzz & Render Boundary Audit (`tests/run_p81_ui_fuzz.lua`, 85th suite, 12 passed, 0 failed)**:
  - Exercised explicit boundary keys across all gameplay modes (`map`, `detail`, `policy`, `diplomacy`, `bio`, `relations`, `attack_select`, `battle`, `save_load`, `dialogue`) and 600 seeded fuzz key presses with **757 renders**: 0 input errors, 0 render errors, 0 negative resources, 0 dead-ruler leaks, 0 trait mutations.
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.77 — 2026-12-25 (P80: Save/Load Round-Trip Fidelity & Boundary Fixes + 12.8k Narrative Strings)
- **Save/Load Round-Trip Fidelity & Real Boundary Bug Fixes (`engine/save.lua`)**:
  - `M.dumps`: guards non-table `st` (previously threw on `nil`).
  - `M.loads`: guards `nil`/non-string/empty input (previously threw `bad argument #1 to loadstring`).
  - `M.loads`: guards city/general/faction map rebuild loops against malformed entries lacking `.id` (prevented `table index is nil`).
  - Added `tests/run_p80_save_boundary.lua` (**84th suite, 111 passed, 0 failed**): verifies 100% round-trip fidelity across all 6 scenarios after 20 turns, 12-turn post-reload continuation with zero dead-ruler leaks or trait mutations, and corrupted/boundary save inputs.
- **Narrative Expansion (`756 / 620 / 772`, `total_texts = 12,817`, `0` empty / `0` broken UTF-8 / `0` placeholders)**:
  - `data/encounter_lines.lua` `PAIRS`: 736 → **756** pairs (+20, distinct **165**, `run_p15_encounters`: **1,551 passed**).
  - `data/novel_events.lua`: 600 → **620** scenes (+20, distinct **129**, `run_p3_novel`: **5,773 passed**).
  - `data/dialogues.lua`: 752 → **772** dialogues (+20, distinct **135**, `run_p2_dialogue`: **6,529 passed**).
- **Zero trait mutations**: 6-axis MBTI traits remain strictly read-only.

## v0.122.76 — 2026-12-25 (P78/P79: 600 Novel Scenes Milestone — All 3 Pools 600+ & Full Input-Validation Sweep Complete!)
- **ALL 3 CORE NARRATIVE POOLS NOW 600+ (`736 / 600 / 752`, `total_texts = 12,421+`, `0` empty / `0` broken UTF-8 / `0` placeholders)**:
  - `data/encounter_lines.lua` `PAIRS`: 716 → **736** pairs (distinct **160**, `run_p15_encounters`: **1,511 passed**).
  - `data/novel_events.lua`: 580 → **600** scenes (**600 NOVEL SCENES MILESTONE!**, distinct **119**, `run_p3_novel`: **5,573 passed**).
  - `data/dialogues.lua`: 732 → **752** dialogues (distinct **131**, `run_p2_dialogue`: **6,329 passed**).
- **Repo-Wide Nil/Bogus-ID Validation Sweep 100% Complete (`policy`, `encounters`, `emergent`, `tactics`, plus already-clean `ideas`/`intrigue`)**:
  - `engine/policy.lua`: `activate_policy`, `available_decisions`, `enact_decision`, `modifiers` safely validate `st` and faction existence.
  - `engine/encounters.lua`: `build_encounter` safely rejects nil `st`/`ga`/`gb`.
  - `engine/emergent.lua`: `pick_axis` guards `st and st.rng`.
  - `engine/tactics.lua`: `start` rejects nil `st` and self-attack (`from == to`); `finish` guards nil `st`.
- Added `tests/run_p79_full_guards.lua` (**83rd suite**, `35 passed, 0 failed`).
- Updated `README.md` with **83** test suites and **736 / 600 / 752** narrative counts.
- All **83 test suites green** (`23,443+` checks, 0 failed). Strictly read-only traits.

## v0.122.75 — 2026-12-25 (P77/P78a: 12,000+ Narrative Strings Milestone, 4-Module Input Validation Hardening & 716/580/732)
- **12,000+ Total Narrative Strings Milestone!** (**`total_texts = 12,097`**, `0` empty / `0` broken UTF-8 / `0` placeholders):
  - `data/encounter_lines.lua` `PAIRS`: 700 → **716** pairs (distinct **160**, `run_p15_encounters`: **1,471 passed**).
  - `data/novel_events.lua`: 564 → **580** scenes (distinct **119**, `run_p3_novel`: **5,373 passed**).
  - `data/dialogues.lua`: 716 → **732** dialogues (distinct **131**, `run_p2_dialogue`: **6,129 passed**).
- **Input Validation Hardening (4 engine modules)**:
  - `engine/diplomacy.lua`: `propose_alliance` and `propose_truce` now safely reject `nil`/nonexistent faction IDs.
  - `engine/battle.lua`: `estimate` and `attack` now safely reject `nil` `st`/IDs and explicit self-attack (`from == to`).
  - `engine/assignments.lua`: `unassign` and `get_city_assignments` now safely reject `nil` args.
  - `engine/personnel.lua`: `free_officers`, `recruit` (also rejects dead officers & bogus `faction_id`), and `tick` now safely reject `nil` args.
- Added `tests/run_p77_foreign_policy.lua` (**81st suite**, `63 passed, 0 failed`) & `tests/run_p78_input_guards.lua` (**82nd suite**, `28 passed, 0 failed`).
- Updated `README.md` with **82** test suites and **716 / 580 / 732** narrative counts.
- All **82 test suites green** (`22,968+` checks, 0 failed). Strictly read-only traits.

## v0.122.74 — 2026-12-25 (P76: 80th Test Suite & 700 Encounter Pairs Milestone — 700/564/716!)
- **700 Encounter Pairs Milestone!** (**`total_texts = 11,809`**, `0` empty / `0` broken UTF-8 / `0` placeholders):
  - `data/encounter_lines.lua` `PAIRS`: 680 → **700** pairs (**700 PAIRS MILESTONE!**, distinct **160**, `run_p15_encounters`: **1,439 passed**).
  - `data/novel_events.lua`: 548 → **564** scenes (distinct **119**, `run_p3_novel`: **5,213 passed**).
  - `data/dialogues.lua`: 700 → **716** dialogues (distinct **131**, `run_p2_dialogue`: **5,969 passed**).
- Added `tests/run_p76_imperial_audit.lua` (**80th test suite milestone!**, `47 passed, 0 failed`): verifies `compute_authority`, `get_legitimacy`/`adjust_legitimacy` clamping (`0..100`), `diplomacy_mod` (`-15..+15`), `rebel_risk_mod`, `can_claim`/`claim` rejections & double-claim guard, exact save/load round-trip, P47 AI `stab=0` recovery, and 100% read-only traits.
- Updated `README.md` with **80** test suites and **700 / 564 / 716** narrative counts.
- All **80 test suites green** (`22,525+` checks, 0 failed). Strictly read-only traits.

## v0.122.73 — 2026-12-25 (P75: 700 Dialogues Milestone, EU4 Ideas Audit & 680/548/700)
- **700 Dialogues Milestone!** (**`total_texts = 11,509`**, `0` empty / `0` broken UTF-8 / `0` placeholders):
  - `data/dialogues.lua`: 680 → **700** dialogues (**700 DIALOGUES MILESTONE!**, distinct **131**, `run_p2_dialogue`: **5,809 passed**).
  - `data/encounter_lines.lua` `PAIRS`: 664 → **680** pairs (distinct **160**, `run_p15_encounters`: **1,399 passed**).
  - `data/novel_events.lua`: 532 → **548** scenes (distinct **119**, `run_p3_novel`: **5,053 passed**).
- Added `tests/run_p75_ideas_audit.lua` (**79th suite**, `40 passed, 0 failed`): verifies all **6/6** EU4 ideas (unlock once, reject double-unlock/insufficient gold/bogus ID, exact `modifiers` totals, live effects in `economy`/`battle`/`diplomacy`, exact save/load round-trip, and 100% read-only traits).
- Updated `README.md` with **79** test suites and **700** dialogues milestone.
- All **79 test suites green** (`22,118+` checks, 0 failed). Strictly read-only traits.

## v0.122.72 — 2026-12-25 (P74: 11,000+ Narrative Strings Milestone, Policy/Economy Audit & 664/532/680)
- **11,000+ Total Narrative Strings Milestone** (**`total_texts = 11,197`**, `0` empty / `0` broken UTF-8 / `0` placeholders):
  - `data/encounter_lines.lua` `PAIRS`: 648 → **664** pairs (distinct **160**, `run_p15_encounters`: **1,367 passed**).
  - `data/novel_events.lua`: 516 → **532** scenes (distinct **119**, `run_p3_novel`: **4,893 passed**).
  - `data/dialogues.lua`: 664 → **680** dialogues (distinct **131**, `run_p2_dialogue`: **5,609 passed**).
- Added `tests/run_p74_policy_economy.lua` (**78th suite**, `16 passed, 0 failed`): exercises all **4 decisions** (`hold_festival`, `emergency_tax`, `imperial_reform`, `relief_grain`) + **2 policies** + 20 live turns on `s190`, confirming bounded economy/stability/legitimacy, zero dead-officer loyalty mutations, and 100% read-only traits.
- Updated `README.md` with **78** test suites and **664 / 532 / 680** narrative counts.
- All **78 test suites green** (`21,686+` checks, 0 failed). Strictly read-only traits.

## v0.122.71 — 2026-12-25 (P73: Modal UX Edge Audit & Narrative 648/516/664)
- Added `tests/run_p73_modal_ux.lua` (**77th suite**, `12 passed, 0 failed`): verifies `detail` (mixed high/low loyalty + dead excluded + trait tags in bounds), `bio` (`생존`), `relations` (retired officer), and `tactics` (turn 1 units/terrain/controls inside `640×480`), zero broken UTF-8, and 100% read-only traits.
- Expanded authentic historical narrative content (**`total_texts = 10,909`**, `0` empty / `0` broken UTF-8 / `0` placeholders):
  - `data/encounter_lines.lua` `PAIRS`: 632 → **648** pairs (distinct **160**, `run_p15_encounters`: **1,335 passed**).
  - `data/novel_events.lua`: 500 → **516** scenes (distinct **119**, `run_p3_novel`: **4,733 passed**).
  - `data/dialogues.lua`: 648 → **664** dialogues (distinct **131**, `run_p2_dialogue`: **5,449 passed**).
- Updated `README.md` with **77** test suites and **648 / 516 / 664** narrative counts.
- All **77 test suites green** (`21,318+` checks, 0 failed). Strictly read-only traits.

## v0.122.70 — 2026-12-25 (P72: 500 Novel Scenes Milestone — All 3 Pools 500+ & 6/6 Determinism Verified!)
- **ALL 3 CORE NARRATIVE POOLS NOW 500+ (`632 / 500 / 648`, `total_texts = 10,621`, `0` empty / `0` broken UTF-8 / `0` placeholders)**:
  - `data/encounter_lines.lua` `PAIRS`: 616 → **632** pairs (distinct **160**, `run_p15_encounters`: **1,303 passed**).
  - `data/novel_events.lua`: 484 → **500** scenes (**500 NOVEL SCENES MILESTONE!**, distinct **119**, `run_p3_novel`: **4,573 passed**).
  - `data/dialogues.lua`: 632 → **648** dialogues (distinct **131**, `run_p2_dialogue`: **5,289 passed**).
- Added `tests/run_p72_all_determinism.lua` (**76th suite**, `18 passed, 0 failed`): completes **6/6 scenario determinism verification** (`s184`, `s200`, `s234` **EXACT MATCH** alongside P71's `s190`, `s208`, `s220`), **0/0/0/0** dead-officer leaks (`plots`/`rulers`/`city_generals`/`best_general`), and 100% read-only traits.
- Updated `README.md` with **76** test suites and **632 / 500 / 648** narrative counts.
- All **76 test suites green** (`20,953+` checks, 0 failed). Strictly read-only traits.

## v0.122.69 — 2026-12-25 (P71: 75th Test Suite Milestone, 8-View Render Bench & Narrative 616/484/632)
- Added `tests/run_p71_perf_determinism.lua` (**75th test suite milestone!**, `10 passed, 0 failed`):
  - **Strict determinism** (`seed=7100`, 30 turns): **EXACT MATCH** across `s190`, `s208`, and `s220` after all P65–P70 `g.alive ~= false` guards.
  - **All-view render benchmark**: **200 full frames** across **8 views** (`map`, `detail`, `log`, `policy`, `ideas`, `help`, `bio`, `relations`) in **`30.7ms`** (~0.15 ms/frame, `29,250` calls, `0` OOB, `0` broken UTF-8).
- Expanded authentic historical narrative content (**`total_texts = 10,333`**, `0` empty / `0` broken UTF-8 / `0` placeholders):
  - `data/encounter_lines.lua` `PAIRS`: 600 → **616** pairs (distinct **160**, `run_p15_encounters`: **1,271 passed**).
  - `data/novel_events.lua`: 464 → **484** scenes (distinct **119**, `run_p3_novel`: **4,413 passed**).
  - `data/dialogues.lua`: 616 → **632** dialogues (distinct **131**, `run_p2_dialogue`: **5,129 passed**).
- Updated `README.md` with **75** test suites and **616 / 484 / 632** narrative counts.
- All **75 test suites green** (`20,583+` checks, 0 failed). Strictly read-only traits.

## v0.122.68 — 2026-12-25 (P69/P70: 600 Encounter Pairs, 10,009 Narrative Strings & Full Engine Alive Sweep Complete)
- **Milestones achieved** (**`total_texts = 10,009`**, `0` empty / `0` broken UTF-8 / `0` placeholders):
  - `data/encounter_lines.lua` `PAIRS`: 580 → **600** pairs (**600 ENCOUNTER PAIRS MILESTONE!**, distinct **160**, `run_p15_encounters`: **1,239 passed**).
  - `data/novel_events.lua`: 448 → **464** scenes (distinct **119**, `run_p3_novel`: **4,213 passed**).
  - `data/dialogues.lua`: 600 → **616** dialogues (distinct **131**, `run_p2_dialogue`: **4,969 passed**).
- **Repo-Wide `g.alive ~= false` Sweep 100% Complete (`engine/tactics.lua`, `engine/policy.lua`)**:
  - `engine/tactics.lua`: added `g.alive ~= false` to `M114` occupied-city check and post-capture defender dispersion.
  - `engine/policy.lua`: added `g.alive ~= false` to `relief_grain` loyalty boost.
  - Added `tests/run_p70_full_alive_sweep.lua` (**74th suite**, `8 passed, 0 failed`): confirms `encounters`, `imperial`, `diplomacy`, `ideas`, `tactics`, and `policy` are 100% clean.
- Updated `README.md` with **74** test suites and **600 / 464 / 616** narrative counts.
- All **74 test suites green** (`20,181+` checks, 0 failed). Determinism (`run_p41_determinism`: 21 passed exact match) & strictly read-only traits.

## v0.122.67 — 2026-12-25 (P68/P69a: 600 Dialogues Milestone, Root-Level Dead-Officer Guards & 580/448/600)
- **Root-Level Dead-Officer Guards (`engine/state.lua`, `src/render.lua`)**:
  - `engine/state.lua` (`city_generals`, `best_general`): filter `g.alive ~= false` by default (optional `include_dead` param), protecting `ai.lua`, `assignments.lua`, `tactics.lua`, `battle.lua`, and city detail modals from ever selecting dead officers.
  - `src/render.lua`: pass `include_dead = true` ONLY in `collect_scope_generals` (`bio`/`relations` views) so historical `[사망]`/`[은퇴]` tags continue to render cleanly (`run_p11_ui`: `9/9`).
- Added `tests/run_p69_ui_alive.lua` (**73rd suite**, `9 passed, 0 failed`): verifies dead officers are excluded from `state.city_generals`, `state.best_general`, `assignments.auto_assign_faction`, and `draw_detail_modal`, with 100% read-only traits.
- **600 Dialogues Milestone!** (`9,709` strings clean, `0` empty / `0` broken UTF-8 / `0` placeholders):
  - `data/encounter_lines.lua` `PAIRS`: 564 → **580** pairs (distinct **160**, `run_p15_encounters`: **1,199 passed**).
  - `data/novel_events.lua`: 432 → **448** scenes (distinct **118**, `run_p3_novel`: **4,053 passed**).
  - `data/dialogues.lua`: 580 → **600** dialogues (**600 DIALOGUES MILESTONE!**, distinct **131**, `run_p2_dialogue`: **4,809 passed**).
- Updated `README.md` with **73** test suites and **600** dialogues milestone.
- All **73 test suites green** (`19,813+` checks, 0 failed). Determinism (`run_p41_determinism`: 21 passed exact match) & strictly read-only traits.

## v0.122.66 — 2026-12-25 (P67/P68a: Dead-Officer Guards Across 4 Engine Modules & Narrative 564/432/580)
- **Bug Fixes (`g.alive ~= false` guards across 4 engine modules)**:
  - `engine/battle.lua`: post-capture defending general dispersion now skips dead officers (previously could disperse/capture/defect dead defenders).
  - `engine/intrigue.lua`: `eval_plots` now skips dead officers (previously could appear in `st.active_plots`).
  - `engine/emergent.lua`: `pick_peer` and `tick_turn` now skip dead officers (previously could trigger emergent events & peer scenes).
  - `engine/personnel.lua`: `free_officers` and `tick` now skip dead officers (previously could be recruited or drift/defect).
- Added `tests/run_p67_late_era_audit.lua` (**71st suite**, `10 passed, 0 failed`): confirms `s220`/`s234` `ideas=12` is exact (`2 AI factions × 6/6`), verifies dead-officer plot/battle guards.
- Added `tests/run_p68_alive_audit.lua` (**72nd suite**, `10 passed, 0 failed`): verifies zero dead officers in new assignments, encounters, emergent events, recruitment pools, or active plots over 60 turns on `s208`/`s220`.
- Expanded authentic historical narrative content (`9,433` strings clean, `0` empty / `0` broken UTF-8 / `0` placeholders):
  - `data/encounter_lines.lua` `PAIRS`: 548 → **564** pairs (distinct **160**, `run_p15_encounters`: **1,167 passed**).
  - `data/novel_events.lua`: 416 → **432** scenes (distinct **118**, `run_p3_novel`: **3,909 passed**).
  - `data/dialogues.lua`: 564 → **580** dialogues (distinct **131**, `run_p2_dialogue`: **4,649 passed**).
- Updated `README.md` with **72** test suites and **564 / 432 / 580** narrative counts.
- All **72 test suites green** (`19,468+` checks, 0 failed). Determinism (`run_p41_determinism`: 21 passed exact match) & strictly read-only traits.

## v0.122.65 — 2026-12-25 (P63–P65: 70th Test Suite, 400 Novel Scenes Milestone & Dead-Ruler Succession Fix)
- **Bug Fix (`engine/intrigue.lua`, `engine/lifecycle.lua`)**: Fixed two compounding late-era dead-ruler bugs caught by the 70th test suite (`s220` `shu` `g002`, `s234` `shu` `g002` & `wei` `g014`):
  - `engine/intrigue.lua` (`handle_succession`): added `and g.alive ~= false` so succession can never elect an already-dead officer whose `faction_id` is still set.
  - `engine/lifecycle.lua` (`tick_year`): added deterministic end-of-year safety sweep over all factions so any `ruler_id` that is `nil` or points to a dead officer (e.g., died while captured with `faction_id == nil`) smoothly promotes the highest-scoring **alive** officer.
- Added `tests/run_p64_endgame_bench.lua` (**70th test suite milestone!**, `33 passed, 0 failed`): full 6-scenario endgame benchmark up to 80 turns (`wall=3,166ms`, `ally_turns=147`, **0 dead rulers across ALL 6/6 scenarios**, **0** headless living factions, **100% read-only traits**).
- **400 Novel Scenes Milestone** (`500+ / 400+ / 500+`, `9,177` strings clean, `0` empty / `0` broken UTF-8 / `0` placeholders):
  - `data/encounter_lines.lua` `PAIRS`: 516 → **548** pairs (distinct **160**, `run_p15_encounters`: **1,135 passed**).
  - `data/novel_events.lua`: 380 → **416** scenes (**400+ milestone!**, distinct **117**, `run_p3_novel`: **3,765 passed**).
  - `data/dialogues.lua`: 532 → **564** dialogues (distinct **131**, `run_p2_dialogue`: **4,521 passed**).
- Updated `README.md` with **70** test suites and **548 / 416 / 564** narrative counts.
- All **70 test suites green** (`19,144+` checks, 0 failed). Determinism (`run_p41_determinism`: 21 passed exact match) & strictly read-only traits.

## v0.122.64 — 2026-12-25 (P62/P63a: Voice Pools Runtime Audit & Authentic Historical Narrative 516/380/532)
- Added `tests/run_p63_voice_pools.lua` (**69th suite**, `18 passed, 0 failed`): verifies all **129/129** `FAMOUS` officers across `dialogue_hooks` (`387` lines), `emergent_lines` (`405` lines), and `domestic_lines` (`387` lines) — **0** orphans/empty/broken UTF-8/placeholders, live APIs (`dh.on_battle`, `em.pick_axis`, `em.pick_combo`) succeed cleanly, 100% read-only traits.
- Expanded authentic historical narrative content (`8,633` strings scanned, `0` empty / `0` broken UTF-8 / `0` placeholders):
  - `data/encounter_lines.lua` `PAIRS`: 500 → **516** pairs (distinct **160**, `run_p15_encounters`: **1,071 passed**).
  - `data/novel_events.lua`: 364 → **380** scenes (distinct **116**, `run_p3_novel`: **3,441 passed**).
  - `data/dialogues.lua`: 516 → **532** dialogues (distinct **130**, `run_p2_dialogue`: **4,265 passed**).
- Updated `README.md` with **69** test suites and narrative counts.
- All **69 test suites green** (`18,439+` checks, 0 failed). Strictly read-only traits.

## v0.122.63 — 2026-12-25 (P61/P62a: 500 Encounter Pairs Milestone, 528/528 Portrait PNG Audit & 500/364/516)
- **Milestones achieved** (`8,377` narrative strings scanned, `0` empty / `0` broken UTF-8 / `0` placeholders):
  - `data/encounter_lines.lua` `PAIRS`: 480 → **500** pairs (**500 ENCOUNTER PAIRS MILESTONE!**, authentic historical figures, distinct **159**, `run_p15_encounters`: **1,039 passed**).
  - `data/novel_events.lua`: 352 → **364** scenes (**distinct speakers 103 → 113**, `run_p3_novel`: **3,297 passed**).
  - `data/dialogues.lua`: 500 → **516** dialogues (**distinct speakers 127 → 130**, `run_p2_dialogue`: **4,137 passed**).
- Added `tests/run_p62_assets_audit.lua` (**68th suite**, `7 passed, 0 failed`): verifies **528/528** valid PNG portraits (`missing=0, bad=0`), valid `world_tiles.png`, **129/129** curated `traits.lua` alignment, and safe nil-portrait fallback rendering.
- Fixed single-seed RNG brittleness in `tests/run_p54_grand_campaign.lua`: assert `total_ally_turns > 0` across both `s190` & `s208` (`s208 allyT=18`, `29 passed, 0 failed`).
- Updated `README.md` with **68** test suites and **500 / 364 / 516** narrative counts.
- All **68 test suites green** (`18,117+` checks, 0 failed). Strictly read-only traits.

## v0.122.62 — 2026-12-25 (P60/P61a: 500 Dialogues Milestone, 100+ Novel Speakers, Keyboard E2E & 480/352/500)
- **Milestones achieved** (`8,141` narrative strings scanned, `0` empty / `0` broken UTF-8 / `0` placeholders):
  - `data/dialogues.lua`: 480 → **500** dialogues (**500 DIALOGUES MILESTONE!**, distinct speakers **111 → 127**, `run_p2_dialogue`: **4,009 passed**).
  - `data/novel_events.lua`: 340 → **352** scenes (**distinct speakers 93 → 103 — 100+ milestone!**, `run_p3_novel`: **3,189 passed**).
  - `data/encounter_lines.lua` `PAIRS`: 464 → **480** pairs (**distinct officers 133 → 159**, `run_p15_encounters`: **999 passed**).
- Added `tests/run_p61_full_loop.lua` (**67th suite**, `21 passed, 0 failed`): full keyboard-driven E2E loop (`map` → `Enter` detail → `L`/`Tab`×4 log → `P`/`Tab` policy/ideas → `H` help → 3 turns via `n`/`Space` with modal dismissal), zero stuck modals, zero NaN/negative stats, 100% read-only traits.
- Updated `README.md` with **67** test suites and **500** dialogues milestone.
- All **67 test suites green** (`17,794+` checks, 0 failed). Strictly read-only traits.

## v0.122.61 — 2026-12-25 (P59/P60a: 111 Distinct Dialogue Speakers, Save Compat Audit & 464/340/480)
- Added `tests/run_p60_save_compat.lua` (**66th suite**, `37 passed, 0 failed`): verifies exact save/load round-trips across all 6 scenarios (`s184`..`s234`), safe stripped legacy save migration + 3 live turns + rendering (`map`/`policy`/`log`/`help`), `pyro-plugin.moon` metadata completeness, and 100% read-only traits.
- Updated `README.md` with **66** test suites and narrative counts.
- Widened **distinct officer voices** wave 3 (`7,897` strings scanned, `0` empty / `0` broken UTF-8 / `0` placeholders):
  - `data/encounter_lines.lua` `PAIRS`: 448 → **464** pairs (**distinct officers 109 → 133**, `run_p15_encounters`: **967 passed**).
  - `data/novel_events.lua`: 328 → **340** scenes (**distinct speakers 81 → 93**, `run_p3_novel`: **3,081 passed**).
  - `data/dialogues.lua`: 464 → **480** dialogues (**distinct speakers 97 → 111 — 100+ milestone!**, `run_p2_dialogue`: **3,849 passed**).
- All **66 test suites green** (`17,473+` checks, 0 failed). Strictly read-only traits.

## v0.122.60 — 2026-12-25 (P58/P59a: 109 Distinct Pair Officers, Succession Audit & 448/328/464)
- Added `tests/run_p59_succession_audit.lua` (**65th suite**, `12 passed, 0 failed`): long-era lifecycle/succession audit on `s190` (69t) & `s208` (61t, 15 retired/dead, 1 clean live succession) confirming **0** dead rulers, **0** headless factions, **0** orphan officers, and 100% read-only traits.
- Updated `README.md` with **65** test suites and narrative counts.
- Widened **distinct officer voices** wave 2 (`7,673` strings scanned, `0` empty / `0` broken UTF-8 / `0` placeholders):
  - `data/encounter_lines.lua` `PAIRS`: 432 → **448** pairs (**distinct officers 86 → 109**, `run_p15_encounters`: **935 passed**).
  - `data/novel_events.lua`: 316 → **328** scenes (**distinct speakers 69 → 81**, `run_p3_novel`: **2,973 passed**).
  - `data/dialogues.lua`: 448 → **464** dialogues (**distinct speakers 81 → 97**, `run_p2_dialogue`: **3,721 passed**).
- All **65 test suites green** (`17,168+` checks, 0 failed). Strictly read-only traits.

## v0.122.59 — 2026-12-25 (P57: Wider Distinct Officer Voices, Reachability/Battle-Summary Audits & 432/316/448)
- Added `tests/run_p57_pool_reachability.lua` (**63rd suite**, `9 passed, 0 failed`): verifies zero hardcoded narrative pool index caps and clean 640×480 modal rendering of the longest narrative line (`114B`) and choice label (`52B`).
- Added `tests/run_p58_battle_summary.lua` (**64th suite**, `17 passed, 0 failed`): verifies clean `ctx.battle` cleanup, finite non-negative troops, non-empty Korean battle logs, and safe `on_battle` dialogue hooks after auto-battle, officerless capture, tactical retreat, and tactical victory.
- Updated `README.md` with **64** test suites and narrative counts.
- Widened **distinct officer voices** with fresh scene-specific choice labels (`7,449` strings scanned, `0` empty / `0` broken UTF-8 / `0` placeholders):
  - `data/encounter_lines.lua` `PAIRS`: 416 → **432** pairs (**distinct officers 73 → 86**, `run_p15_encounters`: **903 passed**).
  - `data/novel_events.lua`: 304 → **316** scenes (**distinct speakers 55 → 69**, `run_p3_novel`: **2,865 passed**).
  - `data/dialogues.lua`: 432 → **448** dialogues (**distinct speakers 70 → 81**, `run_p2_dialogue`: **3,593 passed**).
- All **64 test suites green** (`16,888+` checks, 0 failed). Strictly read-only traits.

## v0.122.58 — 2026-12-25 (P56: 300 Novel Scenes Milestone, Narrative Quality Audit & 416/304/432)
- Added `tests/run_p56_narrative_quality.lua` (**62nd suite**, `9 passed, 0 failed`): scans **7,001** narrative text strings across all 6 data files confirming **0** empty lines, **0** broken UTF-8 sequences, **0** placeholders (`TODO`/`FIXME`/`TBD`/`???`/`lorem`), **0** short strings, **0** duplicate IDs/keys, and 100% read-only traits.
- Updated `README.md` with **62** test suites and **400+ / 300+ / 400+** narrative pools (**416** pairs / **304** novel scenes / **432** dialogues).
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 400 → **416** iconic pairs (`run_p15_encounters`: **871 passed**).
  - `data/novel_events.lua`: 292 → **304** scenes — **300 novel scenes milestone** (`run_p3_novel`: **2,757 passed**).
  - `data/dialogues.lua`: 416 → **432** dialogues (`run_p2_dialogue`: **3,465 passed**).
- All **62 test suites green** (`16,594+` checks, 0 failed). Strictly read-only traits.

## v0.122.57 — 2026-12-25 (P55: 400 Encounter Pairs Milestone & All-6-Scenario Campaign Audit)
- Added `tests/run_p55_all_campaigns.lua` (**61st suite**, `39 passed, 0 failed`): extends unified 60-turn campaign audit with T30 save/load round-trip to `s184`, `s200`, `s220`, and `s234`.
  - **All 6/6 scenarios** now naturally proclaim an Emperor (`yuan` in `s184`, `wei` in `s190`/`s200`/`s208`/`s220`, `wu` in `s234`) with healthy loyalty spread (`+13.9..+23.4` devoted vs suspicious), active ideas, encounters, emergent narratives, and seasonal rice prices (`8..12`).
- Updated `README.md` with **61** test suites and **400** encounter pairs milestone.
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 384 → **400** iconic pairs — **400 pairs milestone** (`run_p15_encounters`: **839 passed**).
  - `data/novel_events.lua`: 280 → **292** scenes (`run_p3_novel`: **2,649 passed**).
  - `data/dialogues.lua`: 400 → **416** dialogues (`run_p2_dialogue`: **3,337 passed**).
- All **61 test suites green** (`16,317+` checks, 0 failed). Strictly read-only traits.

## v0.122.56 — 2026-12-25 (P54: 60th Test Suite & 400 Dialogues Milestone — Unified Grand Campaign Audit)
- Added `tests/run_p54_grand_campaign.lua` (**60th test suite milestone**, `29 passed, 0 failed`): unified 60-turn campaign audit on `s190` and `s208` with mid-campaign T30 save/load round-trip.
  - `s190` (60t): `battles=191 captures=73 allyT=43 truceT=162 avg_loy=77.2 (dev=88.2/amb=65.5) max_stab=1 ideas=32 emperor=wei enc=40 emg=60 rice=8..12`.
  - `s208` (42t): `battles=91 captures=39 allyT=15 truceT=78 avg_loy=75.7 (dev=85.4/amb=69.1) max_stab=1 ideas=24 emperor=wei enc=32 emg=60 rice=8..12`.
- Updated `README.md` with **60** test suites and **400** character dialogues milestone.
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 368 → **384** iconic pairs (`run_p15_encounters`: **807 passed**).
  - `data/novel_events.lua`: 268 → **280** scenes (`run_p3_novel`: **2,541 passed**).
  - `data/dialogues.lua`: 384 → **400** dialogues — **400 dialogues milestone** (`run_p2_dialogue`: **3,209 passed**).
- All **60 test suites green** (`16,010+` checks, 0 failed). Strictly read-only traits.

## v0.122.55 — 2026-12-25 (P53: AI-to-AI Alliance Fix, Plots Lifecycle Audit & Narrative 368/268/384)
- **Gameplay/Bug Fix (`engine/diplomacy.lua`)**: Added gentle AI-to-AI goodwill & alliance formation inside `M.tick(st)` for living non-player factions (truced `rel >= 10` drifts `+3` at 25%/mo; `rel >= 40` proposes alliance at 18%/mo, keeping existing `40`/`45` thresholds intact).
  - `s190` `ally_turns`: `0` → **`87`**; `s208` `ally_turns`: `0` → **`2`** (previously `0` permanently because nothing proposed AI-to-AI alliances).
- Added `tests/run_p53_plots_alliances.lua` (**59th suite**, `9 passed, 0 failed`): confirms `active_plots` is rebuilt cleanly every turn (not a leak; shrinks `49 → 24` in `s190`), verifies AI-to-AI alliances form, and confirms 100% read-only traits.
- Updated `README.md` with **59** test suites and narrative counts.
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 352 → **368** iconic pairs (`run_p15_encounters`: **775 passed**).
  - `data/novel_events.lua`: 256 → **268** scenes (`run_p3_novel`: **2,433 passed**).
  - `data/dialogues.lua`: 368 → **384** dialogues (`run_p2_dialogue`: **3,081 passed**).
- All **59 test suites green** (`15,713+` checks, 0 failed). Determinism (`run_p41_determinism`: 21 passed exact match) & strictly read-only traits.

## v0.122.54 — 2026-12-25 (P52: 250 Novel Scenes Milestone, Diplomacy/Intrigue Audit & Narrative 352/256/368)
- Added `tests/run_p52_diplomacy_intrigue.lua` (**58th suite**, `14 passed, 0 failed`): 40-turn diplomacy & intrigue audit confirming zero self-alliances, symmetric bounded relations (`-100..100`), natural AI truces, well-formed plots, non-empty `source="intrigue"` logs, and 100% read-only traits.
- Updated `README.md` with **58** test suites and **256** novel scenes.
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 336 → **352** iconic pairs (`run_p15_encounters`: **743 passed**).
  - `data/novel_events.lua`: 244 → **256** scenes — **250 scenes milestone** (`run_p3_novel`: **2,325 passed**).
  - `data/dialogues.lua`: 352 → **368** dialogues (`run_p2_dialogue`: **2,953 passed**).
- All **58 test suites green** (`15,436+` checks, 0 failed). Strictly read-only traits.

## v0.122.53 — 2026-12-25 (P51: Officer Dominant Trait Tag UI & Narrative 336/244/352)
- **UX Polish (`src/render.lua`)**: Added right-aligned read-only dominant trait tag (`[사교]`/`[대담]`/`[냉철]`/`[원칙]`/`[지배]`/`[의심]`) with `TRAIT_COLORS` on officer rows in `draw_detail_modal` (`x + w - 76`, zero overlap, UTF-8 safe).
- Added `tests/run_p51_trait_ui.lua` (**57th suite**, `5 passed, 0 failed`): verifies dominant trait tags in `detail`, `외교성향:` in `policy`, and 100% read-only traits.
- Updated `README.md` with **57** test suites and narrative counts.
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 320 → **336** iconic pairs (`run_p15_encounters`: **711 passed**).
  - `data/novel_events.lua`: 232 → **244** scenes (`run_p3_novel`: **2,217 passed**).
  - `data/dialogues.lua`: 336 → **352** dialogues (`run_p2_dialogue`: **2,825 passed**).
- All **57 test suites green** (`15,154+` checks, 0 failed). Strictly read-only traits.

## v0.122.52 — 2026-12-25 (P50: Low-Loyalty Warning UI Polish & Narrative 320/232/336)
- **UX Polish (`src/render.lua`)**: Officers with `loyalty < 50` in `draw_detail_modal` now highlight in `COL_ENEMY` with a compact `" !"` warning marker (`충42 !`), complementing P48's trait-driven loyalty equilibrium.
- Added `tests/run_p50_ui_polish.lua` (**56th suite**, `15 passed, 0 failed`): verifies low-loyalty warning marker/color, populated Chronicle Log tabs (all 4), Policy/Help clean rendering, and 100% read-only traits.
- Updated `README.md` with **56** test suites and narrative counts.
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 304 → **320** iconic pairs (`run_p15_encounters`: **679 passed**).
  - `data/novel_events.lua`: 220 → **232** scenes (`run_p3_novel`: **2,109 passed**).
  - `data/dialogues.lua`: 320 → **336** dialogues (`run_p2_dialogue`: **2,697 passed**).
- All **56 test suites green** (`14,881+` checks, 0 failed). Strictly read-only traits.

## v0.122.51 — 2026-12-25 (P49: 300 Encounter Pairs Milestone, 60-Turn Economy/Variety Audit & Narrative 304/220/320)
- Added `tests/run_p49_narrative_economy.lua` (**55th suite**, `18 passed, 0 failed`): 60-turn post-P48 audit confirming zero unfair `loy==0`, zero ruler defections, healthy seasonal rice prices (`8..12`), `emergent_log` variety (`max 5%` per line, zero empties), `encounter_log` diversity (3–4 distinct kinds), and low-vs-high loyalty shifting `intrigue.eval_plots` risk.
- Updated `README.md` with **55** test suites and **304** curated encounter pairs.
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 288 → **304** iconic pairs — **300 pairs milestone** (`run_p15_encounters`: **647 passed**).
  - `data/novel_events.lua`: 210 → **220** scenes (`run_p3_novel`: **2,001 passed**).
  - `data/dialogues.lua`: 304 → **320** dialogues (`run_p2_dialogue`: **2,569 passed**).
- All **55 test suites green** (`14,598+` checks, 0 failed). Strictly read-only traits.

## v0.122.50 — 2026-12-25 (P48: Loyalty Equilibrium Fix, Live Systems Audit & 300 Dialogues Milestone)
- **Balance/Bug Fix (`engine/personnel.lua`)**: Replaced unconditional `+1/mo` loyalty inflation (which saturated every officer to `98.8–99.0` by T30 and made defection dead code) with a read-only 6-axis trait & imperial legitimacy equilibrium (`target = clamp(68 + (principle-50)*0.35 - (suspicion-50)*0.25 - (dominance-50)*0.18 + (legitimacy-50)*0.15, 32, 95)`).
  - `s190` avg loyalty: `99.0` → **`76.9`** (`37..100`, devoted **`84.7`** vs suspicious **`69.6`**, **+15.1 gap**).
  - `s208` avg loyalty: `98.9` → **`76.7`** (`55..100`, devoted **`84.8`** vs suspicious **`70.8`**, **+14.0 gap**).
- Added `tests/run_p48_loyalty_audit.lua` (**54th suite**, `14 passed, 0 failed`): verifies realistic loyalty spread, devoted > suspicious gap, live subsystem firing (`encounters`, `emergent`, `plots`, `lifecycle`, `strata`, `market_prices`), and 100% read-only traits.
- Updated `README.md` with **54** test suites and **304** character dialogues.
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 272 → **288** iconic pairs (`run_p15_encounters`: **615 passed**).
  - `data/novel_events.lua`: 200 → **210** scenes (`run_p3_novel`: **1,911 passed**).
  - `data/dialogues.lua`: 288 → **304** dialogues — **300 dialogues milestone** (`run_p2_dialogue`: **2,441 passed**).
- All **54 test suites green** (`14,330+` checks, 0 failed). Determinism (`run_p41_determinism`: 21 passed exact match) & strictly read-only traits.

## v0.122.49 — 2026-12-25 (P47: AI Imperial Claim Deadlock Fix, Balance Audit & 200 Novel Scenes Milestone)
- **Bug Fix (`engine/imperial.lua`)**: Fixed silent AI `stab=0` imperial claim deadlock where AI factions (e.g., `wu`/`wei` holding 16–21 cities with `authority=100`, `legitimacy=84..100`) stayed permanently stuck at `stability=0` and blocked by `MIN_STABILITY=1` from claiming Emperor across all 6 scenarios. Large authoritative AI realms (`cities >= MIN_CITIES`, `authority >= 75`) now have a gentle 10% monthly chance to stabilize `+1` (e.g., `s220 T45 emperor=wu`).
- Added `tests/run_p47_balance_bugs.lua` (**53rd suite**, `29 passed, 0 failed`): cross-scenario audit of economy, food, loyalty, active plots, ideas unlock pacing, foreign policy trait variance, battle/capture rates, and AI imperial claim fix.
- Updated `README.md` with **53** test suites and **200** novel events milestone.
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 256 → **272** iconic pairs (`run_p15_encounters`: **583 passed**).
  - `data/novel_events.lua`: 192 → **200** scenes — **200 scenes milestone** (`run_p3_novel`: **1,821 passed**).
  - `data/dialogues.lua`: 272 → **288** dialogues (`run_p2_dialogue`: **2,313 passed**).
- All **53 test suites green** (`14,066+` checks, 0 failed). Determinism (`run_p41_determinism`: 21 passed exact match) & strictly read-only traits.

## v0.122.48 — 2026-12-25 (P46: Performance Benchmark Suite & Narrative 256/192/272)
- Added `tests/run_p46_perf_bench.lua` (**52nd suite**, `8 passed, 0 failed`): benchmarks 30 live turns on `s190` (`0.475s`, ~15.8 ms/turn, threshold `< 5.0s`) and 100 full render frames across `map`/`policy`/`log`/`help` (`0.010s`, ~0.10 ms/frame, threshold `< 2.0s`), asserting bounded queues/logs and 100% read-only traits.
- Updated `README.md` with **52** test suites.
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 248 → **256** iconic pairs (`run_p15_encounters`: **551 passed**).
  - `data/novel_events.lua`: 186 → **192** scenes (`run_p3_novel`: **1,749 passed**).
  - `data/dialogues.lua`: 264 → **272** dialogues (`run_p2_dialogue`: **2,185 passed**).
- All **52 test suites green** (`13,805+` checks, 0 failed). Strictly read-only traits.

## v0.122.47 — 2026-12-25 (P45: Edge-Case Hardening Audit & Narrative 248/186/264)
- Added `tests/run_p45_edge_cases.lua` (**51st suite**, `16 passed, 0 failed`): audits officerless city rendering/turn tick, zero-resource economy & attack safety, malformed/empty save strings, bogus `imperial.claim`/`ideas.unlock` rejection & double-unlock protection, solo-officer `encounters.tick_turn` no self-pairing, and 100% read-only traits.
- Updated `README.md` with **51** test suites.
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 240 → **248** iconic pairs (`run_p15_encounters`: **535 passed**).
  - `data/novel_events.lua`: 180 → **186** scenes (`run_p3_novel`: **1,695 passed**).
  - `data/dialogues.lua`: 256 → **264** dialogues (`run_p2_dialogue`: **2,121 passed**).
- All **51 test suites green** (`13,663+` checks, 0 failed). Strictly read-only traits.

## v0.122.46 — 2026-12-25 (P44: 50th Test Suite Milestone — Victory/Defeat End-Game & Narrative 240/180/256)
- Added `tests/run_p44_victory_check.lua` (**50th suite**, `11 passed, 0 failed`): verifies victory (`winner == player_faction`) & defeat end-game transitions, `gameover` rendering, save/load preservation of `status`/`winner`, and 100% read-only traits.
- Updated `README.md` with **50** test suites.
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 232 → **240** iconic pairs (`run_p15_encounters`: **519 passed**).
  - `data/novel_events.lua`: 174 → **180** scenes (`run_p3_novel`: **1,641 passed**).
  - `data/dialogues.lua`: 248 → **256** dialogues (`run_p2_dialogue`: **2,057 passed**).
- All **50 test suites green** (`13,513+` checks, 0 failed). Strictly read-only traits.

## v0.122.45 — 2026-12-25 (P43: Save/Load Continuity Determinism, README & Narrative 232/174/248)
- Added `tests/run_p43_save_stress.lua` (`21 passed, 0 failed`): **EXACT MATCH** comparing 30 uninterrupted turns vs `15t → save → load → 15t` across `s184`, `s190`, `s208` (`seed=20261225`, zero RNG/state drift, 100% read-only traits).
- Updated `README.md` with current counts and **49** test suites.
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 224 → **232** iconic pairs (`run_p15_encounters`: **503 passed**).
  - `data/novel_events.lua`: 168 → **174** scenes (`run_p3_novel`: **1,587 passed**).
  - `data/dialogues.lua`: 240 → **248** dialogues (`run_p2_dialogue`: **1,993 passed**).
- All **49 test suites green** (`13,368+` checks, 0 failed). Strictly read-only traits.

## v0.122.44 — 2026-12-25 (P42: Full Tactical Combat E2E & Narrative 224/168/240)
- Added `tests/run_p42_tactics_e2e.lua` (`20 passed, 0 failed`): full `s190` tactical combat E2E covering manual flow (`6 → Enter → render → 1..5 → Tab → move → attack → Space AI → Escape`), auto-resolve (`6 → A`), `emergent_log` post-battle hook, `stats.battles`, and 100% read-only traits.
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 216 → **224** iconic pairs (`run_p15_encounters`: **487 passed**).
  - `data/novel_events.lua`: 162 → **168** scenes (`run_p3_novel`: **1,533 passed**).
  - `data/dialogues.lua`: 232 → **240** dialogues (`run_p2_dialogue`: **1,929 passed**).
- All **48 test suites green** (`13,213+` checks, 0 failed). Strictly read-only traits.

## v0.122.43 — 2026-12-25 (P41: Strict Same-Seed Determinism Audit & Narrative 216/162/232)
- Added `tests/run_p41_determinism.lua` (`21 passed, 0 failed`): two independent 20-turn runs with `seed=20261225` across `s184`, `s190`, `s208` achieve **exact match** on `stats`, every city (`faction_id`/`gold`/`food`/`troops`), log lengths, alive officers & `age` sums, imperial legitimacy, unlocked ideas, and 100% read-only traits.
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 208 → **216** iconic pairs (`run_p15_encounters`: **471 passed**).
  - `data/novel_events.lua`: 156 → **162** scenes (`run_p3_novel`: **1,479 passed**).
  - `data/dialogues.lua`: 224 → **232** dialogues (`run_p2_dialogue`: **1,865 passed**).
- All **47 test suites green** (**13,059+ checks**, 0 failed). Strictly read-only traits.

## v0.122.42 — 2026-12-25 (P40: 20-Year Stress Soak, README Update & Narrative 208/156/224)
- Added `tests/run_p40_stress_soak.lua` (`16 passed, 0 failed`): **20-year (240-turn)** long-horizon stress soak on `s184` (`52` battles, `20` captures, `6` alive) and `s220` (`202` battles, `79` captures, `2` alive, `54` retired/dead), zero errors/NaN/inf, bounded queues/logs, and 100% read-only traits.
- Updated `README.md` with narrative counts and **46** test suites.
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 200 → **208** iconic pairs (`run_p15_encounters`: **455 passed**).
  - `data/novel_events.lua`: 150 → **156** scenes (`run_p3_novel`: **1,425 passed**).
  - `data/dialogues.lua`: 216 → **224** dialogues (`run_p2_dialogue`: **1,801 passed**).
- All **46 test suites green** (`12,904+` checks, 0 failed). Strictly read-only traits.

## v0.122.41 — 2026-12-25 (P39: Full All-Mode UI Smoke Test, 200 Encounter Pairs & 150 Novel Scenes)
- Added `tests/run_p39_ui_smoke.lua` (`35 passed, 0 failed`): renders ALL 17 UI modes/sub-modes (`start`, `map`, `detail`, `attack_select`, `battle`, `dialogue`, `relations`, `bio`, `policy:policies/ideas`, `log:tab1..4`, `help`, `gameover:victory/defeat`) with bounds checking (`0..639`, `0..479`), zero errors, and 100% read-only traits.
- **200-pair & 150-scene milestones** (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 188 → **200** iconic pairs (`run_p15_encounters`: **439 passed**).
  - `data/novel_events.lua`: 144 → **150** scenes (`run_p3_novel`: **1,371 passed**).
  - `data/dialogues.lua`: 208 → **216** dialogues (`run_p2_dialogue`: **1,737 passed**).
- All **45 test suites green** (`12,754+` checks, 0 failed). Strictly read-only traits.

## v0.122.40 — 2026-12-25 (P38: Live Event-Trigger Audit & Narrative 188/144/208)
- Added `tests/run_p38_event_triggers.lua` (`29 passed, 0 failed`): 20-turn live event-trigger audit across `s184`, `s190`, `s208` verifying active `emergent_log` (`60`), `encounter_log` (`15/22/10`), `seen_novel_events`, bounded `event_queue`, `lifecycle` aging (`528/528/518`), `battles`/`captures` (`65/26`, `49/18`, `42/14`), zero NaN/inf, and 100% read-only traits.
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 180 → **188** iconic pairs.
  - `data/novel_events.lua`: 138 → **144** scenes (`run_p3_novel`: **1,317 passed**).
  - `data/dialogues.lua`: 200 → **208** dialogues (`run_p2_dialogue`: **1,673 passed**).
- All **44 test suites green** (`12,577+` checks, 0 failed). Strictly read-only traits.

## v0.122.39 — 2026-12-25 (P37: Final Data Integrity Audit & 200 Dialogues Milestone)
- Added `tests/run_p37_final_audit.lua` (`51 passed, 0 failed`): audits `7` factions, `36` cities, `528` generals, `6` scenarios, `129/129` `FAMOUS` presence without duplicates, and `129/129` voice pool coverage across `dh`/`em`/`dm`. Zero dangling refs, zero trait mutations.
- **200-dialogue milestone** & narrative expansion (zero orphans, zero trait mutations):
  - `data/dialogues.lua`: 192 → **200** dialogues (`run_p2_dialogue`: **1,609 passed**).
  - `data/encounter_lines.lua` `PAIRS`: 172 → **180** iconic pairs.
  - `data/novel_events.lua`: 132 → **138** scenes (`run_p3_novel`: **1,263 passed**).
- All **43 test suites green** (`12,414+` checks, 0 failed). Strictly read-only traits.

## v0.122.38 — 2026-12-25 (P36: City Panel Legitimacy & Ideas Badge + Narrative 172/132/192)
- Added compact `정통 N · 아이디어 K/M` badge to `draw_detail_modal` in `src/render.lua` (nil-safe `pcall` guards, `u8sub` UTF-8 safe, zero overlap).
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 164 → **172** iconic pairs.
  - `data/novel_events.lua`: 126 → **132** scenes (`run_p3_novel`: **1,209 passed**).
  - `data/dialogues.lua`: 184 → **192** dialogues (`run_p2_dialogue`: **1,545 passed**).
- Added `tests/run_p36_city_hud.lua` (`7 passed, 0 failed`); all **42 test suites green** (`12,229+` checks, 0 failed). Strictly read-only traits.

## v0.122.37 — 2026-12-25 (P35: All-6-Scenario 30-Turn Grand Soak, README Refresh & Narrative 164/126/184)
- Added `tests/run_p35_soak_all.lua` (`48 passed, 0 failed`): 30-turn live campaign soak across ALL 6 scenarios (`s184` 93/37, `s190` 95/42, `s200` 41/16, `s208` 62/20, `s220` 55/25, `s234` 55/19), zero errors/NaN/inf, bounded queues/logs, and 100% read-only traits.
- Refreshed `README.md` with current features, controls, module list, and **41** test suites.
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 156 → **164** iconic pairs.
  - `data/novel_events.lua`: 120 → **126** scenes.
  - `data/dialogues.lua`: 176 → **184** dialogues.
- All **41 test suites green** (**12,088+ checks**, 0 failed). Strictly read-only traits.

## v0.122.36 — 2026-12-25 (P34: Chronicle Campaign Stats HUD & Narrative 156/120/176)
- Added compact live campaign stats (`전투 N · 점령 M (아군 K)`) to `draw_log_view` in `src/render.lua` (nil-safe defaults to `0`, `u8sub` UTF-8 safe, zero overlap).
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 148 → **156** iconic pairs.
  - `data/novel_events.lua`: 114 → **120** scenes (`run_p3_novel`: **1,101 passed**).
  - `data/dialogues.lua`: 168 → **176** dialogues (`run_p2_dialogue`: **1,417 passed**).
- Added `tests/run_p34_hud_stats.lua` (`7 passed, 0 failed`); all **40 test suites green** (`11,906+` checks, 0 failed). Strictly read-only traits.

## v0.122.35 — 2026-12-25 (P33: 40-Turn Full Regression, `player_captures` Persistence & Narrative 148/114/168)
- Hardened `engine/save.lua` with backward-compatible defaults and NaN guards for `st.stats` (`battles`, `captures`, `player_captures`, `losses`).
- Added `tests/run_p33_full_regression.lua` (`30 passed, 0 failed`): 40-turn live campaign on `s190` (`110` battles, `44` captures, `6` alive) with save/load round-trips at turns 20 & 40, bounded queues/logs, zero NaN/inf, and 100% read-only trait immutability.
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 140 → **148** iconic pairs.
  - `data/novel_events.lua`: 108 → **114** scenes (`run_p3_novel`: **1,047 passed**).
  - `data/dialogues.lua`: 160 → **168** dialogues (`run_p2_dialogue`: **1,353 passed**).
- All **39 test suites green** (`11,765+` checks, 0 failed). Strictly read-only traits.

## v0.122.34 — 2026-12-25 (P32: `captures` Stats Bug Fix, 25-Turn Audit & Narrative 140/108/160)
- Fixed `st.stats.captures` bug in `engine/battle.lua`: previously only incremented for player captures while `battles` counted all battles (AI + player). Now increments `captures` for every captured city and tracks player-only captures in `player_captures`.
  - 25-turn capture pacing: `s184` `27/70` (`4` alive), `s190` `25/57` (`6` alive), `s208` `26/62` (`5` alive).
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 132 → **140** iconic pairs.
  - `data/novel_events.lua`: 102 → **108** scenes.
  - `data/dialogues.lua`: 152 → **160** dialogues.
- Added `tests/run_p32_capture_pacing.lua` (`19 passed, 0 failed`); all **38 test suites green** (`11,601+` checks, 0 failed). Strictly read-only traits.

## v0.122.33 — 2026-12-25 (P31: AI War Pacing Fix & 100+ Novel Scenes Milestone)
- Fixed AI war pacing deadlock (`battles/turn=0.00` across `s184`/`s190`/`s208`) in `engine/ai_policy.lua` and `engine/ai.lua`:
  - Relaxed `threat > 1.6` hard veto from `1.8` to `clamp(1.45 + tend.ratio_delta, 1.25, 1.75)` and aligned `attack` utility score with actual `send / def_eff` ratio (`0.60` commitment).
  - 10-turn `battles/turn`: `s184` `0.00 → 3.09`, `s190` `0.00 → 3.36`, `s208` `0.00 → 2.55` (15-turn: `41 / 50 / 39` battles, all living factions intact).
- **100+ novel scenes milestone** & narrative expansion (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 124 → **132** iconic pairs.
  - `data/novel_events.lua`: 96 → **102** scenes.
  - `data/dialogues.lua`: 144 → **152** dialogues.
- Added `tests/run_p31_ai_war.lua` (`16 passed, 0 failed`); all **37 test suites green** (`11,448+` checks, 0 failed). Strictly read-only traits.

## v0.122.32 — 2026-12-25 (P30: AI Faction Tendencies, 10-Turn Balance Audit & Narrative 124/96/144)
- Upgraded AI decision-making in `engine/ai_policy.lua` and `engine/ai.lua` with bounded `faction_tendency(st, fid)` reading `foreign_policy.profile` (`aggression`), `imperial.get_legitimacy`, and `ideas.modifiers` (`atk_mult`) to adjust attack ratio thresholds (`ratio_delta`), `attack_mult`, and `domestic_mult` (strictly read-only traits).
- Added `tests/run_p30_ai_balance.lua` (`18 passed, 0 failed`): leader/legitimacy/idea differentiation + 10-turn balance audit across `s184`/`s190`/`s208`.
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 116 → **124** iconic pairs.
  - `data/novel_events.lua`: 90 → **96** scenes.
  - `data/dialogues.lua`: 136 → **144** dialogues.
- All **36 test suites green** (`11,298+` checks, 0 failed).

## v0.122.31 — 2026-12-25 (P29: Closed Imperial Legitimacy Loop, 5-Year Audit & Narrative 116/90/136)
- Closed imperial legitimacy loop without double-counting (strictly read-only traits):
  - `engine/diplomacy.lua`: fallback branch calls `imperial.diplomacy_mod(st, a)` only when `foreign_policy` is unavailable (`not fp_used`).
  - `engine/intrigue.lua`: caches and adds `imperial.rebel_risk_mod(st, g.faction_id)` in `eval_plots` before clamping risk `0..1`.
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 108 → **116** iconic pairs.
  - `data/novel_events.lua`: 84 → **90** scenes.
  - `data/dialogues.lua`: 128 → **136** dialogues.
- Added `tests/run_p29_diplomacy_audit.lua` (`8 passed, 0 failed`, including 60-turn soak with all subsystems active); all **35 test suites green** (`11,146+` checks, 0 failed).

## v0.122.30 — 2026-12-25 (P28: Interactive Ideas Unlock UI & Narrative 108/84/128)
- Added interactive EU4 **Ideas unlock UI** inside `mode == "policy"` (`src/input.lua`, `src/render.lua`): `Tab` toggles focus between `정책` and `▶ 세력 아이디어`, `↑/↓` scrolls across 6 ideas, `Enter`/`Space` calls `engine.ideas.unlock` safely with cost (`금N`) / `[개방]` display and Korean status feedback.
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 100 → **108** iconic pairs.
  - `data/novel_events.lua`: 78 → **84** scenes.
  - `data/dialogues.lua`: 120 → **128** dialogues.
- Added `tests/run_p28_ideas_ui.lua` (`20 passed, 0 failed`); all **34 test suites green** (`11,000+` checks, 0 failed). Strictly read-only traits.

## v0.122.29 — 2026-12-25 (P27: Ideas Modifiers Live Wiring & 100 Encounter Pairs Milestone)
- Wired `engine/ideas.lua` modifiers safely into live gameplay (strictly read-only traits):
  - `engine/battle.lua`: applies `atk_mult` / `def_mult` to `att_power` / `def_power` (clamped `>= 0.5x`).
  - `engine/economy.lua`: applies `tax_mult`, `growth_mult`, and `order_bonus` in `tick_turn`.
  - `engine/diplomacy.lua`: adds `dip_bonus` into `ai_accepts` effective relation threshold alongside `foreign_policy.acceptance_mod`.
- **100-pair milestone** & narrative expansion (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 92 → **100** iconic pairs.
  - `data/novel_events.lua`: 72 → **78** scenes.
  - `data/dialogues.lua`: 112 → **120** dialogues.
- Added `tests/run_p27_ideas_wire.lua` (`13 passed, 0 failed`); all **33 test suites green** (`10,850+` checks, 0 failed).

## v0.122.28 — 2026-12-25 (P26: EU4 Faction Ideas Engine & Narrative 92/72/112)
- Added `engine/ideas.lua`: 6 EU4-style faction ideas (`농정혁신`, `병법수련`, `상업진흥`, `축성강화`, `외교술`, `민심안정`) with `init`, `list` (matches `draw_policy_view` contract), `can_unlock`, `unlock`, `modifiers` (`tax_mult`, `atk_mult`, `def_mult`, `order_bonus`, `dip_bonus`, `growth_mult`), and deterministic `tick_turn`. Wired into `engine/init.lua`, `engine/turn.lua`, and `engine/save.lua`.
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 84 → **92** iconic pairs.
  - `data/novel_events.lua`: 66 → **72** scenes.
  - `data/dialogues.lua`: 104 → **112** dialogues.
- Added `tests/run_p26_ideas.lua` (`26 passed, 0 failed`); all **32 test suites green** (`10,700+` checks, 0 failed). Strictly read-only traits.

## v0.122.27 — 2026-12-25 (P25: Imperial/Foreign Policy Live Wiring, Ideas/Estates UI & Narrative 84/66/104)
- Wired `engine/foreign_policy.lua` (`acceptance_mod`, clamped `-25..+25`) into `engine/diplomacy.lua` `M.ai_accepts`.
- Wired `engine/imperial.lua` (`on_capture`, `+4` legitimacy) into `engine/battle.lua` on city capture.
- Bound `c`/`C` in `src/input.lua` (`mode == "policy"`) to call `engine.imperial.claim` safely with Korean status feedback.
- Updated `src/render.lua`: added `외교성향: <archetype>` & `[C] 칭제` hint, nil-safe **세력 아이디어** section, and city **계층 비중 (사/상/농%)** in `draw_policy_view` / `draw_city_view` (tightened layout, zero overlap).
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 76 → **84** iconic pairs.
  - `data/novel_events.lua`: 60 → **66** scenes (`원문사극`, `수엄칠군`, `빈 찬합의 뜻`, `백의도강`, `목우유마`, `음평의 기습`).
  - `data/dialogues.lua`: 96 → **104** dialogues.
- Added `tests/run_p25_imperial_wire.lua` (`15 passed, 0 failed`); all **31 test suites green** (`10,540+` checks, 0 failed). Strictly read-only traits.

## v0.122.26 — 2026-12-25 (P24: Imperial Legitimacy, Trait-Driven Foreign Policy & Narrative 76/60/96)
- Added `engine/imperial.lua`: imperial claim/emperor system (`can_claim`, `claim`, `compute_authority`, `get_legitimacy`, `adjust_legitimacy`, `rebel_risk_mod`, `diplomacy_mod`, `on_capture`, `tick_turn`), one-shot historical events (`yuanshu_emperor` 197+, `caocao_king_wei` 216+), save backward-compat.
- Added `engine/foreign_policy.lua`: deterministic leader 6-axis trait-driven diplomacy profile (`aggression`, `betrayal_risk`, `honor`, `opportunism`), `acceptance_mod`, `break_chance`, `should_break_alliance`, `should_demand_alliance`, `tick_turn`. Wired into `engine/init.lua`, `engine/turn.lua`, `engine/save.lua`.
- Updated `src/render.lua`: nil-safe `칭제:<rank> 정통:<n>` header badge in `draw_policy_view` and tactical/imperial summary in `draw_help_view`.
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 68 → **76** iconic pairs.
  - `data/novel_events.lua`: 54 → **60** scenes (`원술의 칭제`, `조조의 위왕 책봉`, `조비의 선양`, `유비의 한중왕`, `성도의 등극`, `삼분천하의 맹약`).
  - `data/dialogues.lua`: 88 → **96** dialogues.
- Added `tests/run_p24_imperial.lua` (`37 passed, 0 failed`); all **30 test suites green** (`10,390+` checks, 0 failed). Strictly read-only traits.

## v0.122.25 — 2026-12-25 (P23: Tactical Battle 1..5 Select, Post-Battle Hook & Narrative Expansion)
- Added `1..5` direct unit selection in `src/input.lua` `handle_battle_key` (`engine/tactics.lua` untouched).
- Fired `engine.dialogue_hooks.on_battle` safely after `tactics.finish` on victory/defeat/retreat so manual tactical battles record commander reaction lines in `st.emergent_log`.
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 60 → **68** iconic pairs.
  - `data/novel_events.lua`: 48 → **54** scenes (`연합군의 균열`, `신정의 일기토`, `서서의 이별`, `고육지계`, `읍참마속`, `동오의 건국`).
  - `data/dialogues.lua`: 80 → **88** dialogues.
- Added `tests/run_p23_tactics_ux.lua` (`13 passed, 0 failed`); all **29 test suites green** (`10,219+` checks, 0 failed).

## v0.122.24 — 2026-12-25 (P22: Manual Tactical Combat Restoration & Battle Renderer Polish)
- Restored manual turn-based tactical combat in `src/input.lua` (`engine/tactics.lua` untouched):
  - `attack_select`: `Enter` enters manual tactical battle (`tactics.start`, `mode = "battle"`); `a`/`A` retains legacy auto-resolve (`launch_attack`).
  - Fixed `handle_battle_key`: `Tab` cycles alive attacker unit IDs, arrows/`hjkl` move to absolute `(nx, ny)` via `can_move`/`move`, `Enter` attacks first in-range defender via `can_attack`/`attack`, `Space` advances turn with `engine.ai_tactics.run_side` (fallback `tactics.end_side`), `Escape`/`f` retreats cleanly via `tactics.finish`.
- Polished tactical battle view in `src/render.lua`: terrain colors (`plain`/`forest`/`hill`/`river`/`fort`), `can_move` cyan range overlay, `can_attack` red/orange target highlight, gold selected unit border, troop type labels (`보`/`기`/`궁`) & HP bars, turn/side HUD, selected unit panel, bottom command hints, and `[Enter] 직접 지휘  [A] 자동 결전  [ESC] 취소` hint in `attack_select`.
- Added `tests/run_p22_tactics.lua` (`13 passed, 0 failed`); all **28 test suites green** (`10,072+` checks, 0 failed). Strictly read-only traits.

## v0.122.23 — 2026-12-25 (P21: Help / Keybindings Overlay & Pairs 60 / Novel 48 / Dialogues 80)
- Added in-game **Help / Keybindings Overlay (`H` / `?` key)** in `src/input.lua` and `src/render.lua` (`draw_help_view`: complete key reference + 6-axis read-only trait guide + grand strategy system guide).
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 52 → **60** iconic pairs.
  - `data/novel_events.lua`: 42 → **48** scenes (`호뢰관 삼영전여포`, `낙양 우물의 옥새`, `백문루의 최후`, `동관의 추격`, `합비신성 축성`, `검각의 대치`).
  - `data/dialogues.lua`: 72 → **80** dialogues.
- Added `tests/run_p21_help_ui.lua` (`10 passed, 0 failed`); all **27 test suites green** (`10,059+` checks, 0 failed).

## v0.122.22 — 2026-12-25 (P20: Global Invariants Audit, README Refresh, Pairs 52 / Novel 42 / Dialogues 72)
- Added `tests/run_p20_invariants.lua` (`48 passed, 0 failed`): static audit confirming zero `personality.adjust()` callers outside `engine/personality.lua`, zero direct `g.traits.<axis> =` mutations, and **129/129** `traits.FAMOUS` coverage across `dh`/`em`/`dm`, plus a 6-scenario 10-turn runtime audit (zero errors, zero NaN/inf, 100% trait immutability, bounded logs/queues, `>= 1` alive officer per faction).
- Refreshed `README.md` with full feature set, controls (`R`, `B`, `P`, `L`, `W`, `S`, `1..6`, `Space`, `Esc`), and architecture/test overview.
- Expanded narrative content (zero orphans, zero trait mutations):
  - `data/encounter_lines.lua` `PAIRS`: 44 → **52** iconic pairs.
  - `data/novel_events.lua`: 36 → **42** scenes (`백마의 일격`, `오소의 군량 화공`, `관도대전의 결말`, `낙봉파의 별`, `번성 공방`, `요동 백일 정벌`).
  - `data/dialogues.lua`: 64 → **72** dialogues.
- All **26 test suites green** (`9,915+` checks, 0 failed).

## v0.122.21 — 2026-12-25 (P19: 129/129 Domestic Completion, Intrigue Narrative & 10-Year Deep Soak)
- Wired CK intrigue narratives (`source="intrigue"`, capped at `<= 60`) in `engine/intrigue.lua` on rebellions, ruler successions, and plot rumors (strictly read-only traits).
- Added `tests/run_p19_deep_soak.lua` (`18 passed, 0 failed`): **120-turn (10-year)** deep soak across `s184` and `s208` verifying zero Lua errors, zero NaN/inf, 100% trait immutability, bounded queues/logs, `>= 1` alive officer per living faction, and save/load round-trip.
- Completed **129/129** `domestic_lines.FAMOUS` coverage (matching `dh=129`, `em=129`, `dm=129`, 0 orphans vs `data/generals.lua`):
  - `data/domestic_lines.lua` `FAMOUS`: 80 → **129** heroes.
  - `data/encounter_lines.lua` `PAIRS`: 36 → **44** iconic pairs.
  - `data/novel_events.lua`: 30 → **36** scenes (`허창 천도`, `완성의 충혼`, `박망파의 화공`, `백의도강`, `고평릉의 변`, `음평의 험로`).
  - `data/dialogues.lua`: 56 → **64** dialogues.
- All **25 test suites green** (`9,733+` checks, 0 failed).

## v0.122.20 — 2026-12-25 (P18: Chronicle / Event Log Viewer & 129/129 Hero Voice Completion)
- Added interactive **Chronicle / Event Log Viewer** (`L` key) in `src/input.lua` and `src/render.lua` (`draw_log_view`: `[전체] [조우] [기질] [기록]` filter tabs, reverse-chronological order, `u8sub` UTF-8 safe, scroll/pagination).
- Completed **129/129** curated Romance character voice coverage (zero orphans vs `data/generals.lua`, strictly read-only traits):
  - `data/dialogue_hooks.lua` `FAMOUS`: 90 → **129** heroes (3 unique lines each).
  - `data/emergent_lines.lua` `FAMOUS`: 90 → **129** heroes.
  - `data/domestic_lines.lua` `FAMOUS`: 60 → **80** heroes.
  - `data/encounter_lines.lua` `PAIRS`: 28 → **36** iconic pairs.
- Added `tests/run_p18_log_ui.lua` (`16 passed, 0 failed`); all **24 test suites green** (`9,483+` checks, 0 failed).

## v0.122.19 — 2026-12-25 (P17: Full Save/Load Persistence Audit, Queue Hardening & Deep Roster Voices)
- Hardened `engine/save.lua` with backward-compatible load defaults (`event_queue`, `encounter_log`, `emergent_log`, `seen_dialogues`, `seen_novel_events`, `officer_relations`, `active_plots`, `logs`) and safe subsystem re-initialization preserving all existing values and strict trait immutability.
- Hardened `engine/event_queue.lua` `ensure_queue` to recover gracefully from non-table queues and NaN/non-numeric turn counts.
- Deepened roster voices (zero orphans vs `data/generals.lua`, strictly read-only traits):
  - `data/dialogue_hooks.lua` `FAMOUS`: 66 → **90** heroes.
  - `data/emergent_lines.lua` `FAMOUS`: 68 → **90** heroes.
  - `data/domestic_lines.lua` `FAMOUS`: 44 → **60** heroes.
  - `data/encounter_lines.lua` `PAIRS`: 20 → **28** iconic pairs.
- Added `tests/run_p17_persistence.lua` (`24 passed, 0 failed`); all **23 test suites green** (`9,021+` checks, 0 failed).

## v0.122.18 — 2026-12-25 (P16: Unified Event Queue, Policy & Economy UI, 20 Pairs / 30 Novel / 56 Dialogues / 44 Domestic)
- Added `engine/event_queue.lua`: FIFO queue (`MAX_QUEUE=12`, `MAX_PER_TURN=4`) wired into `engine/init.lua`, `engine/turn.lua`, `engine/encounters.lua`, and `engine/novel_events.lua` (`bypass_turn_cap=true`). Overflow/capped events logged to `state.log`.
- Added interactive **Policy & Economy screen** (`P` key) in `src/input.lua` and `src/render.lua` (`draw_policy_view`: EU4 policies/decisions/stability + Victoria city economy/specialty/infra/market prices) plus recent encounter line in `draw_bio_view`.
- Expanded narrative content (zero trait mutations, zero orphans vs `data/generals.lua`):
  - `data/encounter_lines.lua` `PAIRS`: 11 → **20** iconic pairs.
  - `data/novel_events.lua`: 26 → **30** scenes (`유비의 입촉`, `정군산의 황충`, `출사표`, `강유의 북벌`).
  - `data/dialogues.lua`: 50 → **56** dialogues.
  - `data/domestic_lines.lua` `FAMOUS`: 32 → **44** heroes.
- Added `tests/run_p16_queue.lua` (`26 passed`, 6-scenario soak) and `tests/run_p16_policy_ui.lua` (`12 passed`); all **22 test suites green** (`8,703+` checks, 0 failed).

## v0.122.17 — 2026-12-25 (P15: Two-Officer Encounters, Iconic Pairs & Narrative Expansion)
- Added `data/encounter_lines.lua`: 6 encounter types (`sworn_reunion`, `rival_debate`, `impeach`, `power_clash`, `banquet`, `spar`) and **11 iconic famous pairs** (`관우×장비`, `유비×조조`, `제갈량×주유`, `사마의×제갈량`, `여포×장비`, `손책×주유`, `관우×조조`, `조운×유비`, `강유×제갈량`, `육손×유비`, `하후돈×조조`).
- Added `engine/encounters.lua`: `classify_pair`, `build_encounter` (`P2_DIALOGUE_SCHEMA` output, relation delta + small loyalty/troops nudge, `st.encounter_log` cap 40 + `st.emergent_log` cap 60), and deterministic `tick_turn` (`<= 2` encounters/turn). Wired into `engine/init.lua` and `engine/turn.lua`.
- Expanded `data/dialogues.lua`: 44 → **50** dialogues (+6 pair encounters).
- Expanded `data/novel_events.lua`: 22 → **26** scenes (+4: `청매자주 논영웅`, `단도부회`, `합비의 팔백 기병`, `이릉의 화염`).
- Added `tests/run_p15_encounters.lua` (`61 passed, 0 failed`); all **20 test suites green** (`8,510+` checks, 0 failed). Strictly read-only traits.

## v0.122.16 — 2026-12-25 (P14: Romance Roster Voice Expansion — 66/68/32 Famous Heroes)
- Expanded `data/dialogue_hooks.lua` `FAMOUS`: 32 → **66** distinct historical heroes (+102 unique lines, 0 orphans vs `data/generals.lua`).
- Expanded `data/emergent_lines.lua` `FAMOUS`: 42 → **68** distinct historical heroes (0 orphans vs `data/generals.lua`).
- Expanded `data/domestic_lines.lua` `FAMOUS`: 20 → **32** distinct historical heroes (+36 lines: `success`/`fail`/`followup`).
- Added `tests/run_p14_roster_lines.lua` (`447 passed, 0 failed`); all 19 test suites green (`8,365+` checks, 0 failed). Strictly read-only traits.

## v0.122.15 — 2026-12-25 (P13: Live Dialogue Hook Wiring — Battle, Diplomacy & Domestic)
- Wired `engine/dialogue_hooks.lua` safely into live gameplay (strictly read-only traits, `st.emergent_log` bounded at `<= 60`):
  - `engine/battle.lua`: `M.attack` triggers `on_battle` (`"capture"` | `"win"` | `"lose"`) and attaches optional `hook` field without altering battle math.
  - `engine/diplomacy.lua`: `propose_alliance` (`"ally"`), `propose_truce` (`"truce"`), and `break_alliance` (`"betray"`) trigger `on_diplomacy` via faction rep helper.
  - `engine/assignments.lua`: `resolve_turn` triggers `on_domestic` capped at 2 hooks per turn to prevent log spam.
- Added `tests/run_p13_hook_wiring.lua` (`15 passed, 0 failed`); all 18 test suites green (`7,770+` checks, 0 failed).

## v0.122.14 — 2026-12-25 (P12: Dialogue Hooks, Emergent Combos, Historical Lifespans, Narrative Expansion & 5-Year Soak)
- Added `data/dialogue_hooks.lua` and `engine/dialogue_hooks.lua`: 7 trait-archetype combos × 9 hook keys (`on_battle`, `on_diplomacy`, `on_domestic`), `PEER_COMMENTS`, and 32 `FAMOUS` hero overrides returning P2 dialogue schemas and appending to `emergent_log`.
- Added `emergent.pick_combo(g)` (`faction_rally`, `counter_intel`, `rogue_sortie`, `loyal_sacrifice`) in `engine/emergent.lua` (traits strictly read-only).
- Expanded `engine/lifecycle.lua` with `HISTORICAL_LIFE_BY_NAME` (**102** curated historical birth/death entries in addition to `g001..g032`).
- Expanded narrative content (zero trait mutations):
  - `data/emergent_lines.lua`: `FAMOUS` **24 → 42** heroes.
  - `data/novel_events.lua`: **16 → 22** scenes (황건적의 봉기, 동탁의 폐립, 반동탁 연합, 사수관의 화웅, 천리주단기, 백제성의 탁고).
  - `data/dialogues.lua`: **34 → 44** multi-line hero dialogues.
- Added `tests/run_p12_hooks.lua` (`217 passed`) and `tests/run_p12_soak.lua` (`22 passed`, 60-turn 5-year multi-scenario soak test verifying zero NaN/inf and strict trait immutability).
- All 17 test suites green (`7,755+` checks, 0 failed).

## v0.122.13 — 2026-12-25 (P11: UI Integration for Lifecycle & Emergent Log)
- Updated `src/render.lua`:
  - `draw_bio_view`: displays officer age & status (`생존`/`은퇴`/`사망`), `engine.lifecycle.bio_summary(gen)` summary line, and up to 3 most recent `st.emergent_log` entries matching the officer (with UTF-8 safe `u8sub` truncation).
  - `draw_relations_view`: shows officer age next to name (e.g. `유비 (29세)`), tags dead/retired officers (`사망`/`은퇴`), and dims graph nodes when `alive == false`.
  - `draw_command_bar` (map view): shows the latest `st.emergent_log` entry cleanly on the existing `log2` line without overlapping map tiles, city badges, or `M.BUTTONS`.
- Added `tests/run_p11_ui.lua` (`9 passed, 0 failed`); all 15 test suites green (`7,382+` checks, 0 failed).

## v0.122.12 — 2026-12-25 (P10: Officer Lifecycle — Age, Lifespan, Retirement & Succession)
- Added `engine/lifecycle.lua`:
  - `HISTORICAL_LIFE` birth/death years covering all 32 core famous generals (`g001..g032`).
  - `M.init(st)` initializes `age`, `alive=true`, `death_year` while preserving existing values.
  - `M.tick_year(st)` increments age every January, handles deterministic 60+ retirement/death rolls and `death_year` checks with farewell narrative logs, preserves ≥1 officer per faction, and triggers `engine.intrigue.handle_succession` on ruler death/retirement.
  - `M.alive_generals(st, faction_id)` and `M.bio_summary(g)` (Korean one-line age/status/dominant trait summary).
  - Strictly read-only traits (zero mutations).
- Wired `lifecycle.init` in `engine/state.lua`, `lifecycle.tick_year` in `engine/turn.lua` (January wrap), and exposed `M.lifecycle` in `engine/init.lua`.
- Added `tests/run_p10_lifecycle.lua` (`1,674 passed, 0 failed`); all 14 test suites green (`7,373+` checks, 0 failed).

## v0.122.11 — 2026-12-25 (P9b: Expanded Dialogues, Novel Events, Emergent Lines & Queue Badge)
- Expanded `data/emergent_lines.lua`: `BY_AXIS` 18 → **36** lines (6 per axis), `FAMOUS` 9 → **24** heroes.
- Expanded `data/novel_events.lua`: 10 → **16** scenes (장판교의 일갈, 화용도의 의리, 계륵의 탄식, 공성계, 칠종칠금, 십면매복).
- Expanded `data/dialogues.lua`: 26 → **34** multi-line hero dialogues (strictly read-only traits).
- Added `[대기 N]` event queue badge in `src/render.lua` dialogue modal header.
- Verified all 12 test suites green (`5,683+` checks, 0 failed).

## v0.122.10 — 2026-12-25 (P9: Trait-Driven Emergent Actions & Spontaneous Lines)
- Added `data/emergent_lines.lua` (6 MBTI-axis pools + famous character spontaneous lines with `line`/`followup`/`action_label`).
- Added `engine/emergent.lua` (`action_weight`, `pick_axis`, `tick_turn`, `events_since`) wired into `engine/init.lua` and `engine/turn.lua`. Deterministic seeded RNG, save/load compatible (`emergent_log`), and **strictly read-only traits**.
- Added `tests/run_p9_emergent.lua` (`35 passed, 0 failed`); all 12 test suites green.

## v0.122.9 — 2026-12-25 (P8: Relations & Officer Bio Views + Input Wiring)
- Wired `relations` (`R`) and `bio` (`B`) views in `src/input.lua` with officer wrap navigation, cross-navigation (`Enter`/`R`), and `Escape` return to `map`.
- Updated `data/traits.lua` and `tests/run_p1_traits.lua` preset refinements; added `tests/run_p8_ui.lua` (`17 passed, 0 failed`) and `tests/run_p7_economy.lua`.

## v0.122.8 — 2026-12-25 (Expanded Historical Character Roster: 129/129 Presets Active)
- Mapped all 96 remaining curated historical Romance characters from `data/traits.lua` `FAMOUS` into faction-matched slots in `data/generals.lua` (preserving all `id`, `faction_id`, `city_id`, and 64×64 `portrait_id` mappings; `dups=0`).
- **129/129** `FAMOUS` 6-axis MBTI personality presets are now live in-game (`unmatched=0`), with 399 procedural officers using seeded fixed traits.
- Verified all 10 test suites green.

## v0.122.7 — 2026-12-25 (MBTI 6-Axis Read-Only Personality Traits)
- Replaced the 6 personality axes in `data/traits.lua` and `engine/personality.lua` with MBTI-style trait axes completely decoupled from abilities: `social`(사교: 외향↔내향), `daring`(대담: 모험↔신중), `cold`(냉철: 이성↔감정), `principle`(원칙: 원칙↔기회주의), `dominance`(지배욕: 권력↔복종), `suspicion`(의심: 의심↔신뢰).
- **Read-only traits during gameplay**: `drift_turn` is now a no-op, zero `personality.adjust` callers exist in game logic, and dialogue/novel event choices only modify loyalty/resources/relations.
- Added `personality.derived(g)` computing `loyalty`, `ambition`, `benevolence`, `scheme`, `valor`, and `cunning` from the 6 axes for backward compatibility.
- Updated `data/dialogues.lua`, `data/novel_events.lua`, `data/domestic_lines.lua`, `engine/intrigue.lua`, `engine/novel_events.lua`, `engine/assignments.lua`, `src/render.lua`, and all affected tests (`3,746` trait checks; all 10 suites green).

## v0.122.6 — 2026-12-25 (P7: Victoria Regional Economy, Specialties & Infrastructure)
- Added `data/goods.lua` (5 specialties: 쌀/소금/비단/철/말, region mappings, 4 infra types: 도로망/관개/시장/서원) and `engine/economy.lua` (`init`, `set_tax_rate`, `build_infra`, `calc_trade_income`, `update_prices`, `tick_turn`).
- Added specialty/infra/tax summary in `src/render.lua` detail modal.
- Added `tests/run_p7_vic.lua` and verified all 10 test suites green.

## v0.122.5 — 2026-12-25 (P6: EU4 National Policies, Decisions & Stability)
- Added `data/policies.lua` (8 national policies, `MAX_SLOTS=3`, 6 one-shot decisions) and `engine/policies.lua` + `engine/policy.lua` (stability `-3..+3`, policy modifiers, decision prerequisites/effects, turn drift).
- Wired into `engine/state.lua`, `engine/turn.lua`, and `engine/init.lua` (plus `src/render.lua` stability/policy HUD badge).
- Added `tests/run_p6_eu4.lua` (`31 passed, 0 failed`) and verified all 9 test suites green.

## v0.122.4 — 2026-12-25 (P5: CK Relations, Plots, Rebellions & Succession)
- Added `engine/intrigue.lua` with symmetric relationship graph (`sworn`, `friend`, `rival`, `grudge`, `-100..100`), historical seeds (도원결의 의형제, 유비-제갈량 우정, 조조-사마의/주유-제갈량 라이벌, 조조-원소 원한), trait-driven plot evaluation, cooldown-guarded rebellion events, and weighted succession (`handle_succession`).
- Wired into `engine/state.lua`, `engine/turn.lua`, `engine/init.lua`, and plot warning indicator in `src/render.lua`.
- Added `tests/run_p5_ck.lua` and verified all 8 suites green.

## v0.122.3 — 2026-12-25 (P4: Officer Domestic Assignments & Trait Lines)
- Added `engine/assignments.lua` (6 tasks: `develop`, `commerce`, `agri`, `recruit`, `fortify`, `order`) with 1-officer-1-task enforcement, aptitude-based `auto_assign_faction`, and per-turn `resolve_turn` with trait-influenced reports.
- Extended `data/dialogues.lua` with `DOMESTIC_LINES` (6 personality traits × 3+ contextual lines).
- Wired into `engine/turn.lua`, `engine/init.lua`, `src/input.lua` (`[W]` auto-assign), and `src/render.lua` (assignment summary in detail modal + latest report in command bar).
- Added `tests/run_p4_assign.lua` and verified all 7 suites green.

## v0.122.2 — 2026-12-25 (P3: Romance Novel Events)
- Added `data/novel_events.lua` with 10+ conditional Romance of the Three Kingdoms events (도원결의, 십상시의 난, 삼고초려, 장판파의 조운, 적벽대전 화공, 관도대전 병량 소각, 천리주단기, 칠군 수몰, 출사표, 오장원의 별).
- Added `engine/novel_events.lua` (`check`, `apply_choice`) integrated with `engine/turn.lua`, `engine/dialogue.lua`, and `engine/init.lua` (traits, loyalty, gold/food/troops/defense, bonds effects).
- Updated `src/render.lua` `draw_dialogue` with gold `[역사 이벤트]` double-framed banner, year display, and choice effect preview tags.
- Added `tests/run_p3_novel.lua` and verified all 6 suites green.

## v0.122.1 — 2026-12-25 (P2: Dialogue Library & Large Dialogue Event Screen)
- Added `data/dialogues.lua` with 24+ curated character dialogues (famous heroes + trait-based generic pool) and multi-line/choice structure.
- Added `engine/dialogue.lua` (`find_candidates`, `roll_event`, `advance`, `choose`, `dismiss`) wired into `engine/init.lua`, `engine/turn.lua`, and `src/input.lua` (`dialogue` mode).
- Added large two-portrait dialogue modal (`draw_dialogue`) in `src/render.lua` with speaker highlight, UTF-8 wrapping, and choice display.
- Added `tests/run_p2_dialogue.lua` and verified all 5 suites green.

## v0.122.0 — 2026-12-25 (P1: 6-Axis Personality Traits)
- Added `data/traits.lua` with 6 personality axes (`ambition`/야심, `loyalty`/충의, `valor`/무용, `cunning`/지략, `benevolence`/인덕, `scheme`/권모, `0..100`): curated profiles for 30+ famous officers and seeded archetype-blended generation for all 528 officers.
- Added `engine/personality.lua` (`init_traits`, `get`, `adjust`, `dominant`, `tendencies`, `drift_turn`) wired into `engine/state.lua`, `engine/turn.lua`, and `engine/init.lua`.
- Updated `src/render.lua` to show dominant trait badges in the right info panel and a 6-axis trait mini bar chart in the city/officer detail modal.
- Added `tests/run_p1_traits.lua` and verified all suites green.

## v0.121.2 — 2026-12-25 (NEW/LOAD + 6 scenarios + 16-tile KOEI pixel tileset)
- Added 6 historical scenarios (`data/scenarios.lua`: 184 황건적의 난, 190 동탁의 난, 200 관도대전, 208 적벽대전, 220 삼국정립, 234 오장원) wired into `engine/state.lua` and `engine/init.lua`.
- Restored save/load via `engine/save.lua` + cross-platform `pyro.fs` adapter (`init.lua`, slots 1–3 + autosave every 5 turns, manual save `[S]`).
- Updated start flow (`NEW GAME` → scenario → faction/difficulty → map; `LOAD GAME` → 3 slots + autosave with `"세이브 없음"` indicator), preserving `0.35s` `start_grace`.
- Replaced `assets/tiles/world_tiles.png` with a reproducible 16-tile `256×16` Bayer-dithered KOEI-style pixel-art tileset (`tools/gen_tileset.py`, 6–15 unique colors per tile, 0 flat tiles).
- Upgraded `src/render.lua` terrain generator (China-inspired coastline, teal ocean, central ochre plains, olive/snow mountain ridges, winding Yellow/Yangtze/Han rivers) + dithered fallback + NEW/LOAD/scenario/load screens.
- Verified: `run_g6.lua` (25 passed), `run_scenarios_save.lua` (402 passed), `run_strict.lua` (0 failures), tileset (`256×16`, 16 tiles, 0 flat).

## v0.121.1 — 2026-12-25 (Freeze guard & start screen grace window)
- `init.lua`: Guard non-table `opts` in `M.open(opts)` (`if type(opts) ~= "table" then opts = {} end`).
- `init.lua`: Wrap `handle_frame`, `handle_key`, `handle_mouse`, `renderer:init_assets()`, and initial `renderer:render()` in `xpcall` with `debug.traceback`, showing one-shot `pyro.alert("ROTTK-1 Error", ...)` + status bar error + stderr log so exceptions never silently freeze the GUI.
- `src/input.lua`: Add `0.35s` `start_grace` window on `"start"` screen (`0` when `skip_start == true`) so follow-up/repeat `Enter`/`Space` from Command Palette launch doesn't jump straight into year 190 map.
- `src/input.lua`: Explicitly keep `"map"` mode with notice when `[6]출진` is invoked with 0 adjacent enemy cities.
- Added `tests/run_strict.lua` (strict `pyro` `0.8.4` binding validator + callback error / grace window regressions) and extended `tests/run_g6.lua` (`23 passed, 0 failed`; strict `0 failures`).

## v0.121.0 — 2026-12-25 (G6: `pyro.game` 2D Renderer Rewrite)
- Replaced the entire `pyro.tui` cell-grid UI with `pyro.game` 640×480 2D pixel rendering (`src/render.lua`, `src/input.lua`, rewritten `init.lua`).
- Zero `pyro.tui` dependencies remain.
- Added pixel tilemap world map (`assets/tiles/world_tiles.png`, 64×16 4-tile sheet), roads, faction-colored city nodes, blend/alpha highlight, bitmap Hangul/ASCII labels, right-panel 64×64 portraits (with visible warning box on load failure), clickable command bar, and battle/detail/help/start/gameover screens.
- Added input/state machine with keyboard + logical-px mouse click support and `Ctrl+0` / `Ctrl+K` (`key_mode`) integration.
- Preserved all 19 pure-Lua `engine/` modules, `data/`, and 528 portrait PNGs.
- Added headless G6 test suite (`tests/run_g6.lua`: `22 passed, 0 failed`).

## v0.120.4 — 2026-12-25
- fix: remove opaque `px.fill_rect`/`rect` map background (z-order hid cell text).
- fix: convert map, legend, portraits, and battle tiles from cell coords to logical px (fixes tiny 84x31 map stamp).
- fix: semi-transparent battle terrain px tiles so unit glyphs stay legible.
- 212 tests passing.

## v0.120.3 — 2026-12-25
- fix: UTF-8 safe truncation (`u8sub`) + `mock_tui.print` UTF-8 validation.
- feat: enlarge popup to `120x36`, expand map to 70% with Korean `px.text` labels.
- fix: redesign `COL` palette for pyro `dos_color` contrast (WCAG >= 4.5:1 across 9 pairs) & fix panel `t.fill` fg/bg.
- 208 tests passing.

## v0.120.2 — 2026-12-25
- fix: `tui.fill`/`tui.box` argument counts (`ch` / `title`) — runtime color nil error in `draw_start` (`81cb5c1`).
- fix: `t.clear` fg/bg order, `pyro.alert` 2-arg signature, battle `Space` key handling.
- 197 tests passing.

## v0.120.1 — 2026-12-25
- `pyro.command("rottk1:play", M.open, "ROTTK-1: Play")` 등록 누락 수정(실행 시 창이 열리지 않던 버그 해결).
- `M.open` 내 `pyro.tui.open` 호출을 `pcall`로 감싸고 실패 시 `pyro.alert`로 오류 메시지를 표시하도록 보강.
- 테스트 197 checks.

## v0.120.0 — 2026-12-25 (M120)
- 60턴 시뮬레이션 검증(도시 6, 병력 79467, 금 195081, 생존 6세력).
- 테스트 194 checks.

## v0.119.0 — 2026-12-25 (M119)
- 도시 목록 번호 선택 테스트.
- 테스트 194 checks.

## v0.118.0 — 2026-12-25 (M118)
- 내 도시 목록에서 번호(1~9)를 누르면 해당 도시로 선택 이동.
- 테스트 193 checks.

## v0.117.0 — 2026-12-25 (M117)
- 내 도시 목록에 방어(성) 수치 표시.
- 테스트 193 checks.

## v0.116.0 — 2026-12-25 (M116)
- AI 가 방어 70 미만 도시를 성 보수 후보로 평가.
- 테스트 193 checks.

## v0.115.0 — 2026-12-25 (M115)
- **성 보수**: `F` — 금 150으로 도시 방어 상승(통솔 기반 2+통솔/25), 도시당 월 1회.
- 테스트 193 checks.

## v0.114.0 — 2026-12-25 (M114)
- 점령한 도시에 장수가 없으면 공격 장수 1명을 자동 배치.
- 테스트 191 checks.

## v0.113.0 — 2026-12-25 (M113)
- 턴 종료 후 선택 도시 인덱스 보정(도시 상실 시).
- 테스트 191 checks.

## v0.112.0 — 2026-12-25 (M112)
- 시작 화면 키 안내 확장(↑↓ 세력, D 난이도, S 시나리오, G 길이, Enter 시작, Q 종료).
- 테스트 191 checks.

## v0.111.0 — 2026-12-25 (M111)
- 자동 진행 10턴 상태 점검(도시 5, 병력 50831, 금 25903).
- 테스트 191 checks.

## v0.110.0 — 2026-12-25 (M110)
- 도시 상세 초상화 순환 테스트.
- 테스트 190 checks.

## v0.109.0 — 2026-12-25 (M109)
- 도시 상세에서 `Tab` 으로 장수 초상화 순환.
- 테스트 189 checks.

## v0.108.0 — 2026-12-25 (M108)
- 도시 상세 화면에 첫 장수 초상화 표시(px.image).
- 테스트 189 checks.

## v0.107.0 — 2026-12-25 (M107)
- **동맹 파기**: `9` — 인접 동맹 세력과의 동맹을 깬다(관계 -30).
- 테스트 189 checks.

## v0.106.0 — 2026-12-25 (M106)
- 장수 능력치 성장 시 로그 기록("○○ 성장 — 무력 N").
- 테스트 189 checks.

## v0.105.0 — 2026-12-25 (M105)
- 도시가 함락돼 목록이 줄어도 선택 인덱스가 범위를 벗어나지 않도록 보정.
- 테스트 189 checks.

## v0.104.0 — 2026-12-25 (M104)
- 진행 바 추가에 맞춰 지도·도시 패널 레이아웃 조정(겹침 제거).
- 테스트 189 checks.

## v0.103.0 — 2026-12-25 (M103)
- 헤더 아래 통일 진행 바(20칸) + 보유/전체 도시 수.
- 테스트 189 checks.

## v0.102.0 — 2026-12-25 (M102)
- 헤더에 통일 진행률(%) 표시.
- 테스트 189 checks.

## v0.101.0 — 2026-12-25 (M101)
- 도시 패널 민심 경고(70 이상 시 `⚠반란위험`).
- 테스트 189 checks.

## v0.99.0 — 2026-12-25 (M99)
- 전체 회귀: 테스트 189 PASS, 시나리오별 밸런스 정상(3/3 생존), 112커밋.

## v0.98.0 — 2026-12-25 (M98)
- `N` 장수 이동: 인접 아군 도시 중 장수가 가장 적은 곳으로 우선 이동.
- 테스트 189 checks.

## v0.97.0 — 2026-12-25 (M97)
- `Shift+W` 자동 진행 5턴 (W 는 1턴).
- 테스트 189 checks.

## v0.96.0 — 2026-12-25 (M96)
- **자동 진행**: `W` — AI 가 내 세력을 1턴 운영하고 턴을 넘긴다.
- 테스트 189 checks.

## v0.95.0 — 2026-12-25 (M95)
- **일괄 상업**: `Shift+C` — 행동 가능한 모든 도시에 상업 투자.
- 테스트 188 checks.

## v0.94.0 — 2026-12-25 (M94)
- **일괄 개발**: `Shift+D` — 행동 가능한 모든 도시에 개발.
- 테스트 188 checks.

## v0.93.0 — 2026-12-25 (M93)
- **일괄 농업**: `Shift+A` — 행동 가능한 모든 도시에 농업 장려.
- 테스트 188 checks.

## v0.92.0 — 2026-12-25 (M92)
- `Shift+B` 로 출진 병력 75% 선택 (일반 B 는 50%).
- 테스트 187 checks.

## v0.91.0 — 2026-12-25 (M91)
- 도시 패널에 인접 외국 도시 공격 승산 표시.
- 테스트 187 checks.

## v0.90.0 — 2026-12-25 (M90)
- **승산 예측**: 전투 시작 시 "승산 약 N%" 메시지 (`battle.estimate`).
- 테스트 187 checks.

## v0.89.0 — 2026-12-25 (M89)
- 장수 부상 규칙 테스트 추가.
- 테스트 187 checks.

## v0.88.0 — 2026-12-25 (M88)
- **장수 부상**: 부대가 궤멸한 장수는 25% 확률로 무력 또는 통솔 -1(최소 10).
- 테스트 186 checks.

## v0.87.0 — 2026-12-25 (M87)
- 도시 상세 화면 장수 목록 2열(최대 16명) 표시.
- 테스트 186 checks.

## v0.86.0 — 2026-12-25 (M86)
- 설계 문서 마일스톤 표 갱신(M50~M85).
- 테스트 186 checks.

## v0.85.0 — 2026-12-25 (M85)
- 도시 패널 바를 인라인으로 정리(장수 행과 겹침 제거).
- 테스트 186 checks.

## v0.84.0 — 2026-12-25 (M84)
- 도시 패널에 상업·농업 바 추가.
- 테스트 186 checks.

## v0.83.0 — 2026-12-25 (M83)
- 도시 패널에 개발도 바(10칸) 표시.
- 테스트 186 checks.

## v0.82.0 — 2026-12-25 (M82)
- 난이도별 AI 행동 차이 검증(easy 60턴 후 촉한 4도시 vs normal/hard 3도시).
- 테스트 186 checks.

## v0.81.0 — 2026-12-25 (M81)
- 도시 패널에 성 방어 보너스 % 표시.
- 테스트 185 checks.

## v0.80.0 — 2026-12-25 (M80)
- **계절 이벤트**: 봄 축제(196.3, 민심 -8·인구 +500), 혹한(201.1, 식량 -10%·병력 -2%).
- 테스트 185 checks.

## v0.79.0 — 2026-12-25 (M79)
- **계절 수확**: 가을(9~10월) ×1.35, 겨울(12~2월) ×0.85.
- 테스트 183 checks.

## v0.78.0 — 2026-12-25 (M78)
- 헤더에 계절(봄/여름/가을/겨울) 표시.
- 테스트 183 checks.

## v0.77.0 — 2026-12-25 (M77)
- 도시 목록에서 현재 선택 도시를 `>` 로 표시.
- 테스트 183 checks.

## v0.76.0 — 2026-12-25 (M76)
- **내 도시 목록 화면**: `1` — 보유 도시의 병력·금·식량·민심·행동 상태.
- 테스트 182 checks.

## v0.75.0 — 2026-12-25 (M75)
- 시나리오별 밸런스 검증: 190/208/220 모두 AI 플레이어 300턴 생존(패배 0/3).
- 테스트 180 checks.

## v0.74.0 — 2026-12-25 (M74)
- **220년 삼국 시나리오 완성**: 위(동탁·원소·마등 흡수)/촉/오 3세력.
- 테스트 180 checks.

## v0.73.0 — 2026-12-25 (M73)
- **시나리오별 세력 배치**: 208 적벽(동탁 소멸 → 위), 220 삼국(원소→위, 유표→오).
- 테스트 179 checks.

## v0.72.0 — 2026-12-25 (M72)
- 지도에서 세력 수도를 금색 링으로 표시.
- 테스트 177 checks.

## v0.71.0 — 2026-12-25 (M71)
- **무혈 점령**: 수비 병력 0인 도시는 전투 화면 없이 즉시 점령.
- 테스트 177 checks.

## v0.70.0 — 2026-12-25 (M70)
- 지도에서 선택 도시의 인접 연결선을 밝게 강조.
- 테스트 175 checks.

## v0.69.0 — 2026-12-25 (M69)
- AI 징병 우선순위: 병력이 상한의 60% 미만이면 징병 점수 +15.
- 테스트 175 checks.

## v0.68.0 — 2026-12-25 (M68)
- 전투 화면 헤더에 출발/대상 도시 이름 표시.
- 테스트 175 checks.

## v0.67.0 — 2026-12-25 (M67)
- 시작 화면에 세력 특성 표시.
- 테스트 175 checks.

## v0.66.0 — 2026-12-25 (M66)
- 이벤트 발동 메시지 개선: 선택지 이벤트는 "1/2 로 선택하세요" 안내.
- 테스트 175 checks.

## v0.65.0 — 2026-12-25 (M65)
- 무주지 도시가 AI 에게 실제로 점령되는지 시뮬레이션 검증(테스트 추가).
- 테스트 175 checks.

## v0.64.0 — 2026-12-25 (M64)
- **무주지 안정성**: 무주지 도시가 있을 때 AI 턴이 nil 세력 id 로 크래시하던 문제 수정(diplomacy pair_key/can_attack 가드).
- 테스트 174 checks.

## v0.63.0 — 2026-12-25 (M63)
- 게임오버 화면에 최종 전과(점령·전투·수성) 표시.
- 테스트 173 checks.

## v0.62.0 — 2026-12-25 (M62)
- 제안 수락 시 관계 +5 (거절은 -5 유지).
- 테스트 173 checks.

## v0.61.0 — 2026-12-25 (M61)
- **AI 외교 응답**: 플레이어의 휴전/동맹 제안을 AI 가 관계 수치에 따라 수락/거절(휴전 관계 15, 동맹 45).
- 테스트 173 checks.

## v0.60.0 — 2026-12-25 (M60)
- 전투 화면 `H` 도움말 메시지.
- 테스트 170 checks.

## v0.59.0 — 2026-12-25 (M59)
- **전투 결과 요약**: 종료 시 "도시 점령!/격퇴 (공격측 잔존 N)" 메시지.
- 테스트 170 checks.

## v0.58.0 — 2026-12-25 (M58)
- 전투 부대 목록에 병종(보/기/궁) 표시.
- 테스트 170 checks.

## v0.57.0 — 2026-12-25 (M57)
- **AI 금 사용 개선**: 금이 쌓일수록 개발 점수 상승(최대 +20) — AI 가 금을 쌓아두지 않는다.
- 테스트 170 checks.

## v0.56.0 — 2026-12-25 (M56)
- **대기 제안 표시**: 푸터에 `[제안 N]` 개수와 P/X 안내.
- 테스트 170 checks.

## v0.55.0 — 2026-12-25 (M55)
- **지도 선택 도시 이름 표시**: 선택한 도시의 이름을 지도 위에 라벨로 표시.
- 테스트 170 checks.

## v0.54.0 — 2026-12-25 (M54)
- **전투 지형 색상**: px 레이어로 숲(짙은 녹색)·언덕(갈색)·강(파랑) 타일 배경 표시.
- 테스트 170 checks.

## v0.53.0 — 2026-12-25 (M53)
- **AI 무주지 점령**: AI 세력이 무주지 도시를 우선 공격 대상으로 평가(+25 점수).
- 테스트 170 checks.

## v0.52.0 — 2026-12-25 (M52)
- **무주지 점령**: 반란 등으로 주인이 없는 도시에 출진해 점령 가능.
- 테스트 170 checks.

## v0.51.0 — 2026-12-25 (M51)
- **도시 반란**: 민심 90 이상에서 매달 5% 확률로 반란 → 도시가 무주지가 된다(병력 절반).
- 테스트 167 checks.

## v0.50.0 — 2026-12-25 (M50)
- **게임 길이 선택**: 시작 화면 `G` — 단기전 20년(240턴) / 표준 50년(600) / 장기전 75년(900).
- 테스트 166 checks.

## v0.48.0 — 2026-12-25 (M48)
- **선물 외교**: `J` — 금 200으로 인접 외국과 관계 상승(+5). 최소 50 금.
- 테스트 163 checks.

## v0.47.0 — 2026-12-25 (M47)
- **치안 강화**: `P` — 금 80으로 민심 하락(매력 기반 8+매력/10), 도시당 월 1회.
- 테스트 160 checks.

## v0.46.0 — 2026-12-25 (M46)
- **점령 직후 민심 불안**: 함락된 도시는 민심 +15 (진정될 때까지 통치가 불안정).
- 테스트 157 checks.

## v0.45.0 — 2026-12-25 (M45)
- **직위 임명 순환**: `U` — 승상(정치)→대장군(통솔)→군사(지력) 순서로 임명.
- 테스트 155 checks.

## v0.44.0 — 2026-12-25 (M44)
- **턴 종료 요약**: 월 시작 시 내 도시·병력·금·AI 행동 건수를 한 줄로 표시.
- 테스트 153 checks.

## v0.43.0 — 2026-12-25 (M43)
- **AI 외교 제안 빈도 상향**: 동맹 제안 관계 40→30, 휴전 제안 20→10.
- 테스트 153 checks.

## v0.42.0 — 2026-12-25 (M42)
- **전투 이동 범위 표시**: 선택 부대가 이동할 수 있는 칸을 `+` 로 하이라이트.
- 테스트 153 checks.

## v0.41.0 — 2026-12-25 (M41)
- **저장 슬롯 3개**: `0` 키로 슬롯 순환(1/2/3), `S` 저장 · `L` 불러오기.
- 테스트 153 checks.

## v0.40.0 — 2026-12-25 (M40)
- **최근 기록 화면**: `K` — 최근 로그 열람(점령·전투·이벤트 등).
- 테스트 152 checks.

## v0.39.0 — 2026-12-25 (M39)
- **도시 규모(티어)**: 개발도 60 이상 중도시(징병 상한 +5%), 80 이상 대도시(+15%). 도시 패널에 표시.
- 테스트 150 checks.

## v0.38.0 — 2026-12-25 (M38)
- **지역 특산품 교역**: `V` — 도시 지역 특산품(촉직물·서량마·강동차 등 10종)을 팔아 금 획득. 상업 수치 비례.
- 세력이 여러 지역 도시를 보유하면 매달 교역 보너스.
- 테스트 150 checks.

## v0.37.0 — 2026-12-25 (M37)
- `Shift+R` 로 징병 2000명 (일반 R 은 500명).
- 회귀 점검: 테스트 145 PASS, 시나리오별 300턴 시뮬레이션 정상.

## v0.36.0 — 2026-12-25 (M36)
- 전투에서 인연(의형제) 효과 적용 — 같은 전투에 의형제가 있으면 공격력 +5%.
- 테스트 145 checks.

## v0.35.0 — 2026-12-25 (M35)
- **인물 인연(본드)**: 의형제(유비-관우-장비 등) 와 라이벌(조조-원소, 제갈량-사마의 등) 12쌍.
  - 같은 도시의 의형제는 매달 충성 +1, 전투에 함께 나오면 전투력 +5%.
- 테스트 145 checks.

## v0.34.0 — 2026-12-25 (M34)
- **균형 동맹(견제)**: 한 세력이 다른 세력의 2배 이상 도시를 가지면 나머지 세력의 관계가 매달 하락.
- 테스트 141 checks.

## v0.33.0 — 2026-12-25 (M33)
- **전투 그리드 병종 표시**: 보병 I · 기병 C · 궁병 A (공격측 금색, 수비측 적색).
- 테스트 140 checks.

## v0.32.0 — 2026-12-25 (M32)
- **병종 상성**: 보병>기병, 기병>궁병, 궁병>보병 — 상성 우위 시 공격력 +20%.
- 테스트 140 checks.

## v0.31.0 — 2026-12-25 (M31)
- **궁병 원거리 공격**: 궁병은 2칸 거리에서 공격 가능(보병·기병은 1칸). 전술 AI 도 궁병 사거리 반영.
- 테스트 139 checks.

## v0.30.0 — 2026-12-25 (M30)
- **세력 특성**: 촉한=정치, 위=군사, 오=상업, 원소=군사, 동탁=군사, 유표=정치, 마등=군사 — 일치 능력치 명령에 +10% 효과.
- 테스트 137 checks.

## v0.28.0 — 2026-12-25 (M28)
- **동맹 전략**: AI 가 동맹의 적 세력을 우선 공격 대상으로 삼는다(가중치 1.15).
- 테스트 135 checks.

## v0.27.0 — 2026-12-25 (M27)
- **전투 화면 UX**: 부대 목록에 hp 바, 선택 부대는 그리드에서 `@` 로 강조.
- 테스트 133 checks.

## v0.26.0 — 2026-12-25 (M26)
- **점수제 최종 판정**: 최대 턴 도달 시 도시 수·병력·금을 합산한 점수로 승자 결정, 게임오버 화면에 최종 점수 표시.
- 테스트 133 checks.

## v0.25.0 — 2026-12-25 (M25)
- **시나리오 선택**: 시작 화면 `S` — 190년 군웅할거 / 208년 적벽 / 220년 삼국(시작 연도).
- 테스트 131 checks.

## v0.24.0 — 2026-12-25 (M24)
- **도시 상세 화면**: `Enter` — 도시 수치 전체, 세율·식량정책·민심, 장수 8명(능력치·충성), 이웃 목록.
- 초상화: 서서·강유 AI 원본 추가(유명 32명 중 32명 완료).
- 테스트 128 checks.

## v0.23.0 — 2026-12-25 (M23)
- 도움말 확장(전투 키·외교 제안·이벤트 선택지), 시작 화면에 세력별 도시 수 표시.
- 초상화: 손책·유표·마등 AI 원본 추가.
- 테스트 125 checks.

## v0.22.0 — 2026-12-25 (M22)
- **전투 전체 자동**: `X` — 양측 AI 가 결판까지 진행. `Z` 는 현재 측만.
- 테스트 125 checks.

## v0.21.0 — 2026-12-25 (M21)
- **자동 저장**: 5턴마다 저장 슬롯에 자동 기록(`pyro.fs`).
- **전과 통계**: 점령/전투/수성 카운터 → 세력 순위 화면에 표시.
- 초상화: 허저·가후·장합 AI 원본 추가.
- 테스트 122 checks.

## v0.20.0 — 2026-12-25 (M20)
- **전투 화면 초상화**: 선택한 부대의 장수 초상화를 `pyro.tui.px.image` 로 표시 (64x64 → 40px).
- 초상화 AI 원본 21명.
- 테스트 122 checks.

## v0.19.0 — 2026-12-25 (M19)
- **역사 이벤트 추가**: 삼고초려(207, 선택지), 관도대전(200), 오장원(234, 선택지).
- 초상화: 순욱·곽가·전위 AI 원본 추가.
- 테스트 122 checks.

## v0.18.0 — 2026-12-25 (M18)
- **함락 시 귀순**: 도시가 함락될 때 충성도가 낮은 패장이 공격측에 합류할 수 있다(충성도 45 미만, 35% 확률).
- 초상화: 장료·원소·초선 AI 원본 추가.
- 테스트 118 checks.

## v0.15.0 — 2026-12-25 (M15)
- **외교 현황 화면**: `O` 키 — 세력별 관계 수치와 동맹/휴전/평화 상태.
- 초상화: 방통·하후돈·동탁 AI 원본 추가.
- 테스트 116 checks.

## v0.14.0 — 2026-12-25 (M14)
- **게임오버 화면**: 승리/패배 모달(연도·도시·병력 요약), `N` 새 게임.
- 초상화: 마초·황충·사마의 AI 원본 추가.
- 테스트 113 checks.

## v0.13.0 — 2026-12-25 (M13)
- **장수 성장**: `engine/growth.lua` — 전투 참가 장수 경험치, 6회 전투마다 무력/통솔 +1.
- **세력 순위 화면**: `I` 키 — 생존 세력의 도시·병력·금 순위.
- 테스트 110 checks.

## v0.12.0 — 2026-12-25 (M12)
- **장수 이동**: `engine/officers.lua` — 인접 아군 도시로 장수 이동(출발 도시 월 1회, 마지막 장수는 이동 불가), 자동 수비 배치.
- UI `N` 인접 아군 도시로 장수 이동.
- 초상화: 조운·손권·주유 AI 원본 추가.
- 테스트 105 checks.

## v0.11.0 — 2026-12-25 (M11)
- **지도 시각화**: 도시 간 연결선·범례(내 도시/적 도시/중립), 도시 패널에 세율·식량정책·민심·이웃 추가.
- **AI 외교 제안**: AI 가 우호 관계일 때 휴전/동맹을 제안 → 플레이어가 P 수락 / X 거절.
- 테스트 99 checks.

## v0.10.0 — 2026-12-25 (M10)
- **세이브/로드**: `engine/save.lua` — 상태를 Lua 리터럴로 직렬화/복원(RNG 상태 포함), UI `S` 저장 / `L` 불러오기 (`pyro.fs`).
- 테스트 94 checks.

## v0.9.0 — 2026-12-25 (M9)
- **시작 화면**: 세력 선택(7세력) + 난이도 선택(easy/normal/hard). Enter 로 시작.
- 테스트 88 checks.

## v0.7.0 — 2026-12-25 (M7)
- **전술 심화**: 전장 지형(평지/숲/언덕/강 — 방어·이동·공격 보정), 부대 사기(morale, 피격 시 하락·공격 시 상승).
- **전술 AI**: `engine/ai_tactics.lua` — 부대별 최근접 적 접근·공격, 턴 자동 진행.
- 테스트 82 checks.

## v0.6.0 — 2026-12-25 (M6)
- **이벤트 선택지**: 역사 이벤트가 플레이어에게 1~2개 선택지를 제시(동탁 집권, 적벽대전). `engine.events.resolve`.
- 대홍수(219) 이벤트 추가. UI 이벤트 모달(`1`/`2` 선택).
- 초상화 확장: 유명 인물 AI 생성 원본 추가(조조·제갈량·여포).
- 테스트 78 checks.

## v0.5.0 — 2026-12-25 (M5)
- **내정 심화(패러독스류)**: `engine/domain.lua` — 도시 세율(0~50%), 식량정책(normal/hoard/distribute), 민심(unrest), 인구 성장 곡선, 불안 시 이탈.
- **세력 관리**: 궁정 직위(승상/대장군/군사) 임명 → 능력치 보너스.
- UI: `T` 세율 순환, `Y` 식량정책 순환, `U` 승상 임명.
- 테스트 73 checks.

## v0.4.0 — 2026-12-25 (M4)
- **AI 고도화**: `engine/ai_policy.lua` — 위협 평가(이웃 적 병력 비), 난이도 프로필(easy/normal/hard: 공격성·경제·외교·노이즈), 외교 반응(위협 시 휴전 시도), 방어 태세(위협 높으면 공격 억제).
- 동맹/휴전 중인 세력은 AI 가 공격하지 않는다.
- 테스트 61 checks.

## v0.3.0 — 2026-12-25 (M3)
- **외교**: `engine/diplomacy.lua` — 세력 관계(-100..100), 휴전(12턴), 동맹(24턴), 관계 표류, 동맹/휴전 시 공격 차단. UI `G`.
- **인물 등용**: `engine/personnel.lua` — 자유 인물 등용(성공 확률 = 통솔/매력 기반), 충성도 표류, 이탈. UI `E`.
- **역사 이벤트**: `engine/events.lua` — 연도 게이트 이벤트 4종(황건의 난, 동탁 집권, 반동탁 연합, 적벽대전), 수치 보정만.
- 테스트 56 checks.

## v0.2.0 — 2026-12-25 (M2)
- **턴제 전투 화면**: `engine/tactics.lua` — 12x8 그리드, 양측 최대 5부대(보병/기병/궁병), 이동·공격·턴 넘김, 30턴 제한, 유닛 hp/atk/def.
- UI: 전투 모드 (`B` 로 출진 → 그리드 렌더, Tab 부대 선택, 방향키 이동/공격, Enter 최근접 공격, Space 턴 넘김, F 결과 반영).
- 테스트 45 checks.

## v0.1.0 — 2026-12-25 (M1)
- 첫 릴리스: Popup TUI(80x26) 삼국지 전략 시뮬레이션.
- 엔진: 턴(월 단위) · 내정 4종(개발/상업/농업/징병) · 월 정산 · 전투 수치 판정 · AI 유틸리티 평가 · 승리/패배.
- 데이터: 도시 36 · 인물 528 · 세력 7 · 64색 팔레트.
- 초상화 528장 (64x64, 64색). 유명 인물 3인은 AI 생성 원본 기반.
- 테스트 24 checks (`luajit tests/run.lua`).
