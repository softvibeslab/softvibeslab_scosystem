# Instalar Softlab Neutral Core

> Versión **1.0.0** · Manual revisado **2026-12-02** · Índice:
> [`docs/README.md`](docs/README.md)

> Guía unificada de instalación (Windows y macOS, Hermes, hooks, CI, actualización y
> solución de problemas): **[`docs/installation-guide.md`](docs/installation-guide.md)**.
> Presentación de uso: [`docs/how-to-use-presentation.html`](docs/how-to-use-presentation.html).

## 0. Ya Tengo Un Repo (caso comun)

Si vas a adoptar el ecosistema en un proyecto existente, sigue el manual unico:
**`docs/install-existing-project.md`**. En una linea:

```bash
# macOS / Linux
./install/install-into-project.sh /ruta/al/repo-de-producto --with-ci
```

```powershell
# Windows, macOS o Linux con PowerShell 7
pwsh -File ./install/install-into-project.ps1 -Target C:\ruta\al\repo-de-producto -WithCi
```

Eso instala gobierno, plantillas, capas, ejemplos, adaptadores y los assets de Claude Code
(subagentes, skills, rules y hooks en `.claude/`) en tu repo, crea el perfil local, ajusta
`.gitignore` y agrega el workflow de CI. **No pisa** `AGENTS.md`/`CLAUDE.md`/`.claude/settings.json`
existentes. Una reinstalación actualiza el marco sin reemplazar el perfil local ya
configurado. El perfil local permanece ignorado: si CI ejecutará gates de código, debes
provisionar allí una copia sin secretos o un perfil dedicado. Los expedientes
`work/features/` y `ai-specs/changes/` sí deben versionarse en la raíz del producto;
nunca se escriben dentro de `.softlab/` ni en este repositorio central. Consulta
`docs/project-isolation.md`. Luego edita el perfil y crea tu primera iniciativa.
Manual completo (incluye actualización y desinstalación segura):
`docs/install-existing-project.md`.

## 0b. Onboarding (conocer el marco)

Abre `OPEN_ME_FIRST.html` (doble clic, cualquier SO) para conocer el ecosistema y elegir area e IDE.
Perfil local opcional: `./install/start-onboarding.sh` (o `.ps1` en Windows).

## 1. Explorar El Paquete (si lo evaluas suelto)

```bash
ls   # core/ templates/ layer-packs/ examples/ install/ ...
```

## 2. Verificar El Paquete

```bash
# macOS / Linux
./install/verify-neutral-package.sh   # neutralidad
./install/verify-governance.sh        # metodologia y plantillas completas
```

```powershell
# PowerShell 7
pwsh -File ./install/verify-neutral-package.ps1
pwsh -File ./install/verify-governance.ps1
```

## 3. (Opcional) Instalar Git Hooks

Si trabajas en un repo git, instala el hook pre-commit que corre los 3 gates (neutralidad, gobierno y adapters sin drift) antes de cada commit; funciona tanto en el paquete standalone como dentro de `<repo>/.softlab/`:

```bash
# macOS / Linux
./install/install-hooks.sh
```

```powershell
# PowerShell 7
pwsh -File ./install/install-hooks.ps1
```

## 4. Elegir Capa

```bash
ls layer-packs
```

Opciones:

- `backend`
- `frontend`
- `android`
- `ios`
- `maui`
- `data`
- `infra`

## 5. Crear Primera Feature

Los siguientes comandos directos son únicamente para mantener el propio marco. Para un
producto, usa `.softlab/install/scaffold-feature.*` desde la raíz de ese producto.

Usa el scaffold (genera la carpeta con las 6 plantillas CP0-CP5 ya renombradas):

```bash
# macOS / Linux
./install/scaffold-feature.sh my-feature
```

```powershell
# PowerShell 7
pwsh -File ./install/scaffold-feature.ps1 -Slug my-feature
```

Como referencia, revisa el ejemplo resuelto en `examples/feature-notification-preferences/` (CP0-CP5 con artefactos llenos) y el detalle por checkpoint en `docs/how-to-run-cp0-cp5.md`.

Luego completa: problema, usuarios, alcance, RACI, riesgos, criterios de aceptacion y layer profile aplicable. Valida la carpeta con:

```bash
./install/verify-governance.sh . --feature work/features/<fecha>-my-feature --strict
```

## 6. Abrir Dashboards

Abre estos archivos en tu navegador (doble clic o arrastrar al navegador, funciona en
cualquier SO):

```text
dashboards/softlab-flow.html
dashboards/softlab-diagram.html
dashboards/example-cp0-cp5.html
dashboards/enrich-us.html
dashboards/ai-specs-action.html
dashboards/training-by-layer.html
```
