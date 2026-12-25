#!/usr/bin/env python3
"""Generate a 432x352 KOEI Romance of the Three Kingdoms III style pixel-art
strategic world map at assets/tiles/world_map.png.

Aligned with MAP_RECT (432x352 = 27x22 tiles @ 16px) and normalized city
coordinates in data/cities.lua. Features:
  - Continuous multi-octave fBm + ridged elevation heightmap with NW hillshading
    (no flat color blocks)
  - 4x4 Bayer ordered dithering across biome and ocean bathymetry bands
  - Northwest desert & loess dunes with wind-rippled ridges
  - Dense overlapping sculpted mountain ridges (~340 peaks) with sunlit NW slopes,
    shaded SE faces, snowcaps, and crisp ridge outlines
  - Organic layered forests (~1,150+ conifers & broadleaf canopies)
  - Smooth spline-interpolated rivers with dual-tone banks, deep center channels,
    deltas, and shore-rippled lakes
  - Ocean bathymetry gradient with coastal surf and open-sea wave crests
  - Northern Great Wall with crenellated watchtowers and shadow
  - Subtle dotted historic province/region borders
"""

from __future__ import annotations

import math
import random
from pathlib import Path
from PIL import Image

W = 432
H = 352

BAYER = (
    (0, 8, 2, 10),
    (12, 4, 14, 6),
    (3, 11, 1, 9),
    (15, 7, 13, 5),
)


def hx(s: str) -> tuple[int, int, int, int]:
    s = s.lstrip("#")
    return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16), 255)


def clamp_byte(v: float) -> int:
    return 0 if v < 0 else (255 if v > 255 else int(v))


def shade(col: tuple[int, int, int, int], factor: float) -> tuple[int, int, int, int]:
    return (
        clamp_byte(col[0] * factor),
        clamp_byte(col[1] * factor),
        clamp_byte(col[2] * factor),
        255,
    )


def mix(
    c1: tuple[int, int, int, int],
    c2: tuple[int, int, int, int],
    t: float,
) -> tuple[int, int, int, int]:
    t = 0.0 if t < 0.0 else (1.0 if t > 1.0 else t)
    return (
        clamp_byte(c1[0] + (c2[0] - c1[0]) * t),
        clamp_byte(c1[1] + (c2[1] - c1[1]) * t),
        clamp_byte(c1[2] + (c2[2] - c1[2]) * t),
        255,
    )


def hash2(ix: int, iy: int, seed: int = 1337) -> float:
    n = (ix * 374761393 + iy * 668265263 + seed * 1442695041) & 0xFFFFFFFF
    n = ((n ^ (n >> 13)) * 1274126177) & 0xFFFFFFFF
    n = n ^ (n >> 16)
    return n / 4294967295.0


def smoothstep(t: float) -> float:
    return t * t * (3.0 - 2.0 * t)


def vnoise(x: float, y: float, seed: int = 1337) -> float:
    ix, iy = math.floor(x), math.floor(y)
    fx, fy = smoothstep(x - ix), smoothstep(y - iy)
    a = hash2(ix, iy, seed)
    b = hash2(ix + 1, iy, seed)
    c = hash2(ix, iy + 1, seed)
    d = hash2(ix + 1, iy + 1, seed)
    return (a + (b - a) * fx) * (1.0 - fy) + (c + (d - c) * fx) * fy


def fbm(x: float, y: float, octaves: int = 4, seed: int = 1337) -> float:
    amp = 0.5
    freq = 1.0
    total = 0.0
    norm = 0.0
    for i in range(octaves):
        total += amp * vnoise(x * freq, y * freq, seed + i * 97)
        norm += amp
        amp *= 0.5
        freq *= 2.03
    return total / norm


def ridged(x: float, y: float, octaves: int = 3, seed: int = 9001) -> float:
    amp = 0.55
    freq = 1.0
    total = 0.0
    norm = 0.0
    for i in range(octaves):
        n = vnoise(x * freq, y * freq, seed + i * 131)
        r = 1.0 - abs(n * 2.0 - 1.0)
        total += amp * (r * r)
        norm += amp
        amp *= 0.5
        freq *= 2.07
    return total / norm


