#!/usr/bin/env bash
set -euo pipefail

# Instala los git hooks del Softlab en el repo actual.
# Uso: ./install/install-hooks.sh

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"

# En un repo de producto el paquete vive en <repo>/.softlab/: el .git esta un nivel arriba.
if [ "$(basename "$ROOT_DIR")" = ".softlab" ]; then
  ROOT_DIR="$(dirname "$ROOT_DIR")"
fi

if [ ! -d "$ROOT_DIR/.git" ]; then
  echo "No es un repo git ($ROOT_DIR). Ejecuta 'git init' primero." >&2
  exit 1
fi

mkdir -p "$ROOT_DIR/.git/hooks"
cp "$SCRIPT_DIR/hooks/pre-commit" "$ROOT_DIR/.git/hooks/pre-commit"
chmod +x "$ROOT_DIR/.git/hooks/pre-commit"

echo "OK: hook pre-commit instalado en .git/hooks/pre-commit"
