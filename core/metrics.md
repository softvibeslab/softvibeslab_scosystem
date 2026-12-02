# Metrics

Metricas neutrales para medir salud y adopcion del ecosistema. Alimentan la cadencia mensual de `governance.md` y el cierre CP5.

## 1. Flow (DORA-aligned)

| Metric | Definition | Target (ejemplo) |
|---|---|---|
| Lead time for change | Intake CP0 -> entrega CP5. | `<definir por equipo>` |
| Deployment frequency | Entregas por periodo. | `<definir>` |
| Change failure rate | % entregas con rollback o postmortem. | `< 15%` |
| Mean time to restore | Tiempo medio de recuperacion tras incidente. | `<definir>` |

## 2. Governance Health

| Metric | Definition | Target |
|---|---|---|
| Spec coverage | % iniciativas > 2 dias con SPEC aprobada. | `100%` |
| Gate pass rate | % gates pasados sin waiver. | `>= 90%` |
| Waiver count | Numero de waivers activos y vencidos. | `vencidos = 0` |
| ADR rate | % decisiones tecnicas relevantes con ADR. | `100%` |
| TRUST 5 completion | % entregas con TRUST 5 completo. | `100%` |

## 3. Adoption

| Metric | Definition | Target |
|---|---|---|
| Onboarding completion | % personas que completan onboarding por area. | `<definir>` |
| Layer pack usage | Capas activas usando el patron. | `<definir>` |
| Template usage | % iniciativas que usan plantillas del paquete. | `<definir>` |

## 4. Como Reportar

- Diario / semanal: bloqueos y decisiones (no metricas).
- Mensual: tabla 1-3 al comite con tendencia vs periodo anterior.
- Por iniciativa: seccion Metrics del `closure-template.md`.

## Regla

Las metricas no se usan para evaluar personas. Miden el sistema y guian mejoras de proceso.
