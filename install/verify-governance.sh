#!/usr/bin/env bash
set -euo pipefail

# Verificador de gobierno del Softlab (bash puro, sin dependencias).
# Comprueba que la metodologia este instalada y, opcionalmente, que una iniciativa
# tenga los artefactos minimos por checkpoint.
#
# Uso:
#   ./install/verify-governance.sh [ROOT_DIR]
#   ./install/verify-governance.sh [ROOT_DIR] --feature <feature-dir>
#   ./install/verify-governance.sh [ROOT_DIR] --profile <project-profile.local.yml>
#   ./install/verify-governance.sh [ROOT_DIR] --changed-since <git-ref> [--strict]
#
# --feature valida que <feature-dir> contenga los artefactos CP0-CP5, o, si es una
#   carpeta FTD (ftd.md sin cp0-intake), las secciones del documento FTD.
# --changed-since valida (como --feature) solo las carpetas de work/features/ tocadas desde
#   <git-ref>; lo usa el CI del producto para no re-evaluar features cerradas sin cambios.
# --strict agrega content-lint y exige evidencia TDD (filas RED y GREEN llenas o
#   "Excepcion TDD: <razon>") en ftd.md o cp4-validation, y una historia LISTA citada en
#   **Historia:** de ftd.md o cp0-intake (install/verify-story.sh) o "Excepcion Ready: <razon>".
# --profile valida que cada active_layer tenga layer-pack y runtime declarado.
# Ademas, comprueba que start-onboarding.* y OPEN_ME_FIRST.html no se desincronicen del tooling-registry.

ROOT_DIR="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
FEATURE_DIR=""
CHANGED_SINCE=""
PROFILE_FILE=""
STRICT=0
[ $# -gt 0 ] && shift
while [ $# -gt 0 ]; do
  case "$1" in
    --feature) FEATURE_DIR="${2:-}"; shift 2 ;;
    --changed-since) CHANGED_SINCE="${2:-}"; shift 2 ;;
    --profile) PROFILE_FILE="${2:-}"; shift 2 ;;
    --strict) STRICT=1; shift ;;
    *) shift ;;
  esac
done

fail=0

echo "Verificando gobierno del ecosistema: $ROOT_DIR"

# 1. Metodologia core instalada.
core_required=(
  "core/feature-lifecycle.md"
  "core/principles.md"
  "core/trust5-checklist.md"
  "core/governance.md"
  "core/raci.md"
  "core/glossary.md"
  "core/definition-of-ready-done.md"
  "core/metrics.md"
)
for rel in "${core_required[@]}"; do
  [ -f "$ROOT_DIR/$rel" ] || { echo "Falta core: $rel"; fail=1; }
done

# 2. Plantillas del ciclo de vida completas.
tmpl_required=(
  "templates/intake-template.md"
  "templates/srs-template.md"
  "templates/spec-template.md"
  "templates/implementation-plan-template.md"
  "templates/validation-report-template.md"
  "templates/closure-template.md"
  "templates/adr-template.md"
  "templates/decision-log-template.md"
  "templates/raci-template.md"
  "templates/risk-register-template.md"
  "templates/test-plan-template.md"
  "templates/threat-model-template.md"
  "templates/postmortem-template.md"
  "templates/ftd-template.md"
)
for rel in "${tmpl_required[@]}"; do
  [ -f "$ROOT_DIR/$rel" ] || { echo "Falta plantilla: $rel"; fail=1; }
done

