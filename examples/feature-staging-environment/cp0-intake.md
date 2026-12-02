# Intake (CP0)

**Status:** approved  
**Feature:** `staging-environment`  
**Product:** `generic-ops-platform`  
**Owner:** `DevOps (DO)`  
**Date:** `2026-06-01`


Excepcion Ready: ejemplo ilustrativo del ciclo CP0-CP5 anterior al gate de historia lista; el expediente de referencia esta en `examples/ftd-fix-discount-rounding/historia.md`.

> Ejemplo ficticio y neutral. Capa: infra.

## 1. Entrada

Origen: `bloqueo recurrente: QA prueba en produccion por falta de un entorno estable`

Resumen: `Necesitamos un entorno de staging reproducible, aislado y con paridad razonable a produccion.`

## 2. Contexto

- Hoy no hay staging; QA valida en prod con datos reales (riesgo).
- Despliegues manuales, sin reproducibilidad ni rollback claro.

## 3. Fuentes

| Fuente | Tipo | Acceso | Sensible |
|---|---|---|---|
| Topologia actual de prod | doc | ref interna | no |
| Politica de secretos | doc | ref interna | si (referencias) |

## 4. Preguntas Abiertas

- [x] Paridad requerida con prod? -> misma topologia, menor escala (CP1).
- [x] Datos en staging? -> sinteticos/anonimizados, nunca reales (CP1).

## 5. No-Goals

- No replica el volumen de produccion.
- No usa datos reales de clientes.
- No incluye DR/multi-region (iniciativa futura).

## 6. Capas Afectadas (preliminar)

- [x] infra
- [ ] backend
- [ ] data

## 7. Responsables Preliminares

- Accountable propuesto: `DevOps (DO)`
- A consultar: `Security, Architecture`

## 8. Tamano Estimado

`mayor a 2 dias` — CP1/CP2 obligatorios.

## Gate CP0 -> CP1

- [x] Contexto y fuentes ubicados.
- [x] No-goals escritos.
- [x] Accountable preliminar definido.
