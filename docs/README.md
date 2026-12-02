# Índice de documentación

> **Revisión:** 2026-12-02 · **Versión del paquete:** 1.0.0

Este índice separa los manuales vigentes de los documentos históricos y de referencia.

## Empieza aquí

0. [Guía de instalación del harness](installation-guide.md) ·
   [Referencia completa](reference.md) ·
   [Presentación de uso](how-to-use-presentation.html) (abrir en el navegador)
1. [Quick start](quick-start.md)
2. [Instalar en un proyecto existente](install-existing-project.md)
3. [Aislamiento entre marco y proyecto](project-isolation.md)
4. [Desarrollo guiado por especificación](spec-driven-development.md)
5. [Carriles de trabajo: qué hacer según lo que quieres construir](work-lanes.md)
6. [Flujo del harness: historia, pruebas, desarrollo y QA](harness-flow.md)
   · [Historia lista y banco de preguntas](story-readiness.md)
   · [Hermes: base de conocimiento opcional](hermes-integration.md)
   · [Hermes Agent: orquestadores y especialistas](hermes-agents.md)
7. [Cómo iniciar una iniciativa](how-to-start-a-feature.md)
8. [Cómo ejecutar CP0–CP5](how-to-run-cp0-cp5.md)

## Operación

| Documento | Uso |
|---|---|
| [Gates multiplataforma](verification-gates.md) | Build, test, lint, scan y OpenAPI en Windows/macOS/Linux |
| [Validar TRUST 5](how-to-validate-trust5.md) | Evidencia transversal de entrega |
| [Guard de comandos y decisiones no pedidas](command-guard.md) | Qué comandos pide confirmar el agente y cómo se registran las decisiones no pedidas |
| [CP0–CP5 vs ai-specs](cp0-cp5-vs-ai-specs.md) | Elegir el flujo según tamaño y riesgo |
| [Crear un layer pack](how-to-create-layer-pack.md) | Extender el catálogo de capas |
| [Herramientas de IA opcionales](optional-ai-tooling.md) | Integraciones externas no requeridas |

## Convención de rutas

| Contexto | Raíz del gobierno | Expedientes |
|---|---|---|
| Paquete fuente | `./` | Solo mantenimiento del propio marco |
| Producto instalado | `.softlab/` | `work/features/` y `ai-specs/changes/` en la raíz del producto |

Por eso un comando del paquete como `install/verify-governance.sh` se convierte en
`.softlab/install/verify-governance.sh` dentro de un producto instalado.

## Referencia

- [Contexto de datos sanitizado](../database-context/README.md)
- [Guia de upgrades](UPGRADE.md)

`UPGRADE.md` y `CHANGELOG.md` describen estados anteriores. No deben usarse como manual
de instalación vigente.
