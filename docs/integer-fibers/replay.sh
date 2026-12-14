#!/bin/sh
set -eu
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -f "$tmp/search" "$tmp/audit" "$tmp/records" "$tmp/cyclic"; rmdir "$tmp"' EXIT
for program in search audit
do
    "${CXX:-g++}" -std=c++17 -O2 -Wall -Wextra -pedantic -fsanitize=undefined -fno-sanitize-recover=all "$program.cpp" -o "$tmp/$program"
    "$tmp/$program" > "$tmp/records"
    "$tmp/$program" cyclic > "$tmp/cyclic"
    diff -u records.txt "$tmp/records"
    diff -u cyclic.txt "$tmp/cyclic"
done
echo "Both enumerations match both tables."
