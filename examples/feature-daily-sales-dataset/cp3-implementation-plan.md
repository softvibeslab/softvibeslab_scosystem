# Implementation Plan (CP3)

**Status:** approved  
**Feature:** `daily-sales-dataset`  
**Owner:** `Data (DATA)`  
**Date:** `2026-05-21`  
**Spec:** `cp2-spec.md`

> Ejemplo ficticio y neutral. Capa: data.

## 1. Tasks By Team

| Layer | Task | Owner | Depends On | Estimate |
|---|---|---|---|---|
| data | Modelo curado de pedidos -> hechos | Data | - | M |
| data | Agregacion dia/producto/region | Data | T1 | M |
| data | Reglas de calidad (unicidad, no nulos, frescura) | Data | T2 | S |
| data | Publicar contrato v1 + linaje | Data | T2 | S |

## 2. Contracts

| Contract | Producer | Consumer | Version | Status |
|---|---|---|---|---|
| `dataset_contract DATASET_SALES_DAILY` | data | tableros | v1 | agreed |
| `data_quality_rules` | data | data | v1 | agreed |

## 3. Repo Paths (spec <-> codigo)

| Layer | Repo | Path(s) | Runtime |
|---|---|---|---|
| data | `analytics-datasets` | `models/sales_daily/`, `tests/data_quality/`, `contracts/DATASET_SALES_DAILY.yml` | `pipelines-warehouse` |

## 4. Branch Strategy

- Base: `main` · Feature: `feature/daily-sales-dataset` · Merge: squash · Target: `sprint-2026-05`

## 5. Expected Evidence

| Gate | Evidence | Where |
|---|---|---|
| data_quality_tests | reporte de calidad | CI artifact |
| schema_versioned | contrato v1 publicado | repo de datasets |
| trust5 | checklist completo | PR template |

## 6. Gates (from LAYER_PROFILE)

- [x] schema_versioned
- [x] data_quality_tests
- [x] pii_handling_review (solo agregados, sin PII)
- [x] reproducible_pipeline
- [x] trust5

## 7. Observability

- Metrics: frescura (lag), filas por corrida, % nulos, conteo de duplicados rechazados.
- Alerts: lag > 6 h o duplicados > 0 -> canal de datos.

## 8. Rollback Plan

El dataset se publica por version. Si v1 falla calidad, los consumidores siguen en la version previa hasta corregir; ninguna corrida publica con calidad critica en rojo.

## Gate CP3 -> CP4

- [x] Tareas, contratos versionados, evidencia y rollback definidos.
