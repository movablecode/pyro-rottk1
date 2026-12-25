#!/usr/bin/env python3
"""Audit scene illustration coverage across prompts, raw images, PNG assets, and Lua mapping.

Checks:
  - Prompt keys in /tmp/mgr/rottk1_grand/scene_prompts.txt
  - Raw AI PNGs in /tmp/mgr/rottk1_grand/scenes_raw/<key>.png
  - Converted 256x144 assets in assets/scenes/<key>.png
  - Mapped target scene keys in data/scene_art.lua
  - Any asset key not mapped in data/scene_art.lua
  - Any mapped key with no PNG asset on disk
"""
import argparse
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
DEFAULT_PROMPTS = "/tmp/mgr/rottk1_grand/scene_prompts.txt"
DEFAULT_RAW = "/tmp/mgr/rottk1_grand/scenes_raw"
DEFAULT_ASSETS = os.path.join(ROOT, "assets", "scenes")
DEFAULT_MAP = os.path.join(ROOT, "data", "scene_art.lua")


def read_prompt_keys(path):
    keys = []
    if not os.path.isfile(path):
        return keys
    with open(path, encoding="utf-8") as fh:
        for line in fh:
            s = line.strip()
            if not s or s.startswith("#") or "|" not in s:
                continue
            key = s.split("|", 1)[0].strip()
            if key:
                keys.append(key)
    return keys


def list_png_keys(directory):
    if not os.path.isdir(directory):
        return set()
    return {
        name[:-4]
        for name in os.listdir(directory)
        if name.endswith(".png") and os.path.isfile(os.path.join(directory, name))
    }


def read_mapped_keys(path):
    mapped = set()
    event_count = 0
    counts = {
        "M.SCENES": 0,
        "M.PAIR_SCENES": 0,
        "M.DOMESTIC_SCENES": 0,
        "M.EMERGENT_SCENES": 0,
        "M.TITLES": 0,
        "M.BLURBS": 0,
    }
    if not os.path.isfile(path):
        return mapped, event_count, counts
    sec_pat = re.compile(r'^(M\.[A-Z_]+)\s*=\s*\{')
    pat = re.compile(r'\["[^"]+"\]\s*=\s*"([^"]+)"')
    section = None
    with open(path, encoding="utf-8") as fh:
        for line in fh:
            s = line.strip()
            if s.startswith("--"):
                continue
            sm = sec_pat.match(s)
            if sm:
                section = sm.group(1)
                continue
            if section and s == "}":
                section = None
                continue
            if not section:
                continue
            m = pat.search(s)
            if not m:
                continue
            if section in counts:
                counts[section] += 1
            if section not in ("M.TITLES", "M.BLURBS"):
                event_count += 1
                mapped.add(m.group(1))
    return mapped, event_count, counts


def main(argv=None):
    parser = argparse.ArgumentParser(description="Audit ROTTK-1 scene art pipeline coverage")
    parser.add_argument("--prompts", default=DEFAULT_PROMPTS)
    parser.add_argument("--raw-dir", default=DEFAULT_RAW)
    parser.add_argument("--assets-dir", default=DEFAULT_ASSETS)
    parser.add_argument("--map-file", default=DEFAULT_MAP)
    args = parser.parse_args(argv)

    prompt_keys = read_prompt_keys(args.prompts)
    prompt_set = set(prompt_keys)
    raw_keys = list_png_keys(args.raw_dir)
    asset_keys = list_png_keys(args.assets_dir)
    mapped_keys, event_count, counts = read_mapped_keys(args.map_file)

    unmapped_assets = sorted(asset_keys - mapped_keys)
    missing_assets_for_mapped = sorted(mapped_keys - asset_keys)
    missing_raw_for_prompts = sorted(prompt_set - raw_keys)
    missing_assets_for_prompts = sorted(prompt_set - asset_keys)

    print(f"Prompt keys total:         {len(prompt_keys)}")
    print(f"Raw PNGs present:          {len(raw_keys)} (in prompt list: {len(raw_keys & prompt_set)})")
    print(f"Asset PNGs present:        {len(asset_keys)} (in prompt list: {len(asset_keys & prompt_set)})")
    print(
        f"Mapped scene keys:         {len(mapped_keys)} (across {event_count} mappings: "
        f"novel={counts['M.SCENES']}, pair={counts['M.PAIR_SCENES']}, "
        f"dom={counts['M.DOMESTIC_SCENES']}, emg={counts['M.EMERGENT_SCENES']}, "
        f"titles={counts['M.TITLES']})"
    )
    print(f"Assets NOT mapped:         {len(unmapped_assets)}")
    if unmapped_assets:
        print("  -> " + ", ".join(unmapped_assets))
    print(f"Mapped keys NO asset:      {len(missing_assets_for_mapped)}")
    if missing_assets_for_mapped:
        print("  -> " + ", ".join(missing_assets_for_mapped))
    print(f"Prompts missing raw PNG:   {len(missing_raw_for_prompts)}")
    print(f"Prompts missing asset PNG: {len(missing_assets_for_prompts)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
