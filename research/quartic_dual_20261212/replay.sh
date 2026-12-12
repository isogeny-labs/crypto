#!/bin/sh
set -eu
if [ "$#" -ne 0 ] && [ "$#" -ne 32 ]; then
    echo 'Usage: sh replay.sh [heat-dir tangents-dir contact-dir wall-dir strips-dir ranks-dir unfold-dir axis-dir mixing-dir stress-dir flux-dir average-dir endpoint-dir extreme-dir eight-dir angular-dir siegel-dir middle-dir inertia-dir faces-dir lefschetz-dir torelli-dir rotations-dir flags-dir selberg-dir residue-dir angles-dir tilt-dir lines-dir sieve-dir density-dir polarized-dir]' >&2
    exit 2
fi
if [ "$#" -eq 32 ]; then
    heat=$(cd "$1" && pwd)
    shift
    sh "$heat/replay.sh" "$@"
fi
cd "$(dirname "$0")"
sha256sum -c FROZEN.sha256
sha256sum -c NATIVE.sha256
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
for program in dual rows signs kernel scales; do
    rustc --edition=2021 -O -D warnings -C overflow-checks=yes "$program.rs" -o "$tmp/$program"
    "$tmp/$program" > "$tmp/$program.txt"
    diff -u "$program.txt" "$tmp/$program.txt"
done
echo 'Dual, moving rows, signs, kernel and scale checks matched.'
