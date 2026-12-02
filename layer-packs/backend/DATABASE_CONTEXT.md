# Backend Database Context

## Lectura Rapida

El backend suele contener entidades canonicas, entidades espejo para dispositivos, vistas,
procedimientos, llaves e indices. Este paquete no incluye esquema real. Usa la politica y la
plantilla:

```text
../../database-context/database-context-policy.md
../../database-context/data-model-template.md
../../database-context/database-feature-checklist.md
```

## Enfoque Para Backend

- Confirmar si la feature depende de entidad canonica, entidad espejo o procedimiento.
- No exponer SQL crudo ni datos reales en entregables.
- Definir contrato de API/payload separado del modelo interno.
- Revisar idempotencia cuando el cliente envie datos despues de operar offline.
- Documentar ADR si cambia contrato, sync, schema o procedimiento.

## Datos Que Toca Esta Capa (Generico)

| Dominio | Entidades genericas |
|---|---|
| Clientes | `CUSTOMER` |
| Operador | `OPERATOR` |
| Actividades | `OPERATOR_ACTIVITY` |
| Rutas | `CUSTOMER_ROUTE` |
| Pedidos | `ORDER`, `ORDER_DETAIL` |
| Productos | `PRODUCT`, `PRODUCT_UNIT` |
| Evidencias | `EVIDENCE` |

Reemplaza estas entidades genericas por las de tu proyecto en un anexo privado.

## Definition Of Done Backend

- [ ] Contrato de payload documentado.
- [ ] Entidad canonica y espejo identificadas.
- [ ] Procedimiento o servicio responsable confirmado.
- [ ] Idempotencia definida.
- [ ] Errores y estados definidos.
- [ ] Datos sensibles protegidos.
