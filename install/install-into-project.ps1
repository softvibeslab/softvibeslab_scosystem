#!/usr/bin/env pwsh
# Instala el Softlab dentro del repo real de un producto (Windows / PowerShell).
# Copia gobierno, reglas, adaptadores, plantillas y capas (no onboarding ni ejemplos).
#
# Uso:
#   ./install/install-into-project.ps1 -Target <ruta-al-repo-de-producto> [-WithCi]
#        [-Hermes [-HermesContext ask|workspace+hermes|workspace] | -NoHermes]
# Sin -Hermes/-NoHermes y en una terminal interactiva, pregunta si el proyecto usara Hermes
# (base de conocimiento) y, si hace falta, pide URL y token (install/setup-hermes.ps1).

param(
  [Parameter(Mandatory = $true)][string]$Target,
  [switch]$WithCi,
  [switch]$Hermes,
  [switch]$NoHermes,
  [string]$HermesContext
)

$ErrorActionPreference = 'Stop'
$RootDir = Split-Path -Parent $PSScriptRoot

if (-not (Test-Path -PathType Container $Target)) {
  Write-Error "No existe el directorio destino: $Target"; exit 1
}

$dest = Join-Path $Target '.softlab'
New-Item -ItemType Directory -Force -Path $dest | Out-Null

# Gobierno, plantillas y referencias reutilizables.
# team-bootstrap se copia por allowlist abajo para no transportar ni sobrescribir
# project-profile.local.yml, que pertenece exclusivamente al producto destino.
foreach ($item in @('core', 'docs', 'templates', 'layer-packs', 'database-context', 'adapters', 'prompts', 'examples', 'agents-neutral', 'skills-neutral', 'rules-neutral', '.cursor', '.continue', '.github', '.aider.conf.yml', '.clinerules', '.cursorrules', '.windsurfrules', 'AGENTS.md', 'CLAUDE.md', 'GEMINI.md', 'CONTRIBUTING.md', 'LICENSE', 'VERSION', 'START_HERE.md', 'INSTALL_ECOSYSTEM.md')) {
  $src = Join-Path $RootDir $item
  if (Test-Path $src) { Copy-Item -Recurse -Force $src $dest }
}
# docs/ScriptDB es documentacion de datos del propio paquete fuente (excepcion de
# neutral-allowlist): no viaja a productos. Tambien limpia copias de versiones anteriores.
$scriptDb = Join-Path $dest 'docs/ScriptDB'
if (Test-Path $scriptDb) { Remove-Item -Recurse -Force $scriptDb }
$teamBootstrapDest = Join-Path $dest 'team-bootstrap'
New-Item -ItemType Directory -Force -Path $teamBootstrapDest | Out-Null
foreach ($item in @('README.md', 'project-profile.yml', 'project-profile.local.example.yml', 'project-profile.local.example.dotnet.yml', 'project-profile.local.example.polyglot.yml')) {
  $src = Join-Path $RootDir "team-bootstrap/$item"
  if (Test-Path $src) { Copy-Item -Force $src $teamBootstrapDest }
}

# Copia ai-specs y onboarding por allowlist: nunca transporta trabajo local ignorado
# del repositorio central al producto.
$aiSpecDest = Join-Path $dest 'ai-specs'
$aiChangesDest = Join-Path $aiSpecDest 'changes'
$onboardingDest = Join-Path $dest 'onboarding'
New-Item -ItemType Directory -Force -Path $aiChangesDest, $onboardingDest | Out-Null
Copy-Item -Force (Join-Path $RootDir 'ai-specs/README.md') $aiSpecDest
Copy-Item -Force (Join-Path $RootDir 'ai-specs/mapping-cp0-cp5.md') $aiSpecDest
$templateDest = Join-Path $aiChangesDest '_template'
if (Test-Path $templateDest) { Remove-Item -Recurse -Force $templateDest }
Copy-Item -Recurse -Force (Join-Path $RootDir 'ai-specs/changes/_template') $aiChangesDest
foreach ($item in @('area-ide-matrix.md', 'onboarding-playbook.md', 'onboarding-preview.png', 'tooling-registry.yml')) {
  Copy-Item -Force (Join-Path $RootDir "onboarding/$item") $onboardingDest
}

