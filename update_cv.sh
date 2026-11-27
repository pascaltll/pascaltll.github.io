#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CV_DIR="$ROOT_DIR/cv-latex"
ASSETS_DIR="$ROOT_DIR/assets"

mkdir -p "$ASSETS_DIR"

if [[ -f "$CV_DIR/compile.sh" ]]; then
  echo "Running cv-latex/compile.sh..."
  (cd "$CV_DIR" && bash ./compile.sh)
else
  for lang in ru en; do
    tex_file="$CV_DIR/cv_${lang}.tex"
    log_file="$CV_DIR/cv_${lang}.compile.log"
    echo "Compiling $tex_file with xelatex..."
    xelatex -interaction=nonstopmode -output-directory="$CV_DIR" "$tex_file" > "$log_file" 2>&1
    xelatex -interaction=nonstopmode -output-directory="$CV_DIR" "$tex_file" >> "$log_file" 2>&1
  done
fi

for pdf_name in cv_en.pdf cv_ru.pdf; do
  if [[ ! -f "$CV_DIR/$pdf_name" ]]; then
    echo "Error: expected $CV_DIR/$pdf_name was not generated." >&2
    exit 1
  fi
  cp -f "$CV_DIR/$pdf_name" "$ASSETS_DIR/$pdf_name"
done

echo "CVs compiled and synced to $ASSETS_DIR (cv_en.pdf and cv_ru.pdf)."
