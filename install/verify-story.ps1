# Gate "Listo para desarrollo" de una historia enriquecida (templates/story-enrichment-template.md).
# Equivalente Windows/PowerShell de install/verify-story.sh (mismas reglas y mensajes).
# Uso: powershell -ExecutionPolicy Bypass -File install/verify-story.ps1 -StoryFile <historia.md>
# Salida: 0 = LISTA; 1 = NO LISTA (cada hueco en una linea FALTA:); 2 = uso invalido.

param([string]$StoryFile)

if (-not $StoryFile -or -not (Test-Path -PathType Leaf $StoryFile)) {
  [Console]::Error.WriteLine('Uso: verify-story.ps1 -StoryFile <historia.md>')
  exit 2
}

$script:faltas = New-Object System.Collections.Generic.List[string]
function Add-Falta([string]$m) { $script:faltas.Add($m); Write-Output "FALTA: $m" }
function Get-Field([string]$line) { (($line -replace '^\*\*[^*]*\*\*', '') -replace '`', '').Trim() }
function Test-Yes([string]$s) { $v = $s.Trim().ToLowerInvariant(); return ($v -eq 'si' -or $v -eq ([string][char]0x73 + [char]0xED)) }
function Get-Refs([string]$s, [string]$prefix) { @([regex]::Matches($s, "$prefix-[0-9]+") | ForEach-Object { $_.Value }) }

$lines = [System.IO.File]::ReadAllText((Resolve-Path $StoryFile).Path) -replace "`r", '' -split "`n"

$readiness = ''; $design = ''; $decision = ''; $approver = ''; $approvedOn = ''; $evidence = ''
$ph = 0; $phs = ''
$sec = ''; $inFence = $false
$ac = [ordered]@{}; $escState = [ordered]@{}; $escAc = @{}; $escDs = @{}; $dsValid = @{}

foreach ($line in $lines) {
  if ($line -match '^```') { $inFence = -not $inFence; continue }
  if ($inFence) { continue }
  if ($line -match '^## ') {
    $h = $line.ToLowerInvariant(); $sec = ''
    if ($h -match 'criterios de aceptacion') { $sec = 'ac' }
    elseif ($h -match 'escenarios de prueba') { $sec = 'esc' }
    elseif ($h -match 'datos de prueba') { $sec = 'ds' }
    elseif ($h -match 'puntos abiertos') { $sec = 'q' }
    continue
  }
  if ($line -match '^### ') { if ($sec -eq 'ds') { $sec = 'ds-detail' }; continue }

  if ($line -match '^\*\*Readiness:\*\*') { $readiness = (Get-Field $line).ToLowerInvariant() }
  if ($line -match '^\*\*Estado del diseno:\*\*') { $design = (Get-Field $line).ToLowerInvariant() }
  if ($line -match '^\*\*Decision del PO:\*\*') { $decision = (Get-Field $line).ToLowerInvariant() }
  if ($line -match '^\*\*Aprobado por') { $approver = Get-Field $line }
  if ($line -match '^\*\*Fecha de aprobacion:\*\*') { $approvedOn = Get-Field $line }
  if ($line -match '^\*\*Evidencia de aprobacion') { $evidence = Get-Field $line }

  foreach ($m in [regex]::Matches($line, '<[A-Za-z][A-Za-z0-9 _./|-]*>')) {
    $ph++
    if ($ph -le 5) { $phs += " $($m.Value)" }
  }

  if ($line -notmatch '^\|\s*(Q|AC|ESC|DS)-[0-9]+\s*\|') { continue }
  $c = $line.Split('|')
  $id = $c[1].Trim()
  if ($sec -eq 'ac' -and $id -like 'AC-*') {
    $ac[$id] = $c[5].Trim().ToLowerInvariant()
  } elseif ($sec -eq 'esc' -and $id -like 'ESC-*') {
    $escState[$id] = $c[10].Trim().ToLowerInvariant(); $escAc[$id] = $c[2]; $escDs[$id] = $c[7]
  } elseif ($sec -eq 'ds' -and $id -like 'DS-*') {
    $dsValid[$id] = $c[6]
  } elseif ($sec -eq 'q' -and $id -like 'Q-*') {
    if ((Test-Yes $c[7]) -and $c[$c.Length - 2].Trim().ToLowerInvariant() -eq 'abierta') {
      Add-Falta "punto abierto bloqueante sin resolver: $id ($($c[4].Trim()))"
    }
  }
}

