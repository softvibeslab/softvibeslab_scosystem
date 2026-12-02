# MAUI Layer Quickstart

## Patron

```text
entrada -> ia guia -> requerimiento -> diseno y plan -> validacion -> entrega
```

Todas las capas siguen este mismo patron. Cambian el runtime, los contratos y la evidencia.

## Objetivo

Preparar features .NET MAUI con MVVM, adapters por plataforma, clientes API y persistencia local segura.

## Generico En El Paquete, Especializado En Tu Equipo

Este layer pack declara `runtime: dotnet-maui` como referencia, pero el patron aplica a cualquier app multiplataforma con contrato API.

Tu stack concreto se declara en:

```text
team-bootstrap/project-profile.local.yml  ->  runtime.maui
```

En CP3 completa **Repo Paths** (ViewModels, Views, Services) y usa la guia `../../examples/stack-guides/dotnet-maui.md`.

## Leer Primero

1. `LAYER_PROFILE.yml`
2. `CHECKLISTS.md`
3. `DATABASE_CONTEXT.md`
4. `../../core/feature-lifecycle.md`
5. `../../templates/spec-template.md`
6. `../../examples/stack-guides/dotnet-maui.md` (estructura CP3 y gates)
7. `../../examples/feature-work-order-sync/` (backend + MAUI, CP0-CP5)
8. `../../examples/feature-shift-handover/` (backend + frontend + MAUI en una iniciativa)
9. `../../team-bootstrap/project-profile.local.example.dotnet.yml` (ejemplo .NET + Blazor + MAUI)

## Agentes

- maui-app-specialist
- backend-api-expert
- qa-test-strategist
- security

## Artefactos Esperados

- view model contract
- API client contract
- storage contract
- platform adapters
- pruebas unitarias
- evidencia por plataforma objetivo

## Gates

- separacion MVVM
- contrato API validado
- almacenamiento local seguro
- estrategia offline si aplica
- validacion cross-platform
- TRUST 5 completo
