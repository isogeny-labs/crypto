#!/bin/bash
set -euo pipefail
export LC_ALL=C
for i in coverage second; do
 (echo 'p,d,m,n,coverage_pct,gap_pair_pp,gap_triple_pp'; awk -f details.awk data/$i.csv | sort -t, -k1,1n -k2,2n -k3,3n) > data/$i-fields.csv
done