# 3. Catalogos extensibles (genericidad plataforma / IA / IDE).
ext_required=(
  "adapters/registry.yml"
  "adapters/_template.md"
  "onboarding/tooling-registry.yml"
  "layer-packs/_template/LAYER_PROFILE.yml"
  "layer-packs/_template/QUICKSTART.md"
  "layer-packs/_template/CHECKLISTS.md"
  "layer-packs/_template/DATABASE_CONTEXT.md"
  "prompts/neutral-agent-contract.md"
  "ai-specs/README.md"
  "ai-specs/mapping-cp0-cp5.md"
  "ai-specs/changes/_template/proposal.md"
  "ai-specs/changes/_template/design.md"
  "docs/README.md"
  "docs/project-isolation.md"
  "docs/verification-gates.md"
  ".cursor/rules/softlab.mdc"
  "docs/install-existing-project.md"
  "docs/quick-start.md"
  "docs/spec-driven-development.md"
  "docs/cp0-cp5-vs-ai-specs.md"
  "install/bootstrap-project.sh"
  "install/bootstrap-project.ps1"
  "install/verify-openapi.sh"
  "install/verify-openapi.ps1"
  "install/build-features-dashboard.sh"
  "install/build-features-dashboard.ps1"
  "install/templates/governance-check.product.yml"
  "examples/stack-guides/README.md"
  "templates/stack-guide-template.md"
  "rules-neutral/workflow-lanes.md"
  "rules-neutral/workflow-tdd.md"
  "skills-neutral/ftd.md"
  "skills-neutral/enrich.md"
  "skills-neutral/test-plan.md"
  "skills-neutral/qa-validate.md"
  "skills-neutral/ui-from-design.md"
  "templates/story-enrichment-template.md"
  "skills-neutral/estimate.md"
  "skills-neutral/document.md"
  "rules-neutral/workflow-ready.md"
  "install/verify-story.sh"
  "install/verify-story.ps1"
  "docs/story-readiness.md"
  "install/hermes-enrich.sh"
  "install/hermes-enrich.ps1"
  "install/setup-hermes.sh"
  "install/setup-hermes.ps1"
  "install/configure-knowledge.sh"
  "install/configure-knowledge.ps1"
  "docs/hermes-integration.md"
  "docs/work-lanes.md"
)
for rel in "${ext_required[@]}"; do
  [ -f "$ROOT_DIR/$rel" ] || { echo "Falta extensibilidad: $rel"; fail=1; }
done

# Una copia instalada no debe contener expedientes del producto dentro del marco.
if [ "$(basename "$ROOT_DIR")" = ".softlab" ]; then
  if [ -d "$ROOT_DIR/work" ]; then
    echo "Aislamiento invalido: .softlab/work no debe existir; mueve sus artefactos a la raiz del producto."
    fail=1
  fi
  if [ -d "$ROOT_DIR/ai-specs/changes" ]; then
    while IFS= read -r change; do
      echo "Aislamiento invalido: ${change#$ROOT_DIR/} es trabajo de producto dentro del marco."
      fail=1
    done < <(find "$ROOT_DIR/ai-specs/changes" -mindepth 1 -maxdepth 1 ! -name '_template' -print)
  fi
fi

# Agnostico: debe existir AL MENOS una guia de stack (no una en particular).
if [ -d "$ROOT_DIR/examples/stack-guides" ]; then
  n_guides=$(find "$ROOT_DIR/examples/stack-guides" -maxdepth 1 -name '*.md' ! -name 'README.md' | wc -l)
  [ "$n_guides" -ge 1 ] || { echo "Falta al menos una guia de stack en examples/stack-guides/"; fail=1; }
fi

# 3b. Guard de drift: cada label de los consumidores de onboarding debe existir en el tooling-registry.
REG="$ROOT_DIR/onboarding/tooling-registry.yml"
if [ -f "$REG" ]; then
  # start-onboarding.sh: labels del menu "echo \"  N) Label\"".
  ONB="$ROOT_DIR/install/start-onboarding.sh"
  if [ -f "$ONB" ]; then
    while IFS= read -r label; do
      [ -z "$label" ] && continue
      grep -qF "label: $label" "$REG" || { echo "Drift onboarding: '$label' en start-onboarding.sh no esta en tooling-registry.yml"; fail=1; }
    done < <(grep 'echo "' "$ONB" | grep -oE '[0-9]+\) [^"]+' | sed -E 's/^[0-9]+\) //' | sed 's/[[:space:]]*$//')
  fi
  # OPEN_ME_FIRST.html: labels de <option ...>Label</option>.
  HTML="$ROOT_DIR/OPEN_ME_FIRST.html"
  if [ -f "$HTML" ]; then
    while IFS='|' read -r id label; do
      [ -z "$id" ] || grep -qF "id: $id" "$REG" || { echo "Drift onboarding: id '$id' en OPEN_ME_FIRST.html no esta en tooling-registry.yml"; fail=1; }
      [ -z "$label" ] && continue
      grep -qF "label: $label" "$REG" || { echo "Drift onboarding: '$label' en OPEN_ME_FIRST.html no esta en tooling-registry.yml"; fail=1; }
    done < <(grep -oE '<option value="[^"]*">[^<]+</option>' "$HTML" | sed -E 's/<option value="([^"]*)">([^<]+)<.*/\1|\2/' | sed 's/[[:space:]]*$//')
  fi
fi

