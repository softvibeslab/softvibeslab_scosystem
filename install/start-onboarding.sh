#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="$ROOT_DIR/onboarding/generated"
mkdir -p "$OUT_DIR"

echo "Softlab - Onboarding"
echo
echo "Area:"
echo "  1) Producto"
echo "  2) Backend"
echo "  3) Frontend"
echo "  4) Android"
echo "  5) iOS"
echo "  6) MAUI"
echo "  7) QA"
echo "  8) Seguridad"
echo "  9) DevOps"
echo " 10) Datos"
echo " 11) Documentacion tecnica"
echo " 12) Liderazgo tecnico"
printf "Selecciona area [1-12]: "
read -r AREA_CHOICE

echo
echo "IDE o copilot:"
echo "  1) Cursor"
echo "  2) Antigravity"
echo "  3) VS Code"
echo "  4) Android Studio"
echo "  5) Visual Studio"
echo "  6) JetBrains"
echo "  7) Claude Code"
echo "  8) GitHub Copilot"
echo "  9) Gemini CLI"
echo " 10) Windsurf"
echo " 11) Cline"
echo " 12) Continue"
echo " 13) Aider"
echo " 14) Otro"
printf "Selecciona IDE/copilot [1-14]: "
read -r IDE_CHOICE

case "$AREA_CHOICE" in
  1) AREA="Producto"; READ_FIRST="core/feature-lifecycle.md templates/spec-template.md"; AGENTS="product-manager hermes-feature-orchestrator";;
  2) AREA="Backend"; READ_FIRST="layer-packs/backend/QUICKSTART.md layer-packs/backend/DATABASE_CONTEXT.md"; AGENTS="backend-api-expert data-schema-expert";;
  3) AREA="Frontend"; READ_FIRST="layer-packs/frontend/QUICKSTART.md core/trust5-checklist.md"; AGENTS="frontend-ui-specialist qa-test-strategist";;
  4) AREA="Android"; READ_FIRST="layer-packs/android/QUICKSTART.md layer-packs/android/DATABASE_CONTEXT.md"; AGENTS="mobile-architect android-architect sync";;
  5) AREA="iOS"; READ_FIRST="layer-packs/ios/QUICKSTART.md layer-packs/ios/DATABASE_CONTEXT.md"; AGENTS="mobile-architect sync security";;
  6) AREA="MAUI"; READ_FIRST="layer-packs/maui/QUICKSTART.md templates/layer-profile-template.yml"; AGENTS="mobile-architect maui-app-specialist";;
  7) AREA="QA"; READ_FIRST="core/trust5-checklist.md agents-neutral/qa-test-strategist.md"; AGENTS="qa-test-strategist";;
  8) AREA="Seguridad"; READ_FIRST="agents-neutral/security.md database-context/database-context-policy.md"; AGENTS="security";;
  9) AREA="DevOps"; READ_FIRST="layer-packs/infra/QUICKSTART.md INSTALL_ECOSYSTEM.md agents-neutral/devops-release.md"; AGENTS="devops-release";;
  10) AREA="Datos"; READ_FIRST="layer-packs/data/QUICKSTART.md database-context/data-model-template.md"; AGENTS="data-schema-expert sync";;
  11) AREA="Documentacion tecnica"; READ_FIRST="docs/how-to-start-a-feature.md docs/how-to-run-cp0-cp5.md"; AGENTS="tech-writer hermes-feature-orchestrator";;
  12) AREA="Liderazgo tecnico"; READ_FIRST="core/governance.md core/raci.md"; AGENTS="hermes-orchestrator solution-architect";;
  *) AREA="No definida"; READ_FIRST="README.md START_HERE.md"; AGENTS="hermes-orchestrator";;
esac

case "$IDE_CHOICE" in
  1) IDE="Cursor"; IDE_NOTE="Abre la carpeta completa y pide leer README.md, START_HERE.md y tu layer pack.";;
  2) IDE="Antigravity"; IDE_NOTE="Usa modo agentic: onboarding, spec, plan y evidencia.";;
  3) IDE="VS Code"; IDE_NOTE="Usa terminal integrada y ejecuta este script cuando cambie tu area.";;
  4) IDE="Android Studio"; IDE_NOTE="Empieza por Android y contexto de datos si hay persistencia local.";;
  5) IDE="Visual Studio"; IDE_NOTE="Empieza por MAUI o backend segun tu solucion.";;
  6) IDE="JetBrains"; IDE_NOTE="Usa el paquete como workspace de conocimiento y tareas por capa.";;
  7) IDE="Claude Code"; IDE_NOTE="Pide leer AGENTS.md y operar CP0-CP5.";;
  8) IDE="GitHub Copilot"; IDE_NOTE="Usa prompts/neutral-agent-contract.md.";;
  9) IDE="Gemini CLI"; IDE_NOTE="Carga README.md y START_HERE.md antes de pedir tareas.";;
  10) IDE="Windsurf"; IDE_NOTE="Mantén cambios acotados por capa y evidencia.";;
  11) IDE="Cline"; IDE_NOTE="Usa .clinerules y pide leer AGENTS.md antes de modificar archivos.";;
  12) IDE="Continue"; IDE_NOTE="Usa .continue/rules/softlab.md y trabaja desde la SPEC aprobada.";;
  13) IDE="Aider"; IDE_NOTE="Usa .aider.conf.yml; carga AGENTS.md y limita cambios a los Repo Paths del CP3.";;
  *) IDE="Otro"; IDE_NOTE="Empieza por README.md, START_HERE.md y el layer pack de tu area.";;
esac

cat > "$OUT_DIR/profile.local.json" <<EOF
{
  "area": "$AREA",
  "ide": "$IDE",
  "read_first": "$READ_FIRST",
  "agents": "$AGENTS"
}
EOF

cat > "$OUT_DIR/START_FOR_YOU.md" <<EOF
# Ruta Personal De Onboarding

## Perfil

- Area: $AREA
- IDE/Copilot: $IDE

## Leer Primero

$READ_FIRST

## Agentes Sugeridos

$AGENTS

## Nota Para Tu IDE

$IDE_NOTE

## Prompt Inicial

\`\`\`text
Actua como $AREA dentro del Softlab. Usa $IDE como entorno de trabajo. Lee START_HERE.md, core/feature-lifecycle.md y los artefactos recomendados para mi area. No inventes APIs, rutas, metricas ni datos. Dame mi siguiente paso, riesgos, preguntas abiertas y checklist TRUST 5.
\`\`\`
EOF

echo
echo "Perfil generado:"
echo "  $OUT_DIR/profile.local.json"
echo "  $OUT_DIR/START_FOR_YOU.md"
echo
echo "Siguiente paso: abre onboarding/generated/START_FOR_YOU.md"
