TEX := floor.tex
SECTIONS := access.tex lower.tex controls.tex trap.tex deficits.tex unseen.tex combine.tex cells.tex concentrate.tex budget.tex reflect.tex index.tex suffix.tex uniform.tex longer.tex overview.tex safeguards.tex policies.tex lift.tex exposure.tex span.tex risk.tex means.tex ledger.tex pipeline.tex directory.tex traverse.tex output.tex conclusion.tex
BIB :=
ASSETS :=
include ../paper.mk

.PHONY: compact
compact: check
	gs -q -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dCompatibilityLevel=1.5 -dSubsetFonts=true -sOutputFile=compact.pdf floor.pdf
	mv compact.pdf floor.pdf
