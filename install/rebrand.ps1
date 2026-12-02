#!/usr/bin/env pwsh
# Reemplaza la marca neutra del paquete ("Softlab")
# por la de tu organizacion (Windows / PowerShell). La metodologia no cambia.
#
# Uso:
#   ./install/rebrand.ps1 -NewName "<Nuevo Nombre>"

param(
  [Parameter(Mandatory = $true)][string]$NewName
)

$ErrorActionPreference = 'Stop'
$RootDir = Split-Path -Parent $PSScriptRoot

$exts = @('*.md', '*.html', '*.yml', '*.sh', '*.ps1', '*.svg', '*.mdc')
$files = Get-ChildItem -Path $RootDir -Recurse -File -Include $exts |
  Where-Object { $_.FullName -notmatch '\\\.git\\' -and $_.Name -notlike 'rebrand.*' }

$count = 0
foreach ($f in $files) {
  $content = Get-Content -Raw $f.FullName
  if ($content -match 'Softlab') {
    ($content -replace 'Softlab', $NewName) | Out-File -Encoding utf8 $f.FullName
    Write-Host ("rebrand: " + $f.FullName.Substring($RootDir.Length).TrimStart('\','/'))
    $count++
  }
}

Write-Host "OK: marca actualizada en $count archivo(s)."
