# Modèle de rapport IMT Atlantique

Ce modèle LaTeX reprend la charte de [l’IMT Atlantique](https://www.imt-atlantique.fr/)
et une structure inspirée du modèle Harvard Thesis.

## Compiler en local

Utilise une distribution TeX Live récente avec XeLaTeX, BibTeX, les paquets
LaTeX supplémentaires et `makeglossaries`. Le paquet de langue française est
recommandé pour la typographie et la césure. Sur Debian ou Ubuntu, les
paquets correspondants sont `texlive-xetex`, `texlive-latex-extra`,
`texlive-lang-french`, `texlive-fonts-recommended` et `texlive-plain-generic`.

À la racine du dépôt, lance `make report` pour produire `report.pdf`.
En l’absence de Make, exécute les commandes dans cet ordre.

```sh
xelatex -halt-on-error report.tex
bibtex report
makeglossaries report
xelatex -halt-on-error report.tex
xelatex -halt-on-error report.tex
```

Dans Overleaf, choisis `report.tex` comme document principal et XeLaTeX
comme compilateur. Les polices sont chargées depuis `fonts/`. Le fichier
`IMTA_report.pdf` est l’exemple historique.

## Personnaliser le rapport

- Renseigne le titre, le nom, les dates et les logos dans
  `frontmatter/coverpage.tex`.
- Adapte le résumé et les remerciements dans `frontmatter/`.
- Ajoute les chapitres à `chapters/` puis déclare-les dans `report.tex`.
- Complète `references.bib` pour les citations et `chapters/glossary.tex`
  pour les termes du glossaire.
