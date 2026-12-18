#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
scratch=$(mktemp -d)
trap 'rm -f -- "$scratch/AbelianTextbook.olean" "$scratch/controls"; rmdir -- "$scratch"' EXIT
lean -o "$scratch/AbelianTextbook.olean" AbelianTextbook.lean
LEAN_PATH="$scratch" lean Audit.lean
cc -std=c11 -Wall -Wextra -Werror -pedantic -UNDEBUG controls.c -o "$scratch/controls"
"$scratch/controls"
