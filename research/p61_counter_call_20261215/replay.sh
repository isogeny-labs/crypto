#!/usr/bin/env bash
# One-time dependency preparation and resource requirements are in REPORT.md.
set -euo pipefail
cd "$(dirname "$0")"
case "$#:${1-}" in
  0:|1:--controls|1:--fixture) ;;
  *) echo "usage: ./replay.sh [--fixture | --controls]" >&2; exit 2 ;;
esac
sha256sum --quiet -c SHA256SUMS
sha256sum --quiet -c sources.sha256
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
rustc -D warnings -C overflow-checks=yes --edition=2021 fixture.rs -o "$work/check"
"$work/check" > "$work/actual"
cmp "$work/actual" fixture.log
cat "$work/actual"
if [[ ${1-} == --fixture ]]; then exit 0; fi

unset LEAN_PATH
export LEAN_NUM_THREADS=${LEAN_NUM_THREADS:-2}
lean --version | grep -F 'commit eb6cafb7290e8bd5f2937522d8d804f58f02bafc'
prefix=$(lean --print-prefix)
export PATH="$prefix/bin:$PATH"
up=../p61_compiler_20261215/.lake/packages/ECDLP
if [[ ! -d "$up" ]]; then
  echo "Run the one-time dependency setup in REPORT.md first." >&2
  exit 1
fi
[[ $(git -C "$up" rev-parse HEAD) == d1deb5abe008e981206ed58cbd83012b6afc3740 ]]
git -C "$up" diff --quiet HEAD -- lean v2/lean
modules=(FieldChecks Fixture EmptyCount)
lake build "${modules[@]}" >"$work/build" 2>&1 || { tail -40 "$work/build"; exit 1; }
tail -1 "$work/build"
export LEAN_PATH="$(lake env printenv LEAN_PATH)"
lean --run ../../tools/lean/AuditAxioms.lean -- "${modules[@]}" > "$work/audit" ||
  { tail -40 "$work/audit"; exit 1; }
tail -1 "$work/audit"
sed -n '/^ok    /,$p' "$work/audit" > "$work/result"
cmp "$work/result" controls.log
leanchecker -v "${modules[@]}"
