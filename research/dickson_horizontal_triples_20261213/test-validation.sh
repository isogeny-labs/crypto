#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
bash validate.sh historical
bash validate.sh all_sizes
file=$(mktemp "$PWD/historical/mutation-XXXXXX")
trap 'rm -f "$file"' EXIT
for edit in '.runs[0].measurements.counted.coverage+=1' '.protocol.sha256=("0"*64)' '.files[0].sha256=("0"*64)' '.runs[1].run_id=.runs[0].run_id'; do
  jq "$edit" historical/export.json >"$file"
  if bash validate.sh historical "$file" >/dev/null 2>&1; then
    echo "Unexpected mutation accepted: $edit" >&2; exit 1
  fi
  echo "Rejected: $edit"
done
