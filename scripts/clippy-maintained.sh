#!/usr/bin/env bash
# Strict lint for maintained code. Frozen measurement source remains byte-bound
# and is compiled by rust-all-targets.yml, without current-style lint rewrites.
set -euo pipefail

repository_root=$(cd -- "$(dirname -- "$0")/.." && pwd)
cd -- "$repository_root"
metadata_file=$(mktemp "${TMPDIR:-/tmp}/clippy-metadata.XXXXXX")
target_file=$(mktemp "${TMPDIR:-/tmp}/clippy-targets.XXXXXX")
trap 'rm -f "$metadata_file" "$target_file"' EXIT

cargo metadata --no-deps --format-version 1 > "$metadata_file"
jq -r --arg root "$repository_root" '
  .packages[] | select(.name == "crypto") | .targets[]
  | select(.kind | index("example"))
  | select(.src_path | startswith($root + "/examples/"))
  | .name
' "$metadata_file" > "$target_file"

selected_examples=()
selected_names=()
while IFS= read -r target; do
    if [ "$target" = semaev_s6_bond_rank ]; then
        # This run's receipt binds the exact source bytes. Changed bytes are
        # maintained code again and must pass the normal strict clippy gate.
        frozen_sha=2af6f1d37df9572058097695c01ccf4c6513604c80b3132445256788bd550b23
        actual_sha=$(sha256sum examples/semaev_s6_bond_rank.rs | cut -d ' ' -f 1)
        if [ "$actual_sha" = "$frozen_sha" ]; then
            echo "pinned S6 measurement source exempt from maintained clippy" >&2
            continue
        fi
    fi
    selected_names+=("$target")
    selected_examples+=(--example "$target")
done < "$target_file"
if [ ${#selected_examples[@]} -eq 0 ]; then
    echo "no maintained examples found in Cargo metadata" >&2
    exit 1
fi
if [ "${1:-}" = "--print-targets" ]; then
    printf '%s\n' "${selected_names[@]}"
    exit 0
fi
cargo clippy --keep-going --lib --bins --tests --benches "${selected_examples[@]}" -- -D warnings
