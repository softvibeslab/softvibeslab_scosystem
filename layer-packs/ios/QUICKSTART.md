# iOS Layer Quickstart

## Patron

```text
entrada -> ia guia -> requerimiento -> diseno y plan -> validacion -> entrega
```

Todas las capas siguen este mismo patron. Cambian el runtime, los contratos y la evidencia.

## Objetivo

Preparar una feature iOS nativa con Swift/SwiftUI, arquitectura por capas, persistencia local, sync y evidencia.

## Leer Primero

1. `LAYER_PROFILE.yml`
2. `CHECKLISTS.md`
3. `DATABASE_CONTEXT.md`
4. `../../core/feature-lifecycle.md`
5. `../../templates/spec-template.md`

## Agentes

- mobile-architect (rol generico nativo; especializa con android-architect si necesitas detalle Android)
- sync
- data-schema-expert
- qa-test-strategist
- security

## Artefactos Esperados

- use cases
- modelo local
- cliente de API
- estrategia offline/sync
- pruebas unitarias y de UI
- evidencia de pruebas

## Gates

- arquitectura por capas (Clean)
- pruebas unitarias y de UI o waiver
- revision offline/sync cuando aplique
- almacenamiento seguro (Keychain, sin secretos hardcoded)
- TRUST 5 completo
