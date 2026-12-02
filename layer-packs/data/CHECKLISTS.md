# Data Checklists

Mismo patron CP0-CP5 que `../../core/feature-lifecycle.md`, especializado para Data.

## CP0 Intake

- [ ] Fuentes de datos y consumidores identificados.
- [ ] Se define si toca esquema, dataset o pipeline existente.
- [ ] Se detecta presencia de PII o datos sensibles.

## CP1 SRS

- [ ] Problema y consumidores de los datos escritos.
- [ ] Necesidades de frescura, volumen y calidad listadas.
- [ ] Riesgos de linaje y privacidad visibles.

## CP2 SPEC

- [ ] Contrato de dataset definido (columnas, tipos, semantica).
- [ ] Reglas de calidad de datos definidas.
- [ ] Estrategia de versionado de esquema.
- [ ] NFR de frescura y volumen escritos.
- [ ] Manejo de PII definido.

## CP3 Plan

- [ ] Pipeline y entorno definidos.
- [ ] Pruebas de calidad previstas.
- [ ] Observabilidad de datos (frescura, nulos, drift) definida.
- [ ] Reproceso / backfill descrito.

## CP4 Validation

- [ ] Pruebas de calidad pasan o bloqueo documentado.
- [ ] Linaje verificado.
- [ ] PII protegida y revisada.
- [ ] TRUST 5 completo.

## CP5 Closure

- [ ] Decision documentada (ADR si cambia esquema o contrato de dataset).
- [ ] Aprendizaje guardado en memoria del proyecto.
- [ ] Evidencia anexada y trazable.
