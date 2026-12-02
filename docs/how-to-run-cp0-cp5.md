# Cómo ejecutar CP0–CP5

> Revisión: 2026-12-02 · Softlab 1.0.0

Guía operativa del ciclo SDD. La definición normativa está en [Feature Lifecycle](../core/feature-lifecycle.md) y los criterios de entrada/salida en [Definition of Ready / Done](../core/definition-of-ready-done.md).

## Antes de empezar

- Lee `AGENTS.md` y el perfil `team-bootstrap/project-profile.local.yml` (paquete fuente)
  o `.softlab/team-bootstrap/project-profile.local.yml` (producto instalado).
- Confirma capas, repos, `runtime.<capa>` y bloques de `verification`.
- Decide si es feature de producto, cambio acotado o mantenimiento operativo.
- Toda iniciativa mayor a dos días usa CP0–CP5.
- Toda decisión técnica relevante requiere ADR.
- No se implementa antes de aprobar CP2.

> PATH, herramientas locales, IDE y rutas de una máquina son mantenimiento operativo. Si cambian scripts gobernados, usa un contrato ligero; no los presentes como funcionalidad del producto.

## Resumen del ciclo

| Checkpoint | Entrada | Salida principal | Gate |
|---|---|---|---|
| CP0 Intake | ticket, conversación, reunión o archivos | contexto, fuentes, no-goals, responsable | contexto ubicado |
| CP1 SRS | CP0 | problema, necesidades, riesgos, trazabilidad | aprobación humana |
| CP2 SPEC | CP1 aprobado | REQ/NFR, seguridad, RACI, criterios y pruebas | contrato aprobado |
| CP3 Plan | CP2 aprobado | tareas, contratos, Repo Paths, gates y rollback | plan implementable |
| CP4 Validation | implementación completa | pruebas, hallazgos, TRUST 5 y decisión | evidencia aceptada |
| CP5 Closure | decisión CP4 | memoria, aprendizaje y backlog | cierre registrado |

## CP0 — Intake

Plantilla: [intake-template.md](../templates/intake-template.md)

Registra:

- solicitud y fuente;
- contexto verificable;
- preguntas abiertas;
- no-goals;
- capas preliminares;
- accountable y áreas consultadas;
- tamaño estimado.

Salida: `cp0-intake.md`.

Gate:

- contexto y fuentes ubicados;
- no-goals explícitos;
- accountable preliminar definido;
- preguntas abiertas visibles.

## CP1 — SRS

Plantilla: [srs-template.md](../templates/srs-template.md)

Define el problema sin adelantar una solución:

- usuarios/áreas y necesidades;
- necesidades funcionales `NEED-`;
- necesidades no funcionales;
- riesgos y mitigaciones;
- matriz de trazabilidad hacia futuros `REQ-`;
- aprobación humana.

Salida: `cp1-srs.md`.

Gate: el accountable valida problema, necesidades, riesgos y trazabilidad.

## CP2 — SPEC

Plantillas:

- [spec-template.md](../templates/spec-template.md)
- [test-plan-template.md](../templates/test-plan-template.md)
- [threat-model-template.md](../templates/threat-model-template.md), si toca autenticación, datos sensibles o superficie externa

Define:

- alcance incluido y excluido;
- requisitos `REQ-` y `NFR-`;
- seguridad y privacidad;
- RACI;
- capas afectadas;
- criterios de aceptación medibles;
- plan inicial de pruebas.

Salida: `cp2-spec.md`.

Gate: aprobación humana explícita. CP2 es la frontera del contrato; no se inventan endpoints, rutas ni modelos fuera de él.

## CP3 — Implementation Plan

Plantilla: [implementation-plan-template.md](../templates/implementation-plan-template.md)

Antes de planear, lee `runtime.<capa>` y selecciona la guía correspondiente en [stack-guides](../examples/stack-guides/README.md).

Incluye:

- tareas por capa y responsable;
- dependencias y contratos;
- **Repo Paths** entre spec, código y pruebas;
- estrategia de rama;
- comandos de `verification`;
- evidencia esperada;
- despliegue y rollback.

Salida: `cp3-implementation-plan.md`.

Gate: el plan permite implementar sin volver a inventar el contrato.

## CP4 — Validation

Plantilla: [validation-report-template.md](../templates/validation-report-template.md)

Ejecuta controles proporcionales al riesgo:

```bash
# Paquete fuente
./install/verify-governance.sh . --feature work/features/<carpeta> --strict
./install/run-quality-gates.sh team-bootstrap/project-profile.local.yml .
```

```bash
# Repo con instalación
.softlab/install/verify-governance.sh .softlab \
  --feature work/features/<carpeta> \
  --strict
.softlab/install/run-quality-gates.sh \
  .softlab/team-bootstrap/project-profile.local.yml \
  .
```

```powershell
# Repo con instalación en Windows
pwsh -File .softlab/install/verify-governance.ps1 `
  -RootDir .softlab `
  -FeatureDir work/features/<carpeta> `
  -Strict
pwsh -File .softlab/install/run-quality-gates.ps1 `
  -Profile .softlab/team-bootstrap/project-profile.local.yml `
  -RootDir .
```

Si CP2 declara endpoints y existe un archivo OpenAPI:

```bash
.softlab/install/verify-openapi.sh \
  work/features/<carpeta>/cp2-spec.md \
  path/to/openapi.yaml
```

Registra:

- comandos y resultados;
- criterios de aceptación;
- hallazgos y waivers;
- revisión de seguridad;
- TRUST 5;
- decisión de avance.

Salida: `cp4-validation.md`.

Gate: TRUST 5 completo o waiver aprobado; gates requeridos en verde.

## CP5 — Closure

Plantilla: [closure-template.md](../templates/closure-template.md)

Registra:

- decisión final;
- alcance entregado y pendiente;
- evidencia enlazada;
- ADRs y decision log;
- aprendizajes;
- riesgos residuales;
- siguiente backlog.

Actualiza el dashboard:

```bash
.softlab/install/build-features-dashboard.sh
```

Salida: `cp5-closure.md`.

Gate: memoria compartida guardada y estado final visible.

## Verificación rápida del expediente

```bash
.softlab/install/verify-governance.sh .softlab \
  --feature work/features/<carpeta> \
  --strict
```

El validador comprueba CP0–CP5 y contenido mínimo. La aprobación, la calidad técnica y la suficiencia de evidencia siguen siendo responsabilidad humana.

## Referencias

- [Cómo iniciar una iniciativa](how-to-start-a-feature.md)
- [CP0–CP5 vs ai-specs](cp0-cp5-vs-ai-specs.md)
- [TRUST 5](how-to-validate-trust5.md)
- [Gates de calidad](verification-gates.md)
- [Ejemplos](../examples/README.md)
