# ai-specs

Implementacion concreta del pipeline definido en `../core/ai-specs-workflow.md`. Convierte un ticket o conversacion en una especificacion verificable, lista para implementacion, sin separarse del ciclo CP0-CP5.

## Estructura

```text
ai-specs/
|-- README.md
|-- mapping-cp0-cp5.md          # como ai-specs se mapea a CP0-CP5
`-- changes/
    |-- _template/              # copia esta carpeta para una nueva iniciativa
    |   |-- proposal.md
    |   |-- specs/spec.md
    |   |-- design.md
    |   |-- tasks.md
    |   `-- verification-summary.md
    `-- <change-name>/          # tu iniciativa
```

## Como usar

1. En un producto instalado, ejecuta `.softlab/install/scaffold-ai-spec.*`; la
   herramienta copia esta plantilla a `ai-specs/changes/<change-name>/` en la raíz del
   producto.
2. Llena `proposal.md` (enrich + propose), luego `specs/spec.md`, `design.md`, `tasks.md`.
3. Implementa; cierra con `verification-summary.md`.
4. Cada etapa se corresponde con un checkpoint del ciclo: ver `mapping-cp0-cp5.md`.

> En el paquete neutral solo se versiona `_template/`. En el repositorio consumidor,
> cada cambio real sí se versiona bajo `ai-specs/changes/`; nunca se crea dentro de
> `.softlab/ai-specs/changes/`.

## Reglas (de ai-specs-workflow)

- Enrich no autoriza implementacion.
- SPEC debe quedar aprobada antes de CP3.
- Toda escritura externa requiere preview y aprobacion explicita.
- Review o waiver se documenta antes de cierre.
