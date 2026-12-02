# Stack Guides

Guias de implementacion **por stack concreto** para CP3. Son anexos operativos: el layer pack
sigue generico (`api-services`, `web-ui`, etc.) y estas guias bajan a una tecnologia sin cambiar
contratos ni gates. El stack lo declara cada equipo en `team-bootstrap/project-profile.local.yml`
(`runtime.<capa>`).

> Las guias por stack viven aqui (no en `core/` ni `docs/`) para mantener el nucleo neutral:
> la metodologia no menciona stacks; las guias son ejemplos opcionales.

## Disponibles

| Stack | Capa | Guia |
|---|---|---|
| .NET Core | backend | `dotnet-core-backend.md` |
| Python (FastAPI) | backend | `python-backend.md` |
| Next.js | frontend | `nextjs-frontend.md` |
| Blazor | frontend | `blazor-frontend.md` |
| .NET MAUI | maui | `dotnet-maui.md` |

## Poliglota (capa con varios stacks)

Una capa puede usar **mas de un runtime** (p. ej. backend C# por defecto + Python para data/ML).
Se declara como lista en `runtime.<capa>` (ver `../../team-bootstrap/project-profile.yml`).
La frontera es el **contrato (CP2)**: todos los runtimes exponen el mismo OpenAPI/eventos; en CP3
se decide que servicio (y stack) implementa cada endpoint. Cada stack tiene su propia guia aqui.

## Agregar Una Guia

1. Copia `../../templates/stack-guide-template.md` a `examples/stack-guides/<stack>.md`.
2. Especializa estructura, tareas CP3 y como se cumplen los gates en ese stack.
3. No cambies contratos ni gates del layer pack: solo el "como".

Stacks candidatos: `node-backend`, `java-backend`, `go-backend`, `react-frontend`, `kotlin-android`, `swift-ios`.
