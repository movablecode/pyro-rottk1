# ROTTK-1 (`pyro-rottk1`)

Three Kingdoms retro grand strategy game plugin for **pyro**, rewritten on the **`pyro.game` 2D framebuffer renderer** (G6, `640×480` logical resolution, independent OS window, pixel tilemap, 64×64 portraits, bitmap dot-matrix Korean/ASCII font).

> Zero `pyro.tui` dependencies. All pure-Lua game logic lives in `engine/`.

## Requirements
- **pyro** with `pyro.game` G1–G5 (`7b1d1c9` or later)
- Plugins dir: `plugins/local/rottk-1/` (or install via plugin catalog)

## Run
- Command Palette: `ROTTK-1: Play` (`rottk1:play`)
- Or menu: `Tools -> Plugins -> ROTTK-1: Play`

## Controls
| Screen | Key / Input | Action |
|---|---|---|
| Global (engine) | `Ctrl+0` | Reset window to exact 1:1 (`640×480`) |
| Global (engine) | `Ctrl+K` | Toggle game-key mode (`[KEY]` HUD badge) |
| Start Menu | `↑`/`↓` · `Enter` | Choose `NEW GAME` / `LOAD GAME` |
| Scenario Select | `↑`/`↓` · `Enter` · `Esc` | Pick 1 of 6 scenarios (184/190/200/208/220/234) |
| Load Menu | `↑`/`↓` · `Enter` · `Esc` | Load slot 1–3 or autosave (`"세이브 없음"` when empty) |
| Start (Faction) | `↑`/`↓` or `w`/`s`/`k`/`j` | Select faction |
| Start (Faction) | `d` | Cycle difficulty (`easy`/`normal`/`hard`) |
| Start (Faction) | `Enter` / `Space` | Start game |
| Map | `s` | Manual save (slot 1; autosave every 5 turns) |
| Map | `←`/`→`/`Tab`/`h`/`l` or Mouse click | Select city |
| Map | `1`/`d`, `2`/`c`, `3`/`a`, `4`/`r`, `5`/`f` | Develop / Commerce / Agri / Recruit / Fortify |
| Map | `6`/`x` | Attack target selection |
| Map | `Space` / `n` | End turn |
| Map | `Enter` / `i` | City detail & officer portraits |
| Map | `?` / `g` | Help modal |
| Map | `Esc` / `q` | Close window |
| Attack Select | `←`/`→`/`Tab` · `Enter` · `Esc` | Cycle target · Attack · Cancel |
| Battle | `Tab` · Arrows · `Enter` · `Space` · `Esc`/`f` | Unit · Move · Attack · Turn · Retreat |

## Structure
- `pyro-plugin.moon` — plugin manifest (`rottk-1`, command `rottk1:play`, `standalone: true`)
- `init.lua` — thin `pyro.game` plugin glue (`640×480`, `30 fps`, lazy init)
- `src/render.lua` — 2D pixel renderer (tilemap, sprites, blend/alpha, portraits w/ missing warning, bitmap font)
- `src/input.lua` — state machine & keyboard/mouse/frame input handler
- `engine/` — 19 pure-Lua simulation modules (state, commands, battle, tactics, AI, diplomacy, events, save, etc.)
- `data/` — factions, 36 cities, 528 generals, 64-color palette
- `assets/tiles/world_tiles.png` — 64×16 (4× 16×16) world map pixel tileset
- `assets/portraits/` — 528 64×64 PNG portraits
- `tests/run_g6.lua` — headless G6 verification (`luajit tests/run_g6.lua`)

## Test
```bash
luajit tests/run_g6.lua
```
