#!/usr/bin/env bash
set -uo pipefail

# Corre los gates de calidad sobre el CODIGO real, leyendo los comandos del perfil del equipo.
# AGNOSTICO: ejecuta `verification:` y cualquier bloque `<nombre>_verification:`.
# En Unix/macOS, `<clave>_unix` reemplaza a `<clave>` cuando esta declarado.
#
# Uso:
#   ./install/run-quality-gates.sh [PROFILE] [ROOT_DIR]
#   PROFILE por defecto: team-bootstrap/project-profile.local.yml

ROOT_DIR_DEFAULT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROFILE="${1:-$ROOT_DIR_DEFAULT/team-bootstrap/project-profile.local.yml}"
ROOT_DIR="${2:-$ROOT_DIR_DEFAULT}"

if [ ! -f "$PROFILE" ]; then
  echo "No existe el perfil: $PROFILE (corre install/bootstrap-project.sh)"; exit 1
fi

# Lee un valor escalar entre comillas de un bloque top-level.
read_value() { # read_value <block> <key>
  awk -v block="$1" -v key="$2" '
    $0 ~ "^" block ":[[:space:]]*$" {inv=1; next}
    inv && /^[^[:space:]]/ {exit}
    inv && $0 ~ "^[[:space:]]+" key ":[[:space:]]*" {
      sub("^[[:space:]]+" key ":[[:space:]]*", "")
      sub(/#.*$/, "")
      gsub(/^[[:space:]]+|[[:space:]]+$/, "")
      if (($0 ~ /^".*"$/) || ($0 ~ /^'\''.*'\''$/)) {
        $0=substr($0, 2, length($0)-2)
      }
      if (length($0) > 0) print
      exit
    }' "$PROFILE"
}

platform_value() { # platform_value <block> <key>
  local value
  value="$(read_value "$1" "${2}_unix")"
  [ -n "$value" ] || value="$(read_value "$1" "$2")"
  printf '%s' "$value"
}

group_label() {
  if [ "$1" = "verification" ]; then
    printf 'default'
  else
    printf '%s' "${1%_verification}"
  fi
}

fail=0
run_gate() {
  local label="$1" cmd="$2"
  if [ -z "$cmd" ]; then echo "[skip] $label (no declarado)"; return; fi
  echo "[run ] $label: $cmd"
  if ( cd "$ROOT_DIR" && eval "$cmd" ); then echo "[ ok ] $label"; else echo "[FAIL] $label"; fail=1; fi
}

check_required_env() { # check_required_env <label> <csv>
  local label="$1" csv="$2" item old_ifs missing=0
  old_ifs="$IFS"; IFS=','
  for item in $csv; do
    IFS="$old_ifs"
    item="$(printf '%s' "$item" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
    [ -z "$item" ] && continue
    if ! printf '%s' "$item" | grep -qE '^[A-Za-z_][A-Za-z0-9_]*$'; then
      echo "[FAIL] $label/prerequisite: variable invalida '$item'"
      missing=1
    elif [ -z "${!item:-}" ]; then
      echo "[FAIL] $label/prerequisite: falta variable de entorno $item"
      missing=1
    fi
    IFS=','
  done
  IFS="$old_ifs"
  return "$missing"
}

check_required_tools() { # check_required_tools <label> <csv>
  local label="$1" csv="$2" item old_ifs missing=0
  old_ifs="$IFS"; IFS=','
  for item in $csv; do
    IFS="$old_ifs"
    item="$(printf '%s' "$item" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
    [ -z "$item" ] && continue
    if ! command -v "$item" >/dev/null 2>&1; then
      echo "[FAIL] $label/prerequisite: herramienta no disponible en PATH: $item"
      missing=1
    fi
    IFS=','
  done
  IFS="$old_ifs"
  return "$missing"
}

expand_env_path() { # Solo expande ${VARIABLE}; required_env valida su presencia.
  local value="$1" token name replacement
  while [[ "$value" =~ (\$\{[A-Za-z_][A-Za-z0-9_]*\}) ]]; do
    token="${BASH_REMATCH[1]}"
    name="${token:2:${#token}-3}"
    replacement="${!name:-}"
    value="${value//$token/$replacement}"
  done
  printf '%s' "$value"
}

run_openapi() { # run_openapi <label> <configured-path>
  local label="$1" configured="$2" resolved path found=0
  [ -n "$configured" ] || return 0
  resolved="$(expand_env_path "$configured")"
  case "$resolved" in
    /*) path="$resolved" ;;
    *)  path="$ROOT_DIR/$resolved" ;;
  esac
  if [ ! -f "$path" ]; then
    echo "[FAIL] $label/openapi: no existe el archivo configurado: $resolved"
    fail=1
    return 0
  fi
  for spec in "$ROOT_DIR"/work/features/*/cp2-spec.md; do
    [ -f "$spec" ] || continue
    found=1
    echo "[run ] $label/openapi: $spec vs $resolved"
    bash "$ROOT_DIR_DEFAULT/install/verify-openapi.sh" "$spec" "$path" || fail=1
  done
  [ "$found" -eq 1 ] || echo "[skip] $label/openapi (sin cp2-spec.md en work/features)"
}

run_group() { # run_group <block>
  local block="$1" label build_cmd test_cmd lint_cmd scan_cmd oas required_env required_tools
  label="$(group_label "$block")"
  build_cmd="$(platform_value "$block" build_cmd)"
  test_cmd="$(platform_value "$block" test_cmd)"
  lint_cmd="$(platform_value "$block" lint_cmd)"
  scan_cmd="$(platform_value "$block" secret_scan_cmd)"
  oas="$(platform_value "$block" openapi)"
  required_env="$(platform_value "$block" required_env)"
  required_tools="$(platform_value "$block" required_tools)"

  if [ -z "$build_cmd$test_cmd$lint_cmd$scan_cmd$oas" ]; then
    echo "AVISO: $block sin comandos ni OpenAPI; se omite el grupo."
    return 0
  fi

  local ready=1
  check_required_env "$label" "$required_env" || ready=0
  check_required_tools "$label" "$required_tools" || ready=0
  if [ "$ready" -ne 1 ]; then
    echo "[skip] $label (prerequisitos incompletos)"
    fail=1
    return 0
  fi

  run_gate "$label/build"       "$build_cmd"
  run_gate "$label/test"        "$test_cmd"
  run_gate "$label/lint"        "$lint_cmd"
  run_gate "$label/secret-scan" "$scan_cmd"
  run_openapi "$label" "$oas"
}

groups_found=0
while IFS= read -r block; do
  [ -z "$block" ] && continue
  groups_found=1
  run_group "$block"
done < <(awk '/^(verification|[A-Za-z0-9_-]+_verification):[[:space:]]*$/ {sub(/:.*/, ""); print}' "$PROFILE")

if [ "$groups_found" -eq 0 ]; then
  echo "AVISO: perfil sin bloques verification o <nombre>_verification."
fi

if [ "$fail" -ne 0 ]; then echo "RESULTADO: gates de calidad FALLARON."; exit 1; fi
echo "OK: gates de calidad declarados pasaron; los no declarados se omitieron."
