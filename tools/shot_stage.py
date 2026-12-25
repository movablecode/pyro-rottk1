#!/usr/bin/env python3
"""Render a 640x480 ROTTK-1 event-stage PNG matching src/render.lua:render_event_stage.

Layout (logical 640x480):
  - Top title bar (0, 0, 640, 30) with optional [역사 이벤트] badge, title, year
  - Centered 2x scene illustration (256x144 -> 512x288 at x=64, y=40, nearest-neighbour)
  - Bottom speaker/dialogue panel (24, 340, 592, 114) with speaker name, line index,
    wrapped Korean dialogue, and optional [1]/[2] choices on the final line
  - Bottom keyboard hints bar at (24, 462)

Usage:
  python3 tools/shot_stage.py <event_id> [-o out.png] [--line-idx 1|last] [--scale 1|2|3]
  python3 tools/shot_stage.py --event-id <event_id> [--scene <key>]
  python3 tools/shot_stage.py --list [--limit 20]
"""

from __future__ import annotations

import argparse
import os
import subprocess
import sys
from pathlib import Path
from typing import Any

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
W, H = 640, 480

# Colors matching src/render.lua
COL_BG = "#05070b"
COL_FRAME_BG = "#0d1117"
COL_PANEL = "#161b22"
COL_PANEL_ALT = "#1c2333"
COL_BORDER = "#30363d"
COL_GOLD = "#e5c07b"
COL_PLAYER = "#ffd400"
COL_TEXT = "#f0f6fc"
COL_MUTED = "#8b949e"
COL_BADGE_BG = "#3d2f12"
COL_CHOICE_BG = "#2a3548"

FONT_CANDIDATES = [
    "/usr/share/fonts/opentype/noto/NotoSansCJK-Medium.ttc",
    "/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc",
    "/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc",
    "/usr/share/fonts/truetype/nanum/NanumGothic.ttf",
    "/usr/share/fonts/truetype/unfonts-core/UnDotum.ttf",
]


def load_font(size: int, bold: bool = False) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    candidates = list(FONT_CANDIDATES)
    if bold:
        candidates = [
            "/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc",
            *candidates,
        ]
    for path in candidates:
        if os.path.isfile(path):
            try:
                # For NotoSansCJK TTC, index 1 is usually KR (0=JP, 1=KR, 2=SC, 3=TC)
                idx = 1 if path.endswith(".ttc") else 0
                return ImageFont.truetype(path, size=size, index=idx)
            except Exception:
                try:
                    return ImageFont.truetype(path, size=size)
                except Exception:
                    continue
    return ImageFont.load_default()


def run_lua(code: str) -> str:
    env = os.environ.copy()
    res = subprocess.run(
        ["luajit", "-e", code],
        cwd=str(ROOT),
        capture_output=True,
        text=True,
        env=env,
        check=False,
    )
    if res.returncode != 0:
        raise RuntimeError(f"luajit lookup failed: {res.stderr.strip()}")
    return res.stdout


