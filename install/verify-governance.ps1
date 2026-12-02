#!/usr/bin/env pwsh
# Verificador de gobierno del Softlab (Windows / PowerShell).
# Equivalente a install/verify-governance.sh. Sin dependencias externas.
#
# Uso:
#   ./install/verify-governance.ps1 [-RootDir <path>] [-FeatureDir <path>] [-Strict]
#   ./install/verify-governance.ps1 [-RootDir <path>] -ChangedSince <git-ref> [-Strict]

param(
  [string]$RootDir,
  [string]$FeatureDir,
  [string]$ChangedSince,
  [string]$ProfileFile,
  [switch]$Strict
)

$ErrorActionPreference = 'Stop'

if (-not $RootDir) { $RootDir = Split-Path -Parent $PSScriptRoot }

$fail = $false
Write-Host "Verificando gobierno del ecosistema: $RootDir"

# 1. Metodologia core instalada.
$coreRequired = @(
  'core/feature-lifecycle.md',
  'core/principles.md',
  'core/trust5-checklist.md',
  'core/governance.md',
  'core/raci.md',
  'core/glossary.md',
  'core/definition-of-ready-done.md',
  'core/metrics.md'
)
foreach ($rel in $coreRequired) {
  if (-not (Test-Path -PathType Leaf (Join-Path $RootDir $rel))) {
    Write-Host "Falta core: $rel"; $fail = $true
  }
}

# 2. Plantillas del ciclo de vida completas.
$tmplRequired = @(
  'templates/intake-template.md',
  'templates/srs-template.md',
  'templates/spec-template.md',
  'templates/implementation-plan-template.md',
  'templates/validation-report-template.md',
  'templates/closure-template.md',
  'templates/adr-template.md',
  'templates/decision-log-template.md',
  'templates/raci-template.md',
  'templates/risk-register-template.md',
  'templates/test-plan-template.md',
  'templates/threat-model-template.md',
  'templates/postmortem-template.md',
  'templates/ftd-template.md'
)
foreach ($rel in $tmplRequired) {
  if (-not (Test-Path -PathType Leaf (Join-Path $RootDir $rel))) {
    Write-Host "Falta plantilla: $rel"; $fail = $true
  }
}

# 3. Catalogos extensibles (genericidad plataforma / IA / IDE).
$extRequired = @(
  'adapters/registry.yml',
  'adapters/_template.md',
  'onboarding/tooling-registry.yml',
  'layer-packs/_template/LAYER_PROFILE.yml',
  'layer-packs/_template/QUICKSTART.md',
  'layer-packs/_template/CHECKLISTS.md',
  'layer-packs/_template/DATABASE_CONTEXT.md',
  'prompts/neutral-agent-contract.md',
  'ai-specs/README.md',
  'ai-specs/mapping-cp0-cp5.md',
  'ai-specs/changes/_template/proposal.md',
  'ai-specs/changes/_template/design.md',
  'docs/README.md',
  'docs/project-isolation.md',
  'docs/verification-gates.md',
  '.cursor/rules/softlab.mdc',
  'docs/install-existing-project.md',
  'docs/quick-start.md',
  'docs/spec-driven-development.md',
  'docs/cp0-cp5-vs-ai-specs.md',
  'install/bootstrap-project.sh',
  'install/bootstrap-project.ps1',
  'install/verify-openapi.sh',
  'install/verify-openapi.ps1',
  'install/build-features-dashboard.sh',
  'install/build-features-dashboard.ps1',
  'install/templates/governance-check.product.yml',
  'examples/stack-guides/README.md',
  'templates/stack-guide-template.md',
  'rules-neutral/workflow-lanes.md',
  'rules-neutral/workflow-tdd.md',
  'skills-neutral/ftd.md',
  'skills-neutral/enrich.md',
  'skills-neutral/test-plan.md',
  'skills-neutral/qa-validate.md',
  'skills-neutral/ui-from-design.md',
  'templates/story-enrichment-template.md',
  'skills-neutral/estimate.md',
  'skills-neutral/document.md',
  'rules-neutral/workflow-ready.md',
  'install/verify-story.sh',
  'install/verify-story.ps1',
  'docs/story-readiness.md',
  'install/hermes-enrich.sh',
  'install/hermes-enrich.ps1',
  'install/setup-hermes.sh',
  'install/setup-hermes.ps1',
  'install/configure-knowledge.sh',
  'install/configure-knowledge.ps1',
  'docs/hermes-integration.md',
  'docs/work-lanes.md'
)
foreach ($rel in $extRequired) {
  if (-not (Test-Path -PathType Leaf (Join-Path $RootDir $rel))) {
    Write-Host "Falta extensibilidad: $rel"; $fail = $true
  }
}

