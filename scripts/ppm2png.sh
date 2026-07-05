#!/usr/bin/env bash
# Единственная внешняя зависимость во всём проекте: конвертация PPM->PNG.
# Использует pnmtopng (netpbm), при отсутствии — ImageMagick convert.
set -euo pipefail

IN="${1:?usage: ppm2png.sh input.ppm output.png}"
OUT="${2:?usage: ppm2png.sh input.ppm output.png}"

if command -v pnmtopng >/dev/null 2>&1; then
    pnmtopng "$IN" > "$OUT"
elif command -v convert >/dev/null 2>&1; then
    convert "$IN" "$OUT"
else
    echo "Нужен пакет netpbm (pnmtopng) или imagemagick (convert)" >&2
    exit 1
fi
