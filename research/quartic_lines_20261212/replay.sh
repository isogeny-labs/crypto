#!/bin/sh
set -eu
if [ "$#" -ne 0 ] && [ "$#" -ne 3 ]; then
    echo "Usage: sh replay.sh [sieve-dir density-dir polarized-dir]" >&2
    exit 2
fi
if [ "$#" -eq 3 ]; then
    sieve=$(cd "$1" && pwd)
    density=$(cd "$2" && pwd)
    polarized=$(cd "$3" && pwd)
    (cd "$sieve" && sh replay.sh "$density" "$polarized")
fi
cd "$(dirname "$0")"
sha256sum -c FROZEN.sha256
sha256sum -c NATIVE.sha256
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
for program in lines boundary; do
    rustc --edition=2021 -O -D warnings -C overflow-checks=yes "$program.rs" -o "$tmp/$program"
    "$tmp/$program" > "$tmp/$program.txt"
    diff -u "$program.txt" "$tmp/$program.txt"
done
echo 'Line actions, eigenvalues, boundary boxes and exponent checks matched.'
