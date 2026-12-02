# Design

**Change:** `api-rate-limit`  
**Stage:** design (CP3)

> Ejemplo ficticio y neutral. Equivalente CP3: contratos + Repo Paths.

## Approach

Middleware de rate limit con ventana deslizante por cuenta, contador en almacen rapido (cache). Modo observacion via feature flag antes de bloquear.

## Contracts

| Contract | Producer | Consumer | Version |
|---|---|---|---|
| `error_model 429 + Retry-After` | backend | clientes | v1 |
| `rate_limit_headers` | backend | clientes | v1 |

## Repo Paths (spec <-> codigo)

| Layer | Repo / area | Path(s) | Runtime |
|---|---|---|---|
| backend | `generic-ops-api` | `src/Middleware/RateLimitMiddleware.cs`, `src/Infrastructure/RateLimitStore.cs`, `tests/Middleware/RateLimitTests.cs` | `api-services` |

## Layers Touched

- [x] backend
- [ ] frontend
- [ ] infra

## Risks / Rollback

- Riesgo: limite mal calibrado. Mitigacion: modo observacion 7 dias + metricas.
- Rollback: feature flag `rate_limit_enabled` apaga el bloqueo (vuelve a solo-log).

## Gate

- [x] Contratos versionados y acordados.
- [x] Repo Paths declarados para el middleware.
