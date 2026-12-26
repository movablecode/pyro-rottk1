# ROTTK-1 (`pyro-rottk1`)

Three Kingdoms retro grand strategy game plugin for **pyro**, built on the **`pyro.game` 2D framebuffer renderer** (`640×480` logical resolution, independent OS window, pixel tilemap, 128×128 portraits, bitmap dot-matrix Korean/ASCII font).

> Zero `pyro.tui` dependencies. All pure-Lua game logic lives in `engine/`.

## Requirements
- **pyro** with `pyro.game` G1–G5 (`7b1d1c9` or later)
- Plugins dir: `plugins/local/rottk-1/` (or install via plugin catalog)

## Run
- Command Palette: `ROTTK-1: Play` (`rottk1:play`)
- Or menu: `Tools -> Plugins -> ROTTK-1: Play`

## Key Features
- **6-Axis Read-Only MBTI Personality Traits**: `social` (사교), `daring` (대담), `cold` (냉철), `principle` (원칙), `dominance` (지배욕), `suspicion` (의심) — fixed at character creation; zero in-game mutations.
- **129/129 Curated Romance Hero Voices**: All 129 curated historical officers have dedicated lines across `dialogue_hooks` (`dh=129`), `emergent_lines` (`em=129`), and `domestic_lines` (`dm=129`).
- **Two-Officer Encounters & Novel Events**: **2,878** curated same-city encounter pairs (`sworn_reunion`, `rival_debate`, `impeach`, `banquet`, `spar`, `power_clash`), **2,358** Romance novel events (`data/novel_events.lua`), and **2,886** character dialogues (`data/dialogues.lua`).
- **Character Dialogues & Hooks**: Contextual reaction hooks wired into live battle, diplomacy, and domestic assignments.
- **Officer Lifecycle**: Historical birth/death ages, annual aging, retirement/farewell narratives, and automatic ruler succession.
- **CK Intrigue**: Officer relation network (`sworn`/`friend`/`rival`/`grudge`), plot/rebellion evaluation with cooldown, and narrative logging (`source="intrigue"`).
- **Imperial & Legitimacy System**: Claim Emperor (`C` in policy view), legitimacy (`0..100`), authority checks, diplomatic backlash, alliance crises, rebel risk & diplomacy modifiers, dominant AI (`≥10` cities) `stab=0`/vacant-throne stabilization (**S65**), regression guard (`tests/run_s67_ai_imperial_guard.lua`, **S67**), and historical events (`engine/imperial.lua`).
- **Trait-Driven Foreign Policy**: Faction leader 6-axis traits shape aggression, betrayal risk, honor, opportunism, and alliance acceptance/breakups (`engine/foreign_policy.lua`).
- **EU4 Faction Ideas**: 6 unlockable faction ideas (`농정혁신`, `병법수련`, `상업진흥`, `축성강화`, `외교술`, `민심안정`) wired into battle, economy, and diplomacy (`engine/ideas.lua`).
- **EU4 Policies & Decisions**: National policies, one-shot decisions, and stability (`engine/policies.lua`, `engine/policy.lua`).
- **Manual Tactical Combat**: Turn-based 12×8 grid battles (`Enter` from attack select, `1..5` direct unit select, `Tab` cycle, arrows/`hjkl` move, `Enter` attack, `Space` end turn with AI defender, `Esc`/`f` retreat, `a` legacy auto-resolve) with post-battle dialogue hooks.
- **Victoria Regional Economy**: City infrastructure (`road`, `irrigation`, `market`, `academy`), pop strata, tax rates, regional goods, and seasonal market prices (`engine/economy.lua`, `data/goods.lua`).
- **Chronicle & Unified Event Queue**: Bounded FIFO `st.event_queue` (`MAX_QUEUE = 12`, `MAX_PER_TURN = 4`), live campaign stats (`전투 N · 점령 M (아군 K)`), and full save/load persistence with legacy save compatibility (`engine/save.lua`).

