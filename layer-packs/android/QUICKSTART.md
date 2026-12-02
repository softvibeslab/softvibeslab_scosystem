# Android Layer Quickstart

## Patron

```text
entrada -> ia guia -> requerimiento -> diseno y plan -> validacion -> entrega
```

Todas las capas siguen este mismo patron. Cambian el runtime, los contratos y la evidencia.

## Objetivo

Construir features Android con Kotlin, Compose, Clean Architecture, persistencia local segura y validacion mobile.

## Leer Primero

1. `LAYER_PROFILE.yml`
2. `CHECKLISTS.md`
3. `DATABASE_CONTEXT.md`
4. `../../core/feature-lifecycle.md`
5. `../../templates/spec-template.md`

## Agentes

- android-architect
- sync
- data-schema-expert
- qa-test-strategist
- security

## Artefactos Esperados

- modelo de dominio
- mapper payload a dominio
- estados UI
- estrategia offline
- pruebas unitarias y UI cuando aplique
- revision de seguridad mobile

## Gates

- pruebas antes de implementacion productiva
- capas separadas
- persistencia local validada
- navegacion conserva estado
- logs seguros
- TRUST 5 completo
