#!/usr/bin/env pwsh
# Scaffold de una feature del Softlab (Windows / PowerShell).
# Crea work/features/<fecha>-<slug>/ con las 6 plantillas CP0-CP5 listas para llenar,
# o, con -Ftd, un unico documento ftd.md (carril Fast-Track, rules-neutral/workflow-lanes.md).
#
# Uso:
#   ./install/scaffold-feature.ps1 -Slug <slug> [-Date yyyy-mm-dd] [-Ftd | -Story]
# -Story crea el expediente de historia work/stories/<fecha>-<slug>.md
# (rules-neutral/workflow-ready.md; se llena con /enrich y se valida con verify-story).

param(
  [Parameter(Mandatory = $true)][string]$Slug,
  [string]$Date,
  [switch]$Ftd,
  [switch]$Story
)

$ErrorActionPreference = 'Stop'
$PackageDir = Split-Path -Parent $PSScriptRoot
$installed = (Split-Path -Leaf $PackageDir) -eq '.softlab'
$WorkspaceRoot = if ($installed) { Split-Path -Parent $PackageDir } else { $PackageDir }
$docPrefix = if ($installed) { '../../../.softlab' } else { '../../..' }
$profileDisplay = if ($installed) { '.softlab/team-bootstrap/project-profile.local.yml' } else { 'team-bootstrap/project-profile.local.yml' }
$verifyScript = if ($installed) { '.softlab/install/verify-governance.ps1' } else { './install/verify-governance.ps1' }
$verifyRoot = if ($installed) { '.softlab' } else { '.' }
if (-not $Date) { $Date = (Get-Date -Format 'yyyy-MM-dd') }

function Get-ActiveLayers {
  param([string]$Base)
  $paths = @(
    (Join-Path $Base 'team-bootstrap/project-profile.local.yml'),
    (Join-Path $Base 'team-bootstrap/project-profile.local.example.yml')
  )
  foreach ($p in $paths) {
    if (-not (Test-Path $p)) { continue }
    $inLayers = $false; $layers = @()
    foreach ($ln in Get-Content $p) {
      if ($ln -match '^active_layers:') { $inLayers = $true; continue }
      if ($inLayers -and $ln -match '^[^\s-]') { $inLayers = $false }
      if ($inLayers -and $ln -match '^\s*-\s*([A-Za-z0-9_-]+)') { $layers += $Matches[1] }
    }
    if ($layers.Count -gt 0) { return $layers }
  }
  return @()
}

function Get-ExampleSlug {
  param([string[]]$Layers)
  if ($Layers.Count -eq 0) { return 'feature-notification-preferences' }
  $set = [System.Collections.Generic.HashSet[string]]::new([string[]]$Layers, [StringComparer]::OrdinalIgnoreCase)
  if ($set.Contains('data')) { return 'feature-daily-sales-dataset' }
  if ($set.Contains('infra')) { return 'feature-staging-environment' }
  if ($set.Contains('ios') -and -not $set.Contains('backend')) { return 'feature-offline-field-tasks' }
  if ($set.Contains('backend') -and $set.Contains('frontend') -and $set.Contains('maui')) { return 'feature-shift-handover' }
  if ($set.Contains('backend') -and $set.Contains('maui')) { return 'feature-work-order-sync' }
  if ($set.Contains('backend') -and $set.Contains('frontend')) { return 'feature-notification-preferences' }
  return 'feature-notification-preferences'
}

