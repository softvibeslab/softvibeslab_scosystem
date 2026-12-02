#!/usr/bin/env pwsh
# Genera un perfil de Hermes Agent (profile distribution) por cada agente neutral.
# Equivalente a install/build-hermes-profiles.sh (misma salida byte a byte, LF, UTF-8 sin BOM).
#
# Fuentes de verdad (las mismas que install/build-adapters.*):
#   agents-neutral/<agente>.md  -> adapters/out/hermes/profiles/<agente>/SOUL.md
#   skills-neutral/<skill>.md   -> adapters/out/hermes/profiles/<agente>/skills/<skill>/SKILL.md
#   rules-neutral/ (siempre activas, sin `paths:`) -> seccion "Reglas siempre activas" del SOUL
#   VERSION                     -> version del distribution.yaml
#
# Roles: ver install/build-hermes-profiles.sh.
#
# Uso:
#   ./install/build-hermes-profiles.ps1          # regenera adapters/out/hermes/
#   ./install/build-hermes-profiles.ps1 -Check   # NO escribe: exit 1 si hay drift

param([switch]$Check)

$ErrorActionPreference = 'Stop'
$PackageDir = Split-Path -Parent $PSScriptRoot
$OutRel = 'adapters/out/hermes'
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

if ($Check) {
  $OutRoot = Join-Path ([System.IO.Path]::GetTempPath()) ('softlab-hermes-check-' + [guid]::NewGuid().ToString('n').Substring(0, 8))
} else {
  $OutRoot = $PackageDir
  $existing = Join-Path $PackageDir $OutRel
  if (Test-Path $existing) { Remove-Item -Recurse -Force $existing }
}

$Version = '0.0.0'
$versionFile = Join-Path $PackageDir 'VERSION'
if (Test-Path $versionFile) {
  $v = ([System.IO.File]::ReadAllText($versionFile)) -replace '\s', ''
  if ($v) { $Version = $v }
}

function Get-Lines([string]$Path) {
  $raw = [System.IO.File]::ReadAllText($Path).TrimStart([char]0xFEFF) -replace "`r", ''
  $lines = $raw -split "`n"
  if ($raw.EndsWith("`n")) { $lines = $lines[0..($lines.Count - 2)] }
  return ,$lines
}

function Get-FmValue([string]$Path, [string]$Key) {
  $lines = Get-Lines $Path
  if ($lines.Count -eq 0 -or $lines[0] -ne '---') { return '' }
  for ($i = 1; $i -lt $lines.Count; $i++) {
    if ($lines[$i] -eq '---') { break }
    if ($lines[$i].StartsWith("${Key}:")) { return ($lines[$i].Substring($Key.Length + 1) -replace '^ *', '') }
  }
  return ''
}

function Get-Body([string]$Path) { # lineas despues del frontmatter
  $lines = Get-Lines $Path
  if ($lines.Count -eq 0 -or $lines[0] -ne '---') { return ,$lines }
  for ($i = 1; $i -lt $lines.Count; $i++) {
    if ($lines[$i] -eq '---') {
      if ($i + 1 -ge $lines.Count) { return ,@() }
      return ,$lines[($i + 1)..($lines.Count - 1)]
    }
  }
  return ,@()
}

function Test-HasPaths([string]$Path) {
  $lines = Get-Lines $Path
  if ($lines.Count -eq 0 -or $lines[0] -ne '---') { return $false }
  for ($i = 1; $i -lt $lines.Count; $i++) {
    if ($lines[$i] -eq '---') { return $false }
    if ($lines[$i] -match '^paths:') { return $true }
  }
  return $false
}

function Format-Trim([string[]]$Lines) { # quita lineas vacias al inicio y al final
  $start = 0
  while ($start -lt $Lines.Count -and $Lines[$start] -notmatch '\S') { $start++ }
  $end = $Lines.Count - 1
  while ($end -ge $start -and $Lines[$end] -match '^\s*$') { $end-- }
  if ($end -lt $start) { return '' }
  return (($Lines[$start..$end]) -join "`n") + "`n"
}

function Format-Yaml([string]$Value) {
  return '"' + ($Value -replace '\\', '\\' -replace '"', '\"') + '"'
}

function Get-AgentName([string]$Path) {
  $n = Get-FmValue $Path 'name'
  if (-not $n) { $n = [System.IO.Path]::GetFileNameWithoutExtension($Path) }
  return ($n -replace '-neutral$', '')
}

function Get-SortedSources([string]$Dir) {
  return @(Get-ChildItem -Path (Join-Path $PackageDir $Dir) -Filter '*.md' -File |
    Where-Object { $_.Name -ne 'README.md' } |
    Sort-Object { $_.Name } -Culture ([System.Globalization.CultureInfo]::InvariantCulture) |
    ForEach-Object { $_.FullName })
}

