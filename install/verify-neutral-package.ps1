#!/usr/bin/env pwsh
# Verificador de paquete neutral (Windows / PowerShell). Equivalente a
# install/verify-neutral-package.sh. Sin dependencias externas.
#
# Uso:
#   ./install/verify-neutral-package.ps1 [-RootDir <path>] [-BlocklistFile <path>] [-AllowlistFile <path>]
#
# La lista de terminos prohibidos NO se incluye en el paquete: se lee desde un
# archivo externo opcional (por defecto install/neutral-blocklist.txt).
# Excepciones documentadas (rutas exentas del bloqueo por extension):
# install/neutral-allowlist.txt, una ruta relativa por linea, `#` comenta.

param(
  [string]$RootDir,
  [string]$BlocklistFile,
  [string]$AllowlistFile
)

$ErrorActionPreference = 'Stop'

if (-not $RootDir)       { $RootDir = Split-Path -Parent $PSScriptRoot }
if (-not $BlocklistFile) { $BlocklistFile = Join-Path $RootDir 'install/neutral-blocklist.txt' }
if (-not $AllowlistFile) { $AllowlistFile = Join-Path $RootDir 'install/neutral-allowlist.txt' }

if (-not (Test-Path -PathType Container $RootDir)) {
  Write-Error "No existe el directorio: $RootDir"; exit 1
}

Write-Host "Verificando paquete neutral: $RootDir"

$fail = $false
$blockedExt = @('.pdf', '.docx', '.pptx', '.zip', '.sql')
$files = Get-ChildItem -Path $RootDir -Recurse -File

$allowed = @()
if (Test-Path -PathType Leaf $AllowlistFile) {
  Write-Host "Aplicando excepciones documentadas: $AllowlistFile"
  $allowed = Get-Content $AllowlistFile |
    Where-Object { $_ -and ($_ -notmatch '^\s*#') } |
    ForEach-Object { $_.Trim().Replace('/', '\') }
}

# 1. Extensiones bloqueadas o bases de datos crudas.
foreach ($f in $files) {
  $rel = $f.FullName.Substring($RootDir.Length).TrimStart('\', '/')
  if ($blockedExt -contains $f.Extension.ToLower() -or $f.Name -like 'db.db*') {
    if ($allowed -contains $rel.Replace('/', '\')) {
      Write-Host "Excepcion documentada (allowlist): $rel"
      continue
    }
    Write-Host "Archivo no permitido: $rel"
    $fail = $true
  }
}

# 2. Terminos no neutrales, solo si hay lista negra externa.
if (Test-Path -PathType Leaf $BlocklistFile) {
  Write-Host "Aplicando lista negra externa: $BlocklistFile"
  $terms = Get-Content $BlocklistFile | Where-Object { $_ -and ($_ -notmatch '^\s*#') }
  $blockListFull = (Resolve-Path $BlocklistFile).Path
  foreach ($f in $files) {
    if ($f.Extension.ToLower() -in $blockedExt) { continue }
    $rel = $f.FullName.Substring($RootDir.Length).TrimStart('\', '/')
    # No escanear la propia lista negra ni los internos de git.
    if ($f.FullName -eq $blockListFull) { continue }
    if ($rel -like '.git\*' -or $rel -like '.git/*') { continue }
    try { $content = Get-Content -Raw -ErrorAction Stop $f.FullName } catch { continue }
    if ($null -eq $content) { continue }
    foreach ($term in $terms) {
      if ($content -like "*$term*") {
        Write-Host "Referencia no neutral detectada: $rel (termino: $term)"
        $fail = $true
      }
    }
  }
} else {
  Write-Host "Aviso: no hay lista negra ($BlocklistFile). Se omite el escaneo de terminos."
}

# 3. Estructura minima requerida.
$required = @(
  'START_HERE.md',
  'INSTALL_ECOSYSTEM.md',
  'core/principles.md',
  'core/feature-lifecycle.md',
  'core/trust5-checklist.md',
  'agents-neutral/README.md',
  'layer-packs/backend/LAYER_PROFILE.yml',
  'layer-packs/frontend/LAYER_PROFILE.yml',
  'layer-packs/android/LAYER_PROFILE.yml',
  'layer-packs/maui/LAYER_PROFILE.yml',
  'database-context/database-context-policy.md',
  'docs/project-isolation.md'
)
foreach ($rel in $required) {
  if (-not (Test-Path -PathType Leaf (Join-Path $RootDir $rel))) {
    Write-Host "Falta archivo requerido: $rel"
    $fail = $true
  }
}

if ($fail) {
  Write-Error "RESULTADO: el paquete NO paso la verificacion."
  exit 1
}

Write-Host "OK: estructura minima completa y sin binarios ni terminos bloqueados."
exit 0
