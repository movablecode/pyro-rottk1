#!/usr/bin/env bash
# ROTTK-1 release packager — THE ONLY sanctioned way to build dist tarballs.
# Rules enforced here (do not improvise with `git archive HEAD` or `git add -A`):
#   - EXCLUDES dist/ (old tarballs are tracked; archiving HEAD ships them all = GB-scale)
#   - EXCLUDES assets/portraits_src/ (high-res originals, never ship)
#   - Packages exactly the tracked file list (git ls-files, core.quotePath=false)
set -euo pipefail
cd "$(dirname "$0")/.."
VER="$(cat VERSION)"
OUT="dist/rottk-1-${VER}.tar.gz"
TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT
git -c core.quotePath=false ls-files -z | grep -zv '^dist/' | grep -zv 'portraits_src' > "$TMP"
tar czf "$OUT" --null -T "$TMP" --transform 's,^,rottk1/,'
echo "$OUT  $(stat -c%s "$OUT") bytes"
tar tzf "$OUT" | wc -l | xargs echo "entries:"
tar tzf "$OUT" | grep -c portraits_src | xargs echo "portraits_src (must be 0):"
sha256sum "$OUT"
