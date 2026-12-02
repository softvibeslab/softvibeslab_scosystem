# Manual de instalación en un proyecto existente

Manual único para adoptar el Softlab en un repositorio de producto existente, sin depender del stack ni del IDE. Marco: [Spec-Driven Development](spec-driven-development.md). Entrada visual: [OPEN_ME_FIRST.html](../OPEN_ME_FIRST.html).

> **Revisión vigente:** 2026-07-27 · **Entornos:** Windows, macOS y Linux ·
> **Shells:** PowerShell 7 (`pwsh`) y Bash.

## Qué cambió en esta revisión

- Las rutas de repositorios se parametrizan con variables de entorno; no se guardan
  rutas propias de una máquina.
- Los comandos pueden declarar una variante común o variantes `*_unix` y `*_windows`.
- En un producto, los expedientes se crean en `work/features/` de la raíz y deben
  versionarse; no se crean dentro de `.softlab/`.
- Los cambios ligeros se crean en `ai-specs/changes/` de la raíz y también se
  versionan; `.softlab/ai-specs/changes/` conserva únicamente `_template/`.
- La separación completa entre marco y producto está definida en
  [Aislamiento entre el Softlab y el proyecto consumidor](project-isolation.md).
- El perfil local continúa ignorado y CI debe recibir una copia sanitizada si ejecutará
  los gates de código.
- Los ejemplos PowerShell usan PowerShell 7 mediante `pwsh`.
- El wizard Bash es compatible con Bash 3.2, incluido por defecto en macOS.
- Reinstalar o actualizar el marco conserva sin cambios el perfil local del producto.
- La desinstalación preserva archivos preexistentes y recomienda revertir el commit de
  instalación.

## Ruta rápida

| Paso | Resultado |
|---|---|
| 1. Ejecutar `install-into-project.*` | Instala el marco en `.softlab/` |
| 2. Editar el perfil local | Declara capas, runtimes, repos y comandos reales |
| 3. Validar el perfil | Comprueba que el entorno quedó conectado |
| 4. Instalar hooks | Activa neutralidad, gobierno y anti-drift antes del commit |
| 5. Crear una iniciativa | Genera `work/features/<fecha>-<slug>/` |
| 6. Ejecutar CP0–CP5 | Contrato, plan, implementación, validación y cierre |

## 0. Elegir comandos por plataforma

El paquete funciona con Bash en macOS/Linux y PowerShell 7 en los tres sistemas. No
guardes rutas absolutas de una máquina en el perfil: usa variables de entorno y, cuando
cambie la sintaxis, overrides `*_unix` / `*_windows`.

Prerrequisitos mínimos:

| Plataforma | Shell | Comprobación |
|---|---|---|
| macOS/Linux | Bash | `bash --version` y `git --version` |
| Windows | PowerShell 7 | `pwsh --version` y `git --version` |
| macOS/Linux con scripts `.ps1` | PowerShell 7 | `pwsh --version` |

Los hooks de Claude Code no requieren PowerShell en macOS/Linux: `install/hooks/claude/run-hook.sh` usa la implementación `.ps1` si hay PowerShell (siempre en Windows) y, si no, la equivalente en bash + perl (incluidos en macOS y en Git for Windows). En Windows se necesita Git for Windows (Git Bash), que el flujo con git ya exige. El flujo Bash de instalación y validación no requiere PowerShell.

Para .NET instalado en la carpeta de usuario de macOS:

```bash
export DOTNET_ROOT="${DOTNET_ROOT:-$HOME/.dotnet}"
export PATH="$DOTNET_ROOT:$PATH"
dotnet --info
```

Para proyectos pnpm administrados por Corepack:

```bash
corepack --version
corepack pnpm --version
```

La última instrucción puede descargar pnpm la primera vez; ejecútala solo cuando tengas acceso de red autorizado.

## 1. Instalar

Desde la carpeta del paquete del ecosistema, apunta al repo de producto:

