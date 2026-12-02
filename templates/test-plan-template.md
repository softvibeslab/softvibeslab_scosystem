# Test Plan Template

**Feature:** `<feature-name>`  
**Owner (QA):** `<owner>`  
**Date:** `<yyyy-mm-dd>`  
**Spec:** `<link a la spec CP2>`

> Plan de pruebas proporcional al riesgo, escrito ANTES de implementar (principio TDD For
> Production Code, `rules-neutral/workflow-tdd.md`). Cada caso se convierte en un par
> `Txx-test` / `Txx-impl` del plan CP3.

## 1. Scope

In scope:

- `<que se prueba>`

Out of scope:

- `<que no se prueba y por que>`

## 2. Strategy By Type

| Type | Applies | Tooling | Owner |
|---|---|---|---|
| Unit | `<yes/no>` | `<tool>` | `<role>` |
| Integration | `<yes/no>` | `<tool>` | `<role>` |
| E2E | `<yes/no>` | `<tool>` | `<role>` |
| Manual | `<yes/no>` | `<checklist>` | `<role>` |
| Performance | `<yes/no>` | `<tool>` | `<role>` |
| Security | `<yes/no>` | `<tool>` | `<role>` |

## 3. Test Cases

| ID | Requirement | Scenario | Expected | Type |
|---|---|---|---|---|
| TC-001 | `<REQ-xxx>` | `<given/when>` | `<then>` | `<positive/negative/edge>` |

## 4. Test Data

`<como se generan datos de prueba sin usar datos reales ni sensibles>`

## 5. Entry / Exit Criteria

- Entry: `<spec aprobada, entorno listo>`
- Exit: `<criterios de salida, p.ej. 0 fallos high, cobertura objetivo>`

## 6. Evidence

`<donde se guarda el reporte de ejecucion>`

La evidencia RED -> GREEN por par se registra en `cp4-validation.md` (o `ftd.md` en el carril FTD).
