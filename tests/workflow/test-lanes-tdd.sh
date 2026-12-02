#!/usr/bin/env bash
set -euo pipefail

# Regresion de carriles (FTD), TDD verificable y bloque multi-herramienta.
# Trabaja sobre una copia temporal del paquete: nunca modifica el repo.
# Si PWSH apunta a PowerShell 7 (o pwsh esta en PATH), verifica ademas paridad bash/PowerShell.

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
TEST_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/softlab-lanes-test.XXXXXX")"
PKG="$TEST_ROOT/pkg"
PWSH_BIN="${PWSH:-$(command -v pwsh || true)}"

cleanup() { rm -rf "$TEST_ROOT"; }
trap cleanup EXIT

fail() { echo "FAIL: $*" >&2; exit 1; }

copy_package() { # copy_package <dest>
  mkdir -p "$1"
  (cd "$ROOT_DIR" && tar --exclude=./.git --exclude=./work --exclude=./graphify-out \
    --exclude=./graphify-eco --exclude=./.drawio-tmp -cf - .) | (cd "$1" && tar -xf -)
}

copy_package "$PKG"
VG="$PKG/install/verify-governance.sh"
FTD_DIR="$PKG/work/features/2026-10-13-fix-rounding"

# --- REQ-003: scaffold --ftd crea un unico documento FTD ---
bash "$PKG/install/scaffold-feature.sh" --ftd fix-rounding 2026-10-13 >/dev/null ||
  fail "scaffold-feature --ftd fallo"
[ -f "$FTD_DIR/ftd.md" ] || fail "scaffold --ftd no creo ftd.md"
[ ! -e "$FTD_DIR/cp0-intake.md" ] || fail "scaffold --ftd creo artefactos CP0-CP5"
# La claridad del FTD se prueba en tests/workflow/test-story-ready.sh; aqui se aisla TDD.
fill_clarity() { perl -0pi -e 's/`<que se pidio y quien lo pidio>`/ajuste pedido por soporte/; s/`<que se va a cambiar y que no, en una o dos frases>`/solo el redondeo/; s/`<resultado observable que confirma que esta listo>`/la prueba de redondeo pasa/; s/\| 1 \| `<pregunta[^|]*\| `<respuesta>` \| `<Abierta\/Respondida>` \|/| 1 | Ninguna: la solicitud es clara | - | Respondida |/' "$1"; }
fill_clarity "$FTD_DIR/ftd.md"

# --- REQ-004: verify-governance --feature acepta FTD ---
bash "$VG" "$PKG" --feature "$FTD_DIR" >/dev/null || fail "FTD recien creado no valida sin --strict"

# --- REQ-007: --strict exige evidencia RED/GREEN llena ---
if bash "$VG" "$PKG" --feature "$FTD_DIR" --strict >/dev/null 2>&1; then
  fail "--strict acepto un FTD sin evidencia RED/GREEN"
fi
# Filas RED/GREEN con el resultado vacio no son evidencia.
EMPTY_DIR="$PKG/work/features/2026-10-13-empty-evidence"
bash "$PKG/install/scaffold-feature.sh" --ftd empty-evidence 2026-10-13 >/dev/null
printf '| T01 | RED | `npm test` |  |\n| T01 | GREEN | `npm test` |  |\n' >> "$EMPTY_DIR/ftd.md"
if bash "$VG" "$PKG" --feature "$EMPTY_DIR" --strict >/dev/null 2>&1; then
  fail "--strict acepto filas RED/GREEN con el resultado vacio"
fi
cat >> "$FTD_DIR/ftd.md" <<'EOF'
| T01 | RED | npm test -- rounding | 1 failed: expected 10.25, received 10.2 |
| T01 | GREEN | npm test -- rounding | 1 passed |
EOF
bash "$VG" "$PKG" --feature "$FTD_DIR" --strict >/dev/null ||
  fail "--strict rechazo un FTD con evidencia RED/GREEN llena"

# Excepcion TDD declarada tambien satisface --strict.
EXC_DIR="$PKG/work/features/2026-10-13-config-only"
bash "$PKG/install/scaffold-feature.sh" --ftd config-only 2026-10-13 >/dev/null
fill_clarity "$EXC_DIR/ftd.md"
sed -i.bak 's/^Excepcion TDD (solo si aplica):.*/Excepcion TDD: solo configuracion de timeout; validado manualmente en staging./' \
  "$EXC_DIR/ftd.md" && rm -f "$EXC_DIR/ftd.md.bak"
bash "$VG" "$PKG" --feature "$EXC_DIR" --strict >/dev/null ||
  fail "--strict rechazo un FTD con excepcion TDD declarada"

