---
name: test-plan
description: "Disena el plan de pruebas de una historia, FTD o feature - matriz de casos trazable requisito/criterio -> caso -> nivel (unit, integration, e2e, manual), casos positivos, negativos, borde y de regresion, datos de prueba anonimos y criterios de entrada/salida. Usar antes de implementar (tests primero) o cuando QA necesita cobertura explicita."
---

# Plan De Pruebas

Plan proporcional al riesgo y escrito ANTES de implementar. Plantilla:
`templates/test-plan-template.md`. Regla TDD: `rules-neutral/workflow-tdd.md`. Apoyo:
agente `qa-test-strategist`.

## Pasos

1. **Parte de la historia LISTA** (`install/verify-story.*`): sus AC, escenarios ESC-xx y
   datos DS-xx aceptados por el PO son la base; agrega `cp2-spec.md` (REQ-xx) o el `ftd.md`
   si existen. Sin historia LISTA, pide `/enrich` primero.
2. **Ubica el plan**: `work/features/<carpeta>/test-plan.md` (o una seccion del `ftd.md` en
   el carril FTD).
3. **Estrategia por tipo**: decide que niveles aplican y con que herramienta, usando
   `verification.test_cmd` del perfil local. Prefiere el nivel mas bajo que prueba el
   comportamiento (piramide de pruebas).
4. **Matriz de casos** (TC-xxx): cada REQ/AC tiene al menos un caso; agrega negativos, borde
   y regresion del comportamiento existente que el cambio puede romper. Columna de
   trazabilidad obligatoria.
5. **Datos de prueba**: reutiliza los sets DS-xx validados por el PO como fixtures; si un
   caso tecnico necesita datos nuevos, generalos y anotalos. Nunca datos reales.
6. **Entrada/salida**: criterios de inicio y de salida (p. ej. 0 fallos high, AC cubiertos).
7. **Pares TDD**: cada caso automatizable se vuelve `Txx-test` / `Txx-impl` en el plan CP3 o
   en el checklist del FTD.
8. **Riesgo residual**: lo que no se probara y por que, visible para el accountable.

## Reglas

- Un AC sin caso de prueba es un hueco: reportalo, no lo ocultes.
- No adaptes el caso al codigo; si la expectativa estaba mal, registrala como decision.
- Devuelve: ruta del plan, cobertura REQ/AC -> TC y huecos encontrados.
