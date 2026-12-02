# FTD: `<titulo-corto>`

**Status:** in-progress
**Lane:** FTD
**Author:** `<git user.name>`
**Branch:** `<rama>`
**Date:** `<yyyy-mm-dd>`
**Ticket:** `<referencia o N/A>`
**Historia (opcional):** N/A

> Carril Fast-Track (`rules-neutral/workflow-lanes.md`). Escribe Intencion, Alcance y
> Checklist ANTES del primer cambio de codigo. Si aparece un criterio de escalamiento,
> para y pasa a CP0-CP5: este documento se vuelve insumo del intake.

## Claridad

Antes de tocar codigo confirma que la solicitud se entiende. Si algo no esta claro, pregunta
aqui y espera la respuesta; si es clara, dejalo dicho en una fila. No requiere expediente de
historia (`/enrich`): eso es del carril Contrato.

- **Solicitud:** `<que se pidio y quien lo pidio>`
- **Entendimiento:** `<que se va a cambiar y que no, en una o dos frases>`
- **Hecho cuando:** `<resultado observable que confirma que esta listo>`

| # | Pregunta | Respuesta | Estado |
|---|---|---|---|
| 1 | `<pregunta, o "Ninguna: la solicitud es clara">` | `<respuesta>` | `<Abierta/Respondida>` |

## Intencion

`<que cambia, para quien y por que vale la pena>`

## Alcance

- Incluye: `<item>`
- No incluye: `<item>`
- Capa: `<una capa de active_layers>`

## Escalamiento

Confirma que NO aplica ninguno (si alguno aplica, este trabajo va por CP0-CP5):

- [ ] Una sola capa.
- [ ] Sin cambio de contrato (API/OpenAPI, eventos, payloads).
- [ ] Sin cambio de esquema ni migraciones.
- [ ] Sin auth, autorizacion, datos sensibles ni superficie externa nueva.
- [ ] Sin dependencias nuevas.
- [ ] Sin decision que amerite ADR.
- [ ] Menos de 2 dias.

## Checklist (tests primero)

Cada comportamiento es un par: la prueba primero (debe fallar por la razon esperada) y luego
la implementacion (esa prueba pasa). Comando: `verification.test_cmd` del perfil.

- [ ] T01-test: `<comportamiento esperado>` - hecho cuando `<comando>` FALLA con `<razon>`.
- [ ] T01-impl: `<cambio>` - hecho cuando `<comando>` PASA.

## Evidencia

Salida OBSERVADA, no intencion. Una fila RED y una GREEN por par.

| Tarea | Fase | Comando | Resultado observado |
|---|---|---|---|
| T01 | RED | `<comando>` | `<resumen de la salida que falla>` |
| T01 | GREEN | `<comando>` | `<resumen de la salida que pasa>` |

Excepcion TDD (solo si aplica): `<razon y validacion manual realizada, o N/A>`

## TRUST 5 (alcance FTD)

- [ ] Tested: evidencia RED -> GREEN arriba y suite completa en verde.
- [ ] Readable: nombres claros, sin codigo muerto.
- [ ] Unified: sigue los patrones de la capa.
- [ ] Secured: sin secretos ni datos reales; inputs validados si aplica.
- [ ] Trackable: commit con referencia a este documento o al ticket.

## Siguiente

`<el unico siguiente paso, para que una interrupcion no cueste nada>`