# Migra artefactos creados por versiones antiguas dentro del marco. Nunca sobrescribe.
$productAiChanges = Join-Path $Target 'ai-specs/changes'
New-Item -ItemType Directory -Force -Path $productAiChanges | Out-Null
foreach ($oldChange in @(Get-ChildItem -Path $aiChangesDest -Force -ErrorAction SilentlyContinue)) {
  if ($oldChange.Name -eq '_template') { continue }
  $newChange = Join-Path $productAiChanges $oldChange.Name
  if (Test-Path $newChange) {
    Write-Error "No se puede migrar $($oldChange.FullName) porque ya existe $newChange. Resuelve el conflicto; no se sobrescribio nada."
    exit 1
  }
  Move-Item $oldChange.FullName $newChange
  Write-Host "Migrado ai-spec antiguo a: ai-specs/changes/$($oldChange.Name)"
}
$generatedOnboarding = Join-Path $onboardingDest 'generated'
if (Test-Path $generatedOnboarding) {
  $localOnboarding = Join-Path $Target '.softlab-local/onboarding'
  if (Test-Path $localOnboarding) {
    Write-Warning "Conserva manualmente $generatedOnboarding; ya existe .softlab-local/onboarding."
  } else {
    New-Item -ItemType Directory -Force -Path (Join-Path $Target '.softlab-local') | Out-Null
    Move-Item $generatedOnboarding $localOnboarding
    Write-Host 'Migrado onboarding local a: .softlab-local/onboarding'
  }
}

# Verificadores y utilidades.
$instDest = Join-Path $dest 'install/hooks'
New-Item -ItemType Directory -Force -Path $instDest | Out-Null
$instTemplatesDest = Join-Path $dest 'install/templates'
New-Item -ItemType Directory -Force -Path $instTemplatesDest | Out-Null
foreach ($s in @('verify-neutral-package.sh','verify-neutral-package.ps1','verify-governance.sh','verify-governance.ps1','verify-story.sh','verify-story.ps1','hermes-enrich.sh','hermes-enrich.ps1','setup-hermes.sh','setup-hermes.ps1','configure-knowledge.sh','configure-knowledge.ps1','scaffold-feature.sh','scaffold-feature.ps1','scaffold-ai-spec.sh','scaffold-ai-spec.ps1','scaffold-layer.sh','scaffold-layer.ps1','rebrand.sh','rebrand.ps1','bootstrap-project.sh','bootstrap-project.ps1','verify-openapi.sh','verify-openapi.ps1','build-features-dashboard.sh','build-features-dashboard.ps1','run-quality-gates.sh','run-quality-gates.ps1','install-hooks.sh','install-hooks.ps1','build-adapters.sh','build-adapters.ps1','neutral-allowlist.txt')) {
  $src = Join-Path $RootDir "install/$s"
  if (Test-Path $src) { Copy-Item -Force $src (Join-Path $dest 'install') }
}
$hook = Join-Path $RootDir 'install/hooks/pre-commit'
if (Test-Path $hook) { Copy-Item -Force $hook $instDest }
$claudeHooksSrc = Join-Path $RootDir 'install/hooks/claude'
if (Test-Path $claudeHooksSrc) { Copy-Item -Recurse -Force $claudeHooksSrc (Join-Path $instDest 'claude') }
$productWorkflow = Join-Path $RootDir 'install/templates/governance-check.product.yml'
if (Test-Path $productWorkflow) { Copy-Item -Force $productWorkflow $instTemplatesDest }

# Adaptadores por IDE/copilot al raiz del repo de producto.
# NO se pisan archivos existentes: si el repo ya tiene AGENTS.md/CLAUDE.md propios,
# se conservan y solo se les anexa el puntero al ecosistema.
$softlabMarker = 'Softlab (gobernanza instalada)'
$softlabPointer = @"

