#!/usr/bin/env bash
set -uo pipefail

# Configura (o rota) la conexion a Hermes para tu usuario. Equivalente Windows:
# install/setup-hermes.ps1. Guia: docs/hermes-integration.md
#
# Uso:
#   setup-hermes.sh                         # interactivo: pide URL y token (oculto)
#   setup-hermes.sh --url <url> --token-stdin < archivo-o-tuberia   # no interactivo
#   setup-hermes.sh --check                 # valida configuracion y /health
#   setup-hermes.sh --remove                # borra la configuracion local
#
# Guarda HERMES_URL y HERMES_BRIDGE_TOKEN en ${HERMES_ENV_FILE:-~/.softlab/hermes.env}
# (fuera de cualquier repo, permisos 600). El token nunca se pasa como argumento ni se imprime.

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="${HERMES_ENV_FILE:-$HOME/.softlab/hermes.env}"
URL="" TOKEN_STDIN=0 CHECK=0 REMOVE=0 SKIP_CHECK=0
while [ $# -gt 0 ]; do
  case "$1" in
    --url) URL="${2:-}"; shift 2 ;;
    --token-stdin) TOKEN_STDIN=1; shift ;;
    --check) CHECK=1; shift ;;
    --remove) REMOVE=1; shift ;;
    --no-check) SKIP_CHECK=1; shift ;;
    -h|--help) sed -n '4,13p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "setup-hermes: argumento desconocido: $1" >&2; exit 2 ;;
  esac
done

if [ "$REMOVE" -eq 1 ]; then
  rm -f "$ENV_FILE" && echo "OK: configuracion de Hermes eliminada ($ENV_FILE)."
  exit 0
fi
if [ "$CHECK" -eq 1 ]; then
  HERMES_ENV_FILE="$ENV_FILE" exec bash "$DIR/hermes-enrich.sh" --check
fi

current() { [ -f "$ENV_FILE" ] && sed -n "s/^[[:space:]]*$1[[:space:]]*=[[:space:]]*//p" "$ENV_FILE" | tail -n 1 | tr -d '\r'; }
OLD_URL="$(current HERMES_URL)"
OLD_TOKEN="$(current HERMES_BRIDGE_TOKEN)"; [ -n "$OLD_TOKEN" ] || OLD_TOKEN="$(current HERMES_TOKEN)"

if [ -z "$URL" ]; then
  if [ -t 0 ] && [ "$TOKEN_STDIN" -eq 0 ]; then
    printf 'URL de Hermes%s: ' "${OLD_URL:+ [$OLD_URL]}"
    read -r URL
    URL="${URL:-$OLD_URL}"
  else
    URL="$OLD_URL"
  fi
fi
[ -n "$URL" ] || { echo "setup-hermes: falta la URL (usa --url <url>)." >&2; exit 2; }
case "$URL" in https://*|http://127.0.0.1*|http://localhost*) ;; *) echo "setup-hermes: la URL debe usar https:// ($URL)." >&2; exit 2 ;; esac
URL="${URL%/}"

TOKEN=""
if [ "$TOKEN_STDIN" -eq 1 ]; then
  IFS= read -r TOKEN || true
elif [ -t 0 ]; then
  printf 'Token de Hermes%s (no se muestra): ' "${OLD_TOKEN:+ [Enter conserva el actual]}"
  IFS= read -rs TOKEN; echo
fi
TOKEN="$(printf '%s' "$TOKEN" | tr -d '\r\n' | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
[ -n "$TOKEN" ] || TOKEN="$OLD_TOKEN"
[ -n "$TOKEN" ] || { echo "setup-hermes: falta el token (interactivo o --token-stdin)." >&2; exit 2; }
case "$TOKEN" in *[[:space:]]*) echo "setup-hermes: el token no puede contener espacios." >&2; exit 2 ;; esac

mkdir -p "$(dirname "$ENV_FILE")" && chmod 700 "$(dirname "$ENV_FILE")" 2>/dev/null || true
(
  umask 077
  { echo "# Conexion a Hermes (ecosistema). No versionar. Rotar con install/setup-hermes.*"
    printf 'HERMES_URL=%s\n' "$URL"
    printf 'HERMES_BRIDGE_TOKEN=%s\n' "$TOKEN"
  } > "$ENV_FILE.tmp" && mv "$ENV_FILE.tmp" "$ENV_FILE"
)
chmod 600 "$ENV_FILE" 2>/dev/null || true
unset TOKEN OLD_TOKEN
echo "OK: Hermes configurado en $ENV_FILE (permisos 600; el token no se muestra)."
[ "$SKIP_CHECK" -eq 1 ] && exit 0
HERMES_ENV_FILE="$ENV_FILE" bash "$DIR/hermes-enrich.sh" --check
