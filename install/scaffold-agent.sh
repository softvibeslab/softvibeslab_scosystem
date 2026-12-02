#!/usr/bin/env bash
set -euo pipefail

# Crea un agente neutral nuevo (especialista u orquestador) desde templates/agent-template.md.
# Equivalente Windows: install/scaffold-agent.ps1
# Uso:
#   ./install/scaffold-agent.sh <nombre> <specialist|orchestrator> "<descripcion en una linea>"
# Ejemplo:
#   ./install/scaffold-agent.sh payments-expert specialist "Reviews payment flows, idempotency and reconciliation."
# Un orquestador debe terminar en -orchestrator (asi lo detecta build-hermes-profiles.*).

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NAME="${1:-}"; ROLE="${2:-}"; DESC="${3:-}"

if [ -z "$NAME" ] || [ -z "$ROLE" ] || [ -z "$DESC" ]; then
  echo 'Uso: ./install/scaffold-agent.sh <nombre> <specialist|orchestrator> "<descripcion>"' >&2
  exit 1
fi
case "$NAME" in *[!a-z0-9-]*|-*|*-) echo "Nombre invalido: usa minusculas, digitos y guiones (kebab-case)." >&2; exit 1 ;; esac
case "$ROLE" in
  specialist) case "$NAME" in *-orchestrator) echo "Un especialista no puede terminar en -orchestrator." >&2; exit 1 ;; esac; CAP=balanced ;;
  orchestrator) case "$NAME" in *-orchestrator) ;; *) echo "Un orquestador debe terminar en -orchestrator." >&2; exit 1 ;; esac; CAP=reasoning ;;
  *) echo "Rol invalido: $ROLE (specialist|orchestrator)" >&2; exit 1 ;;
esac
case "$DESC" in *$'\n'*) echo "La descripcion debe ser una sola linea." >&2; exit 1 ;; esac

DEST="$ROOT_DIR/agents-neutral/$NAME.md"
[ -e "$DEST" ] && { echo "Ya existe el agente: agents-neutral/$NAME.md" >&2; exit 1; }

TITLE="$(printf '%s' "$NAME" | tr '-' ' ' | awk '{ for (i=1;i<=NF;i++) $i=toupper(substr($i,1,1)) substr($i,2); print }')"
NAME="$NAME" DESC="$DESC" CAP="$CAP" TITLE="$TITLE" perl -pe '
  s/__NAME__/$ENV{NAME}/g; s/__DESCRIPTION__/$ENV{DESC}/g; s/__CAPABILITY__/$ENV{CAP}/g;
  s/__OWNER__/<owner-role>/g; s/__TITLE__/$ENV{TITLE}/g' "$ROOT_DIR/templates/agent-template.md" > "$DEST"

echo "OK: agente creado en agents-neutral/$NAME.md (rol: $ROLE)"
echo "Siguiente:"
echo "  1. Completa Use For, Rules y Output; ajusta owner_human y, si aplica, skills: <a, b>."
echo "  2. Regenera adaptadores: install/build-adapters.sh && install/build-hermes-profiles.sh"
echo "  3. Agregalo al catalogo de agents-neutral/README.md y, si usas Cursor, a .cursor/agents/."
