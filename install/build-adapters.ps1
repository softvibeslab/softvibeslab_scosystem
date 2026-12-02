#!/usr/bin/env pwsh
# Genera los artefactos por herramienta desde las fuentes neutrales (Windows / PowerShell).
# Equivalente a install/build-adapters.sh.
#
# Fuentes de verdad:
#   agents-neutral/  -> .claude/agents/
#   skills-neutral/  -> .claude/skills/<name>/SKILL.md  y  adapters/out/codex-prompts/
#   rules-neutral/   -> .claude/rules/
#   rules-neutral/ siempre activas (sin `paths:`) -> bloque marcado `softlab:workflow` en
#                    AGENTS.md, GEMINI.md, .github/copilot-instructions.md, .cursorrules,
#                    .windsurfrules, .clinerules, .continue/rules/softlab.md
#                    y .cursor/rules/softlab-workflow.mdc (archivo completo generado)
#
# Uso:
#   ./install/build-adapters.ps1           # regenera los adapters
#   ./install/build-adapters.ps1 -Check    # NO escribe: falla (exit 1) si lo generado
#                                          # diverge de la fuente neutral (anti-drift)
#
# Frontmatter neutral soportado:
#   Agentes: name, description, tools, model, skills (lista separada por comas -> se precargan)
#   Skills:  name, description, context (p.ej. fork), disable-model-invocation, allowed-tools
#
# Nota: .cursor/agents/ y .cursor/rules/ son adaptadores mantenidos a mano, salvo
# .cursor/rules/softlab-workflow.mdc. En los adaptadores de reglas solo el bloque
# `softlab:workflow` es generado; el resto del archivo sigue siendo manual.
# Regla: nunca edites las carpetas generadas; edita la fuente neutral y re-ejecuta.

param([switch]$Check)

$ErrorActionPreference = 'Stop'
$PackageDir = Split-Path -Parent $PSScriptRoot
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

# En un repo de producto el paquete vive en <repo>/.softlab/ y los artefactos de
# Claude (.claude/*) van al RAIZ del repo (donde Claude Code los lee). En el paquete
# standalone, todo queda bajo el mismo directorio.
$ClaudeRoot = if ((Split-Path -Leaf $PackageDir) -eq '.softlab') { Split-Path -Parent $PackageDir } else { $PackageDir }

function Resolve-TargetPath { # ruta real en el repo para una ruta relativa generada
  param([string]$RelPath)
  if ($RelPath.StartsWith('.claude/')) { return Join-Path $ClaudeRoot $RelPath }
  if ($RelPath.StartsWith('@root/')) { return Join-Path $ClaudeRoot $RelPath.Substring(6) }
  return Join-Path $PackageDir $RelPath
}

if ($Check) {
  $OutRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("softlab-adapters-check-" + [guid]::NewGuid().ToString('n').Substring(0, 8))
} else {
  $OutRoot = $null   # escritura directa al destino real via Resolve-TargetPath
}

# Rutas relativas generadas en esta corrida (para el chequeo anti-drift).
$generatedRel = New-Object System.Collections.Generic.List[string]

function Read-FrontMatter {
  param([string]$Raw)
  $Raw = $Raw.TrimStart([char]0xFEFF)
  if ($Raw -match '(?s)^---\r?\n(.*?)\r?\n---\r?\n(.*)$') {
    $fmBlock = $Matches[1]
    $body = $Matches[2]
    $meta = @{}
    foreach ($line in ($fmBlock -split "\r?\n")) {
      if ($line -match '^([A-Za-z_][\w-]*):\s*(.*)$') { $meta[$Matches[1]] = $Matches[2].Trim() }
    }
    return @{ meta = $meta; body = $body }
  }
  return @{ meta = @{}; body = $Raw }
}

function Write-Generated {
  param([string]$RelPath, [string]$Content)
  $path = if ($OutRoot) { Join-Path $OutRoot $RelPath } else { Resolve-TargetPath $RelPath }
  $dir = Split-Path -Parent $path
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  [System.IO.File]::WriteAllText($path, $Content, $Utf8NoBom)
  $generatedRel.Add($RelPath) | Out-Null
}

# Frontmatter de salida: claves obligatorias + passthrough opcional.
function New-FrontMatter {
  param([hashtable]$Meta, [string[]]$Passthrough, [string]$Name, [string]$Desc)
  $lines = @("---", "name: $Name", "description: $Desc")
  foreach ($key in $Passthrough) {
    if ($Meta.ContainsKey($key) -and $Meta[$key]) {
      if ($key -eq 'skills') {
        $lines += 'skills:'
        foreach ($s in ($Meta[$key] -split ',')) { $lines += "  - $($s.Trim())" }
      } else {
        $lines += "${key}: $($Meta[$key])"
      }
    }
  }
  $lines += '---'
  return ($lines -join "`n") + "`n"
}

