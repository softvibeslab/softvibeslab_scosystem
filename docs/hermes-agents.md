# Softlab en Hermes Agent: orquestadores y especialistas

> **Revisión:** 2026-12-02 · Softlab 1.0.0

Esta guía explica cómo llevar los agentes del Softlab a Hermes Agent
como **perfiles** y cómo se coordinan. No confundir con `docs/hermes-integration.md`, que trata
Hermes como base de conocimiento opcional de `/enrich`.

## Qué se genera

`install/build-hermes-profiles.*` lee las mismas fuentes neutrales que `install/build-adapters.*`
y escribe un perfil por agente en `adapters/out/hermes/profiles/<agente>/`:

| Archivo | Origen |
|---|---|
| `distribution.yaml` | `name` y `description` del agente, `version` de `VERSION` |
| `SOUL.md` | Cuerpo del agente + contexto de operación en Hermes + reglas siempre activas de `rules-neutral/` |
| `skills/<skill>/SKILL.md` | `skills-neutral/` (orquestadores: todas; especialistas: las de su `skills:`) |
| `skills/softlab-roster/SKILL.md` | Solo orquestadores: brief completo de cada agente en el que pueden delegar |
| `.gitignore` | Excluye credenciales, memorias, sesiones y caches si publicas el perfil como repo |

No edites `adapters/out/hermes/` a mano: edita la fuente y regenera. `--check` (o `-Check`)
detecta drift y corre en `verify-governance`, el pre-commit, el hook Stop y CI.

```bash
./install/build-hermes-profiles.sh          # regenerar
./install/build-hermes-profiles.sh --check  # anti-drift
```

```powershell
pwsh -File ./install/build-hermes-profiles.ps1
pwsh -File ./install/build-hermes-profiles.ps1 -Check
```

## Jerarquía

```text
hermes-orchestrator            (raíz, delegation: root)
├── hermes-feature-orchestrator   (CP0-CP5 de una feature)
│   └── especialistas
└── especialistas
      product-manager, solution-architect, backend-api-expert, frontend-ui-specialist,
      mobile-architect, android-architect, maui-app-specialist, data-schema-expert, sync,
      security, qa-test-strategist, finding-verifier, devops-release, tech-writer
```

- **Orquestador**: agente cuyo nombre termina en `-orchestrator`. Clasifica el carril, elige
  especialistas, delega con `delegate_task`, consolida y mantiene TRUST 5 visible.
- **Orquestador raíz**: el que declara `delegation: root` en su frontmatter. Además de
  especialistas, puede delegar en otros orquestadores.
- **Especialista**: cualquier otro agente. Ejecuta una parte acotada y devuelve evidencia.

## Instalar los perfiles

Desde la raíz del paquete (o desde `.softlab/` en un producto instalado):

```bash
for p in adapters/out/hermes/profiles/*/; do
  name="$(basename "$p")"
  hermes profile install "$p" --name "$name"
done
```

Cada perfil usa el modelo y las credenciales que configures con `<perfil> setup`; el paquete
no trae llaves. Para publicarlos como distribución versionada, copia cada carpeta a su propio
repo git (el `.gitignore` ya viene generado) y usa `hermes profile install <repo>`.

## Delegación

Hay dos modos; el SOUL de los orquestadores contempla ambos:

1. **Sin plugins (por defecto).** El orquestador llama `delegate_task` y pasa en `context` el
   brief del especialista tomado de la skill `softlab-roster`, junto con carril, checkpoint,
   artefactos de entrada, salida esperada y criterio de terminado.
2. **Perfil por subagente.** Con el plugin oficial `advanced-delegation`, cada tarea corre
   como el perfil real del especialista (su modelo, skills y SOUL). Configúralo en el perfil
   del orquestador:

```yaml
# ~/.hermes/profiles/hermes-orchestrator/config.yaml (fragmento)
delegation:
  max_spawn_depth: 2          # raíz -> hermes-feature-orchestrator -> especialistas
  backend: profile_routes
  backends:
    profile_routes:
      profiles:
        - name: hermes-feature-orchestrator
          description: Runs a feature from intake to closure through CP0-CP5.
        - name: backend-api-expert
          description: Designs and reviews backend API contracts and error models.
        # ... un registro por especialista (ver tabla del SOUL)
```

Notas de Hermes que aplican:

- Un subagente no ve la conversación del padre: todo lo necesario va en `goal` y `context`.
- Los subagentes no pueden preguntar a la persona (`clarify` bloqueado): las preguntas abiertas
  vuelven al orquestador. Las aprobaciones humanas (PO, checkpoints) nunca se delegan.
- Listar un perfil en `profile_routes` le presta sus credenciales al orquestador; lista solo
  perfiles cuyo acceso aceptes compartir.

## Crear agentes nuevos

```bash
./install/scaffold-agent.sh payments-expert specialist "Reviews payment flows, idempotency and reconciliation."
./install/scaffold-agent.sh release-orchestrator orchestrator "Coordinates a release train across layers."
```

```powershell
pwsh -File ./install/scaffold-agent.ps1 -Name payments-expert -Role specialist -Description "Reviews payment flows."
```

Después: completa el agente en `agents-neutral/<nombre>.md` (`Use For`, `Rules`, `Output`,
`owner_human` y, si aplica, `skills: a, b`), regenera con `install/build-adapters.*` y
`install/build-hermes-profiles.*`, y agrégalo al catálogo de `agents-neutral/README.md`.
El nuevo especialista aparece solo en la tabla y el roster de los orquestadores.
