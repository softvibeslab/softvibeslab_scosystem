# CP0-CP5 vs ai-specs: cuándo usar cada modo

> Revisión: 2026-12-02 · Softlab 1.0.0

El Softlab ofrece **dos pipelines** para llevar una iniciativa de idea a entrega. Ambos comparten principios (TRUST 5, contratos, evidencia), pero difieren en estructura de carpetas y ritmo.

## Resumen

| Criterio | CP0-CP5 (`work/features/`) | ai-specs (`ai-specs/changes/`) |
|---|---|---|
| **Ideal para** | Features de producto multi-capa, gates formales, equipos con CP0-CP5 ya adoptado | Cambios acotados, iteración rápida con IA, equipos que ya usan spec-driven AI |
| **Artefactos** | `cp0-intake` .. `cp5-closure` + ADR, risk register, etc. | `proposal` -> `spec` -> `design` -> `tasks` -> `verification-summary` |
| **Scaffold fuente** | `install/scaffold-feature.*` | `install/scaffold-ai-spec.*` |
| **Scaffold instalado** | `.softlab/install/scaffold-feature.*` | `.softlab/install/scaffold-ai-spec.*` |
| **Salida instalada** | `work/features/` en la raíz del producto | `ai-specs/changes/` en la raíz del producto |
| **Ejemplo** | `examples/feature-shift-handover/` | `examples/ai-spec-api-rate-limit/` |
| **CI producto** | Valida `work/features/` (gate SPEC) | No sustituye CP0-CP5 salvo que el equipo lo decida en ADR |
| **Repo Paths** | Obligatorio en CP3 (`cp3-implementation-plan`) | Obligatorio en `design.md` si hay codigo (equivalente CP3) |

## Usa CP0-CP5 cuando

- La feature toca **varias capas** (backend + frontend + MAUI, etc.).
- Necesitas **checkpoints con aprobación humana** (Producto, Arquitectura, QA, Seguridad).
- El equipo ya declaró `active_layers` y `runtime` en `project-profile.local.yml`.
- Quieres trazabilidad completa: SRS, spec, plan de implementación, validación, cierre.
- Vas a enlazar **spec y código** con Repo Paths y las reglas de capa de tu IDE/copilot.

## Usa ai-specs cuando

- El cambio es **acotado** (un endpoint, una regla de negocio, un refactor con contrato claro).
- El flujo lo lidera la **IA con revisión humana** en cada artefacto ai-specs.
- No necesitas todos los checkpoints CP0-CP5 para esta entrega (pero TRUST 5 sigue aplicando).
- Quieres prototipar rápido antes de promover a una feature CP0-CP5 formal.

## Mantenimiento operativo

PATH, herramientas, IDE, runtimes locales y rutas de repositorios no son una feature de
producto. Usa un contrato ligero o ai-specs cuando el ajuste modifica scripts gobernados;
usa CP0-CP5 si el trabajo supera dos días o requiere coordinación y evidencia formal.

## Promover de ai-specs a CP0-CP5

Si un cambio ai-specs crece o toca varias capas:

1. Crea la iniciativa con `install/scaffold-feature.*` en el paquete fuente o
   `.softlab/install/scaffold-feature.*` en un producto instalado.
2. En CP0/CP1 referencia el `proposal.md` y `spec.md` de ai-specs como entrada.
3. En CP2 unifica el contrato (OpenAPI) como frontera única.
4. En CP3 copia tareas útiles de `tasks.md` y completa **Repo Paths**.
5. Registra la decisión en un ADR (`templates/adr-template.md` o
   `.softlab/templates/adr-template.md`).

Ver mapeo detallado: `ai-specs/mapping-cp0-cp5.md`.
La frontera de repositorios está definida en `docs/project-isolation.md`.

## Regla práctica

- **Producto nuevo o feature mayor (> 2 días):** CP0-CP5.
- **Spike o cambio pequeño con IA:** ai-specs; promover si escala.
- **Mantenimiento operativo gobernado:** contrato ligero; CP0-CP5 si crece.
- **Nunca duplicar** dos carpetas activas para la misma iniciativa sin ADR que diga cuál es la fuente de verdad.
