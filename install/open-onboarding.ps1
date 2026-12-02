#!/usr/bin/env pwsh
# Abre el onboarding en el navegador (Windows / PowerShell).
$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
Start-Process (Join-Path $Root 'OPEN_ME_FIRST.html')
