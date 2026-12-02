# Implementation Plan (CP3)

**Status:** approved  
**Feature:** `offline-field-tasks`  
**Owner:** `Architecture (ARCH)`  
**Date:** `2026-05-23`  
**Spec:** `cp2-spec.md`

> Ejemplo ficticio y neutral. Salida de CP3.

## 1. Tasks By Team

| Layer | Task | Owner | Depends On | Estimate |
|---|---|---|---|---|
| ios | Entidad local `FIELD_TASK` + migracion Core Data | iOS | - | M |
| ios | Repositorio con fuente remota + cache local | iOS | T1 | L |
| ios | Cola de sync (pending ops) con reintento | iOS | T2 | M |
| ios | Pantalla lista con estados vacio/cargando/offline/error | iOS | T2 | M |
| ios | Accion completar tarea + encolar PATCH | iOS | T3, T4 | M |
| ios | Indicador de sync y ultima sincronizacion | iOS | T3 | S |
| ios | Keychain para token de sesion | iOS | - | S |
| qa | Matriz offline/sync + fixtures anonimos | QA | T2 | M |

## 2. Contracts

| Contract | Producer | Consumer | Version | Status |
|---|---|---|---|---|
| `api_contract GET /tasks` | backend (existente) | ios | v1 | agreed |
| `api_contract PATCH /tasks/{id}` | backend (existente) | ios | v1 | agreed |
| `local_model FIELD_TASK` | ios | ios | v1 | agreed |
| `sync_queue` | ios | ios | v1 | agreed |

## 3. Repo Paths (spec <-> codigo)

| Layer | Repo | Path(s) | Runtime |
|---|---|---|---|
| ios | `field-tasks-ios` | `Sources/FieldTasks/Models/`, `Sources/FieldTasks/Sync/`, `Sources/FieldTasks/Views/TaskListView.swift` | `swift-swiftui` |

## 4. Branch Strategy

- Base branch: `main`
- Feature branch: `feature/offline-field-tasks`
- Merge policy: squash
- Release target: `sprint-2026-06`

## 5. Expected Evidence

| Gate | Evidence | Where |
|---|---|---|
| unit_and_ui_tests | reporte XCTest | CI artifact |
| offline_review | escenarios sin red documentados | test plan |
| secure_storage | checklist Keychain | PR + Security review |
| trust5 | checklist completo | PR template |

## 6. Gates (from layer-packs/ios/LAYER_PROFILE.yml)

- [x] clean_architecture
- [x] unit_and_ui_tests
- [x] offline_review
- [x] secure_storage
- [x] trust5

## 7. Observability

- Logs: id de tarea hasheado, resultado sync (sin titulos ni datos de cliente).
- Metrics: tasa de sync exitoso; tamano de cola pendiente.
- Alerts: cola > 50 ops por dispositivo -> canal de operaciones.

## 8. Rollback Plan

Feature flag `offline_field_tasks_enabled`. Si falla sync masivo en prod, desactivar flag; la app vuelve a modo solo-online (comportamiento previo).

## Gate CP3 -> CP4

- [x] Tareas por capa con owner y dependencias.
- [x] Contratos acordados (API existente + modelo local).
- [x] Repo Paths declarados por capa.
- [x] Branch y release target definidos.
- [x] Evidencia esperada declarada por gate.
- [x] Rollback descrito.
