TEX := crossed.tex
SECTIONS := geometry.tex discriminant.tex recovery.tex kernel.tex density.tex ledger.tex
BIB :=
ASSETS :=
include ../paper.mk

.PHONY: compact
compact: check
	gs -q -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dCompatibilityLevel=1.5 -dSubsetFonts=true -sOutputFile=compact.pdf crossed.pdf
	mv compact.pdf crossed.pdf
