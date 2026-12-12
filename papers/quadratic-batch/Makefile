TEX := batch.tex
SECTIONS := law.tex controls.tex finite.tex couple.tex giant.tex tail.tex means.tex long.tex cost.tex scope.tex
BIB :=
ASSETS :=
include ../paper.mk

.PHONY: compact
compact: check
	gs -q -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dCompatibilityLevel=1.5 -dSubsetFonts=true -sOutputFile=compact.pdf batch.pdf
	mv compact.pdf batch.pdf