# --- Agentes: agents-neutral/ -> .claude/agents/ ---
$agentCount = 0
Get-ChildItem (Join-Path $PackageDir 'agents-neutral') -Filter '*.md' |
  Where-Object { $_.Name -ne 'README.md' } |
  ForEach-Object {
    $raw = [System.IO.File]::ReadAllText($_.FullName)
    $parsed = Read-FrontMatter $raw
    $name = $parsed.meta['name']
    if (-not $name) { $name = $_.BaseName }
    $name = $name -replace '-neutral$', ''
    $fm = New-FrontMatter -Meta $parsed.meta -Passthrough @('tools', 'model', 'skills') -Name $name -Desc $parsed.meta['description']
    Write-Generated ".claude/agents/$($_.Name)" ($fm + $parsed.body)
    $agentCount++
  }

# --- Skills: skills-neutral/ -> .claude/skills/<name>/SKILL.md y adapters/out/codex-prompts/ ---
$skillCount = 0
Get-ChildItem (Join-Path $PackageDir 'skills-neutral') -Filter '*.md' |
  Where-Object { $_.Name -ne 'README.md' } |
  ForEach-Object {
    $raw = [System.IO.File]::ReadAllText($_.FullName)
    $parsed = Read-FrontMatter $raw
    $name = $parsed.meta['name']
    if (-not $name) { $name = $_.BaseName }
    $fm = New-FrontMatter -Meta $parsed.meta -Passthrough @('context', 'disable-model-invocation', 'allowed-tools') -Name $name -Desc $parsed.meta['description']
    Write-Generated ".claude/skills/$name/SKILL.md" ($fm + $parsed.body)

    # Codex: prompts planos reutilizables; AGENTS.md conserva las reglas globales.
    Write-Generated "adapters/out/codex-prompts/$name.md" $parsed.body
    $skillCount++
  }

# --- Rules: rules-neutral/ -> .claude/rules/ (copia fiel; ya estan en formato Claude) ---
$ruleCount = 0
$rulesDir = Join-Path $PackageDir 'rules-neutral'
if (Test-Path -PathType Container $rulesDir) {
  Get-ChildItem $rulesDir -Filter '*.md' |
    Where-Object { $_.Name -ne 'README.md' } |
    ForEach-Object {
      $raw = [System.IO.File]::ReadAllText($_.FullName)
      Write-Generated ".claude/rules/$($_.Name)" $raw.TrimStart([char]0xFEFF)
      $ruleCount++
    }
}

# --- Bloque multi-herramienta: reglas siempre activas -> adaptadores de reglas ---
$BlockBegin = '<!-- BEGIN softlab:workflow (GENERADO desde rules-neutral/ por install/build-adapters.*; no editar a mano) -->'
$BlockEnd = '<!-- END softlab:workflow -->'

function Get-TrimmedLines { # quita lineas vacias al inicio y al final
  param([string]$Text)
  $lines = $Text.Replace("`r`n", "`n") -split "`n"
  $start = 0; $end = $lines.Count - 1
  while ($start -le $end -and [string]::IsNullOrWhiteSpace($lines[$start])) { $start++ }
  while ($end -ge $start -and [string]::IsNullOrWhiteSpace($lines[$end])) { $end-- }
  if ($end -lt $start) { return @() }
  return $lines[$start..$end]
}

$blockLines = New-Object System.Collections.Generic.List[string]
$blockLines.Add($BlockBegin)
if (Test-Path -PathType Container $rulesDir) {
  $ruleNames = [string[]](Get-ChildItem $rulesDir -Filter '*.md' -File | Where-Object { $_.Name -ne 'README.md' } | ForEach-Object { $_.Name })
  [System.Array]::Sort($ruleNames, [System.StringComparer]::Ordinal)
  $first = $true
  foreach ($rn in $ruleNames) {
    $parsed = Read-FrontMatter ([System.IO.File]::ReadAllText((Join-Path $rulesDir $rn)))
    if ($parsed.meta.ContainsKey('paths')) { continue }
    if (-not $first) { $blockLines.Add('') }
    foreach ($l in (Get-TrimmedLines $parsed.body)) { $blockLines.Add($l) }
    $first = $false
  }
}
$blockLines.Add($BlockEnd)
$blockText = ($blockLines -join "`n") + "`n"

function Merge-WorkflowBlock { # bloque reemplazado entre marcadores, o anexado al final
  param([string]$Content)
  $text = $Content.TrimStart([char]0xFEFF).Replace("`r`n", "`n")
  $b = [regex]::Match($text, '(?m)^<!-- BEGIN softlab:workflow')
  $e = if ($b.Success) { [regex]::Match($text.Substring($b.Index), '(?m)^<!-- END softlab:workflow[^\n]*') } else { $null }
  if ($b.Success -and $e.Success) {
    $afterIdx = $b.Index + $e.Index + $e.Length
    $after = $text.Substring($afterIdx)
    if ($after.StartsWith("`n")) { $after = $after.Substring(1) }
    $result = $text.Substring(0, $b.Index) + $blockText + $after
  } else {
    $result = $text
    if ($result.Length -gt 0 -and -not $result.EndsWith("`n")) { $result += "`n" }
    $result += "`n" + $blockText
  }
  if (-not $result.EndsWith("`n")) { $result += "`n" }
  return $result
}

