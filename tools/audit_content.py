#!/usr/bin/env python3
"""Audit narrative content quality across encounter_lines, novel_events, and dialogues."""

from __future__ import annotations

import argparse
import json
import pathlib
import subprocess
import sys
from collections import Counter, defaultdict

LUA_DUMP_SCRIPT = r"""
package.path = "./?.lua;./?/init.lua;" .. package.path

local function json_esc(s)
  s = tostring(s or "")
  s = s:gsub("\\", "\\\\")
       :gsub('"', '\\"')
       :gsub("\b", "\\b")
       :gsub("\f", "\\f")
       :gsub("\n", "\\n")
       :gsub("\r", "\\r")
       :gsub("\t", "\\t")
  return '"' .. s .. '"'
end

local function json_arr(t)
  local parts = {}
  for i = 1, #t do parts[i] = t[i] end
  return "[" .. table.concat(parts, ",") .. "]"
end

local function extract_lines(ev)
  local out = {}
  if type(ev) == "table" then
    if type(ev.lines) == "table" then
      for _, l in ipairs(ev.lines) do
        if type(l) == "table" and l.text then
          out[#out + 1] = tostring(l.text)
        elseif type(l) == "string" then
          out[#out + 1] = l
        end
      end
    elseif type(ev.text) == "string" then
      out[#out + 1] = ev.text
    end
  elseif type(ev) == "string" then
    out[#out + 1] = ev
  end
  return out
end

local function dump_entry(id, lines, speakers)
  local lp = {}
  for i, s in ipairs(lines) do lp[i] = json_esc(s) end
  local sp = {}
  for i, s in ipairs(speakers) do sp[i] = json_esc(s) end
  return '{"id":' .. json_esc(id) .. ',"lines":' .. json_arr(lp) .. ',"officers":' .. json_arr(sp) .. '}'
end

local out_parts = {}

-- 1. encounter_lines.lua
local el = require("data.encounter_lines")
local el_entries = {}
if type(el.PAIRS) == "table" then
  for pk, val in pairs(el.PAIRS) do
    local a, b = pk:match("^([^|]+)|([^|]+)$")
    local officers = {}
    if a then officers[#officers + 1] = a end
    if b then officers[#officers + 1] = b end
    local lines = {}
    if type(val) == "table" then
      if type(val.lines) == "table" then
        lines = extract_lines(val)
      else
        for _, item in ipairs(val) do
          if type(item) == "table" and item.text then
            lines[#lines + 1] = tostring(item.text)
          elseif type(item) == "string" then
            lines[#lines + 1] = item
          elseif type(item) == "table" and item.lines then
            for _, sub in ipairs(extract_lines(item)) do
              lines[#lines + 1] = sub
            end
          end
        end
      end
    end
    el_entries[#el_entries + 1] = dump_entry(pk, lines, officers)
  end
end
out_parts[#out_parts + 1] = '"encounter_lines":' .. json_arr(el_entries)

-- 2. novel_events.lua
local ne = require("data.novel_events")
local ne_list = ne.EVENTS or ne.LIST or ne
local ne_entries = {}
for k, ev in pairs(ne_list) do
  if type(ev) == "table" then
    local id = tostring(ev.id or k)
    local officers = {}
    local seen_o = {}
    local function add_o(n)
      if type(n) == "string" and n ~= "" and not seen_o[n] then
        seen_o[n] = true
        officers[#officers + 1] = n
      end
    end
    add_o(ev.speaker)
    add_o(ev.listener)
    if type(ev.required_generals) == "table" then
      for _, g in ipairs(ev.required_generals) do add_o(g) end
    end
    ne_entries[#ne_entries + 1] = dump_entry(id, extract_lines(ev), officers)
  end
end
out_parts[#out_parts + 1] = '"novel_events":' .. json_arr(ne_entries)

-- 3. dialogues.lua
local dl = require("data.dialogues")
local dl_entries = {}
local function walk_dlg(tbl, prefix)
  if type(tbl) ~= "table" then return end
  if type(tbl.lines) == "table" or type(tbl.text) == "string" then
    local id = tostring(tbl.id or prefix)
    local officers = {}
    local seen_o = {}
    local function add_o(n)
      if type(n) == "string" and n ~= "" and not seen_o[n] then
        seen_o[n] = true
        officers[#officers + 1] = n
      end
    end
    add_o(tbl.speaker)
    add_o(tbl.listener)
    if type(tbl.lines) == "table" then
      for _, l in ipairs(tbl.lines) do
        if type(l) == "table" then add_o(l.speaker) end
      end
    end
    dl_entries[#dl_entries + 1] = dump_entry(id, extract_lines(tbl), officers)
    return
  end
  for k, v in pairs(tbl) do
    if type(v) == "table" then
      walk_dlg(v, prefix .. "/" .. tostring(k))
    end
  end
end
walk_dlg(dl.LIST or dl.EVENTS or dl.SCENES or dl, "dlg")
out_parts[#out_parts + 1] = '"dialogues":' .. json_arr(dl_entries)

-- 4. curated officer list (from domestic_lines.FAMOUS)
local dom = require("data.domestic_lines")
local curated = {}
if type(dom.FAMOUS) == "table" then
  for name in pairs(dom.FAMOUS) do
    curated[#curated + 1] = json_esc(name)
  end
end
table.sort(curated)
out_parts[#out_parts + 1] = '"curated":' .. json_arr(curated)

io.write("{" .. table.concat(out_parts, ",") .. "}")
"""