if ($Story) {
  $relStory = "work/stories/$Date-$Slug.md"
  $storyPath = Join-Path $WorkspaceRoot $relStory
  if (Test-Path $storyPath) { Write-Error "Ya existe: $storyPath"; exit 1 }
  New-Item -ItemType Directory -Force -Path (Split-Path -Parent $storyPath) | Out-Null
  $tpl = [System.IO.File]::ReadAllText((Join-Path $PackageDir 'templates/story-enrichment-template.md'))
  $tpl = $tpl.Replace('<titulo corto de la historia o requerimiento>', $Slug)
  $idx = $tpl.IndexOf('<yyyy-mm-dd>')
  if ($idx -ge 0) { $tpl = $tpl.Substring(0, $idx) + $Date + $tpl.Substring($idx + '<yyyy-mm-dd>'.Length) }
  [System.IO.File]::WriteAllText($storyPath, $tpl, (New-Object System.Text.UTF8Encoding($false)))
  $storyVerify = $verifyScript.Replace('verify-governance.ps1', 'verify-story.ps1')
  Write-Host "OK: expediente de historia creado en $relStory (Readiness: BORRADOR)"
  Write-Host "Llenalo con /enrich (todas las secciones). No inicies desarrollo hasta que este LISTA."
  Write-Host "Validar: pwsh -File $storyVerify -StoryFile `"$relStory`""
  exit 0
}

$relDest = "work/features/$Date-$Slug"
$dest = Join-Path $WorkspaceRoot $relDest
if (Test-Path $dest) {
  Write-Error "Ya existe: $dest"; exit 1
}
New-Item -ItemType Directory -Force -Path $dest | Out-Null

if ($Ftd) {
  $tpl = [System.IO.File]::ReadAllText((Join-Path $PackageDir 'templates/ftd-template.md'))
  $tpl = $tpl.Replace('<titulo-corto>', $Slug)
  $idx = $tpl.IndexOf('<yyyy-mm-dd>')
  if ($idx -ge 0) { $tpl = $tpl.Substring(0, $idx) + $Date + $tpl.Substring($idx + '<yyyy-mm-dd>'.Length) }
  [System.IO.File]::WriteAllText((Join-Path $dest 'ftd.md'), $tpl, (New-Object System.Text.UTF8Encoding($false)))
  Write-Host "OK: FTD creado en $relDest/ftd.md"
  Write-Host "Llena Intencion, Alcance y Checklist ANTES del primer cambio de codigo."
  Write-Host "Validar: pwsh -File $verifyScript -RootDir $verifyRoot -FeatureDir `"$relDest`" -Strict"
  exit 0
}

$map = @{
  'intake-template.md'              = 'cp0-intake.md'
  'srs-template.md'                 = 'cp1-srs.md'
  'spec-template.md'                = 'cp2-spec.md'
  'implementation-plan-template.md' = 'cp3-implementation-plan.md'
  'validation-report-template.md'   = 'cp4-validation.md'
  'closure-template.md'             = 'cp5-closure.md'
  'decision-log-template.md'        = 'decision-log.md'
  'risk-register-template.md'       = 'risk-register.md'
}
foreach ($k in $map.Keys) {
  Copy-Item (Join-Path $PackageDir "templates/$k") (Join-Path $dest $map[$k])
}

$layers = Get-ActiveLayers -Base $PackageDir
$example = Get-ExampleSlug -Layers $layers
$layerNote = if ($layers.Count -gt 0) { "Capas activas: $($layers -join ', ')." } else { "Configura active_layers en $profileDisplay." }

@"
# Feature: $Slug

Iniciada: $Date

$layerNote

## Recorrido CP0 -> CP5

- SDD: $docPrefix/docs/spec-driven-development.md
- Guia: $docPrefix/docs/how-to-run-cp0-cp5.md
- CP0-CP5 vs ai-specs: $docPrefix/docs/cp0-cp5-vs-ai-specs.md
- Ejemplo alineado a tu perfil: $docPrefix/examples/$example/
- Stack guides (CP3 Repo Paths): $docPrefix/examples/stack-guides/

## Validacion

``````powershell
pwsh -File $verifyScript -RootDir $verifyRoot -FeatureDir "$relDest" -Strict
``````

En CP3 completa la seccion **Repo Paths** (ver plantilla y ejemplo $example).
"@ | Out-File -Encoding utf8 (Join-Path $dest 'README.md')

Write-Host "OK: feature creada en work/features/$Date-$Slug"
Write-Host "Ejemplo sugerido: examples/$example/"
Write-Host "Artefactos: cp0-intake .. cp5-closure, decision-log, risk-register, README."
if ($installed) {
  Write-Host "Nota: en un repo de producto, versiona work/features para conservar trazabilidad y habilitar el gate SPEC."
} else {
  Write-Host "Nota: work/ se ignora solo en el paquete neutral."
}
