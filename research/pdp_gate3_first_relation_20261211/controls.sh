#!/usr/bin/env bash
# Deterministic development controls only: no solver panel or timing comparison.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
OUT="${1:?usage: controls.sh OUTPUT_DIRECTORY}"
BIN="${2:-$ROOT/target/debug/examples/pdp_gate3}"
mkdir -p "$OUT"
cd "$ROOT"
export CARGO_BUILD_JOBS="${CARGO_BUILD_JOBS:-1}"
export CARGO_INCREMENTAL=0
export CARGO_PROFILE_DEV_DEBUG=0
cargo test --no-default-features --example pdp_gate3 --example pdp_gate3_first --example pdp_gate3_analyze
cargo build --no-default-features --example pdp_gate3 --example pdp_gate3_first --example pdp_gate3_analyze
for p in 769 12289; do
  for t in 2 3; do
    for label in plantG plantC plantI k1; do
      if "$BIN" plan "$p" 3 "$t" | grep -qx "$label"; then
        "$BIN" census "$p" "$t" "$label" "$OUT/census-p${p}-t${t}-${label}.json"
      else
        printf '{"schema":"pdp-gate3/census-control-skipped/v1","p":%s,"t":%s,"label":"%s","reason":"planted chart does not exist in this cell"}\n' \
          "$p" "$t" "$label" > "$OUT/census-p${p}-t${t}-${label}.json"
      fi
    done
  done
done
sha256sum "$OUT"/*.json > "$OUT/SHA256SUMS"
echo "controls complete: $OUT"
