#!/bin/bash
set -eu
tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT
sed -f affine.sed coverage.cpp > "$tmpdir"/a.cpp
for arm in shift scale; do
 if [ "$arm" = shift ]; then scale=1; shiftby=1; seed=20261215; else scale=2; shiftby=0; seed=20261216; fi
 c++ -O3 -std=c++17 -Wall -Wextra -Werror -DSCALE=$scale -DSHIFT=$shiftby "$tmpdir"/a.cpp -o "$tmpdir"/run
 "$tmpdir"/run "$seed" > data/"$arm".csv
 awk -f summary.awk data/"$arm".csv > "$tmpdir"/summary
 sort "$tmpdir"/summary > data/"$arm"-summary.csv
 awk -F, 'NR>1{t[$4]+=$8;u[$4]+=($8>0);n[$4]++}END{for(i in n)print i,n[i],u[i]+0,t[i]}' data/"$arm".csv |sort > data/"$arm"-triples.txt
done
