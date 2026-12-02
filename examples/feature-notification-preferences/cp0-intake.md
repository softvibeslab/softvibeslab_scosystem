# Intake (CP0)

**Status:** approved  
**Feature:** `notification-preferences`  
**Product:** `generic-ops-app`  
**Owner:** `Product (PM)`  
**Date:** `2026-05-04`


Excepcion Ready: ejemplo ilustrativo del ciclo CP0-CP5 anterior al gate de historia lista; el expediente de referencia esta en `examples/ftd-fix-discount-rounding/historia.md`.

> Ejemplo ficticio y neutral. Salida de CP0.

## 1. Entrada

Origen de la solicitud: `conversacion con soporte + 3 tickets recurrentes`

Resumen en una frase:

`Los operadores reciben todas las notificaciones y piden poder elegir cuales recibir.`

## 2. Contexto

- Hoy el sistema envia todas las notificaciones por defecto, sin opcion de filtrar.
- Soporte reporta que los usuarios silencian la app completa para evitar ruido.
- No existe entidad de preferencias por usuario.

## 3. Fuentes

| Fuente | Tipo | Acceso | Sensible |
|---|---|---|---|
| Tickets de soporte | doc | ref interna | no |
| Entrevista a 2 operadores | persona | notas | no |
| Servicio de notificaciones actual | api | contrato interno | no |

## 4. Preguntas Abiertas

- [x] Que categorias de notificacion existen hoy? -> resueltas en CP1.
- [x] Se aplican por dispositivo o por cuenta? -> por cuenta (CP1).

## 5. No-Goals

- No se cambia el canal de envio (push se mantiene).
- No se agregan notificaciones nuevas, solo se permite filtrarlas.
- No se incluye email ni SMS en esta iniciativa.

## 6. Capas Afectadas (preliminar)

- [x] backend
- [x] frontend
- [ ] android
- [ ] maui
- [ ] data
- [ ] infra

## 7. Responsables Preliminares

- Accountable propuesto: `Product (PM)`
- Areas a consultar: `Backend, Frontend, QA, Security`

## 8. Tamano Estimado

`mayor a 2 dias` — CP1/CP2 obligatorios.

## Gate CP0 -> CP1

- [x] Contexto y fuentes ubicados.
- [x] No-goals escritos.
- [x] Accountable preliminar definido.
- [x] Preguntas abiertas registradas.
