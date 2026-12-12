TEX := length.tex
SECTIONS := access.tex lower.tex controls.tex affine.tex thin.tex deduction.tex lift.tex layers.tex animals.tex policies.tex exposure.tex span.tex risk.tex truncate.tex means.tex search.tex ledger.tex comparison.tex conclusion.tex
BIB :=
ASSETS :=
include ../paper.mk

.PHONY: compact
compact: check
	gs -q -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dCompatibilityLevel=1.5 -dSubsetFonts=true -sOutputFile=compact.pdf length.pdf
	mv compact.pdf length.pdf
