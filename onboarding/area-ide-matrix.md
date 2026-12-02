# Matriz De Onboarding Por Area E IDE

> Revisión: 2026-07-27 · Ningún IDE o copilot es obligatorio.

> Fuente canonica de areas e IDEs: `tooling-registry.yml`. Esta tabla y `OPEN_ME_FIRST.html` /
> `install/start-onboarding.*` reflejan ese registro; al agregar un area/IDE, editalo alli primero.

Las rutas de la tabla son relativas al paquete. En un producto instalado, antepone
`.softlab/` a las rutas de gobierno.

## Areas

| Area | Leer primero | Agentes sugeridos | Salida inicial |
|---|---|---|---|
| Producto | `core/feature-lifecycle.md`, `docs/harness-flow.md` | `product-manager`, `hermes-feature-orchestrator` | historia enriquecida (`/enrich`): valor, alcance y criterios |
| Backend | `layer-packs/backend/QUICKSTART.md` | `backend-api-expert`, `data-schema-expert` | contrato API/datos |
| Frontend | `layer-packs/frontend/QUICKSTART.md` | `frontend-ui-specialist`, `qa-test-strategist` | estados UI y criterios visuales |
| Android | `layer-packs/android/QUICKSTART.md` | `mobile-architect`, `android-architect`, `sync` | use cases, persistencia y pruebas |
| iOS | `layer-packs/ios/QUICKSTART.md` | `mobile-architect`, `sync`, `security` | use cases, modelo local y pruebas |
| MAUI | `layer-packs/maui/QUICKSTART.md` | `mobile-architect`, `maui-app-specialist` | adapters y contrato multiplataforma |
| QA | `core/trust5-checklist.md`, `docs/harness-flow.md` | `qa-test-strategist`, `finding-verifier` | plan de pruebas (`/test-plan`) y validacion (`/qa-validate`) |
| Seguridad | `agents-neutral/security.md` | `security` | riesgos y mitigaciones |
| DevOps | `layer-packs/infra/QUICKSTART.md`, `INSTALL_ECOSYSTEM.md` | `devops-release` | modulo IaC, runbook y validaciones |
| Datos | `layer-packs/data/QUICKSTART.md`, `database-context/data-model-template.md` | `data-schema-expert` | contrato de dataset y matriz de datos |
| Documentacion tecnica | `docs/how-to-start-a-feature.md` | `tech-writer` | wiki, runbook y memoria |
| Liderazgo tecnico | `core/governance.md` | `hermes-orchestrator`, `solution-architect` | estado, decisiones y bloqueos |

## IDEs Y Copilots

| IDE/Copilot | Uso recomendado |
|---|---|
| Cursor | Abrir carpeta completa, leer `README.md`, `START_HERE.md` y layer pack. |
| Antigravity | Trabajar en modo agentic: onboarding, spec, plan, evidencia. |
| VS Code | Usar terminal integrada: `./install/start-onboarding.sh` (macOS/Linux) o `pwsh -File ./install/start-onboarding.ps1` (PowerShell 7). |
| Android Studio | Enfocar `layer-packs/android/` y contexto de datos. |
| Visual Studio | Enfocar MAUI/backend segun solucion. |
| JetBrains | Usar como workspace de conocimiento y tareas por capa. |
| Claude Code | Lee `CLAUDE.md` (derivado de `AGENTS.md`) y opera CP0-CP5. |
| Codex | Lee `AGENTS.md` de forma nativa; los prompts generados son flujos reutilizables. |
| GitHub Copilot | Lee `.github/copilot-instructions.md`; usar `prompts/neutral-agent-contract.md`. |
| Gemini CLI | Lee `GEMINI.md`; cargar README/START_HERE y pedir ruta por area. |
| Windsurf | Lee `.windsurfrules`; mantener cambios acotados por capa y evidencia. |
| Cline | Lee `.clinerules` y `AGENTS.md`; trabaja desde SPEC/CP3 antes de editar. |
| Continue | Lee `.continue/rules/softlab.md`; usa `AGENTS.md` como fuente de verdad. |
| Aider | Lee `.aider.conf.yml`; limita cambios a los Repo Paths acordados en CP3. |
| Otro | Usa `prompts/neutral-agent-contract.md` y apunta a `AGENTS.md`. |

> Todos los adaptadores derivan de `AGENTS.md` (fuente de verdad). Mapa completo en `adapters/README.md`.
