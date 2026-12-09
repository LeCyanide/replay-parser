#!/usr/bin/env bash
# Assembles a wows-render data directory for one game build, on a machine
# with the game installed:
#
#   scripts/build-data.sh <game dir> <out dir> [version key]
#
#   <game dir>     the World of Warships install (holds bin/ and res_packages/)
#   <out dir>      the data directory to create or update
#   [version key]  e.g. 15_10_0: name the entry after the version so it serves
#                  every regional build of it (default: the build number)
#
# Map images come from this repo's maps/ (scripts/sync-maps.sh refreshes it).
# Run it after every game patch; keep older versions' entries for old replays.
# The game files it writes belong to Wargaming: keep the data directory private.
set -euo pipefail
if [ $# -lt 2 ] || [ $# -gt 3 ]; then
  sed -n '2,14p' "$0" | sed 's/^# \{0,1\}//'
  exit 2
fi
GAME=$1 OUT=$2 KEY=${3:-}
# The old form took the suite's seed/maps second: refuse it rather than write there.
case "$KEY" in ''|[0-9]*) ;; *) echo "version key must look like 15_10_0 (the maps argument is gone)" >&2; exit 2;; esac
[ ! -f "$OUT/maps.json" ] || { echo "$OUT looks like a maps directory; usage: build-data.sh <game dir> <out dir> [key]" >&2; exit 2; }
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
MAPS="$ROOT/maps"
DUMP="$ROOT/target/release/replay-dump"
[ -x "$DUMP" ] || cargo build --release --manifest-path "$ROOT/Cargo.toml" --bin replay-dump
BUILD=$(ls "$GAME/bin" | grep -E '^[0-9]+$' | sort -n | tail -1)
[ -n "$BUILD" ] || { echo "no builds under $GAME/bin" >&2; exit 1; }
mkdir -p "$OUT"
"$DUMP" datapack "$GAME" "$OUT" "$BUILD" ${KEY:+"$KEY"}
# Map images and sizes, replacing the previous set.
rm -rf "$OUT/maps" && mkdir -p "$OUT/maps"
cp -R "$MAPS/maps.json" "$MAPS/assets" "$OUT/maps/"
echo "data for build $BUILD${KEY:+ ($KEY)} in $OUT"
ls "$OUT/defs"
