# Referencia completa del harness

> **Revisión:** 2026-10-14 · **Versión del paquete:** 1.0.0 (+ Unreleased) ·
> Instalación: [installation-guide.md](installation-guide.md) · Presentación de uso:
> [how-to-use-presentation.html](how-to-use-presentation.html) · Índice:
> [README.md](README.md)

Inventario de todo lo que trae el harness: qué es cada pieza, dónde vive y cómo se usa.
En un producto instalado, antepone `.softlab/` a las rutas de gobierno (`install/`,
`templates/`, `core/`, `docs/`, `*-neutral/`); `work/` y `ai-specs/changes/` viven en la
raíz del producto.

## Contenido

1. [Qué es](#1-qué-es)
2. [Mapa del repositorio](#2-mapa-del-repositorio)
3. [Carriles de trabajo](#3-carriles-de-trabajo)
4. [Flujo de punta a punta](#4-flujo-de-punta-a-punta)
5. [Skills](#5-skills)
6. [Subagentes](#6-subagentes)
7. [Reglas](#7-reglas)
8. [Scripts de `install/`](#8-scripts-de-install)
9. [Plantillas](#9-plantillas)
10. [Gates y verificaciones](#10-gates-y-verificaciones)
11. [Hooks de Claude Code](#11-hooks-de-claude-code)
12. [Adaptadores por herramienta](#12-adaptadores-por-herramienta)
13. [Pruebas del harness y CI](#13-pruebas-del-harness-y-ci)
14. [Dashboards y material visual](#14-dashboards-y-material-visual)
15. [Mantener el harness](#15-mantener-el-harness)
16. [Glosario mínimo](#16-glosario-mínimo)

---

## 1. Qué es

Un harness **genérico** de desarrollo y QA con IA, basado en el Softlab
(desarrollo guiado por especificación, checkpoints CP0-CP5 y gate TRUST 5). Funciona en
Windows y macOS, con cualquier stack y con cualquier herramienta de IA que lea
`AGENTS.md`. No contiene código, datos ni nombres de ningún producto o cliente.

Principios:

- **Saber qué se construye antes del código:** historia LISTA (Contrato) o sección
  `## Claridad` (FTD).
- **Tests primero:** evidencia RED -> GREEN registrada en el documento.
- **Evidencia en archivos, no en el chat.**
- **TRUST 5 antes de cerrar** (Tested, Readable, Unified, Secured, Trackable).
- **Privacy by default:** sin secretos, datos reales ni nombres de clientes.

## 2. Mapa del repositorio

| Ruta | Contenido |
|---|---|
| `AGENTS.md` | Fuente de verdad para cualquier agente; incluye el bloque generado `softlab:workflow` |
| `CLAUDE.md`, `GEMINI.md`, `.cursorrules`, `.windsurfrules`, `.clinerules`, `.continue/`, `.github/copilot-instructions.md`, `.aider.conf.yml` | Adaptadores delgados por herramienta |
| `OPEN_ME_FIRST.html`, `OPEN_ONBOARDING.command`, `OPEN_ONBOARDING.cmd` | Onboarding visual (doble clic en macOS / Windows) |
| `core/` | Metodología: principios, ciclo CP0-CP5, DoR/DoD, TRUST 5, glosario |
| `docs/` | Manuales (índice en `docs/README.md`) |
| `templates/` | Plantillas de expedientes (ver §9) |
| `install/` | Scripts `.sh` y `.ps1` equivalentes (ver §8) y hooks de Claude Code |
| `skills-neutral/` | Fuente de las skills (ver §5) |
| `agents-neutral/` | Fuente de los subagentes (ver §6) |
| `rules-neutral/` | Fuente de las reglas (ver §7) |
| `.claude/` | Agentes, skills y rules **generados** + `settings.json` con hooks |
| `adapters/` | Registro de adaptadores y salidas generadas (`adapters/out/codex-prompts/`) |
| `layer-packs/` | Capas genéricas: `backend`, `frontend`, `android`, `ios`, `maui`, `data`, `infra` y `_template` |
| `team-bootstrap/` | Perfil del proyecto y ejemplos (`project-profile.local.example*.yml`) |
| `onboarding/` | Playbook, matriz área/IDE y registro de herramientas |
| `prompts/` | Contratos paste-anywhere para IAs sin adaptador |
| `examples/` | Ejemplos ficticios resueltos (CP0-CP5, ai-specs, FTD) y `stack-guides/` |
| `ai-specs/` | Plantilla `_template/` para cambios acotados con contrato |
| `database-context/` | Política de contexto de datos (sin datos reales) |
| `dashboards/` | HTML de flujo, diagrama, ejemplo CP0-CP5, enriquecimiento y entrenamiento |
| `tests/` | Regresiones del harness (ver §13) |
| `.github/workflows/` | CI del harness en Windows y macOS |
| `CHANGELOG.md`, `VERSION`, `MANIFEST.txt` | Versionado y lista de archivos del paquete |

## 3. Carriles de trabajo

Cada petición toma un carril y el agente lo declara en una línea. Guía:
[work-lanes.md](work-lanes.md).

| Carril | Cuándo | Artefacto | Requisito antes del código |
|---|---|---|---|
| Respuesta | Explicar, comparar, auditar, revisar | Ninguno (solo lectura) | — |
| Descubrimiento | Enriquecer y estimar para cotizar, sin desarrollar | `work/stories/<fecha>-<slug>.md` | No hay código |
| FTD | Bug, ajuste o historia pequeña en una capa, sin contrato nuevo | `work/features/<fecha>-<slug>/ftd.md` | `## Claridad` sin preguntas abiertas |
| Contrato · ai-specs | Cambio acotado con contrato claro | `ai-specs/changes/<cambio>/` | Historia LISTA |
| Contrato · CP0-CP5 | Multi-capa, datos, auth o más de 2 días | `work/features/<fecha>-<slug>/cp0..cp5` | Historia LISTA |

Un FTD escala a Contrato si toca más de una capa, crea o cambia un contrato, cambia el
esquema de datos, toca auth o datos sensibles, agrega una dependencia, requiere un ADR o
supera 2 días.

## 4. Flujo de punta a punta

```text
solicitud rapida -----------------------------> /ftd (Claridad) -> TDD -> /qa-validate -> /trust5
historia -> /enrich -> PO aprueba -> LISTA -> /test-plan -> /feature o ai-specs -> TDD
         -> /qa-validate (incl. UAT) -> /document -> /trust5
              \-> /estimate (Descubrimiento: cotizar sin desarrollar)
```

Detalle por paso: [harness-flow.md](harness-flow.md). Ciclo CP0-CP5:
`core/feature-lifecycle.md` y [how-to-run-cp0-cp5.md](how-to-run-cp0-cp5.md).

| Checkpoint | Artefacto | Pregunta que responde |
|---|---|---|
| CP0 Intake | `cp0-intake.md` | ¿Qué problema y para quién? ¿Qué historia lo respalda? |
| CP1 Requisitos | `cp1-srs.md` | ¿Qué requisitos, reglas y riesgos hay? |
| CP2 Spec | `cp2-spec.md` | ¿Cuál es el contrato (requisitos, AC, API)? |
| CP3 Plan | `cp3-implementation-plan.md` | ¿Qué tareas por capa, en pares test/impl, en qué rutas? |
| CP4 Validation | `cp4-validation.md` | ¿Qué evidencia RED/GREEN y QA lo prueba? |
| CP5 Closure | `cp5-closure.md` | ¿TRUST 5 cumplido, qué se aprendió? |

## 5. Skills

Fuente en `skills-neutral/<nombre>.md`. En Claude Code se invocan como `/<nombre>`; en
Codex están en `adapters/out/codex-prompts/`; en cualquier otra IA, pega el cuerpo del
archivo.

| Skill | Para qué | Salida principal |
|---|---|---|
| `/onboarding` | Ubicar área, herramienta y objetivo; recomendar ruta de lectura | Ruta recomendada |
| `/enrich` | Expediente de historia: preguntas por categoría con recomendación, diseño, AC, escenarios (UAT), datos simulados y aprobación del PO | `work/stories/<fecha>-<slug>.md` |
| `/estimate` | Estimación para cotizar con horas asistidas por IA: PERT por actividad y rol, contingencia, supuestos, exclusiones | Sección de estimación del expediente |
| `/test-plan` | Matriz trazable requisito/AC -> caso -> nivel, con casos positivos, negativos, borde y regresión | `test-plan.md` |
| `/ftd` | Cambio acotado en un solo documento con Claridad, alcance, checklist test-first y evidencia | `ftd.md` |
| `/feature` | Ciclo CP0-CP5 completo con aprobaciones y cierre | `cp0..cp5` |
| `/intake` | Capturar una necesidad nueva (CP0) | `cp0-intake.md` |
| `/spec` | Crear o revisar la SPEC (CP2) | `cp2-spec.md` |
| `/adr` | Documentar una decisión técnica relevante | ADR |
| `/ui-from-design` | Diseño aprobado -> UI con gate de design system, estados y accesibilidad | Código de UI + mapeo |
| `/qa-validate` | Validación QA en vivo, solo evidencia o UAT; dashboard y decisión de cierre | `cp4-validation.md`, `evidence/`, `qa-dashboard.html` |
| `/document` | Documentación desde la historia aprobada y lo construido | Guía de usuario, notas de versión, API, runbook |
| `/trust5` | Gate TRUST 5 con evidencia ejecutada (corre aislado) | Checklist con resultados |

## 6. Subagentes

Fuente en `agents-neutral/`; generados en `.claude/agents/` (Cursor: `.cursor/agents/`).

| Subagente | Especialidad |
|---|---|
| `hermes-orchestrator` | Coordina trabajo entre áreas, enruta a especialistas y mantiene TRUST 5 visible |
| `hermes-feature-orchestrator` | Lleva una feature de intake a cierre por CP0-CP5 con aprobaciones humanas |
| `product-manager` | Convierte necesidades en specs, resultados, métricas y criterios de aceptación |
| `solution-architect` | Límites de arquitectura, ADRs, trade-offs entre capas e integración |
| `backend-api-expert` | Contratos de API, modelo de errores, versionado y observabilidad |
| `frontend-ui-specialist` | Estados de UI, componentes, accesibilidad y responsive |
| `mobile-architect` | Móvil nativo y multiplataforma: capas, TDD, persistencia, offline/sync, seguridad |
| `android-architect` | Kotlin, Compose y Clean Architecture |
| `maui-app-specialist` | .NET MAUI con MVVM, adaptadores de plataforma y almacenamiento local |
| `data-schema-expert` | Esquemas, persistencia local, riesgo de migración y trazabilidad |
| `sync` | Sincronización, reintentos, conflictos, idempotencia y recuperación |
| `qa-test-strategist` | Estrategia QA, AC, pruebas de caracterización y regresión |
| `security` | Privacidad, secretos, logs, transporte, modelado de amenazas |
| `devops-release` | Validación de paquete, CI/CD, integridad de artefactos y rollback |
| `tech-writer` | Wiki, onboarding, runbooks y registro de decisiones |
| `finding-verifier` | Verifica adversarialmente un hallazgo de revisión antes de bloquear una entrega |

## 7. Reglas

Fuente en `rules-neutral/`. Las reglas sin `paths:` están **siempre activas** y se copian
como bloque `softlab:workflow` a todos los adaptadores; las que tienen `paths:` aplican al
tocar esas rutas.

| Regla | Alcance | Resumen |
|---|---|---|
| `governance.md` | Siempre | Contrato antes de código, ADR, TRUST 5, privacy by default, idioma |
| `workflow-lanes.md` | Siempre | Carriles y criterios de escalamiento |
| `workflow-ready.md` | Siempre | Historia LISTA (Contrato) o `## Claridad` (FTD) antes del código |
| `workflow-tdd.md` | Siempre | Pares `Txx-test`/`Txx-impl`, evidencia RED -> GREEN, excepciones declaradas |
| `adapters.md` | Al tocar fuentes neutrales (`*-neutral/`) | Lo generado no se edita a mano |
| `database.md` | Al tocar `database-context/` | Política de contexto de datos sanitizado |

## 8. Scripts de `install/`

Cada script tiene versión `.sh` (Bash 3.2+, macOS/Linux/Git Bash) y `.ps1`
(PowerShell 7; los de verificación también corren en Windows PowerShell 5.1).

### Instalación y configuración

| Script | Bash | PowerShell | Qué hace |
|---|---|---|---|
| `install-into-project` | `<repo> [--with-ci] [--hermes [--hermes-context <modo>] \| --no-hermes]` | `-Target <repo> [-WithCi] [-Hermes [-HermesContext <modo>] \| -NoHermes]` | Instala el marco en un producto |
| `bootstrap-project` | `--name --layers a,b --runtime capa=stack [--ci] [--out]` | `-Name -Layers -Runtime @{} [-Ci] [-Out]` | Genera el perfil local (wizard) |
| `install-hooks` | sin argumentos | sin argumentos | Pre-commit con los 3 gates |
| `start-onboarding` | interactivo | interactivo | Onboarding CLI; genera `onboarding/generated/` |
| `open-onboarding` | sin argumentos | sin argumentos | Abre `OPEN_ME_FIRST.html` |
| `copy-neutral-prompts` | `[destino]` | `-TargetDir` | Copia los prompts neutrales |
| `rebrand` | `"<Nuevo Nombre>"` | `-NewName` | Cambia el nombre visible del marco |

### Trabajo diario

| Script | Bash | PowerShell | Qué hace |
|---|---|---|---|
| `scaffold-feature` | `[--ftd \| --story] <slug> [yyyy-mm-dd]` | `-Slug [-Ftd \| -Story] [-Date]` | Crea historia, FTD o feature CP0-CP5 |
| `scaffold-ai-spec` | `<change-name>` | `-Name` | Crea un cambio en `ai-specs/changes/` |
| `scaffold-layer` | `<nombre> <runtime>` | `-Name -Runtime` | Crea una capa nueva desde `_template` |
| `verify-story` | `<historia.md>` | `-StoryFile` | Gate de historia LISTA |
| `run-quality-gates` | `[PROFILE] [ROOT_DIR]` | `-Profile -RootDir` | Corre `verification:` y `<nombre>_verification:` |
| `verify-openapi` | `<cp2-spec.md> <openapi>` | `-Spec -OpenApi` | OpenAPI cubre los endpoints de la SPEC (CP4) |
| `build-features-dashboard` | `[ROOT_DIR] [--out <html>]` | `-RootDir -Out` | Dashboard de avance CP0-CP5 |

### Gobierno y empaquetado

| Script | Bash | PowerShell | Qué hace |
|---|---|---|---|
| `verify-neutral-package` | `[ROOT] [BLOCKLIST] [ALLOWLIST]` | `-RootDir -BlocklistFile -AllowlistFile` | Sin binarios/SQL ni términos bloqueados; estructura mínima |
| `verify-governance` | `[ROOT] [--profile <p>] [--feature <dir>] [--changed-since <ref>] [--strict]` | `-RootDir -ProfileFile -FeatureDir -ChangedSince -Strict` | Metodología completa, perfil, features y anti-drift |
| `build-adapters` | `[--check]` | `[-Check]` | Genera `.claude/`, prompts de Codex y bloques `softlab:workflow` |
| `package-bundle` | `[YYYY-MM-DD]` | `-DateStamp` | Zip + sha256 en `dist/` desde HEAD, validado |

### Hermes

| Script | Bash | PowerShell | Qué hace |
|---|---|---|---|
| `setup-hermes` | `[--url <u> --token-stdin] [--check] [--remove]` | `-Url -TokenFromStdin -Check -Remove` | Configura o rota credenciales por usuario |
| `configure-knowledge` | `<perfil> --hermes [--context <modo>] \| --no-hermes` | `-ProfileFile -Hermes -Context \| -NoHermes` | Bloque `knowledge:` del perfil |
| `hermes-enrich` | `--title --description --out [--repo]... [--dry-run] \| --check` | `-Title -Description -Out [-Repo] [-DryRun] \| -Check` | Cliente de `/v1/enrich-user-story` |

Códigos de salida de `hermes-enrich`: `0` ok, `2` uso, `3` configuración, `4`
autenticación, `5` red o timeout, `6` otro HTTP, `7` respuesta inválida.

## 9. Plantillas

| Plantilla | Uso |
|---|---|
| `story-enrichment-template.md` | Expediente de historia (`/enrich`, `/estimate`) |
| `ftd-template.md` | Documento FTD |
| `intake-template.md` | CP0 |
| `spec-template.md` / `srs-template.md` | CP2 |
| `implementation-plan-template.md` | CP3 |
| `test-plan-template.md` | Plan de pruebas (`/test-plan`) |
| `validation-report-template.md` | CP4 y QA (`/qa-validate`) |
| `closure-template.md` | CP5 |
| `adr-template.md` / `business-adr-template.md` | Decisiones técnicas / de negocio |
| `decision-log-template.md` | Registro de decisiones |
| `risk-register-template.md`, `raci-template.md`, `threat-model-template.md` | Riesgos, responsabilidades y amenazas |
| `postmortem-template.md` | Incidentes |
| `layer-profile-template.yml`, `stack-guide-template.md` | Nuevas capas y guías de stack |
| `package-validation-template.md` | Validación del paquete |

## 10. Gates y verificaciones

| Gate | Exige | Dónde |
|---|---|---|
| `verify-neutral-package` | Sin `.pdf/.docx/.pptx/.zip/.sql` (salvo allowlist), sin términos de la blocklist externa, estructura mínima | Local, pre-commit, CI |
| `verify-governance` | Documentos, plantillas, skills y capas requeridas; adapters sin drift | Local, pre-commit, CI |
| `verify-governance --feature <dir>` | FTD: secciones obligatorias. CP0-CP5: los seis artefactos | Local |
| `... --strict` | Además: filas RED y GREEN (o `Excepcion TDD`), `## Claridad` en FTD, historia LISTA en Contrato | Local, CI del producto |
| `... --changed-since origin/<base> --strict` | Lo mismo, solo para las features que toca el PR | CI del producto |
| `verify-story` | Historia LISTA: AC, escenarios, datos y aprobación citable del PO | Antes del código |
| `build-adapters --check` | Lo generado coincide con las fuentes | Local, pre-commit, CI |
| `run-quality-gates` | Build/test/lint de tu stack | Local, CI del producto |
| `/trust5` | Checklist con evidencia ejecutada | Agente |

Detalle: [verification-gates.md](verification-gates.md),
[how-to-validate-trust5.md](how-to-validate-trust5.md),
[story-readiness.md](story-readiness.md).

## 11. Hooks de Claude Code

Registrados en `.claude/settings.json`, se ejecutan vía
`install/hooks/claude/run-hook.sh`, que usa la versión `.ps1` si hay PowerShell y, si no,
la equivalente en bash + perl (paridad probada en `tests/hooks/`).

| Hook | Evento | Qué hace |
|---|---|---|
| `pretooluse-guard` | Antes de Edit/Write | Bloquea editar `.claude/{agents,skills,rules}` a mano y escribir secretos |
| `pretooluse-bash-guard` | Antes de Bash/PowerShell | Pide confirmación (no bloquea) ante comandos irreversibles: `git push --force`, `reset --hard`, `clean -f`, `checkout .`, `--no-verify`, `branch -D`, `rm -rf` sobre raíz/home/proyecto, `curl\|bash`, SQL destructivo vía cliente de BD. Apagado: `SOFTLAB_BASH_GUARD=off` |
| `posttooluse-remind` | Después de Edit/Write | Recuerda regenerar adapters al tocar fuentes neutrales |
| `stop-gate` | Al cerrar el turno | Corre neutralidad y anti-drift |

Detalle del guard de comandos (reglas, cómo decide, cómo apagarlo y límites):
[command-guard.md](command-guard.md).

## 12. Adaptadores por herramienta

| Herramienta | Archivo | Generado |
|---|---|---|
| Claude Code | `CLAUDE.md`, `.claude/` | `.claude/{agents,skills,rules}` sí |
| Codex / Aider / genéricos | `AGENTS.md`, `adapters/out/codex-prompts/`, `.aider.conf.yml` | Bloque y prompts sí |
| Cursor | `.cursorrules`, `.cursor/rules/`, `.cursor/agents/` | Solo bloque y `softlab-workflow.mdc` |
| GitHub Copilot | `.github/copilot-instructions.md` | Bloque |
| Gemini CLI | `GEMINI.md` | Bloque |
| Windsurf / Cline / Continue | `.windsurfrules` / `.clinerules` / `.continue/rules/softlab.md` | Bloque |
| Cualquier otra | `prompts/neutral-agent-contract.md` | — |

Registro: `adapters/registry.yml` y `onboarding/tooling-registry.yml`.

## 13. Pruebas del harness y CI

| Suite | Cubre |
|---|---|
| `tests/harness/test-harness.sh` | Genericidad (blocklist en SHA-256), skills generadas y rutas citadas, onboarding, lanzadores, bundle |
| `tests/workflow/test-lanes-tdd.sh` | Carriles, TDD y bloques en todos los adaptadores |
| `tests/workflow/test-story-ready.sh` | Gate de historia LISTA (bash y PowerShell) |
| `tests/hooks/test-claude-hooks.sh` | Hooks de Claude Code con paridad bash+perl / PowerShell |
| `tests/hermes/test-hermes.sh` | Cliente y setup de Hermes contra un servidor simulado, sin red |
| `tests/install/test-install-into-project.{sh,ps1}` | Instalación, reinstalación y conservación del perfil |
| `tests/quality-gates/test-run-quality-gates.{sh,ps1}` | `run-quality-gates` con perfiles de prueba |

Si `pwsh` está en el `PATH` (o defines `PWSH=<ruta>`), las suites bash prueban también
las versiones `.ps1`. CI: `.github/workflows/governance-check.yml`.

## 14. Dashboards y material visual

| Archivo | Contenido |
|---|---|
| `OPEN_ME_FIRST.html` | Onboarding por área e IDE |
| `docs/how-to-use-presentation.html` | Presentación de uso del harness (flechas o clic para avanzar) |
| `dashboards/softlab-flow.html` | Flujo del ecosistema |
| `dashboards/softlab-diagram.html` (+ `.png`, `.svg`) | Diagrama de componentes |
| `dashboards/example-cp0-cp5.html` | Ejemplo de feature recorriendo CP0-CP5 |
| `dashboards/enrich-us.html` | Enriquecimiento de historias |
| `dashboards/ai-specs-action.html` | Flujo ai-specs |
| `dashboards/training-by-layer.html` | Entrenamiento por capa |
| `docs/ecosistema/softlab.{drawio,png,svg}` | Diagrama editable |

## 15. Mantener el harness

- **Cambiar una skill, agente o regla:** edita `skills-neutral/`, `agents-neutral/` o
  `rules-neutral/`, corre `install/build-adapters.*` y luego `--check`. Nunca edites
  `.claude/` ni el bloque `softlab:workflow` a mano.
- **Agregar una herramienta de IA:** regístrala en `onboarding/tooling-registry.yml` y
  `adapters/registry.yml` y sincroniza `OPEN_ME_FIRST.html` e `install/start-onboarding.*`.
- **Agregar una capa:** `install/scaffold-layer.* <nombre> <runtime>`; guía en
  [how-to-create-layer-pack.md](how-to-create-layer-pack.md).
- **Paridad de plataformas:** todo script nuevo tiene `.sh` y `.ps1`; agrega su prueba en
  `tests/`.
- **Genericidad:** nunca agregues nombres de productos o clientes. Para bloquear un término
  nuevo, agrega su hash SHA-256 en `tests/harness/test-harness.sh` (nunca el término) o
  úsalo en una blocklist externa `install/neutral-blocklist.txt` (ignorada por git).
- **Antes del commit:** `verify-neutral-package`, `verify-governance`,
  `build-adapters --check` y las suites de `tests/`. Registra el cambio en
  `CHANGELOG.md` y, si agregas archivos, en `MANIFEST.txt`.
- **Distribuir:** `install/package-bundle.*` genera `dist/softlab-bundle-<fecha>.zip`
  y su `.sha256` desde HEAD.

## 16. Glosario mínimo

| Término | Significado |
|---|---|
| SDD | Desarrollo guiado por especificación: el contrato se aprueba antes del código |
| CP0-CP5 | Checkpoints del ciclo de una feature, de intake a cierre |
| FTD | Fast-Track Development: carril para cambios acotados en un solo documento |
| Historia LISTA | Expediente con AC, escenarios, datos y aprobación citable del PO |
| RED -> GREEN | Evidencia de que la prueba falló antes y pasa después de implementar |
| TRUST 5 | Tested, Readable, Unified, Secured, Trackable |
| Adaptador | Archivo que traduce las reglas a una herramienta de IA concreta |
| Fuente neutral | Archivo en `*-neutral/` desde el que se genera lo específico de cada herramienta |

Glosario completo: `core/glossary.md`.
