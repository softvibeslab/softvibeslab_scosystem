# Infra Layer Quickstart

## Patron

```text
entrada -> ia guia -> requerimiento -> diseno y plan -> validacion -> entrega
```

Todas las capas siguen este mismo patron. Cambian el runtime, los contratos y la evidencia.

## Objetivo

Preparar infraestructura como codigo, entornos, SLO, secretos y evidencia de aprovisionamiento.

## Leer Primero

1. `LAYER_PROFILE.yml`
2. `CHECKLISTS.md`
3. `DATABASE_CONTEXT.md`
4. `../../core/feature-lifecycle.md`
5. `../../templates/spec-template.md`

## Agentes

- devops-release
- security
- solution-architect
- qa-test-strategist

## Artefactos Esperados

- modulo IaC
- matriz de entornos
- definicion de SLO
- plan de rollback
- gestion de secretos externalizada
- evidencia de aprovisionamiento

## Gates

- IaC revisado
- secretos externalizados (sin hardcode)
- aprovisionamiento reproducible
- rollback probado
- TRUST 5 completo
