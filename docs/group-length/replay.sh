#!/bin/sh
set -eu
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
for name in census audit
do
    "${CXX:-g++}" -std=c++17 -O3 -Wall -Wextra -pedantic -fsanitize=undefined -fno-sanitize-recover=all "$name.cpp" -o "$tmp/$name"
done
"$tmp/census" < witnesses.txt > "$tmp/out"
"$tmp/audit" >> "$tmp/out"
diff -u results.txt "$tmp/out"
