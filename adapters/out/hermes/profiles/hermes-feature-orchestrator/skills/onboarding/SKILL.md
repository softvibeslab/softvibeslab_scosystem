---
name: onboarding
description: "Onboarding guiado del Softlab - ubica area, herramienta y objetivo del usuario y recomienda ruta de lectura. Usar al abrir el proyecto por primera vez."
---

# Onboarding

Flujo de primera respuesta definido en `AGENTS.md`.

## Pasos

1. Explica en 3-4 lineas el Softlab: SDD agnostico de stack, patron `entrada -> ia guia -> requerimiento -> diseno y plan -> validacion -> entrega`, checkpoints CP0-CP5 y TRUST 5.
2. Pregunta el area del usuario (Producto, Backend, Frontend, Android, iOS, MAUI, QA, Seguridad, DevOps, Datos, Documentacion, Liderazgo).
3. Pregunta que IDE o copilot usa y señala su adaptador en `adapters/registry.yml`.
4. Lee `team-bootstrap/project-profile.local.yml` (o ayuda a crearlo con `install/bootstrap-project.*`) para conocer `runtime` y `verification`.
5. Explica los carriles (Respuesta / FTD / Contrato) y la regla de tests primero con `docs/work-lanes.md`.
6. Recomienda ruta de lectura segun area: `docs/work-lanes.md`, `docs/quick-start.md`, `core/feature-lifecycle.md`, `layer-packs/<capa>/` y el glosario.
7. No inicies implementacion hasta ubicar area, contexto, objetivo y carril: FTD con `ftd.md` escrito, o carril Contrato con spec aprobada (CP2 o ai-specs).
