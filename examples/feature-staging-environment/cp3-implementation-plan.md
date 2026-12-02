# Implementation Plan (CP3)

**Status:** approved  
**Feature:** `staging-environment`  
**Owner:** `DevOps (DO)`  
**Date:** `2026-06-04`  
**Spec:** `cp2-spec.md`

> Ejemplo ficticio y neutral. Capa: infra.

## 1. Tasks By Team

| Layer | Task | Owner | Depends On | Estimate |
|---|---|---|---|---|
| infra | Modulo IaC de red aislada | Infra | - | M |
| infra | Computo y almacenamiento de staging | Infra | T1 | M |
| infra | Integrar gestor de secretos | Infra | T1 | S |
| infra | Scan de secretos en CI | Infra | - | S |
| infra | Pipeline plan/apply/destroy | Infra | T2 | M |

## 2. Contracts

| Contract | Producer | Consumer | Version | Status |
|---|---|---|---|---|
| `iac_module staging` | infra | devops | v1 | agreed |
| `environment_matrix` | infra | equipos | v1 | agreed |
| `slo_definition staging` | infra | QA | v1 | agreed |

## 3. Repo Paths (spec <-> codigo)

| Layer | Repo | Path(s) | Runtime |
|---|---|---|---|
| infra | `platform-iac` | `modules/staging/`, `environments/staging/`, `.github/workflows/terraform.yml` | `iac-platform` |

## 4. Branch Strategy

- Base: `main` · Feature: `feature/staging-environment` · Merge: squash · Target: `sprint-2026-06`

## 5. Expected Evidence

| Gate | Evidence | Where |
|---|---|---|
| reproducible_provisioning | log de apply idempotente | CI artifact |
| secrets_externalized | reporte de scan de secretos | CI |
| rollback_tested | log de destroy+apply | CI |
| trust5 | checklist completo | PR template |

## 6. Gates (from LAYER_PROFILE)

- [x] iac_reviewed
- [x] secrets_externalized
- [x] reproducible_provisioning
- [x] rollback_tested
- [x] trust5

## 7. Observability

- Metrics: tiempo de apply, drift detectado, fallos de provisioning.
- Alerts: drift > 0 recursos o fallo de apply -> canal de infra.

## 8. Rollback Plan

`destroy` seguro de staging (entorno no productivo). Como esta aislado de prod, recrear no afecta a clientes. Estado de IaC versionado para volver a una version previa.

## Gate CP3 -> CP4

- [x] Tareas, contratos versionados, evidencia y rollback definidos.
