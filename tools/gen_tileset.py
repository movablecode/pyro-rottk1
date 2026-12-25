#!/usr/bin/env python3
"""Generate a deterministic 256x16 (16 x 16x16) KOEI-style pixel-art tileset.

Output: assets/tiles/world_tiles.png (RGBA PNG, 16 tiles side-by-side).
Tile indices (1-based in Lua tilemap):
  1:  Central plains (warm ochre/beige Bayer dither)
  2:  Fertile grassland (emerald/olive grass dither)
  3:  Dry steppe (olive/tan savanna)
  4:  Farmland (plowed furrows dot pattern)
  5:  Light forest (grass + 2-3 small trees)
  6:  Dense forest (multi-tone canopy shading)
  7:  Rolling hills (gentle olive hill ridges)
  8:  Low mountains (dark olive-brown rocky peaks + shadow)
  9:  High craggy mountains (gray-brown ridges, lit/shadow faces)
  10: Snow-capped peaks (blue-gray rock + white snow ridge)
  11: River horizontal (cyan ripples + sandy banks)
  12: River vertical (cyan ripples + sandy banks)
  13: River bend/confluence (crossing cyan ripples)
  14: Coast/beach (sea border + dotted sand + white foam)
  15: Shallow sea (teal/turquoise wave pattern)
  16: Deep sea (deep cobalt/teal + subtle ripples)
"""

from pathlib import Path
import random
from PIL import Image

TILE = 16
NUM_TILES = 16
W = TILE * NUM_TILES
H = TILE

# 4x4 Bayer ordered dither matrix normalized to 0..15
BAYER = [
    [ 0,  8,  2, 10],
    [12,  4, 14,  6],
    [ 3, 11,  1,  9],
    [15,  7, 13,  5],
]


def hex_rgba(h: str, a: int = 255):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


def put(img, tx, x, y, col):
    if 0 <= x < TILE and 0 <= y < TILE:
        img.putpixel((tx * TILE + x, y), hex_rgba(col) if isinstance(col, str) else col)


def fill_dither(img, tx, palette, rng, noise_prob=0.18, bayer_bias=0.0):
    """Fill tile using ordered Bayer dither + light deterministic speckling."""
    n = len(palette)
    for y in range(TILE):
        for x in range(TILE):
            bv = BAYER[y % 4][x % 4] / 15.0 + bayer_bias
            v = bv + (rng.random() - 0.5) * noise_prob
            v = max(0.0, min(0.9999, v))
            idx = int(v * n)
            put(img, tx, x, y, palette[idx])


def make_plains(img, tx, rng):
    # 1: Warm ochre/beige central plains (ROTK III Zhongyuan style)
    pal = ["#9f8a58", "#b29a65", "#c1aa72", "#cbb680"]
    fill_dither(img, tx, pal, rng, noise_prob=0.22)
    # Subtle grass tufts & soil pebbles
    for _ in range(10):
        x, y = rng.randint(1, 14), rng.randint(1, 14)
        put(img, tx, x, y, "#8a7547")
        if rng.random() < 0.5:
            put(img, tx, x + 1, y, "#d4c18a")
    for (x, y) in [(3, 5), (11, 10), (7, 13)]:
        put(img, tx, x, y, "#7a8646")
        put(img, tx, x, y - 1, "#90a054")


def make_grass(img, tx, rng):
    # 2: Fertile emerald/olive grassland
    pal = ["#3f6b32", "#4e7f3a", "#5e9144", "#6fa24f"]
    fill_dither(img, tx, pal, rng, noise_prob=0.24)
    # Grass blade accents
    for _ in range(12):
        x, y = rng.randint(1, 14), rng.randint(1, 14)
        put(img, tx, x, y, "#345929")
        put(img, tx, x, y - 1, "#82b45a")


def make_steppe(img, tx, rng):
    # 3: Dry steppe / savanna
    pal = ["#6f7339", "#838544", "#989650", "#ab9e5c"]
    fill_dither(img, tx, pal, rng, noise_prob=0.28)
    for _ in range(14):
        x, y = rng.randint(0, 15), rng.randint(0, 15)
        put(img, tx, x, y, "#5d5f2e")
    for (x, y) in [(2, 4), (9, 8), (13, 12)]:
        put(img, tx, x, y, "#bfb16d")
        put(img, tx, x + 1, y, "#6f7339")


