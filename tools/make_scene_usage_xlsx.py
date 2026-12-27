import json
from collections import Counter
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment
from openpyxl.utils import get_column_letter

d = json.load(open('/tmp/scene_meta.json'))
wb = Workbook()
ws = wb.active
ws.title = "삽화 목록"
hdr = ["파일명(scene_key)", "제목", "해설", "총 매핑수", "소설이벤트", "조우(pair)", "내정/기질(domestic)", "돌발(emergent)", "게임 내 발동 순간 (대표)"]
ws.append(hdr)
bold = Font(bold=True); fill = PatternFill("solid", fgColor="DDEBF7")
for c in ws[1]:
    c.font = bold; c.fill = fill

def novel_plain(p):
    title, mn, mx, gens, sp, ls, ctx, btype = (p + ['']*8)[:8]
    if btype in ('battle', 'battle_win'):
        win_txt = " (화자 측 승리 시에만)" if btype == 'battle_win' else ""
        return (f"[전투 일화] 턴을 끝낼 때(연도 {mn}~{mx} 사이) 지정 장수 {gens}이(가) 모두 재직 중이고, "
                f"최근 6턴 이내 상대 세력이 있는 실제 전투 기록에서 서로 다른 세력이면 최소 1명 참전·같은 세력이면 같은 편 공동 참전{win_txt}한 경우에만, "
                f"그 턴 종료 시 대화 모달이 자동으로 한 번 뜬다 — '{title}' (화자 {sp} → 청자 {ls or '-'}). 한 번 본 이벤트는 다시 안 뜬다.")
    return (f"턴을 끝낼 때(연도 {mn}~{mx} 사이) 지정 장수 {gens}이(가) 모두 어느 세력에든 재직 중이면, "
            f"그 턴 종료 시 대화 모달이 자동으로 한 번 뜬다 — '{title}' (화자 {sp} → 청자 {ls or '-'}). 한 번 본 이벤트는 다시 안 뜬다.")

def cond_summary(u):
    k = u['kind']
    if k == 'novel':
        return novel_plain((u['detail'].split('\t') + ['']*8)[:8])
    if k == 'pair':
        a, _, b = u['src'].partition('|')
        return f"장수 {a}와 {b}가 서로 대화하는 조우 대화가 열릴 때 이 삽화가 뜬다 (두 이름 쌍 {u['src']} 매칭)."
    if k == 'domestic':
        return f"내정 지시/대화에서 task/기질 축이 '{u['src']}'인 경우 (내정 과업·성격 축 매칭)."
    if k == 'emergent':
        return f"돌발 이벤트에서 action_kind/기질 축/장수명 키가 '{u['src']}'인 경우."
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

for i, w in enumerate([30, 24, 60, 10, 10, 10, 16, 12, 110], 1):
    ws.column_dimensions[get_column_letter(i)].width = w
ws.freeze_panes = "A2"; ws.auto_filter.ref = ws.dimensions

ws2 = wb.create_sheet("발동 매핑")
h2 = ["파일명(scene_key)", "제목", "종류", "소스 키/이벤트ID", "이벤트 제목", "시작연도", "종료연도", "필요 장수", "화자", "청자", "context", "게임 내 발동 순간 (평문)", "판정 규칙"]
ws2.append(h2)
for c in ws2[1]:
    c.font = bold; c.fill = fill
