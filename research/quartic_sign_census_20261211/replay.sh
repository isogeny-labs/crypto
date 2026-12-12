#!/bin/sh
set -eu
cd "$(dirname "$0")"
sha256sum -c FROZEN.sha256
sha256sum -c NATIVE.sha256
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
for n in check verify show
do
    rustc --edition=2021 -O -D warnings -C overflow-checks=yes "$n.rs" -o "$scratch/$n"
done
(
    cd "$scratch"
    ./check > counts.txt
    ./check cross > cross.txt
    cmp signs.csv cross.csv
    ./verify > verified.txt
    for key in '5 14 +' '5 14 -' '5 19 +' '5 19 -' '7 3 +' '7 3 -'
    do
        ./show $key
    done > examples.txt
)
for file in signs.csv counts.txt cross.txt verified.txt examples.txt
do
    diff -u "$file" "$scratch/$file"
done
echo 'All sign rows, search counters, witness checks and examples matched.'
