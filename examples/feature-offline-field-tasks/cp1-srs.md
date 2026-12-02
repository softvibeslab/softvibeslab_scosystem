# SRS (CP1)

**Status:** approved  
**Feature:** `offline-field-tasks`  
**Owner:** `Product (PM)`  
**Date:** `2026-05-20`  
**Intake:** `cp0-intake.md`

> Ejemplo ficticio y neutral. Salida de CP1.

## 1. Problem

Los tecnicos de campo pierden productividad cuando no hay red porque la app iOS no permite listar ni completar tareas asignadas sin conexion.

## 2. Users And Needs

| User / Area | Need | Priority |
|---|---|---|
| Tecnico de campo | Ver tareas asignadas sin red | must |
| Tecnico de campo | Marcar tarea como completada offline y sincronizar despues | must |
| Supervisor | Confiar en que el estado final refleja la ultima accion del tecnico | should |

## 3. Vision

El tecnico trabaja con sus tareas asignadas aun sin conexion; al recuperar red, los cambios se sincronizan de forma predecible.

## 4. Needs (Functional)

- NEED-001: El tecnico puede ver la lista de tareas asignadas cacheadas localmente sin red.
- NEED-002: El tecnico puede marcar una tarea como completada offline.
- NEED-003: Al recuperar conexion, los cambios pendientes se envian al backend automaticamente.
- NEED-004: Si el sync falla, el usuario ve estado claro (pendiente / error / reintento).

## 5. Needs (Non-Functional)

| Type | Need | Target |
|---|---|---|
| Performance | Abrir lista offline | < 500 ms p95 en dispositivo de referencia |
| Reliability | Sync exitoso tras reconexion | >= 99% en pruebas de campo simuladas |
| Security | Datos locales protegidos | Keychain para tokens; sin PII en logs |

## 6. Risks

| Risk | Impact | Likelihood | Mitigation |
|---|---|---|---|
| Conflicto de estado entre dispositivos | Med | Med | Last-write-wins documentado; cola idempotente |
| Cache desactualizado confunde al usuario | Med | Med | Indicador de ultima sync y edad del cache |
| Token expirado impide sync | High | Low | Flujo de re-autenticacion al reconectar |

## 7. Traceability Matrix

| NEED | Source (CP0) | Future REQ (CP2) | Verification |
|---|---|---|---|
| NEED-001 | tickets campo | REQ-001 | test UI offline lista |
| NEED-002 | entrevista tecnicos | REQ-002 | test completar offline |
| NEED-003 | contexto sin red | REQ-003 | test sync al reconectar |
| NEED-004 | riesgo sync fallido | REQ-004 | test estados de error |

## 8. Human Approval

- [x] Problema y necesidades validados con accountable.
- Approved by: `Product (PM)` — Date: `2026-05-20`

## Gate CP1 -> CP2

- [x] Problema escrito sin solucion.
- [x] Necesidades funcionales y no funcionales listadas.
- [x] Riesgos visibles.
- [x] Matriz de trazabilidad iniciada.
- [x] Aprobacion humana registrada.
