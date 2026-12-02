# Spec (CP2)

**Status:** approved  
**Feature:** `work-order-sync`  
**Product:** `generic-field-ops-app`  
**Owner:** `Architecture (ARCH)`  
**Date:** `2026-06-06`  
**SRS:** `cp1-srs.md`

> Ejemplo ficticio y neutral. Salida de CP2.

## 1. Problem

App MAUI de campo inutilizable sin red: no lista ordenes ni permite cerrar trabajo asignado.

## 2. Users And Areas

| User / Area | Need |
|---|---|
| Tecnico (MAUI Android/Windows) | Trabajar offline y sincronizar estados |
| Backend | Servir y recibir actualizaciones segun contrato existente |

## 3. Goal

Lista y actualizacion de ordenes de trabajo offline en MAUI, con sync automatico, en plataformas Android y Windows en 30 dias.

## 4. Scope

Included:

- Consumo de `GET /work-orders` y `PATCH /work-orders/{id}` (contrato v1 existente).
- Entidad local generica `WORK_ORDER` en SQLite via `ILocalWorkOrderStore`.
- ViewModels MVVM: `WorkOrderListViewModel`, `WorkOrderDetailViewModel`.
- Cola de sync (`ISyncQueue`) con reintento y deduplicacion por orden.
- Pantallas MAUI compartidas + adapters de storage seguro por plataforma.
- Validacion en Android y Windows.

Excluded:

- Frontend web.
- Cambios de schema o endpoints en backend.
- App Android nativa (Kotlin) o iOS Swift.

## 5. Requirements

- REQ-001: When el tecnico abre la app sin red, the MAUI app shall mostrar ordenes asignadas desde cache local.
- REQ-002: When el tecnico cambia estado offline, the system shall persistir localmente y encolar PATCH.
- REQ-003: When hay conexion, the system shall enviar operaciones pendientes en orden FIFO.
- REQ-004: If sync falla, the UI shall mostrar error y opcion de reintento.
- REQ-005: ViewModels shall no referenciar controles de UI; adapters encapsulan diferencias Android/Windows.
- REQ-006: If PATCH devuelve 401, the system shall solicitar re-autenticacion antes de reintentar cola.

## 6. RACI

- Accountable: `Product (PM)`
- Responsible: `MAUI (maui-app-specialist)`, `Backend (contrato)`
- Consulted: `Security, QA, sync`
- Informed: `Operations, DevOps`

## 7. Layer Profile

Use:

- backend (contrato consumido)
- maui

## 8. Risks

| Risk | Impact | Mitigation |
|---|---|---|
| Storage inseguro en Windows | High | Secure Storage adapter + revision SEC |
| PATCH duplicado | Med | Deduplicacion en cola (ADR) |

## 9. Acceptance Criteria

- [ ] Offline: lista de ordenes visible en Android y Windows.
- [ ] Offline: cambio de estado persiste y se ve en UI.
- [ ] Online: PATCH reflejado en backend (stage).
- [ ] Indicador sync y reintento manual en error.
- [ ] ViewModels testeables sin UI (unit tests).
- [ ] Sin secretos en codigo ni logs con PII.

## Plan De Pruebas

Ver `cp3-implementation-plan.md` y `../../templates/test-plan-template.md`.
