#!/usr/bin/env bash
# Lee etiquetas de releases por stdin y escribe, una por línea, las que hay que borrar.
# Se conservan: las 90 más recientes (por cantidad) y la primera existente de cada mes. Las etiquetas que no son respaldo-AAAA-MM-DD[-HHMM] se ignoran.
set -euo pipefail
{ grep -E '^respaldo-[0-9]{4}-[0-9]{2}-[0-9]{2}(-[0-9]{4})?$' || true; } | LC_ALL=C sort -u | awk -v n=90 '
  { t[NR] = $0; m = substr($0, 10, 7); primero[NR] = !(m in visto); visto[m] = 1 }
  END { for (i = 1; i <= NR; i++) if (!primero[i] && i <= NR - n) print t[i] }'
