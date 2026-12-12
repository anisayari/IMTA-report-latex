#!/bin/sh
set -eu

# Use the same filesystem as report.pdf so the last successful PDF survives
# both a failed compilation and an interrupted bibliography or glossary pass.
build=$(mktemp -d report-build.XXXXXXXX)
trap 'rm -rf "$build"' EXIT
trap 'exit 1' HUP INT TERM

# Mirror the folders used by \include for its per-chapter .aux files.
for tree in chapters endmatter frontmatter; do
    if [ -d "$tree" ]; then
        find "$tree" -type d -exec mkdir -p "$build/{}" \;
    fi
done

# TeX can otherwise read stale files from an earlier in-place build.
for extension in aux bbl gls lof lot out toc; do
    : > "$build/report.$extension"
done

compile() {
    xelatex -no-shell-escape -halt-on-error -interaction=nonstopmode \
        -output-directory="$build" "$@" report.tex
}

has_aux_command() {
    [ -n "$(find "$build" -name '*.aux' -exec grep -Fl "$1" {} +)" ]
}

compile -no-pdf
if has_aux_command '\bibdata{' && has_aux_command '\citation{'; then
    (cd "$build" && BIBINPUTS="../:${BIBINPUTS:-}" BSTINPUTS="../:${BSTINPUTS:-}" bibtex report)
fi
if [ -s "$build/report.glo" ]; then
    makeglossaries -d "$build" report
fi
compile -no-pdf
compile
test -s "$build/report.pdf"
test ! -d report.pdf
mv -f "$build/report.pdf" report.pdf
