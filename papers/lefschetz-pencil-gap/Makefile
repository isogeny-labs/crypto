TEX := lefschetz.tex
SECTIONS := geometry.tex discriminant.tex axes.tex kernel.tex mixture.tex density.tex ledger.tex
BIB :=
ASSETS :=
include ../paper.mk

.PHONY: compact
compact: check
	gs -q -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dCompatibilityLevel=1.5 -dSubsetFonts=true -sOutputFile=compact.pdf lefschetz.pdf
	mv compact.pdf lefschetz.pdf
