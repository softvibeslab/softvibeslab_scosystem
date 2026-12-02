# ADR 0001 - Aggregate Grain

**Status:** accepted  
**Date:** `2026-05-20`  
**Owner:** `Data (DATA)`

> Ejemplo ficticio y neutral.

## Context

El dataset puede agregarse a distintos niveles. Granularidad muy fina expone datos casi individuales; muy gruesa pierde utilidad analitica.

## Decision

Publicar al grano **dia x producto x region**, sin identificadores de cliente.

## Consequences

### Positive

- Consistencia entre tableros y sin PII.
- Volumen manejable (< 5M filas/corrida).

### Negative

- No permite drill-down a transaccion individual (queda en el sistema transaccional).

### Neutral

- Requiere regla de unicidad por la triada de grano.

## Alternatives

| Alternative | Reason Accepted / Rejected |
|---|---|
| Grano transaccional | Rechazado: expone datos individuales y eleva volumen |
| Grano dia/producto/region | Aceptado: cumple NEED-001 sin PII |

## Validation

- Test de unicidad y de agregacion en `cp4-validation.md`.
