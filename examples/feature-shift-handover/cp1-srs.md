# SRS (CP1)

**Status:** approved  
**Feature:** `shift-handover`  
**Owner:** `Product (PM)`  
**Date:** `2026-06-03`  
**Intake:** `cp0-intake.md`

> Ejemplo ficticio y neutral.

## 1. Problem

Sin entrega formal de turno, el equipo entrante reinicia contexto y retrasa cierre de tareas abiertas.

## 2. Users And Needs

| User / Area | Need | Priority |
|---|---|---|
| Supervisor saliente | Crear handover con tareas abiertas y notas | must |
| Supervisor entrante | Ver handover en web antes del turno | must |
| Tecnico (MAUI) | Confirmar recepcion de tareas asignadas | must |
| Backend | Persistir handover y estados auditables | must |

## 3. Vision

Cada cambio de turno deja un registro: que quedo abierto, quien entrega, quien recibe y quien confirmo en campo.

## 4. Needs (Functional)

- NEED-001: Supervisor saliente crea handover con lista de tareas abiertas y comentario.
- NEED-002: Supervisor entrante consulta handover en dashboard web.
- NEED-003: Tecnico ve handover pendiente en MAUI y confirma recepcion.
- NEED-004: El sistema registra timestamps y responsables en cada paso.

## 5. Needs (Non-Functional)

| Type | Need | Target |
|---|---|---|
| Audit | Trazabilidad de handover | 100% eventos registrados |
| Security | Solo roles autorizados | RBAC por rol |
| Performance | Listar handover en web | < 500 ms p95 |

## 6. Risks

| Risk | Impact | Mitigation |
|---|---|---|
| Handover sin confirmar en MAUI | Med | Estado `pending_ack` visible en web |
| Doble handover simultaneo | Med | Un handover activo por equipo/turno |

## 7. Human Approval

- Approved by: `Product (PM)` — `2026-06-03`

## Gate CP1 -> CP2

- [x] Necesidades, riesgos y trazabilidad listos.
- [x] Aprobacion humana registrada.
