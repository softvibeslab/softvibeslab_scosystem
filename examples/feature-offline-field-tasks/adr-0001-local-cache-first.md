# ADR 0001 - Local Cache First

**Status:** accepted  
**Date:** `2026-05-22`  
**Owner:** `Architecture (ARCH)`

> Ejemplo ficticio y neutral.

## Context

La app iOS debe funcionar sin red. El backend ya expone `GET /tasks` y `PATCH /tasks/{id}`. CP1 exige listar y completar tareas offline sin cambiar el servidor.

## Decision

Implementar **cache local primero**: la UI lee siempre del almacen local; el repositorio sincroniza con la API cuando hay conexion. No se agregan endpoints nuevos.

## Consequences

### Positive

- Alcance acotado: no depende de cambios de backend.
- UX consistente offline y online (misma fuente de datos en UI).

### Negative

- El cache puede quedar desactualizado si el supervisor cambia tareas en servidor (mitigado con banner de ultima sync).

### Neutral

- Requiere cola de operaciones pendientes y estrategia de conflicto documentada.

## Alternatives

| Alternative | Reason Accepted / Rejected |
|---|---|
| Solo-online con mensaje de error | Rechazado: no cumple NEED-001/002 |
| Nuevo endpoint de sync batch en backend | Rechazado: no-goal de CP0 |
| Cache local primero | Aceptado: cumple necesidades con API existente |

## Validation

- Tests offline-list, complete-offline y reconnect-sync en `cp4-validation.md`.
