TEX := interior.tex
SECTIONS := access.tex lower.tex controls.tex trap.tex deficits.tex unseen.tex combine.tex policies.tex lift.tex exposure.tex span.tex risk.tex means.tex ledger.tex
BIB :=
ASSETS :=
include ../paper.mk

.PHONY: compact
compact: check
	gs -q -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dCompatibilityLevel=1.5 -dSubsetFonts=true -sOutputFile=compact.pdf interior.pdf
	mv compact.pdf interior.pdf
