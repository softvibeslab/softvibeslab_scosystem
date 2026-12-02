# Configura las fuentes de conocimiento de un proyecto para /enrich: repos del workspace y,
# opcionalmente, Hermes. Escribe el bloque `knowledge:` (sin secretos) en el perfil local.
# Equivalente Windows/PowerShell de install/configure-knowledge.sh. Guia: docs/hermes-integration.md
#
# Uso:
#   configure-knowledge.ps1 -ProfileFile <project-profile.local.yml>                 # interactivo
#   configure-knowledge.ps1 -ProfileFile <perfil> -Hermes [-Context <modo>] [-Client <x>] [-Project <y>]
#   configure-knowledge.ps1 -ProfileFile <perfil> -NoHermes
# Modos de contexto: ask | workspace+hermes | workspace

param([string]$ProfileFile, [switch]$Hermes, [switch]$NoHermes, [string]$Context, [string]$Client = '', [string]$Project = '')

$ErrorActionPreference = 'Stop'
if (-not $ProfileFile -or -not (Test-Path -PathType Leaf $ProfileFile)) {
  [Console]::Error.WriteLine('Uso: configure-knowledge.ps1 -ProfileFile <project-profile.local.yml> [-Hermes|-NoHermes] [-Context <modo>]'); exit 2
}
$interactive = -not [Console]::IsInputRedirected
$use = if ($Hermes) { 'enabled' } elseif ($NoHermes) { 'disabled' } else { '' }

if (-not $use) {
  if ($interactive) {
    $ans = Read-Host ([string][char]0xBF + 'Este proyecto usara Hermes como base de conocimiento al enriquecer historias? [s/N]')
    $use = if ($ans -match '^(s|si|y|yes)$') { 'enabled' } else { 'disabled' }
  } else {
    [Console]::Error.WriteLine('configure-knowledge: sin -Hermes/-NoHermes en modo no interactivo; no se cambia el perfil.'); exit 0
  }
}

if ($use -eq 'enabled') {
  & (Join-Path $PSScriptRoot 'hermes-enrich.ps1') -Check *> $null
  if ($LASTEXITCODE -ne 0) {
    if ($interactive) {
      Write-Output 'Hermes aun no esta configurado para tu usuario (URL y token).'
      & (Join-Path $PSScriptRoot 'setup-hermes.ps1')
      if ($LASTEXITCODE -ne 0) { Write-Warning 'Hermes no quedo verificado; reintenta con install/setup-hermes.ps1' }
    } else {
      Write-Warning 'Hermes habilitado pero sin credenciales verificadas; corre install/setup-hermes.ps1 (o .sh).'
    }
  }
  if (-not $Context -and $interactive) {
    Write-Output 'Contexto por defecto de /enrich:'
    Write-Output '  1) Preguntar en cada historia (recomendado)'
    Write-Output '  2) Repos del workspace + Hermes'
    Write-Output '  3) Solo repos del workspace'
    $opt = Read-Host 'Elige [1]'
    $Context = switch ($opt) { '2' { 'workspace+hermes' } '3' { 'workspace' } default { 'ask' } }
  }
  if (-not $Context) { $Context = 'ask' }
} else {
  $Context = 'workspace'
}
$Client = $Client.Replace('"', ''); $Project = $Project.Replace('"', '')
if ($Context -notin @('ask', 'workspace+hermes', 'workspace')) {
  [Console]::Error.WriteLine("configure-knowledge: modo invalido: $Context (ask | workspace+hermes | workspace)"); exit 2
}

$original = [System.IO.File]::ReadAllText((Resolve-Path $ProfileFile).Path)
# Sin bloque equivale a Hermes deshabilitado: no se toca un perfil que ya esta en ese estado
# (una reinstalacion nunca debe modificar la configuracion local sin necesidad).
if ($use -eq 'disabled' -and $original -notmatch '(?m)^knowledge:') {
  Write-Output 'OK: Hermes deshabilitado (el perfil no tiene bloque knowledge; sin cambios).'; exit 0
}
$lines = $original -replace "`r", '' -split "`n"
$kept = New-Object System.Collections.Generic.List[string]
$skip = $false
foreach ($l in $lines) {
  if ($l -match '^knowledge:') { $skip = $true; continue }
  if ($skip -and $l -match '^[^\s#]') { $skip = $false }
  if ($skip) { continue }
  if ($l -match '^# Fuentes de conocimiento para /enrich' -or $l -match '^# vive en ~/.softlab/hermes.env') { continue }
  $kept.Add($l)
}
$text = ($kept -join "`n").TrimEnd("`n") + "`n"
$text += @"

# Fuentes de conocimiento para /enrich (docs/hermes-integration.md). Sin secretos: el token
# vive en ~/.softlab/hermes.env (install/setup-hermes.*).
knowledge:
  hermes: $use              # enabled | disabled
  default_context: $Context  # ask | workspace+hermes | workspace
  client: "$Client"         # opcional: campo client del request a Hermes
  project: "$Project"       # opcional: campo project del request a Hermes

"@
if ($text -eq ($original -replace "`r", '')) {
  Write-Output "OK: fuentes de conocimiento sin cambios (hermes: $use, contexto: $Context)."; exit 0
}
[System.IO.File]::WriteAllText((Resolve-Path $ProfileFile).Path, $text, (New-Object System.Text.UTF8Encoding($false)))
Write-Output "OK: fuentes de conocimiento -> hermes: $use, contexto por defecto: $Context ($ProfileFile)"
exit 0