## $softlabMarker

Este repo usa el Softlab (SDD, CP0-CP5, TRUST 5). Reglas y metodo: ``.softlab/AGENTS.md``.
Carriles: Respuesta / FTD / Contrato (``.softlab/docs/work-lanes.md``); tests primero con evidencia RED -> GREEN.
Skills: /enrich /estimate /test-plan /ftd /feature /intake /spec /adr /ui-from-design /qa-validate /document /trust5. Gates: ``.softlab/install/verify-governance.ps1``.
"@
foreach ($pair in @(
    @('AGENTS.md', 'AGENTS.md'),
    @('CLAUDE.md', 'CLAUDE.md'),
    @('GEMINI.md', 'GEMINI.md'),
    @('.aider.conf.yml', '.aider.conf.yml'),
    @('.clinerules', '.clinerules'),
    @('.cursorrules', '.cursorrules'),
    @('.windsurfrules', '.windsurfrules'))) {
  $src = Join-Path $RootDir $pair[0]
  $dst = Join-Path $Target $pair[1]
  if (-not (Test-Path $src)) { continue }
  if (Test-Path $dst) {
    if (($pair[1] -in @('AGENTS.md', 'CLAUDE.md', 'GEMINI.md')) -and
        -not (Select-String -Path $dst -Pattern ([regex]::Escape($softlabMarker)) -Quiet)) {
      Add-Content -Path $dst -Value $softlabPointer
      Write-Host "Conservado $($pair[1]) existente; se anexo el puntero al Softlab."
    } else {
      Write-Host "Conservado $($pair[1]) existente (sin cambios)."
    }
  } else {
    Copy-Item -Force $src $dst
  }
}
New-Item -ItemType Directory -Force -Path (Join-Path $Target '.github') | Out-Null
$ci = Join-Path $RootDir '.github/copilot-instructions.md'
if (Test-Path $ci) { Copy-Item -Force $ci (Join-Path $Target '.github/copilot-instructions.md') }
New-Item -ItemType Directory -Force -Path (Join-Path $Target '.cursor/rules') | Out-Null
$rulesSrc = Join-Path $RootDir '.cursor/rules'
if (Test-Path $rulesSrc) { Copy-Item -Recurse -Force (Join-Path $rulesSrc '*') (Join-Path $Target '.cursor/rules') }
New-Item -ItemType Directory -Force -Path (Join-Path $Target '.cursor/agents') | Out-Null
$agentsSrc = Join-Path $RootDir '.cursor/agents'
if (Test-Path $agentsSrc) { Copy-Item -Recurse -Force (Join-Path $agentsSrc '*') (Join-Path $Target '.cursor/agents') }
New-Item -ItemType Directory -Force -Path (Join-Path $Target '.continue') | Out-Null
$continueSrc = Join-Path $RootDir '.continue'
if (Test-Path $continueSrc) { Copy-Item -Recurse -Force (Join-Path $continueSrc '*') (Join-Path $Target '.continue') }

# Claude Code: agentes, skills y rules generados al raiz del producto (regenerables
# con .softlab/install/build-adapters.*; la fuente neutral viaja en .softlab/).
foreach ($cd in @('agents', 'skills', 'rules')) {
  $src = Join-Path $RootDir ".claude/$cd"
  if (Test-Path $src) {
    New-Item -ItemType Directory -Force -Path (Join-Path $Target ".claude/$cd") | Out-Null
    Copy-Item -Recurse -Force (Join-Path $src '*') (Join-Path $Target ".claude/$cd")
  }
}
# Hooks de Claude: settings con rutas al .softlab del producto. No pisar settings existentes.
$settingsBody = @"
{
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
}
"@
$settingsPath = Join-Path $Target '.claude/settings.json'
if (Test-Path $settingsPath) {
  $settingsBody | Out-File -Encoding utf8 (Join-Path $Target '.claude/settings.softlab.json')
  Write-Host "AVISO: .claude/settings.json ya existia; hooks propuestos en .claude/settings.softlab.json (mezclalos a mano)."
} else {
  New-Item -ItemType Directory -Force -Path (Join-Path $Target '.claude') | Out-Null
  $settingsBody | Out-File -Encoding utf8 $settingsPath
  Write-Host "Claude Code: hooks de gobernanza registrados en .claude/settings.json."
}

