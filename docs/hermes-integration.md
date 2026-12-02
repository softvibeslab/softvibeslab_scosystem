# Hermes: base de conocimiento para enriquecer historias

> **Revisión:** 2026-10-14

Hermes es una base de conocimiento externa **opcional**. `/enrich` puede consultarla además
de los repos del workspace para que la historia tenga contexto completo: qué existe en el
código, qué reglas ya se decidieron y qué riesgos se conocen. El harness sigue siendo
genérico: el repo no trae ninguna URL ni token; cada persona configura los suyos.

## Modos de contexto

| Modo | Qué consulta `/enrich` |
|---|---|
| `workspace+hermes` | Los repos del workspace y Hermes (con los nombres exactos de esos repos como `repo_candidates`). |
| `workspace` | Solo los repos del workspace. |
| `ask` | Pregunta en cada historia cuál de los dos usar (recomendado). |

El modo por defecto de cada proyecto vive en el perfil local
(`team-bootstrap/project-profile.local.yml`, no versionado):

```yaml
knowledge:
  hermes: enabled              # enabled | disabled
  default_context: ask         # ask | workspace+hermes | workspace
  client: ""                   # opcional: campo client del request
  project: ""                  # opcional: campo project del request
```

## Instalación

Al instalar en un producto, el instalador pregunta si se usará Hermes. Si la respuesta es sí
y tu usuario aún no tiene credenciales, pide la URL y el token (oculto) y elige el modo:

```bash
./install/install-into-project.sh <repo-de-producto> --with-ci            # pregunta
./install/install-into-project.sh <repo> --hermes --hermes-context ask    # sin preguntar (CI)
./install/install-into-project.sh <repo> --no-hermes
```

```powershell
pwsh -File .\install\install-into-project.ps1 -Target <repo> -WithCi
pwsh -File .\install\install-into-project.ps1 -Target <repo> -Hermes -HermesContext ask
```

Después de instalar:

| Tarea | macOS / Linux / Git Bash | Windows |
|---|---|---|
| Configurar o rotar URL y token (por usuario) | `install/setup-hermes.sh` | `install/setup-hermes.ps1` |
| Activar o desactivar Hermes en un proyecto | `install/configure-knowledge.sh <perfil> --hermes` | `install/configure-knowledge.ps1 -ProfileFile <perfil> -Hermes` |
| Verificar conexión | `install/hermes-enrich.sh --check` | `install/hermes-enrich.ps1 -Check` |
| Ver el request sin enviarlo | `install/hermes-enrich.sh --dry-run --title ... --description ...` | `... -DryRun` |

## Conectar desde el agente

No hace falta salir del chat para conectar Hermes. Si Hermes no está configurado
(`hermes-enrich --check` sale con código 3) y alguien pregunta por él o `/enrich` lo
necesita, el agente:

1. Pregunta: "¿Quieres usar Hermes como base de conocimiento para enriquecer esta historia?".
   Si la respuesta es no, sigue solo con el workspace y, si existe el perfil, ofrece
   registrar `--no-hermes` para no volver a preguntar.
2. Si es sí, pide la URL (`https://`) y el token, y ofrece como alternativa correr
   `setup-hermes` en tu propia terminal, donde el token se escribe oculto.
3. Guarda el token por stdin, nunca como argumento:

   ```bash
   printf '%s\n' '<token>' | install/setup-hermes.sh --url <url> --token-stdin
   ```

   ```powershell
   '<token>' | pwsh -File install/setup-hermes.ps1 -Url <url> -TokenFromStdin
   ```

   Queda en `~/.softlab/hermes.env` y el script verifica `/health`.
4. Si existe el perfil, habilita Hermes con `configure-knowledge --hermes --context ask`.
5. Confirma "Hermes conectado" sin repetir el token.

El procedimiento canónico es el paso 3 de `skills-neutral/enrich.md`. En un producto
instalado, antepone `.softlab/` a las rutas de `install/`.

## Seguridad

- El token vive solo en `~/.softlab/hermes.env` (permisos 600; en Windows, ACL solo
  para tu usuario) o en las variables `HERMES_URL` y `HERMES_BRIDGE_TOKEN`. Nunca en el repo,
  en el perfil ni en el expediente. Si lo pegas en el chat para que el agente lo guarde,
  queda en el historial de esa conversación: para no exponerlo, usa `setup-hermes` en tu
  terminal. El agente nunca lo repite en sus respuestas.
- `setup-hermes` lo pide oculto o lo lee por stdin; el cliente lo envía a curl por stdin, así
  que no aparece en la lista de procesos ni en logs.
- El hook de Claude Code bloquea escribir tokens en archivos; el CI usa un Hermes simulado.
- Si un token se expuso (por ejemplo, pegado en un chat compartido o en un archivo), rótalo y actualízalo con
  `setup-hermes`.

## Contrato

`POST <HERMES_URL>/v1/enrich-user-story` con `Authorization: Bearer <token>`:

| Campo | Uso |
|---|---|
| `operation` | `enrich_user_story` |
| `request_id` | identificador para trazar la respuesta en el expediente |
| `story.title`, `story.description` | la historia a enriquecer |
| `mode` | siempre `draft_only`: describe que el resultado es un borrador para revisión humana; no desactiva la consulta de conocimiento |
| `repo_candidates`, `branch` | nombres exactos de repos y rama para buscar evidencia |
| `stage`, `client`, `project`, `business_context` | contexto opcional |
| `constraints` | consultar fuentes autorizadas, citar evidencia y commit, no inventar, no modificar nada |
| `requested_outputs` | `questions`, `acceptance_criteria`, `business_rules`, `risks`, `test_scenarios`, `test_data`, `design_status`, `estimate`, `technical_impact`, `traceability` |

La forma de la respuesta **varía**: a veces listas de objetos (`questions`, `test_scenarios`,
`evidence`) y, cuando se piden repos, textos con estado (`VERIFICADO`, `PENDIENTE`,
`PROPUESTO`) en campos como `acceptance_criteria`, `qa_traceability`, `pending_decisions` y
`sources_used`. Por eso el cliente guarda la respuesta íntegra en
`work/stories/<fecha>-<slug>.hermes.json` y `/enrich` hace el mapeo al expediente. Puede tardar
varios minutos (timeout 420 s, configurable con `HERMES_TIMEOUT`).

**Un HTTP 200 no prueba que Hermes consultó una fuente.** Solo cuentan las que la respuesta
declara consultadas, con su referencia (por ejemplo, rama y commit). Si Hermes no tiene la
rama pedida y usa otra, el expediente lo dice.

## Códigos de salida del cliente

| Código | Significado | Qué hacer |
|---|---|---|
| 0 | Respuesta guardada | Revisar el resumen y mapear al expediente |
| 3 | Falta URL o token | `setup-hermes` |
| 4 | Token rechazado (401/403) | Verificar o rotar el token |
| 5 | Red o timeout | Reintentar; subir `HERMES_TIMEOUT` |
| 6 | Otro error HTTP | Revisar el mensaje |
| 7 | Respuesta no JSON | Reportar al administrador de Hermes |

## Pruebas

`tests/hermes/test-hermes.sh` prueba todo sin red contra un Hermes simulado
(`tests/hermes/mock-hermes.pl`), en bash y PowerShell. `HERMES_LIVE=1` agrega una
verificación contra el Hermes real configurado.
