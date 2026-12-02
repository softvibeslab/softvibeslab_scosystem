#!/usr/bin/env bash
set -euo pipefail

# Verificador de paquete neutral (bash puro, sin dependencias de Python).
# La lista de terminos prohibidos NO se incluye en el paquete: se lee desde un
# archivo externo opcional para no filtrar nombres reales dentro del entregable.
#
# Uso:
#   ./install/verify-neutral-package.sh [ROOT_DIR] [BLOCKLIST_FILE] [ALLOWLIST_FILE]
#
# BLOCKLIST_FILE: archivo de texto con un termino por linea (clientes, repos,
# personas, productos). Si no se entrega, se busca install/neutral-blocklist.txt.
# Manten ese archivo fuera del paquete compartible (gitignore).
# ALLOWLIST_FILE: excepciones documentadas al bloqueo por extension; una ruta
# relativa por linea, `#` comenta. Default: install/neutral-allowlist.txt.

ROOT_DIR="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
BLOCKLIST_FILE="${2:-$ROOT_DIR/install/neutral-blocklist.txt}"
ALLOWLIST_FILE="${3:-$ROOT_DIR/install/neutral-allowlist.txt}"

if [ ! -d "$ROOT_DIR" ]; then
  echo "No existe el directorio: $ROOT_DIR" >&2
  exit 1
fi

echo "Verificando paquete neutral: $ROOT_DIR"

blocked_ext_regex='\.(pdf|docx|pptx|zip|sql)$'
fail=0

is_allowed() { # is_allowed <ruta relativa con />
  [ -f "$ALLOWLIST_FILE" ] || return 1
  grep -Fxq -- "$1" <(grep -v '^\s*#' "$ALLOWLIST_FILE" | sed 's|\\|/|g; s/[[:space:]]*$//')
}

[ -f "$ALLOWLIST_FILE" ] && echo "Aplicando excepciones documentadas: $ALLOWLIST_FILE"

# 1. Archivos con extension bloqueada o bases de datos crudas.
while IFS= read -r path; do
  base="$(basename "$path")"
  if printf '%s' "$path" | grep -Eiq "$blocked_ext_regex" || printf '%s' "$base" | grep -q '^db\.db'; then
    rel="${path#$ROOT_DIR/}"
    if is_allowed "$rel"; then
      echo "Excepcion documentada (allowlist): $rel"
      continue
    fi
    echo "Archivo no permitido: $rel"
    fail=1
  fi
done < <(find "$ROOT_DIR" -type f)

# 2. Terminos no neutrales, solo si hay lista negra externa.
if [ -f "$BLOCKLIST_FILE" ]; then
  echo "Aplicando lista negra externa: $BLOCKLIST_FILE"
  while IFS= read -r term; do
    [ -z "$term" ] && continue
    case "$term" in \#*) continue ;; esac
    while IFS= read -r match; do
      # No escanear la propia lista negra.
      [ "$match" = "$BLOCKLIST_FILE" ] && continue
      echo "Referencia no neutral detectada: ${match#$ROOT_DIR/} (termino: $term)"
      fail=1
    done < <(grep -RIil --exclude-dir=.git --exclude="$(basename "$BLOCKLIST_FILE")" -- "$term" "$ROOT_DIR" || true)
  done < "$BLOCKLIST_FILE"
else
  echo "Aviso: no hay lista negra ($BLOCKLIST_FILE). Se omite el escaneo de terminos."
fi

# 3. Estructura minima requerida.
required=(
  "START_HERE.md"
  "INSTALL_ECOSYSTEM.md"
  "core/principles.md"
  "core/feature-lifecycle.md"
  "core/trust5-checklist.md"
  "agents-neutral/README.md"
  "layer-packs/backend/LAYER_PROFILE.yml"
  "layer-packs/frontend/LAYER_PROFILE.yml"
  "layer-packs/android/LAYER_PROFILE.yml"
  "layer-packs/maui/LAYER_PROFILE.yml"
  "database-context/database-context-policy.md"
  "docs/project-isolation.md"
)
for rel in "${required[@]}"; do
  if [ ! -f "$ROOT_DIR/$rel" ]; then
    echo "Falta archivo requerido: $rel" >&2
    fail=1
  fi
done

if [ "$fail" -ne 0 ]; then
  echo "RESULTADO: el paquete NO paso la verificacion." >&2
  exit 1
fi

echo "OK: estructura minima completa y sin binarios ni terminos bloqueados."
