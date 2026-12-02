#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
TEST_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/softlab-install-test.XXXXXX")"
PRODUCT_DIR="$TEST_ROOT/product"
PROFILE="$PRODUCT_DIR/.softlab/team-bootstrap/project-profile.local.yml"

cleanup() {
  rm -rf "$TEST_ROOT"
}
trap cleanup EXIT

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

mkdir -p "$PRODUCT_DIR"
git -C "$PRODUCT_DIR" init -q

"$ROOT_DIR/install/install-into-project.sh" "$PRODUCT_DIR" --with-ci --no-hermes >/dev/null

[ -f "$PROFILE" ] || fail "el instalador no creo el perfil local"
cmp -s "$PROFILE" "$ROOT_DIR/team-bootstrap/project-profile.local.example.yml" ||
  fail "el instalador transporto un perfil local del paquete fuente"
[ -f "$PRODUCT_DIR/.github/workflows/softlab-gates.yml" ] ||
  fail "el instalador no creo el workflow CI"
[ ! -e "$PRODUCT_DIR/.softlab/docs/ScriptDB" ] ||
  fail "el instalador transporto docs/ScriptDB (documentacion de datos del paquete fuente) al producto"
if grep -rqs "docs/ScriptDB" "$PRODUCT_DIR/.claude" "$PRODUCT_DIR/.softlab/rules-neutral"; then
  fail "reglas instaladas mencionan una base de datos concreta del paquete fuente"
fi
[ ! -d "$PRODUCT_DIR/.softlab/work" ] ||
  fail "el instalador creo artefactos de producto dentro del marco"
if find "$PRODUCT_DIR/.softlab/ai-specs/changes" -mindepth 1 -maxdepth 1 \
  -type d ! -name _template | grep -q .; then
  fail "el instalador transporto cambios ai-specs reales dentro del marco"
fi

# Ejecutar de forma explicita con el Bash 3.2 incluido en macOS.
/bin/bash "$PRODUCT_DIR/.softlab/install/bootstrap-project.sh" \
  --name "preserve-this-project-profile" \
  --layers backend,frontend \
  --runtime backend=dotnet-core,python \
  --runtime frontend=nextjs \
  --out "$PROFILE" >/dev/null

grep -Fq "name: preserve-this-project-profile" "$PROFILE" ||
  fail "bootstrap-project no genero el nombre esperado"
grep -Fq "backend: [dotnet-core, python]" "$PROFILE" ||
  fail "bootstrap-project no genero el runtime poliglota"

before="$(cksum "$PROFILE")"
"$ROOT_DIR/install/install-into-project.sh" "$PRODUCT_DIR" --with-ci --no-hermes >/dev/null
after="$(cksum "$PROFILE")"
[ "$before" = "$after" ] ||
  fail "la reinstalacion sobrescribio project-profile.local.yml"

"$PRODUCT_DIR/.softlab/install/verify-governance.sh" \
  "$PRODUCT_DIR/.softlab" --profile "$PROFILE" >/dev/null

(
  cd "$PRODUCT_DIR"
  ./.softlab/install/scaffold-feature.sh installer-smoke-test >/dev/null
  feature_dir="$(find work/features -mindepth 1 -maxdepth 1 -type d \
    -name '*-installer-smoke-test' | head -n 1)"
  [ -n "$feature_dir" ] || fail "scaffold-feature no creo la iniciativa"
  ./.softlab/install/verify-governance.sh .softlab \
    --feature "$feature_dir" >/dev/null
  ./.softlab/install/run-quality-gates.sh \
    .softlab/team-bootstrap/project-profile.local.yml . >/dev/null

  # Carril FTD en el producto instalado: expediente en la raiz, nunca en el marco.
  ./.softlab/install/scaffold-feature.sh --ftd installer-ftd >/dev/null
  ftd_dir="$(find work/features -mindepth 1 -maxdepth 1 -type d -name '*-installer-ftd' | head -n 1)"
  [ -f "$ftd_dir/ftd.md" ] || fail "scaffold-feature --ftd no creo ftd.md en el producto"
  ./.softlab/install/verify-governance.sh .softlab --feature "$ftd_dir" >/dev/null ||
    fail "verify-governance no valida el FTD del producto"
)

# Reglas multi-herramienta en la raiz del producto, sincronizadas y verificables.
for rel in AGENTS.md GEMINI.md .github/copilot-instructions.md .cursorrules .windsurfrules \
           .clinerules .continue/rules/softlab.md .cursor/rules/softlab-workflow.mdc; do
  grep -q 'Carriles de trabajo' "$PRODUCT_DIR/$rel" || fail "reglas de carriles ausentes en $rel del producto"
done
bash "$PRODUCT_DIR/.softlab/install/build-adapters.sh" --check >/dev/null ||
  fail "build-adapters --check falla recien instalado"
