# Backend Checklists

Mismo patron CP0-CP5 que `../../core/feature-lifecycle.md`, especializado para Backend.

## CP0 Intake

- [ ] Contexto y fuentes de la feature ubicados.
- [ ] Servicios o integraciones afectadas identificadas.
- [ ] Se define si toca schema, procedimiento o contrato existente.

## CP1 SRS

- [ ] Problema y consumidores del API escritos.
- [ ] Necesidades funcionales y no funcionales listadas.
- [ ] Riesgos de integracion y datos visibles.

## CP2 SPEC

- [ ] Contrato API definido.
- [ ] Errores y estados documentados.
- [ ] Datos de prueba definidos.
- [ ] NFRs escritos.
- [ ] Riesgos de integracion visibles.

## CP3 Plan

- [ ] Branch y entorno definidos.
- [ ] Tests previstos.
- [ ] Observabilidad definida.
- [ ] Rollback descrito.

## CP4 Validation

- [ ] Tests pasan o bloqueo documentado.
- [ ] Logs revisados.
- [ ] Seguridad revisada.
- [ ] TRUST 5 completo.

## CP5 Closure

- [ ] Decision tecnica documentada (ADR si cambia contrato, schema o sync).
- [ ] Aprendizaje guardado en memoria del proyecto.
- [ ] Evidencia anexada y trazable.
