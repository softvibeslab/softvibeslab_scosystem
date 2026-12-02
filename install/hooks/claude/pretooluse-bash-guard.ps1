#!/usr/bin/env pwsh
# Hook PreToolUse (Bash|PowerShell) de Claude Code para el Softlab.
# Ante un comando que destruye trabajo o historia compartida sin deshacer, pide confirmacion
# a la persona (permissionDecision "ask"); nunca bloquea. Solo juzga lo que se EJECUTA: una
# mencion citada (echo "git reset --hard") no cuenta; bash -c "..." y eval '...' si.
# Falla abierto: payload ilegible o error interno = permitir. Apagado: SOFTLAB_BASH_GUARD=off.
# Salida: exit 0 siempre; stdout JSON solo cuando hay que preguntar.
# Compatible con Windows PowerShell 5.1 (sin -replace con scriptblock); flags con -c* (git distingue mayusculas).

if ($env:SOFTLAB_BASH_GUARD -eq 'off') { exit 0 }
try {
  $payload = [Console]::In.ReadToEnd() | ConvertFrom-Json
} catch { exit 0 }  # sin payload legible, no preguntar
if (-not $payload -or -not $payload.tool_input) { exit 0 }
$cmd = $payload.tool_input.command
if (-not ($cmd -is [string]) -or $cmd -eq '') { exit 0 }

$script:segs = New-Object System.Collections.ArrayList   # @{ bin; args (restaurado); blank (citas en blanco) }
$script:runsDb = $false
$DB = '^(sqlite3|sqlcmd|psql|mysql|mariadb|mongosh|mongo|duckdb|invoke-sqlcmd)$'
$WRAP = '^(sudo|doas|env|command|time|nohup|exec|xargs)$'
$SHELLS = '^(bash|sh|zsh|dash|ksh|pwsh|powershell)$'

# Parte el comando en segmentos ejecutados. El texto citado se reemplaza por \x01n\x01 para
# que sus ; | && no partan nada ni sus palabras parezcan comandos; se restaura al juzgar.
function Split-Command([string]$s, [int]$depth) {
  if ($depth -gt 3) { return }
  $q = New-Object System.Collections.Generic.List[string]
  $s = [regex]::Replace($s, '(["''])(.*?)\1', [System.Text.RegularExpressions.MatchEvaluator]{
    param($m) $q.Add($m.Groups[2].Value); [string][char]1 + ($q.Count - 1) + [char]1
  }, 'Singleline')
  $restore = { param($t) [regex]::Replace($t, "\x01(\d+)\x01", [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $q[[int]$m.Groups[1].Value] }) }
  foreach ($seg in [regex]::Split($s, '&&|\|\||[;|&\n]')) {
    $tok = @($seg -split '\s+' | Where-Object { $_ -ne '' })
    while ($tok.Count -gt 0 -and ($tok[0] -match '^[A-Za-z_][A-Za-z0-9_]*=' -or $tok[0] -match $WRAP)) {
      $tok = @($tok | Select-Object -Skip 1)
    }
    if ($tok.Count -eq 0) { continue }
    $bin = (& $restore $tok[0]).ToLowerInvariant() -replace '.*[/\\]', '' -replace '\.exe$', ''
    $rest = @($tok | Select-Object -Skip 1)
    if ($bin -match $SHELLS) {
      while ($rest.Count -gt 0 -and $rest[0] -match '^-') { $rest = @($rest | Select-Object -Skip 1) }
      if ($rest.Count -gt 0 -and $rest[0] -match "^\x01\d+\x01$") { Split-Command (& $restore $rest[0]) ($depth + 1) }
      continue
    }
    if ($bin -eq 'eval' -or $bin -eq 'invoke-expression') {
      Split-Command (& $restore ($rest -join ' ')) ($depth + 1)
      continue
    }
    if ($bin -match $DB) { $script:runsDb = $true }
    [void]$script:segs.Add(@{ bin = $bin; args = @($rest | ForEach-Object { & $restore $_ }); blank = $rest })
  }
}

$ROOTISH = '^(/|/\*|~/?|\$HOME/?|\$\{HOME\}/?|\.|\./|\.\.|\.\./|\*|\.git/?|[A-Za-z]:\\?|\\|\$env:USERPROFILE\\?|\$env:HOMEDRIVE\\?)$'

