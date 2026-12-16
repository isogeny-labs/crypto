TEX := confidence.tex
SECTIONS := path.tex profile.tex boundary.tex errors.tex thin.tex plateau.tex third.tex ties.tex fourth.tex fresh.tex cost.tex stopping.tex
BIB :=
ASSETS :=
include ../paper.mk

.PHONY: compact
compact: check
	gs -q -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dCompatibilityLevel=1.5 -dSubsetFonts=true -sOutputFile=compact.pdf confidence.pdf
	mv compact.pdf confidence.pdf
