.PHONY: report
report:
	xelatex -no-shell-escape -halt-on-error -interaction=nonstopmode report.tex
	bibtex report
	makeglossaries report
	xelatex -no-shell-escape -halt-on-error -interaction=nonstopmode report.tex
	xelatex -no-shell-escape -halt-on-error -interaction=nonstopmode report.tex