def load_data(repo_root: pathlib.Path) -> dict:
    res = subprocess.run(
        ["luajit", "-e", LUA_DUMP_SCRIPT],
        cwd=str(repo_root),
        capture_output=True,
        text=True,
        check=True,
    )
    return json.loads(res.stdout)


def analyze(data: dict) -> dict:
    sources = ["encounter_lines", "novel_events", "dialogues"]
    per_source = {}
    all_lines_global: Counter[str] = Counter()
    line_locations: dict[str, list[tuple[str, str]]] = defaultdict(list)
    officer_counts: Counter[str] = Counter()
    curated = sorted(set(data.get("curated", [])))

    for src in sources:
        entries = data.get(src, [])
        total_lines = 0
        short_lines = []
        long_lines = []
        lt2_entries = []
        src_counter: Counter[str] = Counter()

        for ent in entries:
            eid = ent["id"]
            lines = ent.get("lines", [])
            officers = ent.get("officers", [])
            for off in officers:
                officer_counts[off] += 1

            total_lines += len(lines)
            if len(lines) < 2:
                lt2_entries.append((eid, len(lines)))

            for txt in lines:
                norm = txt.strip()
                src_counter[norm] += 1
                all_lines_global[norm] += 1
                line_locations[norm].append((src, eid))
                char_len = len(norm)
                if char_len < 6:
                    short_lines.append((eid, char_len, norm))
                elif char_len > 120:
                    long_lines.append((eid, char_len, norm[:80] + "..."))

        exact_dups = [(t, c) for t, c in src_counter.items() if c > 1 and t != ""]
        exact_dups.sort(key=lambda x: (-x[1], x[0]))

        per_source[src] = {
            "entries": len(entries),
            "lines": total_lines,
            "exact_dups": exact_dups,
            "short_lines": short_lines,
            "long_lines": long_lines,
            "lt2_entries": lt2_entries,
        }

    cross_dups = [
        (t, c, line_locations[t])
        for t, c in all_lines_global.items()
        if c > 1 and t != ""
    ]
    cross_dups.sort(key=lambda x: (-x[1], x[0]))

    zero_cov = [o for o in curated if officer_counts[o] == 0]
    low_cov = sorted([(o, officer_counts[o]) for o in curated if officer_counts[o] < 10], key=lambda x: (x[1], x[0]))
    min_cov = min((officer_counts[o] for o in curated), default=0)
    max_cov = max((officer_counts[o] for o in curated), default=0)
    avg_cov = (sum(officer_counts[o] for o in curated) / len(curated)) if curated else 0.0

    return {
        "per_source": per_source,
        "cross_dups": cross_dups,
        "curated_count": len(curated),
        "zero_cov": zero_cov,
        "low_cov": low_cov,
        "min_cov": min_cov,
        "max_cov": max_cov,
        "avg_cov": avg_cov,
    }


