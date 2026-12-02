#!/usr/bin/env pwsh
# Crea un layer pack nuevo desde layer-packs/_template/ (Windows / PowerShell).
# Uso:
#   ./install/scaffold-layer.ps1 -Name <nombre> -Runtime <runtime>

param(
  [Parameter(Mandatory = $true)][string]$Name,
  [Parameter(Mandatory = $true)][string]$Runtime
)

$ErrorActionPreference = 'Stop'
$RootDir = Split-Path -Parent $PSScriptRoot

$src  = Join-Path $RootDir 'layer-packs/_template'
$dest = Join-Path $RootDir "layer-packs/$Name"
if (Test-Path $dest) {
  Write-Error "Ya existe la capa: $dest"; exit 1
}

Copy-Item -Recurse $src $dest
Get-ChildItem -File $dest | ForEach-Object {
  (Get-Content -Raw $_.FullName) -replace '__LAYER__', $Name -replace '__RUNTIME__', $Runtime |
    Out-File -Encoding utf8 $_.FullName
}

Write-Host "OK: capa creada en layer-packs/$Name (runtime: $Runtime)"
Write-Host "Siguiente: ajusta primary_agents, required_contracts, required_gates y database_context."
Write-Host "Declarala en team-bootstrap/project-profile.yml (active_layers) y en layer-packs/README.md."
