---
name: intake
description: "Captura una necesidad nueva (CP0) usando la plantilla de intake del Softlab. Usar cuando llega una idea, peticion o problema sin estructurar."
---

# Intake (CP0)

Convierte una necesidad dispersa en un intake verificable.

## Pasos

0. Confirma el carril (`rules-neutral/workflow-lanes.md`): si es una pregunta, responde sin crear artefactos; si es un cambio acotado a una capa sin contrato nuevo, ofrece `/ftd` en lugar de CP0.
1. Si no existe expediente de historia, corre `/enrich` primero (o en paralelo): el intake lo cita en `**Historia:**` y no se pasa a desarrollo hasta que este LISTA.
2. Pregunta (si no esta claro): problema, valor esperado, area solicitante, urgencia y capas que podria tocar.
3. Crea el documento desde `templates/intake-template.md`. Si la iniciativa ya tiene carpeta de feature, guardalo ahi; si no, usa `install/scaffold-feature.*` para crearla.
4. Llena todas las secciones sin inventar datos: lo que no se sabe se marca como pregunta abierta.
5. Evalua contra DoR (`core/definition-of-ready-done.md`): si la iniciativa supera 2 dias, indica que necesitara SPEC (CP2).
6. Cierra con: siguiente checkpoint, dueno propuesto, riesgos y preguntas abiertas.

## Reglas

- Privacy by default: sin datos reales, secretos ni nombres de clientes.
- Documentacion funcional en el idioma del proyecto; identificadores en ingles.
- No avances a implementacion: el intake solo abre el ciclo CP0-CP5.
