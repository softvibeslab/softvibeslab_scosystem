# Closure (CP5)

**Status:** closed  
**Feature:** `inventory-forecast`  
**Owner:** `Product (PM)`  
**Date:** `2026-06-10`  
**Validation:** `cp4-validation.md`

> Ejemplo ficticio y neutral. Backend poliglota.

## 1. Summary

Se entrego inventario (C#) y proyeccion de demanda (Python) bajo un contrato OpenAPI v1 unico, consumidos por una UI Next.js que no distingue el runtime.

## 2. Shared Memory

- Objetivo: combinar inventario y proyeccion sin acoplar la UI a un runtime.
- Modulos: `field-ops-api` (C#), `field-ops-forecast` (Python), `field-ops-web` (Next.js).
- Decisiones: `adr-0001-runtime-split.md`.
- Pendientes: cachear la proyeccion; evaluar mover el modelo a un job batch.
- Evidencia: suites por servicio + contract test del sprint-2026-06.

## 3. Decisions Recorded

| Decision | Type | Link |
|---|---|---|
| Inventario en C#, proyeccion en Python, un contrato | ADR | `adr-0001-runtime-split.md` |

## 4. Learnings

| What worked | What to improve | Action |
|---|---|---|
| El contract test atrapo la divergencia de `error_model` | Alinear error_model desde el inicio | Plantilla de error_model compartida entre runtimes |
| UI agnostica al runtime | - | - |

## 5. Metrics

| Metric | Target | Actual |
|---|---|---|
| Latencia inventario p95 | < 300 ms | 180 ms |
| Latencia proyeccion p95 | < 1.5 s | 1.1 s |
| Gate pass rate | >= 90% | 100% |

## 6. Next Backlog

- [ ] Cache de proyeccion.
- [ ] Mover inferencia a batch nocturno.

## Gate CP5 (Closure)

- [x] Memoria, decisiones, aprendizajes y backlog registrados.
