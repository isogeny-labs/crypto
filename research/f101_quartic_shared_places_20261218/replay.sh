#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
manifest="$PWD/ledger.sha256"
out=$(mktemp -d)
echo "Replay directory $out"
node run.mjs > "$out/summary.json"
cmp expected.json "$out/summary.json"
node run.mjs --ledger > "$out/ledger.json"
(cd "$out" && sha256sum -c "$manifest")
node check-witness.mjs "$out/ledger.json"
