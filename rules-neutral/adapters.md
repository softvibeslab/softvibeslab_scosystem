---
paths:
  - agents-neutral/**
  - skills-neutral/**
  - rules-neutral/**
  - .claude/**
  - adapters/**
  - .cursor/**
---

# Regla: fuente neutral y adapters generados

- `.claude/agents/`, `.claude/skills/`, `.claude/rules/`, `adapters/out/`, `.cursor/rules/softlab-workflow.mdc` y el bloque `<!-- BEGIN softlab:workflow -->` de cada adaptador de reglas son GENERADOS. Nunca los edites a mano: edita `agents-neutral/`, `skills-neutral/` o `rules-neutral/` y corre `install/build-adapters.*`.
- Tras editar una fuente neutral, regenera y commitea fuente + generado juntos; `build-adapters -Check` falla si divergen.
- El resto de `.cursor/agents/`, `.cursor/rules/` y de cada adaptador de reglas (fuera del bloque) se mantiene A MANO: no lo sobreescribas con contenido neutral.
- Herramienta nueva: registra en `adapters/registry.yml` y crea su archivo desde `adapters/_template.md`.
- Fuente de reglas globales: `AGENTS.md`; ningun adaptador puede contradecirlo.
