#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
cd "$(dirname "$0")"
root=$(git rev-parse --show-toplevel)
for f in export.json rows.csv build.txt host.txt verdict.txt exit.txt; do
    [[ ! -e $f ]] || { echo "Existing $f. Preserve this attempt and use a fresh checkout." >&2; exit 2; }
done
bash ../validate.sh all_sizes
git diff --quiet HEAD -- . ../validate.sh ../package.sh
grep -q 'DICKSON-ALL-SIZES-20261213' "$root/.resume/RESUME.md" || { echo 'Set the study checkpoint first.' >&2; exit 2; }
"$root/scripts/checkpoint.sh" gate
bin=$(mktemp -d)
trap 'rc=$?; echo "$rc" >exit.txt; rm -rf "$bin"' EXIT
{ date -u +%FT%TZ; uname -smr; git rev-parse HEAD; c++ --version; } >host.txt
{
  echo 'c++ -std=c++17 -O2 -Wall -Wextra -Werror support.cpp -o support'
  c++ -std=c++17 -O2 -Wall -Wextra -Werror support.cpp -o "$bin/support"
  (cd "$bin" && sha256sum support)
} >build.txt 2>&1
(ulimit -v 524288; timeout 180 "$bin/support") >rows.csv
awk -f analyze.awk rows.csv >verdict.txt
bash ../package.sh all_sizes
bash ../validate.sh all_sizes
