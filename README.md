# Softlab - Onboarding

> Idioma: **Espanol** · [English](README.en.md)
>
> Versión: **1.0.0** · Documentación revisada: **2026-12-02**

Bienvenido. Marco **agnóstico de stack** para desarrollo guiado por especificación (SDD)
con IA. Lee [START_HERE.md](START_HERE.md) y el
[índice de documentación](docs/README.md) antes de tocar una tarea.

## Abrir Primero

1. Abre `OPEN_ME_FIRST.html` en el navegador.
2. Selecciona tu área.
3. Selecciona el IDE o copilot que usas.
4. Lee tu ruta recomendada.
5. Ejecuta el onboarding CLI si quieres generar un perfil local:

```bash
# macOS / Linux
./install/start-onboarding.sh
```

```powershell
# Windows
pwsh -File ./install/start-onboarding.ps1
```

## Documentación del harness

- [Guía de instalación](docs/installation-guide.md): prerrequisitos, instalación en
  Windows y macOS, perfil, Hermes, hooks, CI, actualización y solución de problemas.
- [Referencia completa](docs/reference.md): skills, subagentes, reglas, scripts,
  plantillas, gates, hooks, pruebas y mantenimiento.
- [Presentación de uso](docs/how-to-use-presentation.html): abre el archivo en el
  navegador; flechas para avanzar, Ctrl/Cmd + P para exportar a PDF.

## Qué hace este paquete

Explica el flujo:

```text
Entrada -> IA guia -> Requerimiento -> Diseno y plan -> Validacion -> Entrega
```

Y lo especializa por área:

- Producto
- Backend
- Frontend
- Android
- iOS
- MAUI
- QA
- Seguridad
- DevOps
- Datos
- Documentación técnica
- Liderazgo técnico

## Regla principal

El paquete no incluye bases de datos, credenciales ni contenido de clientes. Toda fuente
cruda excepcional debe estar autorizada en `install/neutral-allowlist.txt`; actualmente
existe una excepción SQL documentada.

Para instalarlo en un repositorio de producto, usa el
[manual de instalación](docs/install-existing-project.md). En una copia instalada, el
gobierno vive en `.softlab/` y las iniciativas en `work/features/` de la raíz del
producto. Los cambios ligeros viven en `ai-specs/changes/`, también en la raíz. Ninguna
documentación concreta de MAUI, Next.js, .NET, SQL Server u otro producto se escribe en
el repositorio central; consulta el
[contrato de aislamiento](docs/project-isolation.md).

## Harness De Desarrollo Y QA

Flujo completo en `docs/harness-flow.md`. Skills (fuente en `skills-neutral/`):

- `/enrich`: expediente de historia antes de desarrollo (preguntas por categoria, diseno, AC,
  escenarios de prueba y UAT, datos simulados y aprobacion del PO). Plantilla
  `templates/story-enrichment-template.md`; gate `install/verify-story.*`; guia
  `docs/story-readiness.md`. Crear: `install/scaffold-feature.* --story <slug>`.
- `/estimate`: estimacion para cotizacion (carril Descubrimiento, sin desarrollar).
- Hermes Agent (orquestadores y especialistas): un perfil por agente en
  `adapters/out/hermes/profiles/`, generado por `install/build-hermes-profiles.*`; agentes
  nuevos con `install/scaffold-agent.*`; guia `docs/hermes-agents.md`.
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
