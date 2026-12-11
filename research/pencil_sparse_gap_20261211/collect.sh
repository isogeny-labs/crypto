#!/usr/bin/env bash
# Thin orchestration only. The two cohorts are separate invocations so the
# development evidence can be reviewed and checkpointed before the holdout.
set -euo pipefail
if [[ $# != 2 || ($1 != development && $1 != holdout) ]]; then
    echo "usage: bash collect.sh development|holdout existing-output-directory" >&2
    exit 2
fi
cohort=$1
out=$(cd "$2" && pwd -P)
here=$(cd "$(dirname "$0")" && pwd -P)
root=$(git -C "$here" rev-parse --show-toplevel)
cpu=${PENCIL_CPU:-0}
[[ $cpu =~ ^[0-9]+$ ]] || { echo "Select one logical CPU" >&2; exit 2; }
cd "$root"
# A tracked resume file from another study can pass section validation.
if ! grep -Fq 'research/pencil_sparse_gap_20261211/PROTOCOL.md' .resume/RESUME.md; then
    echo "Update .resume/RESUME.md to describe this study and its protocol path before upload." >&2
    exit 2
fi
if [[ $cohort == holdout ]]; then
    (cd "$out/development" && sha256sum --check SHA256SUMS)
fi
scripts/checkpoint.sh gate || exit "$?"
mkdir "$out/$cohort"
cd "$out/$cohort"
exec 3>run.txt
printf 'cohort=%s\ncpu=%s\n' "$cohort" "$cpu" >&3
git -C "$root" rev-parse HEAD >&3
rustc --version --verbose >&3
uname -smr >&3
(cd "$here" && sha256sum PROTOCOL.md producer.rs checker.rs control.rs collect.sh) > sources.sha256
(cd "$out" && sha256sum producer checker control) > binaries.sha256
if [[ $cohort == holdout ]]; then
    cmp ../development/sources.sha256 sources.sha256
    cmp ../development/binaries.sha256 binaries.sha256
fi
run_step() {
    local label=$1 stdout=$2 stderr=$3 code=0
    shift 3
    printf '%s %s start ' "$(date -u +%FT%TZ)" "$label" >&3
    printf '%q ' timeout 180s taskset -c "$cpu" "$@" >&3
    printf '> %q 2> %q\n' "$stdout" "$stderr" >&3
    timeout 180s taskset -c "$cpu" "$@" > "$stdout" 2> "$stderr" || code=$?
    printf '%s %s exit %s\n' "$(date -u +%FT%TZ)" "$label" "$code" >&3
    printf '%s\n' "$code" > "$label-status.txt"
    return "$code"
}
ledger="$cohort.csv"
witness="$cohort.txt"
run_step produce "$ledger" "$witness" "$out/producer" "$cohort"
run_step replay "$cohort-totals.csv" "$cohort-review.txt" "$out/checker" "$cohort" "$ledger" "$witness"
run_step plant plant.txt plant-errors.txt "$out/control" plant "$ledger"
# Only the changed replay is expected to fail. The final verifier checks
# its status, both row texts and every untouched byte of the altered copy.
run_step altered altered-totals.csv altered-review.txt "$out/checker" "$cohort" altered.csv "$witness" || :
run_step verify rejection.txt rejection-errors.txt "$out/control" verify "$ledger"
exec 3>&-
sha256sum -- *.csv *.txt *.sha256 > SHA256SUMS