## Controls
| Screen | Key / Input | Action |
|---|---|---|
| Global (engine) | `Ctrl+0` | Reset window to exact 1:1 (`640×480`) |
| Global (engine) | `Ctrl+K` | Toggle game-key mode (`[KEY]` HUD badge) |
| Start Menu | `↑`/`↓` · `Enter` | Choose `NEW GAME` / `LOAD GAME` / `삽화 도감` |
| Scene Gallery (`삽화 도감`) | `↑`/`↓` · `←`/`→` · `Esc` | Move entry · Turn page (`12/page`) · Back to menu |
| Scenario Select | `↑`/`↓` · `Enter` · `Esc` | Pick 1 of 6 scenarios (`184`/`190`/`200`/`208`/`220`/`234`) |
| Load Menu | `↑`/`↓` · `Enter` · `Esc` | Load slot 1–3 or autosave (`"세이브 없음"` when empty) |
| Start (Faction) | `↑`/`↓` or `w`/`s`/`k`/`j` | Select faction |
| Start (Faction) | `d` | Cycle difficulty (`easy`/`normal`/`hard`) |
| Start (Faction) | `Enter` / `Space` | Start game |
| Map | `s` | Manual save (slot 1; autosave every 5 turns) |
| Map | `←`/`→`/`Tab`/`h` or Mouse click | Select city |
| Map | `1`/`d`, `2`/`c`, `3`/`a`, `4`/`r`, `5`/`f` | Develop / Commerce / Agri / Recruit / Fortify |
| Map | `6`/`x` | Attack target selection |
| Map | `w` | Auto-assign domestic officers for current city |
| Map | `R` | Officer Relationship Network (`relations`) |
| Map | `B` / `b` | Officer Biography & Lifecycle (`bio`) |
| Map | `P` / `p` | EU4 Policies & Victoria Economy (`policy`) |
| Map | `L` / `l` | Chronicle / Event Log Viewer (`log`) |
| Map | `T` / `t` | Dynasty Modal (`후계·명분` / `혼인·동맹` / `야심·포상` / `연쇄 서사`) |
| Map | `Space` / `n` | End turn |
| Map | `Enter` / `i` | City detail & officer portraits |
| Map | `?` / `g` / `H` / `h` | Help modal |
| Map | `Esc` / `q` | Close window |
| Relations / Bio | `←`/`→`/`↑`/`↓`/`Tab` · `R`/`B` · `Esc` | Select officer · Switch view · Back to map |
| Policy | `Tab` · `↑`/`↓` · `Enter` · `C` · `Esc`/`P` | Switch `정책`/`아이디어` · Select · Enact/Unlock · Claim Emperor · Back |
| Log Viewer | `Tab`/`←`/`→` · `↑`/`↓` · `Esc`/`L` | Filter (`전체`/`조우`/`기질`/`기록`, shows `전투`/`점령`/`아군`) · Scroll · Back |
| Attack Select | `←`/`→`/`Tab` · `Enter` · `a`/`A` · `Esc` | Cycle target · Tactical Battle · Auto-resolve · Cancel |
| Battle | `1..5`/`Tab` · Arrows/`hjkl` · `Enter` · `Space` · `Esc`/`f` | Select unit · Move · Attack · Turn (AI def) · Retreat |

## 콘텐츠 규모

- **조우 페어 (`data/encounter_lines.lua`)**: **1,700+** (**1,708** 고유 페어)
- **연의 이벤트 (`data/novel_events.lua`)**: **1,400+** (**1,422** 장면)
- **인물 대사 (`data/dialogues.lua`)**: **1,700+** (**1,716** 대화)
- **장면 삽화 (`assets/scenes/*.png`)**: **130종** (`256×144`, 64색 인덱스, 총 **370**건 매핑: 소설 `204` · 조우 `100` · 내정 `36` · 창발 `30`, 제목/해설 `130`종)
- **서사 문자열 총합**: **`28,566`** (`empty = 0`, `bad_utf8 = 0`, `129/129` 명장 전수 `≥ 41`건 커버리지)

## 장면 삽화

- **130종 픽셀 일러스트 (`assets/scenes/*.png`)**: 삼국지 명장면·일상·학당·축제·수군·공성·의술 등 **130장**을 `256×144`, 인덱스 컬러(`mode P`), `64색 이하` 팔레트로 수록했습니다(총 약 `3.44 MB`, 평균 `26.5 KB`, S78 +30종).
- **삽화 도감 (메인 메뉴)**: 시작 메뉴의 3번째 항목 **삽화 도감**에서 130종 전체 목록을 페이지 단위(`12장/쪽`, `[↑/↓]` 이동, `[←/→]` 페이지, `[ESC]` 복귀)로 확인할 수 있습니다.
  - **해금 항목**: `256×144` 삽화, 사건 제목, 키/이벤트 ID를 표시합니다.
  - **미해금 항목**: 어두운 실루엣 프레임과 연도/인물 기반 해금 힌트를 표시하며, PNG는 로드하지 않습니다.
  - **경량 지연 로딩**: 도감 전용 캐시(`gallery_cache`)는 현재 선택된 해금 삽화 1장만 유지하며, 도감을 닫으면 즉시 해제합니다.
