# Quick Start — Arrancar con el Softlab

> Revisión: 2026-12-02 · Softlab 1.0.0

Guía práctica para empezar a usar el marco **hoy**. Comandos Windows (PowerShell 7,
`pwsh`) primero; equivalentes Bash para macOS/Linux al final.

Tiempo estimado: **30-45 min** hasta tu primera feature en CP0.

---

## Escenario A — Instalarlo en tu proyecto real (recomendado)

Tienes un repo de producto (API, web, app movil…) y quieres trabajar con SDD + IA dentro de el.

### Paso 1 — Verificar el paquete (1 min)

Desde la carpeta donde tengas el paquete del ecosistema:

```powershell
pwsh -File install/verify-governance.ps1
pwsh -File install/verify-neutral-package.ps1
```

Ambos deben terminar en `OK`.

### Paso 2 — Instalar en tu repo (2 min)

```powershell
pwsh -File install/install-into-project.ps1 -Target "D:\ruta\a\tu-proyecto" -WithCi
```

Esto en tu repo:

- crea `.softlab/` con gobierno, plantillas, capas, ejemplos y scripts;
- copia adaptadores de IA al raiz (`AGENTS.md`, `CLAUDE.md`, `.github/copilot-instructions.md`, `.cursorrules`, `.windsurfrules`, `.clinerules`, `.continue/`, `.aider.conf.yml`, `.cursor/`);
- crea el perfil local listo para llenar;
- al reinstalar o actualizar, conserva intacto el perfil local ya configurado;
- agrega a `.gitignore` solo el perfil local y settings locales; `work/features/` y
  `ai-specs/changes/` quedan versionables en la raíz del producto;
- con `-WithCi`: workflow de gates para PRs (`.github/workflows/softlab-gates.yml`).

El perfil local se ignora porque puede contener rutas propias de cada maquina. Si el
workflow ejecutará gates de código, provisiona en CI una copia equivalente sin secretos
o versiona un perfil dedicado al runner.

### Paso 3 — Declarar TU stack (5-10 min)

Edita `.softlab/team-bootstrap/project-profile.local.yml` en tu repo:

```yaml
active_layers:        # las capas reales de tu producto
  - backend
  - frontend

runtime:              # tu tecnologia por capa (la que sea)
  backend: dotnet-core      # o node | python | go | java | ...
  frontend: blazor          # o nextjs | react | vue | angular | ...
  # maui: dotnet-maui       # si aplica
  # android: kotlin-compose # si aplica

verification:         # comandos de TU repo (CI los ejecuta)
  required_env: ""                # variables requeridas, separadas por coma
  required_tools: "dotnet"        # herramientas requeridas en PATH
  build_cmd: "dotnet build"     # o "npm run build" | "./gradlew assemble"
  test_cmd: "dotnet test"       # o "npm test" | "pytest -q"
  lint_cmd: ""                  # opcional
  secret_scan_cmd: ""           # opcional
  openapi: ""                   # ruta a tu OpenAPI si quieres validar contrato en CP4
```

Si Windows y macOS/Linux requieren sintaxis distinta, declara `build_cmd_unix` /
`build_cmd_windows` (igual para test, lint, scan y OpenAPI). En un multi-repo agrega
bloques `<nombre>_verification`. Detalle:
`.softlab/docs/verification-gates.md`.

> Alternativa: wizard interactivo `.softlab/install/bootstrap-project.ps1` (pregunta capas, runtime, build/test).

En macOS/Linux también puedes generar el perfil con el wizard Bash —compatible con el
Bash 3.2 incluido en macOS—:

```bash
.softlab/install/bootstrap-project.sh --name "Mi Proyecto" \
  --layers backend,frontend \
  --runtime backend=dotnet-core --runtime frontend=nextjs
```

Valida el perfil:

```powershell
pwsh -File .softlab/install/verify-governance.ps1 -RootDir .softlab -ProfileFile .softlab/team-bootstrap/project-profile.local.yml
```

### Paso 4 — Abrir en tu IDE o copilot (1 min)

Abre tu repo en el IDE/agente que uses: Copilot, Antigravity, VS Code, Visual Studio, JetBrains, Cursor, Continue, Cline, Aider u otro. Automaticamente tendras:

- **`AGENTS.md`** — la IA lee las reglas del marco al arrancar.
- **Adaptadores por herramienta** — `CLAUDE.md`, `.github/copilot-instructions.md`, `.cursorrules`, `.windsurfrules`, `.clinerules`, `.continue/rules/`, `.aider.conf.yml`, etc.
- **Claude Code** — `.claude/` con subagentes, skills (`/feature`, `/intake`, `/spec`, `/adr`, `/trust5`, `/onboarding`), rules y hooks de gobernanza. Reinicia la sesion tras instalar y corre `/onboarding`. Para modificar agentes/skills: edita `.softlab/{agents,skills,rules}-neutral/` y regenera con `.softlab/install/build-adapters.*`.
- **Codex** — lee `AGENTS.md` de forma nativa; los prompts generados en `.softlab/adapters/out/codex-prompts/` sirven como flujos reutilizables o bloques para pegar en la conversación.
- **Cursor opcional** — `.cursor/rules/` y `.cursor/agents/` si trabajas con Cursor.
- **Fallback universal** — `.softlab/prompts/neutral-agent-contract.md` para cualquier IA sin adaptador dedicado.

