#!/bin/sh
set -eu
cd "$(dirname "$0")"
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
export XDG_CACHE_HOME="$scratch/cache" XDG_CONFIG_HOME="$scratch/config"
mkdir -p "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME"
MPLCONFIGDIR="$scratch" python3 plot.py
sed -i "s/[[:blank:]]*$//" regularity.svg
inkscape regularity.svg --export-filename="$scratch/regularity.pdf"
sed "s|(regularity.svg)|($scratch/regularity.pdf)|" REPORT.md > "$scratch/report.md"
pandoc -f markdown+tex_math_single_backslash -V geometry:margin=0.66in \
    --pdf-engine=xelatex "$scratch/report.md" -o REPORT.pdf
