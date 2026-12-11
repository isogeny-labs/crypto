TEX := gap.tex
SECTIONS := uniform.tex storage.tex
BIB :=
ASSETS :=
include ../paper.mk

# Subset the embedded fonts after the shared LaTeX checks.
.PHONY: compact
compact: check
	gs -q -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dCompatibilityLevel=1.5 -dSubsetFonts=true -sOutputFile=gap-compact.pdf gap.pdf
	mv gap-compact.pdf gap.pdf
