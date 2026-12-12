TEX := ceiling.tex
SECTIONS := rules.tex lower.tex trap.tex deficits.tex unseen.tex combine.tex early.tex four.tex bound.tex epochs.tex masks.tex guard.tex fallback.tex scan.tex audit.tex affine.tex thin.tex deduction.tex reference.tex lift.tex local.tex animals.tex region.tex design.tex dict.tex policies.tex clip.tex exposure.tex span.tex profiles.tex risk.tex timeout.tex truncate.tex means.tex ledger.tex search.tex
BIB :=
ASSETS :=
include ../paper.mk

.PHONY: compact
compact: check
	gs -q -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dCompatibilityLevel=1.5 -dSubsetFonts=true -sOutputFile=compact.pdf ceiling.pdf
	mv compact.pdf ceiling.pdf
