# Empaqueta el repo como bundle para distribuir el harness: zip + sha256 en dist/.
# Equivalente Windows/PowerShell de install/package-bundle.sh.
# Contenido = archivos versionados en git (HEAD); valida neutralidad y gobierno antes de publicar.
# Uso: powershell -ExecutionPolicy Bypass -File install/package-bundle.ps1 [-DateStamp YYYY-MM-DD]

param([string]$DateStamp = (Get-Date -Format 'yyyy-MM-dd'))

$ErrorActionPreference = 'Stop'

if ($DateStamp -notmatch '^[0-9-]+$') { Write-Error "Fecha invalida: $DateStamp (usa YYYY-MM-DD)"; exit 1 }

$rootDir = Split-Path -Parent $PSScriptRoot
$bundleName = "softlab-bundle-$DateStamp"
$distDir = Join-Path $rootDir 'dist'
$stageDir = Join-Path $distDir $bundleName
$zipPath = Join-Path $distDir "$bundleName.zip"
$shaPath = "$zipPath.sha256"

& git -C $rootDir rev-parse --verify HEAD *> $null
if ($LASTEXITCODE -ne 0) { Write-Error 'Se requiere un clon git con al menos un commit: el bundle se arma desde HEAD.'; exit 1 }
$dirty = & git -C $rootDir status --porcelain --untracked-files=no
if ($dirty) { Write-Warning 'Hay cambios sin commit; el bundle usa HEAD y no los incluye.' }

foreach ($p in @($stageDir, $zipPath, $shaPath)) { if (Test-Path $p) { Remove-Item -Recurse -Force $p } }
New-Item -ItemType Directory -Force -Path $distDir | Out-Null

& git -C $rootDir archive --format=zip "--prefix=$bundleName/" -o $zipPath HEAD
if ($LASTEXITCODE -ne 0) { Write-Error 'git archive fallo.'; exit 1 }
Expand-Archive -Path $zipPath -DestinationPath $distDir -Force

$global:LASTEXITCODE = 0
& (Join-Path $stageDir 'install/verify-neutral-package.ps1') -RootDir $stageDir
if ($LASTEXITCODE -ne 0) { Write-Error 'verify-neutral-package fallo sobre el bundle.'; exit 1 }
& (Join-Path $stageDir 'install/verify-governance.ps1') -RootDir $stageDir
if ($LASTEXITCODE -ne 0) { Write-Error 'verify-governance fallo sobre el bundle.'; exit 1 }

$hash = (Get-FileHash -Algorithm SHA256 -Path $zipPath).Hash.ToLowerInvariant()
[System.IO.File]::WriteAllText($shaPath, "$hash  $bundleName.zip`n")
Remove-Item -Recurse -Force $stageDir

Write-Host ''
Write-Host 'Bundle created:'
Write-Host "  $zipPath"
Write-Host "  $shaPath"
