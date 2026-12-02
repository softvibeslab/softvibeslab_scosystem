# Spec (CP2)

**Status:** approved  
**Feature:** `staging-environment`  
**Owner:** `Architecture (ARCH)`  
**Date:** `2026-06-03`  
**SRS:** `cp1-srs.md`

> Ejemplo ficticio y neutral. Capa: infra.

## 1. Problem

Falta un staging reproducible y aislado; QA valida en prod con datos reales.

## 2. Users And Areas

| User / Area | Need |
|---|---|
| QA | Entorno estable de validacion |
| DevOps | IaC reproducible y rollback |

## 3. Goal

Recrear staging desde cero en < 30 min, con 0 secretos en el repo y aislamiento total de prod, en 30 dias.

## 4. Scope

Included:

- Modulo IaC para staging (red, computo, almacenamiento).
- Matriz de entornos (dev/stage/prod) y SLO de staging.
- Gestion de secretos externalizada.

Excluded:

- Volumen de prod, datos reales, DR/multi-region.

## 5. Requirements

- REQ-001: The IaC module shall aprovisionar staging de forma idempotente.
- REQ-002: The pipeline shall fallar si detecta un secreto en el repo.
- REQ-003: The IaC module shall permitir destroy/recreate seguro en staging.
- REQ-004: Staging shall estar aislado a nivel de red respecto a prod.

## 6. RACI

- Accountable: `DevOps (DO)`
- Responsible: `Infra`
- Consulted: `Security, Architecture`
- Informed: `QA, Product`

## 7. Layer Profile

Use:

- infra

## 8. Risks

| Risk | Impact | Mitigation |
|---|---|---|
| Secreto en IaC | High | REQ-002 scan en CI |
| Drift vs prod | Med | IaC fuente unica |

## 9. Acceptance Criteria

- [ ] `apply` aprovisiona staging idempotente (segundo apply sin cambios).
- [ ] Un secreto en el repo hace fallar el pipeline.
- [ ] `destroy` + `apply` recrea staging en < 30 min.
- [ ] Staging no alcanza recursos de prod (red aislada).

## Plan De Pruebas

Ver `cp3-implementation-plan.md` y `../../templates/test-plan-template.md`.
