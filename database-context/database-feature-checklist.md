# Checklist De Datos Para Features

Usar cuando una feature toque persistencia local, backend, sincronizacion, payloads, evidencia, cliente, producto, pedido, ruta, encuesta, precio, impuesto o multimedia.

## CP0 - Entrada

- [ ] Identificar dominio de datos.
- [ ] Separar lectura, escritura y sincronizacion.
- [ ] Confirmar si Android opera offline.
- [ ] Confirmar si existen datos sensibles.
- [ ] Listar dudas para backend/datos.

## CP1 - Requerimiento

- [ ] Documentar tablas locales candidatas.
- [ ] Documentar tablas server espejo candidatas.
- [ ] Documentar tablas server canonicas candidatas.
- [ ] Identificar llaves funcionales.
- [ ] Identificar estados y errores.
- [ ] Identificar reglas que viven en backend o SQL Server.

## CP2 - Diseno

- [ ] Definir contrato de datos.
- [ ] Definir estrategia local: Room, SQLite directa, adapter o migracion.
- [ ] Definir estrategia de sync: inmediata, cola, batch o manual.
- [ ] Definir idempotencia.
- [ ] Definir retries y resolucion de conflictos.
- [ ] Definir fixtures anonimos.
- [ ] Crear ADR si cambia persistencia, sync o contrato.

## CP3 - Plan

- [ ] Tarea Android para persistencia local.
- [ ] Tarea backend para contrato/API/procedure.
- [ ] Tarea datos para schema/mapeo.
- [ ] Tarea QA para fixtures y regresion.
- [ ] Tarea seguridad para PII/evidencia.
- [ ] Tarea DevOps si requiere migration, seed o ambiente.

## CP4 - Validacion

- [ ] Prueba online.
- [ ] Prueba offline.
- [ ] Prueba offline -> online.
- [ ] Prueba de reintento.
- [ ] Prueba de duplicado/idempotencia.
- [ ] Prueba de datos incompletos.
- [ ] Prueba de performance local.
- [ ] Prueba de sanitizacion de evidencia.

## CP5 - Cierre

- [ ] Decision de datos documentada.
- [ ] Mapeo mobile-server actualizado.
- [ ] ADR enlazado si aplica.
- [ ] Evidencia QA anexada.
- [ ] Aprendizaje guardado en memoria del proyecto.
