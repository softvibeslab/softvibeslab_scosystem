#!/usr/bin/env bash
set -euo pipefail

# Crea un layer pack nuevo desde layer-packs/_template/.
# Uso:
#   ./install/scaffold-layer.sh <nombre> <runtime>
# Ejemplo:
#   ./install/scaffold-layer.sh embedded rtos-c

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NAME="${1:-}"
RUNTIME="${2:-}"

if [ -z "$NAME" ] || [ -z "$RUNTIME" ]; then
  echo "Uso: ./install/scaffold-layer.sh <nombre> <runtime>" >&2
  exit 1
fi

SRC="$ROOT_DIR/layer-packs/_template"
DEST="$ROOT_DIR/layer-packs/$NAME"
if [ -e "$DEST" ]; then
  echo "Ya existe la capa: $DEST" >&2
  exit 1
fi

cp -R "$SRC" "$DEST"
for f in "$DEST"/*; do
  sed -i -e "s/__LAYER__/$NAME/g" -e "s/__RUNTIME__/$RUNTIME/g" "$f"
done

echo "OK: capa creada en layer-packs/$NAME (runtime: $RUNTIME)"
echo "Siguiente: ajusta primary_agents, required_contracts, required_gates y database_context."
echo "Recuerda declararla en team-bootstrap/project-profile.yml (active_layers) y en layer-packs/README.md."
