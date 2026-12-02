# Guard de comandos y decisiones no pedidas

> **Revisión:** 2026-11-04 · Softlab (Unreleased, posterior a 1.0.0)

Dos protecciones que trabajan juntas:

1. **Guard de comandos** (`pretooluse-bash-guard`): antes de que el agente ejecute un comando
   en Bash o PowerShell, revisa si destruye trabajo o historia compartida sin posibilidad de
   deshacer. Si es así, Claude Code se detiene y **la persona confirma**. Nunca bloquea.
2. **Regla "no decidir lo no pedido"**: el agente no implementa por su cuenta mejoras,
   endurecimientos de seguridad ni comportamientos que nadie solicitó; los deja registrados
   como decisión pendiente para que los decida una persona.

El primero es un mecanismo (un script que corre siempre, sin depender del criterio del
modelo y sin consumir tokens). El segundo es una regla de trabajo que viaja a todas las
herramientas de IA por los adaptadores.

## 1. Guard de comandos

### Qué comandos pide confirmar

| Grupo | Comandos | Por qué |
|---|---|---|
| Historia compartida | `git push --force`, `git push -f`, `git push origin +rama`, `git push --force-with-lease` | Reescribe la historia que el equipo ya pudo haber traído |
| Trabajo local | `git reset --hard`, `git clean -f`, `git checkout .`, `git checkout -- .`, `git restore .` | Descarta cambios sin commit o archivos no versionados |
| Controles del proyecto | `--no-verify` en `commit`, `push`, `merge`, `rebase`, `am`, `cherry-pick`; `git commit -n` | Se salta los hooks del proyecto (pre-commit, gates) |
| Ramas | `git branch -D`, `git branch --delete --force` | Borra una rama aunque su trabajo no esté mergeado |
| Borrado masivo | `rm -rf` (o `-r -f`, `--recursive --force`) y `Remove-Item -Recurse -Force` **sobre** `/`, `~`, `$HOME`, `.`, `..`, `*`, `.git`, `C:\`, `$env:USERPROFILE` | Borra el proyecto, el home o el disco |
| Disco | `dd of=/dev/...`, `mkfs` | Sobrescribe o formatea un dispositivo |
| Código descargado | `curl … \| bash`, `wget … \| sh`, `iwr … \| iex`, `irm … \| iex` | Ejecuta un script remoto sin revisarlo |
| Base de datos | Con un cliente de BD (`sqlite3`, `sqlcmd`, `psql`, `mysql`, `mariadb`, `mongosh`, `duckdb`, `Invoke-Sqlcmd`): `DROP DATABASE/SCHEMA/TABLE`, `TRUNCATE`, `DELETE FROM` sin `WHERE`, `UPDATE … SET` sin `WHERE`, `deleteMany({})`, `drop()` | Borra o reescribe datos completos |

Lo que **no** dispara nada, a propósito:

- `rm -rf build/tmp` u otra carpeta acotada; `rm archivo-con-guiones.md`.
- `git push -u origin rama`, `git reset HEAD~1`, `git restore src/app.kt`,
  `git restore --staged .` (solo saca del índice), `git branch -d` (rama ya mergeada).
- `DELETE … WHERE …`, `SELECT`, `grep -rn "DROP TABLE" docs/` (no hay cliente de BD).
- `curl -o install.sh https://…` (descarga sin ejecutar).

La lista es corta a propósito: un guard que pregunta por todo se termina apagando.

### Qué ve la persona

Claude Code muestra el diálogo de permiso con el motivo, por ejemplo:

```text
Softlab: este comando descarta cambios sin commit y puede botar commits
(git reset --hard). No se puede deshacer, así que la persona lo confirma. Si hay una
alternativa acotada (rutas exactas, WHERE, respaldo previo), proponla antes.
```

Se acepta o se rechaza como cualquier permiso. Si se rechaza, el agente recibe el motivo y
debe proponer una alternativa segura (un `git stash`, rutas exactas, un `WHERE`, un
respaldo).

### Cómo decide

El hook recibe el comando completo antes de que se ejecute y lo analiza así:

1. **Separa lo citado.** El texto entre comillas se aparta antes de analizar, para que sus
   `;`, `|` o `&&` no corten nada y sus palabras no parezcan comandos. Por eso
   `echo "nunca corras git reset --hard"` o `git commit -m "docs: explica --no-verify"` no
   piden confirmación: mencionan un comando, no lo ejecutan.
2. **Parte en segmentos ejecutados** por `&&`, `||`, `;`, `|`, `&` y saltos de línea.
3. **Encuentra el programa real de cada segmento**, saltando asignaciones (`GIT_TRACE=1`) y
   envoltorios (`sudo`, `env`, `command`, `time`, `nohup`, `exec`, `xargs`), y quitando la
   ruta y `.exe` (`/usr/bin/git`, `git.exe`).
