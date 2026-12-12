TEX := joint.tex
SECTIONS := access.tex lower.tex controls.tex trap.tex deficits.tex unseen.tex combine.tex transcript.tex short.tex posterior.tex spectrum.tex deletion.tex sample.tex marks.tex residual.tex count.tex randomcut.tex integrated.tex mixture.tex strict.tex overview.tex safeguards.tex policies.tex lift.tex exposure.tex span.tex risk.tex means.tex ledger.tex pipeline.tex directory.tex traverse.tex output.tex switch.tex tradeoff.tex
BIB :=
ASSETS :=
include ../paper.mk

.PHONY: compact
compact: check
	gs -q -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dCompatibilityLevel=1.5 -dSubsetFonts=true -sOutputFile=compact.pdf joint.pdf
	mv compact.pdf joint.pdf