function Get-SkillName([string]$Path) {
  $n = Get-FmValue $Path 'name'
  if (-not $n) { $n = [System.IO.Path]::GetFileNameWithoutExtension($Path) }
  return $n
}

function Write-Out([string]$Rel, [string]$Content) {
  $path = Join-Path $OutRoot $Rel
  $dir = Split-Path -Parent $path
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
  [System.IO.File]::WriteAllText($path, $Content, $Utf8NoBom)
}

function Test-DelegatesTo([string]$Self, [string]$Other) {
  if ($Self -eq $Other) { return $false }
  if ((Get-AgentName $Other) -like '*-orchestrator') { return ((Get-FmValue $Self 'delegation') -eq 'root') }
  return $true
}

$AgentFiles = Get-SortedSources 'agents-neutral'
$SkillFiles = Get-SortedSources 'skills-neutral'

$ruleParts = @()
foreach ($r in (Get-SortedSources 'rules-neutral')) {
  if (Test-HasPaths $r) { continue }
  $ruleParts += (Format-Trim (Get-Body $r)).TrimEnd("`n")
}
$Rules = ($ruleParts -join "`n`n")

function Write-Skill([string]$Skill, [string]$ProfileRel) {
  $src = $SkillFiles | Where-Object { (Get-SkillName $_) -eq $Skill } | Select-Object -First 1
  if (-not $src) { throw "ERROR: skill '$Skill' no existe en skills-neutral/" }
  $desc = Get-FmValue $src 'description'
  $body = (Get-Body $src)
  $text = "---`nname: $Skill`ndescription: $(Format-Yaml $desc)`n---`n"
  if ($body.Count -gt 0) { $text += ($body -join "`n") + "`n" }
  Write-Out "$ProfileRel/skills/$Skill/SKILL.md" $text
}

