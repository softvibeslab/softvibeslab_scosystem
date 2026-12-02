# Rules Neutrales

Fuente de verdad de las reglas por contexto del Softlab. Cada `.md` es una regla en
formato compatible con `.claude/rules/` (frontmatter opcional `paths:` para cargarla solo
cuando se tocan esos archivos; sin `paths` la regla es siempre activa).

`install/build-adapters.*` las copia a `.claude/rules/`. Las reglas siempre activas (sin
`paths:`) se inyectan ademas en el bloque generado `softlab:workflow` de cada adaptador de
reglas (`AGENTS.md`, `GEMINI.md`, `.github/copilot-instructions.md`, `.cursorrules`,
`.windsurfrules`, `.clinerules`, `.continue/rules/softlab.md`) y en
`.cursor/rules/softlab-workflow.mdc`. Asi una regla nueva llega a todas las herramientas.

Regla: edita aqui, nunca en `.claude/rules/`. Ante divergencia, gana `rules-neutral/`.
Fuente de reglas globales: `AGENTS.md`.
