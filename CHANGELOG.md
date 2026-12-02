# Changelog

Formato basado en [Keep a Changelog](https://keepachangelog.com/) y versionado semantico (SemVer).
Este changelog versiona **el paquete Softlab**, no las features que lo usan.

## [1.0.0] - 2026-12-02

### Agregado

- Primera version whitelabel de Softlab: metodologia SDD (CP0-CP5, TRUST 5, DoR/DoD),
  carriles de trabajo (Respuesta, Descubrimiento, FTD, Contrato), TDD verificable y
  gobernanza con hooks y verificadores Bash + PowerShell 7.
- 16 agentes neutrales (2 orquestadores y 14 especialistas), 13 skills y 6 reglas, con
  adaptadores para Claude Code, Codex, Cursor, Copilot, Gemini, Windsurf, Cline y Continue.
- Adaptador Hermes Agent: `install/build-hermes-profiles.*` genera un perfil instalable
  (`distribution.yaml`, `SOUL.md`, `skills/`) por agente en `adapters/out/hermes/profiles/`,
  con `--check` anti-drift. Guia: `docs/hermes-agents.md`.
- Orquestadores `hermes-orchestrator` (raiz, `delegation: root`) y
  `hermes-feature-orchestrator` (CP0-CP5), con roster de especialistas (`softlab-roster`).
- `install/scaffold-agent.*` y `templates/agent-template.md` para crear especialistas u
  orquestadores nuevos desde la fuente neutral.
- Integracion opcional con la base de conocimiento Hermes para `/enrich`
  (`docs/hermes-integration.md`).
