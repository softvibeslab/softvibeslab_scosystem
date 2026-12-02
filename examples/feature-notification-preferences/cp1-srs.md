# SRS (CP1)

**Status:** approved  
**Feature:** `notification-preferences`  
**Owner:** `Product (PM)`  
**Date:** `2026-05-06`  
**Intake:** `cp0-intake.md`

> Ejemplo ficticio y neutral. Salida de CP1.

## 1. Problem

Los operadores reciben todas las notificaciones sin posibilidad de filtrar, lo que genera ruido y provoca que silencien la app completa, perdiendo avisos importantes.

## 2. Users And Needs

| User / Area | Need | Priority |
|---|---|---|
| Operador | Elegir que categorias de notificacion recibir | must |
| Supervisor | Asegurar que avisos criticos no se puedan desactivar | must |
| Soporte | Reducir tickets por exceso de notificaciones | should |

## 3. Vision

Cada operador controla sus preferencias de notificacion por categoria; los avisos criticos siempre llegan.

## 4. Needs (Functional)

- NEED-001: El usuario puede ver y cambiar sus preferencias por categoria.
- NEED-002: Las categorias criticas no se pueden desactivar.
- NEED-003: La preferencia aplica por cuenta, en todos sus dispositivos.

## 5. Needs (Non-Functional)

| Type | Need | Target |
|---|---|---|
| Performance | Leer preferencias al abrir ajustes | < 300 ms p95 |
| Availability | Servicio de preferencias | 99.5% |
| Security | Solo el dueno modifica sus preferencias | autorizacion por cuenta |

## 6. Risks

| Risk | Impact | Likelihood | Mitigation |
|---|---|---|---|
| Usuario desactiva avisos criticos | High | Med | Categoria critica no editable |
| Preferencia no se sincroniza entre dispositivos | Med | Med | Almacenar por cuenta en backend |

## 7. Traceability Matrix

| NEED | Source (CP0) | Future REQ (CP2) | Verification |
|---|---|---|---|
| NEED-001 | tickets soporte | REQ-001 | test integracion preferencias |
| NEED-002 | entrevista supervisor | REQ-002 | test categoria critica |
| NEED-003 | no-goal por dispositivo | REQ-003 | test multi-dispositivo |

## 8. Human Approval

- [x] Problema y necesidades validados con accountable.
- Approved by: `Product (PM)` — Date: `2026-05-06`

## Gate CP1 -> CP2

- [x] Problema escrito sin solucion.
- [x] Necesidades funcionales y no funcionales listadas.
- [x] Riesgos visibles.
- [x] Matriz de trazabilidad iniciada.
- [x] Aprobacion humana registrada.