- **세이브 해금 영속화 (`seen_scenes`)**: 연의 이벤트·조우 페어·내정/돌발 대화에서 삽화가 렌더링될 때 `st.seen_scenes[scene_key] = true`로 기록되어 저장/불러오기를 거쳐 유지됩니다(`engine/save.lua`). 기존 세이브 파일은 로드 시 빈 테이블(`{}`)로 자동 초기화됩니다.
- **적용 범위 (`data/scene_art.lua`)**: 연의 이벤트 `204`건(`M.SCENES`, S78 +30), 조우 페어 `100`건(`M.PAIR_SCENES`, S26), 내정 업무 `36`건(`M.DOMESTIC_SCENES`, S27), 돌발 이벤트 `30`건(`M.EMERGENT_SCENES`, S27) — 총 `370`건이 연결되어 있습니다(미사용 삽화 `0`건).
- **도감 분류 필터·다음 미해금 힌트 (S17)**: `[Tab]`으로 **전체 / 소설 / 조우 / 내정 / 창발** 탭을 전환하며 카테고리별 해금 수(`예: 조우 12/72`)와 **다음 미해금** 힌트를 표시합니다.
- **도감 상세 감상 모드 (S18·S23)**: 해금된 항목에서 `[Enter]`를 누르면 `[삽화 감상]` 전체 화면(`2×`, `512×288`)으로 삽화와 `M.BLURBS` 130종 한국어 짧은 해설(1~2줄)을 함께 감상하고 `[Enter/ESC]`로 복귀합니다.
- **세이브 마이그레이션 가드 (S19)**: `engine/save.lua`가 구버전 세이브(필드 누락), 비정상 타입, 배열형 `seen_scenes`를 안전하게 정규화하며 130종 이상 대량 해금 상태의 저장/복원을 보장합니다.
- **메인 메뉴 해금 현황 (S21)**: 시작 메뉴에 `삽화 해금 현황: 해금 X/130 (총 130종)`을 간결하게 표시합니다(지도 HUD 추가 없음).
- **해금 마일스톤 알림 (S29)**: `seen_scenes`가 **25 / 50 / 75 / 100**에 최초 도달할 때 알림을 표시하고 `st.scene_milestones`로 저장하여 각 마일스톤이 1회만 발동합니다.
- **도감 키·마우스 조작 확장 (S37)**: `PageUp/PageDown`, `Home/End`, 마우스 휠 이동, 탭·목록·미리보기 클릭 선택 및 상세 복귀를 지원합니다.
- **완전 제패 기념 화면 (S40)**: 전 종(130종)을 모두 해금하면 도감/상세 화면에서 `[G]`(또는 `R`)로 황금 테두리 `삽화 도감 완전 제패` 축하 화면(`130 / 130`)을 열 수 있습니다.
- **삽화 표시 토글 (S52·S60)**: 도감에서 `[V]`로 `st.settings.scene_art`(기본 `true`)를 켜고 끌 수 있습니다. 끄면 대화·대화면·도감 목록/상세·전후 회고·외교·교역·인물 전기·상세·출진 전야 등 **10개 전 경로**가 초상화/실루엣(`삽화 표시 꺼짐`)으로 폴백하며 PNG를 로드하지 않지만, `seen_scenes` 해금 및 마일스톤 기록은 그대로 유지됩니다.
- **서사 품질 중복 제거·재감사 (S47·S50)**: `tools/audit_content.py` 기반으로 완전 중복 대사 `0`건, `2줄 미만` 항목 `0`건, `<6자`/`>120자` 대사 `0`건을 확인했습니다(`docs/content-quality.md`).
- **도감 통계 요약·꺼짐 안내 (S56)**: 도감 상단에 `총 X/130 (Y%) · 완료분류 Z/4`를 표시하고, `삽화 표시`가 꺼져 있으면 하단에 `[주의] 삽화 표시가 꺼져 있습니다 ([V]로 켜기)` 안내를 표시합니다.
- **플러그인 인덱스 동기화 (S41·S55)**: `movablecode/pyro-plugin-index`를 `v0.122.142`(`18c7aa6`)로 갱신하고 Ed25519 minisig 서명 및 라이브 검증을 완료했습니다.
- **전후·외교·교역·인사 화면 삽화 연동 (S31·S32·S34)**: 공유 `draw_scene_event_overlay` 헬퍼로 전투 결과(`[전후 회고]`), 외교(`[외교 회고]`), 교역·정책(`[교역·외교]`), 인물 전기(`[인물 일화]`), 도시/인사 상세(`[인사 회고]`) 화면에서도 매핑된 삽화를 지연 로드하고 해금을 기록합니다.
- **캡션 바·1px 프레임 (S12)**: 130종 전 키에 한국어 제목(`M.TITLES`)을 매핑하고, 대화 모달의 `256×144` 삽화 주위에 1px 내부 테두리와 하단 한 줄 캡션 바를 표시합니다.
- **대화면 이벤트 연출 (S13)**: `dlg.stage = true` 또는 `ctx.event_stage = true`일 때 `M:render_event_stage`로 전환하여 전체 화면(`640×480`)에 상단 제목 바·중앙 `2×`(`512×288`) 삽화·하단 대사 패널·키 힌트(`[Enter/Space] 다음`, `[ESC] 건너뛰기`)를 표시합니다.
- **초상화 폴백**: 매핑이 없거나 해당 PNG 파일이 없으면 경고나 오류 없이 기존 **2인 초상화 대화 레이아웃**으로 조용히 폴백합니다.
- **스모크 검증 (S14)**: `luajit tests/run_s14_smoke_stage.lua`가 새 게임 진입 후 연의·조우·내정·돌발·도감·모달/대화면 전환을 40회 반복 점검하고 `seen_scenes` 해금·저장 복원을 검증합니다.
- **관련 도구**:
  - `python3 tools/gen_scenes.py` — 원본 PNG를 `256×144`·64색 인덱스 PNG(`assets/scenes/<key>.png`)로 일괄 변환
  - `python3 tools/audit_scenes.py` — 프롬프트·원본·생성 PNG·`data/scene_art.lua` 테이블별(`SCENES`/`PAIR_SCENES`/`DOMESTIC_SCENES`/`EMERGENT_SCENES`/`TITLES`) 커버리지 점검 (S15)
  - `python3 tools/audit_scene_quality.py` — 해상도·모드·색상 수·파일 크기·휘도 평균/표준편차·단일색 비중 품질 감사 (`docs/scene-quality.md`)

