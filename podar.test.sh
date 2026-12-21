#!/usr/bin/env bash
# Autoprueba de podar.sh. Sale con código distinto de 0 si algún caso falla.
set -euo pipefail
cd "$(dirname "$0")"
FALLOS=0
dias() { for ((i = 0; i < $2; i++)); do echo "respaldo-$(date -d "$1 + $i days" +%F)"; done; }
caso() { # esperado, descripción; entrada por stdin
  local obtenido; obtenido=$(bash ./podar.sh)
  if [ "$obtenido" = "$1" ]; then echo "ok   $2"; else echo "FALLA $2"; diff <(echo "$1") <(echo "$obtenido") || true; FALLOS=$((FALLOS + 1)); fi
}
nombres() { printf 'respaldo-2026-01-%02d\n' "$@"; }

# 1. menos de 90: no se borra nada
dias 2026-01-01 60 | caso "" "menos de 90 no borra nada"
# 2. 100 días seguidos: se borran los 9 más viejos que no son del día 1 (el 1-ene se queda)
dias 2026-01-01 100 | caso "$(nombres 2 3 4 5 6 7 8 9 10)" "100 días: borra los 9 viejos salvo el primero del mes"
# 3. hueco el día 1 (dic empieza el 2) y cambio de mes: se queda el primero que exista de cada mes
{ echo respaldo-2025-12-02; echo respaldo-2025-12-03; dias 2026-01-01 100; } | caso "$(echo respaldo-2025-12-03; nombres 2 3 4 5 6 7 8 9 10)" "hueco el día 1 y cambio de mes"
# 4. varios el mismo día: se queda el primero del mes (el de la mañana) y se borran los otros
{ echo respaldo-2026-01-05-1830; echo respaldo-2026-01-05-0717; echo respaldo-2026-01-05-1200; dias 2026-02-01 90; } | caso "$(printf 'respaldo-2026-01-05-%s\n' 1200 1830)" "varios el mismo día"
# 5. etiquetas ajenas: se ignoran y no cuentan entre las 90
{ echo latest; echo v1.0; echo respaldo-mal; echo respaldo-2026-1-1; echo respaldo-2026-01-01-12; dias 2026-01-01 100; } | caso "$(nombres 2 3 4 5 6 7 8 9 10)" "etiquetas ajenas ignoradas"
# 6. entrada vacía
: | caso "" "entrada vacía"

[ "$FALLOS" -eq 0 ] || { echo "$FALLOS caso(s) fallaron"; exit 1; }
echo "podar.test.sh: todo bien"