# Una copia instalada no debe contener expedientes del producto dentro del marco.
if ((Split-Path -Leaf $RootDir) -eq '.softlab') {
  if (Test-Path -PathType Container (Join-Path $RootDir 'work')) {
    Write-Host 'Aislamiento invalido: .softlab/work no debe existir; mueve sus artefactos a la raiz del producto.'
    $fail = $true
  }
  $changesDir = Join-Path $RootDir 'ai-specs/changes'
  if (Test-Path -PathType Container $changesDir) {
    foreach ($change in @(Get-ChildItem -Path $changesDir -Force)) {
      if ($change.Name -eq '_template') { continue }
      Write-Host "Aislamiento invalido: ai-specs/changes/$($change.Name) es trabajo de producto dentro del marco."
      $fail = $true
    }
  }
}

# 4. Validacion opcional de una iniciativa concreta.
# 3b. Guard de drift: cada label del menu de start-onboarding debe existir en el tooling-registry.
$reg = Join-Path $RootDir 'onboarding/tooling-registry.yml'
$onb = Join-Path $RootDir 'install/start-onboarding.ps1'
if (Test-Path $reg) {
  $regText = Get-Content -Raw $reg
  # start-onboarding.ps1: labels exactos de areas/ides declaradas en el switch.
  if (Test-Path $onb) {
    foreach ($label in (Select-String -Path $onb -Pattern "Area='([^']+)'|Ide='([^']+)'" -AllMatches |
        ForEach-Object { $_.Matches } | ForEach-Object { if ($_.Groups[1].Value) { $_.Groups[1].Value } else { $_.Groups[2].Value } } | Select-Object -Unique)) {
      if ($label -and $label -ne 'No definida' -and ($regText -notmatch [regex]::Escape("label: $label"))) {
        Write-Host "Drift onboarding: '$label' en start-onboarding.ps1 no esta en tooling-registry.yml"
        $fail = $true
      }
    }
  }
  # OPEN_ME_FIRST.html: labels de <option ...>Label</option>.
  $html = Join-Path $RootDir 'OPEN_ME_FIRST.html'
  if (Test-Path $html) {
    foreach ($m in (Select-String -Path $html -Pattern '<option value="([^"]*)">([^<]+)</option>' -AllMatches |
        ForEach-Object { $_.Matches })) {
      $id = $m.Groups[1].Value.Trim()
      $label = $m.Groups[2].Value.Trim()
      if ($id -and ($regText -notmatch [regex]::Escape("id: $id"))) {
        Write-Host "Drift onboarding: id '$id' en OPEN_ME_FIRST.html no esta en tooling-registry.yml"
        $fail = $true
      }
      if ($label -and ($regText -notmatch [regex]::Escape("label: $label"))) {
        Write-Host "Drift onboarding: '$label' en OPEN_ME_FIRST.html no esta en tooling-registry.yml"
        $fail = $true
      }
    }
  }
}

# 3c. Guard de adaptadores: todo archivo declarado en adapters/registry.yml debe existir.
$adapterReg = Join-Path $RootDir 'adapters/registry.yml'
if (Test-Path $adapterReg) {
  foreach ($rel in (Select-String -Path $adapterReg -Pattern '^\s*(rules_file|rules_modern|paste_anywhere):\s*(.+)$' |
      ForEach-Object { $_.Matches[0].Groups[2].Value.Trim().Trim('"').Trim("'") } | Select-Object -Unique)) {
    if ($rel -and $rel -notmatch '^<') {
      if (-not (Test-Path -PathType Leaf (Join-Path $RootDir $rel))) {
        Write-Host "Adaptador declarado sin archivo: $rel en adapters/registry.yml"
        $fail = $true
      }
    }
  }
}

