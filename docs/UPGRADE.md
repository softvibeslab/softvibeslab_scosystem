# Upgrades del paquete Softlab

Ultima version: **1.0.0** · Fecha: 2026-12-02

Este documento registra como actualizar un producto que ya tiene Softlab instalado. El
detalle de cada version vive en `CHANGELOG.md`.

## Como actualizar un producto instalado

1. Reinstala sobre el producto: `install/install-into-project.* <repo-de-producto>`.
   Conserva `work/features/`, `ai-specs/changes/` y el perfil local del equipo.
2. Regenera adaptadores dentro del producto: `.softlab/install/build-adapters.*` y
   `.softlab/install/build-hermes-profiles.*`.
3. Verifica: `.softlab/install/verify-governance.*` y `build-adapters.* --check`.
4. Si usas Hermes Agent, actualiza cada perfil instalado:
   `hermes profile install <ruta>/adapters/out/hermes/profiles/<agente> --force`.

## Historial

- **v1.0.0**: primera version whitelabel Softlab (ver `CHANGELOG.md`).
