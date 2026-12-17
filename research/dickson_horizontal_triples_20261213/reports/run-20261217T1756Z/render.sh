#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
awk -f support.awk ../../all_sizes/rows.csv >support.svg
inkscape support.svg --export-type=pdf --export-filename="$tmp/support.pdf"
cp report.tex "$tmp/"
(cd "$tmp" && pdflatex -halt-on-error -interaction=nonstopmode report.tex)
cp "$tmp/report.pdf" .
