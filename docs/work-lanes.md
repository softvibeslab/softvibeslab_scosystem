# Carriles de trabajo: qué hacer según lo que quieres construir

> Revisión: 2026-10-13 · Softlab (Unreleased, posterior a 1.0.0)

Cada petición toma un carril. El agente lo elige, lo declara en una línea y tú puedes
pedir otro. Regla canónica: `rules-neutral/workflow-lanes.md`. Tests primero:
`rules-neutral/workflow-tdd.md`.

En un producto instalado, antepone `.softlab/` a las rutas de gobierno (`install/`,
`templates/`, `core/`). Los expedientes siempre quedan en `work/features/` o
`ai-specs/changes/` de la raíz del producto.

## Elige el carril

| Quiero… | Carril | Artefacto |
|---|---|---|
| Entender, comparar, auditar o revisar algo | Respuesta | Ninguno (solo lectura) |
| Enriquecer una historia o requerimiento y estimarlo para una cotización, sin desarrollar | Descubrimiento | `work/stories/<fecha>-<slug>.md` (`/enrich` + `/estimate`) |
| Corregir un bug en una capa | FTD | `work/features/<fecha>-<slug>/ftd.md` |
| Una historia pequeña sin contrato nuevo (texto, validación, regla interna, ajuste de UI) | FTD | `ftd.md` |
| Un cambio acotado con contrato claro (un endpoint, una regla expuesta) | Contrato · ai-specs | `ai-specs/changes/<cambio>/` |
| Una feature multi-capa, con datos, auth o más de 2 días | Contrato · CP0-CP5 | `work/features/<fecha>-<slug>/cp0..cp5` |

**Escala de FTD a Contrato si aplica cualquiera:** más de una capa, contrato nuevo o
cambiado, esquema o migraciones, auth/autorización/datos sensibles, dependencia nueva,
decisión que amerita ADR, más de 2 días. Si aparece a mitad de un FTD, para y escala; el
`ftd.md` se vuelve insumo del intake.

## Recorrido Descubrimiento (enriquecer y cotizar)

```bash
./install/scaffold-feature.sh --story pago-con-qr          # o -Story -Slug en PowerShell
```

1. `/enrich` llena el expediente: preguntas por categoría con recomendación, diseño,
   criterios de aceptación, escenarios (incluye UAT) y datos de prueba (simulados si no los
   hay) para que el PO los acepte.
2. `/estimate` agrega la sección de estimación: PERT por actividad, contingencia por
   incertidumbre, supuestos, exclusiones y condiciones de re-estimación.
3. No se escribe código. Si la cotización se aprueba, la misma historia pasa a FTD o
   Contrato; para desarrollar en Contrato debe quedar LISTA (`install/verify-story.*`).

Guía y banco de preguntas: `docs/story-readiness.md`.

## Recorrido FTD (historia pequeña o bug)

```bash
./install/scaffold-feature.sh --ftd fix-discount-rounding
```

```powershell
pwsh -File ./install/scaffold-feature.ps1 -Ftd -Slug fix-discount-rounding
```

1. Llena **Claridad** (solicitud, entendimiento, "Hecho cuando" y las preguntas necesarias,
   respondidas) y luego **Intención**, **Alcance** y **Escalamiento**, antes de tocar código.
   Un FTD no requiere historia enriquecida.
2. **Checklist en pares**: `T01-test` (falla por la razón esperada) y `T01-impl` (pasa).
3. **RED**: escribe la prueba, córrela con `verification.test_cmd` y registra la salida.
4. **GREEN**: implementa lo mínimo, corre la suite completa y registra la salida.
5. **TRUST 5** de alcance FTD (sección del documento).
6. Valida:

```bash
./install/verify-governance.sh . --feature work/features/<fecha>-<slug> --strict
```

Skill: `/ftd`. Ejemplo completo: `examples/ftd-fix-discount-rounding/ftd.md`.