if ($readiness -ne 'lista') { Add-Falta "Readiness es `"$readiness`"; debe ser LISTA (solo tras la aprobacion del PO)" }
if ($ph -gt 0) { Add-Falta ("$ph placeholder(s) sin llenar:$phs" + $(if ($ph -gt 5) { ' ...' } else { '' })) }
if ($design -ne 'aprobado' -and $design -ne 'no aplica') { Add-Falta "Estado del diseno es `"$design`"; debe ser Aprobado o No aplica" }

$acceptedAc = 0
if ($ac.Count -eq 0) { Add-Falta 'no hay criterios de aceptacion (AC-xx) en la seccion de criterios' }
foreach ($id in $ac.Keys) {
  if ($ac[$id] -eq 'aceptado') { $acceptedAc++ }
  elseif ($ac[$id] -ne 'descartado') { Add-Falta "criterio $id con Estado PO `"$($ac[$id])`" (debe ser Aceptado o Descartado)" }
}
if ($ac.Count -gt 0 -and $acceptedAc -eq 0) { Add-Falta 'ningun criterio de aceptacion fue Aceptado por el PO' }

$covered = @{}; $used = [ordered]@{}
if ($escState.Count -eq 0) { Add-Falta 'no hay escenarios de prueba (ESC-xx)' }
foreach ($id in $escState.Keys) {
  $st = $escState[$id]
  if ($st -eq 'descartado') { continue }
  if ($st -ne 'aceptado') { Add-Falta "escenario $id con Estado PO `"$st`" (debe ser Aceptado o Descartado)"; continue }
  $r = Get-Refs $escAc[$id] 'AC'
  if ($r.Count -eq 0) { Add-Falta "escenario $id no cubre ningun criterio AC-xx" }
  foreach ($x in $r) { if (-not $ac.Contains($x)) { Add-Falta "escenario $id cita $x, que no existe" } else { $covered[$x] = $true } }
  $d = Get-Refs $escDs[$id] 'DS'
  if ($d.Count -eq 0) { Add-Falta "escenario $id no tiene set de datos DS-xx" }
  foreach ($x in $d) { if (-not $dsValid.ContainsKey($x)) { Add-Falta "escenario $id usa $x, que no existe en Datos de prueba" } else { $used[$x] = $true } }
}
foreach ($id in $ac.Keys) {
  if ($ac[$id] -eq 'aceptado' -and -not $covered.ContainsKey($id)) { Add-Falta "criterio $id sin escenario de prueba aceptado (HUECO de cobertura)" }
}
if ($dsValid.Count -eq 0) { Add-Falta 'no hay sets de datos de prueba (DS-xx)' }
foreach ($id in $used.Keys) {
  if (-not (Test-Yes $dsValid[$id])) { Add-Falta "datos $id sin validar por el PO (Validado PO: `"$($dsValid[$id].Trim())`")" }
}

if ($decision -ne 'aprobada') { Add-Falta "Decision del PO es `"$decision`"; debe ser Aprobada" }
if ($approver -eq '' -or $approver -eq '-') { Add-Falta 'falta quien aprobo (nombre y rol)' }
if ($approvedOn -notmatch '^[0-9]{4}-[0-9]{2}-[0-9]{2}$') { Add-Falta "fecha de aprobacion invalida: `"$approvedOn`" (yyyy-mm-dd)" }
if ($evidence -eq '' -or $evidence -eq '-') { Add-Falta 'falta la evidencia de aprobacion (cita textual y canal)' }

Write-Output 'No verificable por maquina: que los criterios sean correctos, que los datos simulados sean realistas y que la cita de aprobacion sea autentica.'
if ($script:faltas.Count -gt 0) {
  Write-Output "RESULTADO: historia NO LISTA para desarrollo ($($script:faltas.Count) pendiente(s)): $StoryFile"
  exit 1
}
Write-Output "RESULTADO: historia LISTA para desarrollo: $StoryFile"
exit 0
