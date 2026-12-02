# Cliente de Hermes (base de conocimiento externa opcional) para enriquecer historias.
# Equivalente Windows/PowerShell de install/hermes-enrich.sh (mismos parametros, salidas y codigos).
# Guia: docs/hermes-integration.md
#
# Uso:
#   hermes-enrich.ps1 -Title <texto> -Description <texto> -Out <respuesta.json>
#                     [-Repo <nombre-exacto>,...] [-Branch <rama>] [-Stage <CP0|CP1|...>]
#                     [-Client <cliente>] [-Project <proyecto>] [-BusinessContext <texto>]
#                     [-Outputs a,b,c] [-RequestId <id>] [-DryRun]
#   hermes-enrich.ps1 -Check
#
# Configuracion (nunca en el repo): HERMES_URL y HERMES_BRIDGE_TOKEN (o HERMES_TOKEN) en el
# entorno; si faltan, $env:HERMES_ENV_FILE o ~/.softlab/hermes.env (CLAVE=valor).
# Salida: 0 ok | 2 uso | 3 configuracion | 4 autenticacion | 5 red o timeout | 6 HTTP | 7 respuesta invalida

param(
  [string]$Title,
  [string]$Description,
  [string]$Out,
  [string[]]$Repo = @(),
  [string]$Branch,
  [string]$Stage,
  [string]$Client,
  [string]$Project,
  [string]$BusinessContext,
  [string]$Outputs = 'questions,acceptance_criteria,business_rules,risks,test_scenarios,test_data,design_status,estimate,technical_impact,traceability',
  [string]$RequestId,
  [switch]$DryRun,
  [switch]$Check
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

function Exit-With([int]$Code, [string]$Message) { [Console]::Error.WriteLine("hermes-enrich: $Message"); exit $Code }

$envFile = if ($env:HERMES_ENV_FILE) { $env:HERMES_ENV_FILE } else { Join-Path (Join-Path $HOME '.softlab') 'hermes.env' }
function Read-EnvValue([string]$Key) {
  if (-not (Test-Path -PathType Leaf $envFile)) { return '' }
  $value = ''
  foreach ($line in [System.IO.File]::ReadAllLines($envFile)) {
    if ($line -match "^\s*$Key\s*=\s*(.*)$") { $value = $Matches[1].Trim().Trim('"') }
  }
  return $value
}

$url = if ($env:HERMES_URL) { $env:HERMES_URL } else { Read-EnvValue 'HERMES_URL' }
$token = if ($env:HERMES_BRIDGE_TOKEN) { $env:HERMES_BRIDGE_TOKEN } elseif ($env:HERMES_TOKEN) { $env:HERMES_TOKEN } else { '' }
if (-not $token) { $token = Read-EnvValue 'HERMES_BRIDGE_TOKEN' }
if (-not $token) { $token = Read-EnvValue 'HERMES_TOKEN' }
$url = "$url".TrimEnd('/')
$configHint = 'Configura Hermes con install/setup-hermes.ps1 (o .sh) o define HERMES_URL y HERMES_BRIDGE_TOKEN.'

function Get-StatusCode($err) {
  $resp = $err.Exception.Response
  if ($resp -and $resp.StatusCode) { return [int]$resp.StatusCode }
  return 0
}

if ($Check) {
  if (-not $url) { Exit-With 3 "falta HERMES_URL. $configHint" }
  if (-not $token) { Exit-With 3 "falta el token (HERMES_BRIDGE_TOKEN). $configHint" }
  try {
    $h = Invoke-WebRequest -UseBasicParsing -Uri "$url/health" -TimeoutSec 20
  } catch {
    $code = Get-StatusCode $_
    if ($code -gt 0) { Exit-With 6 "/health respondio HTTP $code" }
    Exit-With 5 "Hermes no responde en $url/health: $($_.Exception.Message)"
  }
  if ("$($h.Content)" -notmatch '"ok"') { Exit-With 6 "/health respondio: $($h.Content)" }
  Write-Output "OK: Hermes responde en $url (health ok); token configurado (no se muestra)."
  exit 0
}

if (-not $Title -or -not $Description) { Exit-With 2 '-Title y -Description son obligatorios.' }
if (-not $DryRun -and -not $Out) { Exit-With 2 '-Out es obligatorio.' }
if (-not $RequestId) { $RequestId = "harness-$(Get-Date -Format 'yyyyMMddHHmmss')-$PID" }

$repos = @($Repo | ForEach-Object { "$_".Split(',') } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
$req = [ordered]@{
  branch = $null
  business_context = $null
  client = $null
  constraints = @(
    'Consulta memoria y herramientas de conocimiento disponibles; inspecciona codigo pertinente cuando sea necesario.',
    'Cita las fuentes efectivamente consultadas y el commit analizado cuando este disponible.',
    'Distingue fuentes consultadas de propuestas o informacion pendiente.',
    'No inventes capacidades, reglas de negocio ni evidencias.',
    'Si una fuente no esta disponible, indicalo.',
    'Solo consulta y genera la respuesta; no modifiques archivos ni escribas en sistemas externos.'
  )
  mode = 'draft_only'
  operation = 'enrich_user_story'
  project = $null
  repo_candidates = $null
  request_id = $RequestId
  requested_outputs = @($Outputs.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ })
  stage = $null
  story = [ordered]@{ description = $Description; title = $Title }
}
if ($Branch) { $req.branch = $Branch }
if ($Client) { $req.client = $Client }
if ($Project) { $req.project = $Project }
if ($Stage) { $req.stage = $Stage }
if ($repos.Count -gt 0) { $req.repo_candidates = $repos }
$req.business_context = if ($BusinessContext) { $BusinessContext }
  elseif ($repos.Count -gt 0) { 'Enriquece la historia con conocimiento autorizado de Hermes y evidencia de los repositorios indicados.' }
  else { 'Enriquece la historia con conocimiento autorizado de Hermes.' }
foreach ($k in @($req.Keys)) { if ($null -eq $req[$k]) { $req.Remove($k) } }
$json = $req | ConvertTo-Json -Depth 6

if ($DryRun) { Write-Output $json; exit 0 }
if (-not $url) { Exit-With 3 "falta HERMES_URL. $configHint" }
if (-not $token) { Exit-With 3 "falta el token (HERMES_BRIDGE_TOKEN). $configHint" }

[Console]::Error.WriteLine("Hermes: enriqueciendo '$Title' (request_id $RequestId; puede tardar varios minutos)...")
$timeout = if ($env:HERMES_TIMEOUT) { [int]$env:HERMES_TIMEOUT } else { 420 }
try {
  $resp = Invoke-WebRequest -UseBasicParsing -Method Post -Uri "$url/v1/enrich-user-story" `
    -Headers @{ Authorization = "Bearer $token" } -ContentType 'application/json; charset=utf-8' `
    -Body ([System.Text.Encoding]::UTF8.GetBytes($json)) -TimeoutSec $timeout
} catch {
  $code = Get-StatusCode $_
  if ($code -eq 401 -or $code -eq 403) { Exit-With 4 "Hermes rechazo el token (HTTP $code). Revisa o rota el token con install/setup-hermes.*" }
  if ($code -gt 0) { Exit-With 6 "Hermes respondio HTTP $code" }
  Exit-With 5 "error de red o timeout: $($_.Exception.Message)"
}

$content = "$($resp.Content)"
try { $data = $content | ConvertFrom-Json } catch { Exit-With 7 'la respuesta no es JSON valido.' }
$outDir = Split-Path -Parent $Out
if ($outDir -and -not (Test-Path $outDir)) { New-Item -ItemType Directory -Force -Path $outDir | Out-Null }
[System.IO.File]::WriteAllText($Out, $content, (New-Object System.Text.UTF8Encoding($false)))

# Respaldo de Hermes: a veces entrega el JSON real dentro de markdown_summary, precedido por
# lineas de log. Se extrae a <out>.extracted.json y el resumen usa el contenido extraido.
$summaryPath = $Out
if ($data.markdown_summary -is [string]) {
  $m = [string]$data.markdown_summary
  $i = $m.IndexOf('{')
  if ($i -ge 0) {
    $candidate = $m.Substring($i)
    $inner = $null
    try { $inner = $candidate | ConvertFrom-Json } catch {
      $j = $candidate.LastIndexOf('}')
      if ($j -gt 0) { try { $inner = $candidate.Substring(0, $j + 1) | ConvertFrom-Json } catch { $inner = $null } }
    }
    if ($inner -and ($inner.PSObject.Properties.Name | Where-Object { $_ -in @('acceptance_criteria', 'questions', 'questions_by_role', 'test_scenarios') })) {
      $extracted = [regex]::Replace($Out, '\.json$', '') + '.extracted.json'
      [System.IO.File]::WriteAllText($extracted, ($inner | ConvertTo-Json -Depth 20), (New-Object System.Text.UTF8Encoding($false)))
      [Console]::Error.WriteLine("Hermes entrego el JSON dentro de markdown_summary; extraido en $extracted")
      $data = $inner
      $summaryPath = $extracted
    }
  }
}

function Get-Short($t) {
  if ($null -eq $t) { return '' }
  if ($t -isnot [string]) { $t = $t | ConvertTo-Json -Depth 6 -Compress }
  $t = ($t -replace '\s+', ' ')
  if ($t.Length -gt 140) { return $t.Substring(0, 137) + '...' }
  return $t
}
Write-Output "OK: respuesta de Hermes guardada en $Out"
if ($summaryPath -ne $Out) { Write-Output "  (resumen del contenido extraido: $summaryPath)" }
Write-Output "  estado: $(if ($data.status) { $data.status } else { '-' }) | confianza: $(if ($data.confidence) { $data.confidence } else { '-' })"
if ($null -ne $data.summary) { Write-Output "  resumen: $(Get-Short $data.summary)" }
foreach ($p in ($data.PSObject.Properties | Sort-Object Name)) {
  if ($p.Name -in @('evidence', 'sources_used', 'limitations')) { continue }
  if ($p.Value -is [System.Array]) { Write-Output ('  {0,-22} {1} elemento(s)' -f $p.Name, $p.Value.Count) }
  elseif ($p.Value -is [System.Management.Automation.PSCustomObject]) { Write-Output ('  {0,-22} objeto ({1} campos)' -f $p.Name, @($p.Value.PSObject.Properties).Count) }
}
$ev = $data.evidence
$src = @()
if ($ev -is [System.Array]) { $src += $ev } elseif ($ev -and $ev.sources) { $src += @($ev.sources) }
if ($data.sources_used -is [System.Array]) { $src += $data.sources_used }
Write-Output "  fuentes declaradas por Hermes: $($src.Count)"
$n = 0
foreach ($s in $src) {
  $n++; if ($n -gt 8) { break }
  if ($s -is [string]) { $txt = $s } else {
    $st = if ($s.status) { $s.status } elseif ($s.type) { $s.type } else { 'sin estado' }
    $txt = "$($s.source) [$st]"
  }
  Write-Output "    - $(Get-Short $txt)"
}
if ($src.Count -gt 8) { Write-Output "    ... ($($src.Count - 8) mas en el archivo)" }
$lim = @()
if ($data.limitations -is [System.Array]) { $lim = $data.limitations } elseif ($ev -and $ev.limitations) { $lim = @($ev.limitations) }
Write-Output "  limitaciones declaradas: $($lim.Count)"
Write-Output '  Nota: HTTP 200 no prueba que se consultaron fuentes; usa solo las que Hermes declara consultadas.'
exit 0
