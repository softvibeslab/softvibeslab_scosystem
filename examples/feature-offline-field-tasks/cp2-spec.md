# Spec (CP2)

**Status:** approved  
**Feature:** `offline-field-tasks`  
**Product:** `generic-field-ops-app`  
**Owner:** `Architecture (ARCH)`  
**Date:** `2026-05-22`  
**SRS:** `cp1-srs.md`

> Ejemplo ficticio y neutral. Salida de CP2.

## 1. Problem

Tecnicos de campo bloqueados sin red: no pueden consultar ni cerrar tareas asignadas en la app iOS.

## 2. Users And Areas

| User / Area | Need |
|---|---|
| Tecnico de campo | Trabajar con tareas offline y sincronizar al volver la red |
| Backend (consumidor) | Recibir actualizaciones de estado desde cola de sync |

## 3. Goal

Permitir listar y completar tareas asignadas sin conexion, con sync automatico al reconectar, en 30 dias desde release.

## 4. Scope

Included:

- Cache local de tareas asignadas (entidad `FIELD_TASK` generica).
- Pantalla de lista y detalle con modo offline.
- Accion completar tarea offline con cola de sync.
- Indicador de estado de sync (ok / pendiente / error).
- Consumo del contrato API existente `GET /tasks`, `PATCH /tasks/{id}`.

Excluded:

- Cambios de API en backend.
- Soporte Android, web o escritorio.
- Resolucion de conflictos multi-usuario en tiempo real.

## 5. Requirements

- REQ-001: When el tecnico abre la app sin red, the system shall mostrar las tareas asignadas desde cache local.
- REQ-002: When el tecnico marca una tarea como completada sin red, the system shall guardar el cambio localmente y encolarlo para sync.
- REQ-003: When la conexion se restaura, the system shall enviar los cambios pendientes al backend en orden.
- REQ-004: If el sync falla, the system shall mostrar estado de error y permitir reintento manual.
- REQ-005: The system shall almacenar tokens de sesion en Keychain, nunca en UserDefaults plano.

## 6. RACI

- Accountable: `Product (PM)`
- Responsible: `iOS (mobile-architect)`
- Consulted: `Backend (contrato), Security, QA, sync`
- Informed: `Operations, DevOps`

## 7. Layer Profile

Use:

- ios

## 8. Risks

| Risk | Impact | Mitigation |
|---|---|---|
| Sobrescritura entre dispositivos | Med | ADR last-write-wins + timestamp |
| Cache obsoleto | Med | Banner con ultima sync exitosa |

## 9. Acceptance Criteria

- [ ] Sin red, el tecnico ve su lista de tareas asignadas desde cache.
- [ ] Sin red, puede completar una tarea y verla marcada localmente.
- [ ] Al reconectar, el cambio aparece en backend (verificado en stage).
- [ ] Fallo de sync muestra error y boton de reintento.
- [ ] No hay tokens en almacenamiento inseguro (revision Security).

## Plan De Pruebas

Ver `cp3-implementation-plan.md` y `../../templates/test-plan-template.md`.
