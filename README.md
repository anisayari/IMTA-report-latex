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
Sans Make, utilise `sh build-report.sh` dans un terminal POSIX. Le script
travaille dans un dossier temporaire du projet, exécute BibTeX et
`makeglossaries` seulement si le document en a besoin, puis remplace
`report.pdf` une fois la dernière passe réussie. En cas d’erreur, le PDF
précédent reste disponible. Les diagnostics s’affichent dans le terminal.

Pour vérifier l’installation, `make test` compile deux rapports fictifs et
contrôle la conservation du PDF après une erreur de bibliographie.
Ce test nécessite également `pdftotext` du paquet `poppler-utils`.

Sans terminal POSIX, pour le modèle complet, exécute les commandes
ci-dessous dans une copie de travail. Cette méthode écrit directement
dans `report.pdf`.

```sh
xelatex -no-shell-escape -halt-on-error report.tex
bibtex report
makeglossaries report
xelatex -no-shell-escape -halt-on-error report.tex
xelatex -no-shell-escape -halt-on-error report.tex
```

Dans Overleaf, choisis `report.tex` comme document principal et XeLaTeX
comme compilateur. Les polices sont chargées depuis `fonts/`. Le fichier
`IMTA_report.pdf` est l’exemple historique.

## Personnaliser le rapport

- Renseigne le titre, le nom, les dates et les logos dans
  `frontmatter/coverpage.tex`. Les logos sont facultatifs. Les images trop
  grandes sont réduites en conservant leurs proportions.
- Adapte le résumé et les remerciements dans `frontmatter/`.
- Ajoute les chapitres à `chapters/` puis déclare-les dans `report.tex`.
- Complète `references.bib` pour les citations et `chapters/glossary.tex`
  pour les termes du glossaire.
