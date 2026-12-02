# Infra Checklists

Mismo patron CP0-CP5 que `../../core/feature-lifecycle.md`, especializado para Infra.

## CP0 Intake

- [ ] Entornos y plataforma afectados identificados.
- [ ] Se define si toca red, computo, almacenamiento o pipeline de despliegue.
- [ ] Restricciones de costo y cumplimiento detectadas.

## CP1 SRS

- [ ] Problema y SLO objetivo escritos.
- [ ] Necesidades de capacidad, disponibilidad y recuperacion listadas.
- [ ] Riesgos de seguridad y costo visibles.

## CP2 SPEC

- [ ] Modulo IaC definido (entradas, salidas, estado).
- [ ] Matriz de entornos (dev/stage/prod) definida.
- [ ] SLO y observabilidad definidos.
- [ ] Gestion de secretos definida (sin hardcode).

## CP3 Plan

- [ ] Orden de aprovisionamiento definido.
- [ ] Pruebas de IaC (plan/dry-run) previstas.
- [ ] Observabilidad y alertas definidas.
- [ ] Rollback / destroy seguro descrito.

## CP4 Validation

- [ ] Plan/dry-run revisado y aplicado en stage.
- [ ] Secretos externalizados verificados.
- [ ] Seguridad y costo revisados.
- [ ] TRUST 5 completo.

## CP5 Closure

- [ ] Decision documentada (ADR si cambia topologia o plataforma).
- [ ] Aprendizaje guardado en memoria del proyecto.
- [ ] Evidencia de aprovisionamiento anexada y trazable.
