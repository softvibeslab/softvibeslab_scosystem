# SRS (CP1)

**Status:** approved  
**Feature:** `inventory-forecast`  
**Owner:** `Product (PM)`  
**Date:** `2026-06-10`  
**Intake:** `cp0-intake.md`

> Ejemplo ficticio y neutral. Backend poliglota.

## 1. Problem

Operaciones no ve el inventario junto a una proyeccion de demanda; decide a ciegas sobre reabastecimiento.

## 2. Users And Needs

| User / Area | Need | Priority |
|---|---|---|
| Operaciones | Ver inventario por producto | must |
| Operaciones | Ver proyeccion de demanda a 14 dias | must |
| Architecture | Mantener un contrato unico aunque haya dos runtimes | should |

## 3. Vision

Una vista web que combina inventario (CRUD) y proyeccion (modelo), sirviendo ambos desde un contrato unico, con el runtime mas adecuado para cada parte.

## 4. Needs (Functional)

- NEED-001: Listar inventario por producto.
- NEED-002: Obtener proyeccion de demanda a 14 dias por producto.
- NEED-003: La UI consume ambos sin saber que runtime los sirve.

## 5. Needs (Non-Functional)

| Type | Need | Target |
|---|---|---|
| Performance | Listar inventario | < 300 ms p95 |
| Performance | Calcular proyeccion | < 1.5 s p95 |
| Security | Sin datos de cliente individuales | solo agregados |

## 6. Risks

| Risk | Impact | Likelihood | Mitigation |
|---|---|---|---|
| Dos runtimes divergen del contrato | High | Med | Contrato OpenAPI unico como frontera (CP2) |
| Logica duplicada entre C# y Python | Med | Med | Cada endpoint con un solo dueno (CP3) |

## 7. Traceability Matrix

| NEED | Source (CP0) | Future REQ (CP2) | Verification |
|---|---|---|---|
| NEED-001 | inventario CRUD | REQ-001 | integration (C#) |
| NEED-002 | proyeccion | REQ-002 | integration (Python) |
| NEED-003 | UI agnostica | REQ-003 | e2e (Next.js) |

## 8. Human Approval

- [x] Validado con accountable.
- Approved by: `Product (PM)` — Date: `2026-06-10`

## Gate CP1 -> CP2

- [x] Problema, necesidades, riesgos y trazabilidad listos; aprobacion registrada.
