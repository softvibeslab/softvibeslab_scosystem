#!/usr/bin/env pwsh
# Wizard: genera team-bootstrap/project-profile.local.yml (Windows / PowerShell).
# Modo flags (deterministico) o interactivo (pregunta lo que falte).
#
# Uso:
#   ./install/bootstrap-project.ps1 -Name "Mi Proyecto" -Layers backend,frontend,maui `
#     -Runtime @{backend='dotnet-core,python'; frontend='nextjs'; maui='dotnet-maui'} -Ci github-actions

param(
  [string]$Name,
  [string[]]$Layers,
  [hashtable]$Runtime = @{},
  [string]$Ci = 'github-actions',
  [string]$Out
)

$ErrorActionPreference = 'Stop'
$RootDir = Split-Path -Parent $PSScriptRoot
if (-not $Out) { $Out = Join-Path $RootDir 'team-bootstrap/project-profile.local.yml' }

if (-not $Name)   { $Name = Read-Host 'Nombre del proyecto' }
if (-not $Layers -or $Layers.Count -eq 0) {
  $l = Read-Host 'Capas activas (coma) [backend,frontend]'
  if (-not $l) { $l = 'backend,frontend' }
  $Layers = $l.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ }
}
# -Layers 'backend,frontend' (un solo string) o -Layers backend,frontend mal parseado en algun shells.
if ($Layers.Count -eq 1 -and $Layers[0] -match ',') {
  $Layers = $Layers[0].Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ }
}
if (-not $Name) { $Name = 'my-project' }

function Default-Runtime($l) {
  # Runtime generico del layer pack (agnostico). El stack real se pasa con -Runtime.
  switch ($l) {
    'backend' { 'api-services' } 'frontend' { 'web-ui' } 'data' { 'pipelines-warehouse' }
    'infra' { 'iac-platform' } 'android' { 'kotlin-compose' } 'ios' { 'swift-swiftui' }
    'maui' { 'dotnet-maui' } default { '<runtime>' }
  }
}
function Yaml-Runtime($v) {
  if ($v -match ',') { '[' + (($v.Split(',').Trim()) -join ', ') + ']' } else { $v }
}

$lines = @()
$lines += '# Generado por install/bootstrap-project.ps1. NO se versiona (datos reales).'
$lines += 'project:'
$lines += "  name: $Name"
$lines += '  owner_accountable: <role>'
$lines += ''
$lines += 'active_layers:'
foreach ($l in $Layers) { $lines += "  - $l" }
$lines += ''
$lines += 'runtime:'
foreach ($l in $Layers) {
  $val = if ($Runtime.ContainsKey($l)) { $Runtime[$l] } else { Default-Runtime $l }
  $lines += "  ${l}: $(Yaml-Runtime $val)"
}
$lines += ''
$lines += 'conventions:'
$lines += '  functional_docs_language: es'
$lines += '  code_language: en'
$lines += '  feature_workdir: work/features'
$buildCmd = ''; $testCmd = ''
# Equivalente de `[ -t 0 ]` en bootstrap-project.sh. UserInteractive sigue en $true bajo
# `pwsh -NonInteractive` (agentes de CI), donde Read-Host lanza excepcion.
$noninteractiveArg = [Environment]::GetCommandLineArgs() | Where-Object { $_ -match '^-noni' }
$interactive = [Environment]::UserInteractive -and -not [Console]::IsInputRedirected -and -not $noninteractiveArg
if ($interactive) {
  $b = Read-Host 'build_cmd (Enter = omitir; ej. npm run build, dotnet build)'
  if ($b) { $buildCmd = $b }
  $t = Read-Host 'test_cmd (Enter = omitir; ej. npm test, dotnet test)'
  if ($t) { $testCmd = $t }
}
$lines += ''
$lines += '# Comandos de TU repo (cualquier stack). Vacio = omitido en run-quality-gates.'
$lines += '# Opcional: usa <clave>_unix / <clave>_windows si la sintaxis cambia por plataforma.'
$lines += 'verification:'
$lines += '  required_env: ""'
$lines += '  required_tools: ""'
$lines += "  build_cmd: `"$buildCmd`""
$lines += '  build_cmd_unix: ""'
$lines += '  build_cmd_windows: ""'
$lines += "  test_cmd: `"$testCmd`""
$lines += '  test_cmd_unix: ""'
$lines += '  test_cmd_windows: ""'
$lines += '  lint_cmd: ""'
$lines += '  secret_scan_cmd: ""'
$lines += '  openapi: ""'
$lines += ''
$lines += 'integrations:'
$lines += "  ci: $Ci"

New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Out) | Out-Null
$lines -join "`n" | Out-File -Encoding utf8 $Out

Write-Host "OK: perfil generado en $Out"
Write-Host "Valida con: ./install/verify-governance.ps1 -RootDir `"$RootDir`" -ProfileFile `"$Out`""
