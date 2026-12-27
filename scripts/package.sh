#!/usr/bin/env bash
# ROTTK-1 release packager — THE ONLY sanctioned way to build dist tarballs.
# Rules enforced here (do not improvise with `git archive HEAD` or `git add -A`):
#   - EXCLUDES dist/ (old tarballs are tracked; archiving HEAD ships them all = GB-scale)
#   - EXCLUDES assets/portraits_src/ (high-res originals, never ship)
#   - Packages exactly the tracked file list (git ls-files, core.quotePath=false)
set -euo pipefail
cd "$(dirname "$0")/.."
if [ -f VERSION ]; then
  VER="$(cat VERSION)"
else
  VER="$(sed -n 's/^[[:space:]]*version:[[:space:]]*"\([^"]*\)".*/\1/p' pyro-plugin.moon | head -n1)"
fi
OUT="dist/rottk-1-${VER}.tar.gz"
TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT
git -c core.quotePath=false ls-files -z | grep -zv '^dist/' | grep -zv 'portraits_src' | grep -zv 'scenes_src' > "$TMP"
tar czf "$OUT" --null -T "$TMP" --transform 's,^,rottk1/,'
echo "$OUT  $(stat -c%s "$OUT") bytes"
tar tzf "$OUT" | wc -l | xargs echo "entries:"
SRC_COUNT="$(tar tzf "$OUT" | grep -cE 'portraits_src|scenes_src' || true)"
echo "portraits_src|scenes_src (must be 0): ${SRC_COUNT}"
if [ "${SRC_COUNT}" -ne 0 ]; then exit 1; fi
sha256sum "$OUT"
