# SRS (CP1)

**Status:** approved  
**Feature:** `daily-sales-dataset`  
**Owner:** `Product (PM)`  
**Date:** `2026-05-19`  
**Intake:** `cp0-intake.md`

> Ejemplo ficticio y neutral. Capa: data.

## 1. Problem

No existe una fuente unica de ventas diarias agregadas; cada tablero recalcula sobre tablas crudas y produce cifras inconsistentes.

## 2. Users And Needs

| User / Area | Need | Priority |
|---|---|---|
| Analista | Dataset confiable de ventas diarias | must |
| Liderazgo | Cifras consistentes entre tableros | must |
| Data | Contrato y reglas de calidad versionadas | should |

## 3. Vision

Un dataset publicado `DATASET_SALES_DAILY` con contrato, calidad y linaje, fuente unica para todos los tableros.

## 4. Needs (Functional)

- NEED-001: Ventas agregadas por dia, producto y region.
- NEED-002: Contrato de columnas estable y versionado.
- NEED-003: Reglas de calidad (no nulos, no duplicados, frescura).

## 5. Needs (Non-Functional)

| Type | Need | Target |
|---|---|---|
| Freshness | Datos del dia disponibles | < 6 h |
| Volume | Filas por corrida | hasta 5M |
| Privacy | Sin datos de cliente individual | solo agregados |

## 6. Risks

| Risk | Impact | Likelihood | Mitigation |
|---|---|---|---|
| Duplicados inflan ventas | High | Med | Regla de unicidad por (dia, producto, region) |
| Cambio de schema rompe tableros | High | Med | Contrato versionado |

## 7. Traceability Matrix

| NEED | Source (CP0) | Future REQ (CP2) | Verification |
|---|---|---|---|
| NEED-001 | peticion liderazgo | REQ-001 | test de agregacion |
| NEED-002 | inconsistencia tableros | REQ-002 | test de contrato |
| NEED-003 | datos crudos sin reglas | REQ-003 | test de calidad |

## 8. Human Approval

- [x] Validado con accountable.
- Approved by: `Product (PM)` — Date: `2026-05-19`

## Gate CP1 -> CP2

- [x] Problema sin solucion, necesidades y riesgos listos, aprobacion registrada.
