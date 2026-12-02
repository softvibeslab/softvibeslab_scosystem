# Implementation Plan (CP3)

**Status:** approved  
**Feature:** `notification-preferences`  
**Owner:** `Architecture (ARCH)`  
**Date:** `2026-05-09`  
**Spec:** `cp2-spec.md`

> Ejemplo ficticio y neutral. Salida de CP3.

## 1. Tasks By Team

| Layer | Task | Owner | Depends On | Estimate |
|---|---|---|---|---|
| backend | Modelo `NOTIFICATION_PREFERENCE` por cuenta | Backend | - | M |
| backend | Endpoint GET/PUT `/preferences/notifications` | Backend | T1 | M |
| backend | Regla categoria `critical` no editable | Backend | T2 | S |
| frontend | Pantalla de ajustes con toggles | Frontend | T2 | M |
| frontend | Estado bloqueado para categoria critica | Frontend | T4 | S |

## 2. Contracts

| Contract | Producer | Consumer | Version | Status |
|---|---|---|---|---|
| `api_contract /preferences/notifications` | backend | frontend | v1 | agreed |
| `error_model 403/422` | backend | frontend | v1 | agreed |

## 3. Repo Paths (spec <-> codigo)

Detalle backend: `../../stack-guides/dotnet-core-backend.md`. Detalle frontend web: segun `runtime.frontend` del perfil (p. ej. `../../stack-guides/blazor-frontend.md` o `nextjs-frontend.md`).

| Layer | Repo | Path(s) | Runtime |
|---|---|---|---|
| backend | `generic-ops-api` | `src/Api/Preferences/`, `src/Application/Preferences/`, `tests/Api.IntegrationTests/PreferencesTests.cs` | `dotnet-core` |
| frontend | `generic-ops-web` | `Pages/Settings/NotificationPreferences.razor`, `Services/PreferencesApiClient.cs` | `blazor` |

## 4. Branch Strategy

- Base branch: `main`
- Feature branch: `feature/notification-preferences`
- Merge policy: squash
- Release target: `sprint-2026-05`

## 5. Expected Evidence

| Gate | Evidence | Where |
|---|---|---|
| integration_tests | reporte de pruebas de integracion | CI artifact |
| safe_logs | revision de logs sin datos privados | PR review |
| trust5 | checklist completo | PR template |

## 6. Gates (from LAYER_PROFILE)

- [x] versioned_contract
- [x] integration_tests
- [x] safe_logs
- [x] idempotency_review (PUT idempotente)
- [x] trust5

## 7. Observability

- Logs: id de cuenta hasheado, categoria, resultado (sin contenido de notificacion).
- Metrics: latencia p95 de GET/PUT; tasa de 403.
- Alerts: 403 > 5% en 10 min -> canal de seguridad.

## 8. Rollback Plan

Feature flag `notification_preferences_enabled`. Si falla en stage/prod, se apaga el flag y el sistema vuelve al comportamiento previo (enviar todas las categorias).

## Gate CP3 -> CP4

- [x] Tareas por capa con owner y dependencias.
- [x] Contratos acordados y versionados.
- [x] Repo Paths declarados por capa.
- [x] Branch y release target definidos.
- [x] Evidencia esperada declarada por gate.
- [x] Rollback descrito.
