#!/usr/bin/env bash
set -euo pipefail

# Instala el Softlab dentro del repo real de un producto.
# Copia gobierno, reglas, adaptadores, plantillas, capas, onboarding y ejemplos.
#
# Uso:
#   ./install/install-into-project.sh <ruta-al-repo-de-producto> [--with-ci]
#        [--hermes [--hermes-context ask|workspace+hermes|workspace] | --no-hermes]
# Sin --hermes/--no-hermes y en una terminal interactiva, pregunta si el proyecto usara
# Hermes (base de conocimiento) y, si hace falta, pide URL y token (install/setup-hermes.sh).

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET=""
WITH_CI=0
HERMES_FLAG=""
HERMES_CONTEXT=""
while [ $# -gt 0 ]; do
  case "$1" in
    --with-ci) WITH_CI=1 ;;
    --hermes) HERMES_FLAG="--hermes" ;;
    --no-hermes) HERMES_FLAG="--no-hermes" ;;
    --hermes-context) HERMES_CONTEXT="${2:-}"; shift ;;
    *) TARGET="$1" ;;
  esac
  shift
done

if [ -z "$TARGET" ]; then
  echo "Uso: ./install/install-into-project.sh <ruta-al-repo-de-producto> [--with-ci] [--hermes [--hermes-context <modo>] | --no-hermes]" >&2
  exit 1
fi
if [ ! -d "$TARGET" ]; then
  echo "No existe el directorio destino: $TARGET" >&2
  exit 1
fi

DEST="$TARGET/.softlab"
mkdir -p "$DEST"

# Gobierno, plantillas y referencias reutilizables (sin onboarding ni dashboards).
# team-bootstrap se copia por allowlist abajo para no transportar ni sobrescribir
# project-profile.local.yml, que pertenece exclusivamente al producto destino.
for item in core docs templates layer-packs database-context adapters prompts examples agents-neutral skills-neutral rules-neutral .cursor .continue .github .aider.conf.yml .clinerules .cursorrules .windsurfrules AGENTS.md CLAUDE.md GEMINI.md CONTRIBUTING.md LICENSE VERSION START_HERE.md INSTALL_ECOSYSTEM.md; do
  cp -R "$ROOT_DIR/$item" "$DEST/" 2>/dev/null || true
done
# docs/ScriptDB es documentacion de datos del propio paquete fuente (excepcion de
# neutral-allowlist): no viaja a productos. Tambien limpia copias de versiones anteriores.
rm -rf "$DEST/docs/ScriptDB"
mkdir -p "$DEST/team-bootstrap"
for item in README.md project-profile.yml project-profile.local.example.yml project-profile.local.example.dotnet.yml project-profile.local.example.polyglot.yml; do
  cp "$ROOT_DIR/team-bootstrap/$item" "$DEST/team-bootstrap/" 2>/dev/null || true
done

# Copia ai-specs y onboarding por allowlist: nunca transporta trabajo local ignorado
# del repositorio central al producto.
mkdir -p "$DEST/ai-specs/changes" "$DEST/onboarding"
cp "$ROOT_DIR/ai-specs/README.md" "$ROOT_DIR/ai-specs/mapping-cp0-cp5.md" "$DEST/ai-specs/"
rm -rf "$DEST/ai-specs/changes/_template"
cp -R "$ROOT_DIR/ai-specs/changes/_template" "$DEST/ai-specs/changes/"
for item in area-ide-matrix.md onboarding-playbook.md onboarding-preview.png tooling-registry.yml; do
  cp "$ROOT_DIR/onboarding/$item" "$DEST/onboarding/"
done

