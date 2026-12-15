#!/bin/sh
set -eu
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
"${CXX:-g++}" -std=c++17 -Wall -Wextra -pedantic -O3 -fsanitize=undefined -fno-sanitize-recover=all certify.cpp -lgmpxx -lgmp -o "$tmp/certify"
"$tmp/certify" > "$tmp/results.txt"
diff -u results.txt "$tmp/results.txt"
cat "$tmp/results.txt"