def make_farmland(img, tx, rng):
    # 4: Plowed farmland furrows & golden crops
    base = ["#8b7244", "#9f8450", "#b2965c"]
    fill_dither(img, tx, base, rng, noise_prob=0.14)
    for y in range(TILE):
        row_mod = y % 4
        for x in range(TILE):
            if row_mod == 0:
                put(img, tx, x, y, "#6e5630")  # furrow shadow
            elif row_mod == 1:
                col = "#799b41" if (x + y) % 2 == 0 else "#658635"
                put(img, tx, x, y, col)
            elif row_mod == 2:
                col = "#c7b163" if (x * 3 + y) % 5 != 0 else "#d8c373"
                put(img, tx, x, y, col)
            else:
                put(img, tx, x, y, "#9d824b")
    # Small irrigation ditch border
    for y in range(TILE):
        if y % 3 != 0:
            put(img, tx, 0, y, "#75613d")
            put(img, tx, 15, y, "#75613d")


def draw_tree(img, tx, cx, cy, size=2):
    # Trunk
    put(img, tx, cx, cy + 1, "#4e3620")
    put(img, tx, cx, cy + 2, "#3a2716")
    # Shadow side / base
    for dy in range(-size + 1, 1):
        for dx in range(-size + 1, size):
            if abs(dx) + abs(dy) <= size:
                if dx < 0 and dy < 0:
                    col = "#5e9846"  # sunlit top-left
                elif dx >= 1 or dy >= 0:
                    col = "#244723"  # shaded bottom-right
                else:
                    col = "#3c6f33"
                put(img, tx, cx + dx, cy + dy, col)
    put(img, tx, cx - 1, cy - size + 1, "#72ad52")


def make_light_forest(img, tx, rng):
    # 5: Grass base + 3 small scattered trees
    pal = ["#3c6630", "#4b7938", "#5b8a42"]
    fill_dither(img, tx, pal, rng, noise_prob=0.22)
    draw_tree(img, tx, 4, 5, size=2)
    draw_tree(img, tx, 11, 4, size=2)
    draw_tree(img, tx, 8, 11, size=2)


def make_dense_forest(img, tx, rng):
    # 6: Lush multi-tone canopy shading
    pal = ["#18331a", "#214622", "#2e5c2b", "#3d7434"]
    fill_dither(img, tx, pal, rng, noise_prob=0.18)
    blobs = [
        (3, 4, 3), (9, 3, 3), (13, 5, 2),
        (5, 8, 3), (11, 9, 3), (2, 12, 3), (8, 13, 3), (13, 12, 2),
    ]
    for cx, cy, r in blobs:
        for dy in range(-r, r + 1):
            for dx in range(-r, r + 1):
                d2 = dx * dx + dy * dy
                if d2 <= r * r:
                    if dx + dy < -1:
                        col = "#569140"
                    elif dx + dy < 1:
                        col = "#3b7133"
                    elif dx + dy < 3:
                        col = "#254e24"
                    else:
                        col = "#162d17"
                    put(img, tx, cx + dx, cy + dy, col)


def make_hills(img, tx, rng):
    # 7: Gentle olive rolling hills with ridges & shadows
    pal = ["#4a6133", "#5c753d", "#6f8847"]
    fill_dither(img, tx, pal, rng, noise_prob=0.20)
    # Two soft rounded hills
    for (cx, cy, rw, rh) in [(5, 10, 6, 4), (11, 13, 6, 4), (9, 5, 5, 3)]:
        for y in range(cy - rh, cy + 1):
            for x in range(cx - rw, cx + rw + 1):
                nx = (x - cx) / float(rw)
                ny = (y - cy) / float(rh)
                if nx * nx + ny * ny <= 1.0 and y <= cy:
                    if nx < -0.15:
                        col = "#8aa054" if ny < -0.45 else "#758b49"
                    elif nx > 0.25:
                        col = "#384b28"
                    else:
                        col = "#59703b"
                    put(img, tx, x, y, col)
    # Soft dark base contour
    for x in range(1, 15):
        if x % 3 != 0:
            put(img, tx, x, 11, "#334424")


def draw_peak(img, tx, cx, top_y, base_y, half_w, lit, mid, dark, outline, snow=False):
    for y in range(top_y, base_y + 1):
        t = (y - top_y) / max(1.0, float(base_y - top_y))
        w = int(round(t * half_w))
        ridge_x = cx + (1 if (y % 5 == 0) else 0)
        for x in range(cx - w, cx + w + 1):
            if x == cx - w or x == cx + w:
                col = outline
            elif snow and t < 0.36 and (x - cx) <= int(w * 0.85):
                col = "#eef4fb" if x <= ridge_x else "#c4d4e6"
            elif x < ridge_x:
                col = lit if (x + y) % 3 != 0 else mid
            elif x == ridge_x:
                col = mid
            else:
                col = dark if (x - y) % 4 != 0 else outline
            put(img, tx, x, y, col)


