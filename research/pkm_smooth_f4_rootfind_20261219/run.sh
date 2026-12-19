#!/usr/bin/env bash
# Reproduce the smoother-auxiliary-curve F4 + rootfind rows.
set -euo pipefail
HERE="$(cd -- "$(dirname -- "$0")" && pwd -P)"
BIN="${BIN:-$HERE/../../target/release/examples/pkm_smooth_f4_rootfind}"
OUT="$HERE/data/rows.jsonl"
mkdir -p "$HERE/data"
: > "$OUT"
for DEG in \
  "2,2,2,2,2,2,2,2,2,2" \
  "2,2,3,3,3,3,3" \
  "2,2,2,5,5,5" \
  "3,7,7,7" \
  "3,3,11,11" \
  "7,11,13"; do
  echo "== degrees $DEG" >&2
  "$BIN" "$DEG" 777777 24 120 16 1 >> "$OUT"
done
echo "wrote $OUT" >&2
