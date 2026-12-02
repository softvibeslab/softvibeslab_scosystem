# Implementation Plan (CP3)

**Status:** approved  
**Feature:** `shift-handover`  
**Owner:** `Architecture (ARCH)`  
**Date:** `2026-06-06`  
**Spec:** `cp2-spec.md`  
**Runtime:** `dotnet-core` + `blazor` + `dotnet-maui` (ver `team-bootstrap/project-profile.local.example.dotnet.yml`)

> Ejemplo ficticio y neutral. **Unica feature del paquete con backend + frontend + MAUI.**

## 1. Tasks By Team

| Layer | Task | Owner | Depends On | Estimate |
|---|---|---|---|---|
| backend | Entidad `SHIFT_HANDOVER` + migracion EF Core | Backend | - | M |
| backend | Endpoints POST/GET `/handovers`, POST `.../ack` | Backend | T1 | M |
| backend | RBAC en endpoints (roles supervisor/tecnico) | Backend | T2 | S |
| backend | Integration tests (`WebApplicationFactory`) | Backend | T2 | M |
| frontend | Pagina Blazor listar handovers | Frontend | T2 | M |
| frontend | Formulario crear handover (supervisor saliente) | Frontend | T2 | M |
| frontend | Consumo contrato OpenAPI v1 | Frontend | T2 | S |
| maui | `HandoverListViewModel` + pagina pendientes | MAUI | T2 | M |
| maui | Accion confirmar -> POST ack | MAUI | T2 | S |
| maui | Pruebas ViewModel + UI Android/Windows | MAUI | T8 | M |
| qa | E2E web + MAUI + contract test API | QA | T2-T9 | M |

## 2. Contracts

| Contract | Producer | Consumer | Version | Status |
|---|---|---|---|---|
| `api_contract /handovers` | backend | frontend, maui | v1 | agreed |
| `ui_state_matrix` handover web | frontend | frontend | v1 | agreed |
| `mvvm_view_model_contract` | maui | maui | v1 | agreed |

## 3. Repo Paths (spec <-> codigo)

Detalle backend: `../../stack-guides/dotnet-core-backend.md`. Detalle frontend: `../../stack-guides/blazor-frontend.md`. Detalle MAUI: `../../stack-guides/dotnet-maui.md`.

| Layer | Repo | Path(s) | Runtime |
|---|---|---|---|
| backend | `field-ops-api` | `src/Api/`, `src/Application/`, `src/Infrastructure/`, `tests/Api.IntegrationTests/` | `dotnet-core` |
| frontend | `field-ops-web` | `Pages/Handovers/`, `Components/HandoverForm.razor`, `Services/HandoverApiClient.cs` | `blazor` |
| maui | `field-ops-maui` | `Views/HandoverListPage.xaml`, `ViewModels/HandoverListViewModel.cs`, `Services/IHandoverApiClient.cs` | `dotnet-maui` |

## 4. Branch Strategy

- Base branch: `main`
- Feature branch: `feature/shift-handover` en cada repo (api, web, maui) o monorepo segun `project-profile`
- Merge policy: squash
- Release target: `sprint-2026-06`

## 5. Expected Evidence

| Gate | Evidence | Where |
|---|---|---|
| versioned_contract | OpenAPI v1 en repo API | PR + artefacto CI |
| integration_tests | reporte `WebApplicationFactory` | CI artifact |
| contract_match | contract test web/MAUI vs OpenAPI | CI |
| cross_platform_validation | capturas Android + Windows | test report |
| trust5 | checklist completo | PR template |

## 6. Gates (from LAYER_PROFILE)

- [x] backend: `versioned_contract`, `integration_tests`, `safe_logs`, `trust5`
- [x] frontend: `contract_match`, `accessibility_basic`, `trust5`
- [x] maui: `mvvm_separation`, `cross_platform_validation`, `api_contract_match`, `trust5`

## 7. Observability

- Logs API: id de handover hasheado, resultado ack (sin nombres de operadores).
- Logs MAUI/web: evento de confirmacion sin PII.

## 8. Rollback Plan

Feature flag `shift_handover_enabled` en API y apps. Desactivar revierte a flujo manual previo.

## Gate CP3 -> CP4

- [x] Tareas por las tres capas con contratos alineados.
- [x] Repo Paths declarados por capa y runtime.
- [x] Branch, evidencia y rollback definidos.