def lookup_event(event_id: str) -> dict[str, Any]:
    lua = r'''
package.path = "./?/init.lua;./?.lua;" .. package.path
local target = os.getenv("ROTTK_EVENT_ID") or (arg and arg[1]) or ""
local function esc(s)
  s = tostring(s or "")
  s = s:gsub("\\", "\\\\"):gsub("\t", " "):gsub("\r", ""):gsub("\n", "\\n")
  return s
end
local function emit(kind, ev, scene_key)
  print("KIND\t" .. esc(kind))
  print("ID\t" .. esc(ev.id or target))
  print("TITLE\t" .. esc(ev.title or ""))
  print("YEAR\t" .. esc(ev.year or ev.min_year or ""))
  print("SCENE\t" .. esc(scene_key or ""))
  print("SPEAKER\t" .. esc(ev.speaker or ""))
  local lines = ev.lines or {}
  for i, l in ipairs(lines) do
    local sp = (type(l) == "table" and l.speaker) or ev.speaker or ""
    local tx = (type(l) == "table" and l.text) or tostring(l)
    print("LINE\t" .. esc(sp) .. "\t" .. esc(tx))
  end
  for i, c in ipairs(ev.choices or {}) do
    local lbl = (type(c) == "table" and (c.label or c.text or c.id)) or tostring(c)
    print("CHOICE\t" .. esc(lbl))
  end
end

local ok_sa, sa = pcall(require, "data.scene_art")
local sa_titles = (ok_sa and type(sa) == "table" and type(sa.TITLES) == "table") and sa.TITLES or {}
local function resolve_scene(ev)
  if ev.scene and ev.scene ~= "" then return ev.scene end
  if ev.scene_key and ev.scene_key ~= "" then return ev.scene_key end
  if ok_sa and type(sa.lookup) == "function" then
    local ok, k = pcall(sa.lookup, ev.id or target)
    if ok and type(k) == "string" and k ~= "" then return k end
  end
  if ok_sa and type(sa.SCENES) == "table" and ev.id and type(sa.SCENES[ev.id]) == "string" then
    return sa.SCENES[ev.id]
  end
  if ev.id and sa_titles[ev.id] then return ev.id end
  return ""
end

local ok_nov, nov = pcall(require, "data.novel_events")
if ok_nov and type(nov) == "table" then
  for _, ev in ipairs(nov) do
    if ev.id == target then
      emit("novel", ev, resolve_scene(ev))
      os.exit(0)
    end
  end
end

local ok_dlg, dlg = pcall(require, "data.dialogues")
if ok_dlg and type(dlg) == "table" then
  for _, ev in ipairs(dlg) do
    if ev.id == target then
      emit("dialogue", ev, resolve_scene(ev))
      os.exit(0)
    end
  end
end

if sa_titles[target] then
  emit("scene", {
    id = target,
    title = sa_titles[target],
    speaker = "기록",
    lines = { { speaker = "기록", text = sa_titles[target] } },
  }, target)
  os.exit(0)
end

io.stderr:write("event not found: " .. target .. "\n")
os.exit(2)
'''
    env = os.environ.copy()
    env["ROTTK_EVENT_ID"] = event_id
    res = subprocess.run(
        ["luajit", "-e", lua],
        cwd=str(ROOT),
        capture_output=True,
        text=True,
        env=env,
        check=False,
    )
    if res.returncode != 0:
        raise SystemExit(res.stderr.strip() or f"Event not found: {event_id}")

    data: dict[str, Any] = {
        "kind": "novel",
        "id": event_id,
        "title": "",
        "year": "",
        "scene": "",
        "speaker": "",
        "lines": [],
        "choices": [],
    }
    for row in res.stdout.splitlines():
        parts = row.split("\t")
        if not parts:
            continue
        tag = parts[0]
        if tag == "KIND" and len(parts) >= 2:
            data["kind"] = parts[1]
        elif tag == "ID" and len(parts) >= 2:
            data["id"] = parts[1]
        elif tag == "TITLE" and len(parts) >= 2:
            data["title"] = parts[1]
        elif tag == "YEAR" and len(parts) >= 2:
            data["year"] = parts[1]
        elif tag == "SCENE" and len(parts) >= 2:
            data["scene"] = parts[1]
        elif tag == "SPEAKER" and len(parts) >= 2:
            data["speaker"] = parts[1]
        elif tag == "LINE" and len(parts) >= 3:
            data["lines"].append((parts[1], parts[2].replace("\\n", "\n")))
        elif tag == "CHOICE" and len(parts) >= 2:
            data["choices"].append(parts[1])
    return data


def list_events(limit: int) -> None:
    lua = f'''
package.path = "./?/init.lua;./?.lua;" .. package.path
local ok_nov, nov = pcall(require, "data.novel_events")
local shown = 0
if ok_nov and type(nov) == "table" then
  for _, ev in ipairs(nov) do
    if shown >= {limit} then break end
    print(string.format("novel\\t%s\\t%s", ev.id or "", ev.title or ""))
    shown = shown + 1
  end
end
'''
    sys.stdout.write(run_lua(lua))


