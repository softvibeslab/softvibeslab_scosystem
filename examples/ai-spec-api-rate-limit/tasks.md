# Tasks

**Change:** `api-rate-limit`  
**Stage:** task (CP3)

| ID | Layer | Task | Owner | Depends On | Status |
|---|---|---|---|---|---|
| T1 | backend | Contador ventana deslizante por cuenta | Backend | - | done |
| T2 | backend | Middleware 429 + Retry-After | Backend | T1 | done |
| T3 | backend | Headers X-RateLimit-* | Backend | T2 | done |
| T4 | backend | Feature flag modo observacion | Backend | T2 | done |

## Expected Evidence

| Gate | Evidence |
|---|---|
| integration_tests | suite de rate limit (429, headers, observacion) |
| safe_logs | logs sin datos sensibles |

## Gate CP3 -> CP4

- [x] Tareas con owner y dependencias.
- [x] Evidencia esperada declarada.
