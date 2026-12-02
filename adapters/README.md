# IDE / Copilot Adapters

El ecosistema declara una **unica fuente de verdad** de reglas para agentes: `../AGENTS.md`.
Cada IDE o copilot lee un archivo distinto, asi que el paquete incluye un adaptador delgado por herramienta. Todos repiten las mismas reglas y apuntan a `AGENTS.md`.

El marco es **agnostico de IDE**: Cursor, Copilot, Antigravity, VS Code, Visual Studio, JetBrains, Claude Code, Gemini CLI, Windsurf, Continue, Cline, Aider u otra IA deben seguir el mismo contrato CP0-CP5. Si una herramienta no tiene archivo propio, usa el contrato paste-anywhere.

## Mapa De Adaptadores

Registro extensible y legible por maquina en `registry.yml`. Resumen:

| Herramienta | Archivo que lee | Ubicacion en el paquete |
|---|---|---|
| Claude Code | `CLAUDE.md` | `../CLAUDE.md` |
| GitHub Copilot | `.github/copilot-instructions.md` | `../.github/copilot-instructions.md` |
| Cursor (legacy) | `.cursorrules` | `../.cursorrules` |
| Cursor (moderno) | `.cursor/rules/softlab.mdc` | `../.cursor/rules/softlab.mdc` |
| Windsurf | `.windsurfrules` | `../.windsurfrules` |
| Gemini CLI | `GEMINI.md` | `../GEMINI.md` |
| Cline | `.clinerules` | `../.clinerules` |
| Continue | `.continue/rules/softlab.md` | `../.continue/rules/softlab.md` |
| Aider | `.aider.conf.yml` (carga `AGENTS.md`) | `../.aider.conf.yml` |
| Cualquier otra IA | `prompts/neutral-agent-contract.md` (paste-anywhere) + `AGENTS.md` | `../prompts/neutral-agent-contract.md` |

> Antigravity, VS Code, Android Studio, Visual Studio y JetBrains consumen el adaptador del agente IA que tengas instalado (Copilot, Claude, Gemini, etc.), no un archivo propio. Para VS Code + Continue/Cline u otra IA, crea su adaptador desde `_template.md`.

## Agregar Una IA Nueva

1. Copia `_template.md` al archivo de reglas que tu herramienta lee (p.ej. `.continuerules`, `.clinerules`).
2. Llena los datos (resumen de `AGENTS.md`).
3. Registra la entrada en `registry.yml`.
4. No se toca el core: los adaptadores son plug-ins.

## Como Mantenerlos

1. Edita las reglas en `../AGENTS.md` (fuente de verdad).
2. Refleja el cambio en cada adaptador (son resumenes delgados).
3. No agregues reglas exclusivas a un adaptador; si una regla aplica, va en `AGENTS.md`.

## Regla

Un adaptador nunca contradice `AGENTS.md`. Ante divergencia, gana `AGENTS.md`.
