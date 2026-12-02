# Cómo iniciar una iniciativa

> Revisión: 2026-12-02 · Softlab 1.0.0

Esta guía cubre el arranque de una feature de producto con CP0–CP5. El detalle de cada checkpoint está en [Cómo ejecutar CP0–CP5](how-to-run-cp0-cp5.md).

## 1. Clasifica el trabajo

Cada petición toma un carril: Respuesta, FTD o Contrato. Guía completa y criterios de
escalamiento: [Carriles de trabajo](work-lanes.md).

| Tipo de trabajo | Flujo recomendado |
|---|---|
| Nueva capacidad o cambio de comportamiento del producto | CP0–CP5 |
| Iniciativa de más de dos días | CP0–CP5 obligatorio |
| Bugfix, historia pequeña o refactor en una capa, sin contrato nuevo | FTD (`scaffold-feature --ftd`, skill `/ftd`) |
| Cambio acotado con contrato claro | `ai-specs`, según [CP0–CP5 vs ai-specs](cp0-cp5-vs-ai-specs.md) |
| PATH, herramientas, IDE o rutas locales | Mantenimiento operativo; no presentarlo como feature del producto |
| Decisión técnica relevante | ADR, aunque el cambio sea pequeño |

El mantenimiento operativo que modifica scripts gobernados también necesita un contrato aprobado, pero no debe inventar usuarios, APIs ni requisitos del producto.

## 2. Revisa el contexto del proyecto

Antes de crear archivos:

1. Lee `AGENTS.md`.
2. Revisa `team-bootstrap/project-profile.local.yml` en el paquete fuente o
   `.softlab/team-bootstrap/project-profile.local.yml` en un producto instalado.
3. Confirma `active_layers`, `runtime.<capa>` y los bloques `verification`.
4. Identifica qué repos y capas toca la iniciativa.
5. Si toca datos, lee `database-context/database-context-policy.md`.

Si el perfil no existe, créalo con `install/bootstrap-project.*` (o
`.softlab/install/bootstrap-project.*`) o copia el ejemplo ubicado bajo la misma
raíz de gobierno.

## 3. Crea la carpeta CP0–CP5

En el paquete fuente, solo para mantener el propio Softlab:

```bash
./install/scaffold-feature.sh customer-search
```

```powershell
pwsh -File ./install/scaffold-feature.ps1 -Slug customer-search
```

En un repo de producto donde el ecosistema está instalado:

```bash
.softlab/install/scaffold-feature.sh customer-search
```

```powershell
pwsh -File .softlab/install/scaffold-feature.ps1 -Slug customer-search
```

El resultado vive en `work/features/<fecha>-customer-search/` del repositorio que
ejecutó el scaffold e incluye CP0–CP5, decision log y risk register. Para trabajo de
producto usa siempre el comando instalado, de modo que el repositorio central no reciba
sus artefactos.

## 4. Completa CP0, CP1 y CP2

| Checkpoint | Pregunta que responde | Artefacto |
|---|---|---|
| CP0 Intake | ¿Qué se pidió, de dónde viene y qué queda fuera? | `cp0-intake.md` |
| CP1 SRS | ¿Qué problema y necesidades deben resolverse? | `cp1-srs.md` |
| CP2 SPEC | ¿Qué requisitos, criterios y pruebas se aprueban? | `cp2-spec.md` |

Reglas:

- CP0 registra fuentes, no-goals, preguntas abiertas y accountable.
- CP1 debe tener aprobación humana antes de cerrar.
- CP2 usa requisitos `REQ-`/`NFR-`, seguridad, RACI, criterios de aceptación y plan de pruebas.
- No empieces CP3 ni código hasta que CP2 esté aprobado.

## 5. Valida antes de implementar

Paquete fuente:

```bash
./install/verify-governance.sh . \
  --feature work/features/<fecha>-customer-search \
  --strict
```

Repo con instalación:

```bash
.softlab/install/verify-governance.sh .softlab \
  --feature work/features/<fecha>-customer-search \
  --strict
```

Windows:

```powershell
pwsh -File .softlab/install/verify-governance.ps1 `
  -RootDir .softlab `
  -FeatureDir work/features/<fecha>-customer-search `
  -Strict
```

`--strict` valida sustancia mínima, no solo que los archivos existan.

## 6. Continúa con CP3

Después de aprobar CP2:

1. Completa `cp3-implementation-plan.md`.
2. Declara tareas por capa y dependencias.
3. Llena **Repo Paths** con rutas reales de spec, código y pruebas.
4. Enlaza contratos OpenAPI/eventos/modelos si aplican.
5. Define gates, evidencia y rollback.

Usa las guías de `examples/stack-guides/` según `runtime.<capa>`.

## Checklist de arranque

- [ ] Trabajo correctamente clasificado.
- [ ] Perfil local revisado.
- [ ] Capas y repos confirmados.
- [ ] CP0 completo.
- [ ] CP1 aprobado.
- [ ] CP2 aprobado.
- [ ] Validación `--strict` aprobada.
- [ ] CP3 con Repo Paths antes de editar código.
