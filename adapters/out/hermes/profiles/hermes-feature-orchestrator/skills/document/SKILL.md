---
name: document
description: "Produce o actualiza la documentacion de una historia o feature a partir del expediente aprobado y lo implementado - manual o guia de usuario, notas de version, documentacion de API o contratos, runbook de operacion y registro de decisiones - verificando que cada afirmacion tenga fuente. Usar al cerrar una historia, antes de UAT o cuando se pide documentar."
---

# Documentacion

Documenta lo que se aprobo y se construyo, no lo que se imagina. Fuente: el expediente
`work/stories/<...>.md` (seccion 20 lista que documentar), la SPEC o el FTD y el codigo.
Apoyo: agente `tech-writer`.

## Pasos

1. **Que documentar.** Lee la seccion 20 del expediente; si no existe, propon la lista por
   audiencia: usuario final, soporte/operacion, integradores, equipo.
2. **Por tipo:**
   - Guia de usuario: tarea, pasos, mensajes y errores, desde los escenarios UAT aceptados.
   - Notas de version: que cambia para el usuario, en una o dos frases por cambio.
   - API o contratos: endpoints/eventos con ejemplos tomados de los datos de prueba.
   - Runbook: como desplegar, verificar, revertir y diagnosticar.
   - Decisiones: enlaza ADR o decision log.
3. **Fuente por afirmacion.** Cada comportamiento descrito apunta a un AC, escenario o
   archivo; lo que no tiene fuente se quita o se pregunta.
4. **Ubicacion.** Donde el producto guarda su documentacion (perfil local o convencion del
   repo); enlaza desde el expediente y marca la seccion 20.
5. **Verifica.** Enlaces relativos validos, ejemplos sin datos reales ni secretos, idioma
   funcional del proyecto.

## Reglas

- Ejemplos con datos simulados del expediente, nunca reales.
- Documentacion funcional en el idioma del proyecto; identificadores en ingles.
