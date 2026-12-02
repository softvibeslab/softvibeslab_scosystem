# Spec (CP2)

**Status:** approved  
**Feature:** `inventory-forecast`  
**Owner:** `Architecture (ARCH)`  
**Date:** `2026-06-10`  
**SRS:** `cp1-srs.md`

> Ejemplo ficticio y neutral. **Un contrato, backend poliglota.** El contrato es la frontera; el runtime es decision de CP3.

## 1. Problem

Falta una vista que combine inventario y proyeccion de demanda desde un contrato unico.

## 2. Users And Areas

| User / Area | Need |
|---|---|
| Operaciones | Inventario + proyeccion |
| Architecture | Contrato unico, runtime flexible |

## 3. Goal

Entregar inventario y proyeccion bajo un contrato OpenAPI v1, con UI Next.js, en 20 dias.

## 4. Scope

Included:

- Contrato OpenAPI v1 con endpoints de inventario y proyeccion.
- UI Next.js que consume ambos.

Excluded:

- Reentrenamiento de modelo en linea; datos individuales.

## 5. Requirements

- REQ-001: `GET /inventory?product=` devuelve stock por producto.
- REQ-002: `GET /inventory/forecast?product=&horizon=14` devuelve proyeccion de demanda.
- REQ-003: Ambos endpoints comparten `error_model` y `auth` del contrato; la UI no distingue runtime.
- REQ-004: El contrato (OpenAPI) es unico y versionado; cada endpoint declara su dueno en CP3.

## 6. RACI

- Accountable: `Product (PM)`
- Responsible: `Backend (C# y Python), Frontend`
- Consulted: `Security, QA`
- Informed: `DevOps`

## 7. Layer Profile

Use:

- backend (runtime poliglota: `[dotnet-core, python]`)
- frontend (runtime: `nextjs`)

## 8. Risks

| Risk | Impact | Mitigation |
|---|---|---|
| Divergencia entre runtimes | High | Contrato OpenAPI unico (REQ-004) |
| Doble dueno de un endpoint | Med | Asignacion 1:1 endpoint-servicio en CP3 |

## 9. Acceptance Criteria

- [ ] `GET /inventory` responde stock correcto.
- [ ] `GET /inventory/forecast` responde proyeccion a 14 dias.
- [ ] Ambos usan el mismo `error_model` y auth.
- [ ] La UI Next.js consume ambos sin logica condicional por runtime.

## Nota Poliglota

El **contrato** define que se expone; **CP3** define con que runtime se implementa cada endpoint. Guias: `../stack-guides/dotnet-core-backend.md`, `../stack-guides/python-backend.md`, `../stack-guides/nextjs-frontend.md`.
