# <Stack> Guide (CP3)

> Plantilla para una guia de implementacion por stack. Copia a `examples/stack-guides/<stack>.md`
> y especializa **como planificar e implementar en CP3** sin cambiar contratos ni gates.
> El layer pack sigue generico; el stack lo declara el equipo en `team-bootstrap/project-profile.local.yml`.

Anexo operativo cuando `project-profile.local.yml` declara:

```yaml
runtime:
  <capa>: <stack>
  <capa>_language: <lenguaje>   # si aplica
```

## Cuando Usarla

- CP3 (`implementation-plan`) de una feature con la capa `<capa>` activa.
- El contrato (CP2) ya esta definido; aqui se baja a solucion concreta.

## Estructura De Solucion Sugerida

```text
<estructura idiomatica del stack>
```

## Tareas Tipicas En CP3

| Tarea | Donde | Evidencia |
|---|---|---|
| `<tarea>` | `<modulo>` | `<test / artefacto>` |

## Gates Del Layer Pack (sin cambios)

- `<gate-1>` — `<como se cumple en este stack>`
- `trust5` — checklist completo en CP4.

## Referencias En El Paquete

- Contrato generico: `../../layer-packs/<capa>/QUICKSTART.md`
- Plantilla CP3: `../../templates/implementation-plan-template.md`

## Regla

Si el `runtime.<capa>` no es `<stack>`, ignora esta guia y documenta el stack en CP3 segun el perfil local.
