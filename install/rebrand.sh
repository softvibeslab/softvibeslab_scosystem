#!/usr/bin/env bash
set -euo pipefail

# Reemplaza la marca neutra del paquete ("Softlab")
# por la de tu organizacion. La metodologia no cambia; solo el nombre.
#
# Uso:
#   ./install/rebrand.sh "<Nuevo Nombre>"
#
# Ejemplo:
#   ./install/rebrand.sh "Acme 360"   # "Softlab" -> "Acme 360"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NEW="${1:-}"

if [ -z "$NEW" ]; then
  echo 'Uso: ./install/rebrand.sh "<Nuevo Nombre>"' >&2
  exit 1
fi

count=0
while IFS= read -r f; do
  # No tocar el propio script de rebrand.
  case "$f" in */install/rebrand.*) continue ;; esac
  if grep -Iq 'Softlab' "$f" 2>/dev/null; then
    sed -i "s/Softlab/${NEW//\//\\/}/g" "$f"
    echo "rebrand: ${f#"$ROOT_DIR"/}"
    count=$((count + 1))
  fi
done < <(find "$ROOT_DIR" -type f \( -name '*.md' -o -name '*.html' -o -name '*.yml' -o -name '*.sh' -o -name '*.ps1' -o -name '*.svg' -o -name '*.mdc' \) -not -path '*/.git/*')

echo "OK: marca actualizada en $count archivo(s)."
echo "Revisa rutas de salida de copy-neutral-prompts.* si dependian del nombre anterior."
