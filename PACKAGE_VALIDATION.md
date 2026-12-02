# Validación del paquete

> Fecha de revisión: **2026-12-02** · Versión base: **1.0.0**

## Estado

El paquete pasa los validadores disponibles en macOS y mantiene neutralidad, gobierno y
adaptadores sincronizados.

## Evidencia ejecutada

- [x] `install/verify-neutral-package.sh`
- [x] `install/verify-governance.sh`
- [x] `install/build-adapters.sh --check`
- [x] Validación estricta de los expedientes existentes
- [x] Regresiones Bash de `run-quality-gates`
- [x] Instalación, bootstrap con Bash 3.2, reinstalación segura, scaffold y gates en un
      repositorio temporal
- [x] Enlaces Markdown locales
- [x] YAML, JSON, CSV y Draw.io XML
- [x] `git diff --check`
- [ ] Regresiones PowerShell ejecutadas en runtime nativo

La suite PowerShell existe, pero no se ejecutó en esta Mac porque `pwsh` no está
instalado. Debe correrse en Windows o en un entorno con PowerShell 7 antes de publicar
un paquete que cambie scripts `.ps1`. El workflow
`.github/workflows/governance-check.yml` ya incluye `windows-latest` para ejecutar esa
evidencia automáticamente al publicar la rama.

## Neutralidad y datos

- No se permiten credenciales, datos de clientes, bases de datos, WAL/SHM ni binarios de
  oficina dentro del paquete neutral.
- El harness no incluye SQL crudo, esquemas reales ni contenido de proyectos concretos;
  `install/neutral-allowlist.txt` no registra excepciones.
- El contexto de datos se documenta por proyecto con `database-context/` (plantillas anonimas).

## Portabilidad

- Bash cubre macOS/Linux.
- El wizard Bash es compatible con Bash 3.2, incluido por defecto en macOS.
- PowerShell 7 (`pwsh`) cubre Windows y puede usarse también en macOS/Linux.
- Las rutas de repositorios se parametrizan con variables de entorno.
- Los gates admiten comandos comunes y overrides `*_unix` / `*_windows`.
- En un producto instalado, el gobierno vive bajo `.softlab/`; los expedientes
  viven en `work/features/` o `ai-specs/changes/` de la raíz del producto.
- Reinstalar el marco conserva intacto
  `.softlab/team-bootstrap/project-profile.local.yml`.
- `verify-governance` rechaza `.softlab/work` y cambios reales dentro de
  `.softlab/ai-specs/changes/`.

## Empaquetado

La generación de ZIP y SHA-256 no forma parte de esta validación de working tree. Cuando
se publique un artefacto, valida además:

1. contenido contra `MANIFEST.txt`;
2. apertura del ZIP;
3. hash SHA-256;
4. validadores Bash y PowerShell del contenido extraído.
