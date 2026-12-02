# Spec

**Change:** `api-rate-limit`  
**Stage:** specify (CP2)

> Ejemplo ficticio y neutral. Estructura canonica: `../../../templates/spec-template.md`.

## Requirements

- REQ-001: When una cuenta supera N solicitudes por minuto, the system shall responder 429 con `Retry-After`.
- REQ-002: The system shall contar el limite por cuenta (no por IP).
- REQ-003: The system shall exponer headers `X-RateLimit-Limit` y `X-RateLimit-Remaining`.
- REQ-004: The system shall iniciar en modo observacion (loguea, no bloquea) por 7 dias.

## RACI

- Accountable: `Product (PM)` (unico)
- Responsible: `Backend`
- Consulted: `Security, QA`
- Informed: `DevOps`

## Acceptance Criteria

- [ ] Una cuenta por encima del limite recibe 429 con `Retry-After`.
- [ ] Headers de rate limit presentes en respuestas.
- [ ] En modo observacion no se bloquea, solo se loguea.

## Test Plan

Ver `../../../templates/test-plan-template.md`.

## Gate CP2 -> CP3

- [x] Requisitos, criterios y plan de pruebas aprobados.
