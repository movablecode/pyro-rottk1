#!/usr/bin/env python3
"""Generate a 432x352 KOEI Romance of the Three Kingdoms III style pixel-art
strategic world map at assets/tiles/world_map.png.

Aligned with MAP_RECT (432x352 = 27x22 tiles @ 16px) and normalized city
coordinates in data/cities.lua. Uses deterministic fBm noise, 4x4 Bayer
ordered dithering, sculpted pixel mountain ridges, layered canopy forests,
coastal bathymetry, lakes, rivers, and the northern Great Wall.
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
    n = (fbm(x * 0.032, y * 0.032, 3, 701) - 0.5) * 0.055

    # Eastern coastline curve (from Liaodong/Bohai down to Guangdong)
    if v < 0.14:
        east = 0.90
    elif v < 0.24:
        # Bohai Gulf indent
        east = 0.90 - 0.17 * math.sin((v - 0.14) / 0.10 * math.pi)
    elif v < 0.36:
        # Shandong peninsula bulge
        east = 0.85 + 0.08 * math.sin((v - 0.24) / 0.12 * math.pi)
    elif v < 0.52:
        # Jiangsu coast
        east = 0.87 + 0.04 * math.sin((v - 0.36) / 0.16 * math.pi)
    elif v < 0.66:
        # Yangtze delta & Zhejiang
        east = 0.93 + 0.04 * math.sin((v - 0.52) / 0.14 * math.pi)
    elif v < 0.84:
        # Fujian sweeping southwest
        east = 0.95 - 0.07 * ((v - 0.66) / 0.18)
    else:
        # Guangdong / South China coast
        east = 0.88 - 0.11 * ((v - 0.84) / 0.16)

    if u > east + n:
        return False

    # Southern ocean border
    south = 0.965 - 0.04 * math.sin(max(0.0, u - 0.35) * 2.1)
    if u > 0.30 and v > south + n * 0.6:
        return False

    # Carve subtle Hainan strait at bottom right-center? Keep small island in sea
    return True


def build_map() -> Image.Image:
    rng = random.Random(2026)
    img = Image.new("RGBA", (W, H), hx("#143f66"))
    px = img.load()

    # Step 1: Land mask (including a small Hainan island at the south)
    land = [[False] * W for _ in range(H)]
    for y in range(H):
        for x in range(W):
            l = is_land(x, y)
            # Small Taiwan / island hint in southeast sea
            if math.hypot((x - 418) / 8.0, (y - 318) / 19.0) < 1.0:
                l = True
            land[y][x] = l

    # Step 2: Distance to coast (for bathymetry + sandy beach)
    coast_dist = [[99.0] * W for _ in range(H)]
    # Fast two-pass chamfer distance approximation
    INF = 999.0
    for y in range(H):
        for x in range(W):
            if land[y][x]:
                is_edge = (
                    x == 0 or x == W - 1 or y == 0 or y == H - 1
                    or not land[y][x - 1] or not land[y][x + 1]
                    or not land[y - 1][x] or not land[y + 1][x]
                )
                coast_dist[y][x] = 0.0 if is_edge else INF
            else:
                is_edge = (
                    (x > 0 and land[y][x - 1]) or (x < W - 1 and land[y][x + 1])
                    or (y > 0 and land[y - 1][x]) or (y < H - 1 and land[y + 1][x])
                )
                coast_dist[y][x] = 0.0 if is_edge else INF

    for y in range(H):
        for x in range(W):
            d = coast_dist[y][x]
            if y > 0:
                d = min(d, coast_dist[y - 1][x] + 1.0)
            if x > 0:
                d = min(d, coast_dist[y][x - 1] + 1.0)
            coast_dist[y][x] = d
    for y in range(H - 1, -1, -1):
        for x in range(W - 1, -1, -1):
            d = coast_dist[y][x]
            if y < H - 1:
                d = min(d, coast_dist[y + 1][x] + 1.0)
            if x < W - 1:
                d = min(d, coast_dist[y][x + 1] + 1.0)
            coast_dist[y][x] = d

    # Color palettes (ROTK III KOEI warm nostalgic tones)
    pal_deep_sea = [hx("#0f3354"), hx("#123d63"), hx("#174973")]
    pal_mid_sea = [hx("#1b5882"), hx("#20648f"), hx("#26729e")]
    pal_shallow = [hx("#2d84ad"), hx("#3896bd"), hx("#49a8cc")]
    pal_plains = [hx("#9c8a53"), hx("#ad9a61"), hx("#bba76c"), hx("#c8b578")]
    pal_grass = [hx("#487336"), hx("#568440"), hx("#66944b"), hx("#76a456")]
    pal_steppe = [hx("#7c7a44"), hx("#8e894f"), hx("#a0975a"), hx("#b0a466")]
    pal_lush = [hx("#356130"), hx("#427239"), hx("#508343"), hx("#61934f")]
    pal_sand = [hx("#c8b57e"), hx("#d6c48d")]

    # Step 3: Base terrain & sea fill with ordered Bayer dithering
    for y in range(H):
        v = y / H
        for x in range(W):
            u = x / W
            bayer = BAYER[y & 3][x & 3] / 15.0
            n_lo = fbm(x * 0.018, y * 0.018, 4, 101)
            n_hi = fbm(x * 0.075, y * 0.075, 2, 307)
            cd = coast_dist[y][x]

            if not land[y][x]:
                if cd <= 1.2:
                    px[x, y] = hx("#bfe6f2") if bayer > 0.35 else hx("#7ec7e0")
                elif cd < 7.0 + n_hi * 3.0:
                    idx = int(max(0.0, min(0.99, bayer * 0.7 + n_hi * 0.3)) * len(pal_shallow))
                    px[x, y] = pal_shallow[idx]
                elif cd < 20.0 + n_lo * 8.0:
                    idx = int(max(0.0, min(0.99, bayer * 0.65 + n_hi * 0.35)) * len(pal_mid_sea))
                    px[x, y] = pal_mid_sea[idx]
                else:
                    wave = math.sin(y * 0.35 + math.sin(x * 0.08) * 1.4)
                    if wave > 0.92 and (x + y * 3) % 19 < 5:
                        px[x, y] = hx("#2c6b96")
                    else:
                        idx = int(max(0.0, min(0.99, bayer * 0.6 + n_lo * 0.4)) * len(pal_deep_sea))
                        px[x, y] = pal_deep_sea[idx]
                continue

            # Land biome selection with organic fBm-warped transitions (no box seams)
            if cd <= 2.2:
                px[x, y] = pal_sand[0 if bayer < 0.55 else 1]
                continue

            warp_u = u + (n_lo - 0.5) * 0.18 + (n_hi - 0.5) * 0.06
            warp_v = v + (n_lo - 0.5) * 0.16 + (n_hi - 0.5) * 0.05
            t_val = max(0.0, min(0.999, n_lo * 0.65 + n_hi * 0.15 + (bayer - 0.5) * 0.35))

            if warp_u < 0.27 and warp_v < 0.50:
                # Western Liang steppe / highlands
                px[x, y] = pal_steppe[int(t_val * len(pal_steppe))]
            elif 0.30 <= warp_u <= 0.78 and 0.15 <= warp_v <= 0.53:
                # Zhongyuan central plains (warm golden ochre + green patches)
                if n_lo > 0.56:
                    px[x, y] = pal_grass[int(t_val * len(pal_grass))]
                else:
                    px[x, y] = pal_plains[int(t_val * len(pal_plains))]
            elif warp_v > 0.56:
                # Jiangnan / Jingzhou / Sichuan lush emerald basins
                px[x, y] = pal_lush[int(t_val * len(pal_lush))] if n_lo < 0.56 else pal_grass[int(t_val * len(pal_grass))]
            else:
                px[x, y] = pal_grass[int(t_val * len(pal_grass))]

            # Subtle plowed farmland hint in central plains
            if 0.44 < warp_u < 0.72 and 0.31 < warp_v < 0.50 and n_lo < 0.44 and n_hi > 0.52:
                if y % 3 == 0:
                    px[x, y] = hx("#7d683b")
                elif y % 3 == 1:
                    px[x, y] = hx("#a99a52")

    # Step 4: Lakes (Dongting & Poyang)
    lakes = [
        (0.49 * W, 0.70 * H, 15, 11),  # Dongting
        (0.67 * W, 0.69 * H, 12, 13),  # Poyang
        (0.82 * W, 0.62 * H, 9, 7),    # Taihu
    ]
    for lx, ly, rx, ry in lakes:
        for y in range(max(0, int(ly - ry - 4)), min(H, int(ly + ry + 4))):
            for x in range(max(0, int(lx - rx - 4)), min(W, int(lx + rx + 4))):
                if not land[y][x]:
                    continue
                nv = (fbm(x * 0.14, y * 0.14, 2, 515) - 0.5) * 0.35
                d = math.hypot((x - lx) / rx, (y - ly) / ry) + nv
                if d < 0.90:
                    b = BAYER[y & 3][x & 3] / 15.0
                    px[x, y] = hx("#2f8bb8") if b > 0.35 else hx("#2474a1")
                elif d < 1.05:
                    px[x, y] = hx("#7ec4de") if (x + y) % 3 == 0 else hx("#b5a36c")

    # Step 5: Rivers (Yellow, Yangtze, Han, Huai, Pearl)
    def draw_river(pts_uv: list[tuple[float, float]], base_w: float, seed: int):
        pts = [(u * W, v * H) for u, v in pts_uv]
        # Subdivide slightly for natural curves
        dense = [pts[0]]
        for i in range(len(pts) - 1):
            x1, y1 = pts[i]
            x2, y2 = pts[i + 1]
            steps = max(4, int(math.hypot(x2 - x1, y2 - y1) / 3.0))
            for s in range(1, steps + 1):
                t = s / steps
                wobble = (vnoise(i * 3.1 + t * 4.0, seed * 0.7, seed) - 0.5) * 4.5
                dense.append((x1 + (x2 - x1) * t, y1 + (y2 - y1) * t + wobble))
        for y in range(H):
            for x in range(W):
                if not land[y][x]:
                    continue
                d = dist_to_polyline(x, y, dense)
                if d <= base_w:
                    b = BAYER[y & 3][x & 3] / 15.0
                    if d < base_w * 0.55:
                        px[x, y] = hx("#2e86b5") if b > 0.4 else hx("#216d99")
                    else:
                        px[x, y] = hx("#4fa6cf") if b > 0.5 else hx("#2b7fab")
                elif d <= base_w + 1.4:
                    px[x, y] = hx("#c4b078") if (x + y) % 2 == 0 else hx("#9b8955")

    # Yellow River
    draw_river([(0.01, 0.34), (0.14, 0.25), (0.28, 0.14), (0.37, 0.36), (0.50, 0.37), (0.64, 0.31), (0.80, 0.26)], 2.3, 11)
    # Yangtze River
    draw_river([(0.02, 0.72), (0.19, 0.74), (0.34, 0.75), (0.48, 0.70), (0.60, 0.66), (0.74, 0.61), (0.91, 0.58)], 2.7, 23)
    # Han tributary
    draw_river([(0.30, 0.49), (0.42, 0.54), (0.50, 0.60), (0.58, 0.64)], 1.6, 37)
    # Huai river
    draw_river([(0.54, 0.48), (0.66, 0.49), (0.80, 0.48), (0.88, 0.49)], 1.5, 53)
    # Pearl / southern river
    draw_river([(0.24, 0.90), (0.46, 0.89), (0.68, 0.90), (0.84, 0.88)], 1.6, 71)

    # Step 6: Layered pixel-art forest clusters
    def draw_tree(cx: int, cy: int, conifer: bool):
        if cx < 3 or cx >= W - 3 or cy < 4 or cy >= H - 3:
            return
        if not land[cy][cx]:
            return
        if conifer:
            # Dark pine base + sunlit crown
            px[cx, cy + 1] = hx("#4c3a23")
            for dx in (-2, -1, 0, 1, 2):
                px[cx + dx, cy] = hx("#1c3f1d") if dx > 0 else hx("#2a5728")
            for dx in (-1, 0, 1):
                px[cx + dx, cy - 1] = hx("#2f632b") if dx <= 0 else hx("#1f4820")
            px[cx, cy - 2] = hx("#48823c")
            px[cx, cy - 3] = hx("#5c9849")
        else:
            px[cx, cy + 1] = hx("#543d25")
            for dx in (-2, -1, 0, 1, 2):
                px[cx + dx, cy] = hx("#265224") if dx <= 0 else hx("#1d3f1d")
            for dx in (-2, -1, 0, 1, 2):
                px[cx + dx, cy - 1] = hx("#3f7835") if dx < 0 else hx("#2c5b27")
            for dx in (-1, 0, 1):
                px[cx + dx, cy - 2] = hx("#5b9644") if dx <= 0 else hx("#3d7031")

    forest_zones = [
        (0.08, 0.56, 0.20, 0.84, True, 55),   # Western Sichuan pines
        (0.36, 0.54, 0.48, 0.68, False, 35),  # Jingzhou woods
        (0.50, 0.72, 0.78, 0.86, False, 65),  # Jiangnan / Nanling forest
        (0.72, 0.66, 0.88, 0.82, False, 40),  # Zhejiang / Fujian woods
        (0.46, 0.10, 0.68, 0.22, True, 30),   # Northern Hebei woods
        (0.16, 0.18, 0.30, 0.32, True, 25),   # Northwestern woods
    ]
    for u0, v0, u1, v1, conf, count in forest_zones:
        for _ in range(count):
            tx = rng.randint(int(u0 * W), int(u1 * W))
            ty = rng.randint(int(v0 * H), int(v1 * H))
            if land[ty][tx] and coast_dist[ty][tx] > 4.0:
                # Don't stamp trees directly over bright river water
                r, g, b, _ = px[tx, ty]
                if b < r + 25:
                    draw_tree(tx, ty, conf)

    # Step 7: Sculpted KOEI-style pixel mountain peaks
    def draw_peak(cx: int, cy: int, rad: int, hgt: int, snowy: bool):
        for dy in range(-hgt, rad // 2 + 1):
            y = cy + dy
            if y < 0 or y >= H:
                continue
            progress = (dy + hgt) / max(1, hgt + rad // 2)
            half_w = int(progress * rad)
            for dx in range(-half_w, half_w + 1):
                x = cx + dx
                if x < 0 or x >= W or not land[y][x]:
                    continue
                if abs(dx) == half_w or (dy == -hgt and dx == 0):
                    col = "#2f2c27"  # crisp ridge outline
                elif dx < 0:
                    # Sunlit western slope
                    if snowy and dy < -hgt * 0.42:
                        col = "#eef4fa" if dx > -half_w * 0.7 else "#d3e0ec"
                    elif progress < 0.45:
                        col = "#9b9074"
                    else:
                        col = "#7e7655"
                else:
                    # Shaded eastern slope
                    if snowy and dy < -hgt * 0.42:
                        col = "#b6c7d8"
                    elif progress < 0.45:
                        col = "#5f5a4a"
                    else:
                        col = "#474a39"
                px[x, y] = hx(col)

    mountain_ranges = [
        # (u0, v0, u1, v1, count, min_r, max_r, min_h, max_h, snowy)
        (0.03, 0.16, 0.18, 0.46, 18, 7, 12, 9, 15, True),   # Qilian / western peaks
        (0.03, 0.46, 0.18, 0.88, 22, 8, 13, 10, 16, True),  # Hengduan / Tibet edge
        (0.24, 0.44, 0.44, 0.47, 14, 6, 10, 8, 12, False),  # Qinling range
        (0.42, 0.12, 0.47, 0.34, 11, 6, 9, 7, 11, False),   # Taihang range
        (0.56, 0.56, 0.70, 0.59, 8, 5, 8, 6, 9, False),     # Dabie hills
        (0.50, 0.78, 0.76, 0.83, 14, 6, 10, 7, 11, False),  # Nanling / Wuyi range
        (0.76, 0.74, 0.86, 0.86, 9, 5, 9, 6, 10, False),    # Fujian mountains
        (0.72, 0.31, 0.82, 0.35, 6, 5, 8, 6, 9, False),     # Taishan / Shandong
    ]
    for u0, v0, u1, v1, cnt, r0, r1, h0, h1, snowy in mountain_ranges:
        peaks = []
        for i in range(cnt):
            t = i / max(1, cnt - 1)
            px_u = u0 + (u1 - u0) * t + (rng.random() - 0.5) * 0.045
            px_v = v0 + (v1 - v0) * t + (rng.random() - 0.5) * 0.035
            peaks.append((int(px_u * W), int(px_v * H), rng.randint(r0, r1), rng.randint(h0, h1)))
        # Sort back-to-front by base Y for clean overlap
        peaks.sort(key=lambda p: p[1])
        for cx, cy, rad, hgt in peaks:
            if 0 <= cy < H and 0 <= cx < W and land[cy][cx]:
                draw_peak(cx, cy, rad, hgt, snowy)

    # Step 8: Northern Great Wall stone line
    wall_pts = [(int(u * W), int(v * H)) for u, v in [
        (0.28, 0.14), (0.38, 0.13), (0.48, 0.11), (0.58, 0.09), (0.68, 0.08), (0.78, 0.09), (0.86, 0.11)
    ]]
    for i in range(len(wall_pts) - 1):
        x1, y1 = wall_pts[i]
        x2, y2 = wall_pts[i + 1]
        steps = max(1, int(math.hypot(x2 - x1, y2 - y1)))
        for s in range(steps + 1):
            wx = int(x1 + (x2 - x1) * s / steps)
            wy = int(y1 + (y2 - y1) * s / steps)
            if 1 <= wx < W - 1 and 1 <= wy < H - 1 and land[wy][wx]:
                px[wx, wy] = hx("#d8ccb0")
                px[wx, wy + 1] = hx("#6d624c")
                if s % 14 == 0:
                    px[wx, wy - 1] = hx("#ede3c9")
                    px[wx - 1, wy] = hx("#b8ab8e")
                    px[wx + 1, wy] = hx("#b8ab8e")

    # Step 9: Subtle crisp coastal outline
    for y in range(H):
        for x in range(W):
            if land[y][x] and coast_dist[y][x] == 0.0:
                px[x, y] = hx("#524933")

    return img


def main() -> None:
    out_path = Path(__file__).resolve().parent.parent / "assets" / "tiles" / "world_map.png"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    img = build_map()
    img.save(out_path, format="PNG", optimize=True)
    print(f"Wrote {out_path} ({img.width}x{img.height}, {out_path.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
