#!/usr/bin/env bash
# Refreshes maps/ from a tactics-suite checkout, after the suite's map images
# change (scripts/import-maps.mjs there renders them):
#
#   scripts/sync-maps.sh <tactics-suite dir>
#
# Copies seed/maps/maps.json without its archived entries (the renderer only
# uses live maps) and the images those entries name.
set -euo pipefail
if [ $# -ne 1 ]; then
  sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'
  exit 2
fi
SRC="$1/seed/maps"
DST="$(cd "$(dirname "$0")/.." && pwd)/maps"
[ -f "$SRC/maps.json" ] || { echo "no $SRC/maps.json" >&2; exit 1; }
rm -rf "$DST/assets" && mkdir -p "$DST/assets"
python3 -I - "$SRC" "$DST" <<'PY'
import json, shutil, sys
src, dst = sys.argv[1], sys.argv[2]
with open(f"{src}/maps.json", encoding="utf-8") as f:
    live = [m for m in json.load(f) if not m.get("archived")]
for m in live:
    shutil.copy2(f"{src}/assets/{m['file']}", f"{dst}/assets/{m['file']}")
with open(f"{dst}/maps.json", "w", encoding="utf-8") as f:
    json.dump(live, f, indent=2, ensure_ascii=False)
    f.write("\n")
print(f"{len(live)} maps in {dst}")
PY
