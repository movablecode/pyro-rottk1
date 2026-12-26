#!/usr/bin/env python3
"""ROTTK-1 portrait generator.

Builds 128x128 PNG portraits for every general, quantized to the fixed 64-color
palette (data/palette.lua). Two sources:

  * assets/portraits_src/<id>.png — hand/AI-made portraits (256->128 LANCZOS)
  * otherwise a procedural portrait is composed natively at 128x128 from
    face-shape, hair, beard, headgear and robe primitives, parameterized
    deterministically by the general's id (so the same general always looks
    the same).

Usage:  python3 tools/gen_portraits.py [--only g001,g002]
Output: assets/portraits/<id>.png  (128x128, palette index PNG-8, 64 colors)
"""
import argparse
import hashlib
import os
import re
import sys

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
OUT = os.path.join(ROOT, "assets", "portraits")
SRC = os.path.join(ROOT, "assets", "portraits_src")
SIZE = 128
SCALE = SIZE // 64


def load_palette():
    path = os.path.join(ROOT, "data", "palette.lua")
    text = open(path, encoding="utf-8").read()
    cols = []
    for m in re.finditer(r'\[(\d+)\]\s*=\s*"#([0-9a-fA-F]{6})"', text):
        idx = int(m.group(1))
        h = m.group(2)
        cols.append((idx, tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))))
    cols.sort()
    pal = [c for _, c in cols]
    while len(pal) < 256:
        pal.append(pal[-1] if pal else (0, 0, 0))
    return pal


PAL = load_palette()


def hsh(gid):
    return int(hashlib.sha256(gid.encode()).hexdigest()[:8], 16)


def px(draw, x, y, color):
    draw.point((x, y), fill=color)


def rect(draw, x0, y0, x1, y1, color):
    if x1 < x0 or y1 < y0:
        return
    draw.rectangle([x0, y0, x1, y1], fill=color)


def ellipse(draw, cx, cy, rx, ry, color):
    draw.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=color)


def poly(draw, pts, color):
    draw.polygon(pts, fill=color)


# palette indices (0..63) from data/palette.lua
SKIN = [60, 61, 59, 63, 54, 55]
HAIR = [0, 1, 2, 3, 4, 5]
ROBE = [16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31]
BEARD = [0, 1, 2, 3, 4, 5, 6]
BG = [0, 1, 2, 3, 8, 9, 11, 12]


def procedural(gid):
    """Compose a 128x128 portrait from primitives, seeded by the general id."""
    h = hsh(gid)
    rnd = lambda i, n: (h >> (i * 3)) % n
    sc = SCALE
    r = lambda x0, y0, x1, y1, col: rect(d, x0 * sc, y0 * sc, x1 * sc + (sc - 1), y1 * sc + (sc - 1), col)
    el = lambda cx, cy, rx, ry, col: ellipse(d, cx * sc, cy * sc, rx * sc, ry * sc, col)
    pl = lambda pts, col: poly(d, [(x * sc, y * sc) for x, y in pts], col)

    img = Image.new("RGB", (SIZE, SIZE), PAL[BG[rnd(0, len(BG))]])
    d = ImageDraw.Draw(img)

    skin = PAL[SKIN[rnd(1, len(SKIN))]]
    hair = PAL[HAIR[rnd(2, len(HAIR))]]
    robe = PAL[ROBE[rnd(3, len(ROBE))]]
    beard = PAL[BEARD[rnd(4, len(BEARD))]]

    # shoulders / robe
    r(8, 46, 55, 63, robe)
    pl([(8, 63), (16, 44), (47, 44), (55, 63)], robe)
    # collar
    pl([(24, 44), (31, 52), (39, 44), (36, 44), (31, 47), (27, 44)], PAL[63])

    # neck
    r(27, 38, 36, 47, skin)

    # face: 3 shape variants
    shape = rnd(5, 3)
    if shape == 0:
        el(32, 30, 13, 15, skin)
    elif shape == 1:
        r(20, 16, 43, 42, skin)
        el(32, 30, 13, 14, skin)
    else:
        pl([(19, 28), (32, 12), (45, 28), (42, 43), (22, 43)], skin)

    # hair / headgear
    style = rnd(6, 5)
    if style == 0:  # topknot
        r(20, 12, 43, 18, hair)
        el(32, 9, 5, 5, hair)
    elif style == 1:  # headband
        r(19, 14, 44, 18, PAL[62])
        r(20, 10, 43, 14, hair)
    elif style == 2:  # helmet
        el(32, 20, 16, 12, PAL[40 + rnd(7, 8)])
        r(17, 20, 46, 23, PAL[40 + rnd(7, 8)])
    elif style == 3:  # bald + crown
        r(25, 9, 38, 12, PAL[45])
    else:  # long hair
        r(17, 14, 46, 34, hair)

    # eyes
    eye = PAL[0]
    r(24, 28, 27, 29, eye)
    r(36, 28, 39, 29, eye)
    # brows (fierce vs calm)
    if rnd(8, 2) == 0:
        r(22, 25, 28, 26, hair)
        r(35, 25, 41, 26, hair)
    else:
        pl([(22, 27), (28, 24), (28, 25), (22, 28)], hair)
        pl([(41, 27), (35, 24), (35, 25), (41, 28)], hair)

    # nose + mouth
    r(31, 30, 32, 35, PAL[55])
    r(28, 37, 35, 38, PAL[54])

    # beard
    b = rnd(9, 4)
    if b == 0:
        r(24, 38, 39, 42, beard)
        pl([(24, 42), (39, 42), (32, 52)], beard)
    elif b == 1:
        r(26, 38, 37, 40, beard)
    elif b == 2:
        pl([(22, 38), (41, 38), (32, 58)], beard)
    # b == 3: none

    # highlight / shadow for depth
    el(26, 24, 4, 3, PAL[63])
    r(43, 30, 44, 40, PAL[54])

    return img


def quantize(img):
    """Map to the fixed 64-color palette, return palette-index image."""
    pal_img = Image.new("P", (1, 1))
    flat = []
    for c in PAL[:64]:
        flat.extend(c)
    flat.extend(PAL[0] * (256 - 64))
    pal_img.putpalette(flat)
    return img.convert("RGB").quantize(palette=pal_img, dither=Image.NONE)


def load_ids():
    text = open(os.path.join(ROOT, "data", "generals.lua"), encoding="utf-8").read()
    return re.findall(r'id\s*=\s*"(g\d+)"', text)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--only", default="")
    args = ap.parse_args()
    ids = load_ids()
    if args.only:
        want = set(args.only.split(","))
        ids = [i for i in ids if i in want]
    os.makedirs(OUT, exist_ok=True)
    made = 0
    for gid in ids:
        src = os.path.join(SRC, gid + ".png")
        if os.path.exists(src):
            img = Image.open(src).convert("RGB").resize((SIZE, SIZE), Image.LANCZOS)
        else:
            img = procedural(gid)
        q = quantize(img)
        q.save(os.path.join(OUT, gid + ".png"), optimize=True)
        made += 1
    print(f"portraits written: {made} -> {OUT}")


if __name__ == "__main__":
    sys.exit(main())