```bash
# macOS / Linux
./install/install-into-project.sh /ruta/al/repo-de-producto --with-ci
```

```powershell
# Windows (PowerShell 7)
pwsh -File ./install/install-into-project.ps1 -Target C:\ruta\al\repo-de-producto -WithCi
```

Esto, en el repo de producto:

- copia gobierno, plantillas, capas, `ai-specs`, `examples/`, guías por stack **y las fuentes neutrales** (`agents-neutral/`, `skills-neutral/`, `rules-neutral/`) a `.softlab/`;
- copia adaptadores de IA a la raíz (`AGENTS.md`, `CLAUDE.md`, `.cursorrules`, `.cursor/rules/*` por capa, etc.);
- **Claude Code**: instala `.claude/agents/`, `.claude/skills/`, `.claude/rules/` y `settings.json`; sus hooks de gobernanza corren en Windows y macOS vía `run-hook.sh` (bash; PowerShell opcional);
- crea `.softlab/team-bootstrap/project-profile.local.yml` listo para llenar;
- agrega el perfil local y `.claude/settings.local.json` al `.gitignore`;
- deja `work/features/` versionable para conservar trazabilidad y habilitar el gate SPEC;
- deja `ai-specs/changes/` versionable para conservar los cambios ligeros con el producto;
- con `--with-ci`: workflow `softlab-gates.yml` (que **lee `.softlab/`**, no la raíz) y `pull_request_template.md`.

**No pisa lo existente**: si el repo ya tiene `AGENTS.md`/`CLAUDE.md`/`GEMINI.md`
propios, se conservan y solo se les anexa un puntero al ecosistema; si ya existe
`.claude/settings.json`, los hooks se proponen en
`.claude/settings.softlab.json` para mezclar a mano. Una reinstalación actualiza
el marco y las plantillas, pero conserva intacto
`.softlab/team-bootstrap/project-profile.local.yml`.

Al terminar, revisa y commitea los archivos del ecosistema y las iniciativas de `work/features/`. La instalación no hace commits.

## 2. Declarar tu stack

Opción A — **wizard** (genera el perfil por ti):

```bash
.softlab/install/bootstrap-project.sh --name "Mi Proyecto" \
  --layers backend,frontend,maui \
  --runtime backend=dotnet-core,python --runtime frontend=nextjs --runtime maui=dotnet-maui
# sin flags y en terminal interactiva, pregunta lo que falte
```

Opción B — editar a mano `.softlab/team-bootstrap/project-profile.local.yml`:

- `active_layers`: las capas reales (p. ej. `[backend, frontend, maui]`).
- `runtime.<capa>`: el stack de cada capa. Puede ser **lista** (políglota), p. ej. `backend: [dotnet-core, python]`, `frontend: nextjs` o `blazor`, `maui: dotnet-maui`.

Valida el perfil:

```bash
.softlab/install/verify-governance.sh .softlab --profile .softlab/team-bootstrap/project-profile.local.yml
```

En Windows:

```powershell
pwsh -File .softlab/install/verify-governance.ps1 `
  -RootDir .softlab `
  -ProfileFile .softlab/team-bootstrap/project-profile.local.yml
```

### Perfil portable Windows/macOS

```yaml
repos:
  - name: product-web
    url: env:PRODUCT_WEB_DIR
    layers: [frontend]

verification:
  required_env: "PRODUCT_WEB_DIR"
  required_tools: "corepack"
  build_cmd_unix: 'corepack pnpm --dir "$PRODUCT_WEB_DIR" build'
  build_cmd_windows: 'corepack pnpm --dir "$env:PRODUCT_WEB_DIR" build'
  test_cmd_unix: 'corepack pnpm --dir "$PRODUCT_WEB_DIR" test'
  test_cmd_windows: 'corepack pnpm --dir "$env:PRODUCT_WEB_DIR" test'
```

Define la ruta al abrir la terminal:

