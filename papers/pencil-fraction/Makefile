TEX := fraction.tex
SECTIONS := access.tex floor.tex policy.tex lift.tex square.tex third.tex bill.tex limits.tex controls.tex
BIB :=
ASSETS :=
include ../paper.mk

.PHONY: compact
compact: check
	gs -q -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dCompatibilityLevel=1.5 -dSubsetFonts=true -sOutputFile=compact.pdf fraction.pdf
	mv compact.pdf fraction.pdf
