# Frontend Database Context

## Lectura Rapida

Frontend no accede a la base de datos de forma directa: trabaja con el payload de contratos API
aprobados. Este paquete no incluye esquema real. Usa la politica y la plantilla:

```text
../../database-context/database-context-policy.md
../../database-context/data-model-template.md
../../database-context/database-feature-checklist.md
```

## Enfoque Para Frontend

- Modelar el estado de UI a partir del payload, no del esquema interno.
- No incrustar secretos, tokens ni llaves en el cliente.
- No exponer en el cliente mas datos de los que la vista necesita.
- Tratar el contrato API como fuente de verdad y validarlo con backend.
- Usar fixtures anonimos para estados vacio/cargando/error/listo.

## Datos Que Toca Esta Capa (Generico)

| Concepto de vista | Payload generico |
|---|---|
| Lista/ficha de cliente | `CustomerView { id, name, status }` |
| Pedido | `OrderView { id, total, state, items[] }` |
| Catalogo | `ProductView { id, name, price, unit }` |

Reemplaza estos payloads genericos por los contratos reales de tu proyecto en un anexo privado.

## Definition Of Done Frontend

- [ ] Estados UI mapeados desde payload.
- [ ] Estados vacio/cargando/error/listo cubiertos.
- [ ] Sin secretos ni PII innecesaria en el cliente.
- [ ] Contrato API validado con backend.
- [ ] Fixtures anonimos creados.
- [ ] Accesibilidad basica revisada.
