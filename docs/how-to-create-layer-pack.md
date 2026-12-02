# Cómo crear un layer pack

> Revisión: 2026-12-02 · Softlab 1.0.0

Un layer pack describe responsabilidades, contratos, gates y evidencia de una capa sin
fijar el framework del producto. Todas las capas comparten la misma estructura; el stack
concreto se declara en `runtime.<capa>` del perfil local.

## Antes de crear una capa

1. Confirma que ninguna capa existente representa la responsabilidad.
2. Define un nombre genérico y estable, no el nombre de un framework.
3. Registra la decisión en un ADR si modifica la arquitectura o el modelo operativo.
4. No copies datos, esquemas ni código de un cliente.

Ejemplos válidos: `backend`, `frontend`, `android`, `ios`, `maui`, `data`, `infra`.
Ejemplos que deberían ser runtime y no capa: `nextjs`, `fastapi`, `dotnet-core`.

## Crear el scaffold

Paquete fuente:

```bash
./install/scaffold-layer.sh analytics data-platform
```

```powershell
pwsh -File ./install/scaffold-layer.ps1 -Name analytics -Runtime data-platform
```

Producto con el ecosistema instalado:

```bash
.softlab/install/scaffold-layer.sh analytics data-platform
```

```powershell
pwsh -File .softlab/install/scaffold-layer.ps1 `
  -Name analytics `
  -Runtime data-platform
```

## Archivos requeridos

- `LAYER_PROFILE.yml`
- `QUICKSTART.md`
- `CHECKLISTS.md`
- `DATABASE_CONTEXT.md`

La referencia canónica está en `layer-packs/_template/` o, en un producto instalado, en
`.softlab/layer-packs/_template/`.

## Contenido esperado

| Archivo | Responsabilidad |
|---|---|
| `LAYER_PROFILE.yml` | `layer`, runtime genérico, patrón, agentes, contratos, gates, política de datos y outputs |
| `QUICKSTART.md` | objetivo, lecturas, agentes, artefactos y gates |
| `CHECKLISTS.md` | controles CP0–CP5 específicos de la capa |
| `DATABASE_CONTEXT.md` | acceso permitido, entidades genéricas y Definition of Done de datos |

Reglas:

- Conserva `trust5` entre los gates requeridos.
- Declara contratos y evidencia, no implementaciones de un framework.
- Usa `database-context/data-model-template.md` si toca datos.
- Si requiere acceso directo a datos, aplica
  `database-context/database-context-policy.md`.

## Activar la capa

Agrega el nombre a `active_layers` y declara su runtime:

```yaml
active_layers:
  - analytics

runtime:
  analytics: data-platform
```

En el paquete fuente, edita `team-bootstrap/project-profile.local.yml`. En un producto
instalado, edita `.softlab/team-bootstrap/project-profile.local.yml`.

## Validar

```bash
./install/verify-governance.sh . \
  --profile team-bootstrap/project-profile.local.yml
```

```bash
.softlab/install/verify-governance.sh .softlab \
  --profile .softlab/team-bootstrap/project-profile.local.yml
```

```powershell
pwsh -File .softlab/install/verify-governance.ps1 `
  -RootDir .softlab `
  -ProfileFile .softlab/team-bootstrap/project-profile.local.yml
```

Antes de cerrar, ejecuta TRUST 5 y comprueba que los enlaces relativos del nuevo pack
resuelvan correctamente.
