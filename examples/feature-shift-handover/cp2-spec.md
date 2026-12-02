# Spec (CP2)

**Status:** approved  
**Feature:** `shift-handover`  
**Product:** `generic-field-ops-suite`  
**Owner:** `Architecture (ARCH)`  
**Date:** `2026-06-05`  
**SRS:** `cp1-srs.md`

> Ejemplo ficticio y neutral.

## 1. Problem

Falta entrega formal de tareas abiertas entre turnos en API, web y app MAUI.

## 2. Goal

Handover trazable en tres superficies: API .NET Core, dashboard Blazor y app MAUI.

## 3. Scope

Included:

- `POST/GET /handovers`, `POST /handovers/{id}/ack` (API nueva acotada).
- Pantalla web: crear y consultar handovers.
- Pantalla MAUI: lista de handovers pendientes de confirmacion.
- Entidades genericas: `SHIFT_HANDOVER`, `HANDOVER_TASK`.

Excluded:

- Push notifications.
- Android/iOS nativos fuera de MAUI.

## 4. Requirements

- REQ-001: When supervisor saliente crea handover, the API shall persistir tareas abiertas y comentario.
- REQ-002: When supervisor entrante abre dashboard, the web shall listar handovers del equipo.
- REQ-003: When tecnico abre MAUI, the app shall mostrar handovers con estado `pending_ack`.
- REQ-004: When tecnico confirma, the API shall registrar `acknowledged_at` y usuario.
- REQ-005: If usuario sin rol, the system shall responder 403.

## 4b. Requirements (Non-Functional)

| Type | Requirement | Target | Verified In |
|---|---|---|---|
| Performance | NFR-001: listado de handovers | p95 < 500 ms (web y MAUI) | CP4 |
| Security | NFR-002: RBAC supervisor/tecnico en API | 403 fuera de rol; auditoria con usuario+timestamp | CP4 security review |
| Availability | NFR-003: confirmacion desde MAUI | reintento si red intermitente | CP4 |

## 4c. Security Considerations

- Datos sensibles: identidad de quien entrega/recibe turno; sin datos de clientes en handover.
- Autorizacion: roles supervisor (crear/listar) y tecnico (confirmar) en cada endpoint.
- Auditoria: `created_at`, `acknowledged_at` y usuario en cada transicion (REQ-004).
- Sin secretos ni datos reales en la spec.

## 5. RACI

- Accountable: `Product (PM)`
- Responsible: `Backend, Frontend, MAUI`
- Consulted: `Security, QA`

## 6. Layer Profile

- backend
- frontend
- maui

## 7. Acceptance Criteria

- [ ] Handover creado desde web y visible en API.
- [ ] Dashboard lista handovers con estados.
- [ ] MAUI muestra pendientes y permite confirmar.
- [ ] Auditoria con timestamps en los tres pasos.
- [ ] 403 para roles no autorizados.