if ($WithCi) {
  New-Item -ItemType Directory -Force -Path (Join-Path $Target '.github/workflows') | Out-Null
  $wf = Join-Path $RootDir 'install/templates/governance-check.product.yml'
  if (Test-Path $wf) { Copy-Item -Force $wf (Join-Path $Target '.github/workflows/softlab-gates.yml') }
  $pr = Join-Path $RootDir '.github/pull_request_template.md'
  if (Test-Path $pr) { Copy-Item -Force $pr (Join-Path $Target '.github/pull_request_template.md') }
  Write-Host "CI: workflow softlab-gates (lee .softlab/) y pull_request_template copiados."
}

# Post-install: crea el perfil una sola vez. En reinstalaciones/actualizaciones,
# conserva intacta la configuracion local del producto.
$localProfile = Join-Path $dest 'team-bootstrap/project-profile.local.yml'
if (-not (Test-Path $localProfile)) {
  $example = Join-Path $dest 'team-bootstrap/project-profile.local.example.yml'
  $base = if (Test-Path $example) { $example } else { Join-Path $dest 'team-bootstrap/project-profile.yml' }
  if (Test-Path $base) { Copy-Item -Force $base $localProfile; Write-Host "Perfil local creado: .softlab/team-bootstrap/project-profile.local.yml" }
} else {
  Write-Host "Perfil local existente conservado: .softlab/team-bootstrap/project-profile.local.yml"
}

# Fuentes de conocimiento para /enrich: repos del workspace y, opcionalmente, Hermes.
# Con -Hermes/-NoHermes no pregunta (CI); en una terminal interactiva pregunta.
$hasKnowledge = (Test-Path $localProfile) -and ([System.IO.File]::ReadAllText($localProfile) -match '(?m)^knowledge:')
if ($Hermes -or $NoHermes -or (-not [Console]::IsInputRedirected -and -not $hasKnowledge)) {
  $kArgs = @{ ProfileFile = $localProfile }
  if ($Hermes) { $kArgs.Hermes = $true }
  if ($NoHermes) { $kArgs.NoHermes = $true }
  if ($HermesContext) { $kArgs.Context = $HermesContext }
  & (Join-Path $dest 'install/configure-knowledge.ps1') @kArgs
  if ($LASTEXITCODE -ne 0) { Write-Warning 'No se configuraron las fuentes de conocimiento; usa .softlab/install/configure-knowledge.ps1' }
} else {
  Write-Host 'Hermes: sin cambios en el perfil local. Para activarlo o cambiarlo: .softlab/install/configure-knowledge.ps1 -ProfileFile .softlab/team-bootstrap/project-profile.local.yml -Hermes'
}

# Post-install: ignorar solo configuracion local. work/features y ai-specs/changes
# deben versionarse con el producto.
$gi = Join-Path $Target '.gitignore'
if (-not (Test-Path $gi)) { New-Item -ItemType File -Path $gi | Out-Null }
$giContent = Get-Content $gi -ErrorAction SilentlyContinue
foreach ($pat in @('.softlab/team-bootstrap/project-profile.local.yml', '.softlab-local/', '.claude/settings.local.json')) {
  if ($giContent -notcontains $pat) { Add-Content -Path $gi -Value $pat }
}
if ($giContent -contains 'work/') {
  Write-Host 'AVISO: .gitignore ya contiene work/. Quitalo si deseas versionar CP0-CP5 y habilitar el gate SPEC en CI.'
}
if (($giContent -contains 'ai-specs/') -or ($giContent -contains 'ai-specs/changes/')) {
  Write-Host 'AVISO: .gitignore ignora ai-specs. Quita esa regla para versionar los cambios ligeros del producto.'
}