def catmull_rom(pts: list[tuple[float, float]], segs: int = 16) -> list[tuple[float, float]]:
    if len(pts) < 2:
        return pts
    ext = [pts[0]] + pts + [pts[-1]]
    out: list[tuple[float, float]] = []
    for i in range(1, len(ext) - 2):
        p0, p1, p2, p3 = ext[i - 1], ext[i], ext[i + 1], ext[i + 2]
        for s in range(segs):
            t = s / segs
            t2 = t * t
            t3 = t2 * t
            x = 0.5 * (
                (2 * p1[0])
                + (-p0[0] + p2[0]) * t
                + (2 * p0[0] - 5 * p1[0] + 4 * p2[0] - p3[0]) * t2
                + (-p0[0] + 3 * p1[0] - 3 * p2[0] + p3[0]) * t3
            )
            y = 0.5 * (
                (2 * p1[1])
                + (-p0[1] + p2[1]) * t
                + (2 * p0[1] - 5 * p1[1] + 4 * p2[1] - p3[1]) * t2
                + (-p0[1] + 3 * p1[1] - 3 * p2[1] + p3[1]) * t3
            )
            out.append((x, y))
    out.append(pts[-1])
    return out


def dist_to_polyline(x: float, y: float, pts: list[tuple[float, float]]) -> float:
    best = 1e9
    for i in range(len(pts) - 1):
        x1, y1 = pts[i]
        x2, y2 = pts[i + 1]
        dx, dy = x2 - x1, y2 - y1
        l2 = dx * dx + dy * dy
        if l2 == 0:
            d = math.hypot(x - x1, y - y1)
        else:
            t = max(0.0, min(1.0, ((x - x1) * dx + (y - y1) * dy) / l2))
            d = math.hypot(x - (x1 + t * dx), y - (y1 + t * dy))
        if d < best:
            best = d
    return best


def is_land(x: int, y: int) -> bool:
    u = x / W
    v = y / H
    n = (fbm(x * 0.032, y * 0.032, 4, 701) - 0.5) * 0.062

    # Eastern coastline curve (Liaodong/Bohai down to Guangdong)
    if v < 0.14:
        east = 0.90
    elif v < 0.24:
        east = 0.90 - 0.17 * math.sin((v - 0.14) / 0.10 * math.pi)
    elif v < 0.36:
        east = 0.85 + 0.08 * math.sin((v - 0.24) / 0.12 * math.pi)
    elif v < 0.52:
        east = 0.87 + 0.04 * math.sin((v - 0.36) / 0.16 * math.pi)
    elif v < 0.66:
        east = 0.93 + 0.04 * math.sin((v - 0.52) / 0.14 * math.pi)
    elif v < 0.84:
        east = 0.95 - 0.07 * ((v - 0.66) / 0.18)
    else:
        east = 0.88 - 0.11 * ((v - 0.84) / 0.16)

    if u > east + n:
        return False

    south = 0.962 - 0.04 * math.sin(max(0.0, u - 0.35) * 2.1)
    if u > 0.30 and v > south + n * 0.6:
        return False

    return True


