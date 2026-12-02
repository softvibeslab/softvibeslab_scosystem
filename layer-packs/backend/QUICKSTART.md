# Backend Layer Quickstart

## Patron

```text
entrada -> ia guia -> requerimiento -> diseno y plan -> validacion -> entrega
```

Todas las capas siguen este mismo patron. Cambian el runtime, los contratos y la evidencia.

## Objetivo

Preparar APIs, contratos, datos, integraciones y evidencia de backend para una feature.

## Generico En El Paquete, Especializado En Tu Equipo

Este layer pack es **agnostico de framework**: `runtime: api-services` en `LAYER_PROFILE.yml`.
No prescribe .NET, Node, Java ni otro stack.

Tu implementacion concreta (p. ej. **.NET Core + C#**) se declara en:

```text
team-bootstrap/project-profile.local.yml  ->  runtime.backend / runtime.backend_language
```

Los agentes deben leer ese perfil antes de proponer codigo o estructura de proyecto. En CP3
(`implementation-plan`) detallas proyectos, capas y librerias (.NET: minimal APIs, EF Core, etc.);
en CP2 el contrato API sigue siendo independiente del lenguaje.

Ejemplo web + API: `../../examples/feature-notification-preferences/`.
Ejemplo API + MAUI: `../../examples/feature-work-order-sync/`.
Ejemplo **API + web + MAUI** (tres capas): `../../examples/feature-shift-handover/`.
Si `runtime.backend` es `dotnet-core`: `../../examples/stack-guides/dotnet-core-backend.md`. Otros stacks: `../../examples/stack-guides/`.

## Leer Primero

1. `LAYER_PROFILE.yml`
2. `CHECKLISTS.md`
3. `DATABASE_CONTEXT.md`
4. `../../core/feature-lifecycle.md`
5. `../../templates/spec-template.md`
6. `../../team-bootstrap/project-profile.yml` (copia a `.local.yml` y define `runtime`)

## Agentes

- backend-api-expert
- data-schema-expert
- sync
- qa-test-strategist
- security

## Artefactos Esperados

- contrato API
- modelo de errores
- fixtures
- NFR de latencia y disponibilidad
- estrategia de versionado
- evidencia de pruebas

## Gates

- contrato versionado
- validacion de input
- logs sin datos privados
- idempotencia cuando aplique
- pruebas de integracion o waiver
- TRUST 5 completo
