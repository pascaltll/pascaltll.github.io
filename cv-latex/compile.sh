#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

DIRS=("research" "engineering")

for dir in "${DIRS[@]}"; do
  [ -d "$dir" ] || continue
  shopt -s nullglob
  tex_files=("$dir"/*.tex)
  shopt -u nullglob

  for tex in "${tex_files[@]}"; do
    base="$(basename "$tex" .tex)"
    echo "==> Compilando $tex..."
    xelatex -interaction=nonstopmode -halt-on-error -output-directory="$dir" "$tex" >/dev/null
    xelatex -interaction=nonstopmode -halt-on-error -output-directory="$dir" "$tex" >/dev/null

    # Limpia archivos auxiliares dentro de la subcarpeta dejando solo .tex y .pdf
    rm -f "$dir/$base.aux" "$dir/$base.log" "$dir/$base.out" "$dir/$base.toc" "$dir/$base.fls" "$dir/$base.fdb_latexmk" "$dir/$base.synctex.gz"
    echo "    OK -> $dir/$base.pdf"
  done
done

# Opcional: sincronizar el CV de investigación en ruso con assets/cv_ru.pdf
# cp -f research/cv_research_ru.pdf ../assets/cv_ru.pdf

echo "Compilación completa."
