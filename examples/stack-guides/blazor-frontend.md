# Blazor Frontend Guide (CP3)

Anexo operativo cuando `team-bootstrap/project-profile.local.yml` declara:

```yaml
runtime:
  frontend: blazor
  frontend_language: csharp
```

El layer pack `frontend` sigue generico (`web-ui`, solo payload, sin acceso directo a BD). Esta guia especializa **como planificar e implementar** la UI en Blazor sin cambiar contratos ni gates.

## Cuando Usarla

- CP3 de una feature con capa frontend activa en Blazor (Server o WebAssembly).
- El contrato de API/payload (CP2) ya esta definido; aqui se baja a solucion Blazor.

## Hosting Model (decidir en CP3)

| Modelo | Cuando | Nota |
|---|---|---|
| Blazor Server | latencia baja al servidor, estado en server | conexion SignalR viva |
| Blazor WebAssembly | offline parcial, carga en cliente | cliente consume API por HTTP |
| Auto (.NET 8+) | mezcla segun componente | evalua por feature |

## Estructura De Solucion Sugerida

```text
Web/
  Components/          # componentes razor reutilizables
  Pages/               # rutas (.razor)
  Features/<feature>/  # vista + estado de la feature
  Services/            # clientes de API tipados (HttpClient)
  Shared/              # layout, validacion
wwwroot/
tests/
  Web.bUnit.Tests/     # tests de componente (bUnit)
  Web.E2E/             # Playwright (opcional)
```

## Tareas Tipicas En CP3

| Tarea | Donde | Evidencia |
|---|---|---|
| Estados de UI (vacio/cargando/error/listo) | Pages/Components | bUnit |
| Consumo de contrato API | Services (HttpClient tipado) | integration/contract test |
| Validacion de formularios | Shared (DataAnnotations/FluentValidation) | unit |
| Accesibilidad (roles, foco) | Components | checklist a11y |
| Manejo de errores del API | Services | tests negativos |
| Sin secretos en WASM | Services/config | revision SEC |

## Gates Del Layer Pack (sin cambios)

- estados de UI cubiertos · accesibilidad basica · contrato API confirmado.
- `safe_logs` / sin secretos en el bundle (especialmente WASM, todo es publico).
- `trust5` — checklist completo en CP4.

## Referencias En El Paquete

- Contrato generico: `../../layer-packs/frontend/QUICKSTART.md`
- Ejemplo triple (API + Blazor + MAUI): `../feature-shift-handover/`
- Backend que la sirve: `dotnet-core-backend.md`
- Plantilla CP3: `../../templates/implementation-plan-template.md`

## Regla

Si el `runtime.frontend` no es `blazor`, usa la guia del stack correspondiente (p. ej. `nextjs-frontend.md`) o documenta el stack en CP3 segun el perfil local.
