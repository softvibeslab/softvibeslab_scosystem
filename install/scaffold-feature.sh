#!/usr/bin/env bash
set -euo pipefail

# Scaffold de una feature del Softlab.
# Crea work/features/<fecha>-<slug>/ con las 6 plantillas CP0-CP5 listas para llenar,
# o, con --ftd, un unico documento ftd.md (carril Fast-Track, rules-neutral/workflow-lanes.md),
# o, con --story, el expediente de historia work/stories/<fecha>-<slug>.md
# (rules-neutral/workflow-ready.md; se llena con /enrich y se valida con verify-story).
#
# Uso:
#   ./install/scaffold-feature.sh [--ftd | --story] <slug> [yyyy-mm-dd]
#
# Ejemplo:
#   ./install/scaffold-feature.sh notification-preferences
#   ./install/scaffold-feature.sh --ftd fix-discount-rounding

PACKAGE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [ "$(basename "$PACKAGE_DIR")" = ".softlab" ]; then
  WORKSPACE_ROOT="$(dirname "$PACKAGE_DIR")"
  DOC_PREFIX="../../../.softlab"
  PROFILE_DISPLAY=".softlab/team-bootstrap/project-profile.local.yml"
  VERIFY_SCRIPT=".softlab/install/verify-governance.sh"
  VERIFY_ROOT=".softlab"
else
  WORKSPACE_ROOT="$PACKAGE_DIR"
  DOC_PREFIX="../../.."
  PROFILE_DISPLAY="team-bootstrap/project-profile.local.yml"
  VERIFY_SCRIPT="./install/verify-governance.sh"
  VERIFY_ROOT="."
fi
FTD=0
STORY=0
POSITIONAL=()
for arg in "$@"; do
  case "$arg" in
    --ftd) FTD=1 ;;
    --story) STORY=1 ;;
    *) POSITIONAL+=("$arg") ;;
  esac
done
SLUG="${POSITIONAL[0]:-}"
DATE="${POSITIONAL[1]:-$(date +%Y-%m-%d)}"

if [ -z "$SLUG" ]; then
  echo "Uso: ./install/scaffold-feature.sh [--ftd | --story] <slug> [yyyy-mm-dd]" >&2
  exit 1
fi

if [ "$STORY" -eq 1 ]; then
  REL_STORY="work/stories/${DATE}-${SLUG}.md"
  if [ -e "$WORKSPACE_ROOT/$REL_STORY" ]; then echo "Ya existe: $WORKSPACE_ROOT/$REL_STORY" >&2; exit 1; fi
  mkdir -p "$WORKSPACE_ROOT/work/stories"
  # Solo la primera fecha (la de creacion): la de aprobacion la llena el PO.
  sed -e "s/<titulo corto de la historia o requerimiento>/${SLUG}/" \
    "$PACKAGE_DIR/templates/story-enrichment-template.md" |
    awk -v d="$DATE" '!done && sub(/<yyyy-mm-dd>/, d) { done = 1 } { print }' > "$WORKSPACE_ROOT/$REL_STORY"
  STORY_VERIFY="${VERIFY_SCRIPT%verify-governance.sh}verify-story.sh"
  echo "OK: expediente de historia creado en ${REL_STORY} (Readiness: BORRADOR)"
  echo "Llenalo con /enrich (todas las secciones). No inicies desarrollo hasta que este LISTA."
  echo "Validar: ${STORY_VERIFY} ${REL_STORY}"
  exit 0
fi

get_active_layers() {
  local f
  for f in "$PACKAGE_DIR/team-bootstrap/project-profile.local.yml" \
           "$PACKAGE_DIR/team-bootstrap/project-profile.local.example.yml"; do
    [ -f "$f" ] || continue
    awk '/^active_layers:/{f=1;next} /^[^[:space:]-]/{f=0} f&&/^[[:space:]]*-/{gsub(/[- ]/,"");print}' "$f"
    return 0
  done
}

has_layer() { printf '%s\n' "$1" | grep -qx "$2"; }