function Get-GitWhy($a) {
  $a = @($a)
  while ($a.Count -gt 0) {   # opciones globales: git -C dir, -c k=v, --git-dir=...
    if ($a[0] -ceq '-C' -or $a[0] -ceq '-c') { $a = @($a | Select-Object -Skip 2); continue }
    if ($a[0] -like '--*') { $a = @($a | Select-Object -Skip 1); continue }
    break
  }
  if ($a.Count -eq 0) { return $null }
  $sub = $a[0]; $a = @($a | Select-Object -Skip 1)
  $has = { param($f) $a -ccontains $f }
  if ($sub -ceq 'push' -and @($a | Where-Object { $_ -cmatch '^(--force|-f|--force-with-lease(=.*)?)$' -or $_ -match '^\+.' }).Count) {
    return 'fuerza el push y puede reescribir historia compartida (git push --force, --force-with-lease o +refspec)'
  }
  if ($sub -ceq 'reset' -and (& $has '--hard')) { return 'descarta cambios sin commit y puede botar commits (git reset --hard)' }
  if ($sub -ceq 'clean' -and @($a | Where-Object { $_ -ceq '--force' -or $_ -cmatch '^-[A-Za-z]*f' }).Count) {
    return 'borra para siempre archivos no versionados (git clean -f)'
  }
  $stagedOnly = ((& $has '--staged') -or (& $has '-S')) -and -not ((& $has '--worktree') -or (& $has '-W'))
  if (($sub -ceq 'checkout' -and (& $has '.')) -or ($sub -ceq 'restore' -and (& $has '.') -and -not $stagedOnly)) {
    return 'descarta todos los cambios sin commit del arbol (git checkout . / git restore .)'
  }
  if ($sub -cmatch '^(commit|push|merge|rebase|am|cherry-pick)$' -and ((& $has '--no-verify') -or ($sub -ceq 'commit' -and (& $has '-n')))) {
    return 'se salta los hooks del proyecto (--no-verify)'
  }
  if ($sub -ceq 'branch' -and ((& $has '-D') -or ((& $has '--delete') -and (& $has '--force')))) {
    return 'borra una rama aunque su trabajo no este mergeado (git branch -D)'
  }
  return $null
}

function Get-Why {
  $blankAll = [regex]::Replace($cmd, '(["'']).*?\1', '""', 'Singleline')
  if ($blankAll -match '\b(curl|wget|iwr|irm|invoke-webrequest|invoke-restmethod)\b[^;&\n]*\|\s*(sudo\s+)?(sh|bash|zsh|iex|invoke-expression)\b') {
    return 'ejecuta un script descargado sin revisarlo (curl|bash, iwr|iex)'
  }
  foreach ($s in $script:segs) {
    $bin = $s.bin; $blank = @($s.blank); $sargs = @($s.args)
    $targets = @($sargs | Where-Object { $_ -notmatch '^-' -and $_ -match $ROOTISH })
    if ($bin -eq 'git') { $w = Get-GitWhy $blank; if ($w) { return $w } }
    if ($bin -eq 'rm') {
      $f = @($blank | Where-Object { $_ -match '^-' })
      $r = @($f | Where-Object { $_ -ceq '--recursive' -or $_ -cmatch '^-[A-Za-z]*[rR]' }).Count
      $fo = @($f | Where-Object { $_ -ceq '--force' -or $_ -cmatch '^-[A-Za-z]*f' }).Count
      if ($r -and $fo -and $targets.Count) { return 'borra recursivamente el proyecto, el home o la raiz (rm -rf)' }
    }
    if ($bin -match '^(remove-item|ri|rd|rmdir|del|erase)$') {
      $r = @($blank | Where-Object { $_ -match '^-r' }).Count
      $fo = @($blank | Where-Object { $_ -match '^-fo' }).Count
      if ($r -and $fo -and $targets.Count) { return 'borra recursivamente el proyecto, el home o la raiz (Remove-Item -Recurse -Force)' }
    }
    if ($bin -eq 'dd' -and @($sargs | Where-Object { $_ -match '^of=/dev/' }).Count) { return 'escribe directo sobre un disco y puede destruirlo (dd of=/dev/...)' }
    if ($bin -match '^mkfs(\.\w+)?$') { return 'formatea un sistema de archivos (mkfs)' }
  }
  if ($script:runsDb) {
    if ($cmd -match '\bdrop\s+(database|schema|table)\b') { return 'borra una base, esquema o tabla completa (DROP)' }
    if ($cmd -match '\btruncate\s+(table\s+)?\w') { return 'vacia una tabla completa (TRUNCATE)' }
    foreach ($st in $cmd -split ';') {
      if ($st -match '\bdelete\s+from\s+\S' -and $st -notmatch '\bwhere\b') { return 'borra TODAS las filas (DELETE sin WHERE)' }
      if ($st -match '\bupdate\s+\S+\s+set\b' -and $st -notmatch '\bwhere\b') { return 'reescribe TODAS las filas (UPDATE sin WHERE)' }
    }
    if ($cmd -match '\.drop\(\s*\)|dropdatabase\s*\(|deletemany\(\s*\{\s*\}\s*\)') { return 'borra una coleccion o todos sus documentos' }
  }
  return $null
}

try {
  Split-Command $cmd 0
  $why = Get-Why
} catch { exit 0 }
if (-not $why) { exit 0 }
$out = @{ hookSpecificOutput = @{
  hookEventName = 'PreToolUse'
  permissionDecision = 'ask'
  permissionDecisionReason = "Softlab: este comando $why. No se puede deshacer, asi que la persona lo confirma. Si hay una alternativa acotada (rutas exactas, WHERE, respaldo previo), proponla antes."
} }
[Console]::Out.Write(($out | ConvertTo-Json -Compress -Depth 4))
exit 0
