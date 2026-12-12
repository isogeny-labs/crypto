TEX := stream.tex
SECTIONS := access.tex lower.tex controls.tex trap.tex deficits.tex unseen.tex combine.tex transcript.tex short.tex suffix.tex obstruction.tex peak.tex strict.tex overview.tex safeguards.tex policies.tex lift.tex exposure.tex span.tex risk.tex means.tex ledger.tex pipeline.tex directory.tex traverse.tex output.tex switch.tex mixture.tex
BIB :=
ASSETS :=
include ../paper.mk

.PHONY: compact
compact: check
	gs -q -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dCompatibilityLevel=1.5 -dSubsetFonts=true -sOutputFile=compact.pdf stream.pdf
	mv compact.pdf stream.pdf
