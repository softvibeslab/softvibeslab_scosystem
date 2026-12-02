# Design

**Change:** `<change-name>`  
**Stage:** design (CP3)

> Diseno e implementacion por capa. Equivalente a CP3 (`implementation-plan-template.md`): contratos + **Repo Paths**.

## Approach

`<enfoque tecnico de la solucion>`

## Contracts

| Contract | Producer | Consumer | Version |
|---|---|---|---|
| `<contract>` | `<layer>` | `<layer>` | `<vX>` |

## Repo Paths (spec <-> codigo)

Enlaza cada capa con rutas reales del repo (misma practica que CP3 en `work/features/`).

| Layer | Repo / area | Path(s) | Runtime |
|---|---|---|---|
| `<layer>` | `<repo>` | `<ruta/al/modulo>` | `<de runtime.<capa>>` |

## Layers Touched

- [ ] backend
- [ ] frontend
- [ ] android
- [ ] ios
- [ ] maui
- [ ] data
- [ ] infra

## Risks / Rollback

- Rollback: `<como se revierte>`

## Gate

- [ ] Contratos versionados y acordados.
- [ ] Repo Paths declarados si hay cambio de codigo.