$blockTargets = @('AGENTS.md', 'GEMINI.md', '.github/copilot-instructions.md', '.cursorrules', '.windsurfrules', '.clinerules', '.continue/rules/softlab.md')
$blockCount = 0
foreach ($rel in $blockTargets) {
  $src = Resolve-TargetPath $rel
  if (-not (Test-Path -PathType Leaf $src)) { continue }
  Write-Generated $rel (Merge-WorkflowBlock ([System.IO.File]::ReadAllText($src)))
  $blockCount++
}

$mdc = "---`n" +
  "description: Reglas de trabajo del Softlab (carriles, TDD, gobernanza). GENERADO desde rules-neutral/ por install/build-adapters.*; no editar a mano.`n" +
  "globs:`n" +
  "alwaysApply: true`n" +
  "---`n`n" + $blockText
Write-Generated '.cursor/rules/softlab-workflow.mdc' $mdc

# Producto instalado: los adaptadores de la raiz son copias. Se refrescan (y -Check los
# verifica) solo si ya contienen el bloque; un AGENTS.md propio del producto no se toca.
if ($ClaudeRoot -ne $PackageDir) {
  foreach ($rel in $blockTargets) {
    $src = Join-Path $ClaudeRoot $rel
    if (-not (Test-Path -PathType Leaf $src)) { continue }
    $raw = [System.IO.File]::ReadAllText($src)
    if ($raw -notmatch '(?m)^<!-- BEGIN softlab:workflow') { continue }
    Write-Generated "@root/$rel" (Merge-WorkflowBlock $raw)
  }
  if (Test-Path -PathType Leaf (Join-Path $ClaudeRoot '.cursor/rules/softlab-workflow.mdc')) {
    Write-Generated '@root/.cursor/rules/softlab-workflow.mdc' $mdc
  }
}

if (-not $Check) {
  Write-Host "Agentes generados: $agentCount (.claude/agents)"
  Write-Host "Skills generadas:  $skillCount (.claude/skills, adapters/out/codex-prompts)"
  Write-Host "Rules generadas:   $ruleCount (.claude/rules)"
  Write-Host "Bloque softlab:workflow: $blockCount adaptadores + .cursor/rules/softlab-workflow.mdc"
  Write-Host "Codex: usa adapters/out/codex-prompts/*.md como prompts reutilizables."
  exit 0
}

# --- Modo -Check: compara lo recien generado (en temp) contra el repo ---
$drift = @()
function Get-Normalized { param([string]$Path)
  ([System.IO.File]::ReadAllText($Path)).Replace("`r`n", "`n").TrimStart([char]0xFEFF)
}

foreach ($rel in $generatedRel) {
  $repoPath = Resolve-TargetPath $rel
  if (-not (Test-Path -PathType Leaf $repoPath)) {
    $drift += "falta en el repo: $rel"
  } elseif ((Get-Normalized (Join-Path $OutRoot $rel)) -ne (Get-Normalized $repoPath)) {
    $drift += "desincronizado: $rel"
  }
}

# Huerfanos: archivos generados en el repo que ya no tienen fuente neutral.
$patterns = @(
  @{ dir = '.claude/agents';             filter = '*.md';     rel = { param($f) ".claude/agents/$($f.Name)" } },
  @{ dir = '.claude/rules';              filter = '*.md';     rel = { param($f) ".claude/rules/$($f.Name)" } },
  @{ dir = 'adapters/out/codex-prompts'; filter = '*.md';     rel = { param($f) "adapters/out/codex-prompts/$($f.Name)" } }
)
foreach ($p in $patterns) {
  $d = if ($p.dir.StartsWith('.claude')) { Join-Path $ClaudeRoot $p.dir } else { Join-Path $PackageDir $p.dir }
  if (Test-Path -PathType Container $d) {
    Get-ChildItem $d -Filter $p.filter -File | ForEach-Object {
      $rel = & $p.rel $_
      if ($generatedRel -notcontains $rel) { $drift += "huerfano (sin fuente neutral): $rel" }
    }
  }
}
$skillsRepo = Join-Path $ClaudeRoot '.claude/skills'
if (Test-Path -PathType Container $skillsRepo) {
  Get-ChildItem $skillsRepo -Directory | ForEach-Object {
    $rel = ".claude/skills/$($_.Name)/SKILL.md"
    if ((Test-Path (Join-Path $_.FullName 'SKILL.md')) -and ($generatedRel -notcontains $rel)) {
      $drift += "huerfano (sin fuente neutral): $rel"
    }
  }
}

Remove-Item -Recurse -Force $OutRoot -ErrorAction SilentlyContinue

if ($drift.Count -gt 0) {
  Write-Host "DRIFT: los adapters generados no coinciden con la fuente neutral:"
  $drift | ForEach-Object { Write-Host "  - $_" }
  Write-Host "Corre install/build-adapters.ps1 (sin -Check) y commitea el resultado."
  exit 1
}
Write-Host "OK: adapters sincronizados con la fuente neutral ($agentCount agentes, $skillCount skills, $ruleCount rules, $blockCount bloques multi-herramienta)."
exit 0
