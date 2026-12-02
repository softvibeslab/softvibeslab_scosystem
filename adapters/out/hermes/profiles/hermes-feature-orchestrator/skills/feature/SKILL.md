---
name: feature
description: "Guia una feature completa por el ciclo CP0-CP5 - scaffold, checkpoints, aprobaciones y cierre con TRUST 5. Usar al iniciar o retomar una iniciativa."
---

# Feature (CP0-CP5)

Orquesta una iniciativa de punta a punta. Cada checkpoint termina en aprobacion humana; no avances dos checkpoints en un mismo paso.

## Pasos

0. **Historia lista (gate).** Ubica el expediente `work/stories/<...>.md` y corre `install/verify-story.* <ruta>`. Si no existe o no esta LISTA, no sigas: muestra los pendientes y corre `/enrich`. Unica salida: `Excepcion Ready: <razon>` aprobada por el PO. La ruta se cita en `**Historia:**` de `cp0-intake.md`.
1. **Carril**: confirma que el trabajo va por el carril Contrato (`rules-neutral/workflow-lanes.md`). Si es un cambio acotado a una capa sin contrato nuevo, ofrece `/ftd`; si es acotado con contrato claro, ofrece el modo ai-specs.
2. **Ubicacion**: pregunta (si no esta claro) nombre de la feature, area y capas afectadas. Si ya existe carpeta en `work/features/`, retoma desde su checkpoint actual. En un producto instalado, todo expediente vive en `work/features/` o `ai-specs/changes/` de la raiz del producto, nunca dentro de `.softlab/`.
3. **Scaffold**: `install/scaffold-feature.*` (modo CP0-CP5) o `install/scaffold-ai-spec.*` (modo ai-specs; criterio en `docs/cp0-cp5-vs-ai-specs.md`).
4. **CP0 Intake**: corre `/intake`.
5. **CP1 Contexto guiado**: consolida contexto, riesgos y preguntas abiertas; valida DoR.
6. **CP2 SPEC**: corre `/spec`; cada criterio de aceptacion queda enlazado a una prueba con nombre. Decisiones tecnicas relevantes -> `/adr`. Frontera dura: sin SPEC aprobada no hay codigo.
7. **CP3 Diseno y plan**: tareas por capa activa (perfil local `runtime.<capa>`) en pares test -> implementacion (`Txx-test` / `Txx-impl`), contratos y seccion Repo Paths (spec <-> codigo). Delega en los subagentes especialistas por capa; `qa-test-strategist` deriva las pruebas desde los criterios de la SPEC.
8. **Implementación después de CP3**: ejecuta los pares en orden (`rules-neutral/workflow-tdd.md`): prueba que falla por la razon esperada (RED), implementacion minima (GREEN), refactor con la suite en verde. Registra la salida RED y GREEN en la tabla de evidencia TDD de `cp4-validation.md`. No cambies la expectativa de una prueba para hacerla pasar.
9. **CP4 Validación**: ejecuta criterios, gates, seguridad y TRUST 5; no mezcles la
   implementación con el checkpoint de evidencia. Hallazgos serios pasan por
   `finding-verifier` antes de bloquear.
10. **CP5 Cierre**: corre `/trust5` (gate obligatorio, con evidencia ejecutada) y `install/verify-governance.* <raiz> --feature <carpeta> --strict`, llena `templates/closure-template.md` y registra aprendizajes.

## Reglas

- El gate TRUST 5 no es opcional ni declarativo: si `/trust5` reporta NO PASA, la feature no cierra.
- Privacy by default en todos los artefactos.
- Estado y evidencia viven en la carpeta de la feature, no en la conversacion.
