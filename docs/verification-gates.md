# Gates de calidad multiplataforma

> Revisión: 2026-12-02 · Softlab 1.0.0

El marco **no asume** lenguaje, herramientas ni sistema operativo. Los comandos de build, test, lint y scan los declara tu equipo en `team-bootstrap/project-profile.local.yml`.

En un producto instalado, el perfil vive en
`.softlab/team-bootstrap/project-profile.local.yml`; los comandos se ejecutan contra
la raíz del producto.

## Bloque compatible

```yaml
verification:
  required_env: ""
  required_tools: "npm"
  build_cmd: "npm run build"       # comando comun; vacio = omitido
  test_cmd: "npm test"
  lint_cmd: "eslint ."
  secret_scan_cmd: "gitleaks detect --no-banner"
  openapi: "openapi/api-v1.yaml"   # debe ser un archivo, no una URL ni descripcion
```

Las claves existentes siguen funcionando. Si `openapi` está declarado y el archivo no existe, el gate falla explícitamente.

## Windows y macOS/Linux

Cuando el mismo comando sirve en ambos sistemas, usa la clave base. Si cambia la sintaxis de variables o rutas, usa overrides:

```yaml
verification:
  required_env: "PRODUCT_WEB_DIR"
  required_tools: "corepack"
  build_cmd_unix: 'corepack pnpm --dir "$PRODUCT_WEB_DIR" build'
  build_cmd_windows: 'corepack pnpm --dir "$env:PRODUCT_WEB_DIR" build'
  test_cmd_unix: 'corepack pnpm --dir "$PRODUCT_WEB_DIR" test'
  test_cmd_windows: 'corepack pnpm --dir "$env:PRODUCT_WEB_DIR" test'
```

Resolución por runner:

1. `run-quality-gates.sh` usa `<clave>_unix`.
2. `run-quality-gates.ps1` usa `<clave>_windows`.
3. Si el override está vacío o ausente, ambos usan `<clave>`.

`required_env` y `required_tools` son listas separadas por comas. Un requisito ausente produce `[FAIL] .../prerequisite` y el grupo no ejecuta comandos incompletos.

Configura rutas fuera del YAML:

```bash
# macOS / Linux
export PRODUCT_WEB_DIR="/ruta/al/product-web"
export DOTNET_ROOT="${DOTNET_ROOT:-$HOME/.dotnet}"
export PATH="$DOTNET_ROOT:$PATH"
```

```powershell
# Windows PowerShell
$env:PRODUCT_WEB_DIR = 'C:\fuentes\product-web'
```

## Varios repos o capas

`verification:` es el grupo principal. Agrega cualquier bloque top-level terminado en `_verification`; el nombre no está acoplado al stack:

```yaml
verification:
  required_tools: "npm"
  build_cmd: "npm run build"
  test_cmd: "npm test"

backend_verification:
  required_env: "PRODUCT_API_DIR"
  required_tools: "dotnet"
  build_cmd_unix: 'dotnet build "$PRODUCT_API_DIR/Product.sln"'
  build_cmd_windows: 'dotnet build "$env:PRODUCT_API_DIR/Product.sln"'
  test_cmd_unix: 'dotnet test "$PRODUCT_API_DIR/Product.sln"'
  test_cmd_windows: 'dotnet test "$env:PRODUCT_API_DIR/Product.sln"'
```

El runner imprime etiquetas como `default/build` y `backend/test`.

Ejemplos por stack (sustituye por los de tu repo):

| Stack | build_cmd | test_cmd |
|---|---|---|
| Node / Next.js | `npm run build` | `npm test` |
| .NET | `dotnet build` | `dotnet test` |
| Python | `pip install -e .` | `pytest -q` |
| Android | `./gradlew assemble` | `./gradlew test` |

## Cuando ejecutarlos

| Herramienta | Uso |
|---|---|
| `install/run-quality-gates.*` | Local o CI: corre lo declarado en el perfil |
| CI producto (`softlab-gates.yml`) | Llama a `run-quality-gates` en cada PR |

Si todos los comandos y `openapi` de un grupo están vacíos, el script muestra un aviso y omite ese grupo. En un repo de producto debes declarar los gates requeridos.

## Como generarlos

1. Wizard interactivo: `install/bootstrap-project.*` (pregunta build/test si hay terminal).
2. A mano: edita `project-profile.local.yml` tras copiar `project-profile.local.example.yml`.
3. Flags: no hay flags para verification; edita el YAML tras el wizard.
4. Multi-repo: agrega bloques `<nombre>_verification`.

## Relacion con SDD

- **Documentos** (SPEC, CP0-CP5): `verify-governance --feature --strict`
- **Codigo** (compila, prueba): `run-quality-gates` + `verification`

Ambos son agnosticos; solo cambian los comandos que tu declares.

## Gates del propio arnes

Ademas de los gates de codigo del perfil, el arnes se auto-verifica (los corre el pre-commit de `install/install-hooks.*` y, para Claude Code, el hook de cierre de turno):

| Gate | Que valida |
|---|---|
| `verify-neutral-package.*` | Sin fuentes crudas ni terminos bloqueados (excepciones: `install/neutral-allowlist.txt`) |
| `verify-governance.*` | Metodologia y plantillas completas + perfil valido |
| `build-adapters.* -Check/--check` | Anti-drift: `.claude/{agents,skills,rules}` y prompts generados coinciden con las fuentes neutrales |

## CI del paquete

`.github/workflows/governance-check.yml` verifica el propio Softlab en:

| Runner | Scripts | Cobertura |
|---|---|---|
| `ubuntu-latest` | Bash | neutralidad, gobierno, anti-drift y regresiones de quality gates |
| `macos-latest` | Bash | la misma suite sobre el entorno Unix de macOS |
| `windows-latest` | PowerShell 7 | equivalentes `.ps1` y regresiones con overrides `*_windows` |

Los casos de variable requerida ausente y OpenAPI inexistente son pruebas negativas:
deben producir un fallo interno para que la suite demuestre que el gate no omite
prerrequisitos.

El workflow instalado en un producto usa Ubuntu de forma conservadora. Si el código del
producto debe soportar Windows o macOS, el equipo agrega esos runners a su propio CI y
provisiona el perfil y las herramientas requeridas.
