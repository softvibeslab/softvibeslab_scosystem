# Intake (CP0)

**Status:** approved  
**Feature:** `daily-sales-dataset`  
**Product:** `generic-ops-analytics`  
**Owner:** `Product (PM)`  
**Date:** `2026-05-18`


Excepcion Ready: ejemplo ilustrativo del ciclo CP0-CP5 anterior al gate de historia lista; el expediente de referencia esta en `examples/ftd-fix-discount-rounding/historia.md`.

> Ejemplo ficticio y neutral. Capa: data.

## 1. Entrada

Origen: `peticion de liderazgo + 2 tableros que cargan lento`

Resumen: `Negocio necesita ventas diarias por producto y region en un dataset confiable y versionado.`

## 2. Contexto

- Hoy cada tablero arma su propia consulta sobre tablas crudas; resultados inconsistentes.
- No existe un dataset publicado con contrato ni reglas de calidad.

## 3. Fuentes

| Fuente | Tipo | Acceso | Sensible |
|---|---|---|---|
| Tablas de pedidos (curadas) | dataset | ref interna | no |
| Catalogo de producto | dataset | ref interna | no |

## 4. Preguntas Abiertas

- [x] Granularidad? -> dia x producto x region (CP1).
- [x] Frescura requerida? -> < 6 h (CP1).

## 5. No-Goals

- No incluye datos de cliente individual (solo agregados).
- No reemplaza el reporting transaccional en vivo.

## 6. Capas Afectadas (preliminar)

- [x] data
- [ ] backend
- [ ] infra

## 7. Responsables Preliminares

- Accountable propuesto: `Product (PM)`
- A consultar: `Data, Security`

## 8. Tamano Estimado

`mayor a 2 dias` — CP1/CP2 obligatorios.

## Gate CP0 -> CP1

- [x] Contexto y fuentes ubicados.
- [x] No-goals escritos.
- [x] Accountable preliminar definido.
