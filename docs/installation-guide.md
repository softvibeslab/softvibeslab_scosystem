# Guía de instalación del harness

> **Revisión:** 2026-10-14 · **Versión del paquete:** 1.0.0 (+ Unreleased) ·
> **Entornos:** Windows y macOS (Linux compatible) · Referencia completa:
> [reference.md](reference.md) · Presentación de uso:
> [how-to-use-presentation.html](how-to-use-presentation.html)

Esta guía lleva el harness de desarrollo y QA desde cero hasta un repositorio de producto
listo para trabajar con IA. Reúne en un solo lugar lo que antes estaba repartido entre
`INSTALL_ECOSYSTEM.md`, [quick-start.md](quick-start.md),
[install-existing-project.md](install-existing-project.md) y
[hermes-integration.md](hermes-integration.md); esos documentos siguen vigentes como
detalle.

## Contenido

1. [Qué se instala y dónde](#1-qué-se-instala-y-dónde)
2. [Prerrequisitos](#2-prerrequisitos)
3. [Obtener el harness](#3-obtener-el-harness)
4. [Verificar el paquete](#4-verificar-el-paquete)
5. [Instalar en un repositorio de producto](#5-instalar-en-un-repositorio-de-producto)
6. [Configurar el perfil del proyecto](#6-configurar-el-perfil-del-proyecto)
7. [Hermes (opcional)](#7-hermes-opcional)
8. [Git hooks y CI](#8-git-hooks-y-ci)
9. [Abrir el proyecto con tu herramienta de IA](#9-abrir-el-proyecto-con-tu-herramienta-de-ia)
10. [Comprobar que la instalación quedó bien](#10-comprobar-que-la-instalación-quedó-bien)
11. [Actualizar](#11-actualizar)
12. [Desinstalar](#12-desinstalar)
13. [Solución de problemas](#13-solución-de-problemas)

---

## 1. Qué se instala y dónde

El harness es un **marco agnóstico de stack**: no trae código de producto ni datos. Se
instala dentro de un repositorio de producto y separa el gobierno de los expedientes:

```text
repo-de-producto/
├── .softlab/            # el marco: core, templates, install, layer-packs, skills...
│   └── team-bootstrap/
│       └── project-profile.local.yml   # tu perfil (NO se versiona)
├── .claude/                  # agentes, skills, rules y hooks de Claude Code (generados)
├── AGENTS.md  CLAUDE.md  GEMINI.md  .cursorrules  .windsurfrules  .clinerules ...
├── .github/workflows/softlab-gates.yml   # con --with-ci
├── work/
│   ├── stories/              # expedientes de historia (/enrich, /estimate)
│   └── features/             # FTD y features CP0-CP5 (se versionan)
└── ai-specs/changes/         # cambios acotados con contrato (se versionan)
```

| Vive en `.softlab/` (marco) | Vive en la raíz del producto (tu trabajo) |
|---|---|
| Metodología, plantillas, scripts, capas, fuentes neutrales | `work/stories/`, `work/features/`, `ai-specs/changes/` |
| Perfil local (ignorado por git) | Adaptadores de IA y `.claude/` |

Regla de aislamiento: nunca escribas documentación concreta del producto dentro de
`.softlab/` ni en el repositorio del harness. Detalle en
[project-isolation.md](project-isolation.md).

## 2. Prerrequisitos

| Herramienta | macOS | Windows | Para qué |
|---|---|---|---|
| Git | `git --version` | Git for Windows (incluye Git Bash) | Clonar, hooks, CI |
| Bash | Incluido (3.2 basta) | Git Bash | Scripts `.sh` y hooks de Claude Code |
| perl | Incluido | Incluido en Git for Windows | Hooks de Claude Code sin PowerShell |
| PowerShell 7 (`pwsh`) | Opcional | Recomendado | Scripts `.ps1` |
| curl | Incluido | Incluido | Solo si usas Hermes |
| Navegador | Cualquiera | Cualquiera | `OPEN_ME_FIRST.html`, dashboards y presentación |

Comprobación rápida:

```bash
git --version && bash --version | head -1 && perl -v | sed -n 2p
pwsh --version   # opcional en macOS
```

```powershell
git --version; pwsh --version
```

Además necesitas los comandos de build y test de **tu** stack (por ejemplo `dotnet`,
`gradle`, `npm`/`pnpm`, `pytest`); el marco no los instala ni los asume.

## 3. Obtener el harness

Opción A: clonar el repositorio del harness.

```bash
git clone <url-del-repo-del-harness> px-onboarding-mob-gen
cd px-onboarding-mob-gen
```

Opción B: recibir un bundle generado con `install/package-bundle.*`. Verifica el
checksum antes de descomprimir:

```bash
shasum -a 256 -c softlab-bundle-<fecha>.zip.sha256    # macOS / Linux
```

```powershell
(Get-FileHash .\softlab-bundle-<fecha>.zip -Algorithm SHA256).Hash
Get-Content .\softlab-bundle-<fecha>.zip.sha256        # compara ambos valores
```

Para conocer el marco antes de instalar: doble clic en `OPEN_ONBOARDING.command`
(macOS) u `OPEN_ONBOARDING.cmd` (Windows), o abre `OPEN_ME_FIRST.html` en el navegador.

## 4. Verificar el paquete

Desde la carpeta del harness. Los tres deben terminar en `OK`:

```bash
./install/verify-neutral-package.sh      # sin binarios, SQL ni términos bloqueados
./install/verify-governance.sh           # metodología, plantillas y skills completas
./install/build-adapters.sh --check      # lo generado coincide con las fuentes neutrales
```

```powershell
pwsh -File ./install/verify-neutral-package.ps1
pwsh -File ./install/verify-governance.ps1
pwsh -File ./install/build-adapters.ps1 -Check
```

Opcional, la suite de regresiones del propio harness (la misma que corre el CI):

```bash
bash tests/harness/test-harness.sh
bash tests/workflow/test-lanes-tdd.sh
bash tests/workflow/test-story-ready.sh
bash tests/hooks/test-claude-hooks.sh
bash tests/hermes/test-hermes.sh
bash tests/install/test-install-into-project.sh
bash tests/quality-gates/test-run-quality-gates.sh
```

## 5. Instalar en un repositorio de producto

Desde la carpeta del harness, apunta al repo de producto (debe existir; conviene que esté
limpio en git para revisar el diff de instalación):

```bash
# macOS / Linux / Git Bash
./install/install-into-project.sh /ruta/al/repo-de-producto --with-ci
```

```powershell
# Windows (PowerShell 7)
pwsh -File ./install/install-into-project.ps1 -Target C:\ruta\al\repo-de-producto -WithCi
```

| Opción (bash / PowerShell) | Efecto |
|---|---|
| `--with-ci` / `-WithCi` | Agrega `.github/workflows/softlab-gates.yml` y la plantilla de PR |
| `--hermes` / `-Hermes` | Habilita Hermes sin preguntar (pide URL y token si tu usuario no los tiene) |
| `--hermes-context <modo>` / `-HermesContext <modo>` | `ask`, `workspace+hermes` o `workspace` |
| `--no-hermes` / `-NoHermes` | Deja Hermes deshabilitado sin preguntar |

Sin opciones de Hermes y en una terminal interactiva, el instalador pregunta.

Qué hace el instalador:

- copia el marco a `.softlab/` y los adaptadores de IA a la raíz;
- instala `.claude/agents/`, `.claude/skills/`, `.claude/rules/` y `.claude/settings.json`
  con los hooks;
- crea `.softlab/team-bootstrap/project-profile.local.yml`;
- agrega el perfil local y `.claude/settings.local.json` al `.gitignore`;
- deja `work/` y `ai-specs/changes/` versionables.

Qué **no** hace:

- no pisa `AGENTS.md`, `CLAUDE.md` ni `GEMINI.md` existentes: les anexa un puntero;
- si ya existe `.claude/settings.json`, propone los hooks en
  `.claude/settings.softlab.json` para que los mezcles a mano;
- no reemplaza un perfil local ya configurado en una reinstalación;
- no hace commits.

Al terminar, revisa `git status` en el producto y commitea la instalación en un commit
propio (facilita actualizar o revertir).

## 6. Configurar el perfil del proyecto

El perfil declara tu stack y tus comandos de verificación. Dos opciones:

Wizard:

```bash
.softlab/install/bootstrap-project.sh --name "Mi Proyecto" \
  --layers backend,frontend --runtime backend=dotnet-core --runtime frontend=nextjs
```

```powershell
pwsh -File .softlab/install/bootstrap-project.ps1 -Name "Mi Proyecto" `
  -Layers backend,frontend -Runtime @{ backend = 'dotnet-core'; frontend = 'nextjs' }
```

A mano, en `.softlab/team-bootstrap/project-profile.local.yml`:

```yaml
active_layers: [backend, frontend]
runtime:
  backend: dotnet-core          # puede ser lista: [dotnet-core, python]
  frontend: nextjs
repos:
  - name: product-web
    url: env:PRODUCT_WEB_DIR    # rutas por variable de entorno, nunca absolutas
    layers: [frontend]
verification:
  build_cmd: "<tu comando de build>"
  test_cmd: "<tu comando de pruebas>"
  lint_cmd: "<tu comando de lint>"
  # variantes por SO cuando cambie la sintaxis:
  # test_cmd_unix: '... "$PRODUCT_WEB_DIR" ...'
  # test_cmd_windows: '... "$env:PRODUCT_WEB_DIR" ...'
```

Capas disponibles: `backend`, `frontend`, `android`, `ios`, `maui`, `data`, `infra`
(más las que crees con `install/scaffold-layer.*`). Ejemplos completos en
`team-bootstrap/project-profile.local.example*.yml`.

Valida el perfil:

```bash
.softlab/install/verify-governance.sh .softlab \
  --profile .softlab/team-bootstrap/project-profile.local.yml
.softlab/install/run-quality-gates.sh .softlab/team-bootstrap/project-profile.local.yml .
```

```powershell
pwsh -File .softlab/install/verify-governance.ps1 -RootDir .softlab `
  -ProfileFile .softlab/team-bootstrap/project-profile.local.yml
pwsh -File .softlab/install/run-quality-gates.ps1 `
  -Profile .softlab/team-bootstrap/project-profile.local.yml -RootDir .
```

El perfil local no se versiona porque contiene rutas de cada máquina. Si el CI debe
ejecutar los gates de código, provisiona una copia sanitizada en el runner. Más detalle:
[verification-gates.md](verification-gates.md).

## 7. Hermes (opcional)

Hermes es una base de conocimiento externa que `/enrich` puede consultar además de los
repos del workspace. Si no lo usas, omite esta sección.

| Tarea | macOS / Linux / Git Bash | Windows |
|---|---|---|
| Configurar o rotar URL y token (por usuario) | `.softlab/install/setup-hermes.sh` | `.softlab/install/setup-hermes.ps1` |
| Habilitar en el proyecto | `.softlab/install/configure-knowledge.sh <perfil> --hermes --context ask` | `...configure-knowledge.ps1 -ProfileFile <perfil> -Hermes -Context ask` |
| Deshabilitar | `... --no-hermes` | `... -NoHermes` |
| Verificar conexión | `.softlab/install/hermes-enrich.sh --check` | `...hermes-enrich.ps1 -Check` |

También puedes conectarlo desde el chat: si Hermes no está configurado y lo pides o
`/enrich` lo necesita, el agente pregunta si quieres usarlo, te pide URL y token y los guarda
con `setup-hermes --token-stdin`.

El token vive solo en `~/.softlab/hermes.env` (permisos 600 o ACL de tu usuario) o en
variables de entorno; nunca en el repo, el perfil ni el chat. Contrato y modos:
[hermes-integration.md](hermes-integration.md).

## 8. Git hooks y CI

Pre-commit con los tres gates (neutralidad, gobierno y anti-drift):

```bash
bash .softlab/install/install-hooks.sh
```

```powershell
pwsh -File .softlab/install/install-hooks.ps1
```

CI del producto (con `--with-ci`): `softlab-gates.yml` corre en cada PR, valida el
gobierno en `.softlab/`, el perfil si el runner lo recibe, el **gate SPEC** sobre las
carpetas de `work/features/` modificadas (`--strict`) y los gates de código del perfil. La
plantilla usa `ubuntu-latest`; agrega runners Windows o macOS si tu producto lo requiere.

CI del propio harness: `.github/workflows/governance-check.yml`.

## 9. Abrir el proyecto con tu herramienta de IA

| Herramienta | Qué lee |
|---|---|
| Claude Code | `CLAUDE.md`, `.claude/` (agentes, skills `/enrich`, `/ftd`, `/feature`..., rules y hooks) |
| Codex, Aider y agentes que leen `AGENTS.md` | `AGENTS.md`; prompts en `.softlab/adapters/out/codex-prompts/` |
| Cursor | `.cursorrules`, `.cursor/rules/`, `.cursor/agents/` |
| GitHub Copilot | `.github/copilot-instructions.md` |
| Gemini CLI | `GEMINI.md` |
| Windsurf / Cline / Continue | `.windsurfrules` / `.clinerules` / `.continue/rules/softlab.md` |
| Cualquier otra | Pega `.softlab/prompts/neutral-agent-contract.md` |

Claude Code: abre (o reinicia) la sesión en la raíz del producto para que carguen skills,
agentes, rules y hooks, y corre `/onboarding` la primera vez.

## 10. Comprobar que la instalación quedó bien

- [ ] `.softlab/` existe y `verify-governance` sobre `.softlab` termina en `OK`.
- [ ] `verify-governance --profile` acepta tu perfil.
- [ ] `run-quality-gates` ejecuta tus comandos de build/test sin errores de configuración.
- [ ] `git check-ignore .softlab/team-bootstrap/project-profile.local.yml` lo reporta
      como ignorado.
- [ ] En Claude Code, `/onboarding` responde y los hooks están activos (editar
      `.claude/skills/` a mano queda bloqueado).
- [ ] En Claude Code, pedirle al agente `git reset --hard` muestra el diálogo de confirmación
      del guard de comandos ([command-guard.md](command-guard.md)).
- [ ] Prueba de humo: crea un FTD de ensayo y valídalo, luego bórralo.

```bash
.softlab/install/scaffold-feature.sh --ftd smoke-test
.softlab/install/verify-governance.sh .softlab --feature work/features/<fecha>-smoke-test
```

## 11. Actualizar

1. Actualiza el harness (`git pull` o nuevo bundle) y verifica el paquete (sección 4).
2. Repite `install-into-project.*` sobre el mismo producto: actualiza marco, plantillas y
   adaptadores, y conserva tu perfil local.
3. Revisa el diff en el producto y commitea en un commit propio.
4. Reinicia la sesión de tu herramienta de IA.
5. Revisa `CHANGELOG.md` del harness por migraciones (por ejemplo, features que deben
   citar su historia o FTD que deben llenar `## Claridad`).

## 12. Desinstalar

Lo más seguro es revertir el commit de instalación: `git revert <commit-de-instalacion>`.
Si no existe ese commit, sigue el procedimiento manual de
[install-existing-project.md §8](install-existing-project.md#8-desinstalar). Conserva
`work/` si necesitas la trazabilidad de las iniciativas.

## 13. Solución de problemas

| Síntoma | Causa probable | Solución |
|---|---|---|
| `Permission denied` al correr un `.sh` | Archivo sin bit de ejecución tras copiar o descomprimir | Ejecuta con `bash <script>.sh` |
| En Windows, `pwsh` no se reconoce | PowerShell 7 no instalado | Instálalo o usa los `.sh` desde Git Bash |
| Los hooks de Claude Code no hacen nada | Sesión abierta antes de instalar o fuera de la raíz | Reinicia Claude Code en la raíz del producto |
| Claude Code pide confirmar un comando con el motivo `Softlab: este comando …` | El guard de comandos detectó algo irreversible | Confirma si es lo que quieres o pide una alternativa acotada; para un agente sin persona, `SOFTLAB_BASH_GUARD=off` ([command-guard.md](command-guard.md)) |
| El guard de comandos no pregunta en un producto | El producto ya tenía `.claude/settings.json` y no se mezcló `settings.softlab.json` | Agrega el bloque `Bash\|PowerShell` ([command-guard.md](command-guard.md#dónde-está-y-cómo-se-registra)) y reinicia Claude Code |
| `build-adapters --check` falla | Alguien editó `.claude/` o un bloque `softlab:workflow` a mano | Edita la fuente en `*-neutral/` y corre `build-adapters` sin `--check` |
| `verify-neutral-package` reporta `Archivo no permitido` | Se agregó `.pdf`, `.docx`, `.pptx`, `.zip` o `.sql` | Quítalo o documenta la excepción en `install/neutral-allowlist.txt` |
| `verify-governance --strict` falla en una feature | Falta evidencia RED/GREEN, `## Claridad` o historia LISTA | Completa el documento o declara `Excepcion TDD: <razon>` |
| `verify-story` dice que la historia no está LISTA | Faltan AC, escenarios, datos o la aprobación citable del PO | Vuelve a `/enrich` y completa los pendientes |
| `hermes-enrich --check` sale con código 3 / 4 / 5 | Configuración / autenticación / red | Corre `setup-hermes` de nuevo; rota el token si se expuso |
| El instalador no sobrescribió `.claude/settings.json` | Comportamiento esperado: no pisa lo existente | Mezcla a mano `.claude/settings.softlab.json` |
