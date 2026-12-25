#!/usr/bin/env python3
"""Audit quality metrics for all generated scene art PNGs in assets/scenes/*.png."""

from __future__ import annotations

import argparse
import math
import pathlib
import sys
from collections import Counter

from PIL import Image


def analyze_image(path: pathlib.Path) -> dict:
    size_bytes = path.stat().st_size
    im = Image.open(path)
    w, h = im.size
    mode = im.mode

    rgb = im.convert("RGB")
    pixels = list(rgb.getdata())
    total_px = len(pixels)

    # Unique RGB colors & dominant single-color share
    color_counts = Counter(pixels)
    unique_colors = len(color_counts)
    dominant_count = color_counts.most_common(1)[0][1] if color_counts else 0
    dominant_pct = (dominant_count / total_px * 100.0) if total_px else 0.0

    # Rec. 709 perceived luminance
    lums = [0.2126 * r + 0.7152 * g + 0.0722 * b for r, g, b in pixels]
    mean_lum = sum(lums) / total_px if total_px else 0.0
    var_lum = sum((x - mean_lum) ** 2 for x in lums) / total_px if total_px else 0.0
    stddev_lum = math.sqrt(var_lum)

    flags: list[str] = []
    if (w, h) != (256, 144):
        flags.append(f"bad_size({w}x{h})")
    if mode != "P":
        flags.append(f"bad_mode({mode})")
    if unique_colors > 64:
        flags.append(f"too_many_colors({unique_colors})")
    if size_bytes == 0:
        flags.append("empty_file")
    if stddev_lum < 12.0:
        flags.append("too_flat")
    if mean_lum < 20.0:
        flags.append("too_dark")
    if dominant_pct > 90.0:
        flags.append("single_color_dom")

    return {
        "key": path.stem,
        "w": w,
        "h": h,
        "mode": mode,
        "bytes": size_bytes,
        "colors": unique_colors,
        "mean_lum": mean_lum,
        "stddev_lum": stddev_lum,
        "dom_pct": dominant_pct,
        "flags": flags,
    }


def render_markdown(rows: list[dict]) -> str:
    total = len(rows)
    flagged = [r for r in rows if r["flags"]]
    ok_count = total - len(flagged)
    total_bytes = sum(r["bytes"] for r in rows)
    avg_bytes = total_bytes / total if total else 0.0
    avg_colors = sum(r["colors"] for r in rows) / total if total else 0.0
    avg_mean = sum(r["mean_lum"] for r in rows) / total if total else 0.0
    avg_std = sum(r["stddev_lum"] for r in rows) / total if total else 0.0
    min_std = min((r["stddev_lum"] for r in rows), default=0.0)
    min_mean = min((r["mean_lum"] for r in rows), default=0.0)
    max_dom = max((r["dom_pct"] for r in rows), default=0.0)

    lines: list[str] = []
    lines.append("# ROTK-1 Scene Art Quality Audit")
    lines.append("")
    lines.append("## Summary")
    lines.append("")
    lines.append(f"- Total images audited: **{total}**")
    lines.append(f"- Passing all checks: **{ok_count} / {total}**")
    lines.append(f"- Flagged images: **{len(flagged)}**")
    lines.append(f"- Total disk size: **{total_bytes:,} bytes** (avg **{avg_bytes:,.0f} B**)")
    lines.append(f"- Avg unique colors: **{avg_colors:.1f}** (limit `<= 64`)")
    lines.append(f"- Avg luminance mean / stddev: **{avg_mean:.1f} / {avg_std:.1f}**")
    lines.append(
        f"- Extremes: min mean lum **{min_mean:.1f}**, min stddev **{min_std:.1f}**, max dominant color **{max_dom:.1f}%**"
    )
    lines.append(
        "- Thresholds: size `256x144`, mode `P`, colors `<= 64`, `stddev >= 12.0`, `mean >= 20.0`, `dominant <= 90.0%`"
    )
    lines.append("")

    if flagged:
        lines.append("## Flagged Images")
        lines.append("")
        lines.append("| Key | Size | Mode | Bytes | Colors | Mean Lum | StdDev | Dom% | Flags |")
        lines.append("| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | --- |")
        for r in flagged:
            lines.append(
                f"| `{r['key']}` | {r['w']}x{r['h']} | {r['mode']} | {r['bytes']} | {r['colors']} "
                f"| {r['mean_lum']:.1f} | {r['stddev_lum']:.1f} | {r['dom_pct']:.1f}% | {', '.join(r['flags'])} |"
            )
        lines.append("")

    lines.append("## Full Report")
    lines.append("")
    lines.append("| # | Key | Size | Mode | Bytes | Colors | Mean Lum | StdDev | Dom% | Status |")
    lines.append("| ---: | --- | --- | --- | ---: | ---: | ---: | ---: | ---: | --- |")
    for idx, r in enumerate(rows, 1):
        status = "OK" if not r["flags"] else ", ".join(r["flags"])
        lines.append(
            f"| {idx} | `{r['key']}` | {r['w']}x{r['h']} | {r['mode']} | {r['bytes']} | {r['colors']} "
            f"| {r['mean_lum']:.1f} | {r['stddev_lum']:.1f} | {r['dom_pct']:.1f}% | {status} |"
        )
    lines.append("")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description="Audit ROTK-1 scene art PNG quality.")
    parser.add_argument("--dir", default="assets/scenes", help="Directory containing scene PNGs")
    parser.add_argument("--out", default="", help="Optional markdown output file path")
    args = parser.parse_args()

    scenes_dir = pathlib.Path(args.dir)
    if not scenes_dir.is_dir():
        print(f"ERROR: directory not found: {scenes_dir}", file=sys.stderr)
        return 2

    pngs = sorted(scenes_dir.glob("*.png"))
    rows = [analyze_image(p) for p in pngs]
    report = render_markdown(rows)

    if args.out:
        out_path = pathlib.Path(args.out)
        out_path.parent.mkdir(parents=True, exist_ok=True)
        out_path.write_text(report, encoding="utf-8")

    print(report)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
