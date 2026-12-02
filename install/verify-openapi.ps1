#!/usr/bin/env pwsh
# Valida que los endpoints de una SPEC (CP2) existan en un contrato OpenAPI (Windows / PowerShell).
# Lint best-effort.
#
# Uso:
#   ./install/verify-openapi.ps1 -Spec <cp2-spec.md> -OpenApi <openapi.(yaml|yml|json)>

param(
  [Parameter(Mandatory = $true)][string]$Spec,
  [Parameter(Mandatory = $true)][string]$OpenApi
)

$ErrorActionPreference = 'Stop'
if (-not (Test-Path $Spec))    { Write-Error "No existe spec: $Spec"; exit 1 }
if (-not (Test-Path $OpenApi)) { Write-Error "No existe openapi: $OpenApi"; exit 1 }

$oasPaths = Select-String -Path $OpenApi -Pattern '(?:^|[\s"])(/[A-Za-z0-9/_{}.-]+):' -AllMatches |
  ForEach-Object { $_.Matches } | ForEach-Object { $_.Groups[1].Value } | Select-Object -Unique

$specEps = Select-String -Path $Spec -Pattern '(?:GET|POST|PUT|PATCH|DELETE)\s+`?(/[A-Za-z0-9/_{}.-]+)' -AllMatches |
  ForEach-Object { $_.Matches } | ForEach-Object { $_.Groups[1].Value } | Select-Object -Unique

if (-not $specEps) { Write-Host "Aviso: el spec no declara endpoints con metodo HTTP; nada que validar."; exit 0 }

Write-Host "Endpoints en spec: $($specEps.Count) | Paths en OpenAPI: $($oasPaths.Count)"
$missing = $false
foreach ($ep in $specEps) {
  if ($oasPaths -contains $ep) { Write-Host "OK   $ep" }
  else { Write-Host "FALTA en OpenAPI: $ep"; $missing = $true }
}
if ($missing) { Write-Error "RESULTADO: el OpenAPI no cubre todos los endpoints del spec."; exit 1 }
Write-Host "OK: el OpenAPI cubre los endpoints declarados en el spec."
