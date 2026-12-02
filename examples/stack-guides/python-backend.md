# Python Backend Guide (CP3)

Anexo operativo cuando `team-bootstrap/project-profile.local.yml` declara backend (o uno de sus servicios) en Python:

```yaml
runtime:
  backend: [dotnet-core, python]   # poliglota; este anexo cubre el servicio Python
  backend_language: [csharp, python]
```

El layer pack `backend` sigue generico (`api-services`). Usa esta guia para el/los **servicio(s) Python**, tipicamente requerimientos de datos/ML o reglas donde Python conviene. No cambia contratos ni gates.

## Cuando Usarla

- CP3 de una feature cuyo servicio backend se implementa en Python.
- El contrato API (CP2) ya esta definido; aqui se baja a solucion Python.
- Coexiste con servicios .NET (ver `dotnet-core-backend.md`): mismo contrato, distinto runtime.

## Estructura De Solucion Sugerida

```text
app/
  api/                 # FastAPI routers / endpoints
  application/         # casos de uso, schemas (pydantic), validacion
  domain/              # entidades y reglas (si aplica)
  infrastructure/      # repositorios, clientes HTTP, ORM (SQLAlchemy)
tests/
  integration/
  unit/
pyproject.toml
```

## Tareas Tipicas En CP3

| Tarea | Donde | Evidencia |
|---|---|---|
| Endpoints segun contrato OpenAPI | api (FastAPI) | schema test / OpenAPI generado |
| Validacion de input | application (pydantic) | unit + integration |
| Persistencia | infrastructure (SQLAlchemy/driver) | migracion + tests |
| Modelo de errores consistente | api | integration tests |
| Idempotencia (si aplica) | application | test de reintento |
| Logs estructurados sin PII | api | revision SEC |
| Health checks | api | smoke en CI |

## Gates Del Layer Pack (sin cambios)

- `versioned_contract` — OpenAPI publicado o acordado con frontend/otros servicios.
- `integration_tests` — pytest + httpx/TestClient o equivalente.
- `safe_logs` — logging estructurado sin datos sensibles.
- `idempotency_review` — cuando el cliente reintente.
- `trust5` — checklist completo en CP4.

## Interoperabilidad (poliglota)

- El **contrato (CP2) es la frontera**: C# y Python exponen el mismo OpenAPI/eventos.
- Define que servicio es dueno de cada endpoint en CP3; evita duplicar logica entre runtimes.
- Comparte tipos via el contrato, no via codigo: cada runtime genera sus modelos.

## Referencias En El Paquete

- Contrato generico: `../../layer-packs/backend/QUICKSTART.md`
- Variante .NET del mismo layer: `dotnet-core-backend.md`
- Plantilla CP3: `../../templates/implementation-plan-template.md`

## Regla

Si el servicio no es Python, usa la guia del runtime correspondiente segun `runtime.backend` del perfil local.