# Migra artefactos creados por versiones antiguas dentro del marco. Nunca sobrescribe.
if [ -d "$DEST/ai-specs/changes" ]; then
  mkdir -p "$TARGET/ai-specs/changes"
  for old_change in "$DEST"/ai-specs/changes/*; do
    [ -e "$old_change" ] || continue
    [ "$(basename "$old_change")" = "_template" ] && continue
    new_change="$TARGET/ai-specs/changes/$(basename "$old_change")"
    if [ -e "$new_change" ]; then
      echo "ERROR: no se puede migrar $old_change porque ya existe $new_change." >&2
      echo "Resuelve el conflicto y vuelve a ejecutar el instalador; no se sobrescribio nada." >&2
      exit 1
    fi
    mv "$old_change" "$new_change"
    echo "Migrado ai-spec antiguo a: ${new_change#$TARGET/}"
  done
fi
if [ -d "$DEST/onboarding/generated" ]; then
  local_onboarding="$TARGET/.softlab-local/onboarding"
  if [ -e "$local_onboarding" ]; then
    echo "AVISO: conserva manualmente $DEST/onboarding/generated; ya existe .softlab-local/onboarding." >&2
  else
    mkdir -p "$TARGET/.softlab-local"
    mv "$DEST/onboarding/generated" "$local_onboarding"
    echo "Migrado onboarding local a: .softlab-local/onboarding"
  fi
fi

# Verificadores y utilidades.
mkdir -p "$DEST/install/hooks"
mkdir -p "$DEST/install/templates"
for s in verify-neutral-package.sh verify-neutral-package.ps1 verify-governance.sh verify-governance.ps1 \
         verify-story.sh verify-story.ps1 hermes-enrich.sh hermes-enrich.ps1 \
         setup-hermes.sh setup-hermes.ps1 configure-knowledge.sh configure-knowledge.ps1 \
         scaffold-feature.sh scaffold-feature.ps1 scaffold-ai-spec.sh scaffold-ai-spec.ps1 \
         scaffold-layer.sh scaffold-layer.ps1 rebrand.sh rebrand.ps1 \
         bootstrap-project.sh bootstrap-project.ps1 verify-openapi.sh verify-openapi.ps1 \
         build-features-dashboard.sh build-features-dashboard.ps1 \
         run-quality-gates.sh run-quality-gates.ps1 \
         install-hooks.sh install-hooks.ps1 build-adapters.sh build-adapters.ps1 neutral-allowlist.txt; do
  cp "$ROOT_DIR/install/$s" "$DEST/install/" 2>/dev/null || true
done
cp "$ROOT_DIR/install/hooks/pre-commit" "$DEST/install/hooks/" 2>/dev/null || true
if [ -d "$ROOT_DIR/install/hooks/claude" ]; then
  mkdir -p "$DEST/install/hooks/claude"
  cp "$ROOT_DIR/install/hooks/claude/"* "$DEST/install/hooks/claude/" 2>/dev/null || true
fi

# Claude Code: agentes, skills y rules generados al raiz del producto (regenerables
# con .softlab/install/build-adapters.*; la fuente neutral viaja en .softlab/).
for cd_dir in agents skills rules; do
  if [ -d "$ROOT_DIR/.claude/$cd_dir" ]; then
    mkdir -p "$TARGET/.claude/$cd_dir"
    cp -R "$ROOT_DIR/.claude/$cd_dir/." "$TARGET/.claude/$cd_dir/"
  fi
done
# Hooks de Claude: settings con rutas al .softlab del producto. No pisar settings existentes.
settings_body='{
  "hooks": {
    "PreToolUse": [
      { "matcher": "Edit|Write",
        "hooks": [ { "type": "command", "command": "bash .softlab/install/hooks/claude/run-hook.sh pretooluse-guard" } ] },
      { "matcher": "Bash|PowerShell",
        "hooks": [ { "type": "command", "command": "bash .softlab/install/hooks/claude/run-hook.sh pretooluse-bash-guard" } ] }
    ],
    "PostToolUse": [
      { "matcher": "Edit|Write",
        "hooks": [ { "type": "command", "command": "bash .softlab/install/hooks/claude/run-hook.sh posttooluse-remind" } ] }
    ],
    "Stop": [
      { "hooks": [ { "type": "command", "command": "bash .softlab/install/hooks/claude/run-hook.sh stop-gate", "timeout": 120 } ] }
    ]
  }
}'
if [ -f "$TARGET/.claude/settings.json" ]; then
  printf '%s\n' "$settings_body" > "$TARGET/.claude/settings.softlab.json"
  echo "AVISO: .claude/settings.json ya existia; hooks propuestos en .claude/settings.softlab.json (mezclalos a mano)."
else
  mkdir -p "$TARGET/.claude"
  printf '%s\n' "$settings_body" > "$TARGET/.claude/settings.json"
  echo "Claude Code: hooks de gobernanza registrados en .claude/settings.json."
fi
cp "$ROOT_DIR/install/templates/governance-check.product.yml" "$DEST/install/templates/" 2>/dev/null || true

# Adaptadores por IDE/copilot al raiz del repo de producto (donde cada herramienta los lee).
# NO se pisan archivos existentes: si el repo ya tiene AGENTS.md/CLAUDE.md propios,
# se conservan y solo se les anexa el puntero al ecosistema.
SOFTLAB_MARKER='Softlab (gobernanza instalada)'
copy_or_pointer() { # copy_or_pointer <src> <dst> <is_md:0|1>
  local src="$1" dst="$2" is_md="$3"
  [ -f "$src" ] || return 0
  if [ -f "$dst" ]; then
    if [ "$is_md" = "1" ] && ! grep -Fq "$SOFTLAB_MARKER" "$dst"; then
      {
        printf '\n## %s\n\n' "$SOFTLAB_MARKER"
        printf 'Este repo usa el Softlab (SDD, CP0-CP5, TRUST 5). Reglas y metodo: `.softlab/AGENTS.md`.\n'
        printf 'Carriles: Respuesta / FTD / Contrato (`.softlab/docs/work-lanes.md`); tests primero con evidencia RED -> GREEN.\n'
        printf 'Skills: /enrich /estimate /test-plan /ftd /feature /intake /spec /adr /ui-from-design /qa-validate /document /trust5. Gates: `.softlab/install/verify-governance.sh`.\n'
      } >> "$dst"
      echo "Conservado $(basename "$dst") existente; se anexo el puntero al Softlab."
    else
      echo "Conservado $(basename "$dst") existente (sin cambios)."
    fi
  else
    cp "$src" "$dst"
  fi
}
copy_or_pointer "$ROOT_DIR/AGENTS.md"       "$TARGET/AGENTS.md"       1
copy_or_pointer "$ROOT_DIR/CLAUDE.md"       "$TARGET/CLAUDE.md"       1
copy_or_pointer "$ROOT_DIR/GEMINI.md"       "$TARGET/GEMINI.md"       1
copy_or_pointer "$ROOT_DIR/.aider.conf.yml" "$TARGET/.aider.conf.yml" 0
copy_or_pointer "$ROOT_DIR/.clinerules"     "$TARGET/.clinerules"     0
copy_or_pointer "$ROOT_DIR/.cursorrules"    "$TARGET/.cursorrules"    0
copy_or_pointer "$ROOT_DIR/.windsurfrules"  "$TARGET/.windsurfrules"  0
mkdir -p "$TARGET/.github"
cp "$ROOT_DIR/.github/copilot-instructions.md"  "$TARGET/.github/copilot-instructions.md" 2>/dev/null || true
mkdir -p "$TARGET/.cursor/rules"
cp -R "$ROOT_DIR/.cursor/rules/." "$TARGET/.cursor/rules/" 2>/dev/null || true
mkdir -p "$TARGET/.cursor/agents"
cp -R "$ROOT_DIR/.cursor/agents/." "$TARGET/.cursor/agents/" 2>/dev/null || true
mkdir -p "$TARGET/.continue"
cp -R "$ROOT_DIR/.continue/." "$TARGET/.continue/" 2>/dev/null || true

# CI opcional: workflow de gates (apuntando a .softlab/) + PR template.
if [ "$WITH_CI" -eq 1 ]; then
  mkdir -p "$TARGET/.github/workflows"
  cp "$ROOT_DIR/install/templates/governance-check.product.yml" "$TARGET/.github/workflows/softlab-gates.yml" 2>/dev/null || true
  cp "$ROOT_DIR/.github/pull_request_template.md"               "$TARGET/.github/pull_request_template.md" 2>/dev/null || true
  echo "CI: workflow softlab-gates (lee .softlab/) y pull_request_template copiados."
fi

# Post-install: crea el perfil una sola vez. En reinstalaciones/actualizaciones,
# conserva intacta la configuracion local del producto.
LOCAL_PROFILE="$DEST/team-bootstrap/project-profile.local.yml"
if [ ! -f "$LOCAL_PROFILE" ]; then
  if [ -f "$DEST/team-bootstrap/project-profile.local.example.yml" ]; then
    cp "$DEST/team-bootstrap/project-profile.local.example.yml" "$LOCAL_PROFILE"
  else
    cp "$DEST/team-bootstrap/project-profile.yml" "$LOCAL_PROFILE" 2>/dev/null || true
  fi
  echo "Perfil local creado: .softlab/team-bootstrap/project-profile.local.yml (editalo con datos reales)."
else
  echo "Perfil local existente conservado: .softlab/team-bootstrap/project-profile.local.yml"
fi

# Fuentes de conocimiento para /enrich: repos del workspace y, opcionalmente, Hermes.
# Con --hermes/--no-hermes no pregunta (CI); en una terminal interactiva pregunta.
if [ -n "$HERMES_FLAG" ] || { [ -t 0 ] && ! grep -q '^knowledge:' "$LOCAL_PROFILE"; }; then
  KNOWLEDGE_ARGS=()
  [ -n "$HERMES_FLAG" ] && KNOWLEDGE_ARGS+=("$HERMES_FLAG")
  [ -n "$HERMES_CONTEXT" ] && KNOWLEDGE_ARGS+=(--context "$HERMES_CONTEXT")
  bash "$DEST/install/configure-knowledge.sh" "$LOCAL_PROFILE" ${KNOWLEDGE_ARGS[@]+"${KNOWLEDGE_ARGS[@]}"} ||
    echo "AVISO: no se configuraron las fuentes de conocimiento; usa .softlab/install/configure-knowledge.sh" >&2
else
  echo "Hermes: sin cambios en el perfil local. Para activarlo o cambiarlo: .softlab/install/configure-knowledge.sh .softlab/team-bootstrap/project-profile.local.yml --hermes"
fi

# Post-install: ignorar solo configuracion local. work/features y ai-specs/changes
# deben versionarse con el producto.
GI="$TARGET/.gitignore"
touch "$GI"
for pat in ".softlab/team-bootstrap/project-profile.local.yml" ".softlab-local/" ".claude/settings.local.json"; do
  grep -qxF "$pat" "$GI" 2>/dev/null || echo "$pat" >> "$GI"
done
if grep -qxF "work/" "$GI" 2>/dev/null; then
  echo "AVISO: .gitignore ya contiene work/. Quitalo si deseas versionar CP0-CP5 y habilitar el gate SPEC en CI."
fi
if grep -Eq '^(ai-specs/|ai-specs/changes/)$' "$GI" 2>/dev/null; then
  echo "AVISO: .gitignore ignora ai-specs. Quita esa regla para versionar los cambios ligeros del producto."
fi

cat > "$DEST/README.md" <<'EOF'
# Softlab (instalado)

Gobierno y plantillas del Softlab dentro de este repo de producto.

- Reglas para agentes: ../AGENTS.md (y adaptadores por IDE en el raiz del repo).
- Adaptadores por IDE/copilot: AGENTS.md, CLAUDE.md, GEMINI.md, .github/copilot-instructions.md, .cursorrules, .windsurfrules, .clinerules, .continue/rules/, .aider.conf.yml.
- Cursor opcional: ../.cursor/rules/ y ../.cursor/agents/ si trabajas con Cursor.
- Ciclo CP0-CP5: core/feature-lifecycle.md
- Carriles de trabajo (Respuesta / FTD / Contrato) y tests primero: docs/work-lanes.md
- Base de conocimiento Hermes (opcional): .softlab/install/configure-knowledge.sh .softlab/team-bootstrap/project-profile.local.yml --hermes ; credenciales por usuario: .softlab/install/setup-hermes.sh
- Historia antes de desarrollo: .softlab/install/scaffold-feature.sh --story <slug> (llenar con /enrich; validar con .softlab/install/verify-story.sh)
- Cambio acotado (FTD): .softlab/install/scaffold-feature.sh --ftd <slug>
- Crear feature desde el raiz del producto: .softlab/install/scaffold-feature.sh <slug>
- Modo ai-specs: .softlab/install/scaffold-ai-spec.sh <change-name> -> ai-specs/changes/
- Nueva capa: .softlab/install/scaffold-layer.sh <nombre> <runtime>
- Rebrand: .softlab/install/rebrand.sh "<tu organizacion>"
- Perfil del equipo: .softlab/install/bootstrap-project.sh (wizard) o edita .softlab/team-bootstrap/project-profile.local.yml.
- Reinstalacion segura: actualiza el marco y conserva project-profile.local.yml.
- Verificar perfil: .softlab/install/verify-governance.sh .softlab --profile .softlab/team-bootstrap/project-profile.local.yml
- Gates de codigo: .softlab/install/run-quality-gates.sh .softlab/team-bootstrap/project-profile.local.yml .
- OpenAPI vs spec (CP4): .softlab/install/verify-openapi.sh <cp2-spec> <openapi>
- Estado de features: .softlab/install/build-features-dashboard.sh -> work/features-status.html
- SDD: .softlab/docs/spec-driven-development.md
- Guias opcionales por stack: .softlab/examples/stack-guides/

Ejecuta esos comandos desde la raiz del producto. Las features reales viven en
work/features/ y los cambios ligeros en ai-specs/changes/. Ambos deben versionarse con
el producto y nunca se escriben dentro de .softlab/.
EOF

# Sincroniza los artefactos generados (incluido el bloque softlab:workflow de los adaptadores
# de la raiz) con la fuente neutral recien copiada; cubre reinstalaciones/actualizaciones.
bash "$DEST/install/build-adapters.sh" >/dev/null ||
  echo "AVISO: no se pudieron regenerar los adapters; corre .softlab/install/build-adapters.sh" >&2

echo "OK: Softlab instalado en $DEST"
echo "Adaptadores de IDE/copilot copiados al raiz de: $TARGET"
echo ".gitignore actualizado (configuracion local ignorada; work/features y ai-specs/changes quedan versionables)."
echo
echo "Siguiente:"
echo "  1) Edita .softlab/team-bootstrap/project-profile.local.yml (active_layers + runtime)."
echo "  2) Valida: .softlab/install/verify-governance.sh .softlab --profile .softlab/team-bootstrap/project-profile.local.yml"
echo "  3) Abre el repo en tu IDE/agente (AGENTS.md + adaptador) y corre .softlab/install/scaffold-feature.sh <slug>."