def pick_scene_png(scene_key: str, kind: str) -> Path | None:
    scenes_dir = ROOT / "assets" / "scenes"
    if scene_key:
        cand = scenes_dir / f"{scene_key}.png"
        if cand.is_file():
            return cand
    # Fallback to a representative existing scene illustration
    fallbacks = (
        ["sworn_brothers.png", "chibi_cliffs.png", "imperial_palace.png"]
        if kind == "novel"
        else ["cao_cao_counsel.png", "bamboo_scroll_scribe.png", "chengdu_academy_hall.png"]
    )
    for name in fallbacks:
        p = scenes_dir / name
        if p.is_file():
            return p
    pngs = sorted(scenes_dir.glob("*.png"))
    return pngs[0] if pngs else None


def wrap_text(draw: ImageDraw.ImageDraw, text: str, font: ImageFont.ImageFont, max_w: int, max_lines: int) -> list[str]:
    out: list[str] = []
    cur = ""
    for ch in text:
        if ch == "\n":
            out.append(cur)
            cur = ""
            if len(out) >= max_lines:
                return out[:max_lines]
            continue
        trial = cur + ch
        bbox = draw.textbbox((0, 0), trial, font=font)
        if bbox[2] - bbox[0] <= max_w or not cur:
            cur = trial
        else:
            out.append(cur)
            cur = ch.lstrip() if ch == " " else ch
            if len(out) >= max_lines:
                return out[:max_lines]
    if cur and len(out) < max_lines:
        out.append(cur)
    return out


