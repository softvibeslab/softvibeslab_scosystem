# .NET MAUI Guide (CP3)

Anexo operativo cuando `team-bootstrap/project-profile.local.yml` declara:

```yaml
runtime:
  maui: dotnet-maui
```

El layer pack `maui` sigue generico (`dotnet-maui`, storage local). Esta guia especializa **como planificar e implementar** la app cross-platform sin cambiar contratos ni gates.

## Cuando Usarla

- CP3 de una feature con capa MAUI activa (Android / iOS / Windows).
- El contrato de API (CP2) ya esta definido; aqui se baja a solucion MAUI con MVVM.

## Estructura De Solucion Sugerida

```text
App/
  Views/               # paginas XAML
  ViewModels/          # MVVM (CommunityToolkit.Mvvm)
  Models/              # modelos de dominio / DTO
  Services/            # ApiClient, almacenamiento local, sync
  Platforms/           # Android, iOS, Windows (adapters)
  Resources/
tests/
  App.UnitTests/       # ViewModels y servicios
  App.DeviceTests/     # opcional
```

## Tareas Tipicas En CP3

| Tarea | Donde | Evidencia |
|---|---|---|
| Pantallas y binding | Views + ViewModels | unit de ViewModel |
| Estado (vacio/cargando/error/listo) | ViewModels | unit |
| Cliente de API segun contrato | Services | integration/contract test |
| Persistencia local (SQLite) | Services | tests de repositorio |
| Sync / offline (cola, reintentos) | Services | test de sync (delega en `sync`) |
| Almacenamiento seguro | SecureStorage | revision SEC |
| Adapters por plataforma | Platforms/ | smoke por plataforma |

## Gates Del Layer Pack (sin cambios)

- MVVM y estados de UI cubiertos.
- contrato API confirmado · idempotencia/sync revisado cuando aplique.
- `SecureStorage` para datos sensibles (sin secretos en codigo).
- `trust5` — checklist completo en CP4.

## Referencias En El Paquete

- Contrato generico: `../../layer-packs/maui/QUICKSTART.md`
- Ejemplo backend + MAUI: `../feature-work-order-sync/`
- Ejemplo triple (API + Blazor + MAUI): `../feature-shift-handover/`
- Agente: `mobile-architect` (o `maui-app-specialist` para detalle MAUI)
- Plantilla CP3: `../../templates/implementation-plan-template.md`

## Regla

Si el `runtime.maui` no es `dotnet-maui`, documenta el stack en CP3 segun el perfil local. Para nativo, ver capas `android`/`ios` y sus guias.
