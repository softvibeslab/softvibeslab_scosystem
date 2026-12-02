#!/usr/bin/env bash
set -euo pipefail

# Crea un change ai-specs desde ai-specs/changes/_template/.
# Uso:
#   ./install/scaffold-ai-spec.sh <change-name>

PACKAGE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [ "$(basename "$PACKAGE_DIR")" = ".softlab" ]; then
  WORKSPACE_ROOT="$(dirname "$PACKAGE_DIR")"
  INSTALLED=1
else
  WORKSPACE_ROOT="$PACKAGE_DIR"
  INSTALLED=0
fi
NAME="${1:-}"

if [ -z "$NAME" ]; then
  echo "Uso: ./install/scaffold-ai-spec.sh <change-name>" >&2
  exit 1
fi

SRC="$PACKAGE_DIR/ai-specs/changes/_template"
DEST="$WORKSPACE_ROOT/ai-specs/changes/$NAME"
if [ -e "$DEST" ]; then
  echo "Ya existe el change: $DEST" >&2
  exit 1
fi

mkdir -p "$(dirname "$DEST")"
cp -R "$SRC" "$DEST"
echo "OK: change ai-specs creado en ai-specs/changes/$NAME"
echo "Artefactos: proposal.md, specs/spec.md, design.md, tasks.md, verification-summary.md"
if [ "$INSTALLED" -eq 1 ]; then
  echo "Mapa de etapas a CP0-CP5: .softlab/ai-specs/mapping-cp0-cp5.md"
  echo "Nota: el change vive en la raiz del producto; versionalo con su codigo y evidencia."
else
  echo "Mapa de etapas a CP0-CP5: ai-specs/mapping-cp0-cp5.md"
  echo "Nota: en el paquete fuente, usa este modo solo para mantenimiento del propio marco."
fi
