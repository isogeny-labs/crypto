TEX := scan.tex
SECTIONS := access.tex lower.tex controls.tex trap.tex deficits.tex unseen.tex combine.tex posterior.tex spectrum.tex sample.tex marks.tex residual.tex count.tex scale.tex strict.tex policies.tex lift.tex exposure.tex span.tex risk.tex means.tex ledger.tex packing.tex sparse.tex mixture.tex
BIB :=
ASSETS :=
include ../paper.mk

.PHONY: compact
compact: check
	gs -q -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dCompatibilityLevel=1.5 -dSubsetFonts=true -sOutputFile=compact.pdf scan.pdf
	mv compact.pdf scan.pdf
