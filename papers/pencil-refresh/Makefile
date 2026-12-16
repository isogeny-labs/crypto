TEX := refresh.tex
SECTIONS := model.tex decision.tex drift.tex two.tex torus.tex contours.tex frontier.tex excess.tex schedule.tex ledger.tex controls.tex
BIB :=
ASSETS :=
include ../paper.mk

.PHONY: compact
compact: check
	gs -q -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dCompatibilityLevel=1.5 -dSubsetFonts=true -sOutputFile=compact.pdf refresh.pdf
	mv compact.pdf refresh.pdf
