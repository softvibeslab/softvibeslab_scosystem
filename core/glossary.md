# Glossary

> Idioma: **Espanol** · [English](glossary.en.md)

Vocabulario compartido del Softlab. Si un termino aparece en specs, ADR o dashboards, su definicion canonica esta aqui.

## Ciclo De Vida

| Termino | Definicion |
|---|---|
| Softlab | Marco neutral y generico para llevar una iniciativa de entrada a entrega con IA guia, gates y evidencia. |
| Patron | `entrada -> ia guia -> requerimiento -> diseno y plan -> validacion -> entrega`. Igual en toda capa. |
| CP0 Intake | Captura de contexto, fuentes, no-goals y responsables preliminares. No autoriza implementacion. |
| CP1 SRS | Software Requirements Specification: problema, necesidades, riesgos, trazabilidad y aprobacion humana. |
| CP2 SPEC | Especificacion ejecutable: requisitos, RACI, criterios de aceptacion y plan de pruebas. |
| CP3 Implementation Plan | Tareas por capa, contratos, branch strategy, gates y evidencia esperada. |
| CP4 Validation | Pruebas, seguridad, evidencia, TRUST 5 y decision de avance. |
| CP5 Closure | Memoria, aprendizaje, decisiones versionadas y siguiente backlog. |
| Carril | Nivel de proceso que toma una peticion segun su riesgo: Respuesta, FTD o Contrato (`rules-neutral/workflow-lanes.md`). |
| FTD | Fast-Track Development: carril para un cambio acotado a una capa sin contrato nuevo; un solo documento `ftd.md`. |
| Escalamiento | Paso de FTD al carril Contrato cuando aplica un criterio objetivo (multi-capa, contrato, esquema, auth, dependencia, ADR, > 2 dias). |
| Gate | Condicion verificable que debe cumplirse para avanzar de un checkpoint al siguiente. |
| Waiver | Aceptacion explicita y aprobada de no cumplir un gate, con razon y vencimiento. |

## Calidad Y Gobierno

| Termino | Definicion |
|---|---|
| RED / GREEN | Evidencia TDD: salida observada de la prueba fallando por la razon esperada (RED) y luego pasando (GREEN). |
| Excepcion TDD | Caso declarado y justificado en que no aplica test-first (spike, ajuste visual, configuracion). |
| TRUST 5 | Tested, Readable, Unified, Secured, Trackable. Se aplica antes de toda entrega. |
| ADR | Architecture Decision Record. Decision tecnica relevante, versionada. |
| Business ADR | ADR para decisiones de negocio relevantes. |
| Decision Log | Registro liviano de decisiones que no ameritan un ADR completo. |
| RACI | Responsible, Accountable, Consulted, Informed. Cada iniciativa declara un unico Accountable. |
| DoR / DoD | Definition of Ready / Definition of Done. Ver `definition-of-ready-done.md`. |
| NFR | Non-Functional Requirement (latencia, disponibilidad, seguridad, accesibilidad). |
| SRS | Software Requirements Specification (salida de CP1). |
| Layer Pack | Especializacion del patron para una capa: profile, quickstart, checklists y database context. |
| Shared Memory | Cierre de sesion con objetivo, archivos, decisiones, pendientes y evidencia. |

## Capas (Layers)

| Capa | Runtime | Acceso directo a BD |
|---|---|---|
| android | kotlin-compose | si (almacen local) |
| backend | api-services | si (BD servidor) |
| frontend | web-ui | no (solo payload) |
| ios | swift-swiftui | si (almacen local) |
| maui | dotnet-maui | si (storage local) |
| data | pipelines-warehouse | si (datos curados) |
| infra | iac-platform | no (config y plataforma) |

## Privacidad

| Termino | Definicion |
|---|---|
| Neutral package | Paquete sin fuentes crudas, datos, SQL crudo, credenciales ni contenido de clientes. |
| Anonymized schema | Modelo de datos con entidades genericas que reemplazan a las reales en un anexo privado. |
| Privacy by default | No se comparten datos sensibles, credenciales ni logs privados sin aprobacion explicita. |
