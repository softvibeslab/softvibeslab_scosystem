# Infra Database Context

## Lectura Rapida

La capa infra no accede a datos de negocio: aprovisiona y configura la plataforma donde corren
las otras capas. No maneja esquema ni datos crudos. Referencia de politica:

```text
../../database-context/database-context-policy.md
```

## Enfoque Para Infra

- No exponer cadenas de conexion, secretos ni endpoints reales en entregables.
- Externalizar credenciales via gestor de secretos o variables de entorno.
- Definir respaldo, retencion y recuperacion de los almacenes que aprovisiona, sin tocar datos.
- Documentar ADR si cambia topologia de datos (replica, particionado, region).

## Datos Que Toca Esta Capa (Generico)

| Recurso | Ejemplo generico |
|---|---|
| Almacen de datos | `DB_INSTANCE` (provisionada, no su contenido) |
| Secretos | `SECRET_STORE` (referencias, no valores) |
| Backups | `BACKUP_POLICY` |
| Red | `NETWORK_BOUNDARY` |

La capa infra trata estos recursos como configuracion, nunca como datos de negocio.

## Definition Of Done Infra

- [ ] Modulo IaC revisado y reproducible.
- [ ] Secretos externalizados (cero hardcode).
- [ ] Backups y retencion definidos.
- [ ] SLO y alertas configurados.
- [ ] Rollback / destroy probado en entorno no productivo.
- [ ] Sin endpoints ni credenciales reales en el repo.
