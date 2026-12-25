#!/usr/bin/env python3
"""ROTTK-1 scene illustration pipeline (S1).

Converts raw AI-generated illustrations from /tmp/mgr/rottk1_grand/scenes_raw/<key>.png
into 256x144 pixel-art PNG assets at assets/scenes/<key>.png:
  1. Center cover-crop to 16:9 aspect ratio (256x144).
  2. LANCZOS downscale to 256x144.
  3. Single crisp sharpen pass for high-density pixel-art feel.
  4. Adaptive 64-color palette quantization (dither=NONE) for clean pixel edges.

Usage:
  python3 tools/gen_scenes.py [key ...]
If no keys are passed, processes every <key>.png found in scenes_raw.
Missing source files are skipped gracefully with a summary count.
"""
import argparse
import os
import sys

from PIL import Image, ImageFilter, ImageOps

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
DEFAULT_RAW = "/tmp/mgr/rottk1_grand/scenes_raw"
DEFAULT_OUT = os.path.join(ROOT, "assets", "scenes")
SIZE = (256, 144)
COLORS = 64


def process_scene(src_path, dst_path):
    """Convert one raw image into a 256x144, 64-color indexed PNG."""
    with Image.open(src_path) as raw:
        rgb = raw.convert("RGB")
        # Center cover-crop + LANCZOS downscale
        fitted = ImageOps.fit(
            rgb,
            SIZE,
            method=Image.Resampling.LANCZOS,
            centering=(0.5, 0.5),
        )
        # Single sharpen pass for crisp pixel-art edges
        sharp = fitted.filter(ImageFilter.SHARPEN)
        # Adaptive 64-color palette, no dithering (clean pixel boundaries)
        quant = sharp.quantize(
            colors=COLORS,
            method=Image.Quantize.MEDIANCUT,
            dither=Image.Dither.NONE,
        )
        os.makedirs(os.path.dirname(dst_path), exist_ok=True)
        quant.save(dst_path, format="PNG", optimize=True)


def list_keys(raw_dir, explicit_keys):
    if explicit_keys:
        out = []
        for k in explicit_keys:
            k = k.strip()
            if k.endswith(".png"):
                k = k[:-4]
            if k:
                out.append(k)
        return out
    if not os.path.isdir(raw_dir):
        return []
    keys = []
    for name in sorted(os.listdir(raw_dir)):
        if name.endswith(".png"):
            keys.append(name[:-4])
    return keys


def main(argv=None):
    parser = argparse.ArgumentParser(description="Convert raw scene art into 256x144 64-color PNGs")
    parser.add_argument("keys", nargs="*", help="Scene keys (default: all *.png in --raw-dir)")
    parser.add_argument("--raw-dir", default=DEFAULT_RAW, help="Input directory containing <key>.png")
    parser.add_argument("--out-dir", default=DEFAULT_OUT, help="Output directory for assets/scenes/<key>.png")
    args = parser.parse_args(argv)

    keys = list_keys(args.raw_dir, args.keys)
    ok_count = 0
    skip_count = 0
    err_count = 0

    for key in keys:
        src = os.path.join(args.raw_dir, key + ".png")
        dst = os.path.join(args.out_dir, key + ".png")
        if not os.path.isfile(src):
            print(f"SKIP {key} (missing {src})")
            skip_count += 1
            continue
        try:
            process_scene(src, dst)
            print(f"OK   {key} -> {dst}")
            ok_count += 1
        except Exception as exc:
            print(f"ERR  {key}: {exc}", file=sys.stderr)
            err_count += 1

    print(f"SUMMARY: ok={ok_count} skip={skip_count} err={err_count} total={len(keys)}")
    return 1 if err_count > 0 else 0


if __name__ == "__main__":
    raise SystemExit(main())
