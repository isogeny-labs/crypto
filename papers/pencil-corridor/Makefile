TEX := corridor.tex
SECTIONS := access.tex lower.tex controls.tex trap.tex deficits.tex unseen.tex combine.tex cells.tex concentrate.tex budget.tex reflect.tex index.tex suffix.tex uniform.tex longer.tex affine.tex thin.tex deduction.tex reference.tex lift.tex local.tex animals.tex region.tex overview.tex safeguards.tex policies.tex exposure.tex span.tex risk.tex truncate.tex means.tex pipeline.tex directory.tex search.tex checker.tex ledger.tex conclusion.tex
BIB :=
ASSETS :=
include ../paper.mk

.PHONY: compact
compact: check
	gs -q -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dCompatibilityLevel=1.5 -dSubsetFonts=true -sOutputFile=compact.pdf corridor.pdf
	mv compact.pdf corridor.pdf