## Structure
- `pyro-plugin.moon` — plugin manifest (`rottk-1`, command `rottk1:play`, `standalone: true`)
- `init.lua` — thin `pyro.game` plugin glue (`640×480`, `30 fps`, lazy init)
- `src/render.lua` — 2D pixel renderer (tilemap, sprites, blend/alpha, portraits w/ missing warning, bitmap font, `relations`/`bio`/`policy`/`log` screens)
- `src/input.lua` — state machine & keyboard/mouse/frame input handler
- `engine/` — pure-Lua simulation modules (`state`, `commands`, `battle`, `tactics`, `ai_tactics`, `ai`, `ai_policy`, `diplomacy`, `foreign_policy`, `imperial`, `ideas`, `events`, `save`, `personality`, `dialogue`, `dialogue_hooks`, `novel_events`, `assign`, `assignments`, `intrigue`, `policies`, `policy`, `economy`, `emergent`, `lifecycle`, `encounters`, `event_queue`)
- `data/` — factions, 36 cities, **678** generals (`527M` / `151F` court/family officers), 6 scenarios, 129 curated traits & voices, goods, policies, dialogues, novel/encounter/emergent/domestic pools
- `assets/tiles/world_tiles.png` — world map pixel tileset
- `assets/portraits/` — 678 128×128 PNG portraits (64-color `P` mode; 527M / 151F court/family officers; 32 from `portraits_src` 256→128 LANCZOS, 646 procedural)
- `data/families.lua` + `engine/family.lua` — CK-style family/bloodline layer, claim/legitimacy (`명분`), succession 2.0, usurpation civil-war loop, manual pacification (`pacify_civil_war`), `clan_summary`
- `engine/marriage.lua` — Marriage proposals, incest guards, dowry, cross-faction marriage alliances, relation drift (`+1/6 ticks`), alliance expiry, bereavement cleanup & divorce
- `engine/ambition.lua` — Personal ambition goals, favor/gold rewards (`[F]` on officer card) & kinship-aware betrayal risk
- `engine/war.lua` — War exhaustion, warscore, peace negotiation, marriage-alliance break penalty (`-15` legitimacy, `+1.5` WE) & civil-war `claim_war` CB (`+5` opening score)
- `data/event_chains.lua` + `engine/event_chains.lua` — 12 multi-step branching CK narrative event chains with completion counter (`N/12`), `[완료]` badges & sliding scroll window
- Interactive 4-tab Dynasty Modal (`T`/`t` key) with full mouse parity, sliding scroll windows + `first-last/total` range indicators on all 4 tabs, alerts (`내전!`/`서사!`/`배반N`), `diplo_screen` (`혼인동맹`/`명분`), `war_screen` (`[내전!]`/`[혼인동맹]`), `장수일람` sliding scroll window & live portrait/trait preview, and Game Over CK legacy line
- `assets/scenes/` — 130 256×144 64-color scene art PNGs
- `tests/` — **210** headless unit, UI, strict mock, invariants, bounds-audit, and endurance test suites (`210/210` modern suites passed, `0` failed)

## Test
```bash
luajit tests/run_g6.lua
luajit tests/run_strict.lua
luajit tests/run_p20_invariants.lua
luajit tests/run_p33_full_regression.lua
luajit tests/run_p35_soak_all.lua
luajit tests/run_p40_stress_soak.lua
```
