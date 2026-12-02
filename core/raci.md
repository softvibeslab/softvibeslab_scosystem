# RACI Neutral

## Areas Transversales (siempre presentes)

| Area | Abbrev | Rol |
|---|---|---|
| Product | PM | problema, valor, alcance, priorizacion y metricas. |
| Architecture | ARCH | decisiones cross-layer y ADR. |
| QA | QA | estrategia de pruebas, evidencia y regresion. |
| Security | SEC | privacidad, amenazas, secretos y hardening. |
| DevOps | DO | CI/CD, release, empaquetado y observabilidad. |
| Docs | DOCS | wiki, onboarding, runbook y memoria. |

## Capas (declaradas en project-profile.yml)

Las capas de implementacion **no son una lista fija**. Cada equipo declara sus `active_layers` en `../team-bootstrap/project-profile.yml`. Capas de ejemplo incluidas:

| Capa | Abbrev | Rol |
|---|---|---|
| Backend | BE | APIs, datos, integracion y contratos. |
| Frontend | FE | UI web, estados, accesibilidad y contratos consumidos. |
| Android | AND | App nativa Android, dominio, persistencia y seguridad mobile. |
| iOS | IOS | App nativa iOS (Swift/SwiftUI), dominio, persistencia y seguridad. |
| MAUI | MAUI | App cross-platform, MVVM, adapters y persistencia local. |
| Data | DATA | datasets, calidad, linaje y contratos de datos. |
| Infra | INFRA | IaC, entornos, SLO, secretos y plataforma. |
| `<custom>` | `<ABBR>` | capa propia del equipo (sigue `../docs/how-to-create-layer-pack.md`). |

> Una capa custom hereda el patron RACI de su naturaleza: si produce contrato consumible (como BE), si pinta UI (como FE), si toca datos (como DATA), etc.

## RACI Por Iniciativa (modelo dinamico)

Para cada iniciativa, la **Layer column** se llena con las capas activas que participan (cada una R salvo indicacion). Las columnas transversales son fijas.

| Iniciativa | Capas implicadas | QA | SEC | DO | PM | ARCH | DOCS |
|---|---|---|---|---|---|---|---|
| Feature de producto | R (cada capa activa) | R | C | C | A | C | R |
| Cambio de contrato (API/dataset) | R (productora) / C (consumidoras) | C | C | I | C | A | I |
| Cambio de datos / persistencia | R (capa de datos o local) | C | C | I | C | A | I |
| Release | C (todas) | R | C | A | I | I | I |
| ADR tecnico | C (afectadas) | C | C | I | C | A | I |
| Onboarding | C (todas) | C | I | I | A | C | R |

## Regla

- Cada iniciativa concreta declara un unico **Accountable**.
- Las capas implicadas se toman de `active_layers` del proyecto; una capa nueva entra sin tocar este documento.
- Leyenda: R = Responsible, A = Accountable, C = Consulted, I = Informed.
