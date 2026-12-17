#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
bash check-results.sh
bad=$(mktemp "$PWD/mutation.XXXXXX")
trap 'rm -f "$bad"' EXIT
for edit in '.runs[0].measurements.counted.h3+=1' '.runs[1].run_id=.runs[0].run_id' '.files[0].sha256=("0"*64)' '.protocol.sha256=("0"*64)'; do
  jq "$edit" export.json >"$bad"
  if bash ../validate.sh all_sizes "$bad" >/dev/null 2>&1; then
    echo "Accepted a changed export: $edit" >&2
    exit 1
  fi
  echo "Rejected export change: $edit"
done
# Alter all three arms in the same way, preserving symmetry and updating the row totals.
# Only the t=1 positive control distinguishes these from mutually agreeing rows.
awk 'BEGIN {FS=OFS=","} $3=="t1" {$9+=1; $5+=1} {print}' rows.csv >"$bad"
if awk -f analyze.awk "$bad" >/dev/null; then
  echo "Accepted a changed positive control" >&2
  exit 1
fi
echo "Rejected changed positive control in all three arms."
