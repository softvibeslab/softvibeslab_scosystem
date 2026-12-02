# Principles

> Idioma: **Espanol** · [English](principles.en.md)

## 1. Spec Before Code

Toda iniciativa mayor a dos dias inicia con spec navegable, alcance escrito, criterios de aceptacion, riesgos y RACI.

## 2. TDD For Production Code

El codigo productivo se escribe con la prueba primero: cada comportamiento empieza con una
prueba que falla por la razon esperada (RED) y termina cuando esa prueba pasa (GREEN). La
salida observada de ambos pasos queda como evidencia. Excepciones (spike desechable, ajuste
puramente visual, configuracion) se declaran con razon, nunca en silencio. Regla:
`rules-neutral/workflow-tdd.md`.

## 3. TRUST 5 Before Delivery

Toda entrega pasa por:

- Tested
- Readable
- Unified
- Secured
- Trackable

## 4. Human Approval At Checkpoints

Los agentes pueden preparar artefactos y recomendaciones, pero no aprueban decisiones criticas por si solos.

## 5. Decisions Are Versioned

Las decisiones tecnicas relevantes usan ADR. Las decisiones de negocio relevantes usan decision log o ADR de negocio.

## 6. Shared Memory

Cada sesion significativa cierra con objetivo, archivos tocados, decisiones, pendientes y evidencia.

## 7. Privacy By Default

No se comparten fuentes crudas, datos sensibles, credenciales ni logs con datos privados sin aprobacion explicita.

## 8. Friction Proportional To Risk

Cada peticion toma un carril (Respuesta, FTD o Contrato) segun su riesgo: silencio para lo
trivial, ceremonia completa donde un error es caro. Un proceso que molesta en lo inofensivo
termina apagado y deja de proteger lo que importa. Regla: `rules-neutral/workflow-lanes.md`.

