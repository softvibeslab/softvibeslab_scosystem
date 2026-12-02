# Plantilla De Contexto De Datos (Generica)

Esta plantilla reemplaza cualquier mapa de datos real. No debe contener nombres de
tablas, columnas, conteos ni esquemas de un sistema concreto. Cada equipo la completa
con su propio modelo **anonimizado** y la mantiene fuera de cualquier paquete compartible.

## Como Usarla

1. Copia este archivo a tu espacio de trabajo privado del proyecto.
2. Reemplaza los placeholders `<...>` con nombres genericos o anonimizados.
3. No pegues esquema crudo, dumps, conteos reales ni valores de produccion.
4. Si necesitas el modelo real, mantenlo en un anexo privado, nunca en el core neutral.

## Inventario Estructural (Resumen Anonimo)

| Elemento | Valor |
|---|---|
| Almacen local | `<motor-local>` |
| Almacen backend | `<motor-backend>` |
| Entidades de dominio | `<numero-aproximado>` |
| Estrategia de sincronizacion | `<inmediata / cola / batch / manual>` |

## Entidades De Dominio (Generico)

| Dominio | Entidad generica | Uso esperado |
|---|---|---|
| `<dominio-1>` | `ENTITY_A` | `<descripcion sin datos reales>` |
| `<dominio-2>` | `ENTITY_B` | `<descripcion sin datos reales>` |

## Mapeo Local <-> Backend (Generico)

| Pregunta funcional | Entidad local | Entidad backend |
|---|---|---|
| `<que dato necesitas>` | `LOCAL_ENTITY_A` | `BACKEND_ENTITY_A` |

Trata todo mapeo como hipotesis hasta validarlo con el equipo de datos.

## Riesgos A Vigilar (Generico)

| Riesgo | Control recomendado |
|---|---|
| Relaciones inferidas por nombre | Validar con datos reales antes de implementar. |
| Falta de llaves declaradas | Confirmar integridad con el equipo de datos. |
| Datos sensibles / evidencia | Usar fixtures sinteticos y sanitizar capturas. |

## Reglas

- Si cambia una entidad de datos, requiere ADR tecnico.
- Si cambia sync/offline, requiere revision de `sync`.
- Si cambia contrato backend, requiere revision de `backend-api-expert`.
- Si cambia schema o mapeo, requiere revision de `data-schema-expert`.
- Si aparecen datos sensibles, requiere revision de `security` antes de compartir evidencia.
