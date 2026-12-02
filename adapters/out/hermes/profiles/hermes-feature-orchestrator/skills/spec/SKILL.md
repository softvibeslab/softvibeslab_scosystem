---
name: spec
description: "Crea o revisa una SPEC (CP2) con la plantilla oficial. Usar para iniciativas mayores a 2 dias o cuando se pide \"spec\", \"especificacion\" o contrato antes de codigo."
---

# SPEC (CP2)

Contrato antes de codigo: la SPEC es la frontera. Nada se implementa fuera de ella.

## Pasos

1. **Historia lista (gate).** Ubica el expediente `work/stories/<...>.md` y corre `install/verify-story.* <ruta>`. Si no existe o no esta LISTA, no sigas: muestra los pendientes y corre `/enrich`. Unica salida: `Excepcion Ready: <razon>` aprobada por el PO. Los AC, escenarios y datos aceptados de la historia son la base de los criterios de la SPEC.
2. Verifica que exista intake (CP0) y contexto guiado (CP1). Si faltan, ofrece correr `/intake` primero.
3. Scaffold: usa `install/scaffold-feature.*` (modo CP0-CP5) o `install/scaffold-ai-spec.*` (modo ai-specs; ver `docs/cp0-cp5-vs-ai-specs.md` para elegir). En un producto instalado, el resultado debe quedar en `work/features/` o `ai-specs/changes/` de la raiz del producto, nunca dentro de `.softlab/`.
4. Llena `templates/spec-template.md`: problema, alcance, contratos por capa, criterios de aceptacion, riesgos, datos. Cada criterio de aceptacion es verificable (dado / cuando / entonces) y nombra la prueba que lo demostrara; esas pruebas se escriben primero en la implementacion.
5. Las capas activas salen de `team-bootstrap/project-profile.local.yml` (`runtime.<capa>`); no asumas stack.
6. Marca todo supuesto como pregunta abierta. No inventes APIs, rutas, metricas ni datos.
7. Valida DoR antes de declarar la SPEC lista y pide aprobacion humana antes de pasar a CP3.

## Reglas

- Si la decision tecnica es relevante, genera ademas un ADR (`/adr`).
- Si toca datos, aplica `database-context/database-context-policy.md`.
