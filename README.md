# ROTTK-1 — pyro 삼국지 전략 시뮬레이션 플러그인

pyro 에디터의 **lazy 플러그인**으로 동작하는 삼국지 시대 전략 시뮬레이션. 삼국지 2·3 을 1차 벤치마크로 시작해, 이후 마일스톤에서 독자적으로 발전한다.

## 설치
```
# pyro 의 plugins 디렉토리에 이 repo 를 둔다 (관례: plugins/<id>/)
git clone git@github.com:movablecode/pyro-rottk1.git
```
pyro 에서 명령 팔레트 → `ROTTK-1: Play` (`rottk1:play`).

## 조작
| 키 | 동작 |
|---|---|
| ← → | 도시 선택 |
| D | 개발 (금 100, 정치력 비례) |
| C | 상업 투자 (금 120) |
| A | 농업 장려 (금 100) |
| R | 징병 500명 (금·식량 소모) |
| Space | 턴 종료 (월 정산 + AI 행동) |
| H | 도움말 |
| Q / Esc | 종료 |

## 구성
- **Popup TUI** 80 x 26, 독립 OS 창(`window: true`). 64색 팔레트.
- 지도: `pyro.tui.px.*` (도시 점 + 세력 색), 텍스트/수치: cell API.
- 초상화: 64x64 PNG, 64색 양자화 (`assets/portraits/`).

## 구조
```
pyro-plugin.moon        매니페스트 (rottk1:play, vm main, permissions {})
init.lua                UI 셸 (팝업 열기, on_key, 렌더)
engine/                 순수 Lua 엔진 (pyro 비의존)
  init.lua  state.lua  commands.lua  turn.lua  battle.lua  ai.lua  rng.lua
data/                   cities.lua  generals.lua  factions.lua  palette.lua
assets/portraits/       528장 (64x64, 64색)
assets/portraits_src/   AI 생성 원본 (있으면 우선 사용)
tools/gen_portraits.py  초상화 생성기
tests/run.lua           헤드리스 테스트
docs/design.md          설계·규칙표
```

## 테스트
```
luajit tests/run.lua     # 24 checks: engine + UI shell (mocked pyro)
python3 tools/gen_portraits.py   # 초상화 재생성
```

## 규칙 요약
- 도시 36, 인물 528, 세력 7. 190년 1월 시작, 월 단위 턴.
- 내정 4종(개발/상업/농업/징병), 도시당 월 1회.
- 전투는 수치 판정 + 약간의 운(시드 주입 난수).
- 승리: 천하 통일(생존 세력 1), 패배: 도시 0.

자세한 규칙표는 [docs/design.md](docs/design.md).

## 라이선스
LICENSE 참조.
