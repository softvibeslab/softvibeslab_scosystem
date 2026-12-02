# __LAYER__ Database Context

## Lectura Rapida

`<como esta capa se relaciona con datos>`. Este paquete no incluye esquema real. Usa la politica y la plantilla:

```text
../../database-context/database-context-policy.md
../../database-context/data-model-template.md
../../database-context/database-feature-checklist.md
```

## Enfoque Para __LAYER__

- `<regla 1 de datos para esta capa>`
- No exponer SQL crudo, datos reales ni credenciales en entregables.
- Documentar ADR si cambia el contrato o el modelo.

## Datos Que Toca Esta Capa (Generico)

| Dominio | Entidades genericas |
|---|---|
| `<dominio>` | `<ENTIDAD>` |

Reemplaza estas entidades genericas por las de tu proyecto en un anexo privado.

## Definition Of Done __LAYER__

- [ ] `<contrato/artefacto>` documentado.
- [ ] Datos sensibles protegidos.
- [ ] Errores y estados definidos.