def render_stage(ev: dict[str, Any], line_idx: int, scene_override: str | None = None) -> Image.Image:
    is_novel = ev["kind"] == "novel"
    accent = COL_PLAYER if is_novel else COL_GOLD
    inner_border = COL_GOLD if is_novel else COL_BORDER

    img = Image.new("RGBA", (W, H), COL_BG)
    draw = ImageDraw.Draw(img)

    f_badge = load_font(13, bold=True)
    f_title = load_font(14, bold=True)
    f_speaker = load_font(14, bold=True)
    f_body = load_font(14, bold=False)
    f_hint = load_font(12, bold=False)

    # Top title bar (0, 0, 640, 30)
    draw.rectangle([0, 0, W, 30], fill=COL_PANEL)
    draw.line([0, 30, W, 30], fill=accent, width=1)
    title_x = 18
    if is_novel:
        draw.rectangle([14, 5, 112, 25], fill=COL_BADGE_BG, outline=COL_PLAYER)
        draw.text((22, 6), "[역사 이벤트]", font=f_badge, fill=COL_PLAYER)
        title_x = 122
    title = (ev.get("title") or ev.get("id") or "이벤트")[:28]
    draw.text((title_x, 6), title, font=f_title, fill=accent)
    year = ev.get("year")
    if year:
        draw.text((W - 84, 7), f"{year}년", font=f_body, fill=COL_MUTED)

    # Centered 2x illustration (256x144 -> 512x288 at x=64, y=40)
    sw, sh = 512, 288
    sx, sy = (W - sw) // 2, 40
    draw.rectangle([sx - 2, sy - 2, sx + sw + 1, sy + sh + 1], fill=COL_FRAME_BG, outline=accent)
    draw.rectangle([sx - 1, sy - 1, sx + sw, sy + sh], outline=inner_border)

    scene_key = scene_override or ev.get("scene") or ""
    scene_path = pick_scene_png(scene_key, ev["kind"])
    if scene_path and scene_path.is_file():
        with Image.open(scene_path) as raw_scene:
            art = raw_scene.convert("RGBA")
            if art.size != (256, 144):
                art = art.resize((256, 144), Image.Resampling.NEAREST)
            art2x = art.resize((sw, sh), Image.Resampling.NEAREST)
            img.paste(art2x, (sx, sy))

    # Bottom speaker / dialogue panel (24, 340, 592, 114)
    bx, by, bw, bh = 24, 340, 592, 114
    draw.rectangle([bx, by, bx + bw, by + bh], fill=COL_PANEL_ALT, outline=accent)
    draw.rectangle([bx + 2, by + 2, bx + bw - 2, by + bh - 2], outline=inner_border)

    lines: list[tuple[str, str]] = ev.get("lines") or [(ev.get("speaker") or "화자", ev.get("title") or "")]
    idx = max(1, min(len(lines), line_idx))
    active_name, line_text = lines[idx - 1]
    draw.text((bx + 14, by + 6), (active_name or "화자")[:12], font=f_speaker, fill=COL_GOLD)
    if len(lines) > 1:
        draw.text((bx + bw - 56, by + 7), f"{idx}/{len(lines)}", font=f_body, fill=COL_MUTED)
    draw.line([bx + 10, by + 26, bx + bw - 10, by + 26], fill=COL_BORDER, width=1)

    choices: list[str] = ev.get("choices") or []
    has_choices = bool(choices) and idx >= len(lines)
    wrapped = wrap_text(draw, line_text, f_body, bw - 36, 2 if has_choices else 3)
    ty = by + 32
    for row in wrapped:
        draw.text((bx + 16, ty), row, font=f_body, fill=COL_TEXT)
        ty += 20

    if has_choices:
        cy = by + 68
        for i, label in enumerate(choices[:2], start=1):
            is_sel = i == 1
            if is_sel:
                draw.rectangle([bx + 14, cy, bx + bw - 14, cy + 19], fill=COL_CHOICE_BG, outline=accent)
            draw.text(
                (bx + 22, cy + 0),
                f"[{i}] {label[:34]}",
                font=f_body,
                fill=COL_GOLD if is_sel else COL_TEXT,
            )
            cy += 21

    # Bottom keyboard hints bar
    hint = "[1/2] 선택   [ESC] 건너뛰기" if has_choices else "[Enter/Space] 다음   [ESC] 건너뛰기"
    draw.text((24, 460), hint, font=f_hint, fill=COL_MUTED)
    return img


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Render a 640x480 ROTTK-1 event-stage PNG")
    parser.add_argument("event_pos", nargs="?", help="Event ID (novel event, dialogue, or scene key)")
    parser.add_argument("--event-id", dest="event_id", help="Event ID")
    parser.add_argument("-o", "--out", dest="out", help="Output PNG path")
    parser.add_argument("--scene", dest="scene", help="Override scene art key")
    parser.add_argument("--line-idx", dest="line_idx", default="1", help="1-based line index or 'last'")
    parser.add_argument("--scale", type=int, default=1, choices=(1, 2, 3), help="Integer upscale factor")
    parser.add_argument("--list", action="store_true", help="List sample novel event IDs")
    parser.add_argument("--limit", type=int, default=20, help="Limit for --list")
    args = parser.parse_args(argv)

    if args.list:
        list_events(args.limit)
        return 0

    event_id = args.event_id or args.event_pos
    if not event_id:
        parser.error("event_id is required (unless --list is used)")

    ev = lookup_event(event_id)
    lines = ev.get("lines") or [("", "")]
    if str(args.line_idx).lower() == "last":
        line_idx = len(lines)
    else:
        try:
            line_idx = int(args.line_idx)
        except ValueError:
            parser.error("--line-idx must be a positive integer or 'last'")

    img = render_stage(ev, line_idx, scene_override=args.scene)
    if args.scale > 1:
        img = img.resize((img.width * args.scale, img.height * args.scale), Image.Resampling.NEAREST)

    out_path = Path(args.out) if args.out else Path(f"/tmp/{event_id}_stage.png")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    img.save(out_path, format="PNG", optimize=True)
    print(f"Wrote {out_path} ({img.width}x{img.height}, kind={ev['kind']}, scene={args.scene or ev.get('scene') or 'fallback'})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
