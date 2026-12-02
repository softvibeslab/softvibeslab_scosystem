# Implementation Plan (CP3)

**Status:** approved  
**Feature:** `work-order-sync`  
**Owner:** `Architecture (ARCH)`  
**Date:** `2026-06-07`  
**Spec:** `cp2-spec.md`

> Ejemplo ficticio y neutral. Salida de CP3.

## 1. Tasks By Team

| Layer | Task | Owner | Depends On | Estimate |
|---|---|---|---|---|
| backend | Confirmar contrato OpenAPI v1 (GET/PATCH work-orders) | Backend | - | S |
| backend | Fixture anonimo para pruebas de integracion MAUI | Backend | T1 | S |
| maui | `WORK_ORDER` + `ILocalWorkOrderStore` (SQLite) | MAUI | - | M |
| maui | `IWorkOrderApiClient` + implementacion HttpClient | MAUI | T1 | M |
| maui | `ISyncQueue` + worker de reconexion | MAUI | T3, T4 | M |
| maui | ViewModels lista y detalle (MVVM) | MAUI | T3 | M |
| maui | Pages XAML + estados vacio/cargando/offline/error | MAUI | T6 | M |
| maui | `ISecureStorageAdapter` Android / Windows | MAUI | - | M |
| maui | Registro DI en `MauiProgram` | MAUI | T3-T8 | S |
| qa | Matriz pruebas Android + Windows + offline | QA | T6 | M |

## 2. Contracts

| Contract | Producer | Consumer | Version | Status |
|---|---|---|---|---|
| `api_client_contract GET/PATCH /work-orders` | backend | maui | v1 | agreed |
| `local_storage_contract WORK_ORDER` | maui | maui | v1 | agreed |
| `mvvm_view_model_contract` | maui | maui | v1 | agreed |
| `platform_adapter_contract secure storage` | maui | maui | v1 | agreed |
| `integration_fixture work-orders` | backend | qa/maui | v1 | agreed |

## 3. Repo Paths (spec <-> codigo)

Detalle MAUI: `../../stack-guides/dotnet-maui.md`. Contrato API: sin cambios de deploy en backend (consumo de OpenAPI existente).

| Layer | Repo | Path(s) | Runtime |
|---|---|---|---|
| backend | `field-ops-api` | `openapi/work-orders-v1.yaml`, `tests/fixtures/work-orders-anon.json` | `dotnet-core` |
| maui | `field-ops-maui` | `Models/WorkOrder.cs`, `ViewModels/WorkOrderListViewModel.cs`, `Views/WorkOrderListPage.xaml`, `Services/SyncQueue.cs`, `Storage/SqliteWorkOrderStore.cs` | `dotnet-maui` |

## 4. Branch Strategy

- Base branch: `main`
- Feature branch: `feature/work-order-sync`
- Merge policy: squash
- Release target: `sprint-2026-06`

## 5. Expected Evidence

| Gate | Evidence | Where |
|---|---|---|
| mvvm_separation | unit tests ViewModels sin UI | CI |
| cross_platform_validation | capturas/evidencia Android + Windows | test report |
| storage_security | checklist Secure Storage | PR + SEC |
| api_contract_match | contract test contra OpenAPI | CI |
| trust5 | checklist completo | PR template |

## 6. Gates (from layer-packs/maui/LAYER_PROFILE.yml)

- [x] mvvm_separation
- [x] cross_platform_validation
- [x] storage_security
- [x] api_contract_match
- [x] trust5

## 7. Observability

- Logs MAUI: id de orden hasheado, resultado sync (sin titulos ni datos de cliente).
- Backend: metricas 4xx/5xx en PATCH; sin cambios de deploy.

## 8. Rollback Plan

Feature flag `work_order_sync_enabled` en app MAUI (remote config). Desactivar vuelve a modo solo-online.

## Gate CP3 -> CP4

- [x] Tareas por capa con owner y dependencias.
- [x] Contratos acordados y versionados.
- [x] Repo Paths declarados por capa.
- [x] Branch y release target definidos.
- [x] Evidencia esperada declarada por gate.
- [x] Rollback descrito.
