TEX := window.tex
SECTIONS := path.tex mixture.tex finite.tex periods.tex tail.tex gaps.tex retry.tex budget.tex cost.tex
BIB :=
ASSETS :=
include ../paper.mk

.PHONY: compact
compact: check
	gs -q -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dCompatibilityLevel=1.5 -dSubsetFonts=true -sOutputFile=compact.pdf window.pdf
	mv compact.pdf window.pdf
