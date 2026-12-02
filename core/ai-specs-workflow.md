# ai-specs Workflow Neutral

## Objetivo

Convertir un ticket o conversacion en una especificacion verificable y lista para implementacion.

## Pipeline

```text
enrich
-> propose
-> specify
-> design
-> task
-> implement
-> test
-> verify
-> review
-> close
```

## Artefactos

```text
ai-specs/changes/<change-name>/
|-- proposal.md
|-- specs/spec.md
|-- design.md
|-- tasks.md
`-- verification-summary.md
```

## Reglas

- Enrich no autoriza implementacion.
- SPEC debe quedar aprobada antes de CP3.
- Toda escritura externa requiere preview y aprobacion explicita.
- Review o waiver se documenta antes de cierre.

## Implementacion

La carpeta `../ai-specs/` materializa este pipeline:

- `../ai-specs/changes/_template/` — plantillas listas (`proposal`, `specs/spec`, `design`, `tasks`, `verification-summary`).
- `../ai-specs/mapping-cp0-cp5.md` — mapa etapa ai-specs <-> checkpoint CP0-CP5.

En un producto instalado, `scaffold-ai-spec.*` lee `_template/` desde
`.softlab/` y crea `ai-specs/changes/<change-name>/` en la raíz del producto.
Ese trabajo se versiona con el producto y nunca en el paquete neutral.
