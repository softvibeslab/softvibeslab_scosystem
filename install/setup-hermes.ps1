# Configura (o rota) la conexion a Hermes para tu usuario. Equivalente Windows/PowerShell de
# install/setup-hermes.sh. Guia: docs/hermes-integration.md
#
# Uso:
#   setup-hermes.ps1                              # interactivo: pide URL y token (oculto)
#   <token> | setup-hermes.ps1 -Url <url> -TokenFromStdin   # no interactivo
#   setup-hermes.ps1 -Check | -Remove
#
# Guarda HERMES_URL y HERMES_BRIDGE_TOKEN en $env:HERMES_ENV_FILE o ~/.softlab/hermes.env,
# con acceso solo para tu usuario. El token nunca se pasa como argumento ni se imprime.

param([string]$Url, [switch]$TokenFromStdin, [switch]$Check, [switch]$Remove, [switch]$NoCheck)

$ErrorActionPreference = 'Stop'
$envFile = if ($env:HERMES_ENV_FILE) { $env:HERMES_ENV_FILE } else { Join-Path (Join-Path $HOME '.softlab') 'hermes.env' }
$client = Join-Path $PSScriptRoot 'hermes-enrich.ps1'
$onWindows = ($env:OS -eq 'Windows_NT')

if ($Remove) {
  if (Test-Path $envFile) { Remove-Item -Force $envFile }
  Write-Output "OK: configuracion de Hermes eliminada ($envFile)."; exit 0
}
if ($Check) {
  $env:HERMES_ENV_FILE = $envFile
  & $client -Check; exit $LASTEXITCODE
}

function Get-Current([string]$Key) {
  if (-not (Test-Path -PathType Leaf $envFile)) { return '' }
  $v = ''
  foreach ($l in [System.IO.File]::ReadAllLines($envFile)) { if ($l -match "^\s*$Key\s*=\s*(.*)$") { $v = $Matches[1].Trim() } }
  return $v
}
$oldUrl = Get-Current 'HERMES_URL'
$oldToken = Get-Current 'HERMES_BRIDGE_TOKEN'
if (-not $oldToken) { $oldToken = Get-Current 'HERMES_TOKEN' }
$interactive = (-not [Console]::IsInputRedirected) -and (-not $TokenFromStdin)

if (-not $Url) {
  if ($interactive) {
    $suffix = if ($oldUrl) { " [$oldUrl]" } else { '' }
    $Url = Read-Host "URL de Hermes$suffix"
  }
  if (-not $Url) { $Url = $oldUrl }
}
if (-not $Url) { [Console]::Error.WriteLine('setup-hermes: falta la URL (usa -Url <url>).'); exit 2 }
if ($Url -notmatch '^(https://|http://127\.0\.0\.1|http://localhost)') { [Console]::Error.WriteLine("setup-hermes: la URL debe usar https:// ($Url)."); exit 2 }
$Url = $Url.TrimEnd('/')

$token = ''
if ($TokenFromStdin) {
  $token = [Console]::In.ReadLine()
} elseif ($interactive) {
  $hint = if ($oldToken) { ' [Enter conserva el actual]' } else { '' }
  $secure = Read-Host "Token de Hermes$hint (no se muestra)" -AsSecureString
  $ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
  try { $token = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr) } finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr) }
}
$token = "$token".Trim()
if (-not $token) { $token = $oldToken }
if (-not $token) { [Console]::Error.WriteLine('setup-hermes: falta el token (interactivo o -TokenFromStdin).'); exit 2 }
if ($token -match '\s') { [Console]::Error.WriteLine('setup-hermes: el token no puede contener espacios.'); exit 2 }

$dir = Split-Path -Parent $envFile
if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
$content = "# Conexion a Hermes (ecosistema). No versionar. Rotar con install/setup-hermes.*`nHERMES_URL=$Url`nHERMES_BRIDGE_TOKEN=$token`n"
[System.IO.File]::WriteAllText($envFile, $content, (New-Object System.Text.UTF8Encoding($false)))
if ($onWindows) {
  & icacls $envFile /inheritance:r /grant:r "$($env:USERNAME):(R,W)" *> $null
} else {
  & chmod 600 $envFile
}
$token = $null; $oldToken = $null
Write-Output "OK: Hermes configurado en $envFile (solo tu usuario puede leerlo; el token no se muestra)."
if ($NoCheck) { exit 0 }
$env:HERMES_ENV_FILE = $envFile
& $client -Check
exit $LASTEXITCODE