# 3c. Guard de adaptadores: todo archivo declarado en adapters/registry.yml debe existir.
ADAPTER_REG="$ROOT_DIR/adapters/registry.yml"
if [ -f "$ADAPTER_REG" ]; then
  while IFS= read -r rel; do
    [ -z "$rel" ] && continue
    case "$rel" in \<*) continue ;; esac
    [ -f "$ROOT_DIR/$rel" ] || { echo "Adaptador declarado sin archivo: $rel en adapters/registry.yml"; fail=1; }
  done < <(grep -E '^[[:space:]]*(rules_file|rules_modern|paste_anywhere):' "$ADAPTER_REG" | sed -E 's/^[^:]+:[[:space:]]*//' | tr -d "\"'" | sort -u)
fi

# 4. Validacion opcional del perfil del equipo (--profile): cada active_layer con layer-pack y runtime.
if [ -n "$PROFILE_FILE" ]; then
  echo "Validando perfil: $PROFILE_FILE"
  if [ ! -f "$PROFILE_FILE" ]; then
    echo "No existe el perfil: $PROFILE_FILE"; fail=1
  else
    layers=$(awk '/^active_layers:/{f=1;next} /^[^[:space:]-]/{f=0} f&&/^[[:space:]]*-/{gsub(/[- ]/,"");print}' "$PROFILE_FILE")
    for L in $layers; do
      [ -z "$L" ] && continue
      [ -d "$ROOT_DIR/layer-packs/$L" ] || { echo "Perfil: capa activa '$L' sin layer-pack en layer-packs/"; fail=1; }
      grep -qE "^[[:space:]]+$L:" "$PROFILE_FILE" || { echo "Perfil: capa activa '$L' sin runtime.$L declarado"; fail=1; }
    done
  fi
fi

# Evidencia TDD: al menos una fila RED y una GREEN con resultado observado (ultima celda no
# vacia) y sin placeholders, o una excepcion declarada.
tdd_evidence_ok() { # tdd_evidence_ok <file>
  local f="$1"
  [ -f "$f" ] || return 1
  if grep -E '^Excepci.n TDD:' "$f" | grep -qv '<'; then return 0; fi
  grep -E '^\|.*\|[[:space:]]*RED[[:space:]]*\|.*[^|[:space:]][^|]*\|[[:space:]]*$' "$f" | grep -qv '<' || return 1
  grep -E '^\|.*\|[[:space:]]*GREEN[[:space:]]*\|.*[^|[:space:]][^|]*\|[[:space:]]*$' "$f" | grep -qv '<' || return 1
  return 0
}
TDD_HINT="filas RED y GREEN llenas en la tabla de evidencia, o 'Excepcion TDD: <razon>' (rules-neutral/workflow-tdd.md)"

