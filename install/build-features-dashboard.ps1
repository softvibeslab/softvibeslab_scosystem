#!/usr/bin/env pwsh
# Genera un dashboard estatico con el estado CP0-CP5 de cada feature en work/features/.
#
# Uso:
#   ./install/build-features-dashboard.ps1 [-RootDir <path>] [-Out <archivo.html>]

param(
  [string]$RootDir,
  [string]$Out
)

$ErrorActionPreference = 'Stop'
$packageDir = Split-Path -Parent $PSScriptRoot
$defaultRoot = if ((Split-Path -Leaf $packageDir) -eq '.softlab') {
  Split-Path -Parent $packageDir
} else {
  $packageDir
}
if (-not $RootDir) { $RootDir = $defaultRoot }
if (-not $Out) { $Out = Join-Path $RootDir 'work/features-status.html' }

$featDir = Join-Path $RootDir 'work/features'
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Out) | Out-Null

$cps = @('cp0-intake','cp1-srs','cp2-spec','cp3-implementation-plan','cp4-validation','cp5-closure')
$rows = ''; $count = 0
if (Test-Path $featDir) {
  foreach ($d in Get-ChildItem -Directory $featDir) {
    $count++
    $names = (Get-ChildItem -File $d.FullName).Name
    if (($names -contains 'ftd.md') -and -not ($names | Where-Object { $_ -match 'cp0-intake' })) {
      # Carril FTD: un solo documento; se muestra su estado en lugar de CP0-CP5.
      $st = (Select-String -Path (Join-Path $d.FullName 'ftd.md') -Pattern '^\*\*Status:\*\*\s*(.*)$' | Select-Object -First 1)
      $stText = if ($st) { $st.Matches[0].Groups[1].Value.Trim() } else { 'sin estado' }
      $rows += "<tr><td class=`"name`">$($d.Name)</td><td colspan=`"6`">FTD &middot; $stText</td><td><b>FTD</b></td></tr>"
      continue
    }
    $cells = ''; $doneN = 0
    foreach ($cp in $cps) {
      if ($names | Where-Object { $_ -match $cp }) { $cells += '<td class="ok">OK</td>'; $doneN++ }
      else { $cells += '<td class="no">-</td>' }
    }
    $pct = [int]($doneN * 100 / 6)
    $rows += "<tr><td class=`"name`">$($d.Name)</td>$cells<td><b>$pct%</b></td></tr>"
  }
}
if ($count -eq 0) { $rows = '<tr><td colspan="8">Sin features en work/features/. Crea una con install/scaffold-feature.ps1.</td></tr>' }

$html = @"
<!doctype html>
<html lang="es"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Estado de Features | Softlab</title>
<style>
 body{font-family:Inter,system-ui,Arial,sans-serif;margin:0;background:#f3f8fc;color:#071b4d;padding:28px}
 h1{font-size:28px;margin:0 0 4px} p.sub{color:#52657e;margin:0 0 20px}
 table{border-collapse:collapse;width:100%;background:#fff;border:1px solid #d9e4f1;border-radius:8px;overflow:hidden}
 th,td{padding:10px 12px;text-align:center;border-bottom:1px solid #eef3f9;font-size:14px}
 th{background:#062f62;color:#fff;font-weight:700} td.name{text-align:left;font-weight:700}
 td.ok{color:#1c7a36;font-weight:800} td.no{color:#b0bcca}
 .foot{margin-top:14px;color:#52657e;font-size:13px}
</style></head><body>
<h1>Estado de Features</h1>
<p class="sub">Progreso CP0-CP5 por iniciativa en work/features/ (generado estaticamente).</p>
<table>
<thead><tr><th>Feature</th><th>CP0</th><th>CP1</th><th>CP2</th><th>CP3</th><th>CP4</th><th>CP5</th><th>Avance</th></tr></thead>
<tbody>$rows</tbody>
</table>
<p class="foot">Regenera con install/build-features-dashboard.ps1 tras avanzar una feature. Gate de merge: CP2 (spec) presente.</p>
</body></html>
"@
$html | Out-File -Encoding utf8 $Out
Write-Host "OK: dashboard generado en $Out ($count feature(s))."
