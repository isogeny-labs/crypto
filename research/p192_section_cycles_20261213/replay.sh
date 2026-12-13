#!/usr/bin/env bash
set -euo pipefail
src=$(cd "$(dirname "$0")" && pwd)
root=$(git -C "$src" rev-parse --show-toplevel)
pin=b60f6d4fe49d709f153460eda03435d6127140da
out=$(mktemp -d)
echo "Replay directory $out"
cd "$out"
parent=research/nist_cover_three_tests_20261116/evidence
cubic=research/p192_quartic_cubic_bicontact_20261209
git -C "$root" ls-tree -r --name-only "$pin" "$parent/opaque-km-primary-v2/source" \
    "$parent/kernel3-resume-v1.tar.gz" "$parent/elliptic-backmap-v1/result.json" \
    "$cubic/cubic_producer.cpp" "$cubic/evidence/local-20261210-v1/census/result.json.gz" \
    research/p192_quartic_fixed_base_20261129/fixed_base_producer.cpp \
    taskq/deploy/eks-karpenter/p192-tangent-relations/accepted-result.json5 | while read -r path; do
    case "$path" in */source/*) [[ "$path" == *.hpp ]] || continue ;; esac
    mkdir -p "$(dirname "$path")"
    git -C "$root" show "$pin:$path" > "$path"
done
cp taskq/deploy/eks-karpenter/p192-tangent-relations/accepted-result.json5 accepted.json
cp "$parent/elliptic-backmap-v1/result.json" backmap.json
tar -xOf "$parent/kernel3-resume-v1.tar.gz" \
    kernel3-resume-v1/replay/nist_cover_three_tests_20261116/evidence/p192-d7-kernel3-plane-quartic.json > model.json
gzip -dc "$cubic/evidence/local-20261210-v1/census/result.json.gz" > census.json
sed 's/^int main(/int cubic_reference_main(/' "$cubic/cubic_producer.cpp" > cubic_reference.inc
if [[ $# == 0 ]]; then
    for program in fixed_conic second; do
        c++ -std=c++17 -O2 -Wall -Wextra -Werror -pedantic -I . -I "$cubic" \
            -I "$parent/opaque-km-primary-v2/source" "$src/$program.cpp" \
            -lgmpxx -lgmp -lcrypto -o "$program"
    done
    ./fixed_conic first.json
    for start in 0 256 512 768; do
        ./second "verified-$start.jsonl" "$start" "$((start+256))"
    done
else
    cp "$1/first.json" "$1"/verified-{0,256,512,768}.jsonl .
fi
sha256sum -c "$src/inputs.sha256"
node "$src/peel.mjs" > peel.out
node "$src/run.mjs" > rows.out
node "$src/pool.mjs" > pooled.out
sha256sum -c "$src/expected.sha256"
cmp pooled.out "$src/summary.json"
cat pooled.out
