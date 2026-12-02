# Softlab Neutral Core

> Versión **1.0.0** · Revisión documental **2026-12-02**

## Proposito

Marco portable de **desarrollo guiado por especificacion (SDD)** para equipos multi-capa. Ayuda a desarrollar funcionalidades nuevas y ajustes de codigo con IA bajo el mismo proceso CP0-CP5, **sin depender de .NET, Next.js, MAUI ni ningun stack concreto**.

El stack lo declara cada equipo en `project-profile.local.yml`. Las guias en `examples/stack-guides/` son anexos opcionales.

## SDD en una frase

```text
Spec aprobada -> plan por capa (Repo Paths) -> codigo -> validacion -> cierre
```

Detalle: `docs/spec-driven-development.md`

## Experiencia De Entrada

`OPEN_ME_FIRST.html` — area, IDE y ruta de lectura recomendada.

## Que Incluye

| Area | Contenido |
|---|---|
| Core SDD | CP0-CP5, TRUST 5, principios (Spec Before Code), DoR/DoD |
| Capas genericas | backend, frontend, android, ios, maui, data, infra (extensible) |
| IA | Fuentes neutrales + adaptadores para Codex, Claude Code, Copilot, Cursor y otras herramientas |
| Plantillas | Intake, SRS, spec, plan, validacion, cierre + ADR, riesgos, pruebas |
| Ejemplos | Features ficticias que **ilustran el patron** (no prescriben stack) |
| Stack guides | Anexos CP3 por tecnologia (opcionales) |
| Verificacion | Gobierno agnostico + `run-quality-gates` con comandos del equipo |
| Adopcion | `install-into-project`, `bootstrap-project`, CI producto |

## Perfiles de ejemplo

| Archivo | Proposito |
|---|---|
| `project-profile.local.example.yml` | **Default agnostico** (api-services + web-ui) |
| `project-profile.local.example.dotnet.yml` | Opcional: .NET + Blazor + MAUI |
| `project-profile.local.example.polyglot.yml` | Opcional: C# + Python + Next.js + MAUI |

## Modos

- **CP0-CP5** — features y ajustes mayores: `work/features/`
- **ai-specs** — cambios acotados con IA: `ai-specs/changes/`

Ver `docs/cp0-cp5-vs-ai-specs.md`.

## Rutas según el contexto

- Paquete fuente: `core/`, `docs/`, `templates/`, `install/`.
- Producto instalado: `.softlab/core/`, `.softlab/docs/`,
  `.softlab/templates/`, `.softlab/install/`.
- En una adopción real, los expedientes viven en `work/features/` o
  `ai-specs/changes/` de la raíz del producto y se versionan allí. Nunca viven dentro
  de `.softlab/` ni en el repositorio central. Ver `docs/project-isolation.md`.

## Que No Incluye

Datos de cliente, credenciales, dumps ni código de producto real. Las fuentes crudas se
rechazan salvo excepciones explícitas en `install/neutral-allowlist.txt`.

## Resultado Esperado

Cualquier equipo declara su stack, crea una feature con `scaffold-feature`, recorre CP0-CP5 con IA y entrega con trazabilidad y gates — mismo patron en cualquier lenguaje.