@"
# Softlab (instalado)

Gobierno y plantillas del Softlab dentro de este repo de producto.

- Reglas para agentes: ../AGENTS.md (y adaptadores por IDE en el raiz del repo).
- Adaptadores por IDE/copilot: AGENTS.md, CLAUDE.md, GEMINI.md, .github/copilot-instructions.md, .cursorrules, .windsurfrules, .clinerules, .continue/rules/, .aider.conf.yml.
- Cursor opcional: ../.cursor/rules/ y ../.cursor/agents/ si trabajas con Cursor.
- Ciclo CP0-CP5: core/feature-lifecycle.md
- Carriles de trabajo (Respuesta / FTD / Contrato) y tests primero: docs/work-lanes.md
- Base de conocimiento Hermes (opcional): .softlab/install/configure-knowledge.ps1 -ProfileFile .softlab/team-bootstrap/project-profile.local.yml -Hermes ; credenciales por usuario: .softlab/install/setup-hermes.ps1
- Historia antes de desarrollo: .softlab/install/scaffold-feature.ps1 -Story -Slug <slug> (llenar con /enrich; validar con .softlab/install/verify-story.ps1)
- Cambio acotado (FTD): .softlab/install/scaffold-feature.ps1 -Ftd -Slug <slug>
- Crear feature desde el raiz del producto: .softlab/install/scaffold-feature.ps1 -Slug <slug>
- Modo ai-specs: pwsh -File .softlab/install/scaffold-ai-spec.ps1 -Name <nombre> -> ai-specs/changes/
- Nueva capa: pwsh -File .softlab/install/scaffold-layer.ps1 -Name <nombre> -Runtime <runtime>
- Rebrand: pwsh -File .softlab/install/rebrand.ps1 -NewName "<tu organizacion>"
- Perfil del equipo: pwsh -File .softlab/install/bootstrap-project.ps1 (wizard) o edita .softlab/team-bootstrap/project-profile.local.yml.
- Reinstalacion segura: actualiza el marco y conserva project-profile.local.yml.
- Verificar perfil: pwsh -File .softlab/install/verify-governance.ps1 -RootDir .softlab -ProfileFile .softlab/team-bootstrap/project-profile.local.yml
- Gates de codigo: pwsh -File .softlab/install/run-quality-gates.ps1 -Profile .softlab/team-bootstrap/project-profile.local.yml -RootDir .
- OpenAPI vs spec (CP4): pwsh -File .softlab/install/verify-openapi.ps1 -Spec <cp2-spec> -OpenApi <openapi>
- Estado de features: pwsh -File .softlab/install/build-features-dashboard.ps1 -> work/features-status.html
- SDD: .softlab/docs/spec-driven-development.md
- Guias opcionales por stack: .softlab/examples/stack-guides/

Ejecuta esos comandos desde la raiz del producto. Las features reales viven en
work/features/ y los cambios ligeros en ai-specs/changes/. Ambos deben versionarse con
el producto y nunca se escriben dentro de .softlab/.
"@ | Out-File -Encoding utf8 (Join-Path $dest 'README.md')

# Sincroniza los artefactos generados (incluido el bloque softlab:workflow de los adaptadores
# de la raiz) con la fuente neutral recien copiada; cubre reinstalaciones/actualizaciones.
& (Join-Path $dest 'install/build-adapters.ps1') | Out-Null
if ($LASTEXITCODE -ne 0) { Write-Warning "No se pudieron regenerar los adapters; corre .softlab/install/build-adapters.ps1" }

Write-Host "OK: Softlab instalado en $dest"
Write-Host "Adaptadores de IDE/copilot copiados al raiz de: $Target"
Write-Host ".gitignore actualizado (configuracion local ignorada; work/features y ai-specs/changes quedan versionables)."
Write-Host "Siguiente: edita .softlab/team-bootstrap/project-profile.local.yml, valida con --profile y abre en tu IDE/agente."
