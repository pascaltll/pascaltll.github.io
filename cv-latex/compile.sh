#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

# Los nueve CV publicados (rutas relativas a cv-latex/, sin extensión)
CVS=(
  cv_en
  cv_ru
  cv_es
  research/cv_research_en
  research/cv_research_ru
  research/cv_research_es
  engineering/cv_engineering_en
  engineering/cv_engineering_ru
  engineering/cv_engineering_es
)

for cv in "${CVS[@]}"; do
  dir="$(dirname "$cv")"
  echo "==> Compilando $cv.tex..."
  for _ in 1 2; do
    if ! xelatex -interaction=nonstopmode -halt-on-error -output-directory="$dir" "$cv.tex" >/dev/null; then
      echo "Error al compilar $cv.tex; revisa $cv.log" >&2
      exit 1
    fi
  done

  # Limpia archivos auxiliares dejando solo .tex y .pdf
  rm -f "$cv".{aux,log,out,toc,fls,fdb_latexmk,synctex.gz}
  echo "    OK -> $cv.pdf"
done

echo "Compilación completa."
