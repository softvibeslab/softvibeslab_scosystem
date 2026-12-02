# ADR 0001 - Preferences By Account

**Status:** accepted  
**Date:** `2026-05-08`  
**Owner:** `Architecture (ARCH)`

> Ejemplo ficticio y neutral.

## Context

Las preferencias de notificacion pueden guardarse por dispositivo o por cuenta. CP1 (NEED-003) pide que la preferencia aplique en todos los dispositivos del usuario.

## Decision

Almacenar las preferencias **por cuenta** en backend, no por dispositivo.

## Consequences

### Positive

- Experiencia consistente entre dispositivos.
- Una sola fuente de verdad; menor complejidad de sincronizacion.

### Negative

- No permite preferencias distintas por dispositivo (descartado como no-goal).

### Neutral

- Requiere endpoint autorizado por cuenta.

## Alternatives

| Alternative | Reason Accepted / Rejected |
|---|---|
| Por dispositivo | Rechazado: contradice NEED-003 y es no-goal |
| Por cuenta | Aceptado: cumple NEED-003 con menor complejidad |

## Validation

- Test e2e multi-dispositivo (REQ-003) en `cp4-validation.md`.