def make_low_mountains(img, tx, rng):
    # 8: Olive-brown rocky peaks + cast shadow
    pal = ["#3b4c2d", "#4c5c36", "#5e6a40"]
    fill_dither(img, tx, pal, rng, noise_prob=0.18)
    draw_peak(img, tx, 4, 5, 13, 5, "#8f8558", "#6d6644", "#46422d", "#2c2a1d")
    draw_peak(img, tx, 11, 3, 14, 6, "#9c8f60", "#766c47", "#4a442e", "#2b281c")


def make_high_mountains(img, tx, rng):
    # 9: Craggy gray-brown peaks with strong lit/shadow faces
    pal = ["#3a3d38", "#4a4c45", "#5a564c"]
    fill_dither(img, tx, pal, rng, noise_prob=0.20)
    draw_peak(img, tx, 5, 3, 14, 6, "#a69c88", "#7c7464", "#4f4a40", "#2c2924")
    draw_peak(img, tx, 11, 1, 15, 6, "#b8ae99", "#8a806f", "#544e43", "#2b2722")
    # Foreground crag
    draw_peak(img, tx, 8, 8, 15, 5, "#9c917c", "#6f6858", "#423d35", "#24211d")


def make_snow_peaks(img, tx, rng):
    # 10: Blue-gray high rock + crisp white snow ridge
    pal = ["#313c47", "#414e5b", "#505d6b"]
    fill_dither(img, tx, pal, rng, noise_prob=0.18)
    draw_peak(img, tx, 4, 4, 14, 5, "#8c99a8", "#687686", "#424e5b", "#242c35", snow=True)
    draw_peak(img, tx, 10, 1, 15, 6, "#9aa8b8", "#708090", "#455260", "#222a33", snow=True)


def make_river_h(img, tx, rng):
    # 11: Horizontal river with sandy banks + bright cyan ripples
    bank_pal = ["#587d3c", "#6c9148", "#a89868"]
    fill_dither(img, tx, bank_pal, rng, noise_prob=0.20)
    for y in range(TILE):
        for x in range(TILE):
            wave = 1 if (x in (3, 4, 5, 11, 12)) else 0
            if y in (3 + wave, 12 - wave):
                put(img, tx, x, y, "#c4ae78")  # sandy rim
            elif y == 4 + wave or y == 11 - wave:
                put(img, tx, x, y, "#2e6d92")  # deep bank edge
            elif 4 + wave < y < 11 - wave:
                if (x + y * 2) % 6 == 0:
                    put(img, tx, x, y, "#7ed4f2")  # ripple highlight
                elif (x + y) % 4 == 0:
                    put(img, tx, x, y, "#42a4d0")
                else:
                    put(img, tx, x, y, "#2c82b5")


def make_river_v(img, tx, rng):
    # 12: Vertical river with sandy banks + bright cyan ripples
    bank_pal = ["#587d3c", "#6c9148", "#a89868"]
    fill_dither(img, tx, bank_pal, rng, noise_prob=0.20)
    for y in range(TILE):
        wave = 1 if (y in (3, 4, 5, 11, 12)) else 0
        for x in range(TILE):
            if x in (3 + wave, 12 - wave):
                put(img, tx, x, y, "#c4ae78")
            elif x == 4 + wave or x == 11 - wave:
                put(img, tx, x, y, "#2e6d92")
            elif 4 + wave < x < 11 - wave:
                if (y + x * 2) % 6 == 0:
                    put(img, tx, x, y, "#7ed4f2")
                elif (x + y) % 4 == 0:
                    put(img, tx, x, y, "#42a4d0")
                else:
                    put(img, tx, x, y, "#2c82b5")


def make_river_bend(img, tx, rng):
    # 13: River bend / confluence with crossing cyan currents
    bank_pal = ["#547a3a", "#688e46", "#9f9062"]
    fill_dither(img, tx, bank_pal, rng, noise_prob=0.20)
    for y in range(TILE):
        for x in range(TILE):
            in_h = 4 <= y <= 11
            in_v = 4 <= x <= 11
            d_corner = (x - 8) ** 2 + (y - 8) ** 2
            if in_h or in_v or d_corner <= 20:
                on_edge = (
                    (y in (4, 11) and not in_v)
                    or (x in (4, 11) and not in_h)
                )
                if on_edge:
                    put(img, tx, x, y, "#c4ae78")
                elif y in (5, 10) and not in_v:
                    put(img, tx, x, y, "#2d6c92")
                elif x in (5, 10) and not in_h:
                    put(img, tx, x, y, "#2d6c92")
                else:
                    if (x * 2 + y) % 7 == 0:
                        put(img, tx, x, y, "#88daf5")
                    elif (x + y) % 3 == 0:
                        put(img, tx, x, y, "#3f9fcc")
                    else:
                        put(img, tx, x, y, "#287cb0")


