#!/usr/bin/env bash
# Compila cv_en.tex y cv_ru.tex con xelatex, limpia archivos auxiliares,
# y avisa el número de páginas de cada PDF resultante.
#
# Uso:
#   ./compile.sh          # compila ambos (en + ru)
#   ./compile.sh en       # compila solo cv_en.tex
#   ./compile.sh ru       # compila solo cv_ru.tex

set -uo pipefail
cd "$(dirname "$0")"

TARGETS=("cv_en" "cv_ru")
if [[ "${1:-}" == "en" ]]; then
    TARGETS=("cv_en")
elif [[ "${1:-}" == "ru" ]]; then
    TARGETS=("cv_ru")
fi

FAILED=0

for name in "${TARGETS[@]}"; do
    tex="${name}.tex"
    if [[ ! -f "$tex" ]]; then
        echo "!! No encontrado: $tex"
        FAILED=1
        continue
    fi

    echo "==> Compilando $tex ..."

    # xelatex dos pasadas (por si hay referencias cruzadas / hyperref)
    if ! xelatex -interaction=nonstopmode -halt-on-error "$tex" > "${name}.compile.log" 2>&1; then
        echo "   ERROR compilando $tex — revisa ${name}.compile.log"
        tail -30 "${name}.compile.log"
        FAILED=1
        continue
    fi
    xelatex -interaction=nonstopmode -halt-on-error "$tex" >> "${name}.compile.log" 2>&1

    # Número de páginas: preferimos pdfinfo si está instalado (más confiable),
    # si no, lo sacamos del propio log de xelatex como respaldo.
    if command -v pdfinfo >/dev/null 2>&1; then
        pages=$(pdfinfo "${name}.pdf" 2>/dev/null | awk '/^Pages:/{print $2}')
    else
        pages=$(grep -oP 'Output written on .*\(\K[0-9]+(?= page)' "${name}.compile.log" | tail -1)
    fi
    echo "   OK -> ${name}.pdf (${pages:-?} pagina(s))"

    if [[ "${pages:-0}" != "1" ]]; then
        echo "   ADVERTENCIA: ${name}.pdf tiene ${pages:-?} paginas, no 1. Revisa espaciado/contenido."
    fi

    # limpiar auxiliares, dejar el .log de compilación por si algo falla
    rm -f "${name}.aux" "${name}.out"
done

echo ""
if [[ "$FAILED" -eq 0 ]]; then
    echo "Listo. PDFs generados en $(pwd)"
else
    echo "Terminó con errores — revisa los mensajes arriba."
    exit 1
fi