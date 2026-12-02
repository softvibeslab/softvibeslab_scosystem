# Intake (CP0)

**Status:** approved  
**Feature:** `work-order-sync`  
**Product:** `generic-field-ops-app`  
**Owner:** `Product (PM)`  
**Date:** `2026-06-02`


Excepcion Ready: ejemplo ilustrativo del ciclo CP0-CP5 anterior al gate de historia lista; el expediente de referencia esta en `examples/ftd-fix-discount-rounding/historia.md`.

> Ejemplo ficticio y neutral. Salida de CP0. Capas principales: **backend** y **maui**.

## 1. Entrada

Origen de la solicitud: `reunion operaciones + backlog de app MAUI de campo`

Resumen en una frase:

`Los tecnicos en app MAUI no pueden ver ni actualizar el estado de ordenes de trabajo sin conexion estable.`

## 2. Contexto

- La app .NET MAUI de campo consume `GET /work-orders` y `PATCH /work-orders/{id}`.
- Sin red, la lista queda vacia y no se puede marcar trabajo completado.
- Backend ya expone el contrato; falta cliente MAUI con cache local, cola de sync y MVVM consistente.
- No hay version web de esta pantalla en esta iniciativa (solo MAUI + API).

## 3. Fuentes

| Fuente | Tipo | Acceso | Sensible |
|---|---|---|---|
| Backlog app MAUI | doc | ref interna | no |
| Contrato API work-orders | api | OpenAPI interno | no |
| Entrevista a 2 tecnicos | persona | notas | no |

## 4. Preguntas Abiertas

- [x] Plataformas MAUI objetivo? -> Android y Windows (CP1).
- [x] Persistencia local SQLite o preferencias? -> SQLite via abstraccion (CP2/ADR).

## 5. No-Goals

- No se incluye frontend web ni app Android nativa.
- No se agregan endpoints nuevos en backend (solo consumo y validacion del contrato existente).
- No se implementa edicion colaborativa en tiempo real.

## 6. Capas Afectadas (preliminar)

- [x] backend (contrato consumido; sin cambios de API)
- [ ] frontend
- [ ] android
- [ ] ios
- [x] maui
- [ ] data
- [ ] infra

## 7. Responsables Preliminares

- Accountable propuesto: `Product (PM)`
- Areas a consultar: `Backend (contrato), MAUI, QA, Security`

## 8. Tamano Estimado

`mayor a 2 dias` — CP1/CP2 obligatorios.

## Gate CP0 -> CP1

- [x] Contexto y fuentes ubicados.
- [x] No-goals escritos.
- [x] Accountable preliminar definido.
- [x] Preguntas abiertas registradas.
