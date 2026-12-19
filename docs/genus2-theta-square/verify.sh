#!/bin/bash
set -eu
root=${1:?Set MATHLIB_PARENT to your Lake packages directory}
export LEAN_PATH=$(printf '%s:' "$root"/*/.lake/build/lib/lean)
lean +leanprover/lean4:v4.35.0 ThetaSquare.lean
