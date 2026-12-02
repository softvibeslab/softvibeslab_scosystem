# iOS Checklists

Mismo patron CP0-CP5 que `../../core/feature-lifecycle.md`, especializado para iOS.

## CP0 Intake

- [ ] Contexto y pantallas/flujos afectados ubicados.
- [ ] Se define si toca persistencia local, red o sync.
- [ ] Capacidades/entitlements y permisos detectados.

## CP1 SRS

- [ ] Problema y usuarios de la app escritos.
- [ ] Necesidades funcionales y no funcionales (rendimiento, accesibilidad) listadas.
- [ ] Riesgos de datos y privacidad visibles.

## CP2 SPEC

- [ ] Contrato de API y modelo local definidos.
- [ ] Estados de UI (vacio/cargando/error/listo) definidos.
- [ ] Errores y estados documentados.
- [ ] NFRs escritos.

## CP3 Plan

- [ ] Arquitectura por capas y modulos definidos.
- [ ] Tests unitarios y de UI previstos.
- [ ] Estrategia offline/sync descrita.
- [ ] Rollback / feature flag descrito.

## CP4 Validation

- [ ] Tests unitarios y de UI pasan o bloqueo documentado.
- [ ] Almacenamiento seguro revisado (Keychain, sin secretos).
- [ ] Privacidad y permisos revisados.
- [ ] TRUST 5 completo.

## CP5 Closure

- [ ] Decision tecnica documentada (ADR si cambia arquitectura, contrato o sync).
- [ ] Aprendizaje guardado en memoria del proyecto.
- [ ] Evidencia anexada y trazable.