4. **Abre lo que se ejecuta por dentro**: el texto de `bash -c "…"`, `sh -c`, `zsh -c`,
   `pwsh -Command "…"`, `eval '…'` e `Invoke-Expression` se analiza como un comando más
   (hasta 3 niveles).
5. **Aplica las reglas al programa que corre.** Las de git miran el subcomando real
   (saltando `git -C dir` y `git -c k=v`) y distinguen mayúsculas (`-D` no es `-d`). Las de
   borrado exigen flags recursivo **y** forzado **y** un destino raíz. Las de SQL solo se
   evalúan si el comando ejecuta un cliente de BD, e incluyen el texto de un heredoc.

Si el JSON no se puede leer, no hay comando o algo falla dentro del hook, **deja pasar**
(falla abierto): el guard nunca rompe una sesión.

### Dónde está y cómo se registra

| Pieza | Ruta |
|---|---|
| macOS / Linux (bash + perl) | `install/hooks/claude/pretooluse-bash-guard.sh` |
| Windows (PowerShell 5.1 o 7) | `install/hooks/claude/pretooluse-bash-guard.ps1` |
| Despachador | `install/hooks/claude/run-hook.sh` (usa `.ps1` si hay PowerShell; si no, `.sh`) |
| Registro | `.claude/settings.json`, evento `PreToolUse`, matcher `Bash\|PowerShell` |
| Pruebas de paridad | `tests/hooks/test-claude-hooks.sh` |

En un producto, `install-into-project.*` lo registra junto con los demás hooks en
`.claude/settings.json`. Si el producto ya tenía su propio `settings.json`, la propuesta queda
en `.claude/settings.softlab.json` y hay que agregar este bloque a mano:

```json
{ "matcher": "Bash|PowerShell",
  "hooks": [ { "type": "command", "command": "bash .softlab/install/hooks/claude/run-hook.sh pretooluse-bash-guard" } ] }
```

Reinicia Claude Code después de instalar o actualizar para que tome el hook.

### Apagarlo

Para una sesión o una máquina concreta (por ejemplo, un agente sin persona que confirme):

```bash
export SOFTLAB_BASH_GUARD=off
```

```powershell
$env:SOFTLAB_BASH_GUARD = 'off'
```

No hay forma de apagarlo desde el repo: así un cambio en el proyecto no puede desactivarlo
en silencio para todo el equipo.

### Probarlo

```bash
bash tests/hooks/test-claude-hooks.sh          # macOS / Linux; con pwsh en PATH prueba también la .ps1
```

A mano:

```bash
printf '%s' '{"tool_name":"Bash","tool_input":{"command":"git reset --hard"}}' \
  | bash install/hooks/claude/run-hook.sh pretooluse-bash-guard
# {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask",...}}

printf '%s' '{"tool_name":"Bash","tool_input":{"command":"git status"}}' \
  | bash install/hooks/claude/run-hook.sh pretooluse-bash-guard
# (sin salida: se permite)
```

### Límites

- Es un hook de **Claude Code**. En Codex, Cursor, Copilot, Gemini y las demás herramientas
  no hay un evento equivalente; ahí aplica la regla escrita en los adaptadores, sin
  enforcement.
- No ve el contenido de archivos: `sqlite3 copia.db < borrar.sql` no se analiza por dentro.
- No reemplaza permisos, respaldos ni la protección de ramas del servidor; es una red de
  seguridad para el agente. Los comandos que una persona escribe en su propia terminal no
  pasan por aquí.

## 2. Regla "no decidir lo no pedido"

Vive en la regla común de carriles (`rules-neutral/workflow-lanes.md`) y en el agente
`security` (1.2.0), y llega a todas las herramientas por `build-adapters`:

- Una mejora, endurecimiento de seguridad, comportamiento extra o cambio de un requisito que
  nadie solicitó **no se implementa** por cuenta propia.
- Se registra en el documento de la feature (`ftd.md` o CP correspondiente) como **decisión
  pendiente**: qué, por qué y la recomendación. La decide una persona.
- Un requisito pedido **no se omite "por seguridad"**. Si parece inseguro, se explica el
  riesgo concreto y se pregunta.

Ejemplo: la historia pide iniciar sesión con token o con OAuth. El agente cree que el token
es débil. No lo elimina ni agrega un segundo factor; implementa lo pedido y deja:

```markdown
| # | Decisión pendiente | Por qué | Recomendación | Estado |
|---|---|---|---|---|
| D1 | ¿Mantener el login por token? | Un token sin expiración permite reuso si se filtra | Mantenerlo con expiración de 24 h y revocación; evaluar 2FA en otra historia | Abierta |
```

El agente `security` sigue exigiendo valores seguros por defecto **dentro del alcance** de lo
pedido; lo que queda fuera es un hallazgo con riesgo y recomendación, no un cambio.
