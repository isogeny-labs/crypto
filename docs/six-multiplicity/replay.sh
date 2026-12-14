#!/bin/sh
set -eu
cd "$(dirname "$0")"
export LC_ALL=C
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
compile() {
    "${CXX:-g++}" -std=c++17 -Wall -Wextra -pedantic -O3 -fsanitize=undefined -fno-sanitize-recover=all "$@"
}
compile overlap.cpp -o "$tmp/overlap"
"$tmp/overlap" < patterns.txt > "$tmp/signatures"
diff -u overlaps.txt "$tmp/signatures"
compile count.cpp -lgmpxx -lgmp -o "$tmp/count"
compile direct.cpp -o "$tmp/direct"
"$tmp/count" > "$tmp/out"
diff -u results.txt "$tmp/out"
tail -n +2 "$tmp/out" | sort > "$tmp/formula"
"$tmp/direct" > "$tmp/raw"
sort "$tmp/raw" > "$tmp/observed"
diff -u "$tmp/formula" "$tmp/observed"
head -1 "$tmp/out"
wc -l < "$tmp/observed"
