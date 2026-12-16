#!/bin/sh
set -eu
cd "$(dirname "$0")"
sha256sum -c FROZEN.sha256
sha256sum -c NATIVE.sha256
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
for name in branches recount predict verify returns extra assemble compare
do
    rustc --edition=2021 -D warnings -C overflow-checks=yes -O "$name.rs" -o "$scratch/$name"
done
cp EXTEND.md EXTEND.sha256 PREDICTED.sha256 "$scratch/"
(
    cd "$scratch"
    ./branches 5 7 11 13 17 > branches.txt
    ./recount > recount.txt
    ./predict > predict.txt
    ./verify > verify.txt
    ./returns > returns.txt
    sha256sum -c EXTEND.sha256
    ./predict extend > extended.txt
    ./verify extend >> extended.txt
    ./extra > extra.txt
    ./verify extra > multipliers.txt
    ./assemble > summary.txt
    sha256sum -c PREDICTED.sha256
)
cat prime17.part00 prime17.part01 | cmp - "$scratch/prime17.csv"
cat returns.part00 returns.part01 | cmp - "$scratch/returns.csv"
if [ "$#" -gt 0 ]
then
    prior=$(cd "$1" && pwd)
    (cd "$scratch" && ./compare "$prior" > extracted.log)
    cmp reference.csv "$scratch/reference.csv"
else
    cp reference.csv "$scratch/"
fi
(cd "$scratch" && ./compare > comparison.txt)
for f in branches.txt recount.txt predict.txt verify.txt returns.txt extended.txt extra.txt multipliers.txt summary.txt comparison.txt counts*.csv prime[57].csv prime1[13].csv extended17.csv pred*.csv
do
    diff -u "$f" "$scratch/$f"
done
echo 'All classes, lattice bounds, independent checks and signed comparisons matched.'
