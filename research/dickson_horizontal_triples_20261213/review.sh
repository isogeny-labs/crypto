#!/usr/bin/env bash
# Run from anywhere in the checkout. The original methods remain byte-identical.
set -euo pipefail
cd "$(dirname "$0")"
export LC_ALL=C
sha256sum -c review.sha256
awk '$2 !~ /^sources\// && $2 !~ /^data\/(fibres|coverage|second|scale|shift)\.csv$/ ' SHA256SUMS | sha256sum -c -
out=$(mktemp -d)
printf 'Replay directory retained at %s\n' "$out"
mkdir "$out/sources"
cp ./*.cpp ./*.awk ./*.sed ./*.sh ./protocol.sha256 ./SHA256SUMS ./{PROTOCOL,FOLLOWUP,AFFINE}.md "$out/"
archive=../pplus1_smoothness_fp_ic_20261206
cp "$archive/NOTE.md" "$archive/records/SUMMARY.md" "$out/sources/"
cp review.sha256 "$out/"
cd "$out"
grep '  sources/' SHA256SUMS | sha256sum -c -
bash reproduce.sh
bash details.sh
grep '  data/' review.sha256 | sha256sum -c -
