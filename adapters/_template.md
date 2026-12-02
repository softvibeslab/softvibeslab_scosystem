# <Herramienta> Rules - Softlab

> Plantilla para crear un adaptador de IA nuevo. Copia este archivo al nombre/ubicacion que
> tu herramienta lee (p.ej. `.continuerules`, `.clinerules`, `AmazonQ.md`, `.zed/rules`), llena
> los datos y registra la entrada en `adapters/registry.yml`. Fuente de verdad: `AGENTS.md`.

Adaptador de AGENTS.md para <Herramienta>. Fuente de verdad: AGENTS.md.

Contexto: marco neutral para llevar iniciativas de entrada a entrega.
Patron: entrada -> ia guia -> requerimiento -> diseno y plan -> validacion -> entrega.
Rutas: en producto instalado, gobierno bajo `.softlab/`; expedientes en
`work/features/` o `ai-specs/changes/` de la raíz. Nunca guardes trabajo del producto
dentro del marco.

Al empezar:
- Ubica area, contexto y objetivo antes de implementar.
- Iniciativa > 2 dias requiere SPEC (templates/spec-template.md).

Reglas:
- Documentacion funcional en el idioma del proyecto (ver team-bootstrap/project-profile.yml); codigo e identificadores en ingles.
- No inventar APIs, rutas, metricas ni datos.
- Sin secretos, datos reales ni nombres de clientes (privacy by default).
- Decision tecnica relevante -> ADR. Todo cambio -> TRUST 5 (core/trust5-checklist.md).
- Si toca datos: database-context/database-context-policy.md.

Referencias:
- Ciclo CP0-CP5: core/feature-lifecycle.md
- Capas activas: team-bootstrap/project-profile.yml + layer-packs/
- Modo ai-specs: ai-specs/ (ver ai-specs/mapping-cp0-cp5.md)
- Glosario: core/glossary.md

Regla: un adaptador nunca contradice AGENTS.md. Ante divergencia, gana AGENTS.md.
