TEX := fourth.tex
SECTIONS := model.tex trap.tex scarcity.tex geometry.tex fixed.tex adapt.tex ledger.tex controls.tex
BIB :=
ASSETS :=
include ../paper.mk

.PHONY: compact
compact: check
	gs -q -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dCompatibilityLevel=1.5 -dSubsetFonts=true -sOutputFile=compact.pdf fourth.pdf
	mv compact.pdf fourth.pdf
