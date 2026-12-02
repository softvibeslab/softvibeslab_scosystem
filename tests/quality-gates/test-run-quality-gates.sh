#!/usr/bin/env bash
set -euo pipefail

root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
runner="$root_dir/install/run-quality-gates.sh"

bash "$runner" "$root_dir/tests/quality-gates/pass.yml" "$root_dir"

if SOFTLAB_TEST_REQUIRED_PATH="" bash "$runner" "$root_dir/tests/quality-gates/missing-env.yml" "$root_dir"; then
  echo "FAIL: el fixture sin variable requerida debio fallar." >&2
  exit 1
fi

if bash "$runner" "$root_dir/tests/quality-gates/missing-openapi.yml" "$root_dir"; then
  echo "FAIL: el fixture con OpenAPI ausente debio fallar." >&2
  exit 1
fi

echo "OK: regresiones Bash de quality gates."
