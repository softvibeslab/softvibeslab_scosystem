# Layer Packs

Cada capa especializa el mismo patron del Softlab. Todas comparten estructura;
solo cambian el runtime, los contratos, los gates y la evidencia.

> Las capas listadas abajo son **ejemplos, no el limite**. El catalogo es extensible: tu equipo
> declara sus capas activas en `../team-bootstrap/project-profile.yml`. Para crear una capa
> nueva usa `../install/scaffold-layer.sh <nombre> <runtime>` (parte de `_template/`) o sigue
> `../docs/how-to-create-layer-pack.md`. La metodologia (`core/`, `templates/`, `AGENTS.md`) no
> menciona stacks; los layer packs son plug-ins.

## Patron Compartido

```text
entrada -> ia guia -> requerimiento -> diseno y plan -> validacion -> entrega
```

## Capas

| Capa | Runtime | Acceso directo a BD |
|---|---|---|
| `android` | kotlin-compose | si (almacen local) |
| `backend` | api-services | si (BD servidor) |
| `frontend` | web-ui | no (solo payload) |
| `ios` | swift-swiftui | si (almacen local) |
| `maui` | dotnet-maui | si (storage local) |
| `data` | pipelines-warehouse | si (datos curados) |
| `infra` | iac-platform | no (config y plataforma) |

## Archivos Iguales En Toda Capa

- `LAYER_PROFILE.yml` - perfil, agentes, contratos, gates, contexto de datos y outputs.
- `QUICKSTART.md` - patron, objetivo, lectura, agentes, artefactos y gates.
- `CHECKLISTS.md` - checkpoints CP0-CP5 especializados.
- `DATABASE_CONTEXT.md` - como esa capa toca datos, sin esquema real.

## Como Trabajar

1. Abre el `QUICKSTART.md` de tu capa.
2. Lee `LAYER_PROFILE.yml`, `CHECKLISTS.md` y `DATABASE_CONTEXT.md`.
3. Avanza por CP0-CP5 segun `../core/feature-lifecycle.md`.
4. Cierra con TRUST 5 (`../core/trust5-checklist.md`).

Para crear una capa nueva sin romper el patron, sigue `../docs/how-to-create-layer-pack.md`.
