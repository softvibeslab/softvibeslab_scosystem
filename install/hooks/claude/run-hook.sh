#!/usr/bin/env bash
# Despachador multiplataforma de los hooks de Claude Code del Softlab.
# Claude Code ejecuta los hooks con `sh -c` en macOS/Linux y con Git Bash en Windows,
# asi que este script es el punto de entrada comun para ambos sistemas:
#   - Con PowerShell disponible (siempre en Windows; opcional en macOS): <hook>.ps1
#   - Sin PowerShell (macOS/Linux tipico): <hook>.sh (bash + perl, misma logica)
# SOFTLAB_HOOK_IMPL=ps1|sh fuerza una implementacion (lo usan las pruebas de paridad).
# Uso: bash install/hooks/claude/run-hook.sh <pretooluse-guard|pretooluse-bash-guard|posttooluse-remind|stop-gate>

HOOK="${1:-}"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
case "$HOOK" in
  pretooluse-guard|pretooluse-bash-guard|posttooluse-remind|stop-gate) ;;
  *) echo "run-hook.sh: hook desconocido '$HOOK'" >&2; exit 1 ;;
esac

impl="${SOFTLAB_HOOK_IMPL:-}"
if [ -z "$impl" ]; then
  if command -v pwsh > /dev/null 2>&1 || command -v powershell.exe > /dev/null 2>&1; then
    impl=ps1
  else
    impl=sh
  fi
fi

if [ "$impl" = "ps1" ]; then
  if command -v pwsh > /dev/null 2>&1; then
    exec pwsh -NoProfile -File "$DIR/$HOOK.ps1"
  fi
  exec powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$DIR/$HOOK.ps1"
fi
exec bash "$DIR/$HOOK.sh"
