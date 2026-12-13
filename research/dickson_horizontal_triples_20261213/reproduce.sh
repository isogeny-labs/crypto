#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
export LC_ALL=C
sha256sum -c protocol.sha256
mkdir -p data
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
awk -f audit.awk sources/SUMMARY.md >data/archive.txt
for file in bounds fibres coverage; do
 opt=-O2; if [ "$file" = coverage ]; then opt=-O3; fi
 c++ -std=c++17 -Wall -Wextra -Werror "$opt" "$file.cpp" -o "$tmp/$file"
done
"$tmp/fibres" >data/fibres.csv 2>data/fields.csv
"$tmp/fibres" >"$tmp/repeat" 2>"$tmp/fields"
cmp data/fibres.csv "$tmp/repeat"; cmp data/fields.csv "$tmp/fields"
"$tmp/bounds" >data/bounds.csv
"$tmp/coverage" 20261213 >data/coverage.csv
"$tmp/coverage" 20261213 >"$tmp/repeat"
cmp data/coverage.csv "$tmp/repeat"
"$tmp/coverage" 20261214 >data/second.csv
for k in coverage second; do
 name=summary; if [ "$k" = second ]; then name=summary2; fi
 awk -f summary.awk "data/$k.csv" | sort >"data/$name.csv"
 awk -f check.awk data/bounds.csv "data/$k.csv" | sort >"data/$k-check.txt"
done
cmp data/coverage-check.txt data/second-check.txt
bash affine.sh
if [ -f SHA256SUMS ]; then sha256sum -c SHA256SUMS; fi
