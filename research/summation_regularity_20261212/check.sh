#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"
lean_bin=${LEAN:-lean}
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
export LEAN_PATH="$scratch"

modules=(
    CanonicalHistogram ProjectiveBatch ProjectiveCancellation OrderInterval
    DirectOrderReplay PowerTableProof DirectReplayProof PrefixOrderReplay PrefixReplayProof
    CanonicalSymmetry CanonicalVisitCounts StructuralEdgeBounds StructuralCertificateBounds
    CanonicalRankMarginals CachedReplayBudget RankedPowerCache CacheBudgetFrontier AggregateWitness
    WitnessCeilingDP AdaptiveWitnessSearch CheckOrderCertificate
)
for module in "${modules[@]}"; do
    "$lean_bin" -o "$scratch/$module.olean" "projected/$module.lean" > "$scratch/build.log" ||
        { cat "$scratch/build.log" >&2; exit 1; }
done
printf 'import CheckOrderCertificate\n' > "$scratch/Run.lean"

fixture=projected/order-certificates
input="$fixture/witness-input.json"
for budget in 0 1; do
    certificate="$scratch/adaptive-$budget.json"
    "$lean_bin" --run "$scratch/Run.lean" "$fixture/replacement-witness.json" \
        export-adaptive-witness "$input" "$budget" > "$certificate"
    jq -S . "$certificate" > "$scratch/normalized.json"
    diff -u "$fixture/adaptive-$budget.json" "$scratch/normalized.json"

    "$lean_bin" --run "$scratch/Run.lean" "$certificate"
    "$lean_bin" --run "$scratch/Run.lean" "$certificate" hybrid "$input" > "$scratch/hybrid.json"
    "$lean_bin" --run "$scratch/Run.lean" "$certificate" inputs "$input" > "$scratch/full-$budget.json"
    upper=$((278 - 6 * budget))
    jq -e --argjson upper "$upper" --argjson budget "$budget" \
        '.lower == 272 and .upper == $upper and .replayedEdges == (4 + $budget)' \
        "$scratch/hybrid.json" > /dev/null
    jq -e --argjson upper "$upper" \
        '.lower == 272 and .upper == $upper and ([.replay.rows[].weights[]] | length) == 12' \
        "$scratch/full-$budget.json" > /dev/null
    printf 'budget %s: hybrid and full replay accept [272, %s]\n' "$budget" "$upper"
done

jq -S .replay "$scratch/full-0.json" > "$scratch/replay-0.json"
jq -S .replay "$scratch/full-1.json" > "$scratch/replay-1.json"
diff -u "$scratch/replay-0.json" "$scratch/replay-1.json"

jq '.rows[0].floor += 1' "$scratch/adaptive-1.json" > "$scratch/corrupt.json"
if "$lean_bin" --run "$scratch/Run.lean" "$scratch/corrupt.json" > "$scratch/stdout" 2> "$scratch/stderr"; then
    printf 'expected the increased starting floor to be rejected\n' >&2
    exit 1
fi
test ! -s "$scratch/stdout"
grep -Fx 'a lower-table inequality failed' "$scratch/stderr"

cat > "$scratch/Audit.lean" <<'LEAN_AUDIT'
import CheckOrderCertificate

#print axioms WitnessCeilingDP.solveAt_lowerTable
#print axioms AdaptiveWitnessSearch.search_finalModel
#print axioms CheckOrderCertificate.exportAdaptiveWitnessInput_sound
LEAN_AUDIT
"$lean_bin" "$scratch/Audit.lean" | tee "$scratch/axioms.txt"
test "$(grep -Fc 'depends on axioms: [propext, Classical.choice, Quot.sound]' "$scratch/axioms.txt")" -eq 3