```bash
export PRODUCT_WEB_DIR="/Users/alguien/fuentes/product-web"
```

```powershell
$env:PRODUCT_WEB_DIR = 'D:\fuentes\product-web'
```

Usa las claves comunes (`build_cmd`, `test_cmd`, etc.) cuando el comando sea idéntico. Consulta `verification-gates.md` para grupos multi-repo y precedencia de overrides.

El perfil local se ignora por defecto. Si el CI debe ejecutar sus comandos, provisiona una copia sanitizada en el runner o cambia conscientemente la política del equipo para versionarlo; nunca guardes secretos en el YAML.

## 3. Monorepo vs multi-repo

| Caso | Cómo |
|---|---|
| Monorepo (1 repo, varias capas) | un solo `project-profile.local.yml`; `repos:` lista el mismo repo con `layers:` por carpeta. |
| Multi-repo (1 repo por capa) | instala el ecosistema en el repo "ancla" (o en cada uno); `repos:` lista los 3; cada feature referencia los repos que toca en CP3. |

Perfiles de ejemplo dentro del producto:

- **Agnóstico (default):** `.softlab/team-bootstrap/project-profile.local.example.yml`
- Opcional .NET + Blazor + MAUI: `.softlab/team-bootstrap/project-profile.local.example.dotnet.yml`
- Opcional políglota: `.softlab/team-bootstrap/project-profile.local.example.polyglot.yml`

## 4. Trabajar con IA

- Abre el repo en tu IDE/agente: lee `AGENTS.md`.
- Usa el adaptador de tu herramienta si existe: `.github/copilot-instructions.md`, `CLAUDE.md`, `GEMINI.md`, `.windsurfrules`, `.clinerules`, `.continue/rules/softlab.md`, `.aider.conf.yml`, `.cursorrules`.
- **Claude Code:** abre (o reinicia) la sesión en el repo — skills, subagentes, rules y hooks cargan al inicio de sesión. Primera vez: corre `/onboarding`. Los hooks bloquean editar `.claude/{agents,skills,rules}` a mano y escribir secretos, y corren el gate de neutralidad al cerrar cada turno.
- **Codex:** usa `AGENTS.md` como fuente de reglas. Los prompts neutrales generados están en `.softlab/adapters/out/codex-prompts/` para superficies que admitan prompts reutilizables.
- **Cursor es opcional:** reglas por capa en `.cursor/rules/` y subagentes en `.cursor/agents/` si trabajas con Cursor.
- Modo CP0-CP5 vs ai-specs: `.softlab/docs/cp0-cp5-vs-ai-specs.md`.
- Cualquier IA sin adaptador: pega `.softlab/prompts/neutral-agent-contract.md`
  (paste-anywhere).

### Regla de regeneración (importante)

`.claude/agents/`, `.claude/skills/` y `.claude/rules/` son **generados**. Para cambiar un agente, skill o rule: edita la fuente neutral en `.softlab/{agents,skills,rules}-neutral/` y corre:

```bash
.softlab/install/build-adapters.sh
.softlab/install/build-adapters.sh --check
```

```powershell
pwsh -File .softlab/install/build-adapters.ps1          # regenerar
pwsh -File .softlab/install/build-adapters.ps1 -Check   # verificar sin escribir (anti-drift)
```

`verify-governance` y el pre-commit fallan si lo generado diverge de la fuente.

## 4b. Gates locales (git hooks)

Instala el pre-commit del ecosistema en el repo de producto para que los 3 gates (neutralidad, gobierno, anti-drift) corran en cada commit, sin importar que IDE o agente hizo el cambio:

```bash
bash .softlab/install/install-hooks.sh
```

```powershell
pwsh -File .softlab/install/install-hooks.ps1
```

## 5. Primera feature

```bash
.softlab/install/scaffold-feature.sh mi-feature
# recorre CP0-CP5; en CP3 usa la guia de tu stack:
#   .softlab/examples/stack-guides/dotnet-core-backend.md | blazor-frontend.md | dotnet-maui.md | python-backend.md | nextjs-frontend.md
```