# Historia lista (rules-neutral/workflow-ready.md). Carril Contrato: cp0-intake cita en
# **Historia:** un expediente que pasa install/verify-story.sh, o la iniciativa declara
# "Excepcion Ready: <razon>". Carril FTD: la historia es opcional (si se cita, debe estar LISTA)
# y lo obligatorio es la seccion ## Claridad (clarity_check).
VG_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
story_ready_check() { # story_ready_check <feature-dir> <doc-de-entrada> [required|optional]
  local dir="$1" doc="$2" mode="${3:-required}" ref cand story="" out
  if cat "$dir"/*.md 2>/dev/null | grep -E '^Excepci.n Ready:' | grep -qv '<'; then
    echo "Strict (aviso): iniciativa con Excepcion Ready declarada; confirma la aprobacion del PO."
    return 0
  fi
  ref="$(grep -m1 -E '^\*\*Historia( \(opcional\))?:\*\*' "$doc" 2>/dev/null | sed -E 's/^\*\*Historia( \(opcional\))?:\*\*//; s/`//g; s/^[[:space:]]+//; s/[[:space:]].*$//' || true)"
  if [ "$mode" = "optional" ] && { [ -z "$ref" ] || [ "$ref" = "N/A" ] || printf '%s' "$ref" | grep -q '<'; }; then
    return 0
  fi
  if [ -z "$ref" ] || printf '%s' "$ref" | grep -q '<'; then
    echo "Strict: $(basename "$doc") no cita su historia (**Historia:** <ruta a work/stories/...md>) ni declara 'Excepcion Ready: <razon>' (rules-neutral/workflow-ready.md)"
    fail=1; return
  fi
  for cand in "$dir/$ref" "$ref" "$dir/../../../$ref"; do
    [ -f "$cand" ] && { story="$cand"; break; }
  done
  if [ -z "$story" ]; then echo "Strict: no existe la historia citada: $ref"; fail=1; return; fi
  if ! out="$(bash "$VG_DIR/verify-story.sh" "$story" 2>&1)"; then
    echo "Strict: la historia $ref no esta LISTA para desarrollo:"
    printf '%s\n' "$out" | grep '^FALTA:' | sed 's/^/  /'
    fail=1
  fi
}

# FTD: la solicitud debe estar clara antes del codigo (seccion ## Claridad llena, con
# "Hecho cuando" y sin preguntas en estado Abierta).
clarity_check() { # clarity_check <ftd.md>
  local f="$1" sec open
  if ! grep -q '^## Claridad' "$f"; then
    echo "Strict: ftd.md sin seccion ## Claridad (solicitud, entendimiento, hecho cuando y preguntas)"; fail=1; return
  fi
  sec="$(awk '/^## Claridad/ { f = 1; next } f && /^## / { exit } f' "$f")"
  printf '%s\n' "$sec" | grep -qE '^- \*\*Hecho cuando:\*\* *[^ ]' ||
    { echo "Strict: ftd.md sin 'Hecho cuando' en ## Claridad"; fail=1; }
  if printf '%s\n' "$sec" | grep -qE '<[a-zA-Z][a-zA-Z0-9 _./"-]*>'; then
    echo "Strict: ## Claridad del ftd.md tiene placeholders <...> sin llenar"; fail=1
  fi
  open="$(printf '%s\n' "$sec" | awk -F'|' '/^\|[ \t]*[0-9]+[ \t]*\|/ { s = tolower($5); gsub(/[ \t`]/, "", s); if (s == "abierta") print $3 }')"
  if [ -n "$open" ]; then
    echo "Strict: ftd.md tiene preguntas de Claridad sin responder:"; printf '%s\n' "$open" | sed 's/^/  /'; fail=1
  fi
}

# 5. Validacion de una iniciativa (CP0-CP5 o FTD).
validate_feature() { # validate_feature <dir>; usa FEATURE_DIR
  local FEATURE_DIR="$1"
  echo "Validando iniciativa: $FEATURE_DIR"
  if [ ! -d "$FEATURE_DIR" ]; then
    echo "No existe la carpeta de iniciativa: $FEATURE_DIR"; fail=1;
  elif [ -f "$FEATURE_DIR/ftd.md" ] && ! ls "$FEATURE_DIR" | grep -qi 'cp0-intake'; then
    # Carril FTD: un solo documento con secciones obligatorias.
    ftd="$FEATURE_DIR/ftd.md"
    for section in Intencion Alcance Checklist Evidencia Siguiente; do
      grep -qE "^## ${section}" "$ftd" || { echo "FTD sin seccion obligatoria: ## ${section}"; fail=1; }
    done
    if [ "$STRICT" -eq 1 ]; then
      tdd_evidence_ok "$ftd" || { echo "Strict: ftd.md sin evidencia TDD ($TDD_HINT)"; fail=1; }
      clarity_check "$ftd"
      story_ready_check "$FEATURE_DIR" "$ftd" optional
      ph=$({ sed -n '/^## Intencion/,/^## Escalamiento/p' "$ftd" | grep -oE '<[a-zA-Z][a-zA-Z0-9 _./-]*>' || true; } | wc -l | tr -d ' ')
      [ "${ph:-0}" -eq 0 ] || echo "Strict (aviso): ftd.md tiene $ph placeholders <...> sin llenar en Intencion/Alcance."
    fi
  else
    feature_required=(
      "cp0-intake.md"
      "cp1-srs.md"
      "cp2-spec.md"
      "cp3-implementation-plan.md"
      "cp4-validation.md"
      "cp5-closure.md"
    )
    for rel in "${feature_required[@]}"; do
      key="${rel%.md}"
      if ! ls "$FEATURE_DIR" | grep -qi "$key"; then
        echo "Iniciativa sin artefacto requerido (patron): $key"
        fail=1
      fi
    done

    # --strict: content-lint AGNOSTICO (sustancia, no solo presencia). Sin asumir stack.
    if [ "$STRICT" -eq 1 ]; then
      spec="$(ls "$FEATURE_DIR"/cp2-spec* 2>/dev/null | head -1)"
      if [ -n "$spec" ]; then
        grep -q 'REQ-' "$spec" || { echo "Strict: cp2-spec sin requisitos (REQ-...)"; fail=1; }
        grep -qiE 'Acceptance Criteria|Criterios de aceptacion' "$spec" || { echo "Strict: cp2-spec sin criterios de aceptacion"; fail=1; }
        grep -qiE 'NFR-|Non-Functional|no funcional' "$spec" || echo "Strict (aviso): cp2-spec sin requisitos no funcionales (NFR-...)."
        grep -qiE 'Security|Seguridad' "$spec" || echo "Strict (aviso): cp2-spec sin consideraciones de seguridad."
        ph=$({ grep -oE '<[a-zA-Z][a-zA-Z0-9 _./-]*>' "$spec" || true; } | wc -l | tr -d ' ')
        if [ "${ph:-0}" -ge 8 ]; then
          echo "Strict (aviso): cp2-spec tiene $ph placeholders <...> sin llenar."
        fi
      fi
      srs="$(ls "$FEATURE_DIR"/cp1-srs* 2>/dev/null | head -1)"
      [ -n "$srs" ] && { grep -qiE 'NEED-|necesidad|problem' "$srs" || { echo "Strict: cp1-srs sin necesidades/problema"; fail=1; }; }
      intake="$(ls "$FEATURE_DIR"/cp0-intake* 2>/dev/null | head -1)"
      [ -n "$intake" ] && story_ready_check "$FEATURE_DIR" "$intake"
      val="$(ls "$FEATURE_DIR"/cp4-validation* 2>/dev/null | head -1)"
      if [ -n "$val" ]; then
        tdd_evidence_ok "$val" || { echo "Strict: cp4-validation sin evidencia TDD ($TDD_HINT)"; fail=1; }
      fi
    fi
  fi
}

