# Flujo del harness: historia, pruebas, desarrollo y QA

> **Revisión:** 2026-10-14

Ruta de punta a punta que el harness ofrece a cualquier equipo, sin importar el stack.
Cada paso es una skill (`/<nombre>` en Claude Code; prompt en
`adapters/out/codex-prompts/` para Codex; cuerpo de `skills-neutral/<nombre>.md` para
cualquier otra IA). Las reglas de carriles, TDD y gobierno aplican en todos los pasos.

```text
solicitud rapida --------------------------> /ftd (Claridad) -> TDD -> /qa-validate -> /trust5
historia o requerimiento -> /enrich -> PO acepta -> LISTA -> /test-plan -> /feature o ai-specs -> TDD -> /qa-validate (incl. UAT) -> /document -> /trust5
                                 \-> /estimate (carril Descubrimiento: cotizar sin desarrollar)
```

| Paso | Skill | Entrada | Salida (en la raíz del producto) |
|---|---|---|---|
| 0. Contexto | `/enrich` (paso de contexto) | repos del workspace y, si está habilitado, Hermes (`docs/hermes-integration.md`) | sección "Fuentes de contexto" + `work/stories/<fecha>-<slug>.hermes.json` |
| 1. Enriquecer la historia | `/enrich` | conversación, transcripción, ticket o idea | `work/stories/<fecha>-<slug>.md`: preguntas, diseño, AC, escenarios (UAT), datos simulados y aprobación del PO; gate `install/verify-story.*` |
| 1b. Cotizar (opcional) | `/estimate` | historia enriquecida | sección de estimación: PERT, contingencia, supuestos y exclusiones |
| 2. Elegir carril | `/ftd`, `/intake` + `/spec`, ai-specs | historia enriquecida (en FTD basta una solicitud clara) | `ftd.md` con `## Claridad`, CP0-CP2 o proposal |
| 3. Planear pruebas | `/test-plan` | REQ/AC aprobados | `test-plan.md` con matriz trazable y pares `Txx-test`/`Txx-impl` |
| 4. Implementar | `/feature` o `/ftd` (+ `/ui-from-design`) | plan CP3 o checklist FTD | código con evidencia RED -> GREEN |
| 5. Validar QA | `/qa-validate` | plan de pruebas y evidencia | `cp4-validation.md`, `evidence/`, `qa-dashboard.html`, decisión `closed`/`closed_with_waiver`/`blocked` |
| 6. Documentar | `/document` | historia aprobada y lo construido | guía de usuario, notas de versión, API, runbook |
| 7. Gate | `/trust5` | cambio completo | TRUST 5 con evidencia ejecutada |

## Reglas que atraviesan el flujo

- Enriquecer no autoriza implementación; el carril lo decide `rules-neutral/workflow-lanes.md`.
- Contrato: sin historia LISTA no hay código (`rules-neutral/workflow-ready.md`). FTD: basta
  una solicitud clara (`## Claridad`).
- Tests primero: un AC sin caso de prueba es un hueco visible (`rules-neutral/workflow-tdd.md`).
- La evidencia vive en archivos del repo; nunca solo en el chat.
- Privacy by default: sin datos reales, secretos ni nombres de clientes en historias,
  fixtures, capturas o dashboards.

## Plantillas

- `templates/story-enrichment-template.md`
- `templates/test-plan-template.md`
- `templates/validation-report-template.md`
- `templates/ftd-template.md`
