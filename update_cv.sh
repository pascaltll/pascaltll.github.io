#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CV_DIR="$ROOT_DIR/cv-latex"
ASSETS_DIR="$ROOT_DIR/assets"

mkdir -p "$ASSETS_DIR"

# Si la compilación falla, set -e detiene el script y no se copia nada
bash "$CV_DIR/compile.sh"

PDFS=(
  cv_en.pdf
  cv_ru.pdf
  cv_es.pdf
  research/cv_research_en.pdf
  research/cv_research_ru.pdf
  research/cv_research_es.pdf
  engineering/cv_engineering_en.pdf
  engineering/cv_engineering_ru.pdf
  engineering/cv_engineering_es.pdf
)

for pdf in "${PDFS[@]}"; do
  cp -f "$CV_DIR/$pdf" "$ASSETS_DIR/$(basename "$pdf")"
done

echo "CVs compiled and synced to $ASSETS_DIR (${#PDFS[@]} PDFs)."
