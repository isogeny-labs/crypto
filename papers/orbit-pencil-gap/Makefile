TEX := orbit.tex
SECTIONS := support.tex flags.tex cancellations.tex consequence.tex geometry.tex discriminant.tex axes.tex kernel.tex mixture.tex density.tex ledger.tex
BIB :=
ASSETS :=
include ../paper.mk

.PHONY: compact
compact: check
	gs -q -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dCompatibilityLevel=1.5 -dSubsetFonts=true -sOutputFile=compact.pdf orbit.pdf
	mv compact.pdf orbit.pdf
