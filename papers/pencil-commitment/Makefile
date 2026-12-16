TEX := commitment.tex
SECTIONS := access.tex trap.tex deficits.tex unseen.tex combine.tex walks.tex lift.tex contours.tex ledger.tex limits.tex
BIB :=
ASSETS :=
include ../paper.mk

.PHONY: compact
compact: check
	gs -q -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dCompatibilityLevel=1.5 -dSubsetFonts=true -sOutputFile=compact.pdf commitment.pdf
	mv compact.pdf commitment.pdf