def render_markdown(report: dict) -> str:
    lines: list[str] = []
    ps = report["per_source"]
    total_entries = sum(ps[s]["entries"] for s in ps)
    total_lines = sum(ps[s]["lines"] for s in ps)
    total_dups = len(report["cross_dups"])

    lines.append("# ROTK-1 Content Quality Audit")
    lines.append("")
    lines.append("## Summary")
    lines.append("")
    lines.append(f"- Total entries: **{total_entries:,}**")
    lines.append(f"- Total lines: **{total_lines:,}**")
    lines.append(f"- Exact duplicate lines (global): **{total_dups}**")
    lines.append(
        f"- Curated officers: **{report['curated_count']}** (zero-coverage gaps: **{len(report['zero_cov'])}**, "
        f"min: **{report['min_cov']}**, avg: **{report['avg_cov']:.1f}**, max: **{report['max_cov']}**)"
    )
    lines.append("")
    lines.append("| Source | Entries | Lines | Exact Dups | `< 6` chars | `> 120` chars | `< 2` lines |")
    lines.append("| --- | ---: | ---: | ---: | ---: | ---: | ---: |")
    for src in ["encounter_lines", "novel_events", "dialogues"]:
        d = ps[src]
        lines.append(
            f"| `data/{src}.lua` | {d['entries']:,} | {d['lines']:,} | {len(d['exact_dups'])} "
            f"| {len(d['short_lines'])} | {len(d['long_lines'])} | {len(d['lt2_entries'])} |"
        )
    lines.append("")

    if report["cross_dups"]:
        lines.append("## Exact Duplicate Lines (Top 25)")
        lines.append("")
        lines.append("| Count | Sample Locations | Text |")
        lines.append("| ---: | --- | --- |")
        for txt, cnt, locs in report["cross_dups"][:25]:
            loc_str = ", ".join(f"{s}:{eid}" for s, eid in locs[:3])
            safe_txt = txt.replace("|", "\\|")
            lines.append(f"| {cnt} | `{loc_str}` | {safe_txt[:80]} |")
        lines.append("")
    else:
        lines.append("## Exact Duplicate Lines")
        lines.append("")
        lines.append("- None found (`0` exact duplicates across all 3 data files).")
        lines.append("")

    for src in ["encounter_lines", "novel_events", "dialogues"]:
        d = ps[src]
        if d["short_lines"]:
            lines.append(f"### Short Lines (`< 6` chars) in `data/{src}.lua` ({len(d['short_lines'])})")
            for eid, ln, txt in d["short_lines"][:15]:
                lines.append(f"- `{eid}` ({ln} chars): `{txt}`")
            lines.append("")
        if d["long_lines"]:
            lines.append(f"### Long Lines (`> 120` chars) in `data/{src}.lua` ({len(d['long_lines'])})")
            for eid, ln, txt in d["long_lines"][:15]:
                lines.append(f"- `{eid}` ({ln} chars): `{txt}`")
            lines.append("")
        if d["lt2_entries"]:
            lines.append(f"### Entries with `< 2` Lines in `data/{src}.lua` ({len(d['lt2_entries'])})")
            for eid, ln in d["lt2_entries"][:15]:
                lines.append(f"- `{eid}` ({ln} line)")
            lines.append("")

    lines.append("## Per-Officer Coverage Gaps")
    lines.append("")
    if report["zero_cov"]:
        lines.append(f"- Zero coverage ({len(report['zero_cov'])}): " + ", ".join(report["zero_cov"]))
    else:
        lines.append("- Zero coverage gaps: **0** (all curated officers appear in narrative content).")
    if report["low_cov"]:
        lines.append(f"- Officers with `< 10` appearances ({len(report['low_cov'])}):")
        for name, cnt in report["low_cov"][:25]:
            lines.append(f"  - {name}: {cnt}")
    else:
        lines.append("- Officers with `< 10` appearances: **0**.")
    lines.append("")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description="Audit ROTK-1 narrative content quality.")
    parser.add_argument("--root", default=".", help="Repository root directory")
    parser.add_argument("--out", default="docs/content-quality.md", help="Output markdown report path")
    args = parser.parse_args()

    repo_root = pathlib.Path(args.root).resolve()
    data = load_data(repo_root)
    report = analyze(data)
    md = render_markdown(report)

    out_path = repo_root / args.out
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(md, encoding="utf-8")

    print(md)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
