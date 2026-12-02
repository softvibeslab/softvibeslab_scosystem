#!/usr/bin/env bash
set -euo pipefail

# Valida que los endpoints referenciados en una SPEC (CP2) existan en un contrato OpenAPI.
# Lint best-effort: ayuda a que el codigo/contrato cumpla el spec, no reemplaza un validador OpenAPI formal.
#
# Uso:
#   ./install/verify-openapi.sh <cp2-spec.md> <openapi.(yaml|yml|json)>

SPEC="${1:-}"
OAS="${2:-}"

if [ -z "$SPEC" ] || [ -z "$OAS" ]; then
  echo "Uso: ./install/verify-openapi.sh <cp2-spec.md> <openapi.(yaml|yml|json)>" >&2
  exit 1
fi
[ -f "$SPEC" ] || { echo "No existe spec: $SPEC" >&2; exit 1; }
[ -f "$OAS" ]  || { echo "No existe openapi: $OAS" >&2; exit 1; }

# Paths declarados en el OpenAPI: lineas tipo "  /ruta:" o '"/ruta":'.
oas_paths="$(grep -oE '(^|[[:space:]"])/[A-Za-z0-9/_{}.-]+:' "$OAS" | sed -E 's/[[:space:]"]//g; s/:$//' | sort -u)"

# Endpoints referenciados en el spec: tras un metodo HTTP, tomar el /path (sin query).
spec_eps="$(grep -oE '(GET|POST|PUT|PATCH|DELETE)[[:space:]]+`?/[A-Za-z0-9/_{}.-]+' "$SPEC" \
  | sed -E 's/^(GET|POST|PUT|PATCH|DELETE)[[:space:]]+`?//' | sort -u)"

if [ -z "$spec_eps" ]; then
  echo "Aviso: el spec no declara endpoints con metodo HTTP; nada que validar."
  exit 0
fi

echo "Endpoints en spec: $(printf '%s\n' "$spec_eps" | grep -c .)"
echo "Paths en OpenAPI:  $(printf '%s\n' "$oas_paths" | grep -c .)"

missing=0
while IFS= read -r ep; do
  [ -z "$ep" ] && continue
  # match si el OpenAPI tiene un path igual al base del endpoint del spec.
  if printf '%s\n' "$oas_paths" | grep -qxF "$ep"; then
    echo "OK   $ep"
  else
    echo "FALTA en OpenAPI: $ep"
    missing=1
  fi
done <<< "$spec_eps"

if [ "$missing" -ne 0 ]; then
  echo "RESULTADO: el OpenAPI no cubre todos los endpoints del spec." >&2
  exit 1
fi
echo "OK: el OpenAPI cubre los endpoints declarados en el spec."
