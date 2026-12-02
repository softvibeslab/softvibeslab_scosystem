# Skills Neutrales

Fuente de verdad de los workflows invocables del Softlab. Cada archivo `.md` define
un workflow en formato neutral (frontmatter `name` + `description`, cuerpo en markdown).

`install/build-adapters.*` los convierte al formato de cada herramienta:

- Claude Code: `.claude/skills/<name>/SKILL.md` (se invocan con `/<name>`)
- Codex: `adapters/out/codex-prompts/` contiene versiones planas que puedes reutilizar
  como prompts; `AGENTS.md` sigue siendo la fuente de reglas del proyecto.
- Otras IAs: pega el cuerpo del archivo como prompt. Las reglas que las skills aplican
  (carriles, TDD, gobernanza) ya les llegan por el bloque `softlab:workflow` de su adaptador.

Regla: edita aqui, nunca en las carpetas generadas. Ante divergencia, gana `skills-neutral/`.
Fuente de reglas globales: `AGENTS.md`.
