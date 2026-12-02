#!/usr/bin/env pwsh
# Copia los prompts neutrales a un directorio destino (Windows / PowerShell).
# Equivalente a install/copy-neutral-prompts.sh.
#
# Uso:
#   ./install/copy-neutral-prompts.ps1 [-TargetDir <path>]

param(
  [string]$TargetDir
)

$ErrorActionPreference = 'Stop'

$PackageDir = Split-Path -Parent $PSScriptRoot
if (-not $TargetDir) {
  $TargetDir = Join-Path $HOME 'softlab-neutral-prompts'
}

New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null
Copy-Item -Path (Join-Path $PackageDir 'prompts/*.md') -Destination $TargetDir -Force

Write-Host "Prompts copiados en: $TargetDir"
Write-Host "Siguiente paso: abre START_HERE.md y ejecuta el kickoff con el agente orquestador."
