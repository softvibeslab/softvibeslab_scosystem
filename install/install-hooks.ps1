#!/usr/bin/env pwsh
# Instala los git hooks del Softlab en el repo actual (Windows / PowerShell).
# Uso: pwsh -File ./install/install-hooks.ps1

$ErrorActionPreference = 'Stop'
$RootDir = Split-Path -Parent $PSScriptRoot

# En un repo de producto el paquete vive en <repo>/.softlab/: el .git esta un nivel arriba.
if ((Split-Path -Leaf $RootDir) -eq '.softlab') { $RootDir = Split-Path -Parent $RootDir }

if (-not (Test-Path -PathType Container (Join-Path $RootDir '.git'))) {
  Write-Error "No es un repo git ($RootDir). Ejecuta 'git init' primero."
  exit 1
}

$hooksDir = Join-Path $RootDir '.git/hooks'
New-Item -ItemType Directory -Force -Path $hooksDir | Out-Null
Copy-Item -Force (Join-Path $PSScriptRoot 'hooks/pre-commit') (Join-Path $hooksDir 'pre-commit')

Write-Host "OK: hook pre-commit instalado en .git/hooks/pre-commit"
Write-Host "Nota: en Windows el hook corre via Git Bash (incluido con Git para Windows)."
