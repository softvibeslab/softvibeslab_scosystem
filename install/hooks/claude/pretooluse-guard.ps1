#!/usr/bin/env pwsh
# Hook PreToolUse (Edit|Write) de Claude Code para el Softlab.
# 1. Bloquea ediciones directas a artefactos GENERADOS (se editan las fuentes neutrales).
# 2. Bloquea escritura de posibles secretos/credenciales (privacy by default).
# Salida: exit 2 = bloquear (stderr explica a Claude por que); exit 0 = permitir.

$ErrorActionPreference = 'Stop'
try {
  $payload = [Console]::In.ReadToEnd() | ConvertFrom-Json
} catch { exit 0 }  # sin payload legible, no bloquear

$toolInput = $payload.tool_input
if (-not $toolInput) { exit 0 }

# --- 1. Proteccion de artefactos generados ---
$filePath = "$($toolInput.file_path)"
if ($filePath) {
  $rel = $filePath.Replace('/', '\')
  $cwd = "$($payload.cwd)".Replace('/', '\')
  if ($cwd -and $rel.StartsWith($cwd, [System.StringComparison]::OrdinalIgnoreCase)) {
    $rel = $rel.Substring($cwd.Length).TrimStart('\')
  }
  $generated = @('.claude\agents\', '.claude\skills\', '.claude\rules\', 'adapters\out\')
  foreach ($g in $generated) {
    if ($rel.StartsWith($g, [System.StringComparison]::OrdinalIgnoreCase)) {
      [Console]::Error.WriteLine("BLOQUEADO: '$rel' es un artefacto GENERADO. Edita la fuente neutral (agents-neutral/, skills-neutral/, rules-neutral/) y corre install/build-adapters.ps1 para regenerar.")
      exit 2
    }
  }
}

# --- 2. Escaneo de secretos en el contenido a escribir ---
$texts = @()
foreach ($k in @('content', 'new_string')) {
  $v = $toolInput.PSObject.Properties[$k]
  if ($v -and $v.Value) { $texts += "$($v.Value)" }
}

$patterns = @(
  '(?i)(password|passwd|pwd)\s*[=:]\s*["''][^"''\s]{6,}["'']',
  '(?i)(api[_-]?key|client[_-]?secret|access[_-]?token|auth[_-]?token)\s*[=:]\s*["''][A-Za-z0-9+/_\-.]{16,}["'']',
  '-----BEGIN [A-Z ]*PRIVATE KEY-----',
  'AKIA[0-9A-Z]{16}',
  '(?i)(Server|Data Source)=[^;\r\n]+;[^\r\n]*(Password|Pwd)\s*=\s*[^;<\{\$\r\n]{4,}',
  'eyJ[A-Za-z0-9_-]{20,}\.eyJ[A-Za-z0-9_-]{20,}'
)
# Marcadores de placeholder: si el match los contiene, es ejemplo/plantilla, no un secreto real.
$placeholder = '(?i)(<|\{\{|\$\{|\$env:|%[A-Z_]+%|xxx|changeme|example|placeholder|your[-_]|dummy|fake|redacted|secreto|contrasena|1234|\bTODO\b)'

foreach ($t in $texts) {
  foreach ($p in $patterns) {
    foreach ($m in [regex]::Matches($t, $p)) {
      if ($m.Value -notmatch $placeholder) {
        [Console]::Error.WriteLine("BLOQUEADO: posible secreto o credencial real en el contenido (privacy by default del Softlab). Usa placeholders (<VALOR>, `${VAR}) o variables de entorno; los secretos reales nunca se escriben en el repo.")
        exit 2
      }
    }
  }
}

exit 0