# 4. Validacion opcional del perfil del equipo (--ProfileFile).
if ($ProfileFile) {
  Write-Host "Validando perfil: $ProfileFile"
  if (-not (Test-Path -PathType Leaf $ProfileFile)) {
    Write-Host "No existe el perfil: $ProfileFile"; $fail = $true
  } else {
    $lines = Get-Content $ProfileFile
    $inLayers = $false; $layers = @()
    foreach ($ln in $lines) {
      if ($ln -match '^active_layers:') { $inLayers = $true; continue }
      if ($inLayers -and $ln -match '^[^\s-]') { $inLayers = $false }
      if ($inLayers -and $ln -match '^\s*-\s*([A-Za-z0-9_-]+)') { $layers += $Matches[1] }
    }
    foreach ($L in $layers) {
      if (-not (Test-Path -PathType Container (Join-Path $RootDir "layer-packs/$L"))) {
        Write-Host "Perfil: capa activa '$L' sin layer-pack en layer-packs/"; $fail = $true
      }
      if (-not ($lines | Where-Object { $_ -match ("^\s+{0}:" -f [regex]::Escape($L)) })) {
        Write-Host "Perfil: capa activa '$L' sin runtime.$L declarado"; $fail = $true
      }
    }
  }
}

# Evidencia TDD: al menos una fila RED y una GREEN con resultado observado (ultima celda no
# vacia) y sin placeholders, o una excepcion declarada.
function Test-TddEvidence {
  param([string]$Path)
  if (-not (Test-Path -PathType Leaf $Path)) { return $false }
  $lines = Get-Content $Path
  if ($lines | Where-Object { $_ -match '^Excepci.n TDD:' -and $_ -notmatch '<' }) { return $true }
  $red = $lines | Where-Object { $_ -match '^\|.*\|\s*RED\s*\|.*[^|\s][^|]*\|\s*$' -and $_ -notmatch '<' }
  $green = $lines | Where-Object { $_ -match '^\|.*\|\s*GREEN\s*\|.*[^|\s][^|]*\|\s*$' -and $_ -notmatch '<' }
  return [bool]($red -and $green)
}
$tddHint = "filas RED y GREEN llenas en la tabla de evidencia, o 'Excepcion TDD: <razon>' (rules-neutral/workflow-tdd.md)"

# Historia lista (rules-neutral/workflow-ready.md): el documento de entrada (ftd.md o
# cp0-intake) cita en **Historia:** un expediente que pasa install/verify-story.ps1, o la
# iniciativa declara "Excepcion Ready: <razon>".
function Test-StoryReady {
  param([string]$Dir, [string]$Doc, [string]$Mode = 'required')
  $all = Get-ChildItem -Path $Dir -Filter '*.md' -File | ForEach-Object { Get-Content $_.FullName }
  if ($all | Where-Object { $_ -match '^Excepci.n Ready:' -and $_ -notmatch '<' }) {
    Write-Host "Strict (aviso): iniciativa con Excepcion Ready declarada; confirma la aprobacion del PO."
    return
  }
  $line = Get-Content $Doc | Where-Object { $_ -match '^\*\*Historia( \(opcional\))?:\*\*' } | Select-Object -First 1
  $ref = ''
  if ($line) { $ref = (($line -replace '^\*\*Historia( \(opcional\))?:\*\*', '') -replace '`', '').Trim().Split(' ')[0] }
  if ($Mode -eq 'optional' -and (-not $ref -or $ref -eq 'N/A' -or $ref -match '<')) { return }
  if (-not $ref -or $ref -match '<') {
    Write-Host "Strict: $(Split-Path -Leaf $Doc) no cita su historia (**Historia:** <ruta a work/stories/...md>) ni declara 'Excepcion Ready: <razon>' (rules-neutral/workflow-ready.md)"
    $script:fail = $true; return
  }
  $story = @((Join-Path $Dir $ref), $ref, (Join-Path $Dir "../../../$ref")) | Where-Object { Test-Path -PathType Leaf $_ } | Select-Object -First 1
  if (-not $story) { Write-Host "Strict: no existe la historia citada: $ref"; $script:fail = $true; return }
  $global:LASTEXITCODE = 0
  $out = & (Join-Path $PSScriptRoot 'verify-story.ps1') -StoryFile $story *>&1
  if ($LASTEXITCODE -ne 0) {
    Write-Host "Strict: la historia $ref no esta LISTA para desarrollo:"
    $out | Where-Object { "$_" -like 'FALTA:*' } | ForEach-Object { Write-Host "  $_" }
    $script:fail = $true
  }
}

