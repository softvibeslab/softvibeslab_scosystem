#!/usr/bin/env bash
set -uo pipefail

# Configura las fuentes de conocimiento de un proyecto para /enrich: repos del workspace y,
# opcionalmente, Hermes. Escribe el bloque `knowledge:` (sin secretos) en el perfil local.
# Lo llama install-into-project.*; tambien sirve para cambiarlo despues.
# Equivalente Windows: install/configure-knowledge.ps1. Guia: docs/hermes-integration.md
#
# Uso:
#   configure-knowledge.sh <project-profile.local.yml>                  # interactivo
#   configure-knowledge.sh <perfil> --hermes [--context <modo>] [--client <x>] [--project <y>]
#   configure-knowledge.sh <perfil> --no-hermes
# Modos de contexto: ask (preguntar en cada /enrich) | workspace+hermes | workspace

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROFILE="${1:-}"
[ -n "$PROFILE" ] && shift || true
USE="" CONTEXT="" CLIENT="" PROJECT=""
while [ $# -gt 0 ]; do
  case "$1" in
    --hermes) USE=enabled; shift ;;
    --no-hermes) USE=disabled; shift ;;
    --context) CONTEXT="${2:-}"; shift 2 ;;
    --client) CLIENT="${2:-}"; shift 2 ;;
    --project) PROJECT="${2:-}"; shift 2 ;;
    *) echo "configure-knowledge: argumento desconocido: $1" >&2; exit 2 ;;
  esac
done
[ -n "$PROFILE" ] && [ -f "$PROFILE" ] || { echo "Uso: configure-knowledge.sh <project-profile.local.yml> [--hermes|--no-hermes] [--context <modo>]" >&2; exit 2; }

interactive=0; [ -t 0 ] && interactive=1

if [ -z "$USE" ]; then
  if [ "$interactive" -eq 1 ]; then
    printf '¿Este proyecto usara Hermes como base de conocimiento al enriquecer historias? [s/N]: '
    read -r ans
    case "$ans" in s|S|si|SI|Si|y|Y|yes) USE=enabled ;; *) USE=disabled ;; esac
  else
    echo "configure-knowledge: sin --hermes/--no-hermes en modo no interactivo; no se cambia el perfil." >&2
    exit 0
  fi
fi

if [ "$USE" = "enabled" ]; then
  if ! bash "$DIR/hermes-enrich.sh" --check > /dev/null 2>&1; then
    if [ "$interactive" -eq 1 ]; then
      echo "Hermes aun no esta configurado para tu usuario (URL y token)."
      bash "$DIR/setup-hermes.sh" || echo "AVISO: Hermes no quedo verificado; reintenta con install/setup-hermes.sh" >&2
    else
      echo "AVISO: Hermes habilitado pero sin credenciales verificadas; corre install/setup-hermes.sh (o .ps1)." >&2
    fi
  fi
  if [ -z "$CONTEXT" ] && [ "$interactive" -eq 1 ]; then
    echo "Contexto por defecto de /enrich:"
    echo "  1) Preguntar en cada historia (recomendado)"
    echo "  2) Repos del workspace + Hermes"
    echo "  3) Solo repos del workspace"
    printf 'Elige [1]: '
    read -r opt
    case "$opt" in 2) CONTEXT=workspace+hermes ;; 3) CONTEXT=workspace ;; *) CONTEXT=ask ;; esac
  fi
  CONTEXT="${CONTEXT:-ask}"
else
  CONTEXT=workspace
fi
CLIENT="${CLIENT//\"/}"; PROJECT="${PROJECT//\"/}"
case "$CONTEXT" in ask|workspace+hermes|workspace) ;; *) echo "configure-knowledge: modo invalido: $CONTEXT (ask | workspace+hermes | workspace)" >&2; exit 2 ;; esac

# Sin bloque equivale a Hermes deshabilitado: no se toca un perfil que ya esta en ese estado
# (una reinstalacion nunca debe modificar la configuracion local sin necesidad).
if [ "$USE" = "disabled" ] && ! grep -q '^knowledge:' "$PROFILE"; then
  echo "OK: Hermes deshabilitado (el perfil no tiene bloque knowledge; sin cambios)."
  exit 0
fi

tmp="$PROFILE.tmp.$$"
awk '
  /^knowledge:/ { skip = 1; next }
  skip && /^[^[:space:]#]/ { skip = 0 }
  skip { next }
  /^# Fuentes de conocimiento para \/enrich/ { next }
  /^# vive en ~\/.softlab\/hermes.env/ { next }
  { print }
' "$PROFILE" > "$tmp"
# Quita lineas en blanco finales antes de agregar el bloque.
perl -0pi -e 's/\n+\z/\n/' "$tmp"
cat >> "$tmp" <<BLOCK

# Fuentes de conocimiento para /enrich (docs/hermes-integration.md). Sin secretos: el token
# vive en ~/.softlab/hermes.env (install/setup-hermes.*).
knowledge:
  hermes: $USE              # enabled | disabled
  default_context: $CONTEXT  # ask | workspace+hermes | workspace
  client: "$CLIENT"         # opcional: campo client del request a Hermes
  project: "$PROJECT"       # opcional: campo project del request a Hermes
BLOCK
if cmp -s "$tmp" "$PROFILE"; then
  rm -f "$tmp"
  echo "OK: fuentes de conocimiento sin cambios (hermes: $USE, contexto: $CONTEXT)."
  exit 0
fi
mv "$tmp" "$PROFILE"
echo "OK: fuentes de conocimiento -> hermes: $USE, contexto por defecto: $CONTEXT ($PROFILE)"