if [ -n "$FEATURE_DIR" ]; then
  validate_feature "$FEATURE_DIR"
fi

# 5b. --changed-since <ref>: valida solo las carpetas de work/features/ que cambiaron
#     respecto a <ref> (p. ej. la rama base de un PR). Si <ref> no se resuelve, falla con un
#     mensaje claro (revalidar todo re-evaluaria features cerradas).
if [ -n "$CHANGED_SINCE" ]; then
  if [ "$(basename "$ROOT_DIR")" = ".softlab" ]; then ws="$(dirname "$ROOT_DIR")"; else ws="$ROOT_DIR"; fi
  changed=""
  if git -C "$ws" rev-parse --verify -q "$CHANGED_SINCE" >/dev/null 2>&1; then
    changed="$(git -C "$ws" diff --name-only "$CHANGED_SINCE"...HEAD -- work/features | awk -F/ 'NF>=4 { print $1"/"$2"/"$3 }' | sort -u)"
  else
    echo "No se resuelve la referencia $CHANGED_SINCE. En CI usa actions/checkout con fetch-depth: 0; en local, git fetch de la rama base."
    fail=1
  fi
  if [ "$fail" -ne 0 ] && [ -z "$changed" ]; then
    :
  elif [ -z "$changed" ]; then
    echo "Sin cambios en work/features/ respecto a $CHANGED_SINCE."
  else
    while IFS= read -r d; do
      [ -d "$ws/$d" ] || continue
      validate_feature "$ws/$d"
    done <<EOF_CHANGED
$changed
EOF_CHANGED
  fi
fi

# 6. Plantillas CP3 (ciclo y ai-specs) llevan Repo Paths.
for tmpl in templates/implementation-plan-template.md ai-specs/changes/_template/design.md; do
  p="$ROOT_DIR/$tmpl"
  if [ -f "$p" ] && ! grep -qi "Repo Paths" "$p"; then
    echo "Plantilla sin Repo Paths: $tmpl"; fail=1
  fi
done

# 7. Adapters sincronizados con la fuente neutral (anti-drift).
if [ -f "$ROOT_DIR/install/build-adapters.sh" ]; then
  bash "$ROOT_DIR/install/build-adapters.sh" --check || { echo "Adapters con drift respecto a la fuente neutral."; fail=1; }
fi
if [ -f "$ROOT_DIR/install/build-hermes-profiles.sh" ]; then
  bash "$ROOT_DIR/install/build-hermes-profiles.sh" --check || { echo "Perfiles Hermes con drift respecto a la fuente neutral."; fail=1; }
fi

if [ "$fail" -ne 0 ]; then
  echo "RESULTADO: gobierno INCOMPLETO." >&2
  exit 1
fi

echo "OK: metodologia y plantillas de gobierno completas."
