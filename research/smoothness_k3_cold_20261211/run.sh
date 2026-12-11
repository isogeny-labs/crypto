#!/usr/bin/env bash
# Launch a frozen cold-solver arm with an existing native build and solver install.
set -euo pipefail
if [ "$#" -ne 3 ]; then
  printf 'usage: %s ARM ABSOLUTE_OUTPUT_DIR ABSOLUTE_SURFACE_SECTIONS_BINARY\n' "$0" >&2
  exit 2
fi
arm=$1
out=$2
binary=$3
study=$(cd -- "$(dirname -- "$0")" && pwd)
msolve=${MSOLVE:-msolve}
singular=${SINGULAR:-Singular}
mkdir -p -- "$out"
fixture=$study/positive.tsv
limit=180
threads=1
linalg=2
chart=0
export_needed=0
case $arm in
  direct)
    "$binary" --k3-cold direct "$fixture" > "$out/$arm.in" ;;
  chart10|chart11|chart12)
    chart=${arm#chart}
    export_needed=1
    "$binary" --k3-cold chart "$fixture" "$chart" msolve > "$out/$arm.sing"
    ;;
  partial5)
    chart=105
    export_needed=1
    limit=240
    linalg=1
    "$binary" --k3-cold partial "$fixture" 5 > "$out/$arm.sing"
    ;;
  primitive-positive|primitive-outside)
    if [ "$arm" = primitive-outside ]; then fixture=$study/outside.tsv; fi
    threads=2
    linalg=1
    "$binary" --k3-cold saturated "$fixture" > "$out/$arm.in"
    ;;
  *) printf 'unknown arm: %s\n' "$arm" >&2; exit 2 ;;
esac
if [ "$export_needed" -eq 1 ]; then
  timeout -k 5 180 bash -c 'ulimit -v 6291456; exec "$@"' launcher \
    "$singular" -q "$out/$arm.sing" > "$out/$arm.export" 2> "$out/$arm.export.log"
  if rg -q '^//.*[Ee]rror|^ *\? ' "$out/$arm.export"; then
    printf 'Singular export failed\n' >&2
    exit 2
  fi
  sed '/^\/\//d' "$out/$arm.export" > "$out/$arm.in"
fi
sha256sum "$out/$arm.in" > "$out/$arm.sha256"
TIMEFORMAT='elapsed %R user %U system %S'
status=0
{ time timeout -k 5 "$limit" bash -c 'ulimit -v 6291456; exec "$@"' launcher \
  "$msolve" -f "$out/$arm.in" -o "$out/$arm.out" -t "$threads" -v 2 -c 1 -l "$linalg" \
  > "$out/$arm.log" 2>&1; } 2> "$out/$arm.time" || status=$?
printf '%s\n' "$status" > "$out/$arm.status"
if [ "$status" -eq 0 ] && [ -s "$out/$arm.out" ]; then
  "$binary" --k3-cold rur "$fixture" "$chart" "$out/$arm.out" > "$out/$arm.replay.json"
fi
