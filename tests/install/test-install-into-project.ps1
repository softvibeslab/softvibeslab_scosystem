#!/usr/bin/env pwsh
param()

$ErrorActionPreference = 'Stop'
$RootDir = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$TestRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("softlab-install-test-" + [guid]::NewGuid())
$ProductDir = Join-Path $TestRoot 'product'
$Profile = Join-Path $ProductDir '.softlab/team-bootstrap/project-profile.local.yml'

try {
  New-Item -ItemType Directory -Force -Path $ProductDir | Out-Null
  git -C $ProductDir init -q

  & (Join-Path $RootDir 'install/install-into-project.ps1') -Target $ProductDir -WithCi -NoHermes
  if (Test-Path (Join-Path $ProductDir '.softlab/docs/ScriptDB')) { throw 'El instalador transporto docs/ScriptDB al producto.' }
  $dbMentions = @(Get-ChildItem -Recurse -File (Join-Path $ProductDir '.claude'), (Join-Path $ProductDir '.softlab/rules-neutral') | Select-String -Pattern 'docs/ScriptDB' -SimpleMatch -List)
  if ($dbMentions.Count -gt 0) { throw 'Reglas instaladas mencionan una base de datos concreta del paquete fuente.' }
  if (-not (Test-Path $Profile -PathType Leaf)) { throw 'El instalador no creo el perfil local.' }
  $ExampleHash = (Get-FileHash -Algorithm SHA256 `
    (Join-Path $RootDir 'team-bootstrap/project-profile.local.example.yml')).Hash
  if ((Get-FileHash -Algorithm SHA256 $Profile).Hash -ne $ExampleHash) {
    throw 'El instalador transporto un perfil local del paquete fuente.'
  }
  if (-not (Test-Path (Join-Path $ProductDir '.github/workflows/softlab-gates.yml'))) {
    throw 'El instalador no creo el workflow CI.'
  }
  if (Test-Path (Join-Path $ProductDir '.softlab/work')) {
    throw 'El instalador creo artefactos de producto dentro del marco.'
  }
  $InstalledChanges = Get-ChildItem `
    (Join-Path $ProductDir '.softlab/ai-specs/changes') -Directory |
    Where-Object Name -ne '_template'
  if ($InstalledChanges) {
    throw 'El instalador transporto cambios ai-specs reales dentro del marco.'
  }

  & (Join-Path $ProductDir '.softlab/install/bootstrap-project.ps1') `
    -Name 'preserve-this-project-profile' `
    -Layers @('backend', 'frontend') `
    -Runtime @{ backend = 'dotnet-core,python'; frontend = 'nextjs' } `
    -Out $Profile

  $before = (Get-FileHash -Algorithm SHA256 $Profile).Hash
  & (Join-Path $RootDir 'install/install-into-project.ps1') -Target $ProductDir -WithCi -NoHermes
  $after = (Get-FileHash -Algorithm SHA256 $Profile).Hash
  if ($before -ne $after) { throw 'La reinstalacion sobrescribio project-profile.local.yml.' }

  & (Join-Path $ProductDir '.softlab/install/verify-governance.ps1') `
    -RootDir (Join-Path $ProductDir '.softlab') -ProfileFile $Profile

  Push-Location $ProductDir
  try {
    & (Join-Path $ProductDir '.softlab/install/scaffold-feature.ps1') `
      -Slug 'installer-smoke-test'
    $FeatureDir = Get-ChildItem 'work/features' -Directory |
      Where-Object Name -Like '*-installer-smoke-test' |
      Select-Object -First 1
    if (-not $FeatureDir) { throw 'scaffold-feature no creo la iniciativa.' }
    & (Join-Path $ProductDir '.softlab/install/verify-governance.ps1') `
      -RootDir '.softlab' -FeatureDir $FeatureDir.FullName
    & (Join-Path $ProductDir '.softlab/install/run-quality-gates.ps1') `
      -Profile '.softlab/team-bootstrap/project-profile.local.yml' -RootDir '.'
    # Carril FTD en el producto instalado: expediente en la raiz, nunca en el marco.
    & (Join-Path $ProductDir '.softlab/install/scaffold-feature.ps1') -Slug 'installer-ftd' -Ftd
    $FtdDir = Get-ChildItem 'work/features' -Directory | Where-Object Name -Like '*-installer-ftd' | Select-Object -First 1
    if (-not $FtdDir -or -not (Test-Path (Join-Path $FtdDir.FullName 'ftd.md'))) { throw 'scaffold-feature -Ftd no creo ftd.md en el producto.' }
    & (Join-Path $ProductDir '.softlab/install/verify-governance.ps1') -RootDir '.softlab' -FeatureDir $FtdDir.FullName
    if ($LASTEXITCODE -ne 0) { throw 'verify-governance no valida el FTD del producto.' }
  } finally {
    Pop-Location
  }

  # Reglas multi-herramienta en la raiz del producto, sincronizadas y verificables.
  foreach ($rel in @('AGENTS.md', 'GEMINI.md', '.github/copilot-instructions.md', '.cursorrules', '.windsurfrules', '.clinerules', '.continue/rules/softlab.md', '.cursor/rules/softlab-workflow.mdc')) {
    if (-not (Select-String -Path (Join-Path $ProductDir $rel) -Pattern 'Carriles de trabajo' -Quiet)) { throw "Reglas de carriles ausentes en $rel del producto." }
  }
  $buildAdapters = Join-Path $ProductDir '.softlab/install/build-adapters.ps1'
  & $buildAdapters -Check | Out-Null
  if ($LASTEXITCODE -ne 0) { throw 'build-adapters -Check falla recien instalado.' }
  $cursorRules = Join-Path $ProductDir '.cursorrules'
  $text = [System.IO.File]::ReadAllText($cursorRules).Replace('1. **Respuesta**', '1. **Respuesta VIEJA**')
  [System.IO.File]::WriteAllText($cursorRules, $text)
  & $buildAdapters -Check | Out-Null
  if ($LASTEXITCODE -eq 0) { throw 'build-adapters -Check no detecto un bloque desactualizado en la raiz del producto.' }
  & $buildAdapters | Out-Null
  if (Select-String -Path $cursorRules -Pattern 'Respuesta VIEJA' -Quiet) { throw 'build-adapters no refresco el bloque de la raiz.' }
  & $buildAdapters -Check | Out-Null
  if ($LASTEXITCODE -ne 0) { throw 'build-adapters -Check falla tras regenerar en el producto.' }

  # CI del producto / -ChangedSince: valida solo las features tocadas, FTD incluidas.
  Push-Location $ProductDir
  try {
    $vg = Join-Path $ProductDir '.softlab/install/verify-governance.ps1'
    $legacy = 'work/features/2020-01-01-legacy'
    New-Item -ItemType Directory -Force $legacy | Out-Null
    foreach ($f in @('cp0-intake', 'cp1-srs', 'cp2-spec', 'cp3-implementation-plan', 'cp5-closure')) {
      Copy-Item (Join-Path $RootDir "examples/feature-shift-handover/$f.md") "$legacy/$f.md"
    }
    Set-Content -Path "$legacy/cp4-validation.md" -Value "# CP4`n`n## 1. Test Results`n`n| Suite | Result |`n|---|---|`n| api | pass |"
    git -c user.name=t -c user.email=t@example.invalid add -A *> $null
    git -c user.name=t -c user.email=t@example.invalid commit -qm base *> $null
    git branch -M main *> $null
    git checkout -qb feat/x *> $null
    & (Join-Path $ProductDir '.softlab/install/scaffold-feature.ps1') -Slug 'pr-ftd' -Date '2026-10-13' -Ftd | Out-Null
    Add-Content -Path 'work/features/2026-10-13-pr-ftd/ftd.md' -Value "| T01 | RED | t | 1 failed |`n| T01 | GREEN | t | 1 passed |"
    # Historia LISTA citada por el FTD (gate rules-neutral/workflow-ready.md).
    New-Item -ItemType Directory -Force -Path 'work/stories' | Out-Null
    Copy-Item (Join-Path $RootDir 'examples/ftd-fix-discount-rounding/historia.md') 'work/stories/2026-10-12-pr-ftd.md'
    & (Join-Path $ProductDir '.softlab/install/verify-story.ps1') -StoryFile 'work/stories/2026-10-12-pr-ftd.md' | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'verify-story.ps1 instalado rechazo una historia LISTA.' }
    $ftdFile = 'work/features/2026-10-13-pr-ftd/ftd.md'
    $ftdText = [System.IO.File]::ReadAllText((Resolve-Path $ftdFile).Path) -replace '(?m)^\*\*Historia \(opcional\):\*\*.*$', '**Historia (opcional):** `work/stories/2026-10-12-pr-ftd.md`'
    $ftdText = $ftdText.Replace('`<que se pidio y quien lo pidio>`', 'ajuste pedido por soporte').Replace('`<que se va a cambiar y que no, en una o dos frases>`', 'solo el redondeo').Replace('`<resultado observable que confirma que esta listo>`', 'la prueba de redondeo pasa')
    $ftdText = $ftdText -replace '(?m)^\| 1 \| `<pregunta.*$', '| 1 | Ninguna: la solicitud es clara | - | Respondida |'
    [System.IO.File]::WriteAllText((Resolve-Path $ftdFile).Path, $ftdText)
    git -c user.name=t -c user.email=t@example.invalid add -A *> $null
    git -c user.name=t -c user.email=t@example.invalid commit -qm ftd *> $null
    & $vg -RootDir '.softlab' -ChangedSince main -Strict | Out-Null
    if ($LASTEXITCODE -ne 0) { throw '-ChangedSince rechazo un PR con FTD valido (o reviso la feature legacy no tocada).' }
    Add-Content -Path "$legacy/cp5-closure.md" -Value 'nota'
    git -c user.name=t -c user.email=t@example.invalid commit -qam touch-legacy *> $null
    # Caso negativo esperado: el verificador termina con Write-Error (Stop); se corre en un
    # proceso hijo para capturar su salida y su codigo de salida sin abortar este test.
    $pwshExe = (Get-Process -Id $PID).Path
    $out = & $pwshExe -NoProfile -File $vg -RootDir '.softlab' -ChangedSince main -Strict 2>&1 | Out-String
    if ($LASTEXITCODE -eq 0) { throw '-ChangedSince acepto una feature legacy tocada sin evidencia TDD.' }
    if ($out -notmatch 'TDD') { throw '-ChangedSince no valido la feature legacy tocada por el PR.' }
    & (Join-Path $ProductDir '.softlab/install/build-features-dashboard.ps1') | Out-Null
    if (-not (Select-String -Path 'work/features-status.html' -Pattern 'FTD &middot;' -Quiet)) { throw 'El dashboard no muestra el carril FTD.' }
  } finally {
    Pop-Location
  }

  Write-Host 'OK: instalacion, bootstrap PowerShell, reinstalacion, gates, FTD y reglas multi-herramienta.'
  exit 0
} finally {
  if (Test-Path $TestRoot) { Remove-Item -Recurse -Force $TestRoot }
}
