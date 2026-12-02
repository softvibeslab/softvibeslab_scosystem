# .NET Core Backend Guide (CP3)

Anexo operativo cuando `team-bootstrap/project-profile.local.yml` declara:

```yaml
runtime:
  backend: dotnet-core
  backend_language: csharp
```

El layer pack `backend` sigue siendo generico (`api-services`). Esta guia especializa **como planificar e implementar** en CP3 sin cambiar contratos ni gates.

## Cuando Usarla

- CP3 (`implementation-plan`) de una feature con capa backend activa.
- El contrato API (CP2) ya esta definido; aqui se baja a solucion .NET.

## Estructura De Solucion Sugerida

```text
src/
  Api/                 # ASP.NET Core (minimal APIs o controllers)
  Application/         # casos de uso, DTOs, validacion
  Domain/              # entidades y reglas de dominio (si aplica)
  Infrastructure/        # EF Core, HTTP clients, repositorios
tests/
  Api.IntegrationTests/
  Application.UnitTests/
```

Ajusta nombres a tu repo; manten separacion contrato API / implementacion interna.

## Tareas Tipicas En CP3

| Tarea | Donde | Evidencia |
|---|---|---|
| Endpoints segun contrato OpenAPI | Api | contract test / Swagger |
| Validacion de input | Application + Api | unit + integration |
| Persistencia (EF Core) | Infrastructure | migracion + tests |
| Modelo de errores (ProblemDetails) | Api | integration tests |
| Idempotencia (si aplica) | Application | test de reintento |
| Logs estructurados sin PII | Api | revision SEC |
| Health checks | Api | smoke en CI |

## Gates Del Layer Pack (sin cambios)

- `versioned_contract` — OpenAPI publicado o acordado con frontend/MAUI.
- `integration_tests` — xUnit + `WebApplicationFactory` o equivalente.
- `safe_logs` — Serilog/Application Insights sin datos sensibles.
- `idempotency_review` — cuando el cliente reintente (MAUI offline, etc.).
- `trust5` — checklist completo en CP4.

## Referencias En El Paquete

- Contrato generico: `../../layer-packs/backend/QUICKSTART.md`
- Ejemplo API + web: `../feature-notification-preferences/`
- Ejemplo API + MAUI: `../feature-work-order-sync/`
- Ejemplo triple (API + web + MAUI): `../feature-shift-handover/`
- Plantilla CP3: `../../templates/implementation-plan-template.md`

## Regla

Si el runtime no es `dotnet-core`, ignora esta guia y documenta el stack en CP3 segun `runtime.backend` del perfil local.
