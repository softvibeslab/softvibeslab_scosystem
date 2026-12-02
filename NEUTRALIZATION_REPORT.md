# Reporte de neutralización

> Revisión vigente: **2026-12-02** · Versión base: **1.0.0**

## Objetivo

Mantener un paquete compartible del Softlab sin credenciales, datos de clientes,
bases de datos, artefactos binarios privados ni dependencias obligatorias de un stack,
IDE o sistema operativo.

## Contenido incluido

- Núcleo SDD: principios, RACI, CP0–CP5, TRUST 5, DoR/DoD y gobernanza.
- Agentes, skills y reglas neutrales con adaptadores para distintas herramientas.
- Layer packs genéricos: backend, frontend, Android, iOS, MAUI, data e infra.
- Plantillas de intake, SRS, SPEC, ADR, plan, pruebas, validación y cierre.
- Contexto de datos mediante políticas, diccionarios y diagramas revisables.
- Dashboards HTML para onboarding, capacitación y seguimiento.
- Scripts Bash y PowerShell 7 para instalación y verificación.
- Ejemplos ficticios y guías opcionales por stack.

## Exclusiones

- Credenciales, tokens y secretos.
- Bases de datos, WAL/SHM, respaldos y dumps.
- Nombres o información privada de clientes.
- Evidencia, capturas o transcripciones sensibles.
- Código de producto presentado como parte del marco neutral.
- Binarios DOCX, PPTX, PDF o ZIP internos sin una decisión explícita de distribución.

## SQL crudo

Este harness no incluye scripts SQL, esquemas reales ni contexto de bases de datos de
proyectos concretos. `install/neutral-allowlist.txt` no registra excepciones.

## Portabilidad

- El marco no depende de Cursor, Claude Code, Codex ni otro IDE/copilot.
- Bash y PowerShell 7 tienen flujos equivalentes.
- El runtime concreto vive en el perfil local del equipo.
- Las rutas de máquina se expresan mediante variables de entorno.
- En productos instalados, `.softlab/` contiene el gobierno; `work/features/` y
  `ai-specs/changes/` conservan la trazabilidad en la raíz del producto.
- El instalador copia ai-specs mediante allowlist y los validadores rechazan expedientes
  concretos dentro de `.softlab/`.

## Regla de uso

Cada equipo completa su contexto, repositorios, responsables, decisiones y evidencias en
su propio producto. Antes de compartir o publicar el paquete, ejecuta
`verify-neutral-package`, `verify-governance`, el control anti-drift y una revisión
humana de las excepciones.

## Whitelabel Softlab 1.0.0 (2026-12-02)

- Marca: el nombre anterior del paquete se reemplazó por **Softlab** en textos, rutas
  (`.softlab/`), marcadores generados (`softlab:workflow`) y variables (`SOFTLAB_*`).
- Orquestadores con prefijo de organización renombrados a `hermes-orchestrator` y
  `hermes-feature-orchestrator`.
- Se retiró el pipeline de un proveedor de CI concreto; queda `.github/workflows/`.
- Historial de cambios reiniciado en 1.0.0 (sin historial de PR ni autores previos) y
  paquete armado sin `.git`.
- Nuevo adaptador Hermes Agent (`install/build-hermes-profiles.*`) y scaffold de agentes
  (`install/scaffold-agent.*`).
- Las imágenes PNG de diagramas se conservan; revisa que su texto rasterizado no muestre
  la marca anterior antes de publicar.
