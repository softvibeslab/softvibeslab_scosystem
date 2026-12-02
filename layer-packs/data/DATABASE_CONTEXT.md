# Data Database Context

## Lectura Rapida

La capa data toca fuentes, modelos curados, tablas de hechos y dimensiones, vistas y
agregados. Este paquete no incluye esquema real. Usa la politica y la plantilla:

```text
../../database-context/database-context-policy.md
../../database-context/data-model-template.md
../../database-context/database-feature-checklist.md
```

## Enfoque Para Data

- Separar fuente cruda, modelo curado y dataset publicado (contrato).
- Versionar el esquema; los consumidores dependen del contrato, no de la fuente.
- Definir reglas de calidad: unicidad, no nulos, rangos, frescura.
- Tratar PII con minimizacion, enmascaramiento o anonimizacion segun politica.
- Documentar linaje: de donde viene cada columna del dataset.

## Datos Que Toca Esta Capa (Generico)

| Dominio | Entidades genericas |
|---|---|
| Hechos | `FACT_ORDER`, `FACT_ACTIVITY` |
| Dimensiones | `DIM_CUSTOMER`, `DIM_PRODUCT`, `DIM_DATE` |
| Curados | `CURATED_ORDER`, `CURATED_CUSTOMER` |
| Publicados | `DATASET_SALES_DAILY` |

Reemplaza estas entidades genericas por las de tu proyecto en un anexo privado.

## Definition Of Done Data

- [ ] Contrato de dataset documentado y versionado.
- [ ] Reglas de calidad definidas y probadas.
- [ ] Linaje documentado.
- [ ] PII tratada segun politica.
- [ ] Frescura y volumen dentro de NFR.
- [ ] Datos sensibles protegidos.