## Recorrido CP0-CP5 (feature)

Skill: `/feature`. Guía detallada: [Cómo ejecutar CP0–CP5](how-to-run-cp0-cp5.md). Lo que
cambia con los tests primero:

| Checkpoint | Qué se agrega |
|---|---|
| CP2 SPEC | Cada criterio de aceptación es verificable y apunta a una prueba con nombre |
| CP3 Plan | Tareas en pares `Txx-test` / `Txx-impl` con su comando y la razón esperada del rojo |
| Implementación | Se ejecutan los pares en orden: RED, GREEN, refactor |
| CP4 Validation | Tabla **Evidencia TDD** con filas RED y GREEN observadas por par |
| CP5 Closure | TRUST 5 *Tested* exige esa evidencia; `--strict` la verifica |

## Recorrido ai-specs (cambio acotado con contrato)

`install/scaffold-ai-spec.*`. `tasks.md` usa los mismos pares y `verification-summary.md`
registra la evidencia RED/GREEN. Criterio de elección: [CP0–CP5 vs ai-specs](cp0-cp5-vs-ai-specs.md).

## Lo que el agente no decide solo

En cualquier carril que cambia código:

- **Lo no pedido es una decisión pendiente.** Una mejora, endurecimiento de seguridad,
  comportamiento extra o cambio de requisito que nadie solicitó no se implementa: se anota en
  el documento de la feature con qué, por qué y recomendación, y lo decide una persona. Un
  requisito pedido tampoco se omite "por seguridad" sin preguntar.
- **Lo irreversible lo confirma una persona.** En Claude Code, el guard de comandos detiene
  `git push --force`, `git reset --hard`, `rm -rf` sobre el proyecto, SQL sin `WHERE` y
  similares hasta que alguien confirme.

Detalle y ejemplos: [command-guard.md](command-guard.md).

## Qué verifica cada gate

| Gate | Qué exige | Dónde corre |
|---|---|---|
| `verify-governance --feature <carpeta>` | FTD: secciones Intención, Alcance, Checklist, Evidencia y Siguiente. CP0-CP5: los seis artefactos | Local |
| `verify-governance --feature <carpeta> --strict` | Además: al menos una fila RED y una GREEN con resultado observado, o `Excepcion TDD: <razón>` | Local |
| `verify-governance --changed-since origin/<base> --strict` | Lo mismo, solo para las features que toca el PR (las cerradas sin cambios no se re-evalúan) | CI del producto (`--with-ci`) |
| `/trust5` | Checklist con evidencia ejecutada | Agente |
| `build-adapters --check` | Las reglas llegan sin drift a todas las herramientas | Local, pre-commit, CI |

## Todas las herramientas de IA reciben las mismas reglas

Las reglas siempre activas de `rules-neutral/` (gobernanza, carriles, TDD) se generan con
`install/build-adapters.*`:

| Herramienta | Dónde las lee |
|---|---|
| Claude Code | `.claude/rules/` (y skills `/enrich`, `/estimate`, `/test-plan`, `/ftd`, `/feature`, `/qa-validate`, `/document`, `/trust5`) |
| Codex, Aider y agentes que leen `AGENTS.md` | Bloque `softlab:workflow` en `AGENTS.md` |
| Cursor | `.cursor/rules/softlab-workflow.mdc` (`alwaysApply`) y `.cursorrules` |
| Gemini CLI | Bloque en `GEMINI.md` |
| GitHub Copilot | Bloque en `.github/copilot-instructions.md` |
| Windsurf, Cline, Continue | Bloque en `.windsurfrules`, `.clinerules`, `.continue/rules/softlab.md` |

Edita la regla en `rules-neutral/`, nunca dentro del bloque. `build-adapters --check` falla
si alguien edita el bloque a mano.

**Límite honesto:** en esta versión las reglas guían al agente pero ningún hook las impone
en el momento. Lo que sí se impone es lo que verifican los gates de la tabla anterior.
