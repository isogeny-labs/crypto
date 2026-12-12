TEX := retention.tex
SECTIONS := access.tex lower.tex controls.tex trap.tex deficits.tex unseen.tex combine.tex posterior.tex distances.tex omissions.tex coding.tex policies.tex lift.tex exposure.tex span.tex risk.tex means.tex ledger.tex packing.tex
BIB :=
ASSETS :=
include ../paper.mk

.PHONY: compact
compact: check
	gs -q -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dCompatibilityLevel=1.5 -dSubsetFonts=true -sOutputFile=compact.pdf retention.pdf
	mv compact.pdf retention.pdf
