#!/usr/bin/env bash
set -euo pipefail
src=$(cd "$(dirname "$0")" && pwd)
root=$(git -C "$src" rev-parse --show-toplevel)
native_pin=b60f6d4fe49d709f153460eda03435d6127140da
native_dir=research/nist_cover_three_tests_20261116/evidence/opaque-km-primary-v2/source
out=$(mktemp -d)
echo "Replay directory $out"
cd "$out"
for header in point_arithmetic.hpp json.hpp; do
    git -C "$root" show "$native_pin:$native_dir/$header" > "$header"
done
sha256sum -c "$src/native-headers.sha256"
c++ -std=c++17 -O2 -Wall -Wextra -Werror -I "$out" "$src/verify-native.cpp" -lgmpxx -lgmp -o check
node "$src/run.mjs" --ledger > original.json
node "$src/run.mjs" --holdout --ledger > holdout.json
node "$src/check-witness.mjs" original.json
./check original.json 0
./check holdout.json 32
node "$src/audit.mjs" original.json > milestone1.json
node "$src/audit.mjs" original.json --controls > milestone2.json
node "$src/audit-holdout.mjs" original.json holdout.json > milestone3.json
sha256sum -c "$src/outcome.sha256"
for milestone in milestone1.json milestone2.json milestone3.json; do
    cmp "$src/evidence/$milestone" "$milestone"
done
node --input-type=module <<'NODE'
import { readFileSync, writeFileSync } from 'node:fs';
const ledger = JSON.parse(readFileSync('holdout.json', 'utf8'));
ledger.ledger[0].traces[0][1]++;
writeFileSync('altered-holdout.json', JSON.stringify(ledger));
NODE
if ./check altered-holdout.json 32 > altered-holdout.log 2>&1; then
    echo 'The native checker accepted an altered trace' >&2
    exit 1
fi
test "$(cat altered-holdout.log)" = 'FAIL recorded Frobenius trace'
echo 'Altered Frobenius trace rejected'
