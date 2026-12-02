# Team Bootstrap

Conecta el marco **agnostico** con tu equipo: repos, capas activas, **runtime** (tu stack) y comandos de verificacion.

Los comandos sin prefijo aplican al paquete fuente. En un producto instalado, ejecútalos
desde la raíz y antepone `.softlab/`; `work/features/` permanece en la raíz del
producto. Los cambios ligeros permanecen en `ai-specs/changes/`, también en la raíz.

## Pasos

1. Copia el perfil agnostico:

   ```bash
   cp team-bootstrap/project-profile.local.example.yml team-bootstrap/project-profile.local.yml
   ```

2. Declara **tu** realidad (no la del paquete):
   - `active_layers`: capas que usas (backend, frontend, android, ios, maui, data, infra, …)
   - `runtime.<capa>`: tu tecnologia (`nextjs`, `dotnet-core`, `kotlin-compose`, `api-services` hasta que especialices, etc.)
   - `verification`: comandos `build_cmd`, `test_cmd`, `lint_cmd` de **tu** repo
   - opcional: `*_unix` / `*_windows`, `required_env`, `required_tools`
   - multi-repo: bloques adicionales `<nombre>_verification`

3. Opcional — ejemplos de referencia por stack (copiar en lugar del agnostico si aplica):
   - `.example.dotnet.yml` — .NET + Blazor + MAUI
   - `.example.polyglot.yml` — C# + Python + Next.js + MAUI

4. O genera con wizard:

   ```bash
   ./install/bootstrap-project.sh --name "Mi Proyecto" --layers backend,frontend \
     --runtime backend=fastapi --runtime frontend=nextjs
   ```

   La variante Bash no requiere Bash moderno: funciona con Bash 3.2, incluido por
   defecto en macOS.

5. Valida:

   ```bash
   ./install/verify-governance.sh . --profile team-bootstrap/project-profile.local.yml
   ```

6. Primera feature: `./install/scaffold-feature.sh <slug>`

En un producto instalado:

```bash
.softlab/install/verify-governance.sh .softlab \
  --profile .softlab/team-bootstrap/project-profile.local.yml
.softlab/install/scaffold-feature.sh <slug>
```

```powershell
pwsh -File .softlab/install/verify-governance.ps1 `
  -RootDir .softlab `
  -ProfileFile .softlab/team-bootstrap/project-profile.local.yml
pwsh -File .softlab/install/scaffold-feature.ps1 -Slug <slug>
```

## Reglas

- `project-profile.local.yml` no se versiona en el paquete neutral ni se copia desde
  otra maquina: cada entorno lo crea a partir del ejemplo.
- `install-into-project.*` crea el perfil solo si falta y nunca lo reemplaza al
  reinstalar o actualizar el marco.
- En un repo de producto, `work/features/` sí se versiona para conservar la trazabilidad
  CP0-CP5 y permitir que CI evalúe el gate de SPEC.
- `ai-specs/changes/` también se versiona en el producto; `.softlab/ai-specs/changes/`
  contiene únicamente `_template/`.
- Cada `active_layer` debe tener layer-pack y `runtime.<capa>`.
- El marco no asume lenguaje ni sistema operativo; `verification` conecta los gates con
  tu entorno. Si CI necesita esos comandos, provisiona un perfil sin secretos en el
  runner o usa un perfil dedicado.
- Guia de comandos: `../docs/verification-gates.md` (si esta vacio, CI omite build/test con aviso).

## Relacion

- SDD: `../docs/spec-driven-development.md`
- Gates de codigo: `../docs/verification-gates.md`
- RACI: `../core/raci.md`
- Metricas: `../core/metrics.md`
