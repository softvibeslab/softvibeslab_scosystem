# ADR 0001 - Runtime Split (Backend Poliglota)

**Status:** accepted  
**Date:** `2026-06-10`  
**Owner:** `Architecture (ARCH)`

> Ejemplo ficticio y neutral. Por que el backend usa dos runtimes.

## Context

La feature necesita CRUD de inventario (logica de negocio, ya en .NET) y una proyeccion de demanda (calculo estadistico/modelo, donde el equipo es mas productivo en Python). Forzar un solo runtime degrada uno de los dos casos.

## Decision

Backend **poliglota**: `GET /inventory` en **dotnet-core (C#)** y `GET /inventory/forecast` en **python (fastapi)**, bajo un **unico contrato OpenAPI v1**. El contrato es la frontera; cada endpoint tiene un solo dueno.

## Consequences

### Positive

- Cada parte usa el runtime mas adecuado.
- La UI consume un contrato; no sabe ni le importa el runtime.
- Servicios despliegan y escalan por separado.

### Negative

- Dos pipelines/CI (xUnit y pytest) y dos repos de servicio.
- Hay que vigilar la conformidad del contrato entre runtimes (contract test).

### Neutral

- Requiere alinear `error_model` y auth en ambos.

## Alternatives

| Alternative | Reason Accepted / Rejected |
|---|---|
| Todo en C# | Rechazado: proyeccion/ML menos productiva en C# |
| Todo en Python | Rechazado: reescribir CRUD de negocio ya estable en .NET |
| Poliglota con contrato unico | Aceptado: mejor runtime por endpoint sin acoplar la UI |

## Validation

- `contract-conformance` (ambos runtimes contra el mismo OpenAPI) en `cp4-validation.md`.

## Regla Generica

Una capa puede declarar varios runtimes en `runtime.<capa>` (lista). El contrato (CP2) es la frontera; CP3 asigna runtime por endpoint/servicio. Ver `../stack-guides/README.md` (seccion Poliglota).
