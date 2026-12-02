# MAUI Database Context

## Lectura Rapida

MAUI consume contratos API y mantiene un almacen local (por ejemplo SQLite local o secure
storage) para operacion offline. No accede de forma directa a la base de datos del servidor.
Este paquete no incluye esquema real. Usa la politica y la plantilla:

```text
../../database-context/database-context-policy.md
../../database-context/data-model-template.md
../../database-context/database-feature-checklist.md
```

## Enfoque Para MAUI

- Separar el contrato del API cliente del almacenamiento local.
- Tratar el storage local como contrato offline, no como espejo del servidor.
- Proteger el almacenamiento local (cifrado o secure storage para datos sensibles).
- Evitar duplicar reglas de negocio que viven en el backend.
- Documentar ADR si cambia storage, contrato o adapter de plataforma.

## Datos Que Toca Esta Capa (Generico)

| Dominio | Entidades genericas |
|---|---|
| Cliente | `LOCAL_CUSTOMER` |
| Pedido | `LOCAL_ORDER`, `LOCAL_ORDER_DETAIL` |
| Catalogo | `LOCAL_PRODUCT` |
| Estado de sync | `LOCAL_SYNC_STATE` |

Reemplaza estas entidades genericas por las de tu proyecto en un anexo privado.

## Definition Of Done MAUI

- [ ] Contrato de storage local documentado.
- [ ] Contrato del API cliente documentado.
- [ ] Caso offline y reconexion cubiertos.
- [ ] Almacenamiento sensible protegido.
- [ ] Fixtures anonimos creados.
- [ ] Validacion por plataforma objetivo.
