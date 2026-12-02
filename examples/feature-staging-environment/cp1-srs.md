# SRS (CP1)

**Status:** approved  
**Feature:** `staging-environment`  
**Owner:** `DevOps (DO)`  
**Date:** `2026-06-02`  
**Intake:** `cp0-intake.md`

> Ejemplo ficticio y neutral. Capa: infra.

## 1. Problem

No existe un entorno de staging; QA valida en produccion con datos reales, lo que crea riesgo de seguridad y de estabilidad.

## 2. Users And Needs

| User / Area | Need | Priority |
|---|---|---|
| QA | Entorno estable para validar antes de prod | must |
| DevOps | Aprovisionamiento reproducible y rollback | must |
| Security | Sin datos reales ni secretos hardcoded | must |

## 3. Vision

Un staging definido como IaC, reproducible en una sola corrida, con paridad de topologia a prod y datos sinteticos.

## 4. Needs (Functional)

- NEED-001: Aprovisionar staging desde codigo (IaC), idempotente.
- NEED-002: Secretos via gestor, nunca en el repo.
- NEED-003: Destruir/recrear el entorno de forma segura.

## 5. Needs (Non-Functional)

| Type | Need | Target |
|---|---|---|
| Reproducibility | Recrear desde cero | < 30 min |
| Availability | Disponibilidad de staging | 99% (horario laboral) |
| Security | Aislamiento de red respecto a prod | total |

## 6. Risks

| Risk | Impact | Likelihood | Mitigation |
|---|---|---|---|
| Fuga de secretos en IaC | High | Med | Gestor de secretos + scan en CI |
| Drift respecto a prod | Med | High | IaC como fuente unica + revision periodica |

## 7. Traceability Matrix

| NEED | Source (CP0) | Future REQ (CP2) | Verification |
|---|---|---|---|
| NEED-001 | despliegues manuales | REQ-001 | plan/apply en CI |
| NEED-002 | politica de secretos | REQ-002 | scan de secretos |
| NEED-003 | falta de rollback | REQ-003 | destroy en entorno no-prod |

## 8. Human Approval

- [x] Validado con accountable.
- Approved by: `DevOps (DO)` — Date: `2026-06-02`

## Gate CP1 -> CP2

- [x] Problema, necesidades, riesgos y trazabilidad listos; aprobacion registrada.
