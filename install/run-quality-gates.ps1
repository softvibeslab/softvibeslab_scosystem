#!/usr/bin/env pwsh
# Corre los gates de calidad sobre el CODIGO real, leyendo los comandos del perfil del equipo.
# AGNOSTICO: ejecuta `verification:` y cualquier bloque `<nombre>_verification:`.
# En Windows, `<clave>_windows` reemplaza a `<clave>` cuando esta declarado.
#
# Uso:
#   ./install/run-quality-gates.ps1 [-Profile <ruta>] [-RootDir <ruta>]

param(
  [string]$Profile,
  [string]$RootDir
)

$ErrorActionPreference = 'Continue'
if (-not $RootDir) { $RootDir = Split-Path -Parent $PSScriptRoot }
if (-not $Profile) { $Profile = Join-Path $RootDir 'team-bootstrap/project-profile.local.yml' }

if (-not (Test-Path $Profile)) {
  Write-Host "No existe el perfil: $Profile (corre install/bootstrap-project.ps1)"; exit 1
}

$lines = Get-Content $Profile
function Normalize-Cmd([string]$raw) {
  if (-not $raw) { return '' }
  $v = ($raw -replace '#.*$', '').Trim().Trim('"').Trim("'")
  if ([string]::IsNullOrWhiteSpace($v)) { return '' }
  return $v
}
function Read-Value([string]$block, [string]$key) {
  $inv = $false
  foreach ($ln in $lines) {
    if ($ln -match ("^{0}:\s*$" -f [regex]::Escape($block))) { $inv = $true; continue }
    if ($inv -and $ln -match '^[^\s]') { break }
    if ($inv -and $ln -match ("^\s+{0}:\s*(.*)$" -f [regex]::Escape($key))) {
      return (Normalize-Cmd $Matches[1])
    }
  }
  return ''
}
function Read-PlatformValue([string]$block, [string]$key) {
  $value = Read-Value $block "${key}_windows"
  if ([string]::IsNullOrWhiteSpace($value)) { $value = Read-Value $block $key }
  return $value
}
function Get-GroupLabel([string]$block) {
  if ($block -eq 'verification') { return 'default' }
  return ($block -replace '_verification$', '')
}

$fail = $false
function Run-Gate($label, $cmd) {
  if ([string]::IsNullOrWhiteSpace($cmd)) { Write-Host "[skip] $label (no declarado)"; return }
  Write-Host "[run ] ${label}: $cmd"
  Push-Location $RootDir
  try {
    $global:LASTEXITCODE = 0
    Invoke-Expression $cmd
    if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) { throw "exit $LASTEXITCODE" }
    Write-Host "[ ok ] $label"
  }
  catch { Write-Host "[FAIL] $label"; $script:fail = $true }
  finally { Pop-Location }
}

function Test-RequiredEnvironment([string]$label, [string]$csv) {
  $ready = $true
  foreach ($name in ($csv -split ',')) {
    $name = $name.Trim()
    if (-not $name) { continue }
    if ($name -notmatch '^[A-Za-z_][A-Za-z0-9_]*$') {
      Write-Host "[FAIL] $label/prerequisite: variable invalida '$name'"
      $ready = $false
      continue
    }
    if ([string]::IsNullOrWhiteSpace([Environment]::GetEnvironmentVariable($name))) {
      Write-Host "[FAIL] $label/prerequisite: falta variable de entorno $name"
      $ready = $false
    }
  }
  return $ready
}

function Test-RequiredTools([string]$label, [string]$csv) {
  $ready = $true
  foreach ($tool in ($csv -split ',')) {
    $tool = $tool.Trim()
    if (-not $tool) { continue }
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) {
      Write-Host "[FAIL] $label/prerequisite: herramienta no disponible en PATH: $tool"
      $ready = $false
    }
  }
  return $ready
}

function Expand-EnvironmentPath([string]$value) {
  $expanded = [Environment]::ExpandEnvironmentVariables($value)
  return [regex]::Replace($expanded, '\$\{([A-Za-z_][A-Za-z0-9_]*)\}', {
    param($match)
    $replacement = [Environment]::GetEnvironmentVariable($match.Groups[1].Value)
    if ($null -eq $replacement) { return '' }
    return $replacement
  })
}

function Run-OpenApi([string]$label, [string]$configured) {
  if ([string]::IsNullOrWhiteSpace($configured)) { return }
  $resolved = Expand-EnvironmentPath $configured
  $path = if ([IO.Path]::IsPathRooted($resolved)) { $resolved } else { Join-Path $RootDir $resolved }
  if (-not (Test-Path -PathType Leaf $path)) {
    Write-Host "[FAIL] $label/openapi: no existe el archivo configurado: $resolved"
    $script:fail = $true
    return
  }
  $specs = @(Get-ChildItem -Path (Join-Path $RootDir 'work/features') -Filter 'cp2-spec.md' -Recurse -ErrorAction SilentlyContinue)
  if ($specs.Count -eq 0) {
    Write-Host "[skip] $label/openapi (sin cp2-spec.md en work/features)"
    return
  }
  foreach ($spec in $specs) {
    Write-Host "[run ] $label/openapi: $($spec.FullName) vs $resolved"
    & (Join-Path $PSScriptRoot 'verify-openapi.ps1') -Spec $spec.FullName -OpenApi $path
    if ($LASTEXITCODE -ne 0) { $script:fail = $true }
  }
}

function Run-Group([string]$block) {
  $label = Get-GroupLabel $block
  $buildCmd = Read-PlatformValue $block 'build_cmd'
  $testCmd = Read-PlatformValue $block 'test_cmd'
  $lintCmd = Read-PlatformValue $block 'lint_cmd'
  $scanCmd = Read-PlatformValue $block 'secret_scan_cmd'
  $oas = Read-PlatformValue $block 'openapi'
  $requiredEnv = Read-PlatformValue $block 'required_env'
  $requiredTools = Read-PlatformValue $block 'required_tools'

  if ([string]::IsNullOrWhiteSpace("$buildCmd$testCmd$lintCmd$scanCmd$oas")) {
    Write-Host "AVISO: $block sin comandos ni OpenAPI; se omite el grupo."
    return
  }

  $environmentReady = Test-RequiredEnvironment $label $requiredEnv
  $toolsReady = Test-RequiredTools $label $requiredTools
  $ready = $environmentReady -and $toolsReady
  if (-not $ready) {
    Write-Host "[skip] $label (prerequisitos incompletos)"
    $script:fail = $true
    return
  }

  Run-Gate "$label/build"       $buildCmd
  Run-Gate "$label/test"        $testCmd
  Run-Gate "$label/lint"        $lintCmd
  Run-Gate "$label/secret-scan" $scanCmd
  Run-OpenApi $label $oas
}

$groups = @()
foreach ($ln in $lines) {
  if ($ln -match '^(verification|[A-Za-z0-9_-]+_verification):\s*$') {
    $groups += $Matches[1]
  }
}
if ($groups.Count -eq 0) {
  Write-Host 'AVISO: perfil sin bloques verification o <nombre>_verification.'
} else {
  foreach ($group in $groups) { Run-Group $group }
}

if ($fail) { Write-Error "RESULTADO: gates de calidad FALLARON."; exit 1 }
Write-Host "OK: gates de calidad declarados pasaron; los no declarados se omitieron."
exit 0
