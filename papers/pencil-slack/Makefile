TEX := slack.tex
SECTIONS := access.tex lower.tex fixed.tex trap.tex deficits.tex unseen.tex combine.tex policies.tex lift.tex exposure.tex failure.tex means.tex ledger.tex
BIB :=
ASSETS :=
include ../paper.mk

.PHONY: compact
compact: check
	gs -q -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dCompatibilityLevel=1.5 -dSubsetFonts=true -sOutputFile=compact.pdf slack.pdf
	mv compact.pdf slack.pdf
