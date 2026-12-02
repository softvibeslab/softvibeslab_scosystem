# ADR 0001 - Staging Parity

**Status:** accepted  
**Date:** `2026-06-03`  
**Owner:** `Architecture (ARCH)`

> Ejemplo ficticio y neutral.

## Context

Staging puede replicar prod a escala completa (caro, lento) o mantener la misma topologia a menor escala. Se necesita paridad util sin el costo de prod.

## Decision

Staging usa **la misma topologia que prod pero a menor escala**, con datos sinteticos.

## Consequences

### Positive

- Detecta problemas de integracion/topologia a bajo costo.
- Recreate rapido (< 30 min).

### Negative

- No detecta problemas que solo aparecen al volumen de prod (se cubren con pruebas de carga aparte).

### Neutral

- Requiere mantener la topologia sincronizada via IaC.

## Alternatives

| Alternative | Reason Accepted / Rejected |
|---|---|
| Paridad completa con prod | Rechazado: costo y tiempo altos |
| Topologia identica, menor escala | Aceptado: paridad util y reproducible |

## Validation

- Pruebas de idempotencia, recreate y aislamiento en `cp4-validation.md`.
