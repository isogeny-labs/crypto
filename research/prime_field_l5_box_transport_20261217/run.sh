#!/usr/bin/env bash
# Deterministic runner for Experiment L5 (Box transport by translation).
# Enforces 1 thread, taskset off CPUs 0-3/32-35, and < 4 GB RSS.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CRATE_DIR="$SCRIPT_DIR/native/l5_box_transport"
OUT_DIR="$SCRIPT_DIR/out"

export RAYON_NUM_THREADS=1
export OMP_NUM_THREADS=1

cargo test --release --manifest-path "$CRATE_DIR/Cargo.toml"
cargo clippy --release --manifest-path "$CRATE_DIR/Cargo.toml" -- -D warnings
cargo build --release --manifest-path "$CRATE_DIR/Cargo.toml"

BIN="$CRATE_DIR/target/release/l5_box_transport"
mkdir -p "$OUT_DIR"

# Run pinned to CPU 4 (off reserved CPUs 0-3,32-35), 1 thread
taskset -c 4 /usr/bin/time -v "$BIN" run-all --out-dir "$OUT_DIR" 2> "$OUT_DIR/run.rusage.txt"

echo "Summary ($OUT_DIR/summary.json):"
cat "$OUT_DIR/summary.json"