# FTD: la solicitud debe estar clara antes del codigo (seccion ## Claridad llena, con
# "Hecho cuando" y sin preguntas en estado Abierta).
function Test-Clarity {
  param([string]$Path)
  $lines = Get-Content $Path
  $sec = @(); $in = $false
  foreach ($l in $lines) {
    if ($l -match '^## Claridad') { $in = $true; continue }
    if ($in -and $l -match '^## ') { break }
    if ($in) { $sec += $l }
  }
  if (-not ($lines | Where-Object { $_ -match '^## Claridad' })) {
    Write-Host "Strict: ftd.md sin seccion ## Claridad (solicitud, entendimiento, hecho cuando y preguntas)"; $script:fail = $true; return
  }
  if (-not ($sec | Where-Object { $_ -match '^- \*\*Hecho cuando:\*\* *\S' })) {
    Write-Host "Strict: ftd.md sin 'Hecho cuando' en ## Claridad"; $script:fail = $true
  }
  if ($sec | Where-Object { $_ -match '<[a-zA-Z][a-zA-Z0-9 _./"-]*>' }) {
    Write-Host "Strict: ## Claridad del ftd.md tiene placeholders <...> sin llenar"; $script:fail = $true
  }
  $open = @($sec | Where-Object { $_ -match '^\|\s*[0-9]+\s*\|' } | Where-Object { (($_.Split('|')[4]) -replace '[\s`]', '').ToLowerInvariant() -eq 'abierta' })
  if ($open.Count -gt 0) {
    Write-Host "Strict: ftd.md tiene preguntas de Claridad sin responder:"
    $open | ForEach-Object { Write-Host "  $($_.Split('|')[2])" }
    $script:fail = $true
  }
}

# 5. Validacion de una iniciativa (CP0-CP5 o FTD).
function Test-Feature {
  param([string]$FeatureDir)
  Write-Host "Validando iniciativa: $FeatureDir"
  $ftdPath = Join-Path $FeatureDir 'ftd.md'
  if (-not (Test-Path -PathType Container $FeatureDir)) {
    Write-Host "No existe la carpeta de iniciativa: $FeatureDir"; $script:fail = $true
  } elseif ((Test-Path -PathType Leaf $ftdPath) -and -not ((Get-ChildItem -Path $FeatureDir -File).Name | Where-Object { $_ -match 'cp0-intake' })) {
    # Carril FTD: un solo documento con secciones obligatorias.
    $ftdLines = Get-Content $ftdPath
    foreach ($section in @('Intencion', 'Alcance', 'Checklist', 'Evidencia', 'Siguiente')) {
      if (-not ($ftdLines | Where-Object { $_ -match "^## $section" })) {
        Write-Host "FTD sin seccion obligatoria: ## $section"; $script:fail = $true
      }
    }
    if ($Strict) {
      if (-not (Test-TddEvidence $ftdPath)) { Write-Host "Strict: ftd.md sin evidencia TDD ($tddHint)"; $script:fail = $true }
      Test-Clarity -Path $ftdPath
      Test-StoryReady -Dir $FeatureDir -Doc $ftdPath -Mode 'optional'
      $raw = [System.IO.File]::ReadAllText($ftdPath)
      $m = [regex]::Match($raw, '(?s)^## Intencion.*?(?=^## Escalamiento)', 'Multiline')
      $ph = if ($m.Success) { ([regex]::Matches($m.Value, '<[a-zA-Z][a-zA-Z0-9 _./-]*>')).Count } else { 0 }
      if ($ph -gt 0) { Write-Host "Strict (aviso): ftd.md tiene $ph placeholders <...> sin llenar en Intencion/Alcance." }
    }
  } else {
    $names = (Get-ChildItem -Path $FeatureDir -File).Name
    foreach ($needle in @('cp0-intake', 'cp1-srs', 'cp2-spec', 'cp3-implementation-plan', 'cp4-validation', 'cp5-closure')) {
      if (-not ($names | Where-Object { $_ -match $needle })) {
        Write-Host "Iniciativa sin artefacto requerido (patron): $needle"
        $script:fail = $true
      }
    }
    # --Strict: content-lint AGNOSTICO (sustancia, no solo presencia).
    if ($Strict) {
      $spec = Get-ChildItem -Path $FeatureDir -Filter 'cp2-spec*' -File | Select-Object -First 1
      if ($spec) {
        $c = Get-Content -Raw $spec.FullName
        if ($c -notmatch 'REQ-') { Write-Host "Strict: cp2-spec sin requisitos (REQ-...)"; $script:fail = $true }
        if ($c -notmatch 'Acceptance Criteria|Criterios de aceptacion') { Write-Host "Strict: cp2-spec sin criterios de aceptacion"; $script:fail = $true }
        if ($c -notmatch 'NFR-|Non-Functional|no funcional') { Write-Host "Strict (aviso): cp2-spec sin requisitos no funcionales (NFR-...)." }
        if ($c -notmatch 'Security|Seguridad') { Write-Host "Strict (aviso): cp2-spec sin consideraciones de seguridad." }
        $ph = ([regex]::Matches($c, '<[a-zA-Z][a-zA-Z0-9 _./-]*>')).Count
        if ($ph -ge 8) { Write-Host "Strict (aviso): cp2-spec tiene $ph placeholders <...> sin llenar." }
      }
      $srs = Get-ChildItem -Path $FeatureDir -Filter 'cp1-srs*' -File | Select-Object -First 1
      if ($srs -and ((Get-Content -Raw $srs.FullName) -notmatch 'NEED-|necesidad|problem')) { Write-Host "Strict: cp1-srs sin necesidades/problema"; $script:fail = $true }
      $intake = Get-ChildItem -Path $FeatureDir -Filter 'cp0-intake*' -File | Select-Object -First 1
      if ($intake) { Test-StoryReady -Dir $FeatureDir -Doc $intake.FullName }
      $val = Get-ChildItem -Path $FeatureDir -Filter 'cp4-validation*' -File | Select-Object -First 1
      if ($val -and -not (Test-TddEvidence $val.FullName)) { Write-Host "Strict: cp4-validation sin evidencia TDD ($tddHint)"; $script:fail = $true }
    }
  }
}

