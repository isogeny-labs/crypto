TEX := visibility.tex
SECTIONS := rules.tex lower.tex raw.tex trap.tex dense.tex cover.tex occupancy.tex continuation.tex universal.tex epochs.tex masks.tex guard.tex fallback.tex scan.tex audit.tex affine.tex thin.tex deduction.tex reference.tex lift.tex local.tex animals.tex region.tex design.tex dict.tex policies.tex exposure.tex span.tex risk.tex truncate.tex means.tex ledger.tex search.tex
BIB :=
ASSETS :=
include ../paper.mk

.PHONY: compact
compact: check
	gs -q -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dCompatibilityLevel=1.5 -dSubsetFonts=true -sOutputFile=compact.pdf visibility.pdf
	mv compact.pdf visibility.pdf
