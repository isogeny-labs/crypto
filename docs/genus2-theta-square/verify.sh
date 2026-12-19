#!/bin/bash
set -euo pipefail
root=${1:?Pass the Lake packages directory}
cd "$(dirname "$0")"
build=$(mktemp -d)
modules=(Vertical ProjectiveCurve Pairs Representatives Sections Tangents Infinity
         Sheaf Degree Frames Comparison Incidence Support Rigidity Descent
         LocalLines Glue Presentation Coordinates AffineFunctions Ringed CurveSpace
         Centers Reciprocal Generators Boundary Overlap CurveScheme)
cleanup() {
  for module in "${modules[@]}"; do
    rm -f "$build/$module.olean"
  done
  rmdir "$build"
}
trap cleanup EXIT
export LEAN_PATH="$build:$(printf '%s:' "$root"/*/.lake/build/lib/lean)"
for module in "${modules[@]}"; do
  lean +leanprover/lean4:v4.35.0 -o "$build/$module.olean" "$module.lean"
done
lean +leanprover/lean4:v4.35.0 ThetaSquare.lean
