---
name: estimate
description: "Estima una historia o requerimiento enriquecido para cotizacion (carril Descubrimiento) con horas de desarrollo asistido por IA y el harness - desglose por actividad y rol con PERT optimista/probable/pesimista, contingencia por incertidumbre segun los puntos abiertos, supuestos, exclusiones, riesgos que cambian el precio y condiciones de re-estimacion, en la seccion de estimacion del mismo expediente. Usar cuando piden tiempos, esfuerzo, cotizacion o propuesta, sin desarrollar."
---

# Estimacion Para Cotizacion

Carril Descubrimiento (`rules-neutral/workflow-lanes.md`): se estima sin escribir codigo,
sobre el expediente de la historia. Seccion 24 de `templates/story-enrichment-template.md`.

## Modo de estimacion: con IA y harness

Por defecto se estima el esfuerzo **con IA y el harness**, no el tradicional: el expediente
ya esta enriquecido, las pruebas se generan desde los escenarios y datos aceptados, el codigo
lo asiste el agente con TDD y la documentacion y QA usan `/document` y `/qa-validate`. No
infles las horas con el esfuerzo manual que la IA reemplaza. Lo que no se acelera con IA
(decisiones del PO, definicion de datos y contratos, aprobaciones, UAT y coordinacion) se
estima con su duracion real. Usa el modo `tradicional` solo si el usuario lo pide o el
equipo no trabaja con IA, y dilo en la seccion.

## Pasos

1. **Expediente primero.** Si no existe `work/stories/<fecha>-<slug>.md`, corre `/enrich`.
   Se puede estimar con la historia en `BORRADOR` o `EN REVISION`: la incertidumbre se
   declara, no se oculta.
2. **Base.** Anota version de la historia, Readiness y puntos abiertos bloqueantes (Q-xx).
   Arma el **inventario de cambios**: por componente (cada app, servicio, datos, pruebas), el
   cambio concreto y su evidencia (archivo, consulta, endpoint, escenario o pregunta). Revisa
   que cubra todos los AC, escenarios y repos de la historia; lo que no esta ahi no se estima.
3. **Desglose.** Una fila por actividad (refinamiento, diseno, desarrollo por capa,
   pruebas automatizadas desde los escenarios ESC-xx, QA, UAT con PO, documentacion,
   despliegue, gestion). Cada fila con rol y horas optimista/probable/pesimista;
   PERT = (O + 4P + Pe) / 6. Usa el alcance, los escenarios y las capas del expediente;
   lo que no esta en el alcance no se estima.
4. **Sin extremos.** Cada hora sale del inventario. El pesimista de una fila no supera 1,6
   veces el probable salvo un riesgo concreto que lo justifique en la nota.
5. **Contingencia.** Solo sobre el PERT. Con IA y harness: 10 % base + 1 % por punto abierto
   bloqueante, maximo 20 % (tradicional: 10 % + 5 %, maximo 40 %). El rango es la suma de
   optimistas a la suma de pesimistas, sin contingencia (no se cuenta dos veces).
6. **Condiciones.** Supuestos de la cotizacion (incluye cada supuesto de la seccion 4 que
   mueva el esfuerzo), exclusiones, riesgos que cambian el precio (riesgo -> horas),
   condiciones para re-estimar y validez.
7. **Duracion.** Equipo, dedicacion y calendario estimado.
8. **Verifica y entrega.** Recalcula PERT, totales y rango antes de entregar; la
   contingencia debe salir de su regla. Luego Resumen para el PO o cliente: rango de horas, duracion, supuestos clave y
   preguntas cuya respuesta cambia el numero.

## Reglas

- Una estimacion no es aprobacion de alcance ni autoriza desarrollo.
- No escondas incertidumbre en un numero unico: rango y supuestos siempre.
- Sin tarifas ni datos comerciales reales en el repo si no fueron autorizados.