if ($FeatureDir) { Test-Feature $FeatureDir }

# 5b. -ChangedSince <ref>: valida solo las carpetas de work/features/ que cambiaron
#     respecto a <ref> (p. ej. la rama base de un PR). Si <ref> no se resuelve, falla con un
#     mensaje claro (revalidar todo re-evaluaria features cerradas).
if ($ChangedSince) {
  $rootFull = (Resolve-Path $RootDir).Path
  $ws = if ((Split-Path -Leaf $rootFull) -eq '.softlab') { Split-Path -Parent $rootFull } else { $rootFull }
  $changed = @()
  & git -C $ws rev-parse --verify -q $ChangedSince *> $null
  if ($LASTEXITCODE -eq 0) {
    $changed = @(& git -C $ws diff --name-only "$ChangedSince...HEAD" -- work/features |
      ForEach-Object { $p = $_ -split '/'; if ($p.Count -ge 4) { $p[0..2] -join '/' } } | Sort-Object -Unique)
  } else {
    Write-Host "No se resuelve la referencia $ChangedSince. En CI usa actions/checkout con fetch-depth: 0; en local, git fetch de la rama base."
    $script:fail = $true
  }
  if ($changed.Count -eq 0 -and -not $fail) { Write-Host "Sin cambios en work/features/ respecto a $ChangedSince." }
  foreach ($d in $changed) {
    $full = Join-Path $ws $d
    if (Test-Path -PathType Container $full) { Test-Feature $full }
  }
}

# 6. Plantillas CP3 (ciclo y ai-specs) llevan Repo Paths.
foreach ($tmpl in @(
    'templates/implementation-plan-template.md',
    'ai-specs/changes/_template/design.md'
  )) {
  $p = Join-Path $RootDir $tmpl
  if ((Test-Path $p) -and -not (Select-String -Path $p -Pattern 'Repo Paths' -Quiet)) {
    Write-Host "Plantilla sin Repo Paths: $tmpl"; $fail = $true
  }
}

# Agnostico: debe existir al menos una guia de stack (no una en particular).
$sg = Join-Path $RootDir 'examples/stack-guides'
if (Test-Path $sg) {
  $guides = Get-ChildItem -Path $sg -Filter '*.md' | Where-Object { $_.Name -ne 'README.md' }
  if ($guides.Count -lt 1) { Write-Host "Falta al menos una guia de stack en examples/stack-guides/"; $fail = $true }
}

# Adapters sincronizados con la fuente neutral (anti-drift).
$buildAdapters = Join-Path $RootDir 'install/build-adapters.ps1'
if (Test-Path -PathType Leaf $buildAdapters) {
  & $buildAdapters -Check
  if ($LASTEXITCODE -ne 0) { Write-Host "Adapters con drift respecto a la fuente neutral."; $fail = $true }
}
$buildHermes = Join-Path $RootDir 'install/build-hermes-profiles.ps1'
if (Test-Path -PathType Leaf $buildHermes) {
  & $buildHermes -Check
  if ($LASTEXITCODE -ne 0) { Write-Host "Perfiles Hermes con drift respecto a la fuente neutral."; $fail = $true }
}

if ($fail) {
  Write-Error "RESULTADO: gobierno INCOMPLETO."
  exit 1
}

Write-Host "OK: metodologia y plantillas de gobierno completas."
exit 0
