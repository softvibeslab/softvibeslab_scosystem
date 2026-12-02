# ADR 0001 - MVVM And SQLite Abstraction

**Status:** accepted  
**Date:** `2026-06-06`  
**Owner:** `Architecture (ARCH)`

> Ejemplo ficticio y neutral.

## Context

La feature `work-order-sync` requiere cache local y sync en MAUI para Android y Windows. El backend ya publica `GET/PATCH /work-orders`. CP1 exige MVVM compartido (NEED-005) y trabajo offline (NEED-001/002).

## Decision

1. **MVVM estricto**: ViewModels sin referencia a controles; Pages solo binding.
2. **SQLite** detras de `ILocalWorkOrderStore`; sin SQL en ViewModels.
3. **Sin cambios de API** en backend; MAUI consume contrato v1 existente.
4. **Adapters** `ISecureStorageAdapter` por plataforma para tokens.

## Consequences

### Positive

- Misma logica en Android y Windows; tests unitarios en ViewModels y cola.
- Backend no despliega cambios; menor riesgo de regresion API.

### Negative

- Cache puede desactualizarse si supervisor edita en servidor (banner ultima sync).

### Neutral

- Requiere validacion explicita en dos plataformas MAUI (gate `cross_platform_validation`).

## Alternatives

| Alternative | Reason Accepted / Rejected |
|---|---|
| Preferences para ordenes | Rechazado: no escala a listas |
| Cambiar API con endpoint batch sync | Rechazado: no-goal CP0 |
| MVVM + SQLite abstraccion | Aceptado: cumple NEEDs y gates MAUI |

## Validation

- Unit tests ViewModels + UI Android/Windows en `cp4-validation.md`.
