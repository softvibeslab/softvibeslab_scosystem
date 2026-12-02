#!/usr/bin/env bash
set -euo pipefail

# Wizard: genera team-bootstrap/project-profile.local.yml a partir de respuestas.
# Soporta modo flags (deterministico/CI) e interactivo (si es una TTY y faltan datos).
#
# Uso (flags):
#   ./install/bootstrap-project.sh --name "Mi Proyecto" \
#     --layers backend,frontend,maui \
#     --runtime backend=dotnet-core,python --runtime frontend=nextjs --runtime maui=dotnet-maui \
#     --ci github-actions [--out <archivo>]
#
# Uso (interactivo): ./install/bootstrap-project.sh   (pregunta lo que falte)

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NAME=""; LAYERS=""; CI=""; OUT="$ROOT_DIR/team-bootstrap/project-profile.local.yml"
RUNTIME_KEYS=()
RUNTIME_VALUES=()

set_runtime() {
  local kv="$1" key value i
  case "$kv" in
    *=*) ;;
    *) echo "--runtime requiere capa=runtime: $kv" >&2; exit 1 ;;
  esac
  key="${kv%%=*}"
  value="${kv#*=}"
  if [ -z "$key" ] || [ -z "$value" ]; then
    echo "--runtime requiere capa=runtime: $kv" >&2
    exit 1
  fi
  for i in "${!RUNTIME_KEYS[@]}"; do
    if [ "${RUNTIME_KEYS[$i]}" = "$key" ]; then
      RUNTIME_VALUES[$i]="$value"
      return
    fi
  done
  RUNTIME_KEYS[${#RUNTIME_KEYS[@]}]="$key"
  RUNTIME_VALUES[${#RUNTIME_VALUES[@]}]="$value"
}

runtime_for_layer() {
  local layer="$1" i
  for i in "${!RUNTIME_KEYS[@]}"; do
    if [ "${RUNTIME_KEYS[$i]}" = "$layer" ]; then
      printf '%s\n' "${RUNTIME_VALUES[$i]}"
      return
    fi
  done
  default_rt "$layer"
}

while [ $# -gt 0 ]; do
  case "$1" in
    --name) NAME="${2:-}"; shift 2 ;;
    --layers) LAYERS="${2:-}"; shift 2 ;;
    --ci) CI="${2:-}"; shift 2 ;;
    --out) OUT="${2:-}"; shift 2 ;;
    --runtime) set_runtime "${2:-}"; shift 2 ;;
    *) echo "Flag desconocido: $1" >&2; exit 1 ;;
  esac
done

# Interactivo solo si hay TTY y faltan datos minimos.
if [ -t 0 ]; then
  [ -z "$NAME" ]   && { printf "Nombre del proyecto: "; read -r NAME; }
  [ -z "$LAYERS" ] && { printf "Capas activas (coma) [backend,frontend,maui]: "; read -r LAYERS; LAYERS="${LAYERS:-backend,frontend,maui}"; }
fi
[ -z "$NAME" ] && NAME="my-project"
[ -z "$LAYERS" ] && LAYERS="backend"
[ -z "$CI" ] && CI="github-actions"

IFS=',' read -r -a LARR <<< "$LAYERS"
# Normalizar espacios en nombres de capa.
for i in "${!LARR[@]}"; do LARR[$i]="$(echo "${LARR[$i]}" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"; done

# Default de runtime por capa: el runtime GENERICO del layer pack (agnostico de vendor).
# El equipo declara su stack real con --runtime; sin eso, queda el generico de la capa.
default_rt() {
  case "$1" in
    backend) echo "api-services" ;; frontend) echo "web-ui" ;;
    data) echo "pipelines-warehouse" ;; infra) echo "iac-platform" ;;
    android) echo "kotlin-compose" ;; ios) echo "swift-swiftui" ;; maui) echo "dotnet-maui" ;;
    *) echo "<runtime>" ;;
  esac
}

yaml_runtime_value() {
  # lista (csv) -> [a, b]; escalar -> a
  local v="$1"
  if printf '%s' "$v" | grep -q ','; then echo "[$(printf '%s' "$v" | sed 's/,/, /g')]"; else echo "$v"; fi
}

BUILD_CMD=""; TEST_CMD=""
if [ -t 0 ]; then
  printf "build_cmd (Enter = omitir; ej. npm run build, dotnet build): " >&2
  read -r BUILD_CMD
  printf "test_cmd (Enter = omitir; ej. npm test, dotnet test): " >&2
  read -r TEST_CMD
fi

mkdir -p "$(dirname "$OUT")"
{
  echo "# Generado por install/bootstrap-project.sh. NO se versiona (datos reales)."
  echo "project:"
  echo "  name: $NAME"
  echo "  owner_accountable: <role>"
  echo
  echo "active_layers:"
  for L in "${LARR[@]}"; do echo "  - $L"; done
  echo
  echo "runtime:"
  for L in "${LARR[@]}"; do
    val="$(runtime_for_layer "$L")"
    echo "  $L: $(yaml_runtime_value "$val")"
  done
  echo
  echo "conventions:"
  echo "  functional_docs_language: es"
  echo "  code_language: en"
  echo "  feature_workdir: work/features"
  echo
  echo "# Comandos de TU repo (cualquier stack). Vacio = omitido en run-quality-gates."
  echo "# Opcional: usa <clave>_unix / <clave>_windows si la sintaxis cambia por plataforma."
  echo "verification:"
  echo '  required_env: ""'
  echo '  required_tools: ""'
  echo "  build_cmd: \"${BUILD_CMD}\""
  echo '  build_cmd_unix: ""'
  echo '  build_cmd_windows: ""'
  echo "  test_cmd: \"${TEST_CMD}\""
  echo '  test_cmd_unix: ""'
  echo '  test_cmd_windows: ""'
  echo '  lint_cmd: ""'
  echo '  secret_scan_cmd: ""'
  echo '  openapi: ""'
  echo
  echo "integrations:"
  echo "  ci: $CI"
} > "$OUT"

echo "OK: perfil generado en $OUT"
echo "Valida con: ./install/verify-governance.sh \"$ROOT_DIR\" --profile \"$OUT\""