get_example_slug() {
  local layers="$1"
  [ -z "$layers" ] && echo "feature-notification-preferences" && return
  if has_layer "$layers" data; then echo "feature-daily-sales-dataset"; return; fi
  if has_layer "$layers" infra; then echo "feature-staging-environment"; return; fi
  if has_layer "$layers" ios && ! has_layer "$layers" backend; then echo "feature-offline-field-tasks"; return; fi
  if has_layer "$layers" backend && has_layer "$layers" frontend && has_layer "$layers" maui; then echo "feature-shift-handover"; return; fi
  if has_layer "$layers" backend && has_layer "$layers" maui; then echo "feature-work-order-sync"; return; fi
  if has_layer "$layers" backend && has_layer "$layers" frontend; then echo "feature-notification-preferences"; return; fi
  echo "feature-notification-preferences"
}

REL_DEST="work/features/${DATE}-${SLUG}"
DEST="$WORKSPACE_ROOT/$REL_DEST"
if [ -e "$DEST" ]; then
  echo "Ya existe: $DEST" >&2
  exit 1
fi
mkdir -p "$DEST"

if [ "$FTD" -eq 1 ]; then
  sed -e "s/<titulo-corto>/${SLUG}/" -e "s/<yyyy-mm-dd>/${DATE}/" \
    "$PACKAGE_DIR/templates/ftd-template.md" > "$DEST/ftd.md"
  echo "OK: FTD creado en ${REL_DEST}/ftd.md"
  echo "Llena Intencion, Alcance y Checklist ANTES del primer cambio de codigo."
  echo "Validar: ${VERIFY_SCRIPT} ${VERIFY_ROOT} --feature ${REL_DEST} --strict"
  exit 0
fi

copy() { cp "$PACKAGE_DIR/templates/$1" "$DEST/$2"; }

copy intake-template.md              cp0-intake.md
copy srs-template.md                 cp1-srs.md
copy spec-template.md                cp2-spec.md
copy implementation-plan-template.md cp3-implementation-plan.md
copy validation-report-template.md   cp4-validation.md
copy closure-template.md             cp5-closure.md
copy decision-log-template.md        decision-log.md
copy risk-register-template.md       risk-register.md

LAYERS="$(get_active_layers || true)"
EXAMPLE="$(get_example_slug "$LAYERS")"
LAYER_NOTE="Configura active_layers en ${PROFILE_DISPLAY}."
[ -n "$LAYERS" ] && LAYER_NOTE="Capas activas: $(echo "$LAYERS" | paste -sd ', ' -)."

cat > "$DEST/README.md" <<EOF
# Feature: ${SLUG}

Iniciada: ${DATE}

${LAYER_NOTE}

## Recorrido CP0 -> CP5

- SDD: ${DOC_PREFIX}/docs/spec-driven-development.md
- Guia: ${DOC_PREFIX}/docs/how-to-run-cp0-cp5.md
- CP0-CP5 vs ai-specs: ${DOC_PREFIX}/docs/cp0-cp5-vs-ai-specs.md
- Ejemplo alineado a tu perfil: ${DOC_PREFIX}/examples/${EXAMPLE}/
- Stack guides (CP3 Repo Paths): ${DOC_PREFIX}/examples/stack-guides/

## Validacion

\`\`\`bash
${VERIFY_SCRIPT} ${VERIFY_ROOT} --feature ${REL_DEST} --strict
\`\`\`

En CP3 completa la seccion **Repo Paths** (ver plantilla y ejemplo ${EXAMPLE}).
EOF

echo "OK: feature creada en work/features/${DATE}-${SLUG}"
echo "Ejemplo sugerido: examples/${EXAMPLE}/"
echo "Artefactos: cp0-intake .. cp5-closure, decision-log, risk-register, README."
if [ "$WORKSPACE_ROOT" = "$PACKAGE_DIR" ]; then
  echo "Nota: work/ se ignora solo en el paquete neutral."
else
  echo "Nota: en un repo de producto, versiona work/features para conservar trazabilidad y habilitar el gate SPEC."
fi
