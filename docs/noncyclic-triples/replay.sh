#!/bin/sh
set -eu
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -f "$tmp/census" "$tmp/audit" "$tmp/results" "$tmp/full" "$tmp/normalized"; rmdir "$tmp"' EXIT
for program in census audit
do
    "${CXX:-g++}" -std=c++17 -O2 -Wall -Wextra -pedantic -fsanitize=undefined -fno-sanitize-recover=all "$program.cpp" -o "$tmp/$program"
done
"$tmp/census" < cases.txt > "$tmp/results"
"$tmp/audit" < cases.txt > "$tmp/full"
diff -u results.txt "$tmp/results"
awk '$2=="excluded" {$3=($3+1)/2} {print}' "$tmp/full" > "$tmp/normalized"
diff -u "$tmp/results" "$tmp/normalized"
awk '$2=="excluded" {n+=$3} $2=="ranks" {w++} END {print n,"nonempty alphabets checked,",w,"witnesses confirmed"}' "$tmp/full"
