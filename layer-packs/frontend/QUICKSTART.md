# Frontend Layer Quickstart

## Patron

```text
entrada -> ia guia -> requerimiento -> diseno y plan -> validacion -> entrega
```

Todas las capas siguen este mismo patron. Cambian el runtime, los contratos y la evidencia.

## Objetivo

Crear experiencias web verificables, accesibles y conectadas a contratos API aprobados.

## Generico En El Paquete, Especializado En Tu Equipo

Este layer pack es **agnostico de framework** (`runtime: web-ui`). No prescribe React, Blazor, Vue ni Angular.

Tu stack concreto se declara en:

```text
team-bootstrap/project-profile.local.yml  ->  runtime.frontend
```

Los agentes leen ese perfil antes de proponer componentes o estructura de proyecto. En CP3 detallas librerias y patrones (p. ej. Blazor, React + TypeScript); en CP2 el contrato API consumido es independiente del framework.

Ejemplos:

- Web + API: `../../examples/feature-notification-preferences/`
- Web + API + MAUI (tres capas): `../../examples/feature-shift-handover/`

Guias por stack (CP3):

- Blazor: `../../examples/stack-guides/blazor-frontend.md`
- Next.js: `../../examples/stack-guides/nextjs-frontend.md`
- Catalogo: `../../examples/stack-guides/README.md`

## Leer Primero

1. `LAYER_PROFILE.yml`
2. `CHECKLISTS.md`
3. `DATABASE_CONTEXT.md`
4. `../../core/feature-lifecycle.md`
5. `../../templates/spec-template.md`
6. `../../team-bootstrap/project-profile.yml` (copia a `.local.yml` o usa `.local.example.yml`)

## Agentes

- frontend-ui-specialist
- qa-test-strategist
- security
- tech-writer

## Artefactos Esperados

- matriz de estados UI
- mapa de componentes
- contrato API consumido
- reglas de error, empty y loading
- evidencia de accesibilidad
- pruebas de componentes o e2e

## Gates

- estados UI completos
- accesibilidad basica
- no secretos en cliente
- contrato API validado
- evidencia de navegacion clave
- TRUST 5 completo
