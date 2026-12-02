#!/usr/bin/env pwsh
# Hook Stop de Claude Code para el Softlab.
# Gate al cerrar el turno: neutralidad del paquete + adapters sincronizados.
# Si algo falla, exit 2 devuelve el detalle a Claude para que lo repare antes de terminar.

$ErrorActionPreference = 'SilentlyContinue'
try { $payload = [Console]::In.ReadToEnd() | ConvertFrom-Json } catch { $payload = $null }

# Evitar bucles: si este Stop ya viene de un hook previo, dejar terminar.
if ($payload -and $payload.stop_hook_active) { exit 0 }

$root = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $PSScriptRoot))   # install/hooks/claude -> raiz
$failures = @()

$checks = @(
  @{ name = 'verify-neutral-package'; file = Join-Path $root 'install/verify-neutral-package.ps1'; args = @{} },
  @{ name = 'build-adapters -Check';  file = Join-Path $root 'install/build-adapters.ps1';         args = @{ Check = $true } },
  @{ name = 'build-hermes-profiles -Check'; file = Join-Path $root 'install/build-hermes-profiles.ps1'; args = @{ Check = $true } }
)

foreach ($c in $checks) {
  if (-not (Test-Path $c.file)) { continue }
  $cArgs = $c.args
  $global:LASTEXITCODE = 0
  $out = & $c.file @cArgs *>&1
  if ($LASTEXITCODE -ne 0) {
    $tail = ($out | Select-Object -Last 8) -join ' | '
    $failures += "$($c.name) FALLO: $tail"
  }
}

if ($failures.Count -gt 0) {
  [Console]::Error.WriteLine("GATE DEL SOFTLAB NO PASA antes de terminar el turno:")
  foreach ($f in $failures) { [Console]::Error.WriteLine("  - $f") }
  [Console]::Error.WriteLine("Repara (regenera adapters, quita archivos no permitidos o documenta la excepcion en install/neutral-allowlist.txt) y vuelve a cerrar.")
  exit 2
}
exit 0
