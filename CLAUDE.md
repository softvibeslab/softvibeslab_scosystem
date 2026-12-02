# CLAUDE.md

Guia para Claude Code en este repositorio. Fuente de verdad: `AGENTS.md`; las reglas operativas viven en `.claude/rules/` (generadas desde `rules-neutral/`).

En un producto instalado, las rutas de gobierno (`core/`, `templates/`, `install/`,
`team-bootstrap/`) viven bajo `.softlab/`; `work/features/` y
`ai-specs/changes/` permanecen en la raiz del producto. No guardes documentación
concreta del producto dentro del marco.

## Primero: Onboarding

Al abrir este proyecto, corre el skill `/onboarding`: explica el Softlab, ubica area/herramienta/objetivo del usuario y recomienda ruta de lectura. No inicies implementacion sin eso.

## Skills Y Agentes

- Carriles: cada peticion es Respuesta, Descubrimiento (enriquecer y cotizar sin codigo), FTD (solicitud rapida: basta `## Claridad`) o Contrato (historia LISTA antes de codigo, `install/verify-story.*`). Regla `.claude/rules/workflow-lanes.md` y `.claude/rules/workflow-ready.md`, guia `docs/work-lanes.md`. Tests primero con evidencia RED -> GREEN (`.claude/rules/workflow-tdd.md`).
- Skills: `/enrich` (expediente de historia), `/estimate` (cotizacion), `/test-plan`, `/ftd` (cambio acotado, un solo documento), `/feature` (ciclo CP0-CP5 completo), `/intake`, `/spec`, `/adr`, `/ui-from-design`, `/qa-validate` (evidencia, UAT, dashboard y cierre), `/document`, `/trust5` (gate, corre aislado), `/onboarding`. Flujo: `docs/harness-flow.md`. Base de conocimiento opcional Hermes para `/enrich`: `docs/hermes-integration.md` (token solo en `~/.softlab/hermes.env`). **Conectar Hermes:** si alguien pregunta por Hermes o `/enrich` lo necesita y no esta configurado, pregunta si quiere usarlo; si dice que si, pide URL y token y guardalos con `install/setup-hermes.* --token-stdin` (paso 3 de `/enrich`). Nunca repitas el token.
- Subagentes especialistas en `.claude/agents/` (orquestadores, backend, frontend, QA, seguridad, etc.).
- Todo lo de `.claude/` es GENERADO desde `agents-neutral/`, `skills-neutral/` y `rules-neutral/` via `install/build-adapters.*` (regla completa en `.claude/rules/adapters.md`).

## Gates (no negociables)

Todo cambio pasa TRUST 5 (`/trust5`) antes de cerrar. Los hooks de este repo y el pre-commit corren `verify-neutral-package`, `verify-governance` y `build-adapters -Check` automaticamente; si fallan, se repara, no se omite.

## Mapa Rapido

- Metodologia: `core/` | Plantillas: `templates/` | Capas: `layer-packs/<layer>/`
- Ciclo de vida: `core/feature-lifecycle.md` | Glosario: `core/glossary.md`
- Perfil del equipo: `team-bootstrap/project-profile.local.yml` o
  `.softlab/team-bootstrap/project-profile.local.yml`, segun el contexto
- Contexto de datos: regla en `.claude/rules/database.md`
