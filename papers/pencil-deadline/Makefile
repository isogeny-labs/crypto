TEX := deadline.tex
SECTIONS := access.tex lower.tex means.tex lift.tex policies.tex cuts.tex costs.tex controls.tex
BIB :=
ASSETS :=
include ../paper.mk

.PHONY: compact
compact: check
	gs -q -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dCompatibilityLevel=1.5 -dSubsetFonts=true -sOutputFile=compact.pdf deadline.pdf
	mv compact.pdf deadline.pdf
