#!/usr/bin/env pwsh
# Hook PostToolUse (Edit|Write) de Claude Code para el Softlab.
# Si se edito una fuente neutral, recuerda regenerar los adapters.

$ErrorActionPreference = 'SilentlyContinue'
try { $payload = [Console]::In.ReadToEnd() | ConvertFrom-Json } catch { exit 0 }

$fp = "$($payload.tool_input.file_path)"
if ($fp -match '(agents-neutral|skills-neutral|rules-neutral)[\\/].+\.md$') {
  Write-Output "Fuente neutral modificada: regenera los adapters con install/build-adapters.ps1 y commitea fuente + generado juntos (build-adapters -Check falla si divergen)."
}
exit 0
