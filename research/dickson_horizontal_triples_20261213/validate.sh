#!/usr/bin/env bash
# Usage: bash validate.sh [historical|all_sizes] [path-to-export-for-negative-test]
set -euo pipefail
export LC_ALL=C
cd "$(dirname "$0")"
root=$(git rev-parse --show-toplevel)
authority="$root/research/primefield-companion-followup-20261102/feature-native-resultant-protocol/authority"
validator="$authority/tools/experiment_protocol.py"
for k in protocol export; do
 cmp "$authority/schemas/experiment-$k.v1.json" "$root/tools/aps-export/schemas/experiment-$k.v1.json"
done
echo "0f46a2b856bb1df2d155c4a676b46c6118d82c45cf8e5cc0492315aeb45c84e4  $validator"|sha256sum -c -
mode=${1:-historical}
case "$mode" in
 historical)
   grep -E '  (data/summary2?.csv|summary.awk|coverage.cpp|FOLLOWUP.md)$' SHA256SUMS|sha256sum -c -
   awk -f historical/transcribe.awk data/summary.csv data/summary2.csv | cmp - historical/rows.csv
   digest=f5bbbc1eb391cb79def80979a67a57201c295c2783de230cff242436a6a275b9;;
 all_sizes)
   (cd all_sizes && sha256sum -c plan.sha256)
   digest=c0a7cd43fde33b4651ebd7349805c12c51041666c8c0c130966cc89baa3e9eff;;
 *) exit 2;;
esac
cd "$mode"
python3 "$validator" validate protocol.json
jq -e --arg d "$digest" --arg m "$mode" '.freeze.protocol_sha256==$d and .freeze.filed_before_affected_data==($m=="all_sizes")' protocol.json >/dev/null
if [[ "$mode" == all_sizes ]]; then
  test "$(sha256sum seed-manifest.json|cut -c1-64)" = "$(jq -r .extensions.seed_manifest_sha256 protocol.json)"
  test "$(sha256sum support.cpp|cut -c1-64)" = "$(jq -r .extensions.source_sha256 protocol.json)"
  if [[ ! -e export.json && $# -lt 2 ]]; then echo "Protocol only. No all-size export."; exit 0; fi
  awk -f analyze.awk rows.csv |cmp - verdict.txt
fi
file=${2:-export.json}
# Constrain paths before letting the shared file checker open them.
jq -e --arg mode "$mode" '
 .protocol.path=="protocol.json" and .host.path==null and
 .analysis.script.path==(if $mode=="historical" then "../summary.awk" else "analyze.awk" end) and
 (.files|map(.path)|sort)==(if $mode=="historical" then
 ["rows.csv","protocol.json","../data/summary.csv","../data/summary2.csv","../SHA256SUMS","../FOLLOWUP.md","../coverage.cpp","transcribe.awk"]
 else ["rows.csv","protocol.json","support.cpp","PROTOCOL.md","seed-manifest.json","host.txt","verdict.txt","build.txt"] end|sort)' "$file" >/dev/null
python3 "$validator" check-export "$file" --protocol protocol.json --verify-files
# check-export establishes custody and shape. Also require equality of the actual measurements.
jq -e --rawfile raw rows.csv '
 ($raw|split("\n")|map(select(length>0)|split(","))) as $table |
 ($table[0]) as $h |
 [ $table[1:][] as $v | reduce range(0; $h|length) as $i ({}; .[$h[$i]]=$v[$i]) |
 [ .run_id,.arm,.instance_id,(.replicate|tonumber),(.seed//null),
   (del(.run_id,.arm,.instance_id,.replicate,.seed)|with_entries(select(.value!="")|.value|=tonumber))] ] ==
 [.runs[] | [.run_id,.arm,.instance_id,.replicate,.seed,.measurements.counted]]
 and all(.runs[]; .status=="succeeded" and .warmup==false and .exclusion.excluded==false and .measurements.wall_valid==false and .verification.status=="not_run")
 ' "$file" >/dev/null || { echo 'Row or status mismatch' >&2; exit 1; }
echo "All reported counts and cell identities match rows.csv."
