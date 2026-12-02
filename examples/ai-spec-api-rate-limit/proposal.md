# Proposal

**Change:** `api-rate-limit`  
**Owner:** `Backend`  
**Date:** `2026-06-05`  
**Stage:** enrich -> propose

> Ejemplo ficticio y neutral del modo ai-specs. Mapea a CP0 (enrich) y CP1 (propose).
> Mapa completo: `../../ai-specs/mapping-cp0-cp5.md`.

## Enrich (contexto)

- Origen: alerta de abuso + un cliente saturo el API con reintentos.
- Hechos: no hay limite de tasa; un cliente puede degradar a todos.
- Supuestos: el trafico legitimo esta muy por debajo del limite propuesto.
- Faltantes: limite por cuenta o por IP? -> por cuenta (resuelto en propose).
- No-goals: no incluye planes de cuota facturables; no toca autenticacion.

## Propose (problema y necesidad)

- Problema: el API no se protege de exceso de solicitudes; un cliente puede degradar el servicio.
- Usuarios / necesidades: operaciones necesita estabilidad; clientes necesitan respuestas predecibles.
- Valor esperado: 0 incidentes de saturacion por un solo cliente.
- Riesgos: limite mal calibrado bloquea trafico legitimo -> empezar en modo observacion.

## Gate

- [x] Contexto y no-goals claros (CP0).
- [x] Problema y necesidad aprobados por humano (CP1).
