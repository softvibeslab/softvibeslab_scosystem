# SRS (CP1)

**Status:** approved  
**Feature:** `work-order-sync`  
**Owner:** `Product (PM)`  
**Date:** `2026-06-04`  
**Intake:** `cp0-intake.md`

> Ejemplo ficticio y neutral. Salida de CP1.

## 1. Problem

Los tecnicos de campo pierden tiempo cuando la app MAUI no muestra ordenes de trabajo ni permite actualizar estado sin conexion fiable.

## 2. Users And Needs

| User / Area | Need | Priority |
|---|---|---|
| Tecnico de campo (MAUI) | Ver ordenes asignadas offline | must |
| Tecnico de campo (MAUI) | Cambiar estado (en progreso / completada) offline | must |
| Supervisor | Ver estado actualizado tras sync | should |
| Backend | Recibir PATCH idempotente desde cola MAUI | must |

## 3. Vision

La app MAUI funciona en Android y Windows con la misma experiencia: lista de ordenes disponible offline y cambios sincronizados al reconectar.

## 4. Needs (Functional)

- NEED-001: El tecnico ve ordenes asignadas desde cache local sin red.
- NEED-002: El tecnico actualiza estado de una orden offline.
- NEED-003: Al reconectar, los cambios pendientes se envian al backend en orden.
- NEED-004: La UI muestra estado de sync (ok / pendiente / error).
- NEED-005: Misma logica de negocio en Android y Windows (MVVM compartido).

## 5. Needs (Non-Functional)

| Type | Need | Target |
|---|---|---|
| Performance | Abrir lista offline | < 600 ms p95 |
| Reliability | Sync tras reconexion | >= 99% en pruebas |
| Security | Tokens y datos locales | Secure Storage / Keychain segun plataforma |
| Maintainability | Separacion MVVM | ViewModels sin referencia a UI concreta |

## 6. Risks

| Risk | Impact | Likelihood | Mitigation |
|---|---|---|---|
| Divergencia Android vs Windows | Med | Med | Adapters por plataforma; tests en ambos |
| Conflicto de estado en PATCH | Med | Med | Version en entidad; last-write-wins documentado |
| Token expirado bloquea sync | High | Low | Flujo re-login al detectar 401 |

## 7. Traceability Matrix

| NEED | Source (CP0) | Future REQ (CP2) | Verification |
|---|---|---|---|
| NEED-001 | backlog MAUI | REQ-001 | test MAUI offline lista |
| NEED-002 | entrevista | REQ-002 | test cambio estado offline |
| NEED-003 | contexto red | REQ-003 | test sync integracion |
| NEED-004 | riesgo UX | REQ-004 | test indicador sync |
| NEED-005 | plataformas | REQ-005 | revision MVVM + tests dual |

## 8. Human Approval

- [x] Problema y necesidades validados con accountable.
- Approved by: `Product (PM)` — Date: `2026-06-04`

## Gate CP1 -> CP2

- [x] Problema escrito sin solucion.
- [x] Necesidades funcionales y no funcionales listadas.
- [x] Riesgos visibles.
- [x] Matriz de trazabilidad iniciada.
- [x] Aprobacion humana registrada.
