#!/usr/bin/env bash
# Abre el onboarding en el navegador (macOS y Linux).
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET="$ROOT_DIR/OPEN_ME_FIRST.html"

if command -v open >/dev/null 2>&1; then
  open "$TARGET"          # macOS
elif command -v xdg-open >/dev/null 2>&1; then
  xdg-open "$TARGET"      # Linux
else
  echo "Abre manualmente en tu navegador: $TARGET"
fi