# Un bloque viejo en la raiz (producto instalado con una version anterior) se detecta y se repara.
sed -i.bak 's/^1\. \*\*Respuesta\*\*/1. **Respuesta VIEJA**/' "$PRODUCT_DIR/.cursorrules" && rm -f "$PRODUCT_DIR/.cursorrules.bak"
if bash "$PRODUCT_DIR/.softlab/install/build-adapters.sh" --check >/dev/null 2>&1; then
  fail "build-adapters --check no detecto un bloque desactualizado en la raiz del producto"
fi
bash "$PRODUCT_DIR/.softlab/install/build-adapters.sh" >/dev/null
grep -q '^1\. \*\*Respuesta\*\* ' "$PRODUCT_DIR/.cursorrules" || fail "build-adapters no refresco el bloque de la raiz"
bash "$PRODUCT_DIR/.softlab/install/build-adapters.sh" --check >/dev/null ||
  fail "build-adapters --check falla tras regenerar en el producto"

# CI del producto: valida solo las features tocadas por el PR, FTD incluidas.
WF="$PRODUCT_DIR/.github/workflows/softlab-gates.yml"
grep -q -- '--changed-since' "$WF" || fail "el workflow del producto no usa --changed-since"
grep -q 'falta cp2-spec' "$WF" && fail "el workflow del producto conserva el pre-chequeo cp2-spec que rechaza FTD"
(
  cd "$PRODUCT_DIR"
  g() { git -c user.name=t -c user.email=t@example.invalid "$@"; }
  VG=./.softlab/install/verify-governance.sh
  # Feature cerrada de una version anterior: sin evidencia TDD.
  legacy="work/features/2020-01-01-legacy"
  mkdir -p "$legacy"
  for f in cp0-intake cp1-srs cp2-spec cp3-implementation-plan cp4-validation cp5-closure; do
    cp "$ROOT_DIR/examples/feature-shift-handover/$f.md" "$legacy/$f.md"
  done
  sed -i.bak '/^### Evidencia TDD/,/^## 2\./{/^## 2\./!d;}' "$legacy/cp4-validation.md" && rm -f "$legacy/cp4-validation.md.bak"
  g add -A >/dev/null && g commit -qm base && g branch -M main
  g checkout -qb feat/x
  ./.softlab/install/scaffold-feature.sh --ftd pr-ftd 2026-10-13 >/dev/null
  # Historia LISTA citada por el FTD (gate rules-neutral/workflow-ready.md).
  mkdir -p work/stories
  cp "$ROOT_DIR/examples/ftd-fix-discount-rounding/historia.md" work/stories/2026-10-12-pr-ftd.md
  ./.softlab/install/verify-story.sh work/stories/2026-10-12-pr-ftd.md >/dev/null ||
    fail "verify-story.sh instalado rechazo una historia LISTA"
  perl -0pi -e 's/`<que se pidio y quien lo pidio>`/ajuste pedido por soporte/; s/`<que se va a cambiar y que no, en una o dos frases>`/solo el redondeo/; s/`<resultado observable que confirma que esta listo>`/la prueba de redondeo pasa/; s/\| 1 \| `<pregunta[^|]*\| `<respuesta>` \| `<Abierta\/Respondida>` \|/| 1 | Ninguna: la solicitud es clara | - | Respondida |/' work/features/2026-10-13-pr-ftd/ftd.md
  sed -i.bak 's|^\*\*Historia (opcional):\*\*.*|**Historia (opcional):** `work/stories/2026-10-12-pr-ftd.md`|' work/features/2026-10-13-pr-ftd/ftd.md &&
    rm -f work/features/2026-10-13-pr-ftd/ftd.md.bak
  printf '| T01 | RED | `t` | 1 failed |\n| T01 | GREEN | `t` | 1 passed |\n' >> work/features/2026-10-13-pr-ftd/ftd.md
  g add -A >/dev/null && g commit -qm ftd
  "$VG" .softlab --changed-since main --strict >/dev/null ||
    fail "--changed-since rechazo un PR con FTD valido (o reviso la feature legacy no tocada)"
  echo "nota" >> "$legacy/cp5-closure.md"; g commit -qam touch-legacy
  if out="$("$VG" .softlab --changed-since main --strict 2>&1)"; then
    fail "--changed-since acepto una feature legacy tocada sin evidencia TDD"
  fi
  printf '%s' "$out" | grep -q 'TDD' || fail "--changed-since no reporto falta de evidencia TDD en la feature legacy tocada"
  if "$VG" .softlab --changed-since no-such-ref --strict >/dev/null 2>&1; then
    fail "--changed-since con referencia inexistente no fallo"
  fi
  ./.softlab/install/build-features-dashboard.sh >/dev/null
  grep -q 'FTD &middot;' work/features-status.html || fail "el dashboard no muestra el carril FTD"
)

echo "OK: instalacion, bootstrap Bash 3.2, reinstalacion, gates, FTD y reglas multi-herramienta."
