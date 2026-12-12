TEX := threshold.tex
SECTIONS := access.tex lower.tex pairs.tex optimum.tex lift.tex fixed.tex switch.tex early.tex prices.tex ledger.tex
BIB :=
ASSETS :=
include ../paper.mk

.PHONY: compact
compact: check
	gs -q -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dCompatibilityLevel=1.5 -dSubsetFonts=true -sOutputFile=compact.pdf threshold.pdf
	mv compact.pdf threshold.pdf