def make_coast(img, tx, rng):
    # 14: Sandy coastline / beach border + white sea foam + shallow edge
    for y in range(TILE):
        shore = 7 + (1 if (y % 6 in (1, 2)) else (-1 if y % 6 == 4 else 0))
        for x in range(TILE):
            if x < shore - 2:
                col = ["#b29a65", "#c2aa72", "#d0b982"][(x + y + rng.randint(0, 1)) % 3]
                put(img, tx, x, y, col)
            elif x == shore - 2:
                put(img, tx, x, y, "#d9c694")  # bright sand dot edge
            elif x == shore - 1:
                put(img, tx, x, y, "#967d50")  # wet sand rim
            elif x == shore:
                col = "#dceff5" if (y % 2 == 0) else "#7dc9df"  # white foam
                put(img, tx, x, y, col)
            elif x == shore + 1:
                put(img, tx, x, y, "#3c9ec2")
            else:
                if (x + y * 2) % 6 == 0:
                    put(img, tx, x, y, "#4db3d4")
                else:
                    put(img, tx, x, y, "#2378a3")


def make_shallow_sea(img, tx, rng):
    # 15: Coastal / shallow teal sea with rhythmic wave crests
    pal = ["#1c668f", "#2277a3", "#2b89b5"]
    fill_dither(img, tx, pal, rng, noise_prob=0.16)
    waves = [(2, 3), (9, 6), (4, 10), (11, 13)]
    for wx, wy in waves:
        put(img, tx, wx, wy, "#5bb9d8")
        put(img, tx, wx + 1, wy, "#7fd0e8")
        put(img, tx, wx + 2, wy, "#4aa4c7")
        put(img, tx, wx + 1, wy + 1, "#165275")


def make_deep_sea(img, tx, rng):
    # 16: Deep cobalt/teal ocean with dark depth dither + subtle ripples
    pal = ["#0e3556", "#124168", "#174e79"]
    fill_dither(img, tx, pal, rng, noise_prob=0.14)
    waves = [(3, 4), (10, 8), (5, 13)]
    for wx, wy in waves:
        put(img, tx, wx, wy, "#2c6d99")
        put(img, tx, wx + 1, wy, "#3f87b5")
        put(img, tx, wx + 2, wy, "#225a82")


def main():
    rng = random.Random(20261225)
    img = Image.new("RGBA", (W, H), (0, 0, 0, 255))

    makers = [
        make_plains,          # 1
        make_grass,           # 2
        make_steppe,          # 3
        make_farmland,        # 4
        make_light_forest,    # 5
        make_dense_forest,    # 6
        make_hills,           # 7
        make_low_mountains,   # 8
        make_high_mountains,  # 9
        make_snow_peaks,      # 10
        make_river_h,         # 11
        make_river_v,         # 12
        make_river_bend,      # 13
        make_coast,           # 14
        make_shallow_sea,     # 15
        make_deep_sea,        # 16
    ]
    assert len(makers) == NUM_TILES

    for tx, fn in enumerate(makers):
        fn(img, tx, rng)

    out_path = Path(__file__).resolve().parent.parent / "assets" / "tiles" / "world_tiles.png"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    img.save(out_path, "PNG")

    # Verify color diversity per tile (every tile must have >= 4 unique colors)
    flat_tiles = 0
    for tx in range(NUM_TILES):
        colors = set()
        for y in range(H):
            for x in range(tx * TILE, (tx + 1) * TILE):
                colors.add(img.getpixel((x, y)))
        cnt = len(colors)
        if cnt < 4:
            flat_tiles += 1
        print(f"TILE {tx + 1:2d}: unique_colors={cnt}")
    print(f"SAVED={out_path} SIZE={W}x{H} TILES={NUM_TILES} FLAT_TILES={flat_tiles}")
    assert flat_tiles == 0, f"Found {flat_tiles} flat tiles (<4 unique colors)"


if __name__ == "__main__":
    main()
