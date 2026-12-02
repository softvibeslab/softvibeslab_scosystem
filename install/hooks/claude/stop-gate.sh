#!/usr/bin/env bash
# Hook Stop de Claude Code para el Softlab (macOS/Linux).
# Equivalente de stop-gate.ps1: neutralidad del paquete + adapters sincronizados.
# Si algo falla, exit 2 devuelve el detalle a Claude para que lo repare antes de terminar.

payload="$(cat 2>/dev/null || true)"

# Evitar bucles: si este Stop ya viene de un hook previo, dejar terminar.
if command -v perl > /dev/null 2>&1; then
  active="$(printf '%s' "$payload" | perl -MJSON::PP -e 'local $/; my $p = eval { JSON::PP->new->decode(scalar <STDIN>) }; print((ref $p eq "HASH" && $p->{stop_hook_active}) ? 1 : 0)' 2>/dev/null)"
  [ "$active" = "1" ] && exit 0
fi

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"   # install/hooks/claude -> raiz
failures=""

run_check() {
  local name="$1" file="$2"; shift 2
  [ -f "$file" ] || return 0
  local out
  if ! out="$(bash "$file" "$@" 2>&1)"; then
    failures="${failures}  - ${name} FALLO: $(printf '%s\n' "$out" | tail -n 8 | tr '\n' '|' | sed 's/|/ | /g')"$'\n'
  fi
}

run_check "verify-neutral-package" "$ROOT/install/verify-neutral-package.sh" "$ROOT"
run_check "build-adapters --check" "$ROOT/install/build-adapters.sh" --check
run_check "build-hermes-profiles --check" "$ROOT/install/build-hermes-profiles.sh" --check

if [ -n "$failures" ]; then
  {
    echo "GATE DEL SOFTLAB NO PASA antes de terminar el turno:"
    printf '%s' "$failures"
    echo "Repara (regenera adapters, quita archivos no permitidos o documenta la excepcion en install/neutral-allowlist.txt) y vuelve a cerrar."
  } >&2
  exit 2
fi
exit 0