$Gitignore = @'
# GENERADO por install/build-hermes-profiles.*. Excluye secretos y datos de usuario.
auth.json
.env
.env.EXAMPLE
state.db
state.db-shm
state.db-wal
gateway.pid
gateway_state.json
processes.json
auth.lock
active_profile
memories/
sessions/
logs/
plans/
workspace/
home/
image_cache/
audio_cache/
document_cache/
cache/
checkpoints/
sandboxes/
backups/
local/
cron/*
!cron/jobs.json
skills/.*
'@ -replace "`r", ''
$Gitignore += "`n"

$profileCount = 0
$orchestratorCount = 0

foreach ($f in $AgentFiles) {
  $name = Get-AgentName $f
  $desc = Get-FmValue $f 'description'
  $rel = "$OutRel/profiles/$name"
  $isOrch = $name -like '*-orchestrator'

  Write-Out "$rel/distribution.yaml" ("name: $name`nversion: $Version`ndescription: $(Format-Yaml $desc)`nauthor: `"Softlab`"`nlicense: `"MIT`"`n")
  Write-Out "$rel/.gitignore" $Gitignore

  $sb = New-Object System.Text.StringBuilder
  [void]$sb.Append("<!-- GENERADO desde agents-neutral/$([System.IO.Path]::GetFileName($f)) y rules-neutral/ por install/build-hermes-profiles.*; no editar a mano. -->`n`n")
  [void]$sb.Append((Format-Trim (Get-Body $f)))
  [void]$sb.Append("`n## Contexto de operacion en Hermes`n`n")
  $roleLabel = if ($isOrch) { 'orquestador' } else { 'especialista' }
  [void]$sb.Append("- Perfil ``$name`` del Softlab ($roleLabel).`n")
  [void]$sb.Append("- Trabajas sobre el repo del producto. El marco vive en ``.softlab/`` (producto instalado)`n")
  [void]$sb.Append("  o en la raiz (repo del marco); los scripts ``install/...`` se resuelven desde ahi.`n")
  [void]$sb.Append("- El estado y la evidencia viven en los documentos de la feature, no en la conversacion.`n")
  [void]$sb.Append("- Documentacion funcional en el idioma del proyecto; codigo, commits e identificadores en ingles.`n")
  if ($isOrch) {
    [void]$sb.Append("`n## Delegacion a especialistas`n`n")
    [void]$sb.Append("- Delegas con ``delegate_task``. Si el plugin ``advanced-delegation`` esta activo con`n")
    [void]$sb.Append("  ``delegation.backend: profile_routes``, enruta al perfil del especialista por su nombre.`n")
    [void]$sb.Append("- Sin ese plugin, incluye en ``context`` el brief del especialista (skill ``softlab-roster``).`n")
    [void]$sb.Append("- Cada delegacion lleva: objetivo, carril, checkpoint, artefactos de entrada, salida`n")
    [void]$sb.Append("  esperada y criterio de terminado. El subagente no ve esta conversacion.`n")
    [void]$sb.Append("- Los subagentes no pueden preguntar a la persona: las preguntas abiertas vuelven a ti`n")
    [void]$sb.Append("  y tu las haces. Las aprobaciones humanas (PO, checkpoints) nunca se delegan.`n")
    [void]$sb.Append("- Antes de cerrar, TRUST 5 con evidencia ejecutada; un hallazgo que bloquea se verifica`n")
    [void]$sb.Append("  con ``finding-verifier``.`n")
    [void]$sb.Append("`n### Especialistas disponibles`n`n| Perfil | Cuando delegarle |`n|---|---|`n")
    foreach ($g in $AgentFiles) {
      if (-not (Test-DelegatesTo $f $g)) { continue }
      [void]$sb.Append("| ``$(Get-AgentName $g)`` | $(Get-FmValue $g 'description') |`n")
    }
  }
  [void]$sb.Append("`n## Reglas siempre activas`n`n$Rules`n")
  Write-Out "$rel/SOUL.md" $sb.ToString()

  if ($isOrch) {
    foreach ($s in $SkillFiles) { Write-Skill (Get-SkillName $s) $rel }
    $rb = New-Object System.Text.StringBuilder
    [void]$rb.Append("---`nname: softlab-roster`ndescription: $(Format-Yaml 'Brief completo de cada especialista del Softlab. Usar al delegar con delegate_task para pasar el rol en context cuando no hay profile_routes.')`n---`n")
    [void]$rb.Append("`n# Roster de especialistas del Softlab`n")
    [void]$rb.Append("`nGENERADO desde agents-neutral/ por install/build-hermes-profiles.*; no editar a mano.`n")
    foreach ($g in $AgentFiles) {
      if (-not (Test-DelegatesTo $f $g)) { continue }
      [void]$rb.Append("`n---`n`n## ``$(Get-AgentName $g)```n`n$(Get-FmValue $g 'description')`n`n")
      $brief = (Format-Trim (Get-Body $g)) -replace '(?m)^#', '###'
      [void]$rb.Append($brief)
    }
    Write-Out "$rel/skills/softlab-roster/SKILL.md" $rb.ToString()
    $orchestratorCount++
  } else {
    $csv = Get-FmValue $f 'skills'
    if ($csv) {
      foreach ($s in ($csv -split ',')) {
        $s = $s.Trim()
        if ($s) { Write-Skill $s $rel }
      }
    }
  }
  $profileCount++
}

if (-not $Check) {
  Write-Host "Perfiles Hermes generados: $profileCount ($orchestratorCount orquestadores) en $OutRel/profiles/"
  Write-Host "Instala uno con: hermes profile install $OutRel/profiles/<agente> --name <agente>"
  exit 0
}

function Get-Tree([string]$Root) {
  if (-not (Test-Path $Root)) { return @{} }
  $map = @{}
  Get-ChildItem -Path $Root -Recurse -File -Force | ForEach-Object {
    $relPath = $_.FullName.Substring($Root.Length).TrimStart('\', '/') -replace '\\', '/'
    $map[$relPath] = ([System.IO.File]::ReadAllText($_.FullName) -replace "`r", '')
  }
  return $map
}

$generated = Get-Tree (Join-Path $OutRoot $OutRel)
$repo = Get-Tree (Join-Path $PackageDir $OutRel)
$drift = @()
foreach ($k in $generated.Keys) {
  if (-not $repo.ContainsKey($k)) { $drift += "falta en el repo: $OutRel/$k" }
  elseif ($repo[$k] -ne $generated[$k]) { $drift += "desincronizado: $OutRel/$k" }
}
foreach ($k in $repo.Keys) {
  if (-not $generated.ContainsKey($k)) { $drift += "huerfano (sin fuente neutral): $OutRel/$k" }
}
Remove-Item -Recurse -Force $OutRoot -ErrorAction SilentlyContinue

if ($drift.Count -gt 0) {
  Write-Host 'DRIFT: adapters/out/hermes/ no coincide con la fuente neutral:'
  $drift | Sort-Object | ForEach-Object { Write-Host "  - $_" }
  Write-Host 'Corre install/build-hermes-profiles.ps1 (sin -Check) y commitea el resultado.'
  exit 1
}
Write-Host "OK: perfiles Hermes sincronizados con la fuente neutral ($profileCount perfiles)."
