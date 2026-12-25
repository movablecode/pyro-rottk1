# ROTTK-1 (`pyro-rottk1`)

Three Kingdoms retro grand strategy game plugin for **pyro**, built on the **`pyro.game` 2D framebuffer renderer** (`640×480` logical resolution, independent OS window, pixel tilemap, 64×64 portraits, bitmap dot-matrix Korean/ASCII font).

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
- **Two-Officer Encounters & Novel Events**: **1,348** curated same-city encounter pairs (`sworn_reunion`, `rival_debate`, `impeach`, `banquet`, `spar`, `power_clash`), **1,134** Romance novel events (`data/novel_events.lua`), and **1,356** character dialogues (`data/dialogues.lua`).
- **Character Dialogues & Hooks**: Contextual reaction hooks wired into live battle, diplomacy, and domestic assignments.
- **Officer Lifecycle**: Historical birth/death ages, annual aging, retirement/farewell narratives, and automatic ruler succession.
- **CK Intrigue**: Officer relation network (`sworn`/`friend`/`rival`/`grudge`), plot/rebellion evaluation with cooldown, and narrative logging (`source="intrigue"`).
- **Imperial & Legitimacy System**: Claim Emperor (`C` in policy view), legitimacy (`0..100`), authority checks, diplomatic backlash, alliance crises, rebel risk & diplomacy modifiers, and historical events (`engine/imperial.lua`).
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
| Start Menu | `↑`/`↓` · `Enter` | Choose `NEW GAME` / `LOAD GAME` |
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
| Map | `Space` / `n` | End turn |
| Map | `Enter` / `i` | City detail & officer portraits |
| Map | `?` / `g` / `H` / `h` | Help modal |
| Map | `Esc` / `q` | Close window |
| Relations / Bio | `←`/`→`/`↑`/`↓`/`Tab` · `R`/`B` · `Esc` | Select officer · Switch view · Back to map |
| Policy | `Tab` · `↑`/`↓` · `Enter` · `C` · `Esc`/`P` | Switch `정책`/`아이디어` · Select · Enact/Unlock · Claim Emperor · Back |
| Log Viewer | `Tab`/`←`/`→` · `↑`/`↓` · `Esc`/`L` | Filter (`전체`/`조우`/`기질`/`기록`, shows `전투`/`점령`/`아군`) · Scroll · Back |
| Attack Select | `←`/`→`/`Tab` · `Enter` · `a`/`A` · `Esc` | Cycle target · Tactical Battle · Auto-resolve · Cancel |
| Battle | `1..5`/`Tab` · Arrows/`hjkl` · `Enter` · `Space` · `Esc`/`f` | Select unit · Move · Attack · Turn (AI def) · Retreat |

## Structure
- `pyro-plugin.moon` — plugin manifest (`rottk-1`, command `rottk1:play`, `standalone: true`)
- `init.lua` — thin `pyro.game` plugin glue (`640×480`, `30 fps`, lazy init)
- `src/render.lua` — 2D pixel renderer (tilemap, sprites, blend/alpha, portraits w/ missing warning, bitmap font, `relations`/`bio`/`policy`/`log` screens)
- `src/input.lua` — state machine & keyboard/mouse/frame input handler
- `engine/` — pure-Lua simulation modules (`state`, `commands`, `battle`, `tactics`, `ai_tactics`, `ai`, `ai_policy`, `diplomacy`, `foreign_policy`, `imperial`, `ideas`, `events`, `save`, `personality`, `dialogue`, `dialogue_hooks`, `novel_events`, `assign`, `assignments`, `intrigue`, `policies`, `policy`, `economy`, `emergent`, `lifecycle`, `encounters`, `event_queue`)
- `data/` — factions, 36 cities, 528 generals, 6 scenarios, 129 curated traits & voices, goods, policies, dialogues, novel/encounter/emergent/domestic pools
- `assets/tiles/world_tiles.png` — world map pixel tileset
- `assets/portraits/` — 528 64×64 PNG portraits
- `tests/` — **102** headless unit, UI, strict mock, invariants, and soak test suites (`102/102` passed, `0` failed; `20,329` narrative strings)

## Test
```bash
luajit tests/run_g6.lua
luajit tests/run_strict.lua
luajit tests/run_p20_invariants.lua
luajit tests/run_p33_full_regression.lua
luajit tests/run_p35_soak_all.lua
luajit tests/run_p40_stress_soak.lua
```
