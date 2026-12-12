#!/bin/sh
set -eu

work=$(mktemp -d)
work=$(cd "$work" && pwd)
trap 'rm -rf "$work"' EXIT
trap 'exit 1' HUP INT TERM
cp -R Makefile build-report.sh IMTA-report.cls fltpage.sty fonts "$work/"
cd "$work"

build() {
    make report >build.log 2>&1 || { tail -n 40 build.log; exit 1; }
    pdftotext report.pdf report.txt
    grep -Fq 'Rapport fictif' report.txt
    if grep -Fq 'Overfull \hbox' build.log || grep -Fq '??' report.txt; then
        echo 'Unexpected overflow or unresolved cross-reference' >&2
        exit 1
    fi
}

# Deliberately leave stale files from a previous in-place build.
for extension in aux bbl gls toc; do
    printf '%s\n' '\errmessage{Stale auxiliary file read}' >"report.$extension"
done
cat >cover.tex <<'EOF'
\title{Rapport fictif}
\author{Exemple}
\degreemonth{Mars}\degreeyear{2026}
\documenttype{Exemple}\department{Informatique}
EOF
cat >report.tex <<'EOF'
\documentclass{IMTA-report}
\input{cover}
\begin{document}
\maketitle
\chapter{Brouillon}
Texte sans citation ni logo.
\end{document}
EOF
build
grep -Fq 'Brouillon' report.txt

mkdir -p chapters/part
cat >chapters/part/example.tex <<'EOF'
\chapter{Exemple}\label{chap:example}
Un terme \gls{example} avec sa source \cite{entry}.
EOF
cat >references.bib <<'EOF'
@book{entry, title={ReferenceTest}, author={Auteur, A.}, year={2026}, publisher={Test}}
EOF
cat >report.tex <<'EOF'
\documentclass{IMTA-report}
\input{cover}
\schoollogo{\rule{25cm}{6cm}}
\enterpriselogo{\rule{25cm}{6cm}}
\decologo{\rule{25cm}{12cm}}
\makeglossaries
\newglossaryentry{example}{name={Exemple},description={DefinitionTest}}
\begin{document}
\maketitle
\tableofcontents
Voir le chapitre \ref{chap:example}.
\include{chapters/part/example}
\printglossary[title=Glossaire]
\bibliographystyle{plainnat}
\bibliography{references}
\end{document}
EOF
build
grep -iq 'definitiontest' report.txt
grep -iq 'referencetest' report.txt

# Fail after the first XeLaTeX pass and verify that the last PDF survives.
cp report.pdf previous.pdf
mv references.bib missing.bib
if make report >build.log 2>&1; then
    echo 'Expected a missing bibliography to fail' >&2
    exit 1
fi
cmp previous.pdf report.pdf
test -z "$(find . -type d -name 'report-build.*')"
echo 'Draft, glossary, bibliography, oversized artwork and failed rebuild checked.'
