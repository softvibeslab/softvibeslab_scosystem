# Next.js Frontend Guide (CP3)

Anexo operativo cuando `team-bootstrap/project-profile.local.yml` declara:

```yaml
runtime:
  frontend: nextjs
  frontend_language: typescript
```

El layer pack `frontend` sigue generico (`web-ui`, solo payload, sin acceso directo a BD). Esta guia especializa **como planificar e implementar** la UI en Next.js sin cambiar contratos ni gates.

## Cuando Usarla

- CP3 de una feature con capa frontend activa en Next.js.
- El contrato de API/payload (CP2) ya esta definido; aqui se baja a solucion Next.

## Estructura De Solucion Sugerida

```text
app/                   # App Router (rutas, layouts, server components)
  (features)/<feature>/
components/            # UI reutilizable
lib/                   # clientes de API, helpers
hooks/                 # estado y data fetching
tests/
  e2e/                 # Playwright
  unit/                # Vitest/Jest + Testing Library
```

Decide por feature: Server Components vs Client Components; data fetching en server cuando se pueda.

## Tareas Tipicas En CP3

| Tarea | Donde | Evidencia |
|---|---|---|
| Estados de UI (vacio/cargando/error/listo) | app + components | tests de componente |
| Consumo de contrato API | lib (cliente tipado) | contract/integration test |
| Accesibilidad (roles, foco, contraste) | components | checklist a11y |
| Responsive | components | evidencia visual |
| Manejo de errores del API | hooks/lib | tests negativos |
| Sin secretos en el cliente | lib/env | revision SEC |

## Gates Del Layer Pack (sin cambios)

- estados de UI cubiertos · accesibilidad basica · contrato API confirmado.
- `safe_logs` / sin secretos en el bundle del cliente.
- `trust5` — checklist completo en CP4.

## Referencias En El Paquete

- Contrato generico: `../../layer-packs/frontend/QUICKSTART.md`
- Ejemplo API + web: `../feature-notification-preferences/`
- Plantilla CP3: `../../templates/implementation-plan-template.md`

## Regla

Si el `runtime.frontend` no es `nextjs`, usa la guia del stack correspondiente o documenta el stack en CP3 segun el perfil local.