# FTD sin seccion obligatoria falla incluso sin --strict.
BAD_DIR="$PKG/work/features/2026-10-13-bad-ftd"
bash "$PKG/install/scaffold-feature.sh" --ftd bad-ftd 2026-10-13 >/dev/null
sed -i.bak '/^## Evidencia/d' "$BAD_DIR/ftd.md" && rm -f "$BAD_DIR/ftd.md.bak"
if bash "$VG" "$PKG" --feature "$BAD_DIR" >/dev/null 2>&1; then
  fail "verify-governance acepto un FTD sin seccion Evidencia"
fi

# --- REQ-007 en CP0-CP5: cp4 sin evidencia falla --strict; con evidencia pasa ---
CP_DIR="$PKG/work/features/2026-10-13-cp-feature"
bash "$PKG/install/scaffold-feature.sh" cp-feature 2026-10-13 >/dev/null
bash "$VG" "$PKG" --feature "$CP_DIR" >/dev/null || fail "feature CP0-CP5 recien creada no valida sin --strict"
out="$(bash "$VG" "$PKG" --feature "$CP_DIR" --strict 2>&1 || true)"
printf '%s' "$out" | grep -q 'TDD' || fail "--strict no reporto falta de evidencia TDD en CP4"
cat >> "$CP_DIR/cp4-validation.md" <<'EOF'
| T01 | RED | dotnet test --filter Login | 1 failed: expected 200, got 404 |
| T01 | GREEN | dotnet test --filter Login | 1 passed |
EOF
out="$(bash "$VG" "$PKG" --feature "$CP_DIR" --strict 2>&1 || true)"
if printf '%s' "$out" | grep -q 'TDD'; then fail "--strict siguio reportando TDD con evidencia llena"; fi

# --- NFR-002: los ejemplos CP0-CP5 siguen validando con --strict ---
for d in "$PKG"/examples/feature-*/; do
  bash "$VG" "$PKG" --feature "$d" --strict >/dev/null 2>&1 || fail "ejemplo no valida con --strict: $(basename "$d")"
done

for d in "$PKG"/examples/ftd-*/; do
  bash "$VG" "$PKG" --feature "$d" --strict >/dev/null 2>&1 || fail "ejemplo FTD no valida con --strict: $(basename "$d")"
done

# --- REQ-008: bloque generado en todos los adaptadores de reglas ---
bash "$PKG/install/build-adapters.sh" >/dev/null || fail "build-adapters fallo"
BEGIN='<!-- BEGIN softlab:workflow'
for rel in AGENTS.md GEMINI.md .github/copilot-instructions.md .cursorrules .windsurfrules \
           .clinerules .continue/rules/softlab.md; do
  f="$PKG/$rel"
  [ "$(grep -c "$BEGIN" "$f")" = "1" ] || fail "bloque softlab:workflow ausente o duplicado en $rel"
  grep -q 'Carriles de trabajo' "$f" || fail "regla de carriles ausente en $rel"
  grep -q 'Tests primero' "$f" || fail "regla TDD ausente en $rel"
done
MDC="$PKG/.cursor/rules/softlab-workflow.mdc"
[ -f "$MDC" ] || fail "no se genero .cursor/rules/softlab-workflow.mdc"
grep -q '^alwaysApply: true' "$MDC" || fail "softlab-workflow.mdc no es alwaysApply"
grep -q 'Carriles de trabajo' "$MDC" || fail "softlab-workflow.mdc sin regla de carriles"

# Idempotencia: una segunda corrida no duplica ni cambia nada.
sum1="$(cat "$PKG/AGENTS.md" "$PKG/GEMINI.md" "$MDC" | cksum)"
bash "$PKG/install/build-adapters.sh" >/dev/null
sum2="$(cat "$PKG/AGENTS.md" "$PKG/GEMINI.md" "$MDC" | cksum)"
[ "$sum1" = "$sum2" ] || fail "build-adapters no es idempotente"

# --- REQ-009: --check detecta drift dentro del bloque, no fuera ---
bash "$PKG/install/build-adapters.sh" --check >/dev/null || fail "--check fallo tras regenerar"
echo "Nota manual fuera del bloque." >> "$PKG/GEMINI.md"
bash "$PKG/install/build-adapters.sh" --check >/dev/null ||
  fail "--check marco drift por contenido manual fuera del bloque"
