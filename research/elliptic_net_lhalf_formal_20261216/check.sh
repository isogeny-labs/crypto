#!/usr/bin/env bash
# Reproducible lightweight Lean check for extension/formal.
#
# Uses the locally cached Lean 4.31.0 + Mathlib
# (keyai-lean-verification/repo/.lake/packages) and stages:
#   - upstream LocalTape.lean / RateSqrtTwelve.lean / ECIdentity/{Rate,Telescope}.lean
#     from upstream/kzoacn-math and upstream/kzoacn-lean
#   - the extension's four compiled modules
# No full 508-module build is attempted.  The two compatibility edits applied
# to upstream Rate.lean and LocalTape.lean are recorded in
# patches/upstream-4.31-compat.patch and needed only because the available
# cache is Lean 4.31 rather than the archived 4.30.0-rc2.
set -euo pipefail

FORMAL="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$FORMAL/../.." && pwd)"
UP_MATH="$ROOT/upstream/kzoacn-math"
UP_LEAN="$ROOT/upstream/kzoacn-lean"

LEAN_BIN="${LEAN_BIN:-$HOME/.elan/toolchains/leanprover--lean4---v4.31.0/bin/lean}"
PACKAGES="${PACKAGES:-/home/adamburan/work/keyai-lean-verification/repo/.lake/packages}"
LOGDIR="${LOGDIR:-$FORMAL/results}"
BUILD="${BUILD_DIR:-$(mktemp -d /tmp/ecdlp-formal-check-XXXXXX)}"
mkdir -p "$LOGDIR"
trap 'if [ -z "${BUILD_DIR:-}" ]; then rm -rf "$BUILD"; fi' EXIT

LIBS="$(for p in "$PACKAGES"/*; do
  [ -d "$p/.lake/build/lib/lean" ] && printf '%s:' "$p/.lake/build/lib/lean"
done)"
LIBS="${LIBS%:}"
export LEAN_PATH="$BUILD:$LIBS"
export LEAN_NUM_THREADS=1

mkdir -p "$BUILD/ECIdentity"
cp "$UP_MATH/lean/ec-dlog-sqrt12/LocalTape.lean" "$BUILD/LocalTape.lean"
cp "$UP_MATH/lean/ec-dlog-sqrt12/RateSqrtTwelve.lean" "$BUILD/RateSqrtTwelve.lean"
cp "$UP_MATH/lean/ec-dlog-sqrt12/ECIdentity/Rate.lean" "$BUILD/ECIdentity/Rate.lean"
cp "$UP_LEAN/lean/ec-dlog-lean/formal/ECIdentity/Telescope.lean" "$BUILD/ECIdentity/Telescope.lean"
cp "$FORMAL"/lean/{ExplicitSpec,SphereBridge,GateSupport,ShellWeights}.lean "$BUILD/"

python3 - "$BUILD" <<'PY'
from pathlib import Path
import sys
b = Path(sys.argv[1])
rate = b / "ECIdentity/Rate.lean"
s = rate.read_text()
old = "theorem dim_tuning : Tuning dim 1 := by\n  simpa only [one_mul, dim] using (ceiling_tuning (by norm_num : (0 : ℝ) < 1))"
new = "theorem dim_tuning : Tuning dim 1 := by\n  unfold dim\n  simpa only [one_mul] using (ceiling_tuning (by norm_num : (0 : ℝ) < 1))"
assert old in s
rate.write_text(s.replace(old, new))
lt = b / "LocalTape.lean"
s = lt.read_text()
old = "he hw (by dsimp; omega) home rfl (buffer_inside q u l L' R' L R) rfl"
new = "he hw (by constructor <;> omega) home rfl (buffer_inside q u l L' R' L R) rfl"
assert old in s
lt.write_text(s.replace(old, new))
PY

echo "Lean: $LEAN_BIN"
"$LEAN_BIN" --version | tee "$LOGDIR/version.txt"
echo "LEAN_PATH=$LEAN_PATH"

for stem in \
  ECIdentity/Rate ECIdentity/Telescope LocalTape RateSqrtTwelve \
  ExplicitSpec GateSupport SphereBridge ShellWeights
do
  log="$LOGDIR/$(basename "$stem").log"
  echo "== $stem"
  "$LEAN_BIN" -DwarningAsError=true -o "$BUILD/$stem.olean" "$BUILD/$stem.lean" \
    > "$log" 2>&1 || { cat "$log"; exit 1; }
  cat "$log"
  python3 - "$log" <<'PY'
from pathlib import Path
import re, sys
allowed = {"propext", "Classical.choice", "Quot.sound"}
text = Path(sys.argv[1]).read_text()
for m in re.finditer(r"'([\w.]+)' depends on axioms:\s*\[([^\]]*)\]", text):
    bad = {x.strip() for x in m.group(2).split(",") if x.strip()} - allowed
    if bad:
        raise SystemExit(f"Unexpected axioms for {m.group(1)}: {sorted(bad)}")
PY
done

echo "PASS: staged 4.31 compatibility check; all module logs in $LOGDIR"
