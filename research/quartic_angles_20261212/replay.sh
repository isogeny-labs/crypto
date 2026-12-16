#!/bin/sh
set -eu
if [ "$#" -ne 0 ] && [ "$#" -ne 5 ]; then
    echo 'Usage: sh replay.sh [tilt-dir lines-dir sieve-dir density-dir polarized-dir]' >&2
    exit 2
fi
if [ "$#" -eq 5 ]; then
    tilt=$(cd "$1" && pwd)
    shift
    sh "$tilt/replay.sh" "$@"
fi
cd "$(dirname "$0")"
sha256sum -c FROZEN.sha256
sha256sum -c WIDE.sha256
sha256sum -c NATIVE.sha256
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
for program in weyl walls ledger; do
    rustc --edition=2021 -O -D warnings -C overflow-checks=yes "$program.rs" -o "$tmp/$program"
    "$tmp/$program" > "$tmp/$program.txt"
    diff -u "$program.txt" "$tmp/$program.txt"
done
echo 'Character, angular, weighted moment and exponent checks matched.'
