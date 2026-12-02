# Android Database Context

## Lectura Rapida

Android opera con un almacen local (por ejemplo SQLite/Room) y entidades preparadas para uso
offline. Este paquete no incluye esquema real. Usa la politica y la plantilla:

```text
../../database-context/database-context-policy.md
../../database-context/data-model-template.md
../../database-context/database-feature-checklist.md
```

## Enfoque Para Android

- Tratar las entidades locales como contrato local/offline.
- No asumir llaves foraneas reales en el almacen local.
- Validar relaciones inferidas con el equipo de backend/datos.
- Evitar duplicar reglas que viven en el backend.
- Proteger evidencia, multimedia y datos sensibles.
- Crear ADR si se cambia persistencia, sync o contrato.

## Datos Que Toca Esta Capa (Generico)

| Dominio | Entidades genericas |
|---|---|
| Cliente/ruta | `LOCAL_CUSTOMER`, `LOCAL_CUSTOMER_ROUTE` |
| Operador/actividad | `LOCAL_OPERATOR`, `LOCAL_OPERATOR_ACTIVITY` |
| Pedido | `LOCAL_ORDER`, `LOCAL_ORDER_DETAIL` |
| Catalogo | `LOCAL_PRODUCT`, `LOCAL_PRODUCT_UNIT` |
| Historico | `LOCAL_CUSTOMER_LAST_ORDER` |
| Evidencias | `LOCAL_EVIDENCE` |

Reemplaza estas entidades genericas por las de tu proyecto en un anexo privado.

## Definition Of Done Android

- [ ] Contrato local documentado.
- [ ] Caso offline cubierto.
- [ ] Caso reconexion cubierto.
- [ ] Fixtures anonimos creados.
- [ ] Relaciones inferidas validadas.
- [ ] Seguridad revisada si hay evidencia o PII.
