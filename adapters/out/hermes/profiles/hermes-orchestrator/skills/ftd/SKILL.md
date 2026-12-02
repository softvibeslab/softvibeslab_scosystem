---
name: ftd
description: "Carril Fast-Track (FTD) para un cambio autorizado y acotado - historia pequena, bug o ajuste en una sola capa. Un documento ftd.md con intencion, alcance, checklist test-first, evidencia RED/GREEN y siguiente paso. Usar cuando el cambio no cumple ningun criterio de escalamiento al carril Contrato (CP0-CP5 o ai-specs)."
---

# FTD (Fast-Track Development)

Mismo rigor de evidencia que CP0-CP5, sin la coordinacion que el ciclo completo existe para
dar. Regla de carriles: `rules-neutral/workflow-lanes.md`. Regla TDD: `rules-neutral/workflow-tdd.md`.

## Pasos

0. **Claridad primero.** No hace falta historia enriquecida. Valida que la solicitud sea
   clara: que se pide, que cambia y que no, y como se sabe que quedo ("Hecho cuando"). Si
   algo no esta claro, haz SOLO las preguntas necesarias (cada una con tu recomendacion) y
   espera la respuesta antes de tocar codigo. Si las respuestas revelan algo grande o
   ambiguo, escala a `/enrich` y al carril Contrato.
1. **Confirma el carril.** Revisa los criterios de escalamiento. Si aplica cualquiera
   (multi-capa, contrato, esquema, auth/datos sensibles, dependencia nueva, ADR, > 2 dias),
   dilo y usa el carril Contrato (`/feature`, o ai-specs si es acotado con contrato claro). Declara en una linea: `Carril: FTD - <razon>`.
2. **Crea el documento ANTES de tocar codigo**: `install/scaffold-feature.* --ftd <slug>`
   (`-Ftd -Slug <slug>` en PowerShell). Queda en `work/features/<fecha>-<slug>/ftd.md` de la
   raiz del producto, nunca dentro de `.softlab/`.
3. **Llena Claridad** (solicitud, entendimiento, Hecho cuando y preguntas con su respuesta;
   si es clara, una fila `Ninguna: la solicitud es clara`), luego **Intencion, Alcance y
   Escalamiento**. Si existe historia enriquecida, citala en `**Historia (opcional):**`. Lo que no sabes es pregunta, no supuesto.
4. **Checklist en pares** desde el "Hecho cuando" (o desde los escenarios ESC-xx y datos
   DS-xx si hay historia): por cada comportamiento, `Txx-test` y `Txx-impl`. Usa el comando de
   `verification.test_cmd` del perfil local.
5. **RED**: escribe la prueba, correla y registra la salida que falla en Evidencia. Debe
   fallar por la razon esperada; si falla por compilacion o sintaxis, no es un RED valido.
6. **GREEN**: implementa lo minimo para que pase, corre la suite y registra la salida.
   Refactoriza con la suite en verde.
7. **Si aparece un criterio de escalamiento a mitad de camino**: para, informa y pasa al
   carril Contrato; el `ftd.md` se vuelve insumo del CP0 o del proposal.
8. **Cierra**: TRUST 5 de alcance FTD (seccion del documento) y
   `install/verify-governance.* <raiz> --feature <carpeta> --strict`. Actualiza `Status:` a
   `done` y deja `Siguiente` con el siguiente paso real (commit, PR o nada).

## Reglas

- Un FTD por cambio; el estado vive en el documento, no en la conversacion.
- Una tarea se marca hecha solo con salida observada; lo que no pudo correr se registra
  como bloqueado.
- Excepciones TDD solo declaradas (`Excepcion TDD: <razon>`).
- Privacy by default: sin datos reales, secretos ni nombres de clientes en la evidencia.
