#!/usr/bin/env pwsh
# Crea un agente neutral nuevo (especialista u orquestador) desde templates/agent-template.md.
# Equivalente a install/scaffold-agent.sh
# Uso:
#   pwsh -File ./install/scaffold-agent.ps1 -Name <nombre> -Role <specialist|orchestrator> -Description "<una linea>"
# Un orquestador debe terminar en -orchestrator (asi lo detecta build-hermes-profiles.*).

param(
  [Parameter(Mandatory = $true)][string]$Name,
  [Parameter(Mandatory = $true)][ValidateSet('specialist', 'orchestrator')][string]$Role,
  [Parameter(Mandatory = $true)][string]$Description
)

$ErrorActionPreference = 'Stop'
$RootDir = Split-Path -Parent $PSScriptRoot

if ($Name -notmatch '^[a-z0-9]+(-[a-z0-9]+)*$') { Write-Error 'Nombre invalido: usa minusculas, digitos y guiones (kebab-case).'; exit 1 }
if ($Role -eq 'specialist' -and $Name -like '*-orchestrator') { Write-Error 'Un especialista no puede terminar en -orchestrator.'; exit 1 }
if ($Role -eq 'orchestrator' -and $Name -notlike '*-orchestrator') { Write-Error 'Un orquestador debe terminar en -orchestrator.'; exit 1 }
if ($Description -match "[`r`n]") { Write-Error 'La descripcion debe ser una sola linea.'; exit 1 }
$Cap = if ($Role -eq 'orchestrator') { 'reasoning' } else { 'balanced' }

$Dest = Join-Path $RootDir "agents-neutral/$Name.md"
if (Test-Path $Dest) { Write-Error "Ya existe el agente: agents-neutral/$Name.md"; exit 1 }

$Title = (($Name -split '-') | ForEach-Object { $_.Substring(0, 1).ToUpper() + $_.Substring(1) }) -join ' '
$text = [System.IO.File]::ReadAllText((Join-Path $RootDir 'templates/agent-template.md'))
$text = $text.Replace('__NAME__', $Name).Replace('__DESCRIPTION__', $Description).Replace('__CAPABILITY__', $Cap).Replace('__OWNER__', '<owner-role>').Replace('__TITLE__', $Title)
[System.IO.File]::WriteAllText($Dest, $text, (New-Object System.Text.UTF8Encoding($false)))

Write-Host "OK: agente creado en agents-neutral/$Name.md (rol: $Role)"
Write-Host 'Siguiente:'
Write-Host '  1. Completa Use For, Rules y Output; ajusta owner_human y, si aplica, skills: <a, b>.'
Write-Host '  2. Regenera adaptadores: install/build-adapters.ps1 ; install/build-hermes-profiles.ps1'
Write-Host '  3. Agregalo al catalogo de agents-neutral/README.md y, si usas Cursor, a .cursor/agents/.'