KIND_KO = {'novel': '소설 이벤트', 'pair': '조우 대화(pair_key)', 'domestic': '내정 과업/기질(domestic)', 'emergent': '돌발 행동/기질(emergent)'}
RULE = {
 'novel': "engine/turn.lua 턴 종료 → engine/novel_events.lua check(): 미발동 이벤트를 파일 순서로 검사, ①연도 min≤현재연도≤max ②scenario 일치 ③required_generals 전원이 현재 세력 소속(faction_id≠nil)으로 존재. 전투 일화(battle_type=true)는 추가로 ④최근 6턴 내 battle_history에 참가 장수 일치(상대 세력 존재) ⑤2명 이상이면 서로 다른 세력 소속. 조건 맞는 첫 1개만 발동(1턴 최대 1개), seen_novel_events 기록 후 1회성. '화자/청자'는 대화창 좌우 초상화일 뿐 발동 조건 아님.",
 'pair': "data/scene_art.lua PAIR_SCENES: 대화 양측 배우 이름 쌍(A|B)으로 lookup.",
 'domestic': "DOMESTIC_SCENES: 대화 opts의 task / axis / task:axis 조합으로 lookup.",
 'emergent': "EMERGENT_SCENES: 돌발 action_kind / axis / 유명 장수 이름 키로 lookup.",
}
for x in d:
    for u in x['uses']:
        k = u['kind']
        if k == 'novel':
            p = (u['detail'].split('\t') + ['']*8)[:8]
            title, mn, mx, gens, sp, ls, ctx, btype = p
            ws2.append([x['key'], x['title'], KIND_KO[k], u['src'], title, int(mn) if mn else None, int(mx) if mx else None, gens, sp, ls, ctx, novel_plain(p), RULE[k]])
        elif k == 'pair':
            a, _, b = u['src'].partition('|')
            ws2.append([x['key'], x['title'], KIND_KO[k], u['src'], f"{a} ↔ {b}", None, None, f"{a}/{b}", a, b, "", cond_summary(u), RULE[k]])
        else:
            ws2.append([x['key'], x['title'], KIND_KO[k], u['src'], "", None, None, "", "", "", "", cond_summary(u), RULE[k]])
for i, w in enumerate([30, 24, 22, 28, 40, 9, 9, 24, 12, 12, 10, 110, 90], 1):
    ws2.column_dimensions[get_column_letter(i)].width = w
ws2.freeze_panes = "A2"; ws2.auto_filter.ref = ws2.dimensions

ws3 = wb.create_sheet("범례")
rows = [
 ["항목", "설명"],
 ["scene_key", "assets/scenes/<scene_key>.png 파일명. 원본 고해상도 assets/scenes_src/<scene_key>.png"],
 ["게임 내 발동 순간이란?", "플레이어가 실제로 그 삽화를 보게 되는 순간. 삽화는 별도 '그림 보기' 메뉴가 아니라, 이벤트/대화 모달이 열릴 때 그 모달 안에 자동으로 표시된다."],
 ["소설 이벤트(novel)", "턴을 끝낼 때(턴 종료 처리) 엔진이 미발동 소설 이벤트를 파일 순서로 검사한다. 조건 = ①현재 연도가 min_year~max_year 안 ②scenario 일치(있다면) ③required_generals의 모든 인물이 현재 어느 세력에든 장수로 재직 중(faction_id 있음). 전투 일화(battle_type=true)는 추가로 ④최근 6턴 이내 st.battle_history에 required_generals 중 최소 1명이 현재 소속 세력 편으로 실제 전투에 참가한 기록이 있고 ⑤2명 이상이면 현재 서로 다른 세력 소속이어야 한다. 맞는 첫 1개만 그 턴에 발동 → 대화 모달이 뜨고 삽화 표시. 발동 후 1회성(다시 안 뜸)."],
 ["조우(pair)", "두 장수가 대화를 나누는 조우 대화가 열릴 때, 두 이름 쌍('A|B')이 PAIR_SCENES에 있으면 그 삽화가 뜬다."],
 ["내정/기질(domestic)", "내정 지시/대화의 task(agri/commerce/develop/fortify/order/recruit) 또는 기질 축(cold/daring/dominance/principle/social/suspicion) 조합(task:axis 우선)으로 매칭."],
 ["돌발(emergent)", "돌발 이벤트의 action_kind(ambition_move 등) 또는 기질 축, 유명 장수 이름 키로 매칭."],
 ["우선순위", "lookup(event_id, pair_key, opts): SCENES[event_id] → PAIR_SCENES[pair_key] → SCENES[pair_key] → DOMESTIC_SCENES[event_id] → EMERGENT_SCENES[event_id] → opts(kind/task/axis/action_kind)."],
 ["통계", f"삽화 {len(d)}장, 총 매핑 {sum(len(x['uses']) for x in d)}건 (소설 204 / 조우 100 / 내정 36 / 돌발 30). 매핑 0건: {sum(1 for x in d if not x['uses'])}장"],
]
for r in rows: ws3.append(r)
ws3.column_dimensions['A'].width = 24; ws3.column_dimensions['B'].width = 140
ws3['A1'].font = bold; ws3['B1'].font = bold
for row in ws3.iter_rows(min_row=2, max_row=ws3.max_row):
    row[1].alignment = Alignment(wrap_text=True, vertical='top')
wb.save('/tmp/rottk1_scene_usage.xlsx')
print("ok")
