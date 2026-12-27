import json
from collections import Counter, defaultdict
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment
from openpyxl.utils import get_column_letter

d = json.load(open('/tmp/scene_meta.json'))

wb = Workbook()
ws = wb.active
ws.title = "삽화 목록"

hdr = ["파일명(scene_key)", "제목", "해설", "총 매핑수", "소설이벤트", "조우(pair)", "내정/기질(domestic)", "돌발(emergent)", "대표 발동 조건"]
ws.append(hdr)
bold = Font(bold=True)
fill = PatternFill("solid", fgColor="DDEBF7")
for c in ws[1]:
    c.font = bold; c.fill = fill

def cond_summary(u):
    k = u['kind']
    if k == 'novel':
        p = u['detail'].split('\t')
        title, mn, mx, gens, sp, ls, ctx = (p + ['']*7)[:7]
        s = f"연도 {mn}-{mx}"
        if gens: s += f", 장수 {gens}"
        if sp: s += f", 화자 {sp}"
        if ls: s += f"→{ls}"
        return s
    if k == 'pair':
        return f"조우 대화 쌍 {u['src']}"
    if k == 'domestic':
        return f"내정/기질 키 {u['src']}"
    if k == 'emergent':
        return f"돌발 action/axis {u['src']}"
    return ""

for x in d:
    c = Counter(u['kind'] for u in x['uses'])
    rep = ""
    if x['uses']:
        rep = cond_summary(x['uses'][0])
        for u in x['uses'][1:]:
            if u['kind'] == 'novel':
                rep = cond_summary(u); break
    ws.append([x['key'], x['title'], x['blurb'], len(x['uses']), c['novel'], c['pair'], c['domestic'], c['emergent'], rep])

widths = [30, 24, 60, 10, 10, 10, 16, 12, 50]
for i, w in enumerate(widths, 1):
    ws.column_dimensions[get_column_letter(i)].width = w
ws.freeze_panes = "A2"
ws.auto_filter.ref = ws.dimensions

# Sheet 2: full mappings
ws2 = wb.create_sheet("발동 매핑")
h2 = ["파일명(scene_key)", "제목", "종류", "소스 키/이벤트ID", "이벤트 제목", "시작연도", "종료연도", "필요 장수", "화자", "청자", "context", "발동 조건 설명"]
ws2.append(h2)
for c in ws2[1]:
    c.font = bold; c.fill = fill

KIND_KO = {'novel': '소설 이벤트', 'pair': '조우 대화(pair_key)', 'domestic': '내정 과업/기질(domestic)', 'emergent': '돌발 행동/기질(emergent)'}
DESC = {
 'novel': "턴 종료 시 엔진(engine/novel_events.lua check)이 1턴 1개까지 발동. 미발동 이벤트 중 연도 범위 안 + scenario 일치 + required_generals 전원이 현재 세력 장수로 존재하면 대화 모달로 표시(발동 후 seen_novel_events 기록, 1회성).",
 'pair': "두 장수가 대화할 때(left/right actor 이름 쌍) data/scene_art.lua PAIR_SCENES 키로 매칭 → 조우 대화 모달에 삽화 표시.",
 'domestic': "내정 지시/대화의 task(agri/commerce/develop/fortify/order/recruit) 또는 기질 axis(cold/daring/dominance/principle/social/suspicion) 조합(task:axis 우선)으로 매칭.",
 'emergent': "돌발 이벤트의 action_kind(ambition_move 등) 또는 기질 axis(또는 유명 장수 이름 키)로 매칭.",
}
for x in d:
    for u in x['uses']:
        k = u['kind']
        if k == 'novel':
            p = (u['detail'].split('\t') + ['']*7)[:7]
            title, mn, mx, gens, sp, ls, ctx = p
            ws2.append([x['key'], x['title'], KIND_KO[k], u['src'], title, int(mn) if mn else None, int(mx) if mx else None, gens, sp, ls, ctx, DESC[k]])
        elif k == 'pair':
            a, _, b = u['src'].partition('|')
            ws2.append([x['key'], x['title'], KIND_KO[k], u['src'], f"{a} ↔ {b}", None, None, f"{a}/{b}", a, b, "", DESC[k]])
        else:
            ws2.append([x['key'], x['title'], KIND_KO[k], u['src'], "", None, None, "", "", "", "", DESC[k]])

w2 = [30, 24, 22, 28, 40, 9, 9, 24, 12, 12, 10, 80]
for i, w in enumerate(w2, 1):
    ws2.column_dimensions[get_column_letter(i)].width = w
ws2.freeze_panes = "A2"
ws2.auto_filter.ref = ws2.dimensions

# Sheet 3: legend
ws3 = wb.create_sheet("범례")
rows = [
 ["항목", "설명"],
 ["scene_key", "assets/scenes/<scene_key>.png 파일명. 원본 고해상도는 assets/scenes_src/<scene_key>.png"],
 ["소설 이벤트(novel)", "data/novel_events.lua의 이벤트. data/scene_art.lua M.SCENES 매핑. 발동: 턴 종료 후 engine/novel_events.lua check() — 1) 아직 안 본 이벤트, 2) min_year ≤ 현재연도 ≤ max_year, 3) scenario(있다면) 일치, 4) required_generals의 모든 인물이 현재 세력 장수(faction_id 존재)로 재직 중. 조건을 만족하는 첫 이벤트 1개만 발동, 발동 후 1회성(seen_novel_events)."],
 ["조우(pair)", "두 장수의 이름 쌍('A|B')으로 매칭되는 조우 대화. PAIR_SCENES 테이블. 대화 화면의 양측 배우 이름으로 lookup."],
 ["내정/기질(domestic)", "DOMESTIC_SCENES: 내정 과업 키(task), 기질 축(axis), 또는 task:axis 조합. 대화 이벤트 옵션(opts.kind/task/axis)으로 lookup."],
 ["돌발(emergent)", "EMERGENT_SCENES: 돌발 행동(action_kind), 기질 축(axis), 유명 장수 이름 키."],
 ["우선순위", "lookup(event_id, pair_key, opts) 순서: SCENES[event_id] → PAIR_SCENES[pair_key] → SCENES[pair_key] → DOMESTIC_SCENES[event_id] → EMERGENT_SCENES[event_id] → opts(kind/task/axis/action_kind) 조합."],
 ["통계", f"삽화 {len(d)}장, 총 매핑 {sum(len(x['uses']) for x in d)}건 (소설 204 / 조우 100 / 내정 36 / 돌발 30). 매핑 0건인 삽화: {sum(1 for x in d if not x['uses'])}장"],
]
for r in rows:
    ws3.append(r)
ws3.column_dimensions['A'].width = 24
ws3.column_dimensions['B'].width = 130
ws3['A1'].font = bold; ws3['B1'].font = bold
for row in ws3.iter_rows(min_row=2, max_row=ws3.max_row):
    row[1].alignment = Alignment(wrap_text=True, vertical='top')

wb.save('/tmp/rottk1_scene_usage.xlsx')
print("saved", len(d), sum(len(x['uses']) for x in d))
