#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
bash -n "$here/build-bundle" "$here/publish-image" "$here/run" "$here/verify-artifacts"

line_of() {
  local pattern=$1
  grep -n -m1 -F "$pattern" "$here/run" | cut -d: -f1
}
toy_a=$(line_of 'run_solver toy toy-A false')
toy_b=$(line_of 'run_solver toy toy-B false')
candidate_a=$(line_of 'run_solver candidate candidate-A true')
random_a=$(line_of 'run_solver random random-A true')
random_b=$(line_of 'run_solver random random-B true')
candidate_b=$(line_of 'run_solver candidate candidate-B true')
verifier_a=$(line_of 'run_census candidate verifier-A')
verifier_b=$(line_of 'run_census random verifier-B')
(( toy_a < toy_b && toy_b < candidate_a && candidate_a < random_a \
  && random_a < random_b && random_b < candidate_b \
  && candidate_b < verifier_a && verifier_a < verifier_b ))

grep -Fq 'timeout --signal=TERM --kill-after=15s 900 prlimit --as=4294967296' "$here/run"
grep -Fq '"$msolve" -t 1 -v 2' "$here/run"
grep -Fq 'kubernetes_requested_cpu:4' "$here/run"
grep -Fq 'kubernetes_requested_memory:"8Gi"' "$here/run"
grep -Fq 'job_seconds:7200,retries:0,solver_threads:1' "$here/run"
for mutation in protocol-id curve target-sign affine-coefficient random-support chart-entry \
  bilinear-coefficient field-equation parametrization-coordinate rank witness counter \
  predecessor-digest decision; do
  grep -Fq "$mutation" "$here/run"
  grep -Fq "$mutation" "$here/verify-artifacts"
done
grep -Fq 'mutation_rejections:14' "$here/verify-artifacts"
grep -Fq 'timing_claim:false,subexponential_claim:false' "$here/verify-artifacts"
echo 'Protocol 019 EKS custody contract OK'
