#!/usr/bin/env bash
set -euo pipefail

TEX="${1:-section4_beamer.tex}"
BASE="$(basename "${TEX%.tex}")"
BUILD_DIR="build"

if ! command -v pdflatex >/dev/null 2>&1; then
  echo "pdflatex not found. Install TeX Live (e.g. 'sudo apt install texlive-latex-extra texlive-science')" >&2
  exit 1
fi

mkdir -p "$BUILD_DIR"

if command -v latexmk >/dev/null 2>&1; then
  # latexmk reruns pdflatex as many times as needed
  latexmk -pdf -outdir="$BUILD_DIR" -interaction=nonstopmode -halt-on-error "$TEX"
  latexmk -c -outdir="$BUILD_DIR" "$TEX" >/dev/null   # remove auxiliary files, keep the PDF
else
  # Fallback: two passes resolve beamer's navigation and references
  pdflatex -output-directory="$BUILD_DIR" -interaction=nonstopmode -halt-on-error "$TEX"
  pdflatex -output-directory="$BUILD_DIR" -interaction=nonstopmode -halt-on-error "$TEX"
  rm -f "$BUILD_DIR/$BASE".{aux,log,nav,out,snm,toc}
fi

echo "Built $BUILD_DIR/$BASE.pdf"