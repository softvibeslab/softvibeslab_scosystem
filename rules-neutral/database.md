---
paths:
  - database-context/**
---

# Regla: contexto de datos

- Aplica `database-context/database-context-policy.md`: el contexto de BD se conserva solo en forma anonimizada o estructural (DDL, diccionarios, diagramas). Nunca datos de filas reales.
- Si el modelo de datos ya esta documentado (diccionario de datos, CSV de columnas/FK, diagramas ER), consultalo **antes** de leer cualquier `.sql` crudo; no inventes tablas ni columnas.
- Si existe un grafo de conocimiento del esquema, usalo para preguntas de relaciones entre tablas.
- Toda fuente cruda versionada es una excepcion documentada en `install/neutral-allowlist.txt`; no agregues mas sin registrar la excepcion.
