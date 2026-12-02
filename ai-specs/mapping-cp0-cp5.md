# Mapping: ai-specs <-> CP0-CP5

El pipeline ai-specs y el ciclo de vida CP0-CP5 son la misma columna vertebral vista desde dos angulos: ai-specs nombra las **etapas de trabajo**, CP0-CP5 nombra los **checkpoints con gate**. Esta tabla los alinea.

| ai-specs stage | Checkpoint | Artefacto ai-specs | Plantilla del ciclo |
|---|---|---|---|
| enrich | CP0 Intake | (notas en `proposal.md`) | `../templates/intake-template.md` |
| propose | CP1 SRS | `proposal.md` | `../templates/srs-template.md` |
| specify | CP2 SPEC | `specs/spec.md` | `../templates/spec-template.md` |
| design | CP3 Plan | `design.md` (incluye **Repo Paths**) | `../templates/implementation-plan-template.md` |
| task | CP3 Plan | `tasks.md` | (tareas dentro del plan) |
| implement | (ejecucion) | codigo + evidencia | - |
| test | CP4 Validation | evidencia de pruebas | `../templates/test-plan-template.md` |
| verify | CP4 Validation | `verification-summary.md` | `../templates/validation-report-template.md` |
| review | CP4 Validation | review o waiver | (en validation report) |
| close | CP5 Closure | resumen + memoria | `../templates/closure-template.md` |

## Reglas de cruce

- El gate de cada CP aplica aunque trabajes en modo ai-specs: ver `../core/definition-of-ready-done.md`.
- `specify` (CP2) debe estar aprobado antes de `design`/`task` (CP3).
- `verify` no puede saltarse review o waiver antes de `close` (CP5).
- TRUST 5 corre en `verify` (CP4), igual que en el ciclo estandar.

## Cuando usar cada modo

- **ai-specs**: iniciativas que nacen de ticket/conversacion y se benefician de un pipeline de artefactos en carpeta.
- **CP0-CP5 con `scaffold-feature`**: iniciativas que prefieren la estructura `work/features/<fecha>-<slug>/` con un archivo por checkpoint.

Ambos producen los mismos gates y evidencia. Elige uno por iniciativa y se consistente.
