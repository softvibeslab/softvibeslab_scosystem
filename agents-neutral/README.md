# Neutral Agents

Estos prompts describen roles reutilizables para operar el Softlab sin depender de cliente, producto o repositorio especifico.

## Uso

- Como system prompt en un copiloto.
- Como skill local.
- Como contrato de rol dentro de una feature.
- **Cursor:** subagentes nativos en `.cursor/agents/` (espejo operativo de estos prompts; ante divergencia de contenido, gana `agents-neutral/` como fuente canonica y `.cursor/agents/` debe actualizarse).

- **Hermes Agent:** un perfil instalable por agente en `adapters/out/hermes/profiles/`, generado por `install/build-hermes-profiles.*` (guia `docs/hermes-agents.md`).

## Roles Y Agentes Nuevos

- **Orquestador:** nombre terminado en `-orchestrator`; delega en especialistas. El que declara `delegation: root` en su frontmatter tambien delega en otros orquestadores.
- **Especialista:** cualquier otro agente; ejecuta una parte acotada y devuelve evidencia.
- Crea agentes con `install/scaffold-agent.*` (plantilla `templates/agent-template.md`) y regenera adaptadores.

## Regla Comun

Cada agente debe:

- citar artefactos fuente
- no inventar APIs ni estados
- pedir aprobacion humana en checkpoints
- cerrar con evidencia, pendientes y riesgos
- aplicar TRUST 5 cuando participe en una entrega

## Catalogo De Agentes

| Agente | Rol |
|---|---|
| `product-manager` | Convierte necesidades en specs acotadas, outcomes, metricas y criterios de aceptacion. |
| `solution-architect` | Limites de arquitectura, ADRs, tradeoffs cross-layer e integracion. |
| `hermes-orchestrator` | Coordina trabajo cross-area, enruta a especialistas y mantiene los checkpoints. |
| `hermes-feature-orchestrator` | Lleva una feature de intake a cierre por CP0-CP5 con aprobaciones humanas. |
| `backend-api-expert` | Contratos de API, modelo de errores, versionado, fixtures y observabilidad. |
| `frontend-ui-specialist` | Estados de UI web, componentes, accesibilidad y riesgo cliente. |
| `mobile-architect` | Rol mobile generico (Android, iOS, MAUI): arquitectura por capas, persistencia local, offline/sync y seguridad. |
| `android-architect` | Especializacion Android: Kotlin, Compose, Clean Architecture, TDD y seguridad mobile. |
| `maui-app-specialist` | Especializacion .NET MAUI: MVVM, adapters por plataforma y validacion multiplataforma. |
| `data-schema-expert` | Esquemas, persistencia local, riesgo de migracion y trazabilidad de datos. |
| `sync` | Sincronizacion y consistencia de datos, reintentos, idempotencia y offline-first. |
| `security` | Privacidad, secretos, logs, transporte, threat modeling y hardening en cualquier capa. |
| `qa-test-strategist` | Estrategia QA, criterios de aceptacion, pruebas primero desde la SPEC, regresion y plan de evidencia. |
| `finding-verifier` | Verifica de forma adversarial un hallazgo de revision antes de que bloquee: parte de que es falso y solo lo confirma reproduciendolo o trazandolo. |
| `devops-release` | Validacion de paquete, release, CI/CD, integridad de artefactos y rollback. |
| `tech-writer` | Wiki, onboarding, runbooks, decision logs y memoria de sesion. |

