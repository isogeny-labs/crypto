#!/usr/bin/env bash
set -euo pipefail
if [[ $# -ne 1 ]]; then
    printf 'Usage: %s /path/to/mathlib4\n' "$0" >&2
    exit 2
fi
source_dir=$(cd -- "$(dirname -- "$0")" && pwd)
mathlib_dir=$(cd -- "$1" && pwd)
revision=56a005855ea17e0b0958f73ec801ae140b0a1679
if [[ $(git -C "$mathlib_dir" rev-parse HEAD) != "$revision" ]]; then
    printf 'Expected Mathlib revision %s\n' "$revision" >&2
    exit 2
fi
scratch=$(mktemp -d)
trap 'rm -f -- "$scratch/DoublingAudit.lean" "$scratch/axioms.log" "$scratch/pole-controls"; rmdir -- "$scratch"' EXIT
{
    cat "$source_dir/Doubling.lean"
    printf '\n'
    sed -nE 's/^theorem ([a-zA-Z0-9_]+).*/#print axioms AbelianTextbook.Doubling.\1/p' "$source_dir/Doubling.lean"
} > "$scratch/DoublingAudit.lean"
(cd -- "$mathlib_dir" && lake env lean -DwarningAsError=true "$scratch/DoublingAudit.lean") |
    tee "$scratch/axioms.log"
if grep 'depends on axioms:' "$scratch/axioms.log" |
    sed -E 's/^.*depends on axioms: \[([^]]*)\]$/\1/; s/, /\n/g' |
    grep -Ev '^(propext|Classical.choice|Quot.sound)$'; then
    printf 'Unexpected axiom dependency\n' >&2
    exit 1
fi
test "$(grep -c "^'AbelianTextbook\." "$scratch/axioms.log")" = \
    "$(grep -c '^theorem ' "$source_dir/Doubling.lean")"
cc -std=c11 -Wall -Wextra -Werror -pedantic -UNDEBUG "$source_dir/pole_controls.c" -o "$scratch/pole-controls"
"$scratch/pole-controls"
