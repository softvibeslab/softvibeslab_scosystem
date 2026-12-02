#!/usr/bin/env pwsh
# Onboarding del Softlab (Windows / PowerShell).
# Equivalente a install/start-onboarding.sh. Genera un perfil local por area e IDE.

$ErrorActionPreference = 'Stop'

$RootDir = Split-Path -Parent $PSScriptRoot
$OutDir  = Join-Path $RootDir 'onboarding/generated'
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

Write-Host "Softlab - Onboarding`n"
Write-Host "Area:"
$areas = @(
  'Producto','Backend','Frontend','Android','iOS','MAUI','QA',
  'Seguridad','DevOps','Datos','Documentacion tecnica','Liderazgo tecnico'
)
for ($i = 0; $i -lt $areas.Count; $i++) { Write-Host ("  {0}) {1}" -f ($i + 1), $areas[$i]) }
$AreaChoice = Read-Host "Selecciona area [1-12]"

Write-Host "`nIDE o copilot:"
$ides = @(
  'Cursor','Antigravity','VS Code','Android Studio','Visual Studio',
  'JetBrains','Claude Code','GitHub Copilot','Gemini CLI','Windsurf',
  'Cline','Continue','Aider','Otro'
)
for ($i = 0; $i -lt $ides.Count; $i++) { Write-Host ("  {0}) {1}" -f ($i + 1), $ides[$i]) }
$IdeChoice = Read-Host "Selecciona IDE/copilot [1-14]"

switch ($AreaChoice) {
  '1'  { $Area='Producto';              $ReadFirst='core/feature-lifecycle.md templates/spec-template.md';                     $Agents='product-manager hermes-feature-orchestrator' }
  '2'  { $Area='Backend';               $ReadFirst='layer-packs/backend/QUICKSTART.md layer-packs/backend/DATABASE_CONTEXT.md'; $Agents='backend-api-expert data-schema-expert' }
  '3'  { $Area='Frontend';              $ReadFirst='layer-packs/frontend/QUICKSTART.md core/trust5-checklist.md';              $Agents='frontend-ui-specialist qa-test-strategist' }
  '4'  { $Area='Android';               $ReadFirst='layer-packs/android/QUICKSTART.md layer-packs/android/DATABASE_CONTEXT.md'; $Agents='mobile-architect android-architect sync' }
  '5'  { $Area='iOS';                   $ReadFirst='layer-packs/ios/QUICKSTART.md layer-packs/ios/DATABASE_CONTEXT.md';        $Agents='mobile-architect sync security' }
  '6'  { $Area='MAUI';                  $ReadFirst='layer-packs/maui/QUICKSTART.md templates/layer-profile-template.yml';      $Agents='mobile-architect maui-app-specialist' }
  '7'  { $Area='QA';                    $ReadFirst='core/trust5-checklist.md agents-neutral/qa-test-strategist.md';            $Agents='qa-test-strategist' }
  '8'  { $Area='Seguridad';             $ReadFirst='agents-neutral/security.md database-context/database-context-policy.md'; $Agents='security' }
  '9'  { $Area='DevOps';                $ReadFirst='layer-packs/infra/QUICKSTART.md INSTALL_ECOSYSTEM.md agents-neutral/devops-release.md'; $Agents='devops-release' }
  '10' { $Area='Datos';                 $ReadFirst='layer-packs/data/QUICKSTART.md database-context/data-model-template.md';   $Agents='data-schema-expert sync' }
  '11' { $Area='Documentacion tecnica'; $ReadFirst='docs/how-to-start-a-feature.md docs/how-to-run-cp0-cp5.md';                $Agents='tech-writer hermes-feature-orchestrator' }
  '12' { $Area='Liderazgo tecnico';     $ReadFirst='core/governance.md core/raci.md';                                         $Agents='hermes-orchestrator solution-architect' }
  default { $Area='No definida';        $ReadFirst='README.md START_HERE.md';                                                 $Agents='hermes-orchestrator' }
}

switch ($IdeChoice) {
  '1'  { $Ide='Cursor';         $IdeNote='Abre la carpeta completa y pide leer README.md, START_HERE.md y tu layer pack.' }
  '2'  { $Ide='Antigravity';    $IdeNote='Usa modo agentic: onboarding, spec, plan y evidencia.' }
  '3'  { $Ide='VS Code';        $IdeNote='Usa terminal integrada y ejecuta este script cuando cambie tu area.' }
  '4'  { $Ide='Android Studio'; $IdeNote='Empieza por Android y contexto de datos si hay persistencia local.' }
  '5'  { $Ide='Visual Studio';  $IdeNote='Empieza por MAUI o backend segun tu solucion.' }
  '6'  { $Ide='JetBrains';      $IdeNote='Usa el paquete como workspace de conocimiento y tareas por capa.' }
  '7'  { $Ide='Claude Code';    $IdeNote='Pide leer AGENTS.md y operar CP0-CP5.' }
  '8'  { $Ide='GitHub Copilot'; $IdeNote='Usa prompts/neutral-agent-contract.md.' }
  '9'  { $Ide='Gemini CLI';     $IdeNote='Carga README.md y START_HERE.md antes de pedir tareas.' }
  '10' { $Ide='Windsurf';       $IdeNote='Manten cambios acotados por capa y evidencia.' }
  '11' { $Ide='Cline';           $IdeNote='Usa .clinerules y pide leer AGENTS.md antes de modificar archivos.' }
  '12' { $Ide='Continue';        $IdeNote='Usa .continue/rules/softlab.md y trabaja desde la SPEC aprobada.' }
  '13' { $Ide='Aider';           $IdeNote='Usa .aider.conf.yml; carga AGENTS.md y limita cambios a los Repo Paths del CP3.' }
  default { $Ide='Otro';        $IdeNote='Empieza por README.md, START_HERE.md y el layer pack de tu area.' }
}

$profile = [ordered]@{
  area       = $Area
  ide        = $Ide
  read_first = $ReadFirst
  agents     = $Agents
}
$profile | ConvertTo-Json | Set-Content -Encoding utf8 (Join-Path $OutDir 'profile.local.json')

$startForYou = @"
# Ruta Personal De Onboarding

## Perfil

- Area: $Area
- IDE/Copilot: $Ide

## Leer Primero

$ReadFirst

## Agentes Sugeridos

$Agents

## Nota Para Tu IDE

$IdeNote

## Prompt Inicial

``````text
Actua como $Area dentro del Softlab. Usa $Ide como entorno de trabajo. Lee START_HERE.md, core/feature-lifecycle.md y los artefactos recomendados para mi area. No inventes APIs, rutas, metricas ni datos. Dame mi siguiente paso, riesgos, preguntas abiertas y checklist TRUST 5.
``````
"@
$startForYou | Set-Content -Encoding utf8 (Join-Path $OutDir 'START_FOR_YOU.md')

Write-Host "`nPerfil generado:"
Write-Host ("  {0}" -f (Join-Path $OutDir 'profile.local.json'))
Write-Host ("  {0}" -f (Join-Path $OutDir 'START_FOR_YOU.md'))
Write-Host "`nSiguiente paso: abre onboarding/generated/START_FOR_YOU.md"