### Paso 5 — Primera feature SDD (10-20 min para CP0-CP1)

```powershell
pwsh -File .softlab/install/scaffold-feature.ps1 -Slug mi-primera-feature
```

Crea `work/features/<fecha>-mi-primera-feature/` con los 6 artefactos + decision log + risk register.

Recorre los checkpoints (puedes pedirle a la IA que te guie en cada uno):

| Checkpoint | Que haces | Gate para avanzar |
|---|---|---|
| **CP0** intake | Contexto, fuentes, no-goals | Accountable definido |
| **CP1** SRS | Problema, necesidades (NEED-), riesgos | Aprobacion humana |
| **CP2** SPEC | REQ- y NFR-, seguridad, criterios de aceptacion | SPEC aprobada — **frontera: no codigo antes de esto** |
| **CP3** plan | Tareas por capa, contratos, **Repo Paths** | Contratos versionados |
| — | **Implementar con IA** (lee spec + runtime + reglas de capa) | — |
| **CP4** validacion | Pruebas, security review, TRUST 5 | Decision de avance |
| **CP5** cierre | Memoria, aprendizajes | — |

Prompt sugerido para arrancar con cualquier IA:

```text
Lee AGENTS.md y .softlab/team-bootstrap/project-profile.local.yml.
Vamos a llenar el CP0 de work/features/<fecha>-mi-primera-feature/.
Contexto: <pega aqui tu problema/ticket>.
No propongas implementacion todavia; solo intake.
```

### Paso 6 — Validar y operar

```powershell
# Validar artefactos de la feature (con lint de contenido)
pwsh -File .softlab/install/verify-governance.ps1 -RootDir .softlab -FeatureDir "work/features/<carpeta>" -Strict

# Correr build/test/lint declarados en el perfil
pwsh -File .softlab/install/run-quality-gates.ps1 -Profile .softlab/team-bootstrap/project-profile.local.yml -RootDir .

# Dashboard de avance de todas las features
pwsh -File .softlab/install/build-features-dashboard.ps1
# -> abre work/features-status.html
```

El CI (si instalaste `-WithCi`) hace esto solo en cada PR: gobierno presente, perfil valido, SPEC con sustancia en features tocadas, y tus comandos de build/test.

---

## Escenario B — Cambio pequeno (modo ai-specs)

Para un ajuste acotado (un endpoint, un bugfix con contrato claro) sin los 6 checkpoints:

```powershell
pwsh -File .softlab/install/scaffold-ai-spec.ps1 -Name mi-cambio
```

Pipeline: `proposal -> spec -> design (con Repo Paths) -> tasks -> verification-summary`.
El resultado se crea en `ai-specs/changes/mi-cambio` de la raíz del producto, no dentro
de `.softlab/`.
Cuándo usar cada modo: `.softlab/docs/cp0-cp5-vs-ai-specs.md`.

---

## Escenario C — Solo explorar el paquete

```powershell
# Abrir onboarding visual
pwsh -File install/open-onboarding.ps1

# Ver un ejemplo resuelto completo (elige el de capas parecidas a las tuyas)
# backend+frontend:      examples/feature-notification-preferences/
# backend+maui:          examples/feature-work-order-sync/
# backend+frontend+maui: examples/feature-shift-handover/
# poligloto C#+Python:   examples/feature-inventory-forecast/
```

---

## Lectura minima (en orden)

1. `docs/spec-driven-development.md` — que es SDD aqui (5 min)
2. `core/feature-lifecycle.md` — los 6 checkpoints (5 min)
3. `core/trust5-checklist.md` — el gate de toda entrega (2 min)
4. El ejemplo de `examples/` que coincida con tus capas (10 min)

## Referencias al profundizar

| Tema | Doc |
|---|---|
| Adopcion detallada en repo existente | `docs/install-existing-project.md` |
| Comandos build/test por stack | `docs/verification-gates.md` |
| CP0-CP5 vs ai-specs | `docs/cp0-cp5-vs-ai-specs.md` |
| Validar TRUST 5 | `docs/how-to-validate-trust5.md` |
| Skills de IA opcionales (Graphify, Engram, Caveman) | `docs/optional-ai-tooling.md` |
| Crear una capa nueva | `docs/how-to-create-layer-pack.md` |

---

## Equivalentes bash (macOS / Linux)

```bash
./install/verify-governance.sh
./install/install-into-project.sh /ruta/a/tu-proyecto --with-ci
.softlab/install/bootstrap-project.sh
.softlab/install/scaffold-feature.sh mi-primera-feature
.softlab/install/verify-governance.sh .softlab --feature "work/features/<carpeta>" --strict
.softlab/install/run-quality-gates.sh .softlab/team-bootstrap/project-profile.local.yml .
.softlab/install/build-features-dashboard.sh
```

---

## Errores comunes

| Sintoma | Causa | Fix |
|---|---|---|
| CI omite build/test con aviso | `verification:` vacio en el perfil | Declara `build_cmd` y `test_cmd` |
| `Perfil: capa activa 'X' sin runtime` | Falta `runtime.X` en el perfil | Agrega la entrada en `runtime:` |
| `Strict: cp2-spec sin requisitos` | SPEC sin `REQ-...` | Llena la seccion Requirements antes del PR |
| La IA propone endpoints inventados | No leyo la SPEC | Pidele leer `cp2-spec.md` primero; el contrato es la frontera |
