# Intake (CP0)

**Status:** approved  
**Feature:** `inventory-forecast`  
**Product:** `generic-ops-platform`  
**Owner:** `Product (PM)`  
**Date:** `2026-06-10`


Excepcion Ready: ejemplo ilustrativo del ciclo CP0-CP5 anterior al gate de historia lista; el expediente de referencia esta en `examples/ftd-fix-discount-rounding/historia.md`.

> Ejemplo ficticio y neutral. Demuestra **backend poliglota** (C# + Python) sobre un mismo contrato.

## 1. Entrada

Origen: `operaciones pide ver inventario y una proyeccion de demanda a 14 dias`

Resumen: `Mostrar inventario por producto (CRUD) y una previsiones de demanda calculada con un modelo.`

## 2. Contexto

- El inventario ya se maneja como dato de negocio (CRUD) en el backend .NET.
- La proyeccion requiere un modelo estadistico/ML; el equipo prefiere Python para esa parte.
- La UI es web (Next.js) y consume ambos del mismo contrato.

## 3. Fuentes

| Fuente | Tipo | Acceso | Sensible |
|---|---|---|---|
| Datos de inventario (curados) | dataset | ref interna | no |
| Historico de demanda (agregado) | dataset | ref interna | no |

## 4. Preguntas Abiertas

- [x] La proyeccion va en el mismo servicio que el CRUD? -> no; servicio Python aparte, mismo contrato (CP2).
- [x] Quien es dueno de cada endpoint? -> se decide en CP3.

## 5. No-Goals

- No reentrena el modelo en linea (usa un modelo ya entrenado).
- No expone datos de cliente individuales.

## 6. Capas Afectadas (preliminar)

- [x] backend (poliglota: dotnet-core + python)
- [x] frontend (nextjs)
- [ ] data

## 7. Responsables Preliminares

- Accountable propuesto: `Product (PM)`
- A consultar: `Architecture, Backend, Frontend, Security`

## 8. Tamano Estimado

`mayor a 2 dias` — CP1/CP2 obligatorios.

## Gate CP0 -> CP1

- [x] Contexto y fuentes ubicados.
- [x] No-goals escritos.
- [x] Accountable preliminar definido.
