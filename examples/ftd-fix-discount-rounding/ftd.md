# FTD: fix-discount-rounding

**Status:** done
**Lane:** FTD
**Author:** `backend-dev`
**Branch:** `fix/discount-rounding`
**Date:** 2026-10-13
**Ticket:** `BUG-0000` (ficticio)
**Historia:** `historia.md`

> Ejemplo ficticio y neutral del carril Fast-Track (`rules-neutral/workflow-lanes.md`).
> Muestra un bug de una sola capa resuelto test-first con evidencia RED -> GREEN.

## Claridad

- **Solicitud:** soporte reporta que el recibo muestra un centavo menos con descuento porcentual.
- **Entendimiento:** cambiar solo el redondeo del total con descuento a half-up al centavo; no tocar la regla de precios ni el recibo.
- **Hecho cuando:** 10.249 con descuento se muestra como 10.25 y las pruebas de redondeo pasan.

| # | Pregunta | Respuesta | Estado |
|---|---|---|---|
| 1 | Se recalculan transacciones historicas? | No, solo hacia adelante (PO) | Respondida |

## Intencion

El total con descuento porcentual se redondea hacia abajo (10.249 -> 10.24) y el
cliente ve un centavo menos que el calculado en el recibo. Debe redondear al centavo
mas cercano (half-up), como ya documenta la regla de precios.

## Alcance

- Incluye: funcion de calculo de descuento del servicio de precios.
- No incluye: cambiar la regla de precios ni el formato del recibo.
- Capa: backend

## Escalamiento

Confirma que NO aplica ninguno (si alguno aplica, este trabajo va por CP0-CP5):

- [x] Una sola capa.
- [x] Sin cambio de contrato (API/OpenAPI, eventos, payloads).
- [x] Sin cambio de esquema ni migraciones.
- [x] Sin auth, autorizacion, datos sensibles ni superficie externa nueva.
- [x] Sin dependencias nuevas.
- [x] Sin decision que amerite ADR.
- [x] Menos de 2 dias.

## Checklist (tests primero)

- [x] T01-test: 10.249 con descuento redondea a 10.25 - hecho cuando `dotnet test --filter Discount_RoundsHalfUp` FALLA con `expected 10.25, received 10.24`.
- [x] T01-impl: usar redondeo half-up al centavo - hecho cuando `dotnet test --filter Discount_RoundsHalfUp` PASA.
- [x] T02-test: 10.244 sigue en 10.24 (borde inferior) - hecho cuando la prueba existe y pasa junto a T01 sin cambiar la implementacion.

## Evidencia

| Tarea | Fase | Comando | Resultado observado |
|---|---|---|---|
| T01 | RED | `dotnet test --filter Discount_RoundsHalfUp` | 1 failed: expected 10.25, received 10.24 |
| T01 | GREEN | `dotnet test --filter Discount_RoundsHalfUp` | 1 passed |
| T02 | GREEN | `dotnet test --filter Discount_` | 2 passed (borde inferior cubierto) |
| Suite | GREEN | `dotnet test` | 148 passed, 0 failed |

Excepcion TDD (solo si aplica): N/A

## TRUST 5 (alcance FTD)

- [x] Tested: evidencia RED -> GREEN arriba y suite completa en verde.
- [x] Readable: nombres claros, sin codigo muerto.
- [x] Unified: sigue los patrones de la capa.
- [x] Secured: sin secretos ni datos reales; inputs validados si aplica.
- [x] Trackable: commit `fix: round discount half-up (BUG-0000)` referencia este documento.

## Siguiente

Nada pendiente; PR fusionado.
