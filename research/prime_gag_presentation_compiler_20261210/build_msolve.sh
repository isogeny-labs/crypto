#!/usr/bin/env bash
set -euo pipefail

gag_source=$(realpath "${1:?usage: build_msolve.sh MSOLVE_SOURCE DEPS_PREFIX OUTPUT_PREFIX}")
gag_deps=$(realpath "${2:?usage: build_msolve.sh MSOLVE_SOURCE DEPS_PREFIX OUTPUT_PREFIX}")
gag_output=$(realpath -m "${3:?usage: build_msolve.sh MSOLVE_SOURCE DEPS_PREFIX OUTPUT_PREFIX}")
gag_expected_commit=5e72b9d99eaea55fe87eb8ac945ec9e914a69327
gag_expected_flint=755316507aa3e311d42b8ed441fc4b0e3321a135692962980e2504b22fe3aaa6
gag_expected_binary=c8720062a75b83333b79b679fa7acab6d26b77153180a8a0ab786847f4291b92

test "$(git -C "$gag_source" rev-parse HEAD)" = "$gag_expected_commit"
test -z "$(git -C "$gag_source" status --short)"
test "$(gcc --version | sed -n '1p')" = "gcc (Debian 14.2.0-19) 14.2.0"

gag_flint="$gag_deps/usr/lib/x86_64-linux-gnu/libflint.so.19.0.0"
test "$(sha256sum "$gag_flint" | cut -d' ' -f1)" = "$gag_expected_flint"
test -f "$gag_deps/usr/include/flint/flint.h"
test -f "$gag_deps/usr/include/mpfr.h"

mkdir -p "$gag_output/bin" "$gag_output/lib" "$gag_output/build"
printf '%s\n' \
  '/* Local qualification build: compiler feature macros supply SIMD selection. */' \
  > "$gag_output/build/config.h"
cp "$gag_flint" "$gag_output/lib/libflint.so.19.0.0"
ln -sfn libflint.so.19.0.0 "$gag_output/lib/libflint.so.19"
ln -sfn libflint.so.19.0.0 "$gag_output/lib/libflint.so"

gcc -O2 -march=x86-64-v4 -fopenmp -DHAVE_CONFIG_H=1 \
  -I"$gag_output/build" \
  -I"$gag_deps/usr/include" \
  -L"$gag_output/lib" \
  -L"$gag_deps/usr/lib/x86_64-linux-gnu" \
  '-Wl,-rpath,$ORIGIN/../lib' \
  "$gag_source/src/msolve/main.c" \
  "$gag_source/src/neogb/gb.c" \
  "$gag_source/src/fglm/fglm_core.c" \
  "$gag_source/src/usolve/usolve.c" \
  -o "$gag_output/bin/msolve" \
  -lflint -lmpfr -lgmp -lm

test "$(sha256sum "$gag_output/bin/msolve" | cut -d' ' -f1)" = "$gag_expected_binary"
sha256sum "$gag_output/bin/msolve" "$gag_output/lib/libflint.so.19.0.0" \
  > "$gag_output/SHA256SUMS"
ldd "$gag_output/bin/msolve" > "$gag_output/ldd.txt"
gcc --version > "$gag_output/gcc-version.txt"
printf 'qualified msolve: %s\n' "$gag_output/bin/msolve"