```powershell
pwsh -File .softlab/install/scaffold-feature.ps1 -Slug mi-feature
```

El scaffold crea `work/features/<fecha>-mi-feature/` en la raíz del producto. En CP3 enlaza las rutas reales (`src/Api/`, `Web/`, `App/`) en **Repo Paths**.

## 6. CI

El workflow `softlab-gates.yml` corre en cada PR:

- gobierno presente en `.softlab/`;
- perfil válido, si el runner recibe `project-profile.local.yml`;
- **gate SPEC**: cada carpeta modificada en `work/features/` debe tener CP0–CP5 y pasar `--strict`;
- gates de código declarados en `verification:` y `<nombre>_verification`, si el perfil está disponible.

Si `work/` ya estaba ignorado por una instalación anterior, elimina únicamente la línea exacta `work/` de `.gitignore` antes de agregar los expedientes.

El template de producto usa `ubuntu-latest`. Los scripts aceptan overrides Windows/Unix,
pero el equipo debe agregar runners `windows-latest` o `macos-latest` a su CI cuando el
producto requiera validación nativa en esos sistemas. El CI del paquete sí prueba los
scripts Bash en Ubuntu/macOS y los `.ps1` en Windows.

## 7. Herramientas operativas

| Herramienta instalada | Para qué |
|---|---|
| `.softlab/install/bootstrap-project.*` | Generar `project-profile.local.yml` (wizard / flags). |
| `.softlab/install/verify-governance.* --profile <p>` | Validar que cada capa activa tenga layer-pack y runtime. |
| `.softlab/install/verify-governance.* --feature <dir>` | Validar artefactos CP0-CP5 de una iniciativa. |
| `.softlab/install/verify-openapi.* <cp2-spec> <openapi>` | En CP4: comprobar que OpenAPI cubre los endpoints del spec. |
| `.softlab/install/build-features-dashboard.*` | Generar `work/features-status.html` con el avance CP0-CP5. |
| `.softlab/install/verify-governance.* --feature <dir> --strict` | Validar que el spec tenga requisitos y criterios, no solo archivos. |
| `.softlab/install/run-quality-gates.*` | Correr bloques `verification:` y `<nombre>_verification`, con overrides Windows/Unix. |
| `.softlab/install/scaffold-feature.*` | Crear una iniciativa en `work/features/`. |
| `.softlab/install/scaffold-ai-spec.*` | Crear un cambio ligero en `ai-specs/changes/` de la raíz del producto. |
| `.softlab/install/scaffold-layer.*` | Crear una nueva capa genérica. |

## 8. Desinstalar

La vía más segura es revertir el commit que instaló el ecosistema:

```bash
git revert <commit-de-instalacion>
```

Si todavía no existe ese commit:

1. Revisa `git status --short`.
2. Elimina `.softlab/`.
3. Elimina solo los adaptadores que el instalador creó; no borres directorios compartidos completos.
4. Si `AGENTS.md`, `CLAUDE.md` o `GEMINI.md` ya existían, quita únicamente la sección “Softlab (gobernanza instalada)”.
5. Edita `.gitignore` y retira solo las líneas agregadas por el instalador.
6. Revisa `.claude/settings.json`; si era preexistente, retira únicamente los hooks del ecosistema.

Conserva `work/features/` si necesitas la memoria y trazabilidad de las iniciativas.

## Resumen

```text
install-into-project --with-ci  ->  bootstrap-project (o editar perfil)  ->  verify --profile
   ->  install-hooks (gates en pre-commit)  ->  abrir en tu IDE/agente (AGENTS.md + adaptador;
   Claude Code: reiniciar sesión y /onboarding)  ->  scaffold-feature o /feature  ->  CP0-CP5
   ->  /trust5 + verify-openapi (CP4)  ->  build-features-dashboard (estado)
```
