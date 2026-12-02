#!/usr/bin/env pwsh
# Crea un change ai-specs desde ai-specs/changes/_template/ (Windows / PowerShell).
# Uso:
#   ./install/scaffold-ai-spec.ps1 -Name <change-name>

param(
  [Parameter(Mandatory = $true)][string]$Name
)

$ErrorActionPreference = 'Stop'
$PackageDir = Split-Path -Parent $PSScriptRoot
$installed = (Split-Path -Leaf $PackageDir) -eq '.softlab'
$WorkspaceRoot = if ($installed) { Split-Path -Parent $PackageDir } else { $PackageDir }

$src  = Join-Path $PackageDir 'ai-specs/changes/_template'
$dest = Join-Path $WorkspaceRoot "ai-specs/changes/$Name"
if (Test-Path $dest) {
  Write-Error "Ya existe el change: $dest"; exit 1
}

New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dest) | Out-Null
Copy-Item -Recurse $src $dest
Write-Host "OK: change ai-specs creado en ai-specs/changes/$Name"
Write-Host "Artefactos: proposal.md, specs/spec.md, design.md, tasks.md, verification-summary.md"
if ($installed) {
  Write-Host "Mapa de etapas a CP0-CP5: .softlab/ai-specs/mapping-cp0-cp5.md"
  Write-Host "Nota: el change vive en la raiz del producto; versionalo con su codigo y evidencia."
} else {
  Write-Host "Mapa de etapas a CP0-CP5: ai-specs/mapping-cp0-cp5.md"
  Write-Host "Nota: en el paquete fuente, usa este modo solo para mantenimiento del propio marco."
}
exit 0
