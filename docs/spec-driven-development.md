# Desarrollo guiado por especificación (SDD)

> Revisión: 2026-12-02 · Softlab 1.0.0

El Softlab implementa **SDD agnóstico de stack**: el proceso y los artefactos son iguales si desarrollas en Next.js, Android, MAUI, .NET, Python, Go o cualquier otra tecnología.

## Qué es SDD aquí

```text
Problema -> SRS -> SPEC (contrato) -> Plan por capa -> Código -> Validación -> Cierre
```

La IA **prepara y ejecuta bajo spec**; el humano **aprueba en checkpoints**. No se implementa sin contrato (CP2) ni sin plan con Repo Paths (CP3).

## Agnóstico vs especializado

| Agnóstico (el marco) | Especializado (tu equipo) |
|---|---|
| CP0-CP5, plantillas, TRUST 5, gates por capa | `runtime.<capa>` en `project-profile.local.yml` |
| Layer packs (`api-services`, `web-ui`, …) | Guías en `examples/stack-guides/` (opcionales) |
| `verification:` build/test/lint (tus comandos) | Código en tu lenguaje y estructura de repo |
| Agentes y reglas neutrales | Adaptadores del IDE/copilot que el equipo elija |

**Regla:** el contrato (OpenAPI, eventos, contrato de UI) es la frontera. El stack solo cambia el *cómo* en CP3 y en código.

## Convención de rutas

- En el paquete fuente, gobierno, plantillas y scripts viven directamente en `core/`,
  `templates/`, `docs/` e `install/`.
- En un producto instalado, esas rutas viven bajo `.softlab/`.
- Los expedientes reales siempre viven en `work/features/` o `ai-specs/changes/` de la
  raíz del producto, nunca dentro de `.softlab/` ni en el repositorio central.
- Contrato completo: `docs/project-isolation.md`.

## Flujos según tamaño del cambio

### Feature nueva o ajuste mayor (> ~2 días)

1. `install/scaffold-feature.*` (o `.softlab/install/scaffold-feature.*`) -> `work/features/<fecha>-<slug>/`
2. CP0 intake -> CP1 SRS -> **CP2 SPEC** (requisitos `REQ-`, criterios de aceptación)
3. CP3 plan: tareas, contratos, **Repo Paths**, evidencia esperada
4. Implementación con IA leyendo spec + `runtime` + reglas de capa
5. CP4 validación: pruebas, `verify-openapi` si aplica, `run-quality-gates.*` con tus comandos
6. CP5 cierre + memoria

### Cambio pequeño o spike con IA

1. `install/scaffold-ai-spec.*` (o `.softlab/install/scaffold-ai-spec.*`) ->
   `ai-specs/changes/<nombre>/` en la raíz del producto
2. proposal -> spec -> design -> tasks -> verification-summary
3. Si escala: promover a CP0-CP5 (ver `docs/cp0-cp5-vs-ai-specs.md`)

### Ajuste de código acotado (bugfix, refactor local)

- Si ya existe spec de la feature: actualizar spec o ADR, luego código; no saltar TRUST 5.
- Si no hay spec y el cambio es trivial (< 2 días, una capa): modo ai-specs o mini-ADR según política del equipo.
- Si solo ajusta PATH, herramientas, IDE o rutas locales: trátalo como mantenimiento
  operativo, sin presentarlo como capacidad nueva del producto.

## Rol de la IA (patron comun)

1. Lee `AGENTS.md`, perfil local y capa activa.
2. No inventa APIs ni estados: cita CP2 y contratos.
3. En CP3 enlaza rutas reales (Repo Paths).
4. Al codificar: usa las reglas y el agente de la capa disponibles en tu IDE/copilot;
   Cursor es un adaptador opcional, no un requisito.
5. Cierra con evidencia para gates y checklist TRUST 5.

## Checklist mínimo antes de codificar

- [ ] CP2 spec aprobada (o spec ai-specs equivalente)
- [ ] `runtime.<capa>` declarado para cada capa tocada
- [ ] Repo Paths en CP3 (o design en ai-specs)
- [ ] Criterios de aceptación verificables
- [ ] `verification.test_cmd` definido si el gate exige pruebas automáticas

## Referencias

- Ciclo: `core/feature-lifecycle.md`
- Principios: `core/principles.md` (Spec Before Code)
- CP0-CP5 vs ai-specs: `docs/cp0-cp5-vs-ai-specs.md`
- Perfil fuente: `team-bootstrap/project-profile.local.yml`
- Perfil instalado: `.softlab/team-bootstrap/project-profile.local.yml`
- Gates multiplataforma: `docs/verification-gates.md`
