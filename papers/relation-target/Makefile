TEX := target.tex
SECTIONS := span.tex finite.tex typical.tex tails.tex full.tex work.tex prices.tex scope.tex
BIB :=
ASSETS :=
include ../paper.mk

.PHONY: compact
compact: check
	gs -q -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dCompatibilityLevel=1.5 -dSubsetFonts=true -sOutputFile=compact.pdf target.pdf
	mv compact.pdf target.pdf
