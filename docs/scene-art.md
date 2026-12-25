# 장면 일러스트 파이프라인 (`docs/scene-art.md`)

ROTTK-1의 연의 이벤트·조우 대화 모달은 장면 키(`scene_key`)에 대응하는 픽셀 아트 일러스트(`256x144`, 64색 인덱스 PNG)가 존재하면 중앙에 일러스트를 렌더링하고, 없으면 기존의 **2인 초상화 대화 레이아웃으로 조용히 폴백(fallback)**합니다.

## 1. 전체 파이프라인 흐름

```text
AI 원본 생성 (16:9 / 임의 해상도)
  └─> /tmp/mgr/rottk1_grand/scenes_raw/<key>.png
        └─> tools/gen_scenes.py (중앙 커버 크롭 → LANCZOS 256x144 → SHARPEN → 64색 양자화, dither=NONE)
              └─> assets/scenes/<key>.png
                    └─> data/scene_art.lua (event_id / pair_key → <key> 매핑)
                          └─> src/render.lua (지연 로딩·캐시, 미존재 시 2인 초상화 폴백)
```

### 단계별 상세
1. **프롬프트 목록**: `/tmp/mgr/rottk1_grand/scene_prompts.txt`에 `<key>|<prompt>` 형식으로 총 **130개** 장면 키가 정의되어 있습니다(기존 100 + S78 Batch 2 30종).
2. **원본 보관**: 생성된 AI 원본 이미지는 `/tmp/mgr/rottk1_grand/scenes_raw/<key>.png`에 저장합니다(레포 외부 임시 경로).
3. **픽셀 아트 변환 (`tools/gen_scenes.py`)**:
   - `ImageOps.fit(..., (256, 144), LANCZOS, centering=(0.5, 0.5))`로 16:9 중앙 커버 크롭 및 축소.
   - `ImageFilter.SHARPEN` 1회 적용으로 고밀도 픽셀 아트 경계선 강화.
   - `MEDIANCUT` 64색 인덱스 팔레트 양자화(`dither=NONE`) 후 `assets/scenes/<key>.png`로 최적화 저장.
   - 누락된 원본은 오류 없이 건너뛰며(`SKIP`), 마지막에 `SUMMARY: ok=N skip=M err=K total=T`를 출력합니다.
4. **이벤트 매핑 (`data/scene_art.lua`)**:
   - `M.SCENES` 테이블이 `data/novel_events.lua`의 이벤트 ID(또는 선택적 조우 `pair_key`)를 `<key>` 문자열에 연결합니다.
   - `M.lookup(event_id, pair_key)`가 `event_id` 우선, 없으면 `pair_key` 순으로 조회합니다.
5. **지연 로딩 및 폴백 (`src/render.lua`)**:
   - `M:load_scene_art(scene_key)`는 첫 표시 시점에 `assets/scenes/<key>.png`를 `g.load_sprite`로 지연 로딩하여 `self.scenes[scene_key]`에 캐시합니다(실패 결과도 캐시해 매 프레임 디스크 재시도를 막음).
   - 대화 모달 렌더링 시 `dlg.scene_key`가 없으면 `sa.lookup(dlg.id or dlg.event_id, dlg.pair_key)`로 키를 찾습니다.
   - 스프라이트 핸들이 정상이면 `256x144`를 모달 중앙 상단(`sy = y + 40`)에 테두리와 함께 출력하고, 파일이 없거나 로딩에 실패하면 **오류 없이 2인 초상화 레이아웃으로 폴백**합니다.

## 2. 새 장면 추가 방법

1. `/tmp/mgr/rottk1_grand/scene_prompts.txt`에 `<key>|<영문 프롬프트>` 한 줄을 추가합니다.
2. 원본 PNG를 `/tmp/mgr/rottk1_grand/scenes_raw/<key>.png`에 저장합니다.
3. 변환 스크립트를 실행해 에셋을 생성합니다:
   ```bash
   python3 tools/gen_scenes.py <key>
   # 또는 scenes_raw 전체 변환
   python3 tools/gen_scenes.py
   ```
4. `data/scene_art.lua`의 `M.SCENES`에 대상 이벤트 ID(또는 `pair_key`)와 `<key>` 매핑을 추가합니다:
   ```lua
   ["nov_example_event"] = "<key>",
   ```
5. 커버리지 감사 스크립트로 누락·미매핑 여부를 확인합니다:
   ```bash
   python3 tools/audit_scenes.py
   ```

## 3. 현재 커버리지 현황 (`python3 tools/audit_scenes.py` 실측, S78 완료)

| 항목 | 수치 |
|---|---:|
| 프롬프트 키 전체 (`scene_prompts.txt`) | **130** |
| 원본 PNG 보유 (`scenes_raw/*.png`) | **130** (프롬프트 내 130) |
| 변환 에셋 PNG 보유 (`assets/scenes/*.png`) | **130** (프롬프트 내 130) |
| 매핑된 장면 키 (`data/scene_art.lua`) | **130** (총 **370건**: `novel=204`, `pair=100`, `dom=36`, `emg=30`) |
| 한국어 제목 / 짧은 해설 (`M.TITLES` / `M.BLURBS`) | **130** / **130** |
| 미매핑 에셋 (`Assets NOT mapped`) | **0** |
| 에셋 미보유 매핑 키 (`Mapped keys NO asset`) | **0** |
| 원본 PNG 미생성 프롬프트 | **0** |
| 에셋 PNG 미생성 프롬프트 | **0** |
| 품질 감사 (`tools/audit_scene_quality.py`) | **130 / 130 통과** (플래그 `0`, 총 `3,444,709 B`, 평균 `26,498 B`) |

> `130 / 130` 전 에셋이 `data/scene_art.lua`에 매핑·제목·해설까지 완비되어 있으며, 미매핑 또는 누락된 이벤트는 런타임에 2인 초상화 레이아웃으로 자동 폴백됩니다.
