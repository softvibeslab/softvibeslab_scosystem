#!/usr/bin/env pwsh
$ErrorActionPreference = 'Stop'

$rootDir = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$runner = Join-Path $rootDir 'install/run-quality-gates.ps1'

& $runner -Profile (Join-Path $PSScriptRoot 'pass.yml') -RootDir $rootDir
if ($LASTEXITCODE -ne 0) { throw 'El fixture positivo fallo.' }

$env:SOFTLAB_TEST_REQUIRED_PATH = ''
& $runner -Profile (Join-Path $PSScriptRoot 'missing-env.yml') -RootDir $rootDir
if ($LASTEXITCODE -eq 0) { throw 'El fixture sin variable requerida debio fallar.' }

& $runner -Profile (Join-Path $PSScriptRoot 'missing-openapi.yml') -RootDir $rootDir
if ($LASTEXITCODE -eq 0) { throw 'El fixture con OpenAPI ausente debio fallar.' }

Write-Host 'OK: regresiones PowerShell de quality gates.'
exit 0
