# Intake (CP0)

**Status:** approved  
**Feature:** `offline-field-tasks`  
**Product:** `generic-field-ops-app`  
**Owner:** `Product (PM)`  
**Date:** `2026-05-18`


Excepcion Ready: ejemplo ilustrativo del ciclo CP0-CP5 anterior al gate de historia lista; el expediente de referencia esta en `examples/ftd-fix-discount-rounding/historia.md`.

> Ejemplo ficticio y neutral. Salida de CP0. Capa principal: **ios**.

## 1. Entrada

Origen de la solicitud: `reunion de operaciones de campo + 5 tickets por falta de conectividad`

Resumen en una frase:

`Los tecnicos de campo no pueden consultar ni cerrar tareas asignadas cuando no hay red.`

## 2. Contexto

- La app iOS actual requiere conexion para listar y completar tareas.
- Tecnicos en zonas rurales reportan bloqueos de 2–4 horas sin poder trabajar.
- Existe API de tareas en backend; no hay cache local estructurado ni cola de sync.

## 3. Fuentes

| Fuente | Tipo | Acceso | Sensible |
|---|---|---|---|
| Tickets de soporte campo | doc | ref interna | no |
| Entrevista a 3 tecnicos | persona | notas | no |
| Contrato API `/tasks` | api | contrato interno | no |

## 4. Preguntas Abiertas

- [x] Que campos minimos necesita el tecnico offline? -> resueltas en CP1.
- [x] Como resolver conflictos si dos dispositivos editan la misma tarea? -> last-write-wins con cola (CP2/ADR).

## 5. No-Goals

- No se rediseña el backend ni se agregan endpoints nuevos (solo consumo existente).
- No se incluye Android ni web en esta iniciativa.
- No se soporta edicion colaborativa en tiempo real offline.

## 6. Capas Afectadas (preliminar)

- [ ] backend (solo contrato consumido)
- [ ] frontend
- [x] ios
- [ ] android
- [ ] maui
- [ ] data
- [ ] infra

## 7. Responsables Preliminares

- Accountable propuesto: `Product (PM)`
- Areas a consultar: `iOS (mobile-architect), QA, Security, Backend (contrato)`

## 8. Tamano Estimado

`mayor a 2 dias` — CP1/CP2 obligatorios.

## Gate CP0 -> CP1

- [x] Contexto y fuentes ubicados.
- [x] No-goals escritos.
- [x] Accountable preliminar definido.
- [x] Preguntas abiertas registradas.
