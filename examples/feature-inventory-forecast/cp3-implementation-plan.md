# Implementation Plan (CP3)

**Status:** approved  
**Feature:** `inventory-forecast`  
**Owner:** `Architecture (ARCH)`  
**Date:** `2026-06-10`  
**Spec:** `cp2-spec.md`

> Ejemplo ficticio y neutral. **Asignacion de runtime por endpoint** (poliglota).

## 1. Runtime Por Endpoint (decision clave)

| Endpoint | Dueno | Runtime | Por que |
|---|---|---|---|
| `GET /inventory` | Backend-Core | dotnet-core (C#) | CRUD de negocio, ya vive en el servicio .NET |
| `GET /inventory/forecast` | Backend-ML | python (fastapi) | calculo estadistico/modelo; ecosistema Python |

Ambos publican el **mismo** OpenAPI v1; ver `../stack-guides/dotnet-core-backend.md` y `../stack-guides/python-backend.md`.

## 2. Tasks By Team

| Layer | Task | Owner | Depends On | Estimate |
|---|---|---|---|---|
| backend (C#) | Endpoint `/inventory` segun contrato | Backend-Core | - | M |
| backend (Python) | Servicio `/inventory/forecast` (FastAPI) | Backend-ML | - | M |
| backend | Alinear `error_model` y auth entre ambos | ARCH | T1,T2 | S |
| frontend (Next.js) | Vista que consume ambos endpoints | Frontend | T1,T2 | M |

## 3. Contracts

| Contract | Producer | Consumer | Version | Status |
|---|---|---|---|---|
| `openapi inventory v1` | backend (C# + Python) | frontend | v1 | agreed |
| `error_model` | backend | frontend | v1 | agreed |

## 4. Repo Paths (spec <-> codigo)

| Layer | Repo | Path(s) | Runtime |
|---|---|---|---|
| backend | `field-ops-api` | `src/Api/Inventory/`, `tests/Api.IntegrationTests/` | `dotnet-core` |
| backend | `field-ops-forecast` | `app/routers/forecast.py`, `tests/test_forecast.py` | `python` |
| frontend | `field-ops-web` | `app/inventory/page.tsx`, `lib/api/inventory.ts` | `nextjs` |

## 5. Branch Strategy

- Base: `main` · Feature: `feature/inventory-forecast` · Merge: squash · Target: `sprint-2026-06`

## 6. Gates

- [x] versioned_contract (OpenAPI v1 unico)
- [x] integration_tests (por servicio: xUnit y pytest)
- [x] safe_logs
- [x] idempotency_review (no aplica a GET)
- [x] trust5

## 7. Observability

- Metrics: latencia por endpoint y por runtime; tasa de error por servicio.
- Alerts: divergencia de esquema (contract test falla) -> bloquea release.

## 8. Rollback Plan

Feature flag `inventory_forecast_enabled`. Cada servicio despliega por separado; si el de proyeccion falla, la UI degrada mostrando solo inventario.

## Gate CP3 -> CP4

- [x] Runtime asignado por endpoint, contrato unico versionado, Repo Paths por repo/runtime, evidencia y rollback definidos.