sed -i.bak 's/^1\. \*\*Respuesta\*\*/1. **Respuesta EDITADA**/' "$PKG/GEMINI.md" && rm -f "$PKG/GEMINI.md.bak"
out="$(bash "$PKG/install/build-adapters.sh" --check 2>&1 || true)"
printf '%s' "$out" | grep -q 'GEMINI.md' || fail "--check no detecto drift dentro del bloque de GEMINI.md"
bash "$PKG/install/build-adapters.sh" >/dev/null
rm "$MDC"
out="$(bash "$PKG/install/build-adapters.sh" --check 2>&1 || true)"
printf '%s' "$out" | grep -q 'softlab-workflow.mdc' || fail "--check no detecto softlab-workflow.mdc faltante"
bash "$PKG/install/build-adapters.sh" >/dev/null

# --- NFR-001: paridad bash / PowerShell ---
if [ -n "$PWSH_BIN" ]; then
  PS_PKG="$TEST_ROOT/pkg-ps"
  copy_package "$PS_PKG"
  "$PWSH_BIN" -NoProfile -File "$PS_PKG/install/build-adapters.ps1" >/dev/null || fail "build-adapters.ps1 fallo"
  "$PWSH_BIN" -NoProfile -File "$PS_PKG/install/build-adapters.ps1" -Check >/dev/null || fail "build-adapters.ps1 -Check fallo"
  BASH_PKG="$TEST_ROOT/pkg-bash"
  copy_package "$BASH_PKG"
  bash "$BASH_PKG/install/build-adapters.sh" >/dev/null
  for rel in AGENTS.md GEMINI.md .github/copilot-instructions.md .cursorrules .windsurfrules \
             .clinerules .continue/rules/softlab.md .cursor/rules/softlab-workflow.mdc; do
    cmp -s <(tr -d '\r' < "$PS_PKG/$rel") <(tr -d '\r' < "$BASH_PKG/$rel") ||
      fail "bash y PowerShell generan distinto: $rel"
  done
  # bash --check acepta lo generado por PowerShell (y viceversa ya probado arriba).
  bash "$PS_PKG/install/build-adapters.sh" --check >/dev/null || fail "bash --check rechaza salida de PowerShell"

  (cd "$PS_PKG" && "$PWSH_BIN" -NoProfile -File install/scaffold-feature.ps1 -Ftd -Slug ps-ftd -Date 2026-10-13 >/dev/null) ||
    fail "scaffold-feature.ps1 -Ftd fallo"
  PS_FTD="$PS_PKG/work/features/2026-10-13-ps-ftd"
  [ -f "$PS_FTD/ftd.md" ] || fail "scaffold-feature.ps1 -Ftd no creo ftd.md"
  fill_clarity "$PS_FTD/ftd.md"
  "$PWSH_BIN" -NoProfile -File "$PS_PKG/install/verify-governance.ps1" -RootDir "$PS_PKG" -FeatureDir "$PS_FTD" >/dev/null ||
    fail "verify-governance.ps1 no valida FTD sin -Strict"
  if "$PWSH_BIN" -NoProfile -File "$PS_PKG/install/verify-governance.ps1" -RootDir "$PS_PKG" -FeatureDir "$PS_FTD" -Strict >/dev/null 2>&1; then
    fail "verify-governance.ps1 -Strict acepto FTD sin evidencia"
  fi
  printf '| T01 | RED | t |  |\n| T01 | GREEN | t |  |\n' >> "$PS_FTD/ftd.md"
  if "$PWSH_BIN" -NoProfile -File "$PS_PKG/install/verify-governance.ps1" -RootDir "$PS_PKG" -FeatureDir "$PS_FTD" -Strict >/dev/null 2>&1; then
    fail "verify-governance.ps1 -Strict acepto filas RED/GREEN con el resultado vacio"
  fi
  printf '| T01 | RED | t | 1 failed |\n| T01 | GREEN | t | 1 passed |\n' >> "$PS_FTD/ftd.md"
  "$PWSH_BIN" -NoProfile -File "$PS_PKG/install/verify-governance.ps1" -RootDir "$PS_PKG" -FeatureDir "$PS_FTD" -Strict >/dev/null ||
    fail "verify-governance.ps1 -Strict rechazo FTD con evidencia"
  for d in "$PS_PKG"/examples/feature-*/; do
    "$PWSH_BIN" -NoProfile -File "$PS_PKG/install/verify-governance.ps1" -RootDir "$PS_PKG" -FeatureDir "$d" -Strict >/dev/null 2>&1 ||
      fail "PowerShell: ejemplo no valida con -Strict: $(basename "$d")"
  done
  echo "OK: paridad bash/PowerShell verificada."
else
  echo "AVISO: pwsh no disponible; se omite la paridad bash/PowerShell (define PWSH=<ruta>)."
fi

echo "OK: carriles FTD, TDD verificable y bloque multi-herramienta."
