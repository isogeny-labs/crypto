#!/bin/bash
set -euo pipefail
root=${1:?Pass the Lake packages directory}
cd "$(dirname "$0")"
build=$(mktemp -d)
trap 'rm -f "$build"/{Vertical,ProjectiveCurve,Pairs,Representatives,Sections,Tangents,Infinity,Sheaf,Degree,Frames,Comparison,Incidence,Support,Rigidity,Descent,LocalLines,Glue,Presentation,Coordinates}.olean; rmdir "$build"' EXIT
export LEAN_PATH="$build:$(printf '%s:' "$root"/*/.lake/build/lib/lean)"
for module in Vertical ProjectiveCurve Pairs Representatives Sections Tangents Infinity Sheaf Degree Frames Comparison Incidence Support Rigidity Descent LocalLines Glue Presentation Coordinates; do
  lean +leanprover/lean4:v4.35.0 -o "$build/$module.olean" "$module.lean"
done
lean +leanprover/lean4:v4.35.0 ThetaSquare.lean
