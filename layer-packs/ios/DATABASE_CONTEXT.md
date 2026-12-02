# iOS Database Context

## Lectura Rapida

La capa iOS suele mantener un almacen local (Core Data, SQLite o similar) que es espejo parcial
del backend. Este paquete no incluye esquema real. Usa la politica y la plantilla:

```text
../../database-context/database-context-policy.md
../../database-context/data-model-template.md
../../database-context/database-feature-checklist.md
```

## Enfoque Para iOS

- Definir el modelo local como espejo del contrato de API, no como copia del schema servidor.
- Separar modelo de dominio, modelo de persistencia y DTO de red.
- Revisar sync/offline cuando el usuario opere sin conexion.
- Guardar datos sensibles en Keychain; nunca en UserDefaults ni en texto plano.
- Documentar ADR si cambia el modelo local o el contrato.

## Datos Que Toca Esta Capa (Generico)

| Dominio | Entidades genericas |
|---|---|
| Usuario | `USER_PROFILE` |
| Catalogo | `PRODUCT`, `PRODUCT_UNIT` |
| Operacion | `ORDER`, `ORDER_DETAIL` |
| Sync | `SYNC_QUEUE`, `SYNC_STATE` |

Reemplaza estas entidades genericas por las de tu proyecto en un anexo privado.

## Definition Of Done iOS

- [ ] Modelo local documentado y alineado al contrato.
- [ ] Mapeo dominio/persistencia/red definido.
- [ ] Estrategia offline/sync definida.
- [ ] Datos sensibles en Keychain.
- [ ] Errores y estados de UI definidos.
- [ ] Pruebas unitarias y de UI o waiver.
