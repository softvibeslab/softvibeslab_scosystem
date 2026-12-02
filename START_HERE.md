# START HERE - Softlab Neutral Core

> Idioma: **Espanol** · [English](START_HERE.en.md)
>
> Versión: **1.0.0** · Revisión: **2026-12-02**

Paquete **agnostico de stack** para desarrollo guiado por especificacion (SDD) con IA: mismas reglas CP0-CP5 para Next.js, Android, MAUI, .NET, Python o cualquier runtime que declares en tu perfil.

## Abrir Primero

```text
OPEN_ME_FIRST.html
```

Terminal: `./install/open-onboarding.sh` (macOS/Linux) o `pwsh -File ./install/open-onboarding.ps1` (PowerShell 7).

> ¿Quieres arrancar ya? Guia practica paso a paso: **`docs/quick-start.md`**

> ¿Buscas un documento específico? Abre **`docs/README.md`**.
>
> ¿Vas a usarlo en otro proyecto? Instálalo primero: la documentación concreta debe
> quedar en ese repositorio, según **`docs/project-isolation.md`**.

## Documentación del harness

- [Guía de instalación](docs/installation-guide.md): prerrequisitos, instalación en
  Windows y macOS, perfil, Hermes, hooks, CI, actualización y solución de problemas.
- [Referencia completa](docs/reference.md): skills, subagentes, reglas, scripts,
  plantillas, gates, hooks, pruebas y mantenimiento.
- [Presentación de uso](docs/how-to-use-presentation.html): abre el archivo en el
  navegador; flechas para avanzar, Ctrl/Cmd + P para exportar a PDF.

## Orden Recomendado

1. Abrir `OPEN_ME_FIRST.html` (area + IDE).
2. Leer `docs/spec-driven-development.md` — **que es SDD en este marco**.
3. Leer `README_NEUTRAL_PACKAGE.md`.
4. Verificar: `install/verify-neutral-package.*`
5. Entender CP0-CP5: `core/feature-lifecycle.md`
6. **Declarar tu stack** (no el del paquete):
   - Copia `team-bootstrap/project-profile.local.example.yml` (agnostico) a `project-profile.local.yml`
   - Edita `active_layers`, `runtime.<capa>` y `verification` (tus comandos build/test)
   - O wizard: `install/bootstrap-project.* --runtime backend=tu-stack --runtime frontend=tu-ui`
   - Ejemplos opcionales por tecnologia: `.example.dotnet.yml`, `.example.polyglot.yml`
7. Validar perfil: `install/verify-governance.* --profile team-bootstrap/project-profile.local.yml`
8. Elegir capa: `layer-packs/<capa>/QUICKSTART.md`
9. Crear iniciativa: `install/scaffold-feature.*` (feature) o `install/scaffold-ai-spec.*` (cambio acotado). Ver `docs/cp0-cp5-vs-ai-specs.md`
10. Ejemplos del patron (ficticios): `examples/README.md` — elige el que se parezca a tus capas, no al stack del paquete
11. Guias de implementacion **opcionales** por tecnologia: `examples/stack-guides/`
12. Repo existente: `docs/install-existing-project.md` + `install/install-into-project.*`

## El marco vs tu stack

| El paquete define | Tu equipo define |
|---|---|
| CP0-CP5, plantillas, TRUST 5 | `runtime.backend`, `runtime.frontend`, … |
| Layer pack generico (`api-services`) | `dotnet-core`, `node`, `fastapi`, `nextjs`, … |
| Gates y evidencia esperada | `verification.build_cmd`, `test_cmd`, … |
| Agentes y reglas por capa | Código en tu repo |

## Herramientas

| Herramienta | Uso |
|---|---|
| `bootstrap-project.*` | Perfil local (defaults genericos) |
| `scaffold-feature.*` | Nueva feature SDD en `work/features/` del producto |
| `scaffold-ai-spec.*` | Cambio ligero en `ai-specs/changes/` del producto |
| `build-adapters.*` | Regenera agentes/skills/rules por herramienta desde las fuentes neutrales (`-Check` = anti-drift) |
| `run-quality-gates.*` | Ejecuta build/test/lint del perfil |
| `verify-openapi.*` | Contrato OpenAPI vs CP2 (CP4) |
| `build-features-dashboard.*` | Avance CP0-CP5 |

## Paquetes Incluidos

- `core/`, `templates/`, `layer-packs/` (backend, frontend, android, ios, maui, data, infra)
- Fuentes neutrales: `agents-neutral/`, `skills-neutral/`, `rules-neutral/` -> generan
  assets para Claude Code y prompts reutilizables; otros IDEs usan sus adaptadores.
- `examples/` + `stack-guides/` (anexos opcionales, no requisito del marco)
- `install/`, `docs/`, `onboarding/`, `dashboards/`

## Verificacion

- `verify-neutral-package.*` — neutralidad (excepciones documentadas: `install/neutral-allowlist.txt`)
- `verify-governance.*` — metodologia completa + adapters sin drift (sin exigir un stack concreto)
- Pre-commit con los 3 gates: `install/install-hooks.*`

## Harness De Desarrollo Y QA

Flujo completo en `docs/harness-flow.md`. Skills (fuente en `skills-neutral/`):

- `/enrich`: expediente de historia antes de desarrollo (preguntas por categoria, diseno, AC,
  escenarios de prueba y UAT, datos simulados y aprobacion del PO). Plantilla
  `templates/story-enrichment-template.md`; gate `install/verify-story.*`; guia
  `docs/story-readiness.md`. Crear: `install/scaffold-feature.* --story <slug>`.
- `/estimate`: estimacion para cotizacion (carril Descubrimiento, sin desarrollar).
- Hermes (base de conocimiento opcional): `/enrich` consulta repos del workspace y/o Hermes;
  configurar con `install/setup-hermes.*` y `install/configure-knowledge.*`; guia
  `docs/hermes-integration.md`. El token nunca va al repo.
- `/test-plan`: plan de pruebas trazable AC/escenario -> caso -> nivel, antes de implementar.
- `/qa-validate`: validacion QA en vivo, solo evidencia o UAT; dashboard HTML y cierre.
- `/ui-from-design`: diseno aprobado -> UI con gate de design system y sin regresiones.
- `/document`: documentacion desde la historia aprobada y lo construido.
- `/ftd` (solicitud rapida: basta `## Claridad`), `/feature`, `/intake`, `/spec`, `/adr`,
  `/trust5`, `/onboarding`.
- Regresiones del harness: `tests/` (hooks de Claude Code con paridad bash/PowerShell);
  CI en `.github/workflows/` para Windows y macOS.
- Doble clic: `OPEN_ONBOARDING.command` (macOS) u `OPEN_ONBOARDING.cmd` (Windows).
- Distribuir el harness: `install/package-bundle.sh` / `.ps1` (zip + sha256 en `dist/`).
