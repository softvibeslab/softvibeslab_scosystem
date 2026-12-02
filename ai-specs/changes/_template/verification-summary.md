# Verification Summary

**Change:** `<change-name>`  
**Stage:** test -> verify -> review -> close (CP4 -> CP5)

> Detalle de validacion en `../../../templates/validation-report-template.md` y cierre en `../../../templates/closure-template.md`.

## Test Results

| Suite | Type | Result |
|---|---|---|
| `<suite>` | `<unit/integration/e2e>` | `<pass/fail>` |

## Evidencia TDD (RED -> GREEN)

| Tarea | Fase | Comando | Resultado observado |
|---|---|---|---|
| T1 | RED | `<comando>` | `<salida que falla>` |
| T1 | GREEN | `<comando>` | `<salida que pasa>` |

## TRUST 5

- [ ] Tested
- [ ] Readable
- [ ] Unified
- [ ] Secured
- [ ] Trackable

## Review / Waiver

`<review aprobado o waiver con razon, aprobador y vencimiento>`

## Closure

- Decisiones: `<ADR / decision log>`
- Memoria: `<objetivo, archivos, pendientes, evidencia>`
- Siguiente backlog: `<items>`

## Gate

- [ ] TRUST 5 completo o waiver aprobado (CP4).
- [ ] Memoria y decisiones guardadas (CP5).
