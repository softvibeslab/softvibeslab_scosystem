# Aislamiento entre el Softlab y el proyecto consumidor

> Revisión: 2026-12-02 · Softlab 1.0.0

El repositorio central del Softlab contiene únicamente gobierno reutilizable:
reglas, plantillas, scripts, layer packs genéricos, ejemplos ficticios y documentación
del marco. No debe recibir documentación, rutas, decisiones ni artefactos de un
producto que lo consuma.

## Contrato de ubicación

Al instalar el marco, la separación queda así:

```text
mi-producto/
|-- .softlab/                       # marco instalado
|   |-- docs/                            # manuales reutilizables
|   |-- templates/                       # plantillas
|   |-- layer-packs/                     # gobierno de capas
|   |-- install/                         # herramientas
|   `-- team-bootstrap/
|       `-- project-profile.local.yml    # configuración local, ignorada por Git
|-- work/
|   |-- features/<fecha>-<slug>/         # CP0-CP5 del producto
|   `-- features-status.html             # dashboard del producto
|-- ai-specs/
|   `-- changes/<nombre>/                # cambios ligeros del producto
|-- docs/                                # ADRs y documentación propia, si el equipo la usa
|-- src/                                 # código del producto
`-- AGENTS.md                            # adaptador instalado para los agentes
```

| Tipo de contenido | Ubicación | Política |
|---|---|---|
| Gobierno, plantillas y manuales neutrales | `.softlab/` | Se actualizan desde el paquete |
| CP0–CP5, decisiones, riesgos y evidencia | `work/features/` | Se versionan con el producto |
| Cambios en modo ai-specs | `ai-specs/changes/` | Se versionan con el producto |
| ADRs u otra documentación funcional | Ruta elegida dentro del producto | Se versiona con el producto |
| Stack, comandos y rutas de la máquina | `.softlab/team-bootstrap/project-profile.local.yml` | Local; no contiene secretos y se ignora |
| Layer pack propio del proyecto | `.softlab/layer-packs/<capa>/` | Extensión de gobierno versionada en el producto |

MAUI, Next.js, .NET, SQL Server y cualquier otra tecnología solo se declaran en el
perfil del producto, en sus expedientes y en su código. No se incorporan como
suposiciones globales del repositorio central.

El instalador copia `team-bootstrap/` mediante una lista explícita que excluye
`project-profile.local.yml`. En la primera instalación crea el perfil desde el ejemplo;
en reinstalaciones o actualizaciones conserva byte por byte el perfil del producto.

## Comportamiento de las herramientas instaladas

Ejecuta los comandos desde la raíz del producto:

```bash
.softlab/install/scaffold-feature.sh mi-feature
.softlab/install/scaffold-ai-spec.sh mi-cambio
.softlab/install/build-features-dashboard.sh
```

Aunque las plantillas se leen desde `.softlab/`, los resultados se escriben en
`work/` o `ai-specs/` de la raíz del producto. Los equivalentes `.ps1` mantienen la
misma regla en Windows.

El repositorio fuente permite generar `work/` o `ai-specs/changes/` únicamente para
mantener el propio Softlab; esas rutas están ignoradas allí. Nunca se debe usar
el repositorio central como directorio de trabajo de un producto consumidor.

## Verificación rápida

Después de instalar y generar una iniciativa:

```bash
test -d work/features || test -d ai-specs/changes
test ! -d .softlab/work
find .softlab/ai-specs/changes -mindepth 1 -maxdepth 1 \
  ! -name _template -print
```

El último comando no debe listar cambios reales. En PowerShell:

```powershell
if (Test-Path .softlab/work) { throw 'work no debe vivir dentro del marco' }
Get-ChildItem .softlab/ai-specs/changes -Directory |
  Where-Object Name -ne '_template'
```

La segunda instrucción no debe producir resultados.
