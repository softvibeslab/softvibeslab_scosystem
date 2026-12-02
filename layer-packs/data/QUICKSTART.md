# Data Layer Quickstart

## Patron

```text
entrada -> ia guia -> requerimiento -> diseno y plan -> validacion -> entrega
```

Todas las capas siguen este mismo patron. Cambian el runtime, los contratos y la evidencia.

## Objetivo

Preparar datasets, pipelines, calidad de datos, linaje y evidencia para una feature de datos.

## Leer Primero

1. `LAYER_PROFILE.yml`
2. `CHECKLISTS.md`
3. `DATABASE_CONTEXT.md`
4. `../../core/feature-lifecycle.md`
5. `../../templates/spec-template.md`

## Agentes

- data-schema-expert
- backend-api-expert
- qa-test-strategist
- security

## Artefactos Esperados

- contrato de dataset
- reglas de calidad de datos
- documento de linaje
- NFR de frescura y volumen
- estrategia de versionado de esquema
- evidencia de pruebas de datos

## Gates

- esquema versionado
- pruebas de calidad de datos
- manejo de PII revisado
- pipeline reproducible
- TRUST 5 completo
