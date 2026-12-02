# Spec (CP2)

**Status:** approved  
**Feature:** `daily-sales-dataset`  
**Owner:** `Data (DATA)`  
**Date:** `2026-05-20`  
**SRS:** `cp1-srs.md`

> Ejemplo ficticio y neutral. Capa: data.

## 1. Problem

Falta una fuente unica de ventas diarias agregadas, confiable y versionada.

## 2. Users And Areas

| User / Area | Need |
|---|---|
| Analista | Consumir `DATASET_SALES_DAILY` |
| Liderazgo | Cifras consistentes |

## 3. Goal

Publicar `DATASET_SALES_DAILY` con frescura < 6 h y 0 inconsistencias entre tableros en 30 dias.

## 4. Scope

Included:

- Dataset agregado dia x producto x region.
- Contrato de columnas v1 y reglas de calidad.
- Documento de linaje.

Excluded:

- Datos de cliente individual.
- Reporting transaccional en vivo.

## 5. Requirements

- REQ-001: The pipeline shall agregar ventas por (date, product, region).
- REQ-002: The dataset shall exponer un contrato versionado (`schema_version`).
- REQ-003: The pipeline shall fallar si una regla de calidad critica no se cumple.
- REQ-004: If hay duplicados por (date, product, region), the pipeline shall rechazarlos.

## 6. RACI

- Accountable: `Product (PM)`
- Responsible: `Data`
- Consulted: `Security, Backend`
- Informed: `Liderazgo`

## 7. Layer Profile

Use:

- data

## 8. Risks

| Risk | Impact | Mitigation |
|---|---|---|
| Duplicados | High | REQ-004 unicidad |
| Rotura de contrato | High | REQ-002 versionado |

## 9. Acceptance Criteria

- [ ] El dataset publica filas unicas por (date, product, region).
- [ ] El contrato declara columnas, tipos y `schema_version`.
- [ ] El pipeline falla ante violacion de calidad critica.
- [ ] La frescura del dato del dia es < 6 h.

## Plan De Pruebas

Ver `cp3-implementation-plan.md` y `../../templates/test-plan-template.md`.
