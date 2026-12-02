#!/usr/bin/env bash
set -euo pipefail

PACKAGE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET_DIR="${1:-$HOME/softlab-neutral-prompts}"

mkdir -p "$TARGET_DIR"
cp "$PACKAGE_DIR"/prompts/*.md "$TARGET_DIR"/

echo "Prompts copiados en: $TARGET_DIR"
echo "Siguiente paso: abre START_HERE.md y ejecuta el kickoff con el agente orquestador."
