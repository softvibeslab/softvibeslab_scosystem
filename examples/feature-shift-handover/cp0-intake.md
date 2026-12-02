# Intake (CP0)

**Status:** approved  
**Feature:** `shift-handover`  
**Product:** `generic-field-ops-suite`  
**Owner:** `Product (PM)`  
**Date:** `2026-06-01`


Excepcion Ready: ejemplo ilustrativo del ciclo CP0-CP5 anterior al gate de historia lista; el expediente de referencia esta en `examples/ftd-fix-discount-rounding/historia.md`.

> Ejemplo ficticio y neutral. Capas: **backend**, **frontend** y **maui**.

## 1. Entrada

Origen: `reunion de turnos + incidentes por tareas sin cerrar al cambio de guardia`

Resumen:

`Al cambiar de turno, las tareas abiertas no se entregan formalmente; el turno entrante pierde contexto.`

## 2. Contexto

- API .NET Core ya lista tareas (`GET /tasks`); no hay entidad de entrega de turno.
- Supervisores usan web (Blazor) para ver estado del equipo.
- Tecnicos usan app MAUI en campo.
- Hoy el relevo es por chat o llamada, sin trazabilidad.

## 3. Fuentes

| Fuente | Tipo | Acceso | Sensible |
|---|---|---|---|
| Procedimiento de turnos | doc | interno | no |
| Contrato API tasks | api | OpenAPI | no |
| 2 supervisores entrevistados | persona | notas | no |

## 4. Preguntas Abiertas

- [x] Quien inicia el handover? -> supervisor saliente (CP1).
- [x] El tecnico debe confirmar en MAUI? -> si (CP1).

## 5. No-Goals

- No se rediseña el modulo completo de tareas.
- No se incluye app Android nativa ni iOS Swift.
- No se agregan notificaciones push en v1.

## 6. Capas Afectadas

- [x] backend
- [x] frontend
- [x] maui

## 7. Responsables Preliminares

- Accountable: `Product (PM)`
- Consultar: `Backend, Frontend, MAUI, QA, Security`

## 8. Tamano Estimado

`mayor a 2 dias`

## Gate CP0 -> CP1

- [x] Contexto, fuentes, no-goals y accountable definidos.
