#!/usr/bin/env bash
# Frozen counted-work panel. Run only inside the admitted EKS/isolation payload.
set -euo pipefail
if [[ "${PDP_GATE3_EKS:-0}" != 1 ]]; then
  echo "refusing unisolated local performance comparison (set PDP_GATE3_EKS=1 only in the admitted payload)" >&2
  exit 2
fi
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
OUT="${1:?usage: panel.sh OUTPUT_DIRECTORY [FIRST_BINARY] [ANALYZE_BINARY]}"
FIRST="${2:-$ROOT/target/release/examples/pdp_gate3_first}"
ANALYZE="${3:-$ROOT/target/release/examples/pdp_gate3_analyze}"
mkdir -p "$OUT"
for p in 769 12289; do
  for t in 2 3 4 5; do
    for arm in old rcb; do
      for k in 1 2 3 4 5 6 7 8; do
        "$FIRST" first "$p" "$t" "$arm" "k${k}" \
          "$OUT/first-p${p}-t${t}-${arm}-k${k}.json"
      done
    done
  done
done
"$ANALYZE" "$OUT" "$OUT/summary.json" "$OUT/first-relation.svg"
sha256sum "$OUT"/*.json "$OUT"/*.svg > "$OUT/SHA256SUMS"
echo "panel complete: $OUT"