def build_map() -> Image.Image:
    rng = random.Random(2026)
    img = Image.new("RGBA", (W, H), hx("#0c2c4a"))
    px = img.load()

    # Step 1: Land mask + small offshore islands (Taiwan & Hainan hints)
    land = [[False] * W for _ in range(H)]
    for y in range(H):
        for x in range(W):
            l = is_land(x, y)
            if math.hypot((x - 418) / 8.0, (y - 314) / 18.0) < 1.0 + (fbm(x * 0.1, y * 0.1, 2, 19) - 0.5) * 0.25:
                l = True
            if math.hypot((x - 282) / 9.0, (y - 344) / 5.5) < 1.0:
                l = True
            # Small Zhoushan archipelago dots
            if math.hypot(x - 418, y - 216) < 2.2 or math.hypot(x - 423, y - 222) < 1.8:
                l = True
            land[y][x] = l

    # Step 2: Chamfer distance to coast (bathymetry + sandy beach)
    coast_dist = [[999.0] * W for _ in range(H)]
    for y in range(H):
        for x in range(W):
            if land[y][x]:
                is_edge = (
                    x == 0 or x == W - 1 or y == 0 or y == H - 1
                    or not land[y][x - 1] or not land[y][x + 1]
                    or not land[y - 1][x] or not land[y + 1][x]
                )
            else:
                is_edge = (
                    (x > 0 and land[y][x - 1]) or (x < W - 1 and land[y][x + 1])
                    or (y > 0 and land[y - 1][x]) or (y < H - 1 and land[y + 1][x])
                )
            coast_dist[y][x] = 0.0 if is_edge else 999.0

    for y in range(H):
        for x in range(W):
            d = coast_dist[y][x]
            if y > 0:
                d = min(d, coast_dist[y - 1][x] + 1.0)
            if x > 0:
                d = min(d, coast_dist[y][x - 1] + 1.0)
            if y > 0 and x > 0:
                d = min(d, coast_dist[y - 1][x - 1] + 1.414)
            coast_dist[y][x] = d
    for y in range(H - 1, -1, -1):
        for x in range(W - 1, -1, -1):
            d = coast_dist[y][x]
            if y < H - 1:
                d = min(d, coast_dist[y + 1][x] + 1.0)
            if x < W - 1:
                d = min(d, coast_dist[y][x + 1] + 1.0)
            if y < H - 1 and x < W - 1:
                d = min(d, coast_dist[y + 1][x + 1] + 1.414)
            coast_dist[y][x] = d

    # Step 3: Continuous elevation field for NW directional hillshading
    elev = [[0.0] * W for _ in range(H)]
    for y in range(H):
        v = y / H
        for x in range(W):
            u = x / W
            # Higher toward west/northwest (Tibet/Qilian), lower near eastern coast
            macro = max(0.0, (0.62 - u) * 0.72) + (1.0 - abs(v - 0.55)) * 0.14
            detail = fbm(x * 0.022, y * 0.022, 4, 211) * 0.45 + ridged(x * 0.045, y * 0.045, 3, 433) * 0.28
            micro = fbm(x * 0.14, y * 0.14, 2, 887) * 0.10
            elev[y][x] = macro + detail + micro

    # Palettes (rich KOEI Sangokushi III warm pixel tones)
    pal_deep = [hx("#0d2f4f"), hx("#10385c"), hx("#15426b"), hx("#1a4d78")]
    pal_mid = [hx("#1d5a87"), hx("#226694"), hx("#2774a2"), hx("#2f82af")]
    pal_shallow = [hx("#328db5"), hx("#3fa0c4"), hx("#50b3d1"), hx("#68c4dc")]

    pal_desert = [hx("#b89552"), hx("#c7a662"), hx("#d4b673"), hx("#dfca88")]
    pal_steppe = [hx("#7c743d"), hx("#8e8349"), hx("#a19355"), hx("#b0a064")]
    pal_plains = [hx("#94844a"), hx("#a69658"), hx("#b6a465"), hx("#c4b274")]
    pal_grass = [hx("#447032"), hx("#52823c"), hx("#639247"), hx("#74a353")]
    pal_lush = [hx("#2d592a"), hx("#396933"), hx("#477a3c"), hx("#578b47")]
    pal_sand = [hx("#c9b57d"), hx("#d7c58f"), hx("#e3d3a2")]

    # Track river mask so trees & borders avoid river beds
    water_mask = [[not land[y][x] for x in range(W)] for y in range(H)]

    # Step 4: Base terrain & ocean fill with hillshading + Bayer dithering
    for y in range(H):
        v = y / H
        for x in range(W):
            u = x / W
            bayer = BAYER[y & 3][x & 3] / 15.0
            n_lo = fbm(x * 0.020, y * 0.020, 4, 101)
            n_mid = fbm(x * 0.055, y * 0.055, 3, 307)
            n_hi = fbm(x * 0.160, y * 0.160, 2, 619)
            cd = coast_dist[y][x]

            if not land[y][x]:
                if cd <= 1.1:
                    px[x, y] = hx("#dff5fc") if bayer > 0.30 else hx("#a3dcf0")
                elif cd <= 2.6:
                    px[x, y] = hx("#7ecde6") if bayer > 0.40 else hx("#55b4d4")
                elif cd < 8.5 + n_mid * 4.0:
                    idx = int(max(0.0, min(0.99, (cd / 12.0) * 0.35 + bayer * 0.45 + n_hi * 0.2)) * len(pal_shallow))
                    px[x, y] = pal_shallow[idx]
                elif cd < 24.0 + n_lo * 10.0:
                    idx = int(max(0.0, min(0.99, bayer * 0.55 + n_mid * 0.30 + n_hi * 0.15)) * len(pal_mid))
                    px[x, y] = pal_mid[idx]
                else:
                    wave = math.sin(y * 0.42 + math.sin(x * 0.09 + n_lo * 2.0) * 1.6)
                    if wave > 0.90 and (x + y * 5) % 17 < 6:
                        px[x, y] = hx("#397ba8") if bayer > 0.45 else hx("#25608a")
                    elif wave < -0.92 and (x * 3 + y) % 23 < 4:
                        px[x, y] = hx("#0a2540")
                    else:
                        idx = int(max(0.0, min(0.99, bayer * 0.5 + n_lo * 0.35 + n_hi * 0.15)) * len(pal_deep))
                        px[x, y] = pal_deep[idx]
                continue

            # Sandy coast with organic pebble texture
            if cd <= 2.4 + n_hi * 0.8:
                c = pal_sand[int(max(0.0, min(0.99, bayer * 0.6 + n_hi * 0.4)) * len(pal_sand))]
                px[x, y] = c
                continue

            # Compute NW->SE hillshade factor from elevation gradient
            dx_e = elev[y][min(W - 1, x + 1)] - elev[y][max(0, x - 1)]
            dy_e = elev[min(H - 1, y + 1)][x] - elev[max(0, y - 1)][x]
            hs = 1.0 - (dx_e + dy_e) * 2.15
            hs = max(0.76, min(1.22, hs))

            warp_u = u + (n_lo - 0.5) * 0.16 + (n_mid - 0.5) * 0.06
            warp_v = v + (n_lo - 0.5) * 0.14 + (n_mid - 0.5) * 0.05
            t_val = max(0.0, min(0.999, n_lo * 0.50 + n_mid * 0.25 + n_hi * 0.12 + (bayer - 0.5) * 0.28))

            # Biome selection
            if warp_u < 0.24 and warp_v < 0.36:
                # Northwest Gobi / Taklamakan desert with wind-rippled dunes
                dune = math.sin(x * 0.19 + y * 0.08 + n_lo * 7.5)
                d_idx = int(max(0.0, min(0.999, 0.5 + dune * 0.35 + (bayer - 0.5) * 0.30)) * len(pal_desert))
                col = pal_desert[d_idx]
            elif warp_u < 0.31 and warp_v < 0.52:
                # Liangzhou loess steppe / highlands
                col = pal_steppe[int(t_val * len(pal_steppe))]
            elif 0.30 <= warp_u <= 0.79 and 0.15 <= warp_v <= 0.53:
                # Zhongyuan central plains (warm golden ochre blended with green meadows)
                if n_lo > 0.52:
                    col = mix(pal_plains[int(t_val * len(pal_plains))], pal_grass[int(t_val * len(pal_grass))], (n_lo - 0.52) * 2.8)
                else:
                    col = pal_plains[int(t_val * len(pal_plains))]
                # Terraced farmland texture
                if 0.43 < warp_u < 0.74 and 0.30 < warp_v < 0.51 and n_lo < 0.48 and n_mid > 0.46:
                    if (y + (x // 16)) % 3 == 0:
                        col = mix(col, hx("#7c6835"), 0.55)
                    elif (y + (x // 16)) % 3 == 1:
                        col = mix(col, hx("#b8a85a"), 0.45)
            elif warp_v > 0.54:
                # Lush Sichuan / Jingzhou / Jiangnan emerald basins
                col = pal_lush[int(t_val * len(pal_lush))] if n_lo < 0.58 else pal_grass[int(t_val * len(pal_grass))]
            else:
                col = pal_grass[int(t_val * len(pal_grass))]

            # Apply micro speckle + hillshade so zero flat blocks remain
            micro_mul = 0.94 + (n_hi - 0.5) * 0.20 + (bayer - 0.5) * 0.05
            px[x, y] = shade(col, hs * micro_mul)

    # Step 5: Subtle dotted historic province borders (classic Sangokushi III look)
    province_lines = [
        # Liang / Si-Yu border
        [(0.22, 0.06), (0.25, 0.22), (0.27, 0.40)],
        # Bing / Ji border (Taihang)
        [(0.45, 0.11), (0.44, 0.24), (0.46, 0.37)],
        # Ji / You border
        [(0.46, 0.18), (0.60, 0.16), (0.76, 0.14)],
        # Qing / Xu border
        [(0.66, 0.36), (0.76, 0.39), (0.87, 0.38)],
        # Yu / Yan / Xu border
        [(0.55, 0.37), (0.56, 0.50), (0.68, 0.52)],
        # Jing / Yang border
        [(0.58, 0.56), (0.60, 0.72), (0.58, 0.88)],
        # Yi / Jing border
        [(0.34, 0.52), (0.33, 0.72), (0.35, 0.89)],
        # Qinling Yi / Yong border
        [(0.20, 0.47), (0.36, 0.46), (0.48, 0.49)],
        # Nanling Jiao border
        [(0.35, 0.84), (0.56, 0.82), (0.76, 0.83)],
    ]
    border_col = hx("#4e3c24")
    for line in province_lines:
        smooth = catmull_rom([(u * W, v * H) for u, v in line], segs=18)
        for i, (fx, fy) in enumerate(smooth):
            if i % 6 < 3:
                ix, iy = int(fx), int(fy)
                if 1 <= ix < W - 1 and 1 <= iy < H - 1 and land[iy][ix]:
                    px[ix, iy] = mix(px[ix, iy], border_col, 0.55)

    # Step 6: Lakes (Dongting, Poyang, Taihu, Hongze) with ripples & banks
    lakes = [
        (0.49 * W, 0.69 * H, 16, 11),  # Dongting
        (0.67 * W, 0.68 * H, 12, 14),  # Poyang
        (0.82 * W, 0.62 * H, 9.5, 7),  # Taihu
        (0.75 * W, 0.47 * H, 7.5, 5.5),# Hongze
    ]
    for lx, ly, rx, ry in lakes:
        for y in range(max(0, int(ly - ry - 5)), min(H, int(ly + ry + 5))):
            for x in range(max(0, int(lx - rx - 5)), min(W, int(lx + rx + 5))):
                if not land[y][x]:
                    continue
                nv = (fbm(x * 0.14, y * 0.14, 2, 515) - 0.5) * 0.38
                d = math.hypot((x - lx) / rx, (y - ly) / ry) + nv
                if d < 0.86:
                    water_mask[y][x] = True
                    b = BAYER[y & 3][x & 3] / 15.0
                    if d < 0.48:
                        px[x, y] = hx("#1c608a") if b > 0.45 else hx("#175378")
                    else:
                        px[x, y] = hx("#2d86b3") if b > 0.35 else hx("#23719c")
                    if (y % 4 == 0) and (x + y) % 9 < 2 and d < 0.72:
                        px[x, y] = hx("#5fb6db")
                elif d < 1.00:
                    water_mask[y][x] = True
                    px[x, y] = hx("#8bd0e8") if (x + y) % 2 == 0 else hx("#50a7cc")
                elif d < 1.14:
                    px[x, y] = hx("#cbb77f") if (x + y) % 2 == 0 else hx("#8a7848")

    # Step 7: Smooth spline rivers with dual-tone banks, deep center & highlights
    def draw_river(pts_uv: list[tuple[float, float]], base_w: float, seed: int, loess: bool = False):
        raw = [(u * W, v * H) for u, v in pts_uv]
        smooth = catmull_rom(raw, segs=18)
        dense = []
        for i, (rx, ry) in enumerate(smooth):
            wob = (vnoise(i * 0.18, seed * 0.7, seed) - 0.5) * 2.8
            dense.append((rx + wob * 0.4, ry + wob))
        # Bounding box scan per river for speed
        min_x = max(0, int(min(p[0] for p in dense) - base_w - 4))
        max_x = min(W, int(max(p[0] for p in dense) + base_w + 5))
        min_y = max(0, int(min(p[1] for p in dense) - base_w - 4))
        max_y = min(H, int(max(p[1] for p in dense) + base_w + 5))
        for y in range(min_y, max_y):
            for x in range(min_x, max_x):
                if not land[y][x]:
                    continue
                d = dist_to_polyline(x, y, dense)
                if d <= base_w:
                    water_mask[y][x] = True
                    b = BAYER[y & 3][x & 3] / 15.0
                    if d < base_w * 0.48:
                        if loess:
                            px[x, y] = hx("#2d7fa3") if b > 0.45 else hx("#246e8f")
                        else:
                            px[x, y] = hx("#1c648f") if b > 0.40 else hx("#17567d")
                    else:
                        if loess:
                            px[x, y] = hx("#4e9fba") if b > 0.50 else hx("#3586a6")
                        else:
                            px[x, y] = hx("#49a1cc") if b > 0.50 else hx("#2a7eab")
                    if (x + y * 2) % 13 == 0 and d < base_w * 0.55:
                        px[x, y] = hx("#8cd2ea")
                elif d <= base_w + 1.1:
                    px[x, y] = hx("#d4bf84") if loess else (hx("#c2b076") if (x + y) % 2 == 0 else hx("#8c7c48"))
                elif d <= base_w + 2.0:
                    px[x, y] = shade(px[x, y], 0.86)

    # Yellow River (smooth grand Ordos bend, loess banks)
    draw_river(
        [(0.01, 0.35), (0.14, 0.27), (0.24, 0.17), (0.35, 0.18), (0.37, 0.32), (0.49, 0.37), (0.64, 0.31), (0.81, 0.25)],
        2.5, 11, loess=True,
    )
    # Wei River tributary
    draw_river([(0.16, 0.39), (0.28, 0.38), (0.37, 0.35)], 1.4, 17, loess=True)
    # Yangtze River (wide majestic sweep)
    draw_river(
        [(0.01, 0.71), (0.16, 0.74), (0.33, 0.74), (0.49, 0.69), (0.62, 0.65), (0.76, 0.60), (0.93, 0.57)],
        3.0, 23,
    )
    # Han River tributary
    draw_river([(0.29, 0.49), (0.41, 0.54), (0.50, 0.60), (0.59, 0.65)], 1.7, 37)
    # Xiang River (south into Dongting)
    draw_river([(0.47, 0.86), (0.48, 0.78), (0.49, 0.71)], 1.4, 41)
    # Huai River
    draw_river([(0.53, 0.47), (0.65, 0.49), (0.77, 0.47), (0.88, 0.48)], 1.6, 53)
    # Pearl / southern river
    draw_river([(0.24, 0.90), (0.46, 0.89), (0.68, 0.90), (0.85, 0.87)], 1.8, 71)

    # Step 8: Dense organic layered pixel-art forests
    def draw_tree(cx: int, cy: int, conifer: bool, bright: float = 1.0):
        if cx < 3 or cx >= W - 3 or cy < 4 or cy >= H - 3:
            return
        if not land[cy][cx] or water_mask[cy][cx]:
            return
        if conifer:
            px[cx, cy + 1] = hx("#43311c")
            for dx in (-2, -1, 0, 1, 2):
                px[cx + dx, cy] = shade(hx("#173619") if dx > 0 else hx("#244f22"), bright)
            for dx in (-1, 0, 1):
                px[cx + dx, cy - 1] = shade(hx("#2d6129") if dx <= 0 else hx("#1b421d"), bright)
            px[cx, cy - 2] = shade(hx("#478039"), bright)
            px[cx, cy - 3] = shade(hx("#5c9849"), bright)
        else:
            px[cx, cy + 1] = hx("#4d3620")
            for dx in (-2, -1, 0, 1, 2):
                px[cx + dx, cy] = shade(hx("#224c21") if dx <= 0 else hx("#183819"), bright)
            for dx in (-2, -1, 0, 1, 2):
                px[cx + dx, cy - 1] = shade(hx("#3a7230") if dx < 0 else hx("#275423"), bright)
            for dx in (-1, 0, 1):
                px[cx + dx, cy - 2] = shade(hx("#56903f") if dx <= 0 else hx("#38682c"), bright)

    forest_zones = [
        (0.05, 0.54, 0.23, 0.88, True, 165),   # Western Sichuan pines
        (0.28, 0.54, 0.48, 0.68, False, 140),  # Jingzhou woods
        (0.49, 0.71, 0.80, 0.88, False, 240),  # Jiangnan / Nanling deep forests
        (0.70, 0.62, 0.89, 0.84, False, 165),  # Zhejiang / Fujian lush forests
        (0.44, 0.08, 0.73, 0.24, True, 120),   # Northern Hebei/Youzhou pines
        (0.14, 0.16, 0.34, 0.34, True, 75),    # Northwestern upland woods
        (0.54, 0.38, 0.78, 0.55, False, 110),  # Central/Huai groves
        (0.20, 0.76, 0.46, 0.92, False, 120),  # Southern border jungle
    ]
    all_trees = []
    for u0, v0, u1, v1, conf, count in forest_zones:
        placed = 0
        tries = 0
        while placed < count and tries < count * 5:
            tries += 1
            tx = rng.randint(int(u0 * W), int(u1 * W))
            ty = rng.randint(int(v0 * H), int(v1 * H))
            if 3 <= tx < W - 3 and 4 <= ty < H - 3 and land[ty][tx] and not water_mask[ty][tx] and coast_dist[ty][tx] > 3.5:
                # Favor natural clumps via fBm density
                if fbm(tx * 0.06, ty * 0.06, 2, 733) > 0.34:
                    all_trees.append((ty, tx, conf, 0.88 + rng.random() * 0.24))
                    placed += 1
    all_trees.sort()
    for ty, tx, conf, br in all_trees:
        draw_tree(tx, ty, conf, br)

    # Step 9: Dense sculpted KOEI-style overlapping mountain ridges
    def draw_peak(cx: int, cy: int, rad: int, hgt: int, snowy: bool):
        for dy in range(-hgt, rad // 2 + 1):
            y = cy + dy
            if y < 0 or y >= H:
                continue
            progress = (dy + hgt) / max(1, hgt + rad // 2)
            # Slightly irregular hand-crafted ridge flare
            half_w = max(0, int((progress ** 0.92) * rad))
            for dx in range(-half_w, half_w + 1):
                x = cx + dx
                if x < 0 or x >= W or not land[y][x] or water_mask[y][x]:
                    continue
                if abs(dx) == half_w or (dy == -hgt and dx == 0):
                    col = hx("#28241f")
                elif dx == -1 and dy > -hgt + 2 and (dy % 3 != 0):
                    col = hx("#3b352c")
                elif dx < 0:
                    # Sunlit NW slope
                    if snowy and dy < -hgt * 0.40:
                        col = hx("#f2f7fc") if dx > -half_w * 0.65 else hx("#d6e2ed")
                    elif progress < 0.42:
                        col = hx("#ab9d7d") if (x + y) % 2 == 0 else hx("#9c8f70")
                    else:
                        col = hx("#877d5b") if (x + y) % 2 == 0 else hx("#7a7050")
                else:
                    # Shaded SE slope
                    if snowy and dy < -hgt * 0.40:
                        col = hx("#b4c6d8") if dx < half_w * 0.6 else hx("#94abc2")
                    elif progress < 0.42:
                        col = hx("#635d4b") if (x + y) % 2 == 0 else hx("#575242")
                    else:
                        col = hx("#474a38") if (x + y) % 2 == 0 else hx("#3d4030")
                px[x, y] = col

    mountain_ranges = [
        # (u0, v0, u1, v1, count, min_r, max_r, min_h, max_h, snowy, spread_u, spread_v)
        (0.03, 0.14, 0.19, 0.45, 42, 6, 12, 8, 15, True, 0.055, 0.045),   # Qilian / western wall
        (0.02, 0.46, 0.21, 0.90, 56, 7, 13, 9, 16, True, 0.060, 0.045),   # Hengduan / Tibet edge
        (0.22, 0.43, 0.46, 0.47, 38, 6, 10, 7, 12, False, 0.040, 0.030),  # Qinling barrier
        (0.41, 0.11, 0.48, 0.35, 32, 6, 9, 7, 11, False, 0.035, 0.035),   # Taihang range
        (0.24, 0.12, 0.42, 0.14, 18, 5, 8, 6, 10, False, 0.035, 0.025),   # Yinshan northern ridge
        (0.54, 0.54, 0.72, 0.59, 26, 5, 8, 6, 9, False, 0.040, 0.025),    # Dabie hills
        (0.47, 0.77, 0.78, 0.84, 44, 6, 10, 7, 11, False, 0.045, 0.035),  # Nanling / Wuyi range
        (0.75, 0.70, 0.87, 0.87, 28, 5, 9, 6, 10, False, 0.040, 0.035),   # Fujian mountains
        (0.71, 0.30, 0.84, 0.36, 16, 5, 8, 6, 9, False, 0.035, 0.025),    # Taishan / Shandong
        (0.22, 0.62, 0.34, 0.70, 18, 5, 8, 6, 10, False, 0.040, 0.030),   # Three Gorges / Bashan
        (0.68, 0.07, 0.85, 0.13, 18, 5, 8, 6, 10, False, 0.040, 0.025),   # Yanshan ridge
    ]
    peaks = []
    for u0, v0, u1, v1, cnt, r0, r1, h0, h1, snowy, su, sv in mountain_ranges:
        for i in range(cnt):
            t = i / max(1, cnt - 1)
            px_u = u0 + (u1 - u0) * t + (rng.random() - 0.5) * su
            px_v = v0 + (v1 - v0) * t + (rng.random() - 0.5) * sv
            peaks.append((int(px_v * H), int(px_u * W), rng.randint(r0, r1), rng.randint(h0, h1), snowy))
    peaks.sort(key=lambda p: p[0])
    for cy, cx, rad, hgt, snowy in peaks:
        if 0 <= cy < H and 0 <= cx < W and land[cy][cx] and not water_mask[cy][cx]:
            draw_peak(cx, cy, rad, hgt, snowy)

    # Step 10: Northern Great Wall with crenellated watchtowers & shadow
    wall_raw = [(u * W, v * H) for u, v in [
        (0.26, 0.14), (0.37, 0.13), (0.48, 0.105), (0.58, 0.09), (0.69, 0.08), (0.79, 0.09), (0.87, 0.115)
    ]]
    wall_pts = catmull_rom(wall_raw, segs=22)
    for i, (fx, fy) in enumerate(wall_pts):
        wx, wy = int(fx), int(fy)
        if 2 <= wx < W - 2 and 2 <= wy < H - 2 and land[wy][wx]:
            px[wx, wy] = hx("#e3d7bc")
            px[wx, wy + 1] = hx("#756850")
            px[wx, wy + 2] = shade(px[wx, wy + 2], 0.78)
            if i % 11 == 0:
                px[wx, wy - 2] = hx("#f2e8d0")
                px[wx - 1, wy - 1] = hx("#cfc2a4")
                px[wx, wy - 1] = hx("#f2e8d0")
                px[wx + 1, wy - 1] = hx("#9e9075")
                px[wx - 1, wy] = hx("#c4b698")
                px[wx + 1, wy] = hx("#7f7158")

    # Step 11: Crisp warm-dark coastal shoreline outline
    for y in range(H):
        for x in range(W):
            if land[y][x] and coast_dist[y][x] == 0.0:
                px[x, y] = hx("#4a402b")

    return img


def main() -> None:
    out_path = Path(__file__).resolve().parent.parent / "assets" / "tiles" / "world_map.png"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    img = build_map()
    img.save(out_path, format="PNG", optimize=True)
    print(f"Wrote {out_path} ({img.width}x{img.height}, {out_path.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
